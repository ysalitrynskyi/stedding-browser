#!/usr/bin/env bash
# Builds Stedding's Linux packages, a .deb and an .rpm, from out/linux-release (ADR 0039):
# Chromium's own installer targets (chrome/installer/linux), with the package's name, menu
# entry, icons and signing key that the series and tooling/apply-branding put in the tree.
# The packages add Stedding's apt or dnf repository on install, so the package system
# updates them (ADR 0023). They land in dist/linux/ of this repository, with a SHA256SUMS.
#
#   tooling/linux/package.sh            build chrome and both packages
#   tooling/linux/package.sh --no-build package what out/linux-release already holds
#
# Run tooling/build-chromium linux-release first or let this build; both write chrome/VERSION.

# shellcheck source-path=SCRIPTDIR
# shellcheck source=../lib.sh
. "$(cd "$(dirname "$0")" && pwd)/../lib.sh"

main() {
  is_linux || die "the packages are built on Linux (docs/HANDOFF.md, \"The Linux build\")"
  require_supported_host
  add_depot_tools_to_path
  local build=1 out="out/linux-release" dist="$STEDDING_ROOT/dist/linux" arg
  for arg in "$@"; do
    case "$arg" in
      --no-build) build=0 ;;
      -h|--help) sed -n '2,12p' "$0"; exit 0 ;;
      *) die "unknown argument: $arg" ;;
    esac
  done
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
  deb="$(ls -t "$out"/stedding-stable_"$version"-*_amd64.deb 2>/dev/null | head -1)"
  # shellcheck disable=SC2012
  rpm="$(ls -t "$out"/stedding-stable-"$version"-*.x86_64.rpm 2>/dev/null | head -1)"
  [ -n "$deb" ] && [ -n "$rpm" ] || die "no package for $version in $out"
  rm -f "$dist"/stedding-stable*
  cp "$deb" "$rpm" "$dist/"
  (cd "$dist" && sha256sum stedding-stable* > SHA256SUMS)
  log "packages for $(tr -d '[:space:]' < "$STEDDING_ROOT/VERSION") ($version):"
  (cd "$dist" && stat -c '    %s  %n' stedding-stable*) >&2
}

main "$@"
