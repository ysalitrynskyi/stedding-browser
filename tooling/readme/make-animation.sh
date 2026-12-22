#!/usr/bin/env bash
# The README's animation, made from the site's tour video.
#
# Usage: tooling/readme/make-animation.sh <tour-video> <out>
#
# <tour-video> holds the tour cut, 1920 x 1080, in the site's two looks:
# stedding-tour-<date>-<n>.mp4 (dark) and stedding-tour-<date>-<n>-light.mp4, every shot of
# the browser at the cut's own pace (the site's repository keeps the cuts in public/press/).
# <out> gets demo.webp from the light one and demo-dark.webp from the dark one, the README's
# <picture> in each look.
#
# Animated WebP, not GIF (decided 2026-11-03): the cut's camera moves change nearly every
# pixel of every frame, and the 51 s tour of 2026-11-03 was 23 MB as a GIF at 1200 px and still 11 MB at
# 900 px and 8 fps; as WebP it is under 8 MB. GitHub shows it as it shows a GIF. Each file is
# at most 8 MB, which promote-readme.py checks: too big, it is made again at the next of
# STEPS (width:quality). Copy them into docs/images/readme/ once they pass a look.
#
# The first 2026-12-22 cut never stood still, and at 15 even frames a second it was 12 MB at
# quality 70. So the frames are 15 a second while the picture moves and 10 while it only
# drifts (a mean difference of at most CALM, of 255, between frames 1/30 s apart), and each
# time a movement settles the picture starts again on a whole frame: img2webp leaves a pixel
# as it was when it changed only a little, and at quality 60 the shot before showed faintly
# on the next one's wall.
#
# The first frame is the picture shown before the animation plays, so it starts at START, on
# the whole title card, past the cut's opening on an empty ground. It ends on the end card
# as one still frame, lossless, held for END_HOLD_MS: lossy WebP turned a card's glow and
# dissolves into blocks and bands (seen 2026-11-03). The card is a whole frame that replaces
# the picture, not one blended over it: img2webp writes each frame as what changed, over the
# frame before, and the earlier shots' lossy leftovers showed through the card's dark ground.
# So the parts are made with img2webp and the file is assembled with webpmux, the card added
# with blending off. The still is taken from the cut's CRF 16 master
# (tour-ReelWide-master.mp4, tour-ReelWideLight-master.mp4) when it is there. The times are
# those of the second 2026-12-22 cut (68.4 s): the title card is whole at START, the last shot
# ends in a hard cut at SHOTS_END, the end card is whole at END_FRAME. A new cut needs its own:
# measure them, or the end card's first, half-drawn frames get in.
#
# A picture that drifts or fades costs the most here: every frame changes, and WebP leaves
# blotches of the old picture where a fade changes it a little at a time. The 2026-12-22 cut has
# a version for this script with neither (the marketing repository's readme-cut.sh).
#
# Needs ffmpeg, img2webp, cwebp and webpmux (brew install ffmpeg webp). Both looks are made at
# once, JOBS parts of each at a time, at the lowest priority, so the Mac stays usable meanwhile.

set -euo pipefail

FFMPEG="${FFMPEG:-ffmpeg}"
FFPROBE="${FFPROBE:-ffprobe}"
IMG2WEBP="${IMG2WEBP:-img2webp}"
CWEBP="${CWEBP:-cwebp}"
WEBPMUX="${WEBPMUX:-webpmux}"
START="${START:-2.7}"
SHOTS_END="${SHOTS_END:-62.35}"
END_FRAME="${END_FRAME:-67.1}"
END_HOLD_MS="${END_HOLD_MS:-3000}"
CALM="${CALM:-2}"
CUT="${CUT:-20}"
STEPS="${STEPS:-1200:70 1200:66 1200:60 1100:60}"
JOBS="${JOBS:-2}"
[ $# -eq 2 ] || { echo "usage: $0 <tour-video> <out>" >&2; exit 2; }
VIDEO="$1"
OUT="$2"
mkdir -p "$OUT"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

# <differences>: from each frame's mean difference to the one before (30 a second, one
# number a line), the frames to keep, one a line: number, milliseconds, part. 15 a second
# while the picture moves, 10 while it only drifts. A part ends once a movement has settled,
# and the next one starts on a whole frame, which clears what the movement left behind. A cut
# (the picture changes at once, by CUT or more and twice the change before) starts one too.
plan() {
  awk -v calm="$CALM" -v cut="$CUT" '
    { d[NR] = $1 }
    END {
      last = 1; begun = 1; part = 1; busy = 0; n = 1; kept[1] = 1; of[1] = 1
      for (i = 2; i <= NR; i++) {
        moving = d[i] > calm || d[i + 1] > calm
        still = moving ? 0 : still + 1
        if (moving) busy = 1
        jump = d[i] >= cut && d[i] >= 2 * d[i - 1]
        if (!jump && i - last < (moving ? 2 : 3)) continue
        if (jump) { part++; begun = i }
        if (busy && still >= 3 && i - begun >= 20) { part++; begun = i; busy = 0 }
        kept[++n] = i; of[n] = part; last = i
      }
      kept[n + 1] = NR + 1
      for (k = 1; k <= n; k++)
        print kept[k], int((kept[k + 1] - 1) * 100 / 3) - int((kept[k] - 1) * 100 / 3), of[k]
    }' "$1"
}

# <work> <card> <out>: every part's frames as they are, each with its own offset, duration
# and blending, then <card> for END_HOLD_MS over the whole canvas, not blended.
assemble() {
  local work="$1" card="$2" out="$3" part number x y duration dispose blend rest i mode
  local args=()
  for part in "$work"/part-*.webp; do
    i=0
    # webpmux -info's rows: number, width, height, alpha, x, y, duration, dispose, blend, ...
    while read -r number _ _ _ x y duration dispose blend rest; do
      case "$number" in [0-9]*:) ;; *) continue ;; esac
      i=$((i + 1))
      "$WEBPMUX" -get frame "$i" "$part" -o "${part%.webp}-$i.frame" >/dev/null 2>&1
      mode="+b"
      [ "$blend" = yes ] || mode="-b"
      [ "$dispose" = none ] || mode="+1$mode"
      [ "$dispose" != none ] || mode="+0$mode"
      args+=(-frame "${part%.webp}-$i.frame" "+$duration+$x+$y$mode")
    done < <("$WEBPMUX" -info "$part")
  done
  args+=(-frame "$card" "+$END_HOLD_MS+0+0+0-b")
  nice -n 19 "$WEBPMUX" "${args[@]}" -loop 0 -o "$out" >/dev/null 2>&1
}

# <name> <budget MB> <file> <master>: the file from START to SHOTS_END, then the end card
# from <master> held still, as one animation.
animate() {
  local name="$1" mb="$2" file="$3" master="$4" step width quality size part
  local work="$WORK/$name"
  mkdir -p "$work"
  nice -n 19 "$FFMPEG" -nostdin -hide_banner -v error -ss "$START" -to "$SHOTS_END" -i "$file" \
    -vf "fps=30,scale=320:-2,format=gray,tblend=all_mode=difference,signalstats,metadata=print:key=lavfi.signalstats.YAVG:file=-" \
    -f null - | awk -F= 'BEGIN { print 0 } /YAVG/ { print $2 }' >"$work/differences"
  plan "$work/differences" >"$work/plan"
  for step in $STEPS; do
    IFS=: read -r width quality <<<"$step"
    rm -rf "$work"/part-* "$work/frames"
    mkdir -p "$work/frames"
    nice -n 19 "$FFMPEG" -nostdin -y -hide_banner -v error -ss "$START" -to "$SHOTS_END" \
      -i "$file" -vf "fps=30,scale=$width:-2:flags=lanczos" "$work/frames/%d.png"
    nice -n 19 "$FFMPEG" -nostdin -y -hide_banner -v error -ss "$END_FRAME" -i "$master" \
      -frames:v 1 -vf "scale=$width:-2:flags=lanczos" "$work/end.png"
    # One line of arguments a part, so JOBS parts are made at once.
    awk -v q="$quality" -v dir="$work" '
      $3 != part { if (part) printf "-o %s/part-%03d.webp\n", dir, part
                   part = $3; printf "-lossy -q %d -m 6 ", q }
      { printf "-d %d %s/frames/%d.png ", $2, dir, $1 }
      END { printf "-o %s/part-%03d.webp\n", dir, part }' "$work/plan" |
      xargs -P "$JOBS" -L 1 nice -n 19 "$IMG2WEBP" -loop 0 >/dev/null 2>&1
    nice -n 19 "$CWEBP" -quiet -lossless -exact "$work/end.png" -o "$work/end.webp"
    assemble "$work" "$work/end.webp" "$OUT/$name.webp"
    size="$(wc -c <"$OUT/$name.webp")"
    part="$(tail -1 "$work/plan" | cut -d' ' -f3)"
    echo "$name.webp: $width px, quality $quality, $(($(wc -l <"$work/plan"))) frames in $part parts, $((size / 1024)) KB"
    [ "$size" -gt $((mb * 1024 * 1024)) ] || return 0
  done
  echo "warning: $name.webp is over $mb MB even at $width px and quality $quality" >&2
}

# The newest day's last cut: stedding-tour-<date>.mp4 is a day's first, then -2, -3 and on.
# A plain sort put the unsuffixed name after its -2 and -3.
dark="$(find "$VIDEO" -maxdepth 1 -name 'stedding-tour-*.mp4' ! -name '*-light*' ! -name '*-vertical*' |
  awk '{ n = $0; sub(/.*stedding-tour-/, "", n); sub(/\.mp4$/, "", n)
         cut = (length(n) > 11) ? substr(n, 12) + 0 : 1
         printf "%s %06d\t%s\n", substr(n, 1, 10), cut, $0 }' | sort | tail -1 | cut -f2-)"
light="${dark%.mp4}-light.mp4"
[ -f "$dark" ] && [ -f "$light" ] || { echo "no tour cut and its light look in $VIDEO" >&2; exit 1; }
echo "from $(basename "$dark"), $("$FFPROBE" -v error -show_entries format=duration -of csv=p=0 "$dark") s"
master() {
  local wanted="$VIDEO/$1"
  if [ -f "$wanted" ]; then echo "$wanted"; else echo "$2"; fi
}
animate demo 8 "$light" "$(master tour-ReelWideLight-master.mp4 "$light")" &
light_job=$!
animate demo-dark 8 "$dark" "$(master tour-ReelWide-master.mp4 "$dark")" &
dark_job=$!
wait "$light_job"
wait "$dark_job"
