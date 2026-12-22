#!/usr/bin/env bash
# tooling/build-chromium records the tree each target was built from, which the packagers
# hold to the commit's series (audit 4: an app built before the last fixes has the same
# VERSION and was packaged under the commit that has them). The record names the checkout's
# HEAD tree, or "changed" for uncommitted work, and a build of another tree forgets the
# records of targets it did not build.
# shellcheck source-path=SCRIPTDIR
# shellcheck source=./lib.sh
. "$(cd "$(dirname "$0")" && pwd)/lib.sh"

stub_free_space
tag=100.0.1.2
repo="$WORK/repo"
make_repo "$repo"
install_tooling "$repo" lib.sh build-chromium
mkdir -p "$repo/tooling/args"
echo 'is_debug = false' > "$repo/tooling/args/test.gn"
printf '0.2.1\n' > "$repo/VERSION"
printf '#!/usr/bin/env bash\nexit 0\n' > "$repo/tooling/fetch-sparkle"
chmod +x "$repo/tooling/fetch-sparkle"

export DEPOT_TOOLS_DIR="$WORK/depot_tools"
export CHROMIUM_ROOT="$WORK/chromium"
src="$CHROMIUM_ROOT/src"
make_repo "$src"
mkdir -p "$src/chrome/browser"
echo "/out/" > "$src/.gitignore"
echo "int a = 1;" > "$src/chrome/browser/work.cc"
echo "MAJOR=100" > "$src/chrome/VERSION"
git -C "$src" add -A
git -C "$src" commit -q -m "upstream"
git -C "$src" tag "$tag"
write_pin "$repo" "$tag" "$(git -C "$src" rev-parse HEAD)"

mkdir -p "$DEPOT_TOOLS_DIR" "$WORK/metal"
printf '#!/usr/bin/env bash\nexit 0\n' > "$DEPOT_TOOLS_DIR/gn"
cat > "$DEPOT_TOOLS_DIR/autoninja" <<STUB
#!/usr/bin/env bash
[ -f "$WORK/edit" ] && echo "int b = 2;" >> "$src/chrome/browser/work.cc"
[ ! -f "$WORK/broken" ]
STUB
printf '#!/usr/bin/env bash\nexit 0\n' > "$WORK/metal/metal"
cp "$WORK/metal/metal" "$WORK/metal/metallib"
chmod +x "$DEPOT_TOOLS_DIR/gn" "$DEPOT_TOOLS_DIR/autoninja" "$WORK/metal/metal" "$WORK/metal/metallib"
export STEDDING_METAL_TOOLCHAIN_DIR="$WORK/metal"
stub sleep <<'STUB'
exit 0
STUB

record() { cat "$src/out/test/.stedding-built-$1" 2>/dev/null || echo none; }
build() { capture "$WORK/build.out" "$repo/tooling/build-chromium" test "$@"; }
head_tree() { git -C "$src" rev-parse 'HEAD^{tree}'; }

# Branding is not work: chrome/VERSION differs from HEAD in every real checkout.
echo "MAJOR=101" > "$src/chrome/VERSION"
build chrome chrome/installer/mac:mac
[ "$RC" -eq 0 ] || fail "the build exited $RC: $(tail -1 "$WORK/build.out")"
[ "$(record chrome)" = "$(head_tree)" ] || fail "chrome's record is $(record chrome), not HEAD's tree"
[ "$(record chrome_installer_mac_mac)" = "$(head_tree)" ] || fail "the second target has no record"

# A fix lands and only the tests are built: the app is still the old one, and says nothing.
echo "int a = 2;" > "$src/chrome/browser/work.cc"
git -C "$src" commit -q -am "a fix"
build unit_tests
[ "$(record unit_tests)" = "$(head_tree)" ] || fail "unit_tests' record is $(record unit_tests)"
[ "$(record chrome)" = none ] || fail "a build of another tree kept chrome's record"

# Uncommitted work, before the build or during it.
echo "int a = 3;" > "$src/chrome/browser/work.cc"
build chrome
[ "$(record chrome)" = changed ] || fail "chrome built with uncommitted work is recorded as $(record chrome)"
git -C "$src" checkout -q -- chrome/browser/work.cc
touch "$WORK/edit"
build chrome
[ "$(record chrome)" = changed ] || fail "chrome built while a source moved is recorded as $(record chrome)"
rm "$WORK/edit"
git -C "$src" checkout -q -- chrome/browser/work.cc

# A build that fails leaves no record.
build chrome
[ "$(record chrome)" = "$(head_tree)" ] || fail "a clean build after it is recorded as $(record chrome)"
touch "$WORK/broken"
build chrome
[ "$(record chrome)" = none ] || fail "a failed build kept chrome's record"
finish
