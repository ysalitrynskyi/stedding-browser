#!/usr/bin/env bash
# tooling/assert-capture --golden counts a pixel as changed when any channel moved by more
# than 24/255. It measured the luma of the difference instead, so a change of colour alone
# (blue by 200 counts as 23) passed. A change under the bound still passes.
# shellcheck source-path=SCRIPTDIR
# shellcheck source=./lib.sh
. "$(cd "$(dirname "$0")" && pwd)/lib.sh"

if ! python3 -c 'import PIL' >/dev/null 2>&1; then
  note "skipped: this Python has no Pillow"
  finish
fi
image() {
  python3 -c '
import sys
from PIL import Image
Image.new("RGB", (8, 8), tuple(int(v) for v in sys.argv[2:5])).save(sys.argv[1])' "$@"
}
image "$WORK/golden.png" 40 40 40
printf '%s\n' '{"scale": 1, "probes": []}' > "$WORK/spec.json"

image "$WORK/capture.png" 40 40 240
capture "$WORK/out" python3 "$TOOLING/assert-capture" "$WORK/capture.png" "$WORK/spec.json" \
  --golden "$WORK/golden.png"
[ "$RC" -eq 1 ] || fail "blue moved by 200: exit $RC, not 1: $(tail -1 "$WORK/out")"
has "$WORK/out" "100.00% of pixels differ" || fail "blue moved by 200: $(head -1 "$WORK/out")"

image "$WORK/capture.png" 50 50 60
capture "$WORK/out" python3 "$TOOLING/assert-capture" "$WORK/capture.png" "$WORK/spec.json" \
  --golden "$WORK/golden.png"
[ "$RC" -eq 0 ] || fail "every channel within 20: exit $RC: $(head -1 "$WORK/out")"

finish
