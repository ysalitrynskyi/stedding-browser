#!/usr/bin/env bash
# tooling/assert-capture refuses a spec with no probes at all, as it refuses a probe that
# can never fail: such a spec passed every capture ("0/0 checks passed"). With --golden the
# run has the whole capture to compare, so the spec may then be empty.
# shellcheck source-path=SCRIPTDIR
# shellcheck source=./lib.sh
. "$(cd "$(dirname "$0")" && pwd)/lib.sh"

if ! python3 -c 'import PIL' >/dev/null 2>&1; then
  note "skipped: this Python has no Pillow"
  finish
fi
python3 -c '
import sys
from PIL import Image
Image.new("RGB", (8, 8), (40, 40, 40)).save(sys.argv[1])' "$WORK/capture.png"
cp "$WORK/capture.png" "$WORK/golden.png"

for spec in '{"scale": 1, "probes": []}' '{"scale": 1}'; do
  printf '%s\n' "$spec" > "$WORK/spec.json"
  capture "$WORK/out" python3 "$TOOLING/assert-capture" "$WORK/capture.png" "$WORK/spec.json"
  [ "$RC" -eq 2 ] || fail "$spec: exit $RC, not 2: $(tail -1 "$WORK/out")"
  has "$WORK/out" "no probes" || fail "$spec: not refused as a spec with no probes"
done

printf '%s\n' '{"scale": 1, "probes": []}' > "$WORK/spec.json"
capture "$WORK/out" python3 "$TOOLING/assert-capture" "$WORK/capture.png" "$WORK/spec.json" \
  --golden "$WORK/golden.png"
[ "$RC" -eq 0 ] || fail "no probes with --golden: exit $RC: $(tail -1 "$WORK/out")"

finish
