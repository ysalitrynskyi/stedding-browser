#!/usr/bin/env bash
# Stedding's own Flatpak repository (ADR 0040's amendment of 2026-12-04; docs/features/linux.md
# X17), served from an R2 bucket at https://flatpak.stedding.dev. The Flatpak repackages the
# release's tarball (tooling/linux/package.sh) on Flathub's freedesktop runtime and Chromium
# BaseApp, with zypak built in for Chromium's sandbox inside Flatpak, started by the BaseApp's
# cobalt. Flathub itself is not used for Stedding (BACKLOG S-597). The repository holds an
# x86_64 and an aarch64 build of each version (ADR 0041), so flatpak update gives each computer
# its own architecture's.
#
#   tooling/linux/flatpak.sh build      in WSL, after package.sh and repo.sh: builds the Flatpak
#                                       from dist/linux's tarball, adds it to the repository in
#                                       $STEDDING_FLATPAK_REPO (default ~/stedding-flatpak/repo)
#                                       on the branch "stable", keeps the last three versions,
#                                       signs it with the packages' key, and writes
#                                       stedding.flatpakref and stedding.flatpakrepo beside it
#   tooling/linux/flatpak.sh build --arch aarch64
#                                       the same for ARM64, from the arm64 tarball (package.sh
#                                       --arm64), into the same repository; after the x86_64
#                                       build, before publish
#   tooling/linux/flatpak.sh publish <dir>   on the release Mac, after the release and once its
#                                       ARM check has passed (tooling/arm-check): uploads <dir>
#                                       (the repository with its two files, copied from WSL) to
#                                       $STEDDING_FLATPAK_REMOTE, an rclone destination such as
#                                       <remote>:<bucket>; objects first, the refs and summary
#                                       last, then removes what the repository dropped; once
#                                       the files answer at flatpak.stedding.dev, it adds
#                                       stedding.flatpakref to the v<VERSION> release
#
# Needs flatpak and flatpak-builder, and the Flathub remote with org.freedesktop.Platform//25.08,
# org.freedesktop.Sdk//25.08 (it builds zypak) and org.chromium.Chromium.BaseApp//25.08 in the user
# installation. --arch aarch64 builds on this x86_64 host by running the aarch64 Sdk's programs
# through qemu-user, so it also needs:
#   - the same three for aarch64 in the user installation:
#       flatpak install --user --arch=aarch64 flathub org.freedesktop.Platform//25.08 \
#         org.freedesktop.Sdk//25.08 org.chromium.Chromium.BaseApp//25.08
#   - qemu-user-static (sudo apt-get install qemu-user-static), whose binfmt_misc entry,
#     /proc/sys/fs/binfmt_misc/qemu-aarch64, is enabled with the F flag: the emulator is opened
#     when the entry is registered, so flatpak-builder's sandbox, in which its file does not
#     exist, still runs aarch64 programs through it. In WSL, systemd (on in /etc/wsl.conf)
#     registers the entry at start.
# Building zypak under emulation is the slow part: minutes where x86_64 takes seconds.

# shellcheck source-path=SCRIPTDIR
# shellcheck source=../lib.sh
. "$(cd "$(dirname "$0")" && pwd)/../lib.sh"

APP_ID="dev.stedding.Stedding"
BRANCH="stable"
URL="https://flatpak.stedding.dev"

build() {
  is_linux || die "the Flatpak is built on Linux, where the key is"
  local dist="$STEDDING_ROOT/dist/linux" repo="${STEDDING_FLATPAK_REPO:-$HOME/stedding-flatpak/repo}"
  local product tarball stage date key="$STEDDING_ROOT/tooling/linux/signing-key.sh" arch=x86_64 ref
  case "${1:-}" in
    "") ;;
    --arch)
      case "${2:-}" in
        x86_64|aarch64) arch="$2" ;;
        *) die "--arch takes x86_64 or aarch64" ;;
      esac ;;
    *) die "unknown argument: $1" ;;
  esac
  for tool in flatpak flatpak-builder; do command -v "$tool" >/dev/null || die "missing $tool"; done
  product="$(tr -d '[:space:]' < "$STEDDING_ROOT/VERSION")"
  if [ "$arch" = aarch64 ]; then
    tarball="$dist/stedding-$product-linux-arm64.tar.xz"
    [ -f "$tarball" ] || die "no $tarball; run tooling/linux/package.sh --arm64 first"
    if ! grep -qx enabled /proc/sys/fs/binfmt_misc/qemu-aarch64 2>/dev/null ||
       ! grep -q '^flags:.*F' /proc/sys/fs/binfmt_misc/qemu-aarch64; then
      die "no enabled qemu-aarch64 binfmt_misc entry with the F flag: sudo apt-get install qemu-user-static (see the top of this file)"
    fi
    for ref in org.freedesktop.Platform org.freedesktop.Sdk org.chromium.Chromium.BaseApp; do
      flatpak info --user --arch=aarch64 "$ref" 25.08 >/dev/null 2>&1 ||
        die "no aarch64 $ref//25.08 in the user installation: flatpak install --user --arch=aarch64 flathub $ref//25.08"
    done
  else
    tarball="$dist/stedding-$product-linux-x86_64.tar.xz"
    [ -f "$tarball" ] || die "no $tarball; run tooling/linux/package.sh first"
  fi
  date="$(date -u -r "$tarball" +%Y-%m-%d)"

  stage="$(mktemp -d)"
  cp "$STEDDING_ROOT"/tooling/linux/flatpak/* "$stage/"
  cp "$tarball" "$stage/stedding.tar.xz"
  sed -i -e "s/@VERSION@/$product/g" -e "s/@DATE@/$date/g" "$stage/$APP_ID.metainfo.xml"

  log "building $APP_ID $product for $arch"
  mkdir -p "$(dirname "$repo")"
  (cd "$stage" && "$key" with-agent "$STEDDING_ROOT/tooling/linux/flatpak.sh" signed-build "$repo" "$product" "$arch") ||
    { rm -rf "$stage"; die "the Flatpak build failed"; }
  rm -rf "$stage"

  local gpgkey
  gpgkey="$("$key" gpg --export "$("$key" fingerprint)" | base64 -w0)"
  cat > "$(dirname "$repo")/stedding.flatpakrepo" <<EOF
[Flatpak Repo]
Title=Stedding
Url=$URL/repo/
Homepage=https://stedding.dev
Comment=Stedding's own Flatpak repository
GPGKey=$gpgkey
EOF
  cat > "$(dirname "$repo")/stedding.flatpakref" <<EOF
[Flatpak Ref]
Name=$APP_ID
Branch=$BRANCH
Title=Stedding
Url=$URL/repo/
SuggestRemoteName=stedding
Homepage=https://stedding.dev
IsRuntime=false
RuntimeRepo=https://dl.flathub.org/repo/flathub.flatpakrepo
GPGKey=$gpgkey
EOF
  log "$APP_ID $product for $arch is in $repo; once both architectures are in, publish $(dirname "$repo") from the release Mac with: tooling/linux/flatpak.sh publish <dir>"
}

# Run by build() through signing-key.sh with-agent, in the staged folder: GNUPGHOME's agent holds
# the key named by STEDDING_LINUX_KEY. $3: the architecture. x86_64, this host's, is built as
# flatpak-builder builds by default; aarch64 with --arch=aarch64, through qemu-user.
signed_build() {
  local repo="$1" product="$2" arch="${3:-x86_64}" subject other=()
  : "${STEDDING_LINUX_KEY:?run through tooling/linux/signing-key.sh with-agent}"
  subject="Stedding $product"
  if [ "$arch" != x86_64 ]; then
    other=(--arch="$arch")
    subject="$subject ($arch)"
  fi
  flatpak-builder --user --force-clean --disable-rofiles-fuse --default-branch="$BRANCH" \
    ${other[@]+"${other[@]}"} \
    --gpg-sign="$STEDDING_LINUX_KEY" --gpg-homedir="$GNUPGHOME" \
    --repo="$repo" --subject="$subject" build "$APP_ID.yaml" || return 1
  flatpak build-update-repo --title=Stedding --default-branch="$BRANCH" \
    --homepage=https://stedding.dev --comment="Stedding's own Flatpak repository" \
    --generate-static-deltas --prune --prune-depth=2 \
    --gpg-sign="$STEDDING_LINUX_KEY" --gpg-homedir="$GNUPGHOME" "$repo"
}

publish() {
  local dir="${1:-}" remote="${STEDDING_FLATPAK_REMOTE:-}"
  [ -d "$dir/repo" ] && [ -f "$dir/stedding.flatpakref" ] || die "publish <dir>: a folder with repo/ and stedding.flatpakref"
  [ -n "$remote" ] || die "set STEDDING_FLATPAK_REMOTE to the rclone destination (<remote>:<bucket>)"
  command -v rclone >/dev/null || die "missing rclone"
  # The repository must hold this release for both architectures: with a build step skipped,
  # it still answers with the version before, and the new release would offer that one. Each
  # commit's subject is "Stedding <VERSION>" (signed_build), readable without ostree.
  local product arch commit github
  product="$(tr -d '[:space:]' < "$STEDDING_ROOT/VERSION")"
  for arch in x86_64 aarch64; do
    commit="$(cat "$dir/repo/refs/heads/app/$APP_ID/$arch/$BRANCH" 2>/dev/null || true)"
    if [ -z "$commit" ] || ! tr '\0' '\n' < "$dir/repo/objects/${commit:0:2}/${commit:2}.commit" 2>/dev/null |
        LC_ALL=C matches -a -E "Stedding ${product//./\\.}([^0-9.]|\$)"; then
      die "$dir/repo does not hold Stedding $product for $arch: build it (tooling/linux/flatpak.sh build), then publish"
    fi
  done
  # ADR 0041, point 4: no aarch64 build goes up before an ARM machine has run the release. The
  # tool says itself what to run.
  github="$(git -C "$STEDDING_ROOT" remote get-url origin | sed -E 's#^git@github\.com:#https://github.com/#; s#\.git$##; s#^https://github\.com/##')"
  python3 -I "$STEDDING_ROOT/tooling/arm-check" passed "$product" --repo "$github" >&2 ||
    die "the Flatpak repository, which holds $product for aarch64, is not published"
  # New objects and deltas first, so no published summary ever names an object that is not there.
  rclone copy "$dir/repo" "$remote/repo" --exclude "summary*" --exclude "refs/**" --exclude "config" \
    --header-upload "Cache-Control: public, max-age=31536000, immutable" --transfers 16 ||
    die "uploading the objects failed; nothing that names them was published"
  # Then what names them, never cached for long, and the two files users open.
  rclone copy "$dir/repo" "$remote/repo" --include "summary*" --include "refs/**" --include "config" \
    --header-upload "Cache-Control: no-cache" || die "uploading the summary failed"
  rclone copy "$dir" "$remote" --include "stedding.flatpakref" --include "stedding.flatpakrepo" \
    --header-upload "Cache-Control: no-cache" || die "uploading the .flatpakref failed"
  # Last, what the repository pruned.
  rclone sync "$dir/repo" "$remote/repo" --delete-after --header-upload "Cache-Control: no-cache" ||
    die "removing pruned objects failed (harmless to users; run publish again)"
  # Live before the site may offer it: the site shows the Flatpak once the release carries the
  # .flatpakref (stedding.dev's src/lib/release.mjs), so that upload comes last.
  local code
  for path in repo/summary repo/config stedding.flatpakref; do
    code="$(curl -s --max-time 20 -o /dev/null -w '%{http_code}' "$URL/$path" || true)"
    [ "$code" = 200 ] || die "$URL/$path answers $code; the release does not get the .flatpakref yet"
  done
  local tag="v$product"
  gh release upload "$tag" --repo "$github" --clobber "$dir/stedding.flatpakref" ||
    die "the repository is live but $tag did not get stedding.flatpakref; upload it again"
  log "published $URL and added stedding.flatpakref to $tag; check: flatpak install --user $URL/stedding.flatpakref"
  rebuild_site "$github"
}

main() {
  case "${1:-}" in
    build) shift; build "$@" ;;
    publish) shift; publish "$@" ;;
    signed-build) shift; signed_build "$@" ;;
    -h|--help|"") sed -n '2,41p' "$0"; exit 0 ;;
    *) die "unknown command: $1" ;;
  esac
}

main "$@"
