#!/usr/bin/env bash
# A test the launcher never ran has no result. When one test of a batch crashes, the
# launcher skips the rest of the batch, and with no retries they never run: its summary
# lists them as "not run" (NOTRUN or SKIPPED in its JSON). tooling/seen-red's PC path read
# only the failure lines of the round's log and called such a test passed ("NOT RED: X
# passed", 2026-12-10); its Mac path took the JSON's NOTRUN for a failure, so a test that
# never ran was "Seen red", and in a mutation pass a killer. Now each test's result comes
# from the launcher's JSON summary on both paths (tooling/pc-round --results brings the
# PC's back), a test with none is "NOT RUN", neither red nor green, and seen-red exits 3 so
# the caller runs it alone. tooling/pc-round's round log and tooling/dev's legs list the
# tests that did not run, and tooling/dev runs a browser leg's again alone. Here a
# stand-in launcher crashes one test of a batch.
# shellcheck source-path=SCRIPTDIR
# shellcheck source=./lib.sh
. "$(cd "$(dirname "$0")" && pwd)/lib.sh"

repo="$WORK/repo"
make_repo "$repo"
install_tooling "$repo" lib.sh seen-red pc-round dev || finish
write_pin "$repo" 150.0.1.1
export CHROMIUM_ROOT="$WORK/chromium"
src="$CHROMIUM_ROOT/src"
make_repo "$src"
printf 'int Answer() {\n  return 42;\n}\n' > "$src/code.cc"
git -C "$src" add code.cc
git -C "$src" commit -q -m code
SRC="$src"
export SRC

# The stand-in launcher. Its plan, "Test=STATUS ...", is STAND_IN_PLAN, else STAND_IN_RED
# while Answer() does not return 42 and STAND_IN_GREEN while it does; a test the plan does
# not name passes. It prints what Chromium's launcher prints and writes its JSON summary.
cat > "$WORK/unit_tests" <<'EOF'
#!/usr/bin/env bash
filter="" out="" list=0
for a in "$@"; do
  case "$a" in
    --gtest_list_tests) list=1 ;;
    --gtest_filter=*) filter="${a#*=}" ;;
    --test-launcher-summary-output=*) out="${a#*=}" ;;
  esac
done
tests="$(printf '%s' "$filter" | tr ':' ' ')"
if [ "$list" = 1 ]; then
  printf 'FooTest.\n'
  for t in $tests; do printf '  %s\n' "${t#FooTest.}"; done
  exit 0
fi
if [ -n "${STAND_IN_PLAN:-}" ]; then
  plan="$STAND_IN_PLAN"
elif grep -q 'return 42;' "$SRC/code.cc"; then
  plan="${STAND_IN_GREEN:-}"
else
  plan="${STAND_IN_RED:-}"
fi
json='{"per_iteration_data": [{' sep='' rc=0 crashed='' notrun=''
for t in $tests; do
  s=SUCCESS
  for p in $plan; do [ "${p%%=*}" = "$t" ] && s="${p#*=}"; done
  snippet=''
  case "$s" in
    SUCCESS) echo "[1/2] $t (1 ms)" ;;
    CRASH) echo "[1/2] $t (CRASHED)"; crashed="$crashed $t"; snippet='Check failed: broken.\n'; rc=1 ;;
    SKIPPED) echo "[2/2] $t (SKIPPED)"; notrun="$notrun $t"; rc=1 ;;
    NOTRUN) notrun="$notrun $t"; rc=1 ;;
  esac
  json="$json$sep\"$t\": [{\"status\": \"$s\", \"output_snippet\": \"$snippet\"}]"
  sep=', '
done
if [ -n "$crashed" ]; then
  echo "1 test crashed:"
  for t in $crashed; do echo "    $t (../../foo_unittest.cc:9)"; done
fi
if [ -n "$notrun" ]; then
  echo "1 test not run:"
  for t in $notrun; do echo "    $t (../../foo_unittest.cc:20)"; done
fi
echo "Tests took 1 seconds."
[ "$rc" = 1 ] || echo "SUCCESS: all tests passed."
[ -z "$out" ] || printf '%s}]}\n' "$json" > "$out"
exit "$rc"
EOF
chmod +x "$WORK/unit_tests"
mkdir -p "$src/out/release"
ln -sf "$WORK/unit_tests" "$src/out/release/unit_tests"
ln -sf "$WORK/unit_tests" "$STUBS/unit_tests"
cat > "$repo/tooling/build-chromium" <<'EOF'
#!/usr/bin/env bash
exit 0
EOF
chmod +x "$repo/tooling/build-chromium"
( cd "$src" && sed 's/return 42;/return 41;/' code.cc > "$WORK/new.cc" &&
  diff -u --label a/code.cc --label b/code.cc code.cc "$WORK/new.cc" > "$WORK/breaks.diff" ) || true
# The plan with the code broken: FooTest.Crash crashes and takes FooTest.Bar's batch with it.
export STAND_IN_RED='FooTest.Crash=CRASH FooTest.Bar=NOTRUN'

# 1. The Mac: the test that did not run is NOT RUN, not seen red, and the run exits 3.
capture "$WORK/1.out" "$repo/tooling/seen-red" --unit 'FooTest.Crash:FooTest.Bar' "$WORK/breaks.diff"
[ "$RC" -eq 3 ] || fail "the Mac run with a test not run exited $RC, not 3: $(grep -v '==>' "$WORK/1.out" | head -3)"
has "$WORK/1.out" '^Seen red: FooTest\.Bar' && fail "a test that never ran was seen red on the Mac"
has "$WORK/1.out" '^NOT RUN: FooTest\.Bar with breaks\.diff in' || fail "the Mac run does not say FooTest.Bar did not run"
has "$WORK/1.out" '^Seen red: FooTest\.Crash: breaks\.diff: crash: Check failed: broken\.' ||
  fail "the test that crashed is not seen red: $(grep -v '==>' "$WORK/1.out" | head -3)"
cmp -s "$src/code.cc" <(git -C "$src" show HEAD:code.cc) || fail "the checkout is not as it was"

# 2. Not run with the diffs out (SKIPPED in the JSON) is NOT RUN, not NOT GREEN.
capture "$WORK/2.out" env STAND_IN_RED='FooTest.Bar=CRASH' STAND_IN_GREEN='FooTest.Bar=SKIPPED' \
  "$repo/tooling/seen-red" --unit 'FooTest.Bar' "$WORK/breaks.diff"
[ "$RC" -eq 3 ] || fail "a test not run with the diffs out exited $RC, not 3"
has "$WORK/2.out" '^NOT RUN: FooTest\.Bar with the diffs out' ||
  fail "a test not run with the diffs out is not NOT RUN: $(grep -v '==>' "$WORK/2.out" | head -2)"

# 3. A mutation pass: a test that did not run kills no mutant, and lets none survive.
capture "$WORK/3.out" env STAND_IN_RED='FooTest.Bar=NOTRUN' \
  "$repo/tooling/seen-red" --any --no-green --unit 'FooTest.Bar:FooTest.Baz' "$WORK/breaks.diff"
[ "$RC" -eq 3 ] || fail "a mutation pass with a test not run exited $RC, not 3"
has "$WORK/3.out" '^Killed:' && fail "a test that never ran killed the mutant"
has "$WORK/3.out" '^Survived:' && fail "a mutant survived a suite one of whose tests never ran"
has "$WORK/3.out" '^NOT RUN: FooTest\.Bar' || fail "the mutation pass does not name the test that did not run"

# 4. The PC: tooling/pc-round's stand-in runs the stand-in launcher, red on its first
# round and green on its second, its log what a round prints, and the launcher's JSON in
# --results' folder when it is asked for one.
cat > "$repo/tooling/pc-round" <<'EOF'
#!/usr/bin/env bash
results="" unit="" dry=0
while [ $# -gt 0 ]; do
  case "$1" in
    --results) results="$2"; shift ;;
    --unit) unit="$2"; shift ;;
    --config|--repeat|--components|--browser) shift ;;
    --dry-run) dry=1 ;;
  esac
  shift
done
[ "$dry" = 0 ] || { echo "both checkouts at aaaaaaaaaaaa"; exit 0; }
n=$(( $(cat "$WORK/rounds" 2>/dev/null || echo 0) + 1 ))
echo "$n" > "$WORK/rounds"
plan="$STAND_IN_RED"; [ "$n" = 1 ] || plan=""
echo "== start"
args=(--gtest_filter="$unit")
if [ -n "$results" ]; then mkdir -p "$results"; args+=(--test-launcher-summary-output="$results/unit-1.json"); fi
STAND_IN_PLAN="$plan" unit_tests "${args[@]}" > "$WORK/pc-unit.out"
echo "== unit run 1 exit=$? $(date +%T)"
grep -E 'CRASHED|tests? (crashed|not run)|^    ' "$WORK/pc-unit.out"
echo "== ROUND_DONE $(date +%T)"
EOF
chmod +x "$repo/tooling/pc-round"
stub ssh <<'EOF'
case "$*" in
  *Get-Process*|*New-Item*) exit 0 ;;
  *bash.exe*) echo SEEN_RED_RC=0 ;;
esac
EOF
stub scp <<'EOF'
exit 0
EOF
export WORK
capture "$WORK/4.out" env STEDDING_PC_HOST=pc 'STEDDING_PC_SRC=C:\src' \
  "$repo/tooling/seen-red" --pc --unit 'FooTest.Crash:FooTest.Bar' "$WORK/breaks.diff"
[ "$RC" -eq 3 ] || fail "the PC run with a test not run exited $RC, not 3: $(grep -v '==>' "$WORK/4.out" | head -3)"
has "$WORK/4.out" '^NOT RED: FooTest\.Bar passed' && fail "a test that never ran on the PC passed"
has "$WORK/4.out" '^NOT RUN: FooTest\.Bar with breaks\.diff in' || fail "the PC run does not say FooTest.Bar did not run"
has "$WORK/4.out" '^Seen red: FooTest\.Crash: breaks\.diff: crash' ||
  fail "the test that crashed on the PC is not seen red: $(grep -v '==>' "$WORK/4.out" | head -3)"
rm -f "$STUBS/ssh" "$STUBS/scp"

# 5. tooling/pc-round's own job: each run writes its launcher summary, says so, and its log
# lists the tests that did not run; --results brings the summaries back to the Mac.
install_tooling "$repo" pc-round
sed '$d' "$repo/tooling/pc-round" > "$repo/tooling/pc-round-lib.sh"
pcsrc="$WORK/pcsrc" job_dir="$WORK/job"
make_repo "$pcsrc"
mkdir -p "$pcsrc/out/win-release" "$job_dir"
ln -sf "$WORK/unit_tests" "$pcsrc/out/win-release/unit_tests.exe"
printf '{}\n' > "$job_dir/old-1.json"
stub cygpath <<'EOF'
for a in "$@"; do last="$a"; done
echo "$last"
EOF
# shellcheck disable=SC2016  # expanded by the inner shell
capture "$WORK/write.out" "$TEST_BASH" -c 'cd "$1" && . ./pc-round-lib.sh &&
  write_job "$2/job.sh" "$3" "C:\\repo" "C:\\depot" "C:\\vpy" "C:\\src" 0 unit_tests 1 \
    "FooTest.Crash:FooTest.Bar" "" "" "" "" 0 win-release' _ "$repo/tooling" "$WORK" "$pcsrc"
[ "$RC" -eq 0 ] || fail "write_job exited $RC: $(tail -3 "$WORK/write.out")"
sed "s|^J=/tmp/stedding-pc-round\$|J=$job_dir|" "$WORK/job.sh" > "$WORK/job-here.sh"
STAND_IN_PLAN="$STAND_IN_RED" "$TEST_BASH" "$WORK/job-here.sh" || true
has "$job_dir/round.log" '^1 test not run:$' || fail "the round's log does not say a test did not run: $(tail -6 "$job_dir/round.log")"
has "$job_dir/round.log" '^    FooTest\.Bar' || fail "the round's log does not name the test that did not run"
has "$job_dir/round.log" '^== results unit-1\.json$' || fail "the round does not name its launcher summary"
[ -s "$job_dir/unit-1.json" ] || fail "the run wrote no launcher summary"
[ -f "$job_dir/old-1.json" ] && fail "an earlier round's summary was left for this round's"
stub scp <<'EOF'
for a in "$@"; do from="$to"; to="$a"; done
cp "$STAND_IN_PC_TEMP/${from##*/}" "$to"
EOF
# shellcheck disable=SC2016  # expanded by the inner shell
capture "$WORK/fetch.out" env STAND_IN_PC_TEMP="$job_dir" "$TEST_BASH" -c 'cd "$1" && . ./pc-round-lib.sh &&
  pc_ps() { cat "$STAND_IN_PC_TEMP/round.log"; } && fetch_results host "$2"' _ "$repo/tooling" "$WORK/results"
[ "$RC" -eq 0 ] || fail "fetch_results exited $RC: $(tail -3 "$WORK/fetch.out")"
cmp -s "$job_dir/unit-1.json" "$WORK/results/unit-1.json" || fail "--results did not bring the run's summary back"

# 6. tooling/dev's leg names the tests that did not run, and a browser leg's go into the
# list run again alone.
sed '$d' "$repo/tooling/dev" > "$repo/tooling/dev-lib.sh"
mkdir -p "$CHROMIUM_ROOT/src/out/stand-in"
ln -sf "$WORK/unit_tests" "$CHROMIUM_ROOT/src/out/stand-in/unit_tests"
: > "$WORK/leg-failures"
# shellcheck disable=SC2016  # expanded by the inner shell
capture "$WORK/leg.out" env STEDDING_TEST_OUT=stand-in STEDDING_TEST_DISPLAY=native \
  LEG_FAILURES="$WORK/leg-failures" STAND_IN_PLAN="$STAND_IN_RED" \
  "$TEST_BASH" -c 'cd "$1" && . ./dev-lib.sh && run_leg unit_tests "FooTest.Crash:FooTest.Bar"' _ "$repo/tooling"
[ "$RC" -ne 0 ] || fail "a leg with a crash and a test not run passed"
has "$WORK/leg.out" '1 test not run' || fail "the leg does not say a test did not run: $(tail -5 "$WORK/leg.out")"
has "$WORK/leg.out" 'did not run.*FooTest\.Bar' || fail "the leg does not name the test that did not run"
grep -qx 'FooTest.Bar' "$WORK/leg-failures" || fail "the test that did not run is not run again alone"
grep -qx 'FooTest.Crash' "$WORK/leg-failures" || fail "the crash is no longer run again alone"
finish
