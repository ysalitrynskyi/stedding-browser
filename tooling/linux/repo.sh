#!/usr/bin/env bash
# Makes Stedding's Linux repositories from the packages in dist/linux/ (ADR 0039), signed
# with the key of tooling/linux/signing-key.sh, for x86_64 and, when the release has its
# ARM64 set (ADR 0041), ARM64 too:
#
#   apt  a flat repository: the .debs (amd64, and arm64), Packages, Packages.gz, Release,
#        InRelease and Release.gpg in dist/linux/apt/. They are the assets of the rolling
#        GitHub release "linux-apt", which apt.include names; tooling/linux/publish.sh
#        replaces them. Release names amd64, and arm64 (Architectures: amd64 arm64) once
#        there is an arm64 package or a copy that reads one.
#   dnf  repodata/ in updates/rpm/x86_64/ and updates/rpm/aarch64/ of this repository (read
#        from main on raw.githubusercontent.com; a package's repository file names the folder
#        of its own architecture), their packages found through xml:base on the version's own
#        GitHub release; repomd.xml is signed (repomd.xml.asc), and each .rpm itself too.
#   key  updates/linux/stedding.asc, the public key the rpm repository file names.
#   tar  each tarball's detached signature, <tarball>.asc beside it (ADR 0040), and each
#        AppImage's, <AppImage>.asc.
#
#   tooling/linux/repo.sh            after tooling/linux/package.sh (and package.sh --arm64),
#                                    with VERSION the release's
#   tooling/linux/repo.sh --index-from 0.7.6
#                                    ADR 0042's pause: only the apt and dnf indexes, made again
#                                    from that release's own packages on GitHub, so a copy not
#                                    yet on a paused release is offered that one (or, from the
#                                    paused release, a resume); tooling/pause-release says when.
#                                    Both architectures' when that release has both; from one
#                                    with x86_64 alone, ARM64 copies are offered nothing (an
#                                    aarch64 dnf index there is made empty) until a release
#                                    with ARM64 is indexed again

# shellcheck source-path=SCRIPTDIR
# shellcheck source=../lib.sh
. "$(cd "$(dirname "$0")" && pwd)/../lib.sh"

# The flat apt repository in $1 for the release $2, from the .debs that follow, signed.
# Release names arm64 beside amd64 when one of the .debs is for it, or when ARM64 copies are
# out there (dnf has an aarch64 index): an arm64 apt then reads an index with nothing new for
# it, where it would otherwise report a repository that does not support its architecture.
make_apt() {
  local apt="$1" release="$2" archs=amd64 f key="$STEDDING_ROOT/tooling/linux/signing-key.sh"
  shift 2
  for f in "$@"; do
    case "$f" in *_arm64.deb) archs="amd64 arm64" ;; esac
  done
  if [ -d "$STEDDING_ROOT/updates/rpm/aarch64/repodata" ]; then archs="amd64 arm64"; fi
  rm -rf "$apt" && mkdir -p "$apt"
  cp "$@" "$apt/"
  (
    cd "$apt" || exit 1
    apt-ftparchive packages . > Packages
    gzip -9kn Packages
    apt-ftparchive \
      -o APT::FTPArchive::Release::Origin=Stedding \
      -o APT::FTPArchive::Release::Label=Stedding \
      -o APT::FTPArchive::Release::Description="Stedding $release" \
      -o APT::FTPArchive::Release::Architectures="$archs" \
      release . > Release
  )
  "$key" gpg --yes --clearsign --digest-algo SHA512 -o "$apt/InRelease" "$apt/Release"
  "$key" gpg --yes --armor --detach-sign --digest-algo SHA512 -o "$apt/Release.gpg" "$apt/Release"
}

# dnf's index for one architecture, $1 (x86_64 or aarch64), in updates/rpm/$1: the .rpm $3,
# found through xml:base on the release v$2. Without an .rpm the index is empty and offers
# nothing. Signed.
make_dnf() {
  local rpmdir="$STEDDING_ROOT/updates/rpm/$1" release="$2" rpm="${3:-}" stage
  local key="$STEDDING_ROOT/tooling/linux/signing-key.sh"
  stage="$(mktemp -d)"
  if [ -n "$rpm" ]; then cp "$rpm" "$stage/"; fi
  rm -rf "$rpmdir/repodata"
  mkdir -p "$rpmdir"
  createrepo_c --quiet --unique-md-filenames \
    --baseurl "https://github.com/ysalitrynskyi/stedding-browser/releases/download/v$release/" \
    --outputdir "$rpmdir" "$stage"
  rm -rf "$stage"
  "$key" gpg --yes --armor --detach-sign -o "$rpmdir/repodata/repomd.xml.asc" "$rpmdir/repodata/repomd.xml"
}

# ADR 0042: the apt and dnf indexes from <version>'s packages as its GitHub release carries
# them, signed; nothing else changes. The repository's .debs and index are then uploaded by
# tooling/linux/publish.sh --index-only, and updates/rpm is committed as after a release.
index_from() {
  local from="$1" dist="$STEDDING_ROOT/dist/linux" stage api names deb rpm arm_deb arm_rpm f
  [[ "$from" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || die "--index-from takes a release's version, such as 0.7.6"
  stage="$(mktemp -d)"
  # shellcheck disable=SC2064  # expand now
  trap "rm -rf '$stage'" EXIT
  api="https://api.github.com/repos/ysalitrynskyi/stedding-browser/releases/tags/v$from"
  names="$(curl -fsSL "$api" | python3 -I -c 'import json,sys; print("\n".join(a["name"] for a in json.load(sys.stdin)["assets"]))')" ||
    die "cannot read v$from's assets from GitHub"
  deb="$(grep -E '^stedding-stable_.*_amd64\.deb$' <<<"$names" | head -1 || true)"
  rpm="$(grep -E '^stedding-stable-.*\.x86_64\.rpm$' <<<"$names" | head -1 || true)"
  [ -n "$deb" ] && [ -n "$rpm" ] || die "v$from carries no .deb and .rpm"
  # ARM64 (ADR 0041): from 0.7.8, an arm64 .deb and an aarch64 .rpm beside them.
  arm_deb="$(grep -E '^stedding-stable_.*_arm64\.deb$' <<<"$names" | head -1 || true)"
  arm_rpm="$(grep -E '^stedding-stable-.*\.aarch64\.rpm$' <<<"$names" | head -1 || true)"
  if [ -n "$arm_deb" ] || [ -n "$arm_rpm" ]; then
    [ -n "$arm_deb" ] && [ -n "$arm_rpm" ] || die "v$from carries one ARM64 package without the other"
  fi
  for f in "$deb" "$rpm" ${arm_deb:+"$arm_deb"} ${arm_rpm:+"$arm_rpm"}; do
    curl -fsSL -o "$stage/$f" "https://github.com/ysalitrynskyi/stedding-browser/releases/download/v$from/$f" ||
      die "cannot download $f"
  done
  log "apt: $dist/apt, from v$from ($deb${arm_deb:+, $arm_deb})"
  make_apt "$dist/apt" "$from" "$stage/$deb" ${arm_deb:+"$stage/$arm_deb"}
  log "dnf: updates/rpm/x86_64, from v$from ($rpm)"
  make_dnf x86_64 "$from" "$stage/$rpm"
  if [ -n "$arm_rpm" ]; then
    log "dnf: updates/rpm/aarch64, from v$from ($arm_rpm)"
    make_dnf aarch64 "$from" "$stage/$arm_rpm"
  elif [ -d "$STEDDING_ROOT/updates/rpm/aarch64/repodata" ]; then
    warn "v$from has no ARM64 packages: updates/rpm/aarch64 is made empty, so ARM64 copies are offered nothing until a release with ARM64 is indexed (a resume, or the next release)"
    make_dnf aarch64 "$from"
  fi
  log "indexes name v$from; next: tooling/linux/publish.sh --index-only <dist/linux>, then commit updates/rpm"
}

main() {
  is_linux || die "the repositories are made on Linux, where the key is"
  local key="$STEDDING_ROOT/tooling/linux/signing-key.sh" dist="$STEDDING_ROOT/dist/linux"
  local version deb rpm tarball appimage fpr apt="$dist/apt"
  for tool in apt-ftparchive createrepo_c rpmsign gpg; do
    command -v "$tool" >/dev/null || die "missing $tool: sudo apt-get install -y apt-utils createrepo-c rpm"
  done
  if [ "${1:-}" = --index-from ]; then
    index_from "${2:-}"
    return
  fi
  version="$(tr -d '[:space:]' < "$STEDDING_ROOT/VERSION")"
  # shellcheck disable=SC2012  # the names are the build's own
  deb="$(ls "$dist"/stedding-stable_*_amd64.deb 2>/dev/null | head -1 || true)"
  # shellcheck disable=SC2012
  rpm="$(ls "$dist"/stedding-stable-*.x86_64.rpm 2>/dev/null | head -1 || true)"
  [ -n "$deb" ] && [ -n "$rpm" ] || die "no packages in $dist; run tooling/linux/package.sh"
  tarball="$dist/stedding-$version-linux-x86_64.tar.xz"
  [ -f "$tarball" ] || die "no $(basename "$tarball"); run tooling/linux/package.sh"
  appimage="$dist/stedding-$version-x86_64.AppImage"
  [ -f "$appimage" ] && [ -f "$appimage.zsync" ] || die "no $(basename "$appimage") with its .zsync; run tooling/linux/package.sh"

  # ARM64 (ADR 0041): the same set at the .deb's own package version, whole, or none (a
  # release with x86_64 alone, as every one before 0.7.8). A set of another version, left
  # from an earlier run, is not this release's and is not read.
  local pkg arm=0 arm_deb arm_rpm arm_tarball arm_appimage f
  pkg="$(basename "$deb")"; pkg="${pkg#stedding-stable_}"; pkg="${pkg%_amd64.deb}"
  arm_deb="$dist/stedding-stable_${pkg}_arm64.deb"
  arm_rpm="$dist/stedding-stable-$pkg.aarch64.rpm"
  arm_tarball="$dist/stedding-$version-linux-arm64.tar.xz"
  arm_appimage="$dist/stedding-$version-aarch64.AppImage"
  for f in "$arm_deb" "$arm_rpm" "$arm_tarball" "$arm_appimage"; do
    if [ -f "$f" ]; then arm=1; fi
  done
  if [ "$arm" -eq 1 ]; then
    for f in "$arm_deb" "$arm_rpm" "$arm_tarball" "$arm_appimage" "$arm_appimage.zsync"; do
      [ -f "$f" ] || die "the ARM64 set of $version is not whole: no $(basename "$f"); run tooling/linux/package.sh --arm64"
    done
    log "ARM64: $(basename "$arm_deb"), $(basename "$arm_rpm"), $(basename "$arm_tarball"), $(basename "$arm_appimage")"
  else
    warn "no ARM64 set of $version ($pkg) in $dist: the repositories and SHA256SUMS hold x86_64 alone"
  fi
  fpr="$("$key" fingerprint)"
  [ -n "$fpr" ] || die "no signing key; tooling/linux/signing-key.sh create (once, on the release PC)"

  # Each .rpm carries its own signature (gpgcheck=1). rpmsign runs gpg; the passphrase
  # goes through a file in a private folder that is removed at once.
  local private rpms=("$rpm")
  if [ "$arm" -eq 1 ]; then rpms+=("$arm_rpm"); fi
  private="$(mktemp -d)"
  # shellcheck disable=SC2064  # expand now
  trap "rm -rf '$private'" EXIT
  "$key" passphrase-file "$private/p"
  rpmsign --addsign \
    --define "__gpg $(command -v gpg)" \
    --define "_gpg_name $fpr" \
    --define "_gpg_path ${STEDDING_LINUX_KEY_HOME:-$HOME/.stedding/linux-signing}/gnupg" \
    --define "_gpg_sign_cmd_extra_args --batch --pinentry-mode loopback --passphrase-file $private/p" \
    "${rpms[@]}" >/dev/null
  rm -f "$private/p"
  for f in "${rpms[@]}"; do
    rpm -qpi "$f" 2>/dev/null | matches -i "^Signature.*${fpr: -16}" ||
      rpm --checksig -v "$f" 2>/dev/null | matches -i "${fpr: -8}" ||
      die "the signature of $(basename "$f") does not name ${fpr: -16}: nothing is published unsigned"
  done
  local sums=("$(basename "$deb")" "$(basename "$rpm")" "$(basename "$tarball")" \
    "$(basename "$appimage")" "$(basename "$appimage").zsync")
  local signed=("$tarball" "$appimage")
  if [ "$arm" -eq 1 ]; then
    sums+=("$(basename "$arm_deb")" "$(basename "$arm_rpm")" "$(basename "$arm_tarball")" \
      "$(basename "$arm_appimage")" "$(basename "$arm_appimage").zsync")
    signed+=("$arm_tarball" "$arm_appimage")
  fi
  for f in "${signed[@]}"; do
    "$key" gpg --yes --armor --detach-sign -o "$f.asc" "$f"
  done
  (cd "$dist" && sha256sum "${sums[@]}" > SHA256SUMS)

  log "apt: $apt"
  if [ "$arm" -eq 1 ]; then
    make_apt "$apt" "$version" "$deb" "$arm_deb"
  else
    make_apt "$apt" "$version" "$deb"
  fi

  log "dnf: updates/rpm/x86_64 (packages from the v$version release)"
  make_dnf x86_64 "$version" "$rpm"
  if [ "$arm" -eq 1 ]; then
    log "dnf: updates/rpm/aarch64 (packages from the v$version release)"
    make_dnf aarch64 "$version" "$arm_rpm"
  elif [ -d "$STEDDING_ROOT/updates/rpm/aarch64/repodata" ]; then
    warn "updates/rpm/aarch64 stays on the last release with ARM64, and apt offers ARM64 copies nothing new: ADR 0041 ships ARM64 with every release"
  fi

  mkdir -p "$STEDDING_ROOT/updates/linux"
  "$key" public "$STEDDING_ROOT/updates/linux/stedding.asc"
  log "signed with $fpr; commit updates/rpm and updates/linux, publish dist/linux/apt as linux-apt"
}

main "$@"
