#!/usr/bin/env bash
# Builds Stedding's Linux packages, a .deb and an .rpm, from out/linux-release (ADR 0039):
# Chromium's own installer targets (chrome/installer/linux), with the package's name, menu
# entry, icons and signing key that the series and tooling/apply-branding put in the tree.
# The packages add Stedding's apt or dnf repository on install, so the package system
# updates them (ADR 0023). A tarball of the .deb's files comes with them, and an AppImage
# of the same files (ADR 0040). They land in dist/linux/ of this repository, with a
# SHA256SUMS. --arm64 makes the same set for 64-bit ARM (ADR 0041) from
# out/linux-arm64-release, cross-compiled on this x86_64 host, into the same folder: each
# architecture's run replaces its own files and leaves the other's, and SHA256SUMS lists
# this version's files of both.
#
#   tooling/linux/package.sh                  build chrome, both packages, the tarball and
#                                             the AppImage, for x86_64
#   tooling/linux/package.sh --arm64          the same for ARM64: stedding-stable_*_arm64.deb,
#                                             stedding-stable-*.aarch64.rpm,
#                                             stedding-<version>-linux-arm64.tar.xz and
#                                             stedding-<version>-aarch64.AppImage
#   tooling/linux/package.sh [--arm64] --no-build
#                                             package what the out folder already holds
#   tooling/linux/package.sh --tarball <deb>  only the tarball, from that .deb (for the .deb's
#                                             own architecture), into dist/linux
#   tooling/linux/package.sh --appimage <deb> only the AppImage, from that .deb
#
# The AppImage needs AppImage's own tools in $STEDDING_APPIMAGE_TOOLS (default
# ~/appimage-tools): appimagetool-x86_64.AppImage, which runs on this host for both
# architectures, and each architecture's type-2 runtime, runtime-x86_64 and runtime-aarch64,
# from the AppImage/appimagetool and AppImage/type2-runtime releases on GitHub; and zsyncmake
# (the zsync package) for the file AppImage updaters read.
#
# Run tooling/build-chromium linux-release (linux-arm64-release for --arm64) first or let
# this build; both write chrome/VERSION.

# shellcheck source-path=SCRIPTDIR
# shellcheck source=../lib.sh
. "$(cd "$(dirname "$0")" && pwd)/../lib.sh"

# An architecture's names, in the order main() reads them: the build configuration (and out
# folder), the .deb's architecture, the .rpm's, the tarball's, the AppImage's, and the one the
# tarball's README shows.
arch_names() {
  case "$1" in
    x86_64) echo "linux-release amd64 x86_64 x86_64 x86_64 x86_64" ;;
    arm64)  echo "linux-arm64-release arm64 aarch64 arm64 aarch64 ARM64" ;;
    *) die "no architecture $1" ;;
  esac
}

main() {
  is_linux || die "the packages are built on Linux (docs/HANDOFF.md, \"The Linux build\")"
  require_supported_host
  add_depot_tools_to_path
  local build=1 arch=x86_64 only="" deb="" dist="$STEDDING_ROOT/dist/linux" product
  while [ $# -gt 0 ]; do
    case "$1" in
      --no-build) build=0; shift ;;
      --arm64) arch=arm64; shift ;;
      --tarball|--appimage)
        [ -f "${2:-}" ] || die "usage: tooling/linux/package.sh $1 <.deb>"
        only="${1#--}"; deb="$2"; shift 2 ;;
      -h|--help) sed -n '2,32p' "$0"; exit 0 ;;
      *) die "unknown argument: $1" ;;
    esac
  done
  product="$(tr -d '[:space:]' < "$STEDDING_ROOT/VERSION")"

  if [ -n "$only" ]; then
    # One file from a .deb, for the architecture the .deb says it is for.
    command -v dpkg-deb >/dev/null || die "missing dpkg-deb"
    case "$(dpkg-deb -f "$deb" Architecture)" in
      amd64) [ "$arch" = x86_64 ] || die "$deb is for amd64, not arm64" ;;
      arm64) arch=arm64 ;;
      *) die "$deb is for $(dpkg-deb -f "$deb" Architecture); Stedding packages amd64 and arm64" ;;
    esac
  fi
  local config deb_arch rpm_arch tar_arch image_arch label
  read -r config deb_arch rpm_arch tar_arch image_arch label <<<"$(arch_names "$arch")"

  case "$only" in
    tarball)
      mkdir -p "$dist"
      rm -f "$dist"/stedding-*-linux-"$tar_arch".tar.xz*
      local base="$dist/stedding-$product-linux-$tar_arch"
      make_tarball "$deb" "$base" "$label"
      log "made $base.tar.xz; tooling/linux/repo.sh signs it and writes SHA256SUMS"
      return 0 ;;
    appimage)
      mkdir -p "$dist"
      rm -f "$dist"/stedding-*-"$image_arch".AppImage*
      make_appimage "$deb" "$dist/stedding-$product-$image_arch.AppImage" "$image_arch"
      log "made the AppImage; tooling/linux/repo.sh signs it and writes SHA256SUMS"
      return 0 ;;
  esac

  local out="out/$config"
  [ -d "$CHROMIUM_SRC/$out" ] || die "no $out; run tooling/build-chromium $config first"

  # The repositories the installed package adds (linux X4). apt.include names the apt one
  # itself; these feed the legacy-list migration and the rpm repository file, whose baseurl
  # is $RPM_REPOCONFIG/<the package's architecture>: updates/rpm/x86_64 or updates/rpm/aarch64.
  export REPOCONFIG="deb [arch=$deb_arch] https://github.com/ysalitrynskyi/stedding-browser/releases/download/linux-apt/ ./"
  export RPM_REPOCONFIG="https://raw.githubusercontent.com/ysalitrynskyi/stedding-browser/main/updates/rpm"
  # Compressed as an official build's packages are (xz -9); Chromium leaves a developer
  # build's packages uncompressed, four times the size.
  export STEDDING_PACKAGE_XZ=1

  # The installer targets bring chrome up to date themselves, so what they package is the
  # checkout as it is: it must be this commit's series, or packages from before the last
  # fixes would go out under it. STEDDING_PACKAGE_ANY_TREE=1 packages a build to try.
  local tree
  tree="$(built_tree "$CHROMIUM_SRC")"
  if [ "$tree" != "$(series_tree)" ]; then
    [ "${STEDDING_PACKAGE_ANY_TREE:-0}" = 1 ] ||
      die "the checkout is not this commit's series (its tree is $tree, patches/series.tree says $(series_tree)); STEDDING_PACKAGE_ANY_TREE=1 packages it to try, not to publish"
    warn "packaging a tree that is not this commit's series: to try, not to publish"
  fi
  if [ "$build" -eq 1 ]; then
    "$STEDDING_ROOT/tooling/build-chromium" "$config" chrome --budget 0
  fi
  cd "$CHROMIUM_SRC" || die "cannot enter $CHROMIUM_SRC"
  log "packaging: chrome/installer/linux stable_deb and stable_rpm in $out"
  autoninja -C "$out" chrome/installer/linux:stable_deb chrome/installer/linux:stable_rpm

  mkdir -p "$dist"
  local version rpm
  version="$(sed -n 's/^MAJOR=//p; s/^MINOR=//p; s/^BUILD=//p; s/^PATCH=//p' chrome/VERSION | paste -sd. -)"
  # shellcheck disable=SC2012  # the names are the build's own
  deb="$(ls -t "$out"/stedding-stable_"$version"-*_"$deb_arch".deb 2>/dev/null | head -1 || true)"
  # shellcheck disable=SC2012
  rpm="$(ls -t "$out"/stedding-stable-"$version"-*."$rpm_arch".rpm 2>/dev/null | head -1 || true)"
  [ -n "$deb" ] && [ -n "$rpm" ] || die "no $deb_arch package for $version in $out"
  check_entries "$deb"
  # This architecture's files, of any version, make way; the other architecture's stay.
  rm -f "$dist"/stedding-stable_*_"$deb_arch".deb "$dist"/stedding-stable-*."$rpm_arch".rpm \
    "$dist"/stedding-*-linux-"$tar_arch".tar.xz* "$dist"/stedding-*-"$image_arch".AppImage*
  cp "$deb" "$rpm" "$dist/"
  make_tarball "$deb" "$dist/stedding-$product-linux-$tar_arch" "$label"
  make_appimage "$deb" "$dist/stedding-$product-$image_arch.AppImage" "$image_arch"
  (cd "$dist" && write_sums "$version" "$product")
  log "packages for $product ($version, $deb_arch):"
  (cd "$dist" && stat -c '    %s  %n' stedding-stable_*_"$deb_arch".deb stedding-stable-*."$rpm_arch".rpm \
    stedding-*-linux-"$tar_arch".tar.xz stedding-*-"$image_arch".AppImage*) >&2
}

# The menu entries name Stedding's own link scheme, `stedding:`, and not Chromium's, which is a
# Chromium's beside it (linux X2): the .deb's, which the .rpm and the AppImage share, and the
# Flatpak's.
check_entries() {
  local deb="$1" entry name
  local flatpak="$STEDDING_ROOT/tooling/linux/flatpak/dev.stedding.Stedding.desktop"
  for name in "$deb" "$flatpak"; do
    if [ "$name" = "$deb" ]; then
      entry="$(dpkg-deb --fsys-tarfile "$deb" | tar -xOf - ./usr/share/applications/stedding.desktop)" ||
        die "$deb has no /usr/share/applications/stedding.desktop"
    else
      entry="$(cat "$flatpak")"
    fi
    case "$entry" in
      *x-scheme-handler/chromium*) die "$name's menu entry opens chromium: links" ;;
      *x-scheme-handler/stedding\;*) ;;
      *) die "$name's menu entry does not open stedding: links" ;;
    esac
  done
}

# SHA256SUMS, in the current folder, over this version's files of both architectures that
# are here, so a run for one architecture keeps the other's listed. $1: the packages'
# version (chrome/VERSION's), $2: the product's (VERSION's). tooling/linux/repo.sh writes it
# again, with the AppImages' .zsync, once it has signed them.
write_sums() {
  local version="$1" product="$2" f
  set --
  for f in stedding-stable_"$version"-*_amd64.deb stedding-stable-"$version"-*.x86_64.rpm \
      stedding-"$product"-linux-x86_64.tar.xz stedding-"$product"-x86_64.AppImage \
      stedding-stable_"$version"-*_arm64.deb stedding-stable-"$version"-*.aarch64.rpm \
      stedding-"$product"-linux-arm64.tar.xz stedding-"$product"-aarch64.AppImage; do
    if [ -f "$f" ]; then set -- "$@" "$f"; fi
  done
  sha256sum "$@" > SHA256SUMS
}

# The tarball (linux X15): what the .deb installs in /opt/stedding, in one folder that runs from
# wherever it is unpacked, for systems with neither apt nor dnf. It adds no repository and does
# not update itself, so the .deb's repository job (cron/) stays out, and so do its AppArmor
# profile and GNOME's default-browser entry, which name /opt/stedding. Its chrome-sandbox is an ordinary file: only root can make
# it the setuid helper that Ubuntu 23.10 and later need, where AppArmor denies user namespaces
# to programs without a profile (docs/INSTALL.md, "The tarball"). Files are stored as root's,
# sorted, with the .deb's time, so the same .deb makes the same archive. $3: the architecture
# its README names.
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

# The AppImage (linux X16): the same files as the tarball in one file that runs where it is,
# started by tooling/linux/AppRun, which refuses to run where Chromium's sandbox cannot (the
# image is mounted nosuid, so only the user-namespace sandbox can work in it). It carries
# where its next version is (a zsync file on the latest release, the one for its own
# architecture), for AppImage's updaters; Stedding itself does not update it. Its profile is
# ~/.config/stedding, as every Linux format's is. $3: x86_64 or aarch64, the runtime it starts
# with; appimagetool itself runs on this x86_64 host for either.
make_appimage() {
  local deb="$1" out="$2" arch="${3:-x86_64}" tools="${STEDDING_APPIMAGE_TOOLS:-$HOME/appimage-tools}" stage app
  [ -x "$tools/appimagetool-x86_64.AppImage" ] && [ -f "$tools/runtime-$arch" ] ||
    die "no appimagetool-x86_64.AppImage and runtime-$arch in $tools (see the top of this file)"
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
  (cd "$(dirname "$out")" && ARCH="$arch" APPIMAGE_EXTRACT_AND_RUN=1 \
    "$tools/appimagetool-x86_64.AppImage" --no-appstream \
      --runtime-file "$tools/runtime-$arch" \
      --updateinformation "gh-releases-zsync|ysalitrynskyi|stedding-browser|latest|stedding-*-$arch.AppImage.zsync" \
      "$app" "$(basename "$out")") >&2 ||
    { rm -rf "$stage"; die "appimagetool could not make $out"; }
  rm -rf "$stage"
  [ -f "$out" ] && [ -f "$out.zsync" ] || die "appimagetool made no $(basename "$out") with its .zsync"
}

main "$@"
