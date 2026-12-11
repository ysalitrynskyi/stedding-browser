#!/usr/bin/env bash
# tooling/pc-round --no-sync moved the PC's series to the Mac's HEAD when the two differed.
# A round is a --sync-only under the git lock, then --no-sync to build and test: when
# another agent folded in between, the Mac's HEAD had moved, and the move put HEAD's
# version over the round's own files mid-round, which broke the build. --no-sync now
# leaves the PC as it is and says which commit each side is at; a sync still moves the
# series. Here pc-round's own steps are stand-ins that note their calls.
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

# Runs main with the Mac at aaaa... and the PC at bbbb..., the calls landing in $CALLS.
run_main() {
  rm -f "$CALLS"
  # shellcheck disable=SC2016  # expanded by the inner shell
  capture "$WORK/main.out" "$TEST_BASH" -c 'cd "$1" && shift && . ./pc-round-lib.sh &&
    local_key() { echo x; }
    git() { echo aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa; }
    pc_bash() { echo bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb; }
    pc_ps() { :; }
    move_series() { echo move >>"$CALLS"; }
    sync_files() { echo sync >>"$CALLS"; }
    write_job() { echo job >>"$CALLS"; }
    pc_put() { echo put >>"$CALLS"; }
    wait_for_round() { echo wait >>"$CALLS"; }
    serial_patterns() { :; }
    main "$@"' _ "$repo/tooling" "$@"
}

run_main --no-sync --browser 'A.*'
[ "$RC" -eq 0 ] || fail "a --no-sync round exited $RC: $(tail -3 "$WORK/main.out")"
has "$CALLS" '^move$' && fail "--no-sync moved the PC's series, over the round's own files"
has "$CALLS" '^wait$' || fail "the --no-sync round did not run: $(tr '\n' ' ' <"$CALLS" 2>/dev/null)"
if ! has "$WORK/main.out" 'aaaaaaaaaaaa' || ! has "$WORK/main.out" 'bbbbbbbbbbbb'; then
  fail "--no-sync does not say which commit each side is at: $(tail -3 "$WORK/main.out")"
fi

run_main --no-sync --dry-run
[ "$RC" -eq 0 ] || fail "a --no-sync dry run exited $RC: $(tail -3 "$WORK/main.out")"
has "$CALLS" '^move$' && fail "a --no-sync dry run moved the PC's series"

run_main --sync-only
[ "$RC" -eq 0 ] || fail "--sync-only exited $RC: $(tail -3 "$WORK/main.out")"
[ "$(tr '\n' ' ' <"$CALLS" 2>/dev/null)" = "move sync " ] ||
  fail "a sync did not move the series, then send: $(tr '\n' ' ' <"$CALLS" 2>/dev/null)"

finish
