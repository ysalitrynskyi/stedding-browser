#!/usr/bin/env bash
# tooling/arm-check files: one command makes the files that arm.yml's check mode runs on, under
# the names it reads (S-736; they were made by hand for each release, and for 0.7.9 and 0.7.10
# not at all). It publishes nothing, takes the earlier copies from the newest earlier release
# that has them, and stops, with everything that is missing, when a build is not there.
# shellcheck source-path=SCRIPTDIR
# shellcheck source=./lib.sh
. "$(cd "$(dirname "$0")" && pwd)/lib.sh"

repo="$WORK/repo"
make_repo "$repo"
install_tooling "$repo" arm-check || finish
printf '0.9.1\n' > "$repo/VERSION"
write_pin "$repo" 150.0.1.1
git -C "$repo" remote add origin https://github.com/test/stedding

sum() { sha256sum "$1" | cut -d' ' -f1; }
# The releases on GitHub: 0.9.1 is out already, 0.9.0 was the Mac's and Linux's alone, and
# 0.8.9 is the newest earlier one with an ARM64 installer; the betas and drafts do not count.
mkdir -p "$WORK/gh"
for f in Stedding-0.8.9-win-arm64.exe Stedding-0.8.10-win-arm64.exe Stedding-0.9.1-win-arm64.exe \
    stedding-stable_150.9.0.999-1_arm64.deb stedding-stable_150.8.9.999-1_arm64.deb; do
  echo "$f" > "$WORK/gh/$f"
done
asset() { printf '{"name":"%s","digest":"sha256:%s"}' "$1" "$(sum "$WORK/gh/$1")"; }
release() {
  local tag="$1" kind="$2" IFS=,
  shift 2
  printf '{"tag_name":"%s","draft":%s,"prerelease":%s,"assets":[%s]}' "$tag" \
    "$([ "$kind" = draft ] && echo true || echo false)" "$([ "$kind" = beta ] && echo true || echo false)" "$*"
}
{
  printf '['
  release v0.8.9 main "$(asset Stedding-0.8.9-win-arm64.exe)" "$(asset stedding-stable_150.8.9.999-1_arm64.deb)"; printf ','
  release v0.9.1 main "$(asset Stedding-0.9.1-win-arm64.exe)"; printf ','
  release v0.9.0 main "$(asset stedding-stable_150.9.0.999-1_arm64.deb)"; printf ','
  release v0.8.10 draft "$(asset Stedding-0.8.10-win-arm64.exe)"; printf ']\n'
} > "$WORK/releases"
stub gh <<STUB
echo "gh \$*" >> "$WORK/calls"
case "\$1 \$2" in
  "api repos/test/stedding/releases?per_page=100") cat "$WORK/releases"; exit 0 ;;
  "release download")
    while [ \$# -gt 0 ]; do
      case "\$1" in --pattern) name="\$2" ;; --output) out="\$2" ;; esac
      shift
    done
    cp "$WORK/gh/\$name" "\$out"; exit 0 ;;
esac
exit 1
STUB
for_python gh
# publish-appcast.ps1 -Feed -Url, signing a feed of the installer it is given.
stub powershell.exe <<STUB
echo "powershell.exe \$*" >> "$WORK/calls"
while [ \$# -gt 0 ]; do
  case "\$1" in -Installer) exe="\$2" ;; -Feed) feed="\$2" ;; -Url) url="\$2" ;; esac
  shift
done
cat > "\$feed" <<XML
<rss xmlns:sparkle="http://www.andymatuschak.org/xml-namespaces/sparkle"><channel><item>
<enclosure url="\$url" length="\$(wc -c < "\$exe" | tr -d ' ')" sparkle:os="windows-arm64"/>
</item></channel></rss>
<!-- sparkle-signatures:
-->
XML
STUB
for_python powershell.exe

files() {
  local name="$1"
  shift
  : > "$WORK/calls"
  capture "$WORK/$name.out" python3 -I "$repo/tooling/arm-check" files "$@"
}
out="$repo/dist/arm-check-0.9.1"
pre=Stedding-side-arm-check-0.9.1

# Nothing built: each missing thing is named, in one run, and nothing is made.
files nothing
[ "$RC" -ne 0 ] || fail "with nothing built, it exited 0"
has "$WORK/nothing.out" 'package-installer.ps1 -Arch arm64' || fail "it does not name the missing installer"
has "$WORK/nothing.out" 'stedding-stable_150\.9\.1\.999-1_arm64\.deb' || fail "it does not name the missing packages"
[ ! -e "$out" ] || fail "with nothing built, it made $out"

mkdir -p "$repo/dist" "$WORK/linux/apt"
echo "the installer" > "$repo/dist/Stedding-0.9.1-win-arm64.exe"
linux="$WORK/linux"
for f in stedding-stable_150.9.1.999-1_arm64.deb stedding-stable-150.9.1.999-1.aarch64.rpm \
    stedding-0.9.1-linux-arm64.tar.xz stedding-0.9.1-aarch64.AppImage; do
  echo "$f" > "$linux/$f"
done
(cd "$linux" && sha256sum stedding-* > SHA256SUMS)
for f in InRelease Release Release.gpg Packages Packages.gz; do echo "$f" > "$linux/apt/$f"; done
echo "another build" > "$linux/apt/stedding-stable_150.9.1.999-1_arm64.deb"
files stale --linux "$linux"
[ "$RC" -ne 0 ] || fail "an apt repository with another build's .deb was taken"
cp "$linux/stedding-stable_150.9.1.999-1_arm64.deb" "$linux/apt/"
echo x > "$linux/apt/stedding-stable_150.9.1.999-1_amd64.deb"

files all --linux "$linux"
[ "$RC" -eq 0 ] || fail "it exited $RC: $(tail -1 "$WORK/all.out")"
for suffix in from-win-arm64.exe win-arm64.exe appcast-windows.xml from-arm64.deb apt.tar aarch64.rpm \
    linux-arm64.tar.xz aarch64.AppImage; do
  [ -f "$out/$pre-$suffix" ] || fail "no $pre-$suffix"
  grep -q -- "<v>-$suffix" "$TESTS_DIR/../../.github/workflows/arm.yml" || fail "arm.yml does not name $suffix"
done
has "$out/$pre-from-win-arm64.exe" 'Stedding-0\.8\.9-win' || fail "the earlier installer is not 0.8.9's: $(cat "$out/$pre-from-win-arm64.exe")"
has "$out/$pre-from-arm64.deb" '150\.9\.0\.999' || fail "the earlier .deb is not 0.9.0's: $(cat "$out/$pre-from-arm64.deb")"
has "$out/$pre-appcast-windows.xml" "http://127.0.0.1:8766/$pre-win-arm64.exe" || fail "the feed's copy is not of the runner's own server"
tar -tf "$out/$pre-apt.tar" | sort > "$WORK/tar"
printf '%s\n' InRelease Packages Packages.gz Release Release.gpg stedding-stable_150.9.1.999-1_arm64.deb | sort > "$WORK/want"
cmp -s "$WORK/tar" "$WORK/want" || fail "apt.tar holds: $(tr '\n' ' ' < "$WORK/tar")"
tar -tvf "$out/$pre-apt.tar" | matches -F "$(id -un)" && fail "apt.tar names the account that made it"
has "$out/notes.md" 'install 0\.8\.9 and 0\.9\.0 here' || fail "the notes do not say what is updated: $(head -1 "$out/notes.md")"
has "$WORK/all.out" "tooling/publish-side arm-check 0\.9\.1 --notes .*$pre-apt\.tar" || fail "it does not print the publishing command"
has "$WORK/all.out" 'gh workflow run arm.yml -R test/stedding -f mode=check -f side=0\.9\.1' || fail "it does not print the check's command"
if grep '^gh ' "$WORK/calls" | grep -v -E '^gh (api repos/test/stedding/releases\?per_page=100|release download .*)$' > "$WORK/other"; then
  fail "it did more on GitHub than read: $(head -1 "$WORK/other")"
fi

# A download that is not the release's file.
echo tampered > "$WORK/gh/Stedding-0.8.9-win-arm64.exe"
files tampered --linux "$linux"
[ "$RC" -ne 0 ] || fail "an earlier installer with another checksum was taken"
echo Stedding-0.8.9-win-arm64.exe > "$WORK/gh/Stedding-0.8.9-win-arm64.exe"

# A beta is checked on Windows alone (ADR 0042).
printf '0.9.2-beta.1\n' > "$repo/VERSION"
echo "the beta" > "$repo/dist/Stedding-0.9.2-beta.1-win-arm64.exe"
files beta
[ "$RC" -eq 0 ] || fail "a beta: exit $RC: $(tail -1 "$WORK/beta.out")"
[ "$(find "$repo/dist/arm-check-0.9.2-beta.1" -name 'Stedding-side-*' | wc -l)" -eq 3 ] || fail "a beta's check has more than the Windows files"
has "$repo/dist/arm-check-0.9.2-beta.1/Stedding-side-arm-check-0.9.2-beta.1-from-win-arm64.exe" 'Stedding-0\.9\.1-win' ||
  fail "a beta is not reached from the newest release"
finish
