#!/usr/bin/env bash
# tooling/package-dmg packages the app it is given, and checked only that out/<config> was
# built for VERSION: with --app naming a bundle signed elsewhere (a worktree's
# dist/signed, trap 140) that still held the release before, the older app was packaged
# and recorded as this VERSION (BACKLOG S-579, the 2026-11-22 review's unread chunk T05).
# The app's CFBundleVersion must be the one VERSION gives.
# shellcheck source-path=SCRIPTDIR
# shellcheck source=./lib.sh
. "$(cd "$(dirname "$0")" && pwd)/lib.sh"

stub_mac_uname
repo="$WORK/repo"
make_repo "$repo"
install_tooling "$repo" lib.sh package-dmg || finish
cp "$TESTS_DIR/../shipping-config" "$repo/tooling/" 2>/dev/null ||
  printf 'mac-arm64 release\nwin-x64 win-release\n' > "$repo/tooling/shipping-config"
write_pin "$repo" 150.0.1.1
printf '0.9.1\n' > "$repo/VERSION"
mkdir -p "$repo/patches"
printf 'From 0\nSubject: x\n' > "$repo/patches/0001-x.patch"
# The tree patches/ make, which the build beside the app was made from.
tree=1111111111111111111111111111111111111111
printf 'base 0\ntree %s\n' "$tree" > "$repo/patches/series.tree"
git -C "$repo" add -A
git -C "$repo" commit -q -m "0.9.1"

export CHROMIUM_ROOT="$WORK/chromium"
mkdir -p "$CHROMIUM_ROOT/src/build/apple"
printf 'def _SteddingBundleVersion(version):\n    return "B-" + version\n' \
  > "$CHROMIUM_ROOT/src/build/apple/tweak_info_plist.py"
# bundle DIR VERSION: an app at DIR/Stedding.app whose CFBundleVersion is VERSION's.
bundle() {
  mkdir -p "$1/Stedding.app/Contents/MacOS"
  printf '<?xml version="1.0" encoding="UTF-8"?>\n<plist version="1.0"><dict><key>CFBundleName</key><string>Stedding</string><key>CFBundleShortVersionString</key><string>150.0.1.1</string><key>CFBundleVersion</key><string>B-%s</string></dict></plist>\n' \
    "$2" > "$1/Stedding.app/Contents/Info.plist"
}
out="$CHROMIUM_ROOT/src/out/release"
bundle "$out" 0.9.1
printf 'is_debug = false\nstedding_version = "0.9.1"\n' > "$out/args.gn"
stub hdiutil <<'EOF2'
for last; do :; done
echo image > "$last"
EOF2
stub codesign <<'EOF2'
case "$1" in
  -dvv) echo "Authority=Developer ID Application: Test (TEAMID)" >&2; exit 0 ;;
  -dv) exit 0 ;;
esac
exit 1
EOF2
stub spctl <<'EOF2'
exit 1
EOF2
stub mktemp <<EOF2
if [ "\${1:-}" = -d ] && [ "\${2:-}" = -t ]; then exec /usr/bin/mktemp -d "$WORK/dmg.XXXXXX"; fi
exec /usr/bin/mktemp "\$@"
EOF2

# out/release is 0.9.1's; the signed copy --app names is still 0.9.0's.
bundle "$WORK/signed" 0.9.0
capture "$WORK/old.out" "$repo/tooling/package-dmg" release --app "$WORK/signed/Stedding.app"
[ "$RC" -ne 0 ] || fail "package-dmg packaged a 0.9.0 app as 0.9.1"
has "$WORK/old.out" "CFBundleVersion B-0.9.0" ||
  fail "package-dmg does not say the app is another build's: $(tail -1 "$WORK/old.out")"
[ -z "$(find "$repo/dist" -name '*.dmg' 2>/dev/null)" ] || fail "an image was written for the 0.9.0 app"

# Signed from this VERSION's build of before the last fixes, or with nothing that says
# which build it is: refused. The version is the same, only the tree tells them apart.
bundle "$WORK/signed" 0.9.1
stamp="$WORK/signed/.stedding-built-chrome"
capture "$WORK/none.out" "$repo/tooling/package-dmg" release --app "$WORK/signed/Stedding.app"
[ "$RC" -ne 0 ] || fail "package-dmg packaged an app nothing says the tree of"
echo 2222222222222222222222222222222222222222 > "$stamp"
capture "$WORK/before.out" "$repo/tooling/package-dmg" release --app "$WORK/signed/Stedding.app"
[ "$RC" -ne 0 ] || fail "package-dmg packaged an app built before the last fixes"
has "$WORK/before.out" "built from tree 222222222222, and this commit's series is 111111111111" ||
  fail "package-dmg does not say the app is of another tree: $(tail -1 "$WORK/before.out")"
echo changed > "$stamp"
capture "$WORK/changed.out" "$repo/tooling/package-dmg" release --app "$WORK/signed/Stedding.app"
[ "$RC" -ne 0 ] || fail "package-dmg packaged an app built with uncommitted changes"
[ -z "$(find "$repo/dist" -name '*.dmg' 2>/dev/null)" ] || fail "an image was written for another build's app"

# Signed again from this build: packaged.
echo "$tree" > "$stamp"
capture "$WORK/new.out" "$repo/tooling/package-dmg" release --app "$WORK/signed/Stedding.app"
[ "$RC" -eq 0 ] || fail "package-dmg of a 0.9.1 app exited $RC: $(tail -1 "$WORK/new.out")"
finish
