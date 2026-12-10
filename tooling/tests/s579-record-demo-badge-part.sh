#!/usr/bin/env bash
# tooling/readme/record-demo.sh paints over a window recording's capture badge into
# raw-clean.mov, and reuses that file while it is newer than the recording. ffmpeg wrote
# straight to that name, so a run cut short left a short raw-clean.mov that every later
# convert reused. It is written under another name and renamed once ffmpeg has finished.
# The function is run alone, with ffmpeg and ffprobe stubs.
# shellcheck source-path=SCRIPTDIR
# shellcheck source=./lib.sh
. "$(cd "$(dirname "$0")" && pwd)/lib.sh"

sed -n '/^clean_window_badge() {$/,/^}$/p' "$TOOLING/readme/record-demo.sh" > "$WORK/badge.sh"
[ -s "$WORK/badge.sh" ] || { fail "no clean_window_badge in record-demo.sh"; finish; }
mkdir -p "$WORK/out" "$WORK/logs"
printf 'raw\n' > "$WORK/out/raw.mov"
printf 'print("r=0")\n' > "$WORK/media.py"
# ffmpeg <args> OUT: writes what $WORK/ffmpeg-says holds to its last argument, then fails
# when that is "cut short".
cat > "$WORK/ffmpeg" <<EOF2
#!/usr/bin/env bash
for last in "\$@"; do :; done
cat "$WORK/ffmpeg-says" > "\$last"
[ "\$(cat "$WORK/ffmpeg-says")" != "cut short" ]
EOF2
printf '#!/usr/bin/env bash\necho 2800\n' > "$WORK/ffprobe"
chmod +x "$WORK/ffmpeg" "$WORK/ffprobe"

clean() {
  # shellcheck disable=SC2016  # expanded by the inner bash
  capture "$WORK/run.out" "$TEST_BASH" -c '
env_get() { echo "0 0 1400 880"; }
OUT="$1/out" LOGS="$1/logs" FFMPEG="$1/ffmpeg" FFPROBE="$1/ffprobe" MEDIA_PY="$1/media.py"
. "$1/badge.sh"
clean_window_badge "$OUT/raw.mov"' _ "$WORK"
}

echo "cut short" > "$WORK/ffmpeg-says"
clean
[ "$RC" -ne 0 ] || fail "a run cut short said it made $(tail -1 "$WORK/run.out")"
echo "whole" > "$WORK/ffmpeg-says"
clean
[ "$RC" -eq 0 ] || fail "the run after it: exit $RC"
[ "$(cat "$WORK/out/raw-clean.mov" 2>/dev/null)" = whole ] ||
  fail "the run after it reused the cut-short file: $(cat "$WORK/out/raw-clean.mov" 2>/dev/null)"
[ ! -e "$WORK/out/raw-clean.part.mov" ] || fail "the part file stayed"

finish
