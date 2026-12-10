#!/usr/bin/env bash
# tooling/readme/record-demo.sh takes --recorder window, as its usage and choose_recorder
# say: the browser's own window recorded alone, the recorder it picks by itself. Its option
# check refused the name. Check mode only renders and checks the steps; nothing starts.
# shellcheck source-path=SCRIPTDIR
# shellcheck source=./lib.sh
. "$(cd "$(dirname "$0")" && pwd)/lib.sh"

capture "$WORK/out" "$TEST_BASH" "$TOOLING/readme/record-demo.sh" check "$WORK/demo" --recorder window
has "$WORK/out" 'recorder takes' && fail "--recorder window refused: $(grep -m1 'recorder takes' "$WORK/out")"
[ "$RC" -eq 0 ] || fail "check with --recorder window: exit $RC: $(tail -1 "$WORK/out")"

capture "$WORK/out" "$TEST_BASH" "$TOOLING/readme/record-demo.sh" check "$WORK/demo" --recorder camera
if [ "$RC" -eq 0 ] || ! has "$WORK/out" 'recorder takes'; then
  fail "--recorder camera was taken"
fi

finish
