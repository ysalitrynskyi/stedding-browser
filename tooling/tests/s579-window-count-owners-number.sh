#!/usr/bin/env bash
# tooling/window-count --owners N takes a whole number. A negative one reached the Swift
# helper, whose prefix() traps on it; it is refused now, before anything is built.
# shellcheck source-path=SCRIPTDIR
# shellcheck source=./lib.sh
. "$(cd "$(dirname "$0")" && pwd)/lib.sh"

stub_mac_uname
stub xcrun <<EOF2
echo "xcrun \$*" >> "$WORK/calls.log"
exit 1
EOF2
for n in -5 ten 2x; do
  rm -f "$WORK/calls.log"
  capture "$WORK/out" "$TEST_BASH" "$TOOLING/window-count" --owners "$n"
  [ "$RC" -eq 2 ] || fail "--owners $n: exit $RC, not 2"
  has "$WORK/out" 'whole number' || fail "--owners $n: not refused as a count: $(tail -1 "$WORK/out")"
  [ ! -s "$WORK/calls.log" ] || fail "--owners $n: the helper was built"
done

finish
