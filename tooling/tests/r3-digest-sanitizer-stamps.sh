#!/usr/bin/env bash
# tooling/digest-sanitizer counts one mistake once, however many tests met it: the process and
# thread before a FATAL line differ from test to test, and before the program has set its
# logging up the line has no date either. 212 tests stopped by one switch read as 225 findings.
# shellcheck source-path=SCRIPTDIR
# shellcheck source=./lib.sh
. "$(cd "$(dirname "$0")" && pwd)/lib.sh"

cat > "$WORK/run.out" <<'EOF'
[928:43328:FATAL:content\public\test\browser_test_base.cc:410] DCHECK failed: !command_line->HasSwitch(x).
[1/4] ATest.One (CRASHED)
[7752:23492:FATAL:content\public\test\browser_test_base.cc:410] DCHECK failed: !command_line->HasSwitch(x).
[2/4] ATest.Two (CRASHED)
[35428:53016:1225/022733.877:FATAL:ui\views\bubble\bubble.cc:222] DCHECK failed: bubble_params.parent.
[3/4] ATest.Three (CRASHED)
[680:41364:1225/022811.002:FATAL:ui\views\bubble\bubble.cc:222] DCHECK failed: bubble_params.parent.
[4/4] ATest.Four (CRASHED)
EOF
capture "$WORK/digest.out" python3 "$TOOLING/digest-sanitizer" "$WORK/run.out"
[ "$RC" -eq 1 ] || fail "a run with findings did not end with 1, but $RC"
has "$WORK/digest.out" '^== tests: 4 crashed' || fail "the four tests are not counted"
has "$WORK/digest.out" '^== DCHECK / FATAL lines: 2 distinct' ||
  fail "two mistakes are not two: $(grep -a 'distinct' "$WORK/digest.out")"
[ "$(grep -c '^   x2 ' "$WORK/digest.out")" -eq 2 ] || fail "each mistake was not met twice"

finish
