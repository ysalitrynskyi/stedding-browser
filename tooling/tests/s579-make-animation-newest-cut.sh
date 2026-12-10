#!/usr/bin/env bash
# tooling/readme/make-animation.sh makes the README's animation from the newest tour cut:
# the newest day's, and of that day's cuts (stedding-tour-<date>.mp4, then -2, -3) the last.
# A plain sort put the unsuffixed first cut after its -2 and -3, so a day with more than one
# cut gave the oldest. Only the choice is checked: ffmpeg is a stub that stops the run.
# shellcheck source-path=SCRIPTDIR
# shellcheck source=./lib.sh
. "$(cd "$(dirname "$0")" && pwd)/lib.sh"

video="$WORK/video"
mkdir -p "$video"
for name in 2026-12-01-5 2026-12-02 2026-12-02-2 2026-12-02-3 2026-12-02-10; do
  : > "$video/stedding-tour-$name.mp4"
  : > "$video/stedding-tour-$name-light.mp4"
done
: > "$video/stedding-tour-2026-12-02-11-vertical.mp4"
stub ffprobe <<'EOF2'
echo 59.0
EOF2
stub ffmpeg <<'EOF2'
exit 1
EOF2

capture "$WORK/out" "$TEST_BASH" "$TOOLING/readme/make-animation.sh" "$video" "$WORK/out-dir"
has "$WORK/out" '^from stedding-tour-2026-12-02-10\.mp4,' ||
  fail "not the newest cut: $(grep -m1 '^from\|^no tour' "$WORK/out" || tail -1 "$WORK/out")"

rm "$video"/stedding-tour-2026-12-02-[0-9]*
capture "$WORK/out" "$TEST_BASH" "$TOOLING/readme/make-animation.sh" "$video" "$WORK/out-dir"
has "$WORK/out" '^from stedding-tour-2026-12-02\.mp4,' ||
  fail "a day's only cut not taken: $(grep -m1 '^from\|^no tour' "$WORK/out" || tail -1 "$WORK/out")"

finish
