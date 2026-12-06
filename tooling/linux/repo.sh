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
#   tooling/linux/repo.sh --index-from 0.7.6
#                                    ADR 0042's pause: only the apt and dnf indexes, made again
#                                    from that release's own packages on GitHub, so a copy not
#                                    yet on a paused release is offered that one (or, from the
#                                    paused release, a resume); tooling/pause-release says when

# shellcheck source-path=SCRIPTDIR
# shellcheck source=../lib.sh
. "$(cd "$(dirname "$0")" && pwd)/../lib.sh"

# ADR 0042: the apt and dnf indexes from <version>'s packages as its GitHub release carries
# them, signed; nothing else changes. The repository's .deb and index are then uploaded by
# tooling/linux/publish.sh --index-only, and updates/rpm is committed as after a release.
index_from() {
  local from="$1" key="$STEDDING_ROOT/tooling/linux/signing-key.sh" dist="$STEDDING_ROOT/dist/linux"
  local apt="$dist/apt" rpmdir="$STEDDING_ROOT/updates/rpm/x86_64" stage api names deb rpm
  [[ "$from" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || die "--index-from takes a release's version, such as 0.7.6"
  stage="$(mktemp -d)"
  # shellcheck disable=SC2064  # expand now
  trap "rm -rf '$stage'" EXIT
  api="https://api.github.com/repos/ysalitrynskyi/stedding-browser/releases/tags/v$from"
  names="$(curl -fsSL "$api" | python3 -I -c 'import json,sys; print("\n".join(a["name"] for a in json.load(sys.stdin)["assets"]))')" ||
    die "cannot read v$from's assets from GitHub"
  deb="$(grep -E '^stedding-stable_.*_amd64\.deb$' <<<"$names" | head -1)"
  rpm="$(grep -E '^stedding-stable-.*\.x86_64\.rpm$' <<<"$names" | head -1)"
  [ -n "$deb" ] && [ -n "$rpm" ] || die "v$from carries no .deb and .rpm"
  for f in "$deb" "$rpm"; do
    curl -fsSL -o "$stage/$f" "https://github.com/ysalitrynskyi/stedding-browser/releases/download/v$from/$f" ||
      die "cannot download $f"
  done
  log "apt: $apt, from v$from ($deb)"
  rm -rf "$apt" && mkdir -p "$apt"
  cp "$stage/$deb" "$apt/"
  (
    cd "$apt" || exit 1
    apt-ftparchive packages . > Packages
    gzip -9kn Packages
    apt-ftparchive \
      -o APT::FTPArchive::Release::Origin=Stedding \
      -o APT::FTPArchive::Release::Label=Stedding \
      -o APT::FTPArchive::Release::Description="Stedding $from" \
      -o APT::FTPArchive::Release::Architectures=amd64 \
      release . > Release
  )
  "$key" gpg --yes --clearsign --digest-algo SHA512 -o "$apt/InRelease" "$apt/Release"
  "$key" gpg --yes --armor --detach-sign --digest-algo SHA512 -o "$apt/Release.gpg" "$apt/Release"
  log "dnf: $rpmdir, from v$from ($rpm)"
  mkdir -p "$stage/rpm" && mv "$stage/$rpm" "$stage/rpm/"
  rm -rf "$rpmdir/repodata"
  mkdir -p "$rpmdir"
  createrepo_c --quiet --unique-md-filenames \
    --baseurl "https://github.com/ysalitrynskyi/stedding-browser/releases/download/v$from/" \
    --outputdir "$rpmdir" "$stage/rpm"
  "$key" gpg --yes --armor --detach-sign -o "$rpmdir/repodata/repomd.xml.asc" "$rpmdir/repodata/repomd.xml"
  log "indexes name v$from; next: tooling/linux/publish.sh --index-only <dist/linux>, then commit updates/rpm"
}

main() {
  is_linux || die "the repositories are made on Linux, where the key is"
  local key="$STEDDING_ROOT/tooling/linux/signing-key.sh" dist="$STEDDING_ROOT/dist/linux"
  local version deb rpm tarball appimage fpr apt="$dist/apt" rpmdir="$STEDDING_ROOT/updates/rpm/x86_64"
  for tool in apt-ftparchive createrepo_c rpmsign gpg; do
    command -v "$tool" >/dev/null || die "missing $tool: sudo apt-get install -y apt-utils createrepo-c rpm"
  done
  if [ "${1:-}" = --index-from ]; then
    index_from "${2:-}"
    return
  fi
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
