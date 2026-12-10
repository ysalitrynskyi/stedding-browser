#!/usr/bin/env bash
# tooling/readme/common.sh's wait_for_empty_chair waits until nobody has touched the Mac
# for the seconds asked, and gives up only well after that. Its limit was ten minutes
# whatever was asked, so record-demo.sh --idle 610 could never be met: it gave up at 600 s
# with 601 s idle. Here the idle time grows a second per look and sleep returns at once.
# shellcheck source-path=SCRIPTDIR
# shellcheck source=./lib.sh
. "$(cd "$(dirname "$0")" && pwd)/lib.sh"

repo="$WORK/repo"
make_repo "$repo"
install_tooling "$repo" lib.sh readme/common.sh
write_pin "$repo" 150.0.1.1
stub ioreg <<EOF2
n=\$(( \$(cat "$WORK/looks" 2>/dev/null || echo 0) + 1 ))
echo "\$n" > "$WORK/looks"
printf '  |   "HIDIdleTime" = %s000000000\n' "\$n"
EOF2
stub sleep <<'EOF2'
exit 0
EOF2

# shellcheck disable=SC2016  # expanded by the bash that sources common.sh
capture "$WORK/out" "$TEST_BASH" -c '. "$1/tooling/readme/common.sh"; wait_for_empty_chair 610' _ "$repo"
[ "$RC" -eq 0 ] || fail "--idle 610 was never met: $(tail -1 "$WORK/out")"
[ "$(cat "$WORK/looks")" = 610 ] || fail "met after $(cat "$WORK/looks") looks, not 610"

finish
