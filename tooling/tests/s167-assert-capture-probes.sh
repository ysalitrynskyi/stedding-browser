#!/usr/bin/env bash
# tooling/assert-capture refuses a probe that can never fail: one with no rgb, min_luma or
# max_luma, and a box with an rgb (compared never: a box asks for luma) or no luma bound.
# Before, such a probe always passed. The repository's own probe specs must still load.
# shellcheck source-path=SCRIPTDIR
# shellcheck source=./lib.sh
. "$(cd "$(dirname "$0")" && pwd)/lib.sh"

# A capture is needed only once the spec is accepted; these specs are refused before.
: > "$WORK/capture.png"
spec() { printf '{"scale": 1, "probes": [%s]}\n' "$1" > "$WORK/spec.json"; }

for probe in \
  '{"name": "nothing asked", "x": 1, "y": 1}' \
  '{"name": "box with rgb", "x": 1, "y": 1, "w": 4, "h": 4, "rgb": [1, 2, 3]}' \
  '{"name": "box with nothing", "x": 1, "y": 1, "w": 4, "h": 4}'; do
  spec "$probe"
  capture "$WORK/out" python3 "$TOOLING/assert-capture" "$WORK/capture.png" "$WORK/spec.json"
  name="$(printf '%s' "$probe" | sed 's/.*"name": "\([^"]*\)".*/\1/')"
  [ "$RC" -eq 2 ] || fail "$name: exit $RC, not 2"
  has "$WORK/out" "INVALID $name" || fail "$name: not named as a probe that cannot fail"
done

# --record takes a point probe with nothing to compare yet, but not such a box.
spec '{"name": "box with nothing", "x": 1, "y": 1, "w": 4, "h": 4}'
capture "$WORK/out" python3 "$TOOLING/assert-capture" "$WORK/capture.png" "$WORK/spec.json" --record
[ "$RC" -eq 2 ] || fail "--record took a box it can give no assertion"

# The probe specs in the repository can all fail, so they still load.
for path in "$TESTS_DIR"/../probes/ntp.json "$TESTS_DIR"/../probes/settings.json \
            "$TESTS_DIR"/../probes/window.json; do
  capture "$WORK/out" python3 -c '
import importlib.machinery, json, sys, types
loader = importlib.machinery.SourceFileLoader("assert_capture", sys.argv[1])
module = types.ModuleType(loader.name)
loader.exec_module(module)
problems = module.spec_problems(json.load(open(sys.argv[2])), False)
print("\n".join(problems))
sys.exit(1 if problems else 0)' "$TOOLING/assert-capture" "$path"
  [ "$RC" -eq 0 ] || fail "$(basename "$path") is refused: $(head -1 "$WORK/out")"
done
finish
