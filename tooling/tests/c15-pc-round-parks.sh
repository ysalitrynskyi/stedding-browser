#!/usr/bin/env bash
# tooling/pc-round ran the browser legs on the PC without parking the cursor first, as
# tooling/dev does before each one (docs/HANDOFF.md, trap 78): the real cursor could rest
# inside a test window and fail the hover and edge tests. Its job now parks before each
# leg, and a cursor that did not get there fails the round. Here the job pc-round writes
# runs with stand-ins for the test binary, PowerShell (park-cursor.ps1) and cygpath.
# shellcheck source-path=SCRIPTDIR
# shellcheck source=./lib.sh
. "$(cd "$(dirname "$0")" && pwd)/lib.sh"

repo="$WORK/repo"
make_repo "$repo"
install_tooling "$repo" pc-round lib.sh
write_pin "$repo" 1.0.0.1
# tooling/pc-round less its last line, `main "$@"`: its functions without a command.
sed '$d' "$repo/tooling/pc-round" >"$repo/tooling/pc-round-lib.sh"

src="$WORK/src"
job_dir="$WORK/job"
mkdir -p "$src/out/win-release" "$job_dir"
CALLS="$WORK/calls"
export CALLS
cat >"$src/out/win-release/stedding_browser_tests.exe" <<'SH'
#!/bin/sh
case "$*" in
  *--gtest_list_tests*) printf 'Hover.\n  One\n  Two\nEdge.\n  Alone\n'; exit 0 ;;
esac
echo "tests $*" >>"$CALLS"
echo "SUCCESS: all tests passed."
SH
chmod +x "$src/out/win-release/stedding_browser_tests.exe"
stub powershell.exe <<'SH'
#!/bin/sh
echo park >>"$CALLS"
if [ -n "${STAND_IN_STUCK:-}" ]; then
  echo "CURSOR NOT PARKED: it is at 300,200, not at 1918,1078; SetCursorPos failed."
  exit 2
fi
echo "cursor parked at 1918,1078"
SH
stub cygpath <<'SH'
#!/bin/sh
for a in "$@"; do last="$a"; done
echo "$last"
SH

# The job for two runs of a browser filter, Edge.* among the tests run alone; no build.
# shellcheck disable=SC2016  # expanded by the inner shell
capture "$WORK/write.out" "$TEST_BASH" -c 'cd "$1" && . ./pc-round-lib.sh &&
  write_job "$2/job.sh" "$3" "C:\\repo" "C:\\depot" "C:\\vpy" "C:\\src" 0 stedding_browser_tests 2 \
    "" "" "Hover.*:Edge.*" "" "Edge.*" 0 win-release' _ "$repo/tooling" "$WORK" "$src"
[ "$RC" -eq 0 ] || fail "write_job exited $RC: $(tail -3 "$WORK/write.out")"
sed "s|^J=/tmp/stedding-pc-round\$|J=$job_dir|" "$WORK/job.sh" >"$WORK/job-here.sh"
has "$WORK/job-here.sh" "^J=$job_dir\$" || fail "the job's folder line is not J=/tmp/stedding-pc-round"

# Runs the job, then pc-round's wait on its log; the wait's status in WAIT.
round() {
  rm -f "$CALLS" "$job_dir/round.log"
  "$TEST_BASH" "$WORK/job-here.sh" || true
  # shellcheck disable=SC2016  # expanded by the inner shell
  capture "$WORK/wait.out" "$TEST_BASH" -c 'cd "$1" && . ./pc-round-lib.sh &&
    stand_in_log="$2/round.log" && pc_ps() { cat "$stand_in_log"; } && wait_for_round host' _ "$repo/tooling" "$job_dir"
  WAIT="$RC"
}

round
[ -f "$CALLS" ] || fail "the job ran no test binary: $(tail -5 "$job_dir/round.log" 2>/dev/null)"
legs="$(grep -c '^tests' "$CALLS" || true)"
[ "$legs" -eq 4 ] || fail "$legs browser legs ran, not 4 (two runs, parallel and alone)"
# Every leg comes straight after a park.
unparked="$(awk '/^tests/ && prev != "park" { n++ } { prev = $0 } END { print n + 0 }' "$CALLS")"
[ "$unparked" -eq 0 ] || fail "$unparked of $legs browser legs ran without parking the cursor first: $(tr '\n' ' ' <"$CALLS")"
has "$job_dir/round.log" '^cursor parked at 1918,1078$' || fail "the job does not say where the cursor went"
[ "$WAIT" -eq 0 ] || fail "a round with the cursor parked failed: $(tail -3 "$WORK/wait.out")"

# A cursor that did not get there: said loudly, and the round fails.
STAND_IN_STUCK=1
export STAND_IN_STUCK
round
has "$job_dir/round.log" '^== CURSOR NOT PARKED: it is at 300,200' ||
  fail "a cursor that did not move is not reported: $(grep -i cursor "$job_dir/round.log" | head -2)"
[ "$WAIT" -ne 0 ] || fail "the round passed with the cursor not parked"
finish
