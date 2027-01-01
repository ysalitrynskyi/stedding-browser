#!/usr/bin/env bash
# Four ways tooling/pc-round reported a round that had not passed as passed (BACKLOG S-836, S-844):
# a job that never started, for which it read the last round's log; a failure early in a log
# longer than a pipe holds, which `printf | grep -q` under pipefail read as none; a browser
# filter that names no test, for which nothing ran; and a unit_tests or components_unittests
# filter that names none, for which the launcher itself says SUCCESS. The PC is a folder here: pc_ps reads its log
# and deletes it as pc-round asks, and the start does nothing.
# shellcheck source-path=SCRIPTDIR
# shellcheck source=./lib.sh
. "$(cd "$(dirname "$0")" && pwd)/lib.sh"

repo="$WORK/repo"
make_repo "$repo"
install_tooling "$repo" pc-round lib.sh
write_pin "$repo" 1.0.0.1
# tooling/pc-round less its last line, `main "$@"`: its functions without a command.
sed '$d' "$repo/tooling/pc-round" >"$repo/tooling/pc-round-lib.sh"
job_dir="$WORK/job"
mkdir -p "$job_dir"
export job_dir
# The waits between reads of the log.
stub sleep <<'SH'
exit 0
SH

# 1. The start does nothing, and the PC still has a finished green round's log.
# run_main LOCKED: with 1, the log cannot be deleted, as while a round writes it.
run_main() {
  printf '== start\n== unit run 1 exit=0\n== ROUND_DONE\n' >"$job_dir/round.log"
  # shellcheck disable=SC2016  # expanded by the inner shell
  LOCKED="$1" capture "$WORK/main.out" "$TEST_BASH" -c 'cd "$1" && . ./pc-round-lib.sh &&
    local_key() { echo x; }
    git() { echo aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa; }
    pc_bash() { git; }
    pc_ps() {
      case "$2" in
        *Remove-Item*round.log*) [ "$LOCKED" = 1 ] && return 1; rm -f "$job_dir/round.log" ;;
        *Get-Content*) cat "$job_dir/round.log" 2>/dev/null ;;
      esac
      return 0
    }
    write_job() { :; }
    pc_put() { :; }
    serial_patterns() { :; }
    main --no-sync --no-build --unit Foo.Bar' _ "$repo/tooling"
}
run_main 0
[ "$RC" -ne 0 ] || fail "a round that never started passed: $(tail -1 "$WORK/main.out")"
has "$WORK/main.out" 'never started' || fail "it does not say that the round never started: $(tail -1 "$WORK/main.out")"
has "$WORK/main.out" 'ROUND_DONE' && fail "the last round's log was shown as this one's"
run_main 1
[ "$RC" -ne 0 ] || fail "a round whose old log could not be deleted passed"

# wait_on_log: pc-round's wait on $job_dir/round.log, its status in RC.
wait_on_log() {
  # shellcheck disable=SC2016  # expanded by the inner shell
  capture "$WORK/wait.out" "$TEST_BASH" -c 'cd "$1" && . ./pc-round-lib.sh &&
    pc_ps() { cat "$job_dir/round.log"; } && wait_for_round host' _ "$repo/tooling"
}

# 2. A failure on line 2, then 200 KB of log.
{
  printf '== start\n== unit run 1 exit=1\n'
  awk 'BEGIN { for (i = 0; i < 4000; i++) print "a line of the log, fifty characters long, no result" }'
  printf '== ROUND_DONE\n'
} >"$job_dir/round.log"
wait_on_log
[ "$RC" -eq 1 ] || fail "a failure ahead of 200 KB of log: the wait gave $RC, not 1"

# 3. A test binary that lists nothing.
src="$WORK/src"
mkdir -p "$src/out/win-release"
printf '#!/bin/sh\nexit 127\n' >"$src/out/win-release/stedding_browser_tests.exe"
chmod +x "$src/out/win-release/stedding_browser_tests.exe"
# shellcheck disable=SC2016  # expanded by the inner shell
capture "$WORK/write.out" "$TEST_BASH" -c 'cd "$1" && . ./pc-round-lib.sh &&
  write_job "$2/job.sh" "$3" "C:\\repo" "C:\\depot" "C:\\vpy" "C:\\src" 0 stedding_browser_tests 1 \
    "" "" "Mistyped.*" "" "" 0 win-release' _ "$repo/tooling" "$WORK" "$src"
[ "$RC" -eq 0 ] || fail "write_job exited $RC: $(tail -3 "$WORK/write.out")"
sed "s|^J=/tmp/stedding-pc-round\$|J=$job_dir|" "$WORK/job.sh" >"$WORK/job-here.sh"
rm -f "$job_dir/round.log"
"$TEST_BASH" "$WORK/job-here.sh" || true
wait_on_log
[ "$RC" -ne 0 ] || fail "a round that ran no test passed"
has "$job_dir/round.log" '^== NO TESTS RUN: Mistyped' || fail "it does not say that no test ran: $(tail -2 "$job_dir/round.log")"

# 4. A unit_tests filter that names no test: Chromium's launcher warns, and exits 0.
# run_unit OUTPUT: a round of --unit with a unit_tests that prints OUTPUT.
run_unit() {
  printf '#!/bin/sh\necho "%s"\necho "SUCCESS: all tests passed."\nexit 0\n' "$1" >"$src/out/win-release/unit_tests.exe"
  chmod +x "$src/out/win-release/unit_tests.exe"
  # shellcheck disable=SC2016  # expanded by the inner shell
  capture "$WORK/write.out" "$TEST_BASH" -c 'cd "$1" && . ./pc-round-lib.sh &&
    write_job "$2/job.sh" "$3" "C:\\repo" "C:\\depot" "C:\\vpy" "C:\\src" 0 unit_tests 2 \
      "NoSuch.*" "" "" "" "" 0 win-release' _ "$repo/tooling" "$WORK" "$src"
  [ "$RC" -eq 0 ] || fail "write_job exited $RC: $(tail -3 "$WORK/write.out")"
  sed "s|^J=/tmp/stedding-pc-round\$|J=$job_dir|" "$WORK/job.sh" >"$WORK/job-here.sh"
  rm -f "$job_dir/round.log"
  "$TEST_BASH" "$WORK/job-here.sh" || true
  wait_on_log
}
run_unit '[1/1] NoSuch.Test (1 ms)'
[ "$RC" -eq 0 ] || fail "a unit round that ran its test failed: $(tail -3 "$job_dir/round.log")"
has "$job_dir/round.log" '^== unit run 2 exit=0' || fail "the unit round did not run twice"
run_unit 'WARNING: No matching tests to run.'
[ "$RC" -ne 0 ] || fail "a unit round that ran no test passed"
has "$job_dir/round.log" '^== NO TESTS RUN: NoSuch' || fail "it does not say that no unit test ran: $(tail -2 "$job_dir/round.log")"
finish
