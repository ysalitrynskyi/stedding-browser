#!/usr/bin/env bash
# tooling/build-chromium holds its lock until the build has stopped. One trap for EXIT,
# INT and TERM removed the lock on INT or TERM and let the script, and the build it had
# started in the background, carry on: a second build into the same output directory was
# then allowed. Now INT and TERM stop the build, wait for it, and exit; the lock goes last.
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
mkdir -p "$src/chrome"
echo "/out/" > "$src/.gitignore"
echo "MAJOR=100" > "$src/chrome/VERSION"
git -C "$src" add -A
git -C "$src" commit -q -m "upstream"
git -C "$src" tag "$tag"
write_pin "$repo" "$tag" "$(git -C "$src" rev-parse HEAD)"

# gn does nothing; the build runs until $WORK/done exists, writing its pid first.
mkdir -p "$DEPOT_TOOLS_DIR" "$WORK/metal"
printf '#!/usr/bin/env bash\nexit 0\n' > "$DEPOT_TOOLS_DIR/gn"
{ echo '#!/usr/bin/env bash'
  echo "echo \$\$ > '$WORK/ninja.pid'"
  echo "while [ ! -f '$WORK/done' ]; do /bin/sleep 0.2; done"
} > "$DEPOT_TOOLS_DIR/autoninja"
printf '#!/usr/bin/env bash\nexit 0\n' > "$WORK/metal/metal"
cp "$WORK/metal/metal" "$WORK/metal/metallib"
chmod +x "$DEPOT_TOOLS_DIR/gn" "$DEPOT_TOOLS_DIR/autoninja" "$WORK/metal/metal" "$WORK/metal/metallib"
export STEDDING_METAL_TOOLCHAIN_DIR="$WORK/metal"
# The build loop's minute between progress lines, as a second.
stub sleep <<'EOF'
exec /bin/sleep 1
EOF
lock="$src/out/test/.stedding-build.lock.d"

# wait_for SECONDS COMMAND...: true once COMMAND succeeds within SECONDS.
wait_for() {
  local tries=$(( $1 * 5 )); shift
  while [ "$tries" -gt 0 ]; do
    "$@" && return 0
    /bin/sleep 0.2
    tries=$(( tries - 1 ))
  done
  return 1
}
alive() { kill -0 "$1" 2>/dev/null; }
# shellcheck disable=SC2329  # called through wait_for
dead() { ! kill -0 "$1" 2>/dev/null; }

"$TEST_BASH" "$repo/tooling/build-chromium" test chrome > "$WORK/first.out" 2>&1 &
first=$!
if ! wait_for 30 test -s "$WORK/ninja.pid"; then
  fail "the build never started: $(tail -1 "$WORK/first.out")"
  kill "$first" 2>/dev/null
  finish
fi
ninja="$(cat "$WORK/ninja.pid")"

# A second build while the first runs is refused.
capture "$WORK/second.out" "$repo/tooling/build-chromium" test chrome
[ "$RC" -ne 0 ] || fail "a second build into the same output started while the first ran"

kill -TERM "$first"
wait_for 60 dead "$first" || fail "build-chromium still runs a minute after TERM"
if alive "$ninja"; then
  fail "the build still runs after build-chromium was sent TERM"
  [ -d "$lock" ] || fail "and the lock is gone, so another build into the same output may start"
fi
# Let a build that carried on finish, so the version under test ends.
touch "$WORK/done"
status=0
wait "$first" 2>/dev/null || status=$?
[ "$status" -ne 0 ] || fail "build-chromium exited 0 after TERM"
[ -d "$lock" ] && fail "the lock is left after build-chromium stopped"

# Afterwards a build starts and finishes.
capture "$WORK/third.out" "$repo/tooling/build-chromium" test chrome
[ "$RC" -eq 0 ] || fail "a build after the stopped one exited $RC: $(tail -1 "$WORK/third.out")"

# Whatever the version under test left running.
for pid in "$first" "$ninja"; do kill "$pid" 2>/dev/null || true; done
finish
