#!/usr/bin/env bash
# Stedding's own Flatpak repository (ADR 0040's amendment of 2026-12-04; docs/features/linux.md
# X17), served from an R2 bucket at https://flatpak.stedding.dev. The Flatpak repackages the
# release's tarball (tooling/linux/package.sh) on Flathub's freedesktop runtime and Chromium
# BaseApp, with zypak built in for Chromium's sandbox inside Flatpak, started by the BaseApp's
# cobalt. Flathub itself is not used for Stedding (BACKLOG S-597).
#
#   tooling/linux/flatpak.sh build      in WSL, after package.sh and repo.sh: builds the Flatpak
#                                       from dist/linux's tarball, adds it to the repository in
#                                       $STEDDING_FLATPAK_REPO (default ~/stedding-flatpak/repo)
#                                       on the branch "stable", keeps the last three versions,
#                                       signs it with the packages' key, and writes
#                                       stedding.flatpakref and stedding.flatpakrepo beside it
#   tooling/linux/flatpak.sh publish <dir>   on the release Mac, after the release: uploads <dir>
#                                       (the repository with its two files, copied from WSL) to
#                                       $STEDDING_FLATPAK_REMOTE, an rclone destination such as
#                                       <remote>:<bucket>; objects first, the refs and summary
#                                       last, then removes what the repository dropped; once
#                                       the files answer at flatpak.stedding.dev, it adds
#                                       stedding.flatpakref to the v<VERSION> release
#
# Needs flatpak and flatpak-builder, and the Flathub remote with org.freedesktop.Platform//25.08,
# org.freedesktop.Sdk//25.08 (it builds zypak) and org.chromium.Chromium.BaseApp//25.08 in the user
# installation.

# shellcheck source-path=SCRIPTDIR
# shellcheck source=../lib.sh
. "$(cd "$(dirname "$0")" && pwd)/../lib.sh"

APP_ID="dev.stedding.Stedding"
BRANCH="stable"
URL="https://flatpak.stedding.dev"

build() {
  is_linux || die "the Flatpak is built on Linux, where the key is"
  local dist="$STEDDING_ROOT/dist/linux" repo="${STEDDING_FLATPAK_REPO:-$HOME/stedding-flatpak/repo}"
  local product tarball stage date key="$STEDDING_ROOT/tooling/linux/signing-key.sh"
  for tool in flatpak flatpak-builder; do command -v "$tool" >/dev/null || die "missing $tool"; done
  product="$(tr -d '[:space:]' < "$STEDDING_ROOT/VERSION")"
  tarball="$dist/stedding-$product-linux-x86_64.tar.xz"
  [ -f "$tarball" ] || die "no $tarball; run tooling/linux/package.sh first"
  date="$(date -u -r "$tarball" +%Y-%m-%d)"

  stage="$(mktemp -d)"
  cp "$STEDDING_ROOT"/tooling/linux/flatpak/* "$stage/"
  cp "$tarball" "$stage/stedding.tar.xz"
  sed -i -e "s/@VERSION@/$product/g" -e "s/@DATE@/$date/g" "$stage/$APP_ID.metainfo.xml"

  log "building $APP_ID $product"
  mkdir -p "$(dirname "$repo")"
  (cd "$stage" && "$key" with-agent "$STEDDING_ROOT/tooling/linux/flatpak.sh" signed-build "$repo" "$product") ||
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
  log "$APP_ID $product is in $repo; publish $(dirname "$repo") from the release Mac with: tooling/linux/flatpak.sh publish <dir>"
}

# Run by build() through signing-key.sh with-agent, in the staged folder: GNUPGHOME's agent holds
# the key named by STEDDING_LINUX_KEY.
signed_build() {
  local repo="$1" product="$2"
  : "${STEDDING_LINUX_KEY:?run through tooling/linux/signing-key.sh with-agent}"
  flatpak-builder --user --force-clean --disable-rofiles-fuse --default-branch="$BRANCH" \
    --gpg-sign="$STEDDING_LINUX_KEY" --gpg-homedir="$GNUPGHOME" \
    --repo="$repo" --subject="Stedding $product" build "$APP_ID.yaml" || return 1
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
  local tag repo
  tag="v$(tr -d '[:space:]' < "$STEDDING_ROOT/VERSION")"
  repo="$(git -C "$STEDDING_ROOT" remote get-url origin | sed -E 's#^git@github\.com:#https://github.com/#; s#\.git$##; s#^https://github\.com/##')"
  gh release upload "$tag" --repo "$repo" --clobber "$dir/stedding.flatpakref" ||
    die "the repository is live but $tag did not get stedding.flatpakref; upload it again"
  log "published $URL and added stedding.flatpakref to $tag; check: flatpak install --user $URL/stedding.flatpakref"
  rebuild_site "$repo"
}

main() {
  case "${1:-}" in
    build) build ;;
    publish) shift; publish "$@" ;;
    signed-build) shift; signed_build "$@" ;;
    -h|--help|"") sed -n '2,24p' "$0"; exit 0 ;;
    *) die "unknown command: $1" ;;
  esac
}

main "$@"
