#!/usr/bin/env bash
# tooling/win/release-gate.sh reads a build's verdict from this build alone: a supervisor
# that died before writing its finish line left the previous build's SUPERVISOR_EXIT=0
# as the last line of supervisor.log, which only grows, and its own exit status was
# thrown away by `| tail -1`, so a build that never ran was taken as built.
# shellcheck source-path=SCRIPTDIR
# shellcheck source=./lib.sh
. "$(cd "$(dirname "$0")" && pwd)/lib.sh"

repo="$WORK/repo"
make_gate_repo "$repo"
gate() { capture "$WORK/gate.out" "$repo/tooling/win/release-gate.sh" 0.2.1 0.2.0 --no-drive --no-sanitizers --no-arm; }

# An earlier build's log, ending in success; this build's supervisor dies at once.
mkdir -p "$STEDDING_CHROMIUM_SRC/out/win-release"
printf '10:00:00 done: built chrome\nSUPERVISOR_EXIT=0\n' > "$STEDDING_CHROMIUM_SRC/out/win-release/supervisor.log"
echo die > "$WORK/build-win-release"
gate
[ "$RC" -ne 0 ] || fail "the gate exited 0 after a build whose supervisor died"
has "$GATE_LOG" 'BUILDS_DONE release=0' ||
  fail "a build whose supervisor died: $(grep -a BUILDS_DONE "$GATE_LOG" | cut -c1-80)"
has "$GATE_LOG" 'RELEASE_DONE' && fail "the suites ran on a build that did not happen"

# The same log, and a build that succeeds: built.
echo ok > "$WORK/build-win-release"
gate
has "$GATE_LOG" 'BUILDS_DONE release=1' ||
  fail "a build that succeeded: $(grep -a BUILDS_DONE "$GATE_LOG" | cut -c1-80)"
has "$GATE_LOG" 'GATE_DONE' || fail "a build that succeeded: the gate did not finish"
finish
