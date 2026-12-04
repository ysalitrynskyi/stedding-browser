#!/usr/bin/env bash
# Makes Stedding's Linux repositories from the packages in dist/linux/ (ADR 0039), signed
# with the key of tooling/linux/signing-key.sh:
#
#   apt  a flat repository: the .deb, Packages, Packages.gz, Release, InRelease and
#        Release.gpg in dist/linux/apt/. They are the assets of the rolling GitHub release
#        "linux-apt", which apt.include names; tooling/publish-release replaces them.
#   dnf  repodata/ in updates/rpm/x86_64/ of this repository (read from main on
#        raw.githubusercontent.com), its packages found through xml:base on the version's
#        own GitHub release; repomd.xml is signed (repomd.xml.asc), and the .rpm itself too.
#   key  updates/linux/stedding.asc, the public key the rpm repository file names.
#   tar  the tarball's detached signature, <tarball>.asc beside it (ADR 0040), and the
#        AppImage's, <AppImage>.asc.
#
#   tooling/linux/repo.sh            after tooling/linux/package.sh, with VERSION the release's

# shellcheck source-path=SCRIPTDIR
# shellcheck source=../lib.sh
. "$(cd "$(dirname "$0")" && pwd)/../lib.sh"

main() {
  is_linux || die "the repositories are made on Linux, where the key is"
  local key="$STEDDING_ROOT/tooling/linux/signing-key.sh" dist="$STEDDING_ROOT/dist/linux"
  local version deb rpm tarball appimage fpr apt="$dist/apt" rpmdir="$STEDDING_ROOT/updates/rpm/x86_64"
  for tool in apt-ftparchive createrepo_c rpmsign gpg; do
    command -v "$tool" >/dev/null || die "missing $tool: sudo apt-get install -y apt-utils createrepo-c rpm"
  done
  version="$(tr -d '[:space:]' < "$STEDDING_ROOT/VERSION")"
  # shellcheck disable=SC2012  # the names are the build's own
  deb="$(ls "$dist"/stedding-stable_*_amd64.deb 2>/dev/null | head -1)"
  # shellcheck disable=SC2012
  rpm="$(ls "$dist"/stedding-stable-*.x86_64.rpm 2>/dev/null | head -1)"
  [ -n "$deb" ] && [ -n "$rpm" ] || die "no packages in $dist; run tooling/linux/package.sh"
  tarball="$dist/stedding-$version-linux-x86_64.tar.xz"
  [ -f "$tarball" ] || die "no $(basename "$tarball"); run tooling/linux/package.sh"
  appimage="$dist/stedding-$version-x86_64.AppImage"
  [ -f "$appimage" ] && [ -f "$appimage.zsync" ] || die "no $(basename "$appimage") with its .zsync; run tooling/linux/package.sh"
  fpr="$("$key" fingerprint)"
  [ -n "$fpr" ] || die "no signing key; tooling/linux/signing-key.sh create (once, on the release PC)"

  # The .rpm carries its own signature (gpgcheck=1). rpmsign runs gpg; the passphrase
  # goes through a file in a private folder that is removed at once.
  local private
  private="$(mktemp -d)"
  # shellcheck disable=SC2064  # expand now
  trap "rm -rf '$private'" EXIT
  "$key" passphrase-file "$private/p"
  rpmsign --addsign \
    --define "__gpg $(command -v gpg)" \
    --define "_gpg_name $fpr" \
    --define "_gpg_path ${STEDDING_LINUX_KEY_HOME:-$HOME/.stedding/linux-signing}/gnupg" \
    --define "_gpg_sign_cmd_extra_args --batch --pinentry-mode loopback --passphrase-file $private/p" \
    "$rpm" >/dev/null
  rm -f "$private/p"
  rpm -qpi "$rpm" 2>/dev/null | grep -qi "^Signature.*${fpr: -16}" ||
    rpm --checksig -v "$rpm" 2>/dev/null | grep -qi "${fpr: -8}" ||
    die "the rpm's signature does not name ${fpr: -16}: nothing is published unsigned"
  "$key" gpg --yes --armor --detach-sign -o "$tarball.asc" "$tarball"
  "$key" gpg --yes --armor --detach-sign -o "$appimage.asc" "$appimage"
  (cd "$dist" && sha256sum stedding-stable* "$(basename "$tarball")" "$(basename "$appimage")" \
    "$(basename "$appimage").zsync" > SHA256SUMS)

  log "apt: $apt"
  rm -rf "$apt" && mkdir -p "$apt"
  cp "$deb" "$apt/"
  (
    cd "$apt" || exit 1
    apt-ftparchive packages . > Packages
    gzip -9kn Packages
    apt-ftparchive \
      -o APT::FTPArchive::Release::Origin=Stedding \
      -o APT::FTPArchive::Release::Label=Stedding \
      -o APT::FTPArchive::Release::Description="Stedding $version" \
      -o APT::FTPArchive::Release::Architectures=amd64 \
      release . > Release
  )
  "$key" gpg --yes --clearsign --digest-algo SHA512 -o "$apt/InRelease" "$apt/Release"
  "$key" gpg --yes --armor --detach-sign --digest-algo SHA512 -o "$apt/Release.gpg" "$apt/Release"

  log "dnf: $rpmdir (packages from the v$version release)"
  local stage
  stage="$(mktemp -d)"
  cp "$rpm" "$stage/"
  rm -rf "$rpmdir/repodata"
  mkdir -p "$rpmdir"
  createrepo_c --quiet --unique-md-filenames \
    --baseurl "https://github.com/ysalitrynskyi/stedding-browser/releases/download/v$version/" \
    --outputdir "$rpmdir" "$stage"
  rm -rf "$stage"
  "$key" gpg --yes --armor --detach-sign -o "$rpmdir/repodata/repomd.xml.asc" "$rpmdir/repodata/repomd.xml"

  mkdir -p "$STEDDING_ROOT/updates/linux"
  "$key" public "$STEDDING_ROOT/updates/linux/stedding.asc"
  log "signed with $fpr; commit updates/rpm and updates/linux, publish dist/linux/apt as linux-apt"
}

main "$@"
