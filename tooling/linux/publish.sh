#!/usr/bin/env bash
# Publishes Linux's part of a release (ADR 0039): the .deb, the .rpm, the signed tarball and
# the signed AppImage with its .zsync (ADR 0040) into the v<VERSION> release that tooling/publish-release made, and the apt
# repository's files as the assets of the rolling "linux-apt" release that installed packages
# read. Run on the Mac, where gh is signed in, with dist/linux copied over, after
# tooling/linux/package.sh and tooling/linux/repo.sh made and signed the files in WSL. Not from
# the PC's Git Bash: its gpg fails the InRelease check below, and the WSL path is not a
# directory there (2026-12-02).
#
#   tooling/linux/publish.sh <dir> --check    what it would publish; touches nothing
#   tooling/linux/publish.sh <dir>            publish
#
# <dir> is that WSL clone's dist/linux (from Windows: //wsl.localhost/Ubuntu-24.04/home/<user>/
# stedding-browser/dist/linux). Afterwards commit updates/rpm and updates/linux from that clone
# to main: dnf reads them there.

# shellcheck source-path=SCRIPTDIR
# shellcheck source=../lib.sh
. "$(cd "$(dirname "$0")" && pwd)/../lib.sh"

# The apt repository as apt will judge it, before any of it is uploaded: Release lists the
# Packages files as they are, InRelease is Release clearsigned, and both signatures are the
# key in updates/linux/stedding.asc (the one the packages install). A repository that fails
# here would fail every installed copy's update.
check_apt_signed() {
  local apt="$1" f want got
  command -v gpg >/dev/null || die "gpg is not installed here: the repository's signatures cannot be checked"
  for f in Packages Packages.gz; do
    want="$(awk -v f="$f" '/^SHA256:/{s=1;next} /^[^ ]/{s=0} s && $3==f {print $1}' "$apt/Release")"
    got="$(sha256sum "$apt/$f" | cut -d' ' -f1)"
    [ -n "$want" ] && [ "$want" = "$got" ] || die "Release does not match $f: run tooling/linux/repo.sh again"
  done
  local home fpr
  home="$(mktemp -d)"
  # shellcheck disable=SC2064  # expand now
  trap "rm -rf '$home'" EXIT
  gpg --homedir "$home" --batch --quiet --import "$STEDDING_ROOT/updates/linux/stedding.asc" 2>/dev/null ||
    die "updates/linux/stedding.asc is not a key"
  fpr="$(gpg --homedir "$home" --batch --with-colons --list-keys | awk -F: '/^fpr:/{print $10; exit}')"
  gpg --homedir "$home" --batch --status-fd 1 --verify "$apt/InRelease" 2>/dev/null |
    grep -q "^\[GNUPG:\] VALIDSIG $fpr " || die "InRelease is not signed with $fpr"
  gpg --homedir "$home" --batch --status-fd 1 --verify "$apt/Release.gpg" "$apt/Release" 2>/dev/null |
    grep -q "^\[GNUPG:\] VALIDSIG $fpr " || die "Release.gpg is not a signature of Release by $fpr"
  gpg --homedir "$home" --batch --quiet --decrypt "$apt/InRelease" 2>/dev/null | cmp -s - "$apt/Release" ||
    die "InRelease does not hold this Release"
  log "apt repository: Release matches Packages; InRelease and Release.gpg signed with $fpr"
}

# A file's .asc (the tarball's, the AppImage's), as a user checks it: a good signature by the
# key in updates/linux/stedding.asc, over this file.
check_file_signed() {
  local tarball="$1" home fpr
  home="$(mktemp -d)"
  gpg --homedir "$home" --batch --quiet --import "$STEDDING_ROOT/updates/linux/stedding.asc" 2>/dev/null ||
    { rm -rf "$home"; die "updates/linux/stedding.asc is not a key"; }
  fpr="$(gpg --homedir "$home" --batch --with-colons --list-keys | awk -F: '/^fpr:/{print $10; exit}')"
  gpg --homedir "$home" --batch --status-fd 1 --verify "$tarball.asc" "$tarball" 2>/dev/null |
    grep -q "^\[GNUPG:\] VALIDSIG $fpr " || { rm -rf "$home"; die "$(basename "$tarball").asc is not a signature of it by $fpr"; }
  rm -rf "$home"
  log "$(basename "$tarball").asc signed with $fpr"
}

publish_index() {
  local apt="$1" repo="$2" check="$3" deb f old
  # shellcheck disable=SC2012  # the names are the build's own
  deb="$(cd "$apt" && ls stedding-stable_*_amd64.deb 2>/dev/null | head -1)"
  [ -n "$deb" ] || die "no .deb in $apt; run tooling/linux/repo.sh --index-from <version>"
  for f in InRelease Release Release.gpg Packages Packages.gz; do
    [ -f "$apt/$f" ] || die "the apt repository in $apt has no $f"
  done
  grep -q "^Filename: ./$deb$" "$apt/Packages" || die "Packages does not list $deb"
  check_apt_signed "$apt"
  log "linux-apt: $deb with its index"
  [ "$check" -eq 0 ] || { log "--check: nothing published"; return 0; }
  gh release upload linux-apt --repo "$repo" --clobber "$apt/$deb" ||
    die "upload of $deb to linux-apt failed; the repository is as it was"
  gh release upload linux-apt --repo "$repo" --clobber \
    "$apt/Packages" "$apt/Packages.gz" "$apt/Release" "$apt/Release.gpg" "$apt/InRelease" ||
    die "upload of the index failed part way; run it again"
  for old in $(gh release view linux-apt --repo "$repo" --json assets --jq '.assets[].name'); do
    case "$old" in
      InRelease|Release|Release.gpg|Packages|Packages.gz|"$deb") ;;
      *) gh release delete-asset linux-apt "$old" --repo "$repo" --yes ;;
    esac
  done
  log "the apt repository offers $deb; commit updates/rpm to main for dnf"
}

main() {
  local dir="" check=0 index_only=0 arg repo="ysalitrynskyi/stedding-browser"
  for arg in "$@"; do
    case "$arg" in
      --check) check=1 ;;
      --index-only) index_only=1 ;;
      -h|--help) sed -n '2,15p' "$0"; exit 0 ;;
      *) [ -z "$dir" ] || die "one <dir>"; dir="$arg" ;;
    esac
  done
  [ -n "$dir" ] && [ -d "$dir" ] || die "usage: tooling/linux/publish.sh <dist/linux dir> [--check]"
  command -v gh >/dev/null || die "gh is not installed here"
  # ADR 0042: a pause or a resume puts up the apt repository alone, as tooling/linux/repo.sh
  # --index-from made it; no release changes.
  if [ "$index_only" -eq 1 ]; then
    publish_index "$dir/apt" "$repo" "$check"
    return
  fi

  local version tag deb rpm tarball appimage want_ver
  version="$(tr -d '[:space:]' < "$STEDDING_ROOT/VERSION")"
  tag="v$version"
  # The package version is the product's (linux X3): 0.7.5 on M158 is 158.7.5.999.
  [[ "$version" =~ ^([0-9]+)\.([0-9]+)\.([0-9]+)(-beta\.([0-9]+))?$ ]] || die "VERSION '$version'"
  want_ver="${CHROMIUM_TAG%%.*}.$((100 * BASH_REMATCH[1] + BASH_REMATCH[2])).${BASH_REMATCH[3]}.${BASH_REMATCH[5]:-999}"
  deb="$dir/stedding-stable_${want_ver}-1_amd64.deb"
  rpm="$dir/stedding-stable-${want_ver}-1.x86_64.rpm"
  tarball="$dir/stedding-$version-linux-x86_64.tar.xz"
  [ -f "$deb" ] && [ -f "$rpm" ] || die "no packages for $version ($want_ver) in $dir"
  [ -f "$tarball" ] && [ -f "$tarball.asc" ] || die "no signed $(basename "$tarball") in $dir; run tooling/linux/repo.sh"
  (cd "$dir" && sha256sum -c --quiet SHA256SUMS) || die "the packages do not match $dir/SHA256SUMS"
  grep -q " $(basename "$tarball")$" "$dir/SHA256SUMS" || die "SHA256SUMS does not list $(basename "$tarball")"
  appimage="$dir/stedding-$version-x86_64.AppImage"
  [ -f "$appimage" ] && [ -f "$appimage.asc" ] && [ -f "$appimage.zsync" ] ||
    die "no signed $(basename "$appimage") with its .zsync in $dir; run tooling/linux/package.sh and repo.sh"
  grep -q " $(basename "$appimage")$" "$dir/SHA256SUMS" || die "SHA256SUMS does not list $(basename "$appimage")"
  # The .zsync names the AppImage beside it on the release, by its name alone.
  grep -q "^URL: $(basename "$appimage")$" "$appimage.zsync" || die "$(basename "$appimage").zsync does not name $(basename "$appimage")"
  local apt="$dir/apt" f
  for f in InRelease Release Release.gpg Packages Packages.gz "$(basename "$deb")"; do
    [ -f "$apt/$f" ] || die "the apt repository in $apt has no $f; run tooling/linux/repo.sh"
  done
  cmp -s "$deb" "$apt/$(basename "$deb")" || die "the apt repository holds another build of $(basename "$deb")"
  grep -q "^Filename: ./$(basename "$deb")$" "$apt/Packages" || die "Packages does not list $(basename "$deb")"
  check_apt_signed "$apt"
  check_file_signed "$tarball"
  check_file_signed "$appimage"

  local flags
  flags="$(gh release view "$tag" --repo "$repo" --json isDraft,isPrerelease \
    --jq '"\(.isDraft) \(.isPrerelease)"' 2>/dev/null)" ||
    die "$tag is not on GitHub yet: tooling/publish-release makes it (the Mac's or Windows' part)"
  [ "$flags" = "false false" ] || die "$tag is a draft or a pre-release ($flags); Linux joins only a published main release"

  log "$tag: $(basename "$deb"), $(basename "$rpm"), $(basename "$tarball") and .asc, $(basename "$appimage") with .asc and .zsync, stedding-linux-SHA256SUMS"
  log "linux-apt: InRelease Release Release.gpg Packages Packages.gz $(basename "$deb")"
  if [ "$check" -eq 1 ]; then
    log "--check: nothing published"
    return 0
  fi

  # The website fails its build when a release's notes name a file with another SHA-256
  # than GitHub's digest of it (stedding.dev's checksumOf): a line of the notes naming one
  # of these files must carry this file's hash, or nothing is uploaded.
  local body f h
  body="$(gh release view "$tag" --repo "$repo" --json body --jq .body)"
  for f in "$deb" "$rpm" "$tarball" "$appimage"; do
    h="$(sha256sum "$f" | cut -d' ' -f1)"
    if grep -F "$(basename "$f")" <<<"$body" | grep -Eo '\b[0-9a-f]{64}\b' | grep -vqx "$h"; then
      die "the notes of $tag name $(basename "$f") with another SHA-256 than this file's ($h): correct the notes first"
    fi
  done

  local sums
  sums="$(mktemp -d)/stedding-linux-SHA256SUMS"
  cp "$dir/SHA256SUMS" "$sums"
  gh release upload "$tag" --repo "$repo" --clobber "$deb" "$rpm" "$tarball" "$tarball.asc" \
    "$appimage" "$appimage.asc" "$appimage.zsync" "$sums" ||
    die "upload to $tag failed"

  if ! gh release view linux-apt --repo "$repo" >/dev/null 2>&1; then
    gh release create linux-apt --repo "$repo" --prerelease --latest=false --target main \
      --title "Stedding for Linux: the apt repository" \
      --notes "The apt repository that Stedding's .deb adds when it is installed (ADR 0039). Its files change with every release; install Stedding from the latest release instead of from here." ||
      die "could not create linux-apt"
  fi
  # In the order that keeps the repository whole for an apt run at any moment: the new
  # package beside the old one first (the old index still names the old package, which
  # stays), then the index, the signed Release files last; the old package goes only once
  # the new index is up. Between the index and InRelease (seconds) an update reports a
  # mismatch and the next one succeeds; a failure part way leaves the old package there.
  local old
  gh release upload linux-apt --repo "$repo" --clobber "$apt/$(basename "$deb")" ||
    die "upload of $(basename "$deb") to linux-apt failed; the repository is as it was"
  gh release upload linux-apt --repo "$repo" --clobber \
    "$apt/Packages" "$apt/Packages.gz" "$apt/Release" "$apt/Release.gpg" "$apt/InRelease" ||
    die "upload of the index to linux-apt failed part way; run tooling/linux/publish.sh again"
  for old in $(gh release view linux-apt --repo "$repo" --json assets --jq '.assets[].name'); do
    case "$old" in
      InRelease|Release|Release.gpg|Packages|Packages.gz|"$(basename "$deb")") ;;
      *) gh release delete-asset linux-apt "$old" --repo "$repo" --yes ;;
    esac
  done
  log "published; now commit updates/rpm and updates/linux to main, then check an apt upgrade"
  rebuild_site "$repo"
}

main "$@"
