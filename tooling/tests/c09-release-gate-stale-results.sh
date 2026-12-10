#!/usr/bin/env bash
# tooling/win/release-gate.sh credits each acceptance part with its own results alone: a
# part that stopped before s173-live.ps1 wrote results.txt was counted with the previous
# part's passes, and its exit status was thrown away by `| tail -1`.
# shellcheck source-path=SCRIPTDIR
# shellcheck source=./lib.sh
. "$(cd "$(dirname "$0")" && pwd)/lib.sh"

repo="$WORK/repo"
make_gate_repo "$repo"
echo ok > "$WORK/build-win-release"
echo ok > "$WORK/part-tst7"
echo throw > "$WORK/part-tst9"
echo ok > "$WORK/part-tst6"
capture "$WORK/gate.out" "$repo/tooling/win/release-gate.sh" 0.2.1 0.2.0 --no-sanitizers --no-arm
has "$GATE_LOG" 'ACCEPTANCE_DONE' || fail "the gate did not reach ACCEPTANCE_DONE"
line="$(grep -a 'acceptance tst9' "$GATE_LOG" | head -1)"
case "$line" in
  *FAIL*) ;;
  *) fail "tst9 stopped before its results, and the gate says: ${line:-nothing}" ;;
esac
for part in tst7 tst6; do
  has "$GATE_LOG" "acceptance $part: pass=3 fail=0 [0-9]" ||
    fail "$part: $(grep -a "acceptance $part" "$GATE_LOG" | head -1)"
done
finish
