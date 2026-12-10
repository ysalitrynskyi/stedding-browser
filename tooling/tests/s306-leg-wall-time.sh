#!/usr/bin/env bash
# Each browser and unit test leg tooling/dev runs ends with its wall time, launch to exit,
# with the launcher flags it ran with (BACKLOG S-306): the release gate's log then times
# every leg on every machine, four at a time against two, without a run of its own.
# Here a stand-in test binary sleeps two seconds and prints what a launcher prints.
# shellcheck source-path=SCRIPTDIR
# shellcheck source=./lib.sh
. "$(cd "$(dirname "$0")" && pwd)/lib.sh"

repo="$WORK/repo"
make_repo "$repo"
install_tooling "$repo" dev lib.sh
write_pin "$repo" 1.0.0.1
# tooling/dev less its last line, `main "$@"`: its functions without a command.
sed '$d' "$repo/tooling/dev" >"$repo/tooling/dev-lib.sh"
out_dir="$WORK/chromium/src/out/stand-in"
mkdir -p "$out_dir"
cat >"$out_dir/fake_tests" <<'SH'
#!/bin/sh
sleep 2
echo "1 test ran."
echo "Tests took 2 seconds."
echo "SUCCESS: all tests passed."
SH
chmod +x "$out_dir/fake_tests"

# shellcheck disable=SC2016  # expanded by the inner shell
# STEDDING_TEST_DISPLAY=native: on Linux run_test_binary would wrap the stand-in in
# depot_tools' Xvfb runner, which CI's machine does not have.
capture "$WORK/leg.out" env CHROMIUM_ROOT="$WORK/chromium" STEDDING_TEST_OUT=stand-in STEDDING_TEST_DISPLAY=native \
  "$TEST_BASH" -c 'cd "$1" && . ./dev-lib.sh && run_leg fake_tests "Fake.*" --test-launcher-jobs=4' \
  _ "$repo/tooling"
[ "$RC" -eq 0 ] || fail "run_leg exited $RC: $(tail -5 "$WORK/leg.out")"
has "$WORK/leg.out" 'Tests took 2 seconds' || fail "the launcher's own lines are not passed on"
has "$WORK/leg.out" '==>.* fake_tests: wall time [2-9] s \(--test-launcher-jobs=4\)$' ||
  fail "no wall time for the leg: $(tail -3 "$WORK/leg.out")"
finish
