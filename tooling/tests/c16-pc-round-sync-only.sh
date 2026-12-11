#!/usr/bin/env bash
# tooling/pc-round --sync-only moves the PC's series and sends the Mac's files, then stops:
# agents that share the Mac's working tree hold a lock on it for that step alone, then build
# and test with --no-sync. Here pc-round's own steps are stand-ins that note their calls.
# shellcheck source-path=SCRIPTDIR
# shellcheck source=./lib.sh
. "$(cd "$(dirname "$0")" && pwd)/lib.sh"

repo="$WORK/repo"
make_repo "$repo"
install_tooling "$repo" pc-round lib.sh
write_pin "$repo" 1.0.0.1
# tooling/pc-round less its last line, `main "$@"`: its functions without a command.
sed '$d' "$repo/tooling/pc-round" >"$repo/tooling/pc-round-lib.sh"
CALLS="$WORK/calls"
export CALLS

# Runs main with the stand-ins and the arguments given; the calls land in $CALLS.
run_main() {
  rm -f "$CALLS"
  # shellcheck disable=SC2016  # expanded by the inner shell
  capture "$WORK/main.out" "$TEST_BASH" -c 'cd "$1" && shift && . ./pc-round-lib.sh &&
    local_key() { echo x; }
    git() { echo abc; }
    pc_bash() { echo abc; }
    pc_ps() { :; }
    move_series() { echo move >>"$CALLS"; }
    sync_files() { echo sync >>"$CALLS"; }
    write_job() { echo job >>"$CALLS"; }
    pc_put() { echo put >>"$CALLS"; }
    wait_for_round() { echo wait >>"$CALLS"; }
    serial_patterns() { :; }
    main "$@"' _ "$repo/tooling" "$@"
}

run_main --sync-only
[ "$RC" -eq 0 ] || fail "--sync-only exited $RC: $(tail -3 "$WORK/main.out")"
[ "$(cat "$CALLS" 2>/dev/null)" = "sync" ] || fail "--sync-only called: $(tr '\n' ' ' <"$CALLS" 2>/dev/null)"

run_main --browser 'A.*'
[ "$RC" -eq 0 ] || fail "a round exited $RC: $(tail -3 "$WORK/main.out")"
has "$CALLS" '^wait$' || fail "a round without --sync-only did not run: $(tr '\n' ' ' <"$CALLS")"

run_main --sync-only --no-sync
[ "$RC" -ne 0 ] || fail "--sync-only with --no-sync was taken"

finish
