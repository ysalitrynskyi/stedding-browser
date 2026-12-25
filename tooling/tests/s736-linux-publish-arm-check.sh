#!/usr/bin/env bash
# tooling/linux/publish.sh put a release's ARM64 packages on the release and in the apt
# repository with no ARM machine having run them (ADR 0041, point 4; S-736): 0.7.9 and 0.7.10
# went out so. With an ARM64 set it asks tooling/arm-check first, --check too, and uploads
# nothing unless the version's ARM check has passed; --index-only takes only the ARM64 .deb
# that the release it names already carries.
# shellcheck source-path=SCRIPTDIR
# shellcheck source=./lib.sh
. "$(cd "$(dirname "$0")" && pwd)/lib.sh"

export STEDDING_UPLOAD_WAIT_S=0
repo="$WORK/repo"
make_repo "$repo"
install_tooling "$repo" lib.sh arm-check upload-assets linux/publish.sh || finish
printf '0.9.1\n' > "$repo/VERSION"
write_pin "$repo" 150.0.1.1
mkdir -p "$repo/updates/linux"
echo key > "$repo/updates/linux/stedding.asc"
git -C "$repo" remote add origin https://github.com/test/stedding
# Every signature is good, and InRelease holds Release.
stub gpg <<'STUB'
case " $* " in
  *" --list-keys "*) echo 'fpr:::::::::ABCD:' ;;
  *" --verify "*) echo '[GNUPG:] VALIDSIG ABCD 2026-12-01' ;;
  *" --decrypt "*) for f in "$@"; do :; done; cat "$(dirname "$f")/Release" ;;
esac
STUB
stub gh <<STUB
case "\$1 \$2" in
  "run list") cat "$WORK/runs"; exit "\$(cat "$WORK/status")" ;;
  "release view")
    case "\$*" in
      *side-arm-check-*) cat "$WORK/side" ;;
      *isDraft*) echo "false false" ;;
      *"(.name) "*digest*) cat "$WORK/held-\$3" 2>/dev/null ;;
      *digest*) cat "$WORK/digest" ;;
    esac
    exit 0 ;;
  "release upload")
    for file in "\$@"; do :; done
    echo "\$(basename "\$file") sha256:\$(sha256sum "\$file" | cut -d' ' -f1)" >> "$WORK/held-\$3" ;;
esac
echo "gh \$*" >> "$WORK/calls"
STUB
for_python gh

# make_dist ARCH...: dist/linux as package.sh and repo.sh leave it, for these architectures.
dist="$WORK/dist"
make_dist() {
  local arch f names=()
  rm -rf "$dist"
  mkdir -p "$dist/apt"
  for arch in "$@"; do
    case "$arch" in
      amd64) names+=(stedding-stable_150.9.1.999-1_amd64.deb stedding-stable-150.9.1.999-1.x86_64.rpm
        stedding-0.9.1-linux-x86_64.tar.xz stedding-0.9.1-x86_64.AppImage) ;;
      arm64) names+=(stedding-stable_150.9.1.999-1_arm64.deb stedding-stable-150.9.1.999-1.aarch64.rpm
        stedding-0.9.1-linux-arm64.tar.xz stedding-0.9.1-aarch64.AppImage) ;;
    esac
  done
  for f in "${names[@]}"; do
    echo "$f" > "$dist/$f"
    case "$f" in
      *.tar.xz) echo sig > "$dist/$f.asc" ;;
      *.AppImage) echo sig > "$dist/$f.asc"; echo "URL: $f" > "$dist/$f.zsync" ;;
      *.deb) cp "$dist/$f" "$dist/apt/"; echo "Filename: ./$f" >> "$dist/apt/Packages" ;;
    esac
  done
  (cd "$dist" && sha256sum "${names[@]}" > SHA256SUMS)
  gzip -9kn "$dist/apt/Packages"
  {
    printf 'Architectures: amd64 arm64\nDescription: Stedding 0.9.1\nSHA256:\n'
    for f in Packages Packages.gz; do
      printf ' %s 1 %s\n' "$(sha256sum "$dist/apt/$f" | cut -d' ' -f1)" "$f"
    done
  } > "$dist/apt/Release"
  echo signed > "$dist/apt/InRelease"
  echo signed > "$dist/apt/Release.gpg"
}
# publish NAME STATUS RUNS [OPTION]: with these runs on GitHub, gh ending STATUS.
publish() {
  local name="$1"
  : > "$WORK/calls"
  rm -f "$WORK"/held-*
  printf '[%s]\n' "$3" > "$WORK/runs"
  echo "$2" > "$WORK/status"
  shift 3
  capture "$WORK/$name.out" "$repo/tooling/linux/publish.sh" "$dist" "$@"
}
refused() {
  [ "$RC" -ne 0 ] || fail "$1: it was not refused"
  [ ! -s "$WORK/calls" ] || fail "$1: it uploaded: $(head -1 "$WORK/calls" | cut -c1-120)"
}

# checked_files: the side release holds the ARM64 files dist/linux has now.
checked_files() {
  local f end entries=()
  for end in aarch64.rpm linux-arm64.tar.xz aarch64.AppImage; do
    for f in "$dist"/*"$end"; do
      entries+=("$(printf '{"name":"Stedding-side-arm-check-0.9.1-%s","digest":"sha256:%s","updatedAt":"2026-11-30T00:00:00Z"}' \
        "$end" "$(sha256sum "$f" | cut -d' ' -f1)")")
    done
  done
  (IFS=,; printf '{"assets":[%s]}\n' "${entries[*]}") > "$WORK/side"
}

make_dist amd64 arm64
checked_files
publish unchecked 0 ""
refused unchecked
has "$WORK/unchecked.out" 'tooling/arm-check files' || fail "it does not say what to run: $(tail -1 "$WORK/unchecked.out")"
publish dry-run 0 "" --check
refused dry-run
publish offline 1 "$(arm_run "arm check 0.9.1" completed success)"
refused offline
publish checked 0 "$(arm_run "arm check 0.9.1" completed success)"
[ "$RC" -eq 0 ] || fail "a checked version was refused: $(tail -1 "$WORK/checked.out")"
has "$WORK/calls" 'release upload linux-apt .*_arm64\.deb' || fail "a checked version's ARM64 .deb did not go into the repository"

# Built again under the same version after the check: not the files an ARM machine ran.
echo rebuilt >> "$dist/stedding-0.9.1-aarch64.AppImage"
(cd "$dist" && sha256sum stedding-*.deb stedding-*.rpm stedding-*.tar.xz stedding-*.AppImage > SHA256SUMS)
publish rebuilt 0 "$(arm_run "arm check 0.9.1" completed success)"
refused rebuilt
has "$WORK/rebuilt.out" 'did not run stedding-0\.9\.1-aarch64\.AppImage' || fail "it does not name the file: $(tail -1 "$WORK/rebuilt.out")"
make_dist amd64 arm64

# The index alone (a pause, a resume): the ARM64 .deb of the release it names, or none.
echo "sha256:$(printf '0%.0s' $(seq 64))" > "$WORK/digest"
publish index-new 0 "" --index-only
refused index-new
: > "$WORK/digest"
publish index-none 0 "" --index-only
refused index-none
echo "sha256:$(sha256sum "$dist/apt/stedding-stable_150.9.1.999-1_arm64.deb" | cut -d' ' -f1)" > "$WORK/digest"
publish index-released 0 "" --index-only
[ "$RC" -eq 0 ] || fail "the index of a released version was refused: $(tail -1 "$WORK/index-released.out")"
has "$WORK/calls" 'release upload linux-apt .*_arm64\.deb' || fail "the index of a released version did not go up"

# A release of x86_64 alone has no ARM64 item to hold back.
make_dist amd64
publish x86-only 0 ""
[ "$RC" -eq 0 ] || fail "x86_64 alone was refused: $(tail -1 "$WORK/x86-only.out")"
finish
