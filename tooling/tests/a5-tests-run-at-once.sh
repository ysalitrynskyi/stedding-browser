#!/usr/bin/env bash
# tooling/tests/run ran its 80 tests one after another: minutes on a busy Mac, before each
# push. It runs four at once now. Here two tests each wait for the other's mark, so both pass
# only when they run together; the lines still come out in the tests' order, and a test that
# fails, and one that dies without a word, are counted.
# shellcheck source-path=SCRIPTDIR
# shellcheck source=./lib.sh
. "$(cd "$(dirname "$0")" && pwd)/lib.sh"

unset STEDDING_TEST_JOBS STEDDING_TEST_BASH STEDDING_TEST_TOOLING
dir="$WORK/repo/tooling/tests"
mkdir -p "$dir"
cp "$TOOLING/tests/run" "$dir/run"
for pair in "a b" "b a"; do
  cat > "$dir/${pair% *}-meets.sh" <<EOF2
touch "$WORK/${pair% *}.here"
for _ in \$(seq 1 200); do [ -e "$WORK/${pair#* }.here" ] && exit 0; sleep 0.1; done
echo "FAIL: the other test never ran beside this one"
exit 1
EOF2
done
capture "$WORK/meet.out" "$dir/run"
[ "$RC" -eq 0 ] || fail "two tests did not run at once: $(head -1 "$WORK/meet.out")"

echo 'sleep 1' > "$dir/c-slow.sh"
printf 'echo "FAIL: broke"\nexit 1\n' > "$dir/d-fails.sh"
echo 'kill -9 $$' > "$dir/e-dies.sh"
capture "$WORK/mixed.out" "$dir/run" c- d- e-
[ "$RC" -eq 1 ] || fail "with failures it exited $RC"
[ "$(awk '{print $2}' "$WORK/mixed.out" | head -3 | tr -d ':' | tr '\n' ' ')" = 'c-slow.sh d-fails.sh e-dies.sh ' ] ||
  fail "the lines are not in the tests' order: $(cat "$WORK/mixed.out")"
has "$WORK/mixed.out" '^FAIL  d-fails.sh: FAIL: broke' || fail "a failing test's first line is missing"
has "$WORK/mixed.out" '^FAIL  e-dies.sh' || fail "a test that died was not counted"
has "$WORK/mixed.out" '^2 of 3 failed' || fail "the count is wrong: $(tail -1 "$WORK/mixed.out")"
capture "$WORK/none.out" "$dir/run" zzz
[ "$RC" -eq 2 ] || fail "with no test of that name it exited $RC"
finish
