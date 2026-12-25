#!/usr/bin/env bash
# tooling/arm-check passed: whether .github/workflows/arm.yml passed in check mode for a
# version, which the publishing tools ask before any ARM64 item goes out (ADR 0041, point 4).
# Nothing asked before S-736, and 0.7.9 and 0.7.10 went out unchecked. Only a finished, passed,
# newest run of that version in that mode is a yes; no answer from GitHub is a no.
# shellcheck source-path=SCRIPTDIR
# shellcheck source=./lib.sh
. "$(cd "$(dirname "$0")" && pwd)/lib.sh"

repo="$WORK/repo"
make_repo "$repo"
install_tooling "$repo" arm-check || finish
printf '0.9.1\n' > "$repo/VERSION"
git -C "$repo" remote add origin https://github.com/test/stedding
stub gh <<STUB
echo "gh \$*" >> "$WORK/calls"
if [ "\$1 \$2" = "release view" ]; then cat "$WORK/assets"; exit "\$(cat "$WORK/view")"; fi
cat "$WORK/runs"
exit "\$(cat "$WORK/status")"
STUB
for_python gh

# ask NAME STATUS RUNS...: what the tool says with these runs on GitHub and gh ending STATUS.
ask() {
  local name="$1" status="$2" IFS=,
  shift 2
  printf '[%s]\n' "$*" > "$WORK/runs"
  echo "$status" > "$WORK/status"
  capture "$WORK/$name.out" python3 -I "$repo/tooling/arm-check" passed
}
# refused NAME WHY RC: the last answer was a refusal that says why.
refused() {
  [ "$RC" -eq "$3" ] || fail "$1: exit $RC, not $3"
  has "$WORK/$1.out" "^REFUSED: .*$2" || fail "$1: it does not say '$2': $(head -1 "$WORK/$1.out")"
}

ask none 0
refused none 'no run of arm.yml that is the ARM check of 0.9.1' 1
has "$WORK/none.out" 'tooling/arm-check files' || fail "none: it does not name the command that makes the files"
has "$WORK/none.out" 'tooling/publish-side arm-check 0\.9\.1' || fail "none: it does not name the side release"
has "$WORK/none.out" 'gh workflow run arm.yml -R test/stedding -f mode=check -f side=0\.9\.1$' ||
  fail "none: it does not say how to start the check"

ask others 0 "$(arm_run "arm check 0.9.10" completed success)" "$(arm_run "arm check 0.9.1-beta.1" completed success)" \
  "$(arm_run "arm side 0.9.1" completed success)" "$(arm_run arm completed success)"
refused others 'no run of arm.yml' 1

ask running 0 "$(arm_run "arm check 0.9.1" in_progress "")"
refused running 'not finished' 1
has "$WORK/running.out" 'gh run watch 77' || fail "running: it does not say how to wait for it"

ask failed 0 "$(arm_run "arm check 0.9.1" completed success 2026-12-01T00:00:00Z)" \
  "$(arm_run "arm check 0.9.1" completed failure 2026-12-02T00:00:00Z)"
refused failed 'did not pass \(failure\)' 1
ask cancelled 0 "$(arm_run "arm check 0.9.1" completed cancelled)"
refused cancelled 'did not pass \(cancelled\)' 1

# The network, GitHub or the sign-in failing: gh exits 1, and may have printed a passed run.
ask offline 1 "$(arm_run "arm check 0.9.1" completed success)"
refused offline 'could not be asked' 2
ask empty 0
: > "$WORK/runs"
capture "$WORK/empty.out" python3 -I "$repo/tooling/arm-check" passed
refused empty 'could not be asked' 2
printf '{"message":"Not Found"}\n' > "$WORK/runs"
capture "$WORK/object.out" python3 -I "$repo/tooling/arm-check" passed
refused object 'could not be asked' 2

ask passed 0 "$(arm_run "arm check 0.9.1" completed failure 2026-12-01T00:00:00Z)" \
  "$(arm_run "arm check 0.9.1" completed success 2026-12-02T00:00:00Z)"
[ "$RC" -eq 0 ] || fail "passed: exit $RC: $(head -1 "$WORK/passed.out")"

if grep -v '^gh run list ' "$WORK/calls" >"$WORK/other"; then
  fail "it asked GitHub for more than its list of runs: $(head -1 "$WORK/other")"
fi

# The files about to go out: each the one the side release held when the check started.
files="$WORK/files"
mkdir -p "$files"
echo installer > "$files/Stedding-0.9.1-win-arm64.exe"
echo package > "$files/stedding-stable-150.9.1.999-1.aarch64.rpm"
# asset FILE SUFFIX UPDATED: the side release's copy of FILE, as GitHub gives it.
asset() {
  printf '{"name":"Stedding-side-arm-check-0.9.1-%s","digest":"sha256:%s","updatedAt":"%s"}' \
    "$2" "$(sha256sum "$files/$1" | cut -d' ' -f1)" "$3"
}
exe=Stedding-0.9.1-win-arm64.exe rpm=stedding-stable-150.9.1.999-1.aarch64.rpm
# compare NAME VIEW ASSETS...: the passed check of 2026-12-02, asked about both files.
compare() {
  local name="$1" IFS=,
  echo "$2" > "$WORK/view"
  shift 2
  printf '{"assets":[%s]}\n' "$*" > "$WORK/assets"
  capture "$WORK/$name.out" python3 -I "$repo/tooling/arm-check" passed --file "$files/$exe" --file "$files/$rpm"
}
early=2026-12-01T00:00:00Z late=2026-12-03T00:00:00Z
compare same 0 "$(asset $exe win-arm64.exe $early)" "$(asset $rpm aarch64.rpm $early)"
[ "$RC" -eq 0 ] || fail "same: exit $RC: $(head -1 "$WORK/same.out")"
compare missing 0 "$(asset $exe win-arm64.exe $early)"
refused missing 'did not run stedding-stable-.*has no such file' 1
compare replaced 0 "$(asset $exe win-arm64.exe $early)" "$(asset $rpm aarch64.rpm $late)"
refused replaced 'did not run stedding-stable-.*after the check had started' 1
compare no-answer 1 ""
refused no-answer 'could not be asked' 2
before="$(asset $exe win-arm64.exe $early)" also="$(asset $rpm aarch64.rpm $early)"
echo rebuilt > "$files/$exe"
compare rebuilt 0 "$before" "$also"
refused rebuilt 'did not run Stedding-0.9.1-win-arm64.exe: .*another build' 1
has "$WORK/rebuilt.out" 'tooling/arm-check files' || fail "rebuilt: it does not say how to check again"

# The workflow names its run as the tool looks for it.
name="$(sed -n 's/^run-name: *//p' "$TESTS_DIR/../../.github/workflows/arm.yml")"
name="${name//\$\{\{ inputs.mode \}\}/check}"
name="${name//\$\{\{ inputs.side \}\}/0.9.1}"
[ "$name" = "arm check 0.9.1" ] || fail "arm.yml names a check of 0.9.1 '$name', which the tool does not look for"
finish
