#!/usr/bin/env bash
# tooling/readme/media.py draws a caption strip with and without keys. The key colour once
# took the name of the keys argument, so every caption, the blank one first, raised a
# TypeError and record-demo.sh made no GIF. It draws with AppKit, so the test runs where
# Python has it (the Mac); elsewhere it says so and passes.
# shellcheck source-path=SCRIPTDIR
# shellcheck source=./lib.sh
. "$(cd "$(dirname "$0")" && pwd)/lib.sh"

if ! python3 -c 'import AppKit' >/dev/null 2>&1; then
  note "skipped: this Python has no AppKit"
  finish
fi

for keys in '' '⌘T'; do
  out="$WORK/caption-${#keys}.png"
  capture "$WORK/out" python3 -c '
import importlib.util, sys
spec = importlib.util.spec_from_file_location("media", sys.argv[1])
module = importlib.util.module_from_spec(spec)
spec.loader.exec_module(module)
module.render_caption(sys.argv[2], 1400, 64, sys.argv[3], "Open a tab")' \
    "$TOOLING/readme/media.py" "$out" "$keys"
  [ "$RC" -eq 0 ] || fail "keys '$keys': $(tail -1 "$WORK/out")"
  [ "$(head -c 8 "$out" 2>/dev/null | od -An -tx1 | tr -d ' \n')" = 89504e470d0a1a0a ] ||
    fail "keys '$keys': no PNG written"
done

finish
