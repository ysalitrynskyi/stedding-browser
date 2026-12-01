#!/usr/bin/env bash
# Publishes Linux's part of a release (ADR 0039): the .deb and .rpm into the v<VERSION> release
# that tooling/publish-release made, and the apt repository's files as the assets of the
# rolling "linux-apt" release that installed packages read. Run where gh is signed in (the
# PC's Git Bash, or the Mac), after tooling/linux/package.sh and tooling/linux/repo.sh made
# and signed the files in WSL.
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

main() {
  local dir="" check=0 arg repo="ysalitrynskyi/stedding-browser"
  for arg in "$@"; do
    case "$arg" in
      --check) check=1 ;;
      -h|--help) sed -n '2,14p' "$0"; exit 0 ;;
      *) [ -z "$dir" ] || die "one <dir>"; dir="$arg" ;;
    esac
  done
  [ -n "$dir" ] && [ -d "$dir" ] || die "usage: tooling/linux/publish.sh <dist/linux dir> [--check]"
  command -v gh >/dev/null || die "gh is not installed here"

  local version tag deb rpm want_ver
  version="$(tr -d '[:space:]' < "$STEDDING_ROOT/VERSION")"
  tag="v$version"
  # The package version is the product's (linux X3): 0.7.5 on M158 is 158.7.5.999.
  [[ "$version" =~ ^([0-9]+)\.([0-9]+)\.([0-9]+)(-beta\.([0-9]+))?$ ]] || die "VERSION '$version'"
  want_ver="${CHROMIUM_TAG%%.*}.$((100 * BASH_REMATCH[1] + BASH_REMATCH[2])).${BASH_REMATCH[3]}.${BASH_REMATCH[5]:-999}"
  deb="$dir/stedding-stable_${want_ver}-1_amd64.deb"
  rpm="$dir/stedding-stable-${want_ver}-1.x86_64.rpm"
  [ -f "$deb" ] && [ -f "$rpm" ] || die "no packages for $version ($want_ver) in $dir"
  (cd "$dir" && sha256sum -c --quiet SHA256SUMS) || die "the packages do not match $dir/SHA256SUMS"
  local apt="$dir/apt" f
  for f in InRelease Release Release.gpg Packages Packages.gz "$(basename "$deb")"; do
    [ -f "$apt/$f" ] || die "the apt repository in $apt has no $f; run tooling/linux/repo.sh"
  done
  cmp -s "$deb" "$apt/$(basename "$deb")" || die "the apt repository holds another build of $(basename "$deb")"
  grep -q "^Filename: ./$(basename "$deb")$" "$apt/Packages" || die "Packages does not list $(basename "$deb")"

  local flags
  flags="$(gh release view "$tag" --repo "$repo" --json isDraft,isPrerelease \
    --jq '"\(.isDraft) \(.isPrerelease)"' 2>/dev/null)" ||
    die "$tag is not on GitHub yet: tooling/publish-release makes it (the Mac's or Windows' part)"
  [ "$flags" = "false false" ] || die "$tag is a draft or a pre-release ($flags); Linux joins only a published main release"

  log "$tag: $(basename "$deb"), $(basename "$rpm"), stedding-linux-SHA256SUMS"
  log "linux-apt: InRelease Release Release.gpg Packages Packages.gz $(basename "$deb")"
  if [ "$check" -eq 1 ]; then
    log "--check: nothing published"
    return 0
  fi

  local sums
  sums="$(mktemp -d)/stedding-linux-SHA256SUMS"
  cp "$dir/SHA256SUMS" "$sums"
  gh release upload "$tag" --repo "$repo" --clobber "$deb" "$rpm" "$sums" || die "upload to $tag failed"

  if ! gh release view linux-apt --repo "$repo" >/dev/null 2>&1; then
    gh release create linux-apt --repo "$repo" --prerelease --latest=false --target main \
      --title "Stedding for Linux: the apt repository" \
      --notes "The apt repository that Stedding's .deb adds when it is installed (ADR 0039). Its files change with every release; install Stedding from the latest release instead of from here." ||
      die "could not create linux-apt"
  fi
  local old
  for old in $(gh release view linux-apt --repo "$repo" --json assets --jq '.assets[].name'); do
    case "$old" in
      InRelease|Release|Release.gpg|Packages|Packages.gz|"$(basename "$deb")") ;;
      *) gh release delete-asset linux-apt "$old" --repo "$repo" --yes ;;
    esac
  done
  gh release upload linux-apt --repo "$repo" --clobber \
    "$apt/$(basename "$deb")" "$apt/Packages" "$apt/Packages.gz" "$apt/Release" \
    "$apt/Release.gpg" "$apt/InRelease" || die "upload to linux-apt failed"
  log "published; now commit updates/rpm and updates/linux to main, then check an apt upgrade"
}

main "$@"
