#!/usr/bin/env bash
# Publishes Linux's part of a release (ADR 0039): the .deb, the .rpm, the signed tarball and
# the signed AppImage with its .zsync (ADR 0040), for x86_64 and, when the release has them,
# for ARM64 (ADR 0041: the arm64 .deb, the aarch64 .rpm, the arm64 tarball and the aarch64
# AppImage; only once the ARM check has passed, tooling/arm-check), into the v<VERSION>
# release that tooling/publish-release made, and the apt
# repository's files, both architectures' .debs among them, as the assets of the rolling
# "linux-apt" release that installed packages read. Run on the Mac, where gh is signed in,
# with dist/linux copied over, after tooling/linux/package.sh (and package.sh --arm64) and
# tooling/linux/repo.sh made and signed the files in WSL. Not from the PC's Git Bash: its gpg
# fails the InRelease check below, and the WSL path is not a directory there (2026-12-02).
#
#   tooling/linux/publish.sh <dir> --check    what it would publish; touches nothing
#   tooling/linux/publish.sh <dir>            publish
#   tooling/linux/publish.sh <dir> --index-only
#                                             ADR 0042's pause or resume: the apt repository
#                                             alone, as tooling/linux/repo.sh --index-from made it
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
  fpr="$(gpg --homedir "$home" --batch --with-colons --list-keys | awk -F: '/^fpr:/ && !n++ {print $10}')"
  gpg --homedir "$home" --batch --status-fd 1 --verify "$apt/InRelease" 2>/dev/null |
    matches "^\[GNUPG:\] VALIDSIG $fpr " || die "InRelease is not signed with $fpr"
  gpg --homedir "$home" --batch --status-fd 1 --verify "$apt/Release.gpg" "$apt/Release" 2>/dev/null |
    matches "^\[GNUPG:\] VALIDSIG $fpr " || die "Release.gpg is not a signature of Release by $fpr"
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
  fpr="$(gpg --homedir "$home" --batch --with-colons --list-keys | awk -F: '/^fpr:/ && !n++ {print $10}')"
  gpg --homedir "$home" --batch --status-fd 1 --verify "$tarball.asc" "$tarball" 2>/dev/null |
    matches "^\[GNUPG:\] VALIDSIG $fpr " || { rm -rf "$home"; die "$(basename "$tarball").asc is not a signature of it by $fpr"; }
  rm -rf "$home"
  log "$(basename "$tarball").asc signed with $fpr"
}

# The apt repository in $1 holds the .debs named after it, each listed in Packages, and no
# other; Release names arm64 when one of them is for it.
check_apt_holds() {
  local apt="$1" f name arm=0
  shift
  for f in InRelease Release Release.gpg Packages Packages.gz "$@"; do
    [ -f "$apt/$f" ] || die "the apt repository in $apt has no $f; run tooling/linux/repo.sh"
  done
  for name in "$@"; do
    grep -q "^Filename: ./$name$" "$apt/Packages" || die "Packages does not list $name"
    case "$name" in *_arm64.deb) arm=1 ;; esac
  done
  for f in "$apt"/stedding-stable_*.deb; do
    [ -f "$f" ] || continue
    case " $* " in
      *" $(basename "$f") "*) ;;
      *) die "the apt repository holds $(basename "$f"), which this release does not carry; run tooling/linux/repo.sh again" ;;
    esac
  done
  if [ "$arm" -eq 1 ]; then
    grep -qE '^Architectures:(.* )?arm64( |$)' "$apt/Release" ||
      die "Release does not name arm64 beside amd64; run tooling/linux/repo.sh again"
  fi
}

# The apt repository's files as the assets of linux-apt, in the order that keeps it whole for
# an apt run at any moment: the new packages beside the old ones first (the old index still
# names the old packages, which stay), then the index, the signed Release files last; the old
# packages go only once the new index is up. Between the index and InRelease (seconds) an
# update reports a mismatch and the next one succeeds; a failure part way leaves the old
# packages there. $1: the repository folder, $2: owner/name, then the .debs' names.
upload_apt() {
  local apt="$1" repo="$2" name old paths=()
  shift 2
  for name in "$@"; do paths+=("$apt/$name"); done
  "$STEDDING_ROOT/tooling/upload-assets" "$repo" linux-apt "${paths[@]}" ||
    die "upload of $* to linux-apt failed; the repository is as it was"
  "$STEDDING_ROOT/tooling/upload-assets" "$repo" linux-apt \
    "$apt/Packages" "$apt/Packages.gz" "$apt/Release" "$apt/Release.gpg" "$apt/InRelease" ||
    die "upload of the index to linux-apt failed part way; run tooling/linux/publish.sh again"
  for old in $(gh release view linux-apt --repo "$repo" --json assets --jq '.assets[].name'); do
    case " InRelease Release Release.gpg Packages Packages.gz $* " in
      *" $old "*) ;;
      *) gh release delete-asset linux-apt "$old" --repo "$repo" --yes ;;
    esac
  done
}

# ADR 0041, point 4, for the index alone: its ARM64 .deb is the one that its release carries,
# where main() below put it once the ARM check had passed. $1: the repository folder, $2:
# owner/name, $3: the .deb. The release is the one repo.sh names in Release.
check_arm_released() {
  local apt="$1" repo="$2" arm_deb="$3" release released
  release="$(sed -n 's/^Description: Stedding //p' "$apt/Release")"
  [ -n "$release" ] || die "Release does not say which release it is of; run tooling/linux/repo.sh --index-from <version>"
  released="$(gh release view "v$release" --repo "$repo" --json assets \
    --jq ".assets[] | select(.name == \"$arm_deb\") | .digest")" ||
    die "REFUSED: GitHub could not be asked whether v$release carries $arm_deb; run this again"
  [ "$released" = "sha256:$(sha256sum "$apt/$arm_deb" | cut -d' ' -f1)" ] ||
    die "REFUSED: v$release does not carry this $arm_deb. --index-only puts up what a release already carries (tooling/linux/repo.sh --index-from); a new release's ARM64 packages go up without --index-only, after the ARM check (tooling/arm-check passed $release)"
}

publish_index() {
  local apt="$1" repo="$2" check="$3" deb arm_deb
  # shellcheck disable=SC2012  # the names are the build's own
  deb="$(cd "$apt" && ls stedding-stable_*_amd64.deb 2>/dev/null | head -1 || true)"
  # shellcheck disable=SC2012
  arm_deb="$(cd "$apt" && ls stedding-stable_*_arm64.deb 2>/dev/null | head -1 || true)"
  [ -n "$deb" ] || die "no .deb in $apt; run tooling/linux/repo.sh --index-from <version>"
  check_apt_holds "$apt" "$deb" ${arm_deb:+"$arm_deb"}
  check_apt_signed "$apt"
  if [ -n "$arm_deb" ]; then check_arm_released "$apt" "$repo" "$arm_deb"; fi
  log "linux-apt: $deb${arm_deb:+ and $arm_deb} with their index"
  [ "$check" -eq 0 ] || { log "--check: nothing published"; return 0; }
  upload_apt "$apt" "$repo" "$deb" ${arm_deb:+"$arm_deb"}
  log "the apt repository offers $deb${arm_deb:+ and $arm_deb}; commit updates/rpm to main for dnf"
}

main() {
  local dir="" check=0 index_only=0 arg repo="ysalitrynskyi/stedding-browser"
  for arg in "$@"; do
    case "$arg" in
      --check) check=1 ;;
      --index-only) index_only=1 ;;
      -h|--help) sed -n '2,21p' "$0"; exit 0 ;;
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

  # ARM64 (ADR 0041): the same set, whole, at the same versions, or none (x86_64 alone, as
  # every release before 0.7.8).
  local arm=0 arm_deb arm_rpm arm_tarball arm_appimage f
  arm_deb="$dir/stedding-stable_${want_ver}-1_arm64.deb"
  arm_rpm="$dir/stedding-stable-${want_ver}-1.aarch64.rpm"
  arm_tarball="$dir/stedding-$version-linux-arm64.tar.xz"
  arm_appimage="$dir/stedding-$version-aarch64.AppImage"
  for f in "$arm_deb" "$arm_rpm" "$arm_tarball" "$arm_appimage"; do
    if [ -f "$f" ]; then arm=1; fi
  done
  if [ "$arm" -eq 1 ]; then
    for f in "$arm_deb" "$arm_rpm" "$arm_tarball" "$arm_tarball.asc" \
        "$arm_appimage" "$arm_appimage.asc" "$arm_appimage.zsync"; do
      [ -f "$f" ] || die "the ARM64 set in $dir is not whole: no $(basename "$f"); run tooling/linux/package.sh --arm64 and repo.sh"
    done
    for f in "$arm_deb" "$arm_rpm" "$arm_tarball" "$arm_appimage"; do
      grep -q " $(basename "$f")$" "$dir/SHA256SUMS" || die "SHA256SUMS does not list $(basename "$f")"
    done
    grep -q "^URL: $(basename "$arm_appimage")$" "$arm_appimage.zsync" ||
      die "$(basename "$arm_appimage").zsync does not name $(basename "$arm_appimage")"
    # ADR 0041, point 4: not before an ARM machine has run it. The tool says itself what to run.
    python3 -I "$STEDDING_ROOT/tooling/arm-check" passed "$version" --repo "$repo" \
      --file "$arm_rpm" --file "$arm_tarball" --file "$arm_appimage" >&2 ||
      die "$version's ARM64 set is not published, nor anything else of $version's"
  else
    warn "no ARM64 set for $version ($want_ver) in $dir: this release carries x86_64 alone"
  fi

  local apt="$dir/apt" debs=("$deb")
  if [ "$arm" -eq 1 ]; then debs+=("$arm_deb"); fi
  for f in "${debs[@]}"; do
    [ -f "$apt/$(basename "$f")" ] || die "the apt repository in $apt has no $(basename "$f"); run tooling/linux/repo.sh"
    cmp -s "$f" "$apt/$(basename "$f")" || die "the apt repository holds another build of $(basename "$f")"
  done
  if [ "$arm" -eq 1 ]; then
    check_apt_holds "$apt" "$(basename "$deb")" "$(basename "$arm_deb")"
  else
    check_apt_holds "$apt" "$(basename "$deb")"
  fi
  check_apt_signed "$apt"
  check_file_signed "$tarball"
  check_file_signed "$appimage"
  if [ "$arm" -eq 1 ]; then
    check_file_signed "$arm_tarball"
    check_file_signed "$arm_appimage"
  fi

  local flags
  flags="$(gh release view "$tag" --repo "$repo" --json isDraft,isPrerelease \
    --jq '"\(.isDraft) \(.isPrerelease)"' 2>/dev/null)" ||
    die "$tag is not on GitHub yet: tooling/publish-release makes it (the Mac's or Windows' part)"
  [ "$flags" = "false false" ] || die "$tag is a draft or a pre-release ($flags); Linux joins only a published main release"

  log "$tag: $(basename "$deb"), $(basename "$rpm"), $(basename "$tarball") and .asc, $(basename "$appimage") with .asc and .zsync, stedding-linux-SHA256SUMS"
  if [ "$arm" -eq 1 ]; then
    log "$tag, ARM64: $(basename "$arm_deb"), $(basename "$arm_rpm"), $(basename "$arm_tarball") and .asc, $(basename "$arm_appimage") with .asc and .zsync"
  fi
  log "linux-apt: InRelease Release Release.gpg Packages Packages.gz $(for f in "${debs[@]}"; do printf '%s ' "$(basename "$f")"; done)"
  if [ "$check" -eq 1 ]; then
    log "--check: nothing published"
    return 0
  fi

  # The website fails its build when a release's notes name a file with another SHA-256
  # than GitHub's digest of it (stedding.dev's checksumOf): a line of the notes naming one
  # of these files must carry this file's hash, or nothing is uploaded.
  local body h hashed=("$deb" "$rpm" "$tarball" "$appimage")
  if [ "$arm" -eq 1 ]; then hashed+=("$arm_deb" "$arm_rpm" "$arm_tarball" "$arm_appimage"); fi
  body="$(gh release view "$tag" --repo "$repo" --json body --jq .body)"
  for f in "${hashed[@]}"; do
    h="$(sha256sum "$f" | cut -d' ' -f1)"
    if grep -F "$(basename "$f")" <<<"$body" | grep -Eo '\b[0-9a-f]{64}\b' | matches -v -x "$h"; then
      die "the notes of $tag name $(basename "$f") with another SHA-256 than this file's ($h): correct the notes first"
    fi
  done

  local sums uploads=("$deb" "$rpm" "$tarball" "$tarball.asc" "$appimage" "$appimage.asc" "$appimage.zsync")
  if [ "$arm" -eq 1 ]; then
    uploads+=("$arm_deb" "$arm_rpm" "$arm_tarball" "$arm_tarball.asc" \
      "$arm_appimage" "$arm_appimage.asc" "$arm_appimage.zsync")
  fi
  sums="$(mktemp -d)/stedding-linux-SHA256SUMS"
  cp "$dir/SHA256SUMS" "$sums"
  "$STEDDING_ROOT/tooling/upload-assets" "$repo" "$tag" "${uploads[@]}" "$sums" ||
    die "upload to $tag failed; run this again"

  if ! gh release view linux-apt --repo "$repo" >/dev/null 2>&1; then
    gh release create linux-apt --repo "$repo" --prerelease --latest=false --target main \
      --title "Stedding for Linux: the apt repository" \
      --notes "The apt repository that Stedding's .deb adds when it is installed (ADR 0039). Its files change with every release; install Stedding from the latest release instead of from here." ||
      die "could not create linux-apt"
  fi
  if [ "$arm" -eq 1 ]; then
    upload_apt "$apt" "$repo" "$(basename "$deb")" "$(basename "$arm_deb")"
  else
    upload_apt "$apt" "$repo" "$(basename "$deb")"
  fi
  log "published; now commit updates/rpm and updates/linux to main, then check an apt upgrade"
  rebuild_site "$repo"
}

main "$@"
