#!/usr/bin/env bash
# Builds Stedding's Linux packages, a .deb and an .rpm, from out/linux-release (ADR 0039):
# Chromium's own installer targets (chrome/installer/linux), with the package's name, menu
# entry, icons and signing key that the series and tooling/apply-branding put in the tree.
# The packages add Stedding's apt or dnf repository on install, so the package system
# updates them (ADR 0023). A tarball of the .deb's files comes with them, and an AppImage
# of the same files (ADR 0040). They land in dist/linux/ of this repository, with a
# SHA256SUMS.
#
#   tooling/linux/package.sh                  build chrome, both packages, the tarball and
#                                             the AppImage
#   tooling/linux/package.sh --no-build       package what out/linux-release already holds
#   tooling/linux/package.sh --tarball <deb>  only the tarball, from that .deb, into dist/linux
#   tooling/linux/package.sh --appimage <deb> only the AppImage, from that .deb
#   tooling/linux/package.sh --arm64 <side version>
#                                             the ARM64 test build's tarball (BACKLOG S-404),
#                                             from out/linux-arm64-release, into
#                                             dist/linux-arm64, named for tooling/publish-side
#
# The AppImage needs AppImage's own tools in $STEDDING_APPIMAGE_TOOLS (default
# ~/appimage-tools): appimagetool-x86_64.AppImage and runtime-x86_64, from the
# AppImage/appimagetool and AppImage/type2-runtime releases on GitHub, and zsyncmake (the
# zsync package) for the file AppImage updaters read.
#
# Run tooling/build-chromium linux-release first or let this build; both write chrome/VERSION.

# shellcheck source-path=SCRIPTDIR
# shellcheck source=../lib.sh
. "$(cd "$(dirname "$0")" && pwd)/../lib.sh"

main() {
  is_linux || die "the packages are built on Linux (docs/HANDOFF.md, \"The Linux build\")"
  require_supported_host
  add_depot_tools_to_path
  local build=1 out="out/linux-release" dist="$STEDDING_ROOT/dist/linux"
  case "${1:-}" in
    --tarball)
      [ -f "${2:-}" ] || die "usage: tooling/linux/package.sh --tarball <.deb>"
      mkdir -p "$dist"
      rm -f "$dist"/stedding-*-linux-x86_64.tar.xz*
      local base
      base="$dist/stedding-$(tr -d '[:space:]' < "$STEDDING_ROOT/VERSION")-linux-x86_64"
      make_tarball "$2" "$base"
      log "made $base.tar.xz; tooling/linux/repo.sh signs it and writes SHA256SUMS"
      return 0 ;;
    --no-build) build=0 ;;
    --appimage)
      [ -f "${2:-}" ] || die "usage: tooling/linux/package.sh --appimage <.deb>"
      mkdir -p "$dist"
      rm -f "$dist"/stedding-*-x86_64.AppImage*
      make_appimage "$2" "$dist/stedding-$(tr -d '[:space:]' < "$STEDDING_ROOT/VERSION")-x86_64.AppImage"
      log "made the AppImage; tooling/linux/repo.sh signs it and writes SHA256SUMS"
      return 0 ;;
    --arm64)
      [ -n "${2:-}" ] || die "usage: tooling/linux/package.sh --arm64 <side version>, as tooling/publish-side takes it"
      # This VERSION and one more number, so the site's label is the build's.
      case "$2" in
        "$(tr -d '[:space:]' < "$STEDDING_ROOT/VERSION")".*) ;;
        *) die "side version $2 does not start with VERSION ($(tr -d '[:space:]' < "$STEDDING_ROOT/VERSION"))." ;;
      esac
      package_arm64 "$2"
      return 0 ;;
    -h|--help) sed -n '2,24p' "$0"; exit 0 ;;
    "") ;;
    *) die "unknown argument: $1" ;;
  esac
  [ -d "$CHROMIUM_SRC/$out" ] || die "no $out; run tooling/build-chromium linux-release first"

  # The repositories the installed package adds (linux X4). apt.include names the apt one
  # itself; these feed the legacy-list migration and the rpm repository file.
  export REPOCONFIG="deb [arch=amd64] https://github.com/ysalitrynskyi/stedding-browser/releases/download/linux-apt/ ./"
  export RPM_REPOCONFIG="https://raw.githubusercontent.com/ysalitrynskyi/stedding-browser/main/updates/rpm"
  # Compressed as an official build's packages are (xz -9); Chromium leaves a developer
  # build's packages uncompressed, four times the size.
  export STEDDING_PACKAGE_XZ=1

  if [ "$build" -eq 1 ]; then
    "$STEDDING_ROOT/tooling/build-chromium" linux-release chrome --budget 0
  fi
  cd "$CHROMIUM_SRC" || die "cannot enter $CHROMIUM_SRC"
  log "packaging: chrome/installer/linux stable_deb and stable_rpm"
  autoninja -C "$out" chrome/installer/linux:stable_deb chrome/installer/linux:stable_rpm

  mkdir -p "$dist"
  local version deb rpm
  version="$(sed -n 's/^MAJOR=//p; s/^MINOR=//p; s/^BUILD=//p; s/^PATCH=//p' chrome/VERSION | paste -sd. -)"
  # shellcheck disable=SC2012  # the names are the build's own
  deb="$(ls -t "$out"/stedding-stable_"$version"-*_amd64.deb 2>/dev/null | head -1 || true)"
  # shellcheck disable=SC2012
  rpm="$(ls -t "$out"/stedding-stable-"$version"-*.x86_64.rpm 2>/dev/null | head -1 || true)"
  [ -n "$deb" ] && [ -n "$rpm" ] || die "no package for $version in $out"
  rm -f "$dist"/stedding-stable* "$dist"/stedding-*-linux-x86_64.tar.xz* "$dist"/stedding-*-x86_64.AppImage*
  cp "$deb" "$rpm" "$dist/"
  local product
  product="$(tr -d '[:space:]' < "$STEDDING_ROOT/VERSION")"
  make_tarball "$deb" "$dist/stedding-$product-linux-x86_64"
  make_appimage "$deb" "$dist/stedding-$product-x86_64.AppImage"
  (cd "$dist" && sha256sum stedding-stable* stedding-*-linux-x86_64.tar.xz stedding-*-x86_64.AppImage > SHA256SUMS)
  log "packages for $product ($version):"
  (cd "$dist" && stat -c '    %s  %n' stedding-stable* stedding-*-linux-x86_64.tar.xz stedding-*-x86_64.AppImage*) >&2
}

# The tarball (linux X15): what the .deb installs in /opt/stedding, in one folder that runs from
# wherever it is unpacked, for systems with neither apt nor dnf. It adds no repository and does
# not update itself, so the .deb's repository job (cron/) stays out, and so do its AppArmor
# profile and GNOME's default-browser entry, which name /opt/stedding. Its chrome-sandbox is an ordinary file: only root can make
# it the setuid helper that Ubuntu 23.10 and later need, where AppArmor denies user namespaces
# to programs without a profile (docs/INSTALL.md, "The tarball"). Files are stored as root's,
# sorted, with the .deb's time, so the same .deb makes the same archive.
make_tarball() {
  local deb="$1" base="$2" arch="${3:-x86_64}" name stage
  name="$(basename "$base")"
  command -v dpkg-deb >/dev/null || die "missing dpkg-deb"
  stage="$(mktemp -d)"
  dpkg-deb -x "$deb" "$stage/root"
  [ -x "$stage/root/opt/stedding/stedding" ] || { rm -rf "$stage"; die "$deb has no /opt/stedding/stedding"; }
  mv "$stage/root/opt/stedding" "$stage/$name"
  rm -rf "$stage/$name/cron" "$stage/$name/apparmor.d" "$stage/$name/default-app-block"
  chmod 0755 "$stage/$name/chrome-sandbox"
  sed "s/(x86_64)/($arch)/" "$STEDDING_ROOT/tooling/linux/tarball-README" > "$stage/$name/README"
  tar -C "$stage" --sort=name --owner=0 --group=0 --numeric-owner \
    --mtime="@$(stat -c %Y "$deb")" -cf - "$name" | xz -T0 -9 > "$base.tar.xz" ||
    { rm -rf "$stage"; die "could not make $base.tar.xz"; }
  rm -rf "$stage"
}

# The ARM64 test build (BACKLOG S-404; PLAN.md decision 36): the .deb made from
# out/linux-arm64-release, cross-compiled on the x64 PC, turned into a tarball like the x64 one
# and named for a side release (ADR 0031), Stedding-side-linux-arm64-<side version>.tar.xz.
# The .deb itself is not shipped: it would add the x64 repository. Nobody here has run it on
# an ARM computer; its notes say so.
package_arm64() {
  local side="$1" out="out/linux-arm64-release" dist="$STEDDING_ROOT/dist/linux-arm64" version deb
  [ -d "$CHROMIUM_SRC/$out" ] || die "no $out; run tooling/build-chromium linux-arm64-release chrome first"
  export STEDDING_PACKAGE_XZ=1
  cd "$CHROMIUM_SRC" || die "cannot enter $CHROMIUM_SRC"
  log "packaging: chrome/installer/linux stable_deb for arm64"
  autoninja -C "$out" chrome/installer/linux:stable_deb
  version="$(sed -n 's/^MAJOR=//p; s/^MINOR=//p; s/^BUILD=//p; s/^PATCH=//p' chrome/VERSION | paste -sd. -)"
  # shellcheck disable=SC2012  # the names are the build's own
  deb="$(ls -t "$out"/stedding-stable_"$version"-*_arm64.deb 2>/dev/null | head -1 || true)"
  [ -n "$deb" ] || die "no arm64 package for $version in $out"
  mkdir -p "$dist"
  rm -f "$dist"/Stedding-side-linux-arm64-*
  make_tarball "$deb" "$dist/Stedding-side-linux-arm64-$side" ARM64
  log "made $dist/Stedding-side-linux-arm64-$side.tar.xz ($version); tooling/publish-side linux-arm64 $side publishes it"
}

# The AppImage (linux X16): the same files as the tarball in one file that runs where it is,
# started by tooling/linux/AppRun, which refuses to run where Chromium's sandbox cannot (the
# image is mounted nosuid, so only the user-namespace sandbox can work in it). It carries
# where its next version is (a zsync file on the latest release), for AppImage's updaters;
# Stedding itself does not update it. Its profile is ~/.config/stedding, as every Linux
# format's is.
make_appimage() {
  local deb="$1" out="$2" tools="${STEDDING_APPIMAGE_TOOLS:-$HOME/appimage-tools}" stage app
  [ -x "$tools/appimagetool-x86_64.AppImage" ] && [ -f "$tools/runtime-x86_64" ] ||
    die "no appimagetool-x86_64.AppImage and runtime-x86_64 in $tools (see the top of this file)"
  command -v zsyncmake >/dev/null || die "missing zsyncmake (the zsync package): AppImage updaters need its file"
  stage="$(mktemp -d)"
  app="$stage/Stedding.AppDir"
  dpkg-deb -x "$deb" "$stage/root"
  [ -x "$stage/root/opt/stedding/stedding" ] || { rm -rf "$stage"; die "$deb has no /opt/stedding/stedding"; }
  mkdir -p "$app/opt"
  mv "$stage/root/opt/stedding" "$app/opt/stedding"
  rm -rf "$app/opt/stedding/cron" "$app/opt/stedding/apparmor.d" "$app/opt/stedding/default-app-block"
  # The image is mounted nosuid: the setuid bit would do nothing there.
  chmod 0755 "$app/opt/stedding/chrome-sandbox"
  # The .deb's menu entry, run by the AppImage's own name, as AppImage's desktop
  # integration expects; its icon beside it.
  sed -e 's|^Exec=/usr/bin/stedding-stable|Exec=stedding|' \
    "$stage/root/usr/share/applications/stedding.desktop" > "$app/stedding.desktop"
  cp "$app/opt/stedding/product_logo_256.png" "$app/stedding.png"
  ln -s stedding.png "$app/.DirIcon"
  install -m 0755 "$STEDDING_ROOT/tooling/linux/AppRun" "$app/AppRun"
  rm -f "$out" "$out.zsync"
  (cd "$(dirname "$out")" && ARCH=x86_64 APPIMAGE_EXTRACT_AND_RUN=1 \
    "$tools/appimagetool-x86_64.AppImage" --no-appstream \
      --runtime-file "$tools/runtime-x86_64" \
      --updateinformation "gh-releases-zsync|ysalitrynskyi|stedding-browser|latest|stedding-*-x86_64.AppImage.zsync" \
      "$app" "$(basename "$out")") >&2 ||
    { rm -rf "$stage"; die "appimagetool could not make $out"; }
  rm -rf "$stage"
  [ -f "$out" ] && [ -f "$out.zsync" ] || die "appimagetool made no $(basename "$out") with its .zsync"
}

main "$@"
