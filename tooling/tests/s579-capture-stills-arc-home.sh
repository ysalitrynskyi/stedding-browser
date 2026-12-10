#!/usr/bin/env bash
# tooling/readme/capture-stills.sh's welcome-import still gives the browser a scratch home
# through STEDDING_LAUNCH_ENV, a list lib.sh splits at spaces. The home was in the output
# folder, so an output path with a space gave the browser a HOME cut at it. It is under
# TMPDIR now. The function is run alone; the browser's launch is a stub that splits the
# list as lib.sh does.
# shellcheck source-path=SCRIPTDIR
# shellcheck source=./lib.sh
. "$(cd "$(dirname "$0")" && pwd)/lib.sh"

sed -n '/^still_welcome_import() {$/,/^}$/p' "$TOOLING/readme/capture-stills.sh" > "$WORK/still.sh"
[ -s "$WORK/still.sh" ] || { fail "no still_welcome_import in capture-stills.sh"; finish; }
mkdir -p "$WORK/root/tooling/readme" "$WORK/the out/raw"
cat > "$WORK/root/tooling/readme/arc-demo-sidebar.py" <<'EOF2'
import os, sys
os.makedirs(sys.argv[1], exist_ok=True)
open(os.path.join(sys.argv[1], "StorableSidebar.json"), "w").write("{}")
EOF2

# shellcheck disable=SC2016  # expanded by the inner bash
capture "$WORK/run.out" "$TEST_BASH" -c '
warn() { echo "warn: $*"; }
welcome() {
  local pair
  for pair in ${STEDDING_LAUNCH_ENV:-}; do
    case "$pair" in
      HOME=*) [ -f "${pair#HOME=}/StorableSidebar.json" ] && echo "home: whole" || echo "home: cut at ${pair#HOME=}" ;;
      *=*) ;;
      *) echo "a bare word: $pair" ;;
    esac
  done
}
STEDDING_ROOT="$1/root" RAW="$1/the out/raw" URL_TRENDING_FRONT=https://example.invalid/ FAILED=""
. "$1/still.sh"
still_welcome_import
echo "failed:$FAILED"' _ "$WORK"
has "$WORK/run.out" '^home: whole$' || fail "the browser's HOME: $(grep -m1 '^home\|^warn' "$WORK/run.out" || tail -1 "$WORK/run.out")"
has "$WORK/run.out" '^a bare word' && fail "the list carried a bare word: $(grep -m1 '^a bare' "$WORK/run.out")"
has "$WORK/run.out" '^failed:$' || fail "the still was marked failed"
[ -z "$(find "$TMPDIR" -maxdepth 1 -name 'stedding-arc-home.*' -print -quit)" ] || fail "the scratch home stayed"

finish
