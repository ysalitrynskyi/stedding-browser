#!/usr/bin/env bash
# An image is tied to the build that made it, and only the shipping configuration is
# published (ADR 0044). Before, tooling/package-dmg named an image from VERSION whatever
# the build was made for, and tooling/publish-release took any lone image in dist/, of
# any configuration and any signing.
# shellcheck source-path=SCRIPTDIR
# shellcheck source=./lib.sh
. "$(cd "$(dirname "$0")" && pwd)/lib.sh"

stub_mac_uname
repo="$WORK/repo"
make_repo "$repo"
install_tooling "$repo" lib.sh package-dmg publish-release || finish
cp "$TESTS_DIR/../shipping-config" "$repo/tooling/" 2>/dev/null ||
  printf 'mac-arm64 release\nwin-x64 win-release\n' > "$repo/tooling/shipping-config"
write_pin "$repo" 150.0.1.1
printf '0.9.1\n' > "$repo/VERSION"
mkdir -p "$repo/docs/release-notes" "$repo/patches"
printf '# Stedding 0.9.1\n' > "$repo/docs/release-notes/v0.9.1.md"
printf 'From 0\nSubject: x\n' > "$repo/patches/0001-x.patch"
# The tree patches/ make, which the build beside the app was made from.
tree=1111111111111111111111111111111111111111
printf 'base 0\ntree %s\n' "$tree" > "$repo/patches/series.tree"
git -C "$repo" remote add origin https://github.com/test/stedding
git -C "$repo" add -A
git -C "$repo" commit -q -m "0.9.1"

export CHROMIUM_ROOT="$WORK/chromium"
# The CFBundleVersion each VERSION gets, read by package-dmg from the checkout.
mkdir -p "$CHROMIUM_ROOT/src/build/apple"
printf 'def _SteddingBundleVersion(version):\n    return "B-" + version\n' \
  > "$CHROMIUM_ROOT/src/build/apple/tweak_info_plist.py"
# app CONFIG VERSION: a built app in out/CONFIG, configured for VERSION.
app() {
  local out="$CHROMIUM_ROOT/src/out/$1"
  mkdir -p "$out/Stedding.app/Contents/MacOS"
  printf '<?xml version="1.0" encoding="UTF-8"?>\n<plist version="1.0"><dict><key>CFBundleName</key><string>Stedding</string><key>CFBundleShortVersionString</key><string>150.0.1.1</string><key>CFBundleVersion</key><string>B-%s</string></dict></plist>\n' \
    "$2" > "$out/Stedding.app/Contents/Info.plist"
  printf 'is_debug = false\nstedding_version = "%s"\n' "$2" > "$out/args.gn"
  echo "$tree" > "$out/.stedding-built-chrome"
}
# The image tools: hdiutil makes a file; codesign says how the app is signed
# ($WORK/authority), and the app is not notarised, so the image is left unsigned.
stub hdiutil <<'EOF'
for last; do :; done
echo image > "$last"
EOF
stub codesign <<EOF
case "\$1" in
  -dvv) [ -s "$WORK/authority" ] && echo "Authority=\$(cat "$WORK/authority")" >&2; exit 0 ;;
  -dv) exit 0 ;;
esac
exit 1
EOF
stub spctl <<'EOF'
exit 1
EOF
stub mktemp <<EOF
if [ "\${1:-}" = -d ] && [ "\${2:-}" = -t ]; then exec /usr/bin/mktemp -d "$WORK/dmg.XXXXXX"; fi
exec /usr/bin/mktemp "\$@"
EOF
stub gh <<'GH'
case "$1 $2" in
  "auth status") exit 0 ;;
  "repo view") echo WRITE; exit 0 ;;
  "api repos/test/stedding/releases/latest") echo v0.9.0; exit 0 ;;
esac
exit 1
GH
echo "Developer ID Application: Test (TEAMID)" > "$WORK/authority"
image_lines() { grep -a -E '^  dmg ' "$WORK/$1.out" || true; }

# VERSION bumped without a rebuild: package-dmg refuses.
app release 0.9.0
capture "$WORK/stale.out" "$repo/tooling/package-dmg" release
[ "$RC" -ne 0 ] || fail "package-dmg packaged a build made for 0.9.0 as 0.9.1"
has "$WORK/stale.out" "built for VERSION '0.9.0'" || fail "package-dmg does not say the build is 0.9.0's"

# The shipping configuration, built for this VERSION: packaged, recorded, publishable.
app release 0.9.1
capture "$WORK/package.out" "$repo/tooling/package-dmg"
[ "$RC" -eq 0 ] || fail "package-dmg of the shipping build exited $RC: $(tail -1 "$WORK/package.out")"
# The name is the app's (Stedding on the Mac; off the Mac /usr/bin/defaults is missing).
image="$(find "$repo/dist" -name '*-0.9.1-arm64.dmg' 2>/dev/null | head -1)"
[ -n "$image" ] || { fail "package-dmg wrote no image for 0.9.1"; finish; }
[ -f "$image.build" ] || fail "no $(basename "$image").build beside the image"
has "$image.build" "^tree=$tree\$" || fail "the record does not name the tree the app was built from"
has "$image.build" '^config=release$' || fail "the record does not name the config"
has "$image.build" '^signing=developer-id$' || fail "the record does not name the signing"
capture "$WORK/good.out" "$repo/tooling/publish-release" --check
image_lines good | grep -q 'built with release for 0.9.1, app signed: developer-id' ||
  fail "publish-release does not accept the shipping build: $(image_lines good | tail -1)"
image_lines good | grep -q MISSING && fail "publish-release refuses the shipping build: $(image_lines good | grep MISSING)"

# Another configuration: refused.
app official 0.9.1
capture "$WORK/official-package.out" "$repo/tooling/package-dmg" official
[ "$RC" -eq 0 ] || fail "package-dmg official exited $RC: $(tail -1 "$WORK/official-package.out")"
capture "$WORK/official.out" "$repo/tooling/publish-release" --check
image_lines official | grep -q 'MISSING.*built with official' ||
  fail "publish-release does not refuse an image of another configuration: $(image_lines official | tail -1)"

# Signed for development: refused.
echo "Apple Development: Test (TEAMID)" > "$WORK/authority"
capture "$WORK/dev-package.out" "$repo/tooling/package-dmg" release
capture "$WORK/dev.out" "$repo/tooling/publish-release" --check
image_lines dev | grep -q 'MISSING.*signed for development' ||
  fail "publish-release does not refuse a development-signed app: $(image_lines dev | tail -1)"

# A record that names another tree, or none (a packager from before it was recorded): refused.
echo "Developer ID Application: Test (TEAMID)" > "$WORK/authority"
capture "$WORK/again.out" "$repo/tooling/package-dmg" release
cp "$image.build" "$WORK/record"
sed 's/^tree=.*/tree=2222/' "$WORK/record" > "$image.build"
capture "$WORK/tree.out" "$repo/tooling/publish-release" --check
image_lines tree | grep -q 'MISSING.*built from another tree' ||
  fail "publish-release takes an image of another tree: $(image_lines tree | tail -1)"
grep -v '^tree=' "$WORK/record" > "$image.build"
capture "$WORK/notree.out" "$repo/tooling/publish-release" --check
image_lines notree | grep -q 'MISSING.*built from another tree' ||
  fail "publish-release takes an image whose record names no tree: $(image_lines notree | tail -1)"

# An image without its record, and a lone image named for another version: refused.
rm -f "$image.build"
capture "$WORK/norecord.out" "$repo/tooling/publish-release" --check
image_lines norecord | grep -q 'MISSING: no .*\.build' || fail "publish-release takes an image without its record"
mv "$image" "${image%-0.9.1-arm64.dmg}-0.9.0-arm64.dmg"
mv "$image.sha256" "${image%-0.9.1-arm64.dmg}-0.9.0-arm64.dmg.sha256"
capture "$WORK/lone.out" "$repo/tooling/publish-release" --check
image_lines lone | grep -q 'MISSING: no \*-0.9.1-arm64.dmg' ||
  fail "publish-release takes a lone image named for another version: $(image_lines lone | head -1)"
finish
