#!/usr/bin/env bash
# tooling/build-chromium warns when the source tree moved under the build. Its
# fingerprint was `git status` and HEAD: a file already modified and edited again during
# the build left both alike, so the warning never came for the commonest case, a second
# edit of a file being worked on. The fingerprint holds the changed files' contents now.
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
mkdir -p "$src/chrome/browser" "$src/chrome"
echo "/out/" > "$src/.gitignore"
echo "int a = 1;" > "$src/chrome/browser/work.cc"
echo "MAJOR=100" > "$src/chrome/VERSION"
mkdir -p "$src/zz"
echo "gone" > "$src/zz/gone.cc"
git -C "$src" add -A
git -C "$src" commit -q -m "upstream"
git -C "$src" tag "$tag"
write_pin "$repo" "$tag" "$(git -C "$src" rev-parse HEAD)"

# gn does nothing; the build edits work.cc again when $WORK/edit says so.
mkdir -p "$DEPOT_TOOLS_DIR" "$WORK/metal"
printf '#!/usr/bin/env bash\nexit 0\n' > "$DEPOT_TOOLS_DIR/gn"
cat > "$DEPOT_TOOLS_DIR/autoninja" <<EOF
#!/usr/bin/env bash
[ -f "$WORK/edit" ] && echo "int b = 2;  // edited during the build" >> "$src/chrome/browser/work.cc"
exit 0
EOF
printf '#!/usr/bin/env bash\nexit 0\n' > "$WORK/metal/metal"
cp "$WORK/metal/metal" "$WORK/metal/metallib"
chmod +x "$DEPOT_TOOLS_DIR/gn" "$DEPOT_TOOLS_DIR/autoninja" "$WORK/metal/metal" "$WORK/metal/metallib"
export STEDDING_METAL_TOOLCHAIN_DIR="$WORK/metal"
# The build loop's minute between progress lines.
stub sleep <<'EOF'
exit 0
EOF

# work.cc is already being worked on when the build starts, and a tracked file is gone.
echo "int a = 3;  // in progress" > "$src/chrome/browser/work.cc"
rm "$src/zz/gone.cc"

capture "$WORK/still.out" "$repo/tooling/build-chromium" test chrome
[ "$RC" -eq 0 ] || fail "a build with nothing edited during it exited $RC: $(tail -1 "$WORK/still.out")"
has "$WORK/still.out" 'source tree changed' && fail "a build with nothing edited during it says the tree changed"

touch "$WORK/edit"
capture "$WORK/edited.out" "$repo/tooling/build-chromium" test chrome
[ "$RC" -eq 0 ] || fail "a build with an edit during it exited $RC: $(tail -1 "$WORK/edited.out")"
has "$WORK/edited.out" 'source tree changed' ||
  fail "a second edit of a changed file during the build was not seen"
finish
