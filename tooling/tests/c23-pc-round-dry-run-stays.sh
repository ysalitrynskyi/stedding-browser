#!/usr/bin/env bash
# tooling/pc-round --dry-run moved the PC's series to the Mac's HEAD when the two differed,
# before listing what it would send: run without the PC's lock, it moved the series under a
# round in progress there. A dry run now changes nothing on the PC and says which commit it
# would move the PC from, and to. Here pc-round's own steps are stand-ins that note their
# calls.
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
    sync_files() { echo "sync dry=$4" >>"$CALLS"; }
    write_job() { echo job >>"$CALLS"; }
    pc_put() { echo put >>"$CALLS"; }
    wait_for_round() { echo wait >>"$CALLS"; }
    serial_patterns() { :; }
    main "$@"' _ "$repo/tooling" "$@"
}

for args in "--dry-run" "--sync-only --dry-run"; do
  # shellcheck disable=SC2086  # the options, split on purpose
  run_main $args
  [ "$RC" -eq 0 ] || fail "pc-round $args exited $RC: $(tail -3 "$WORK/main.out")"
  has "$CALLS" '^move$' && fail "pc-round $args moved the PC's series"
  has "$WORK/main.out" "would move the PC's series from bbbbbbbbbbbb to aaaaaaaaaaaa" ||
    fail "pc-round $args does not say which commits it would move between: $(tail -2 "$WORK/main.out")"
  has "$CALLS" '^sync dry=1$' || fail "pc-round $args did not list the files: $(tr '\n' ' ' <"$CALLS" 2>/dev/null)"
done

# A sync that is no dry run still moves it.
run_main --sync-only
[ "$(tr '\n' ' ' <"$CALLS" 2>/dev/null)" = "move sync dry=0 " ] ||
  fail "a sync did not move the series, then send: $(tr '\n' ' ' <"$CALLS" 2>/dev/null)"
finish
