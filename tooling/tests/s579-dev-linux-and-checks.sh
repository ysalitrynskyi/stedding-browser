#!/usr/bin/env bash
# Five faults of tooling/dev found in the 2026-11-22 review's unread chunk T03 (BACKLOG
# S-579, T03-03 to T03-07):
#   - on Linux the check that no test writes to the person's data folder looked in the
#     Mac's Library folders, so it could never fire there (T03-03);
#   - `test` without --no-build built out/release, the Mac's configuration, while it ran
#     out/linux-release (T03-04);
#   - `check` ended at the first failing checker and hid the others (T03-05);
#   - the "a build is running" guard matched a siso command line nobody has: autoninja's
#     flags come before -C and the directory is relative (T03-06);
#   - `capture --assert` left its capture in the temporary folder when the assertion failed
#     (T03-07).
# The bash -c bodies are single-quoted on purpose: "$1" and "$*" expand in the child.
# shellcheck disable=SC2016
# shellcheck source-path=SCRIPTDIR
# shellcheck source=./lib.sh
. "$(cd "$(dirname "$0")" && pwd)/lib.sh"

repo="$WORK/repo"
make_repo "$repo"
install_tooling "$repo" dev lib.sh
write_pin "$repo" 1.0.0.1
# tooling/dev less its last line, `main "$@"`: its functions without a command.
sed '$d' "$repo/tooling/dev" >"$repo/tooling/dev-lib.sh"
stub uname <<'EOF2'
case "${1:-}" in -m) echo x86_64 ;; *) echo Linux ;; esac
EOF2

# T03-03: on Linux the person's data folders are under ~/.config.
# A runner may set XDG_CONFIG_HOME (GitHub's do); the default is what is tested here.
capture "$WORK/dirs.out" env -u XDG_CONFIG_HOME CHROMIUM_ROOT="$WORK/chromium" "$TEST_BASH" -c \
  'cd "$1" && . ./dev-lib.sh && person_data_dirs' _ "$repo/tooling"
has "$WORK/dirs.out" "$HOME/.config/stedding\$" || fail "no ~/.config/stedding among: $(cat "$WORK/dirs.out")"
if has "$WORK/dirs.out" 'Library'; then fail "Linux looks in a Mac folder: $(cat "$WORK/dirs.out")"; fi
mkdir -p "$HOME/.config/stedding/scoped_dir123"
capture "$WORK/left.out" env -u XDG_CONFIG_HOME CHROMIUM_ROOT="$WORK/chromium" "$TEST_BASH" -c \
  'cd "$1" && . ./dev-lib.sh && test_leftovers' _ "$repo/tooling"
has "$WORK/left.out" 'scoped_dir123$' || fail "a test's leftover in ~/.config/stedding is not seen: $(cat "$WORK/left.out")"

# T03-04: the build before a test run is the configuration the run uses.
capture "$WORK/build.out" env CHROMIUM_ROOT="$WORK/chromium" "$TEST_BASH" -c \
  'cd "$1" && . ./dev-lib.sh && cmd_build() { echo "BUILD $*"; exit 0; } && cmd_test unit' _ "$repo/tooling"
has "$WORK/build.out" '^BUILD linux-release unit_tests' ||
  fail "the test run's build is not linux-release: $(tail -3 "$WORK/build.out")"

# T03-05: every checker runs, and a failure of any is the exit status.
for c in check-repo check-shell check-gn check-seen-red; do
  cat >"$repo/tooling/$c" <<EOF2
#!/usr/bin/env bash
echo "$c ran" >> "$WORK/checks.log"
[ "$c" != check-repo ] || exit 3
EOF2
  chmod +x "$repo/tooling/$c"
done
capture "$WORK/check.out" env CHROMIUM_ROOT="$WORK/chromium" "$TEST_BASH" "$repo/tooling/dev" check
[ "$RC" -ne 0 ] || fail "dev check passed with check-repo failing"
for c in check-repo check-shell check-gn check-seen-red; do
  grep -q "^$c ran" "$WORK/checks.log" 2>/dev/null || fail "$c did not run after an earlier checker failed"
done

# T03-06: the guard sees autoninja's and siso's real command lines, not others'.
stub pgrep <<EOF2
# The command lines of running processes, one per line; pgrep -f matches an extended
# regular expression against them.
[ "\$1" = -f ] || exit 2
grep -Eq -- "\$2" "$WORK/processes" 
EOF2
running() {
  capture "$WORK/run.out" env CHROMIUM_ROOT="$WORK/chromium" "$TEST_BASH" -c \
    'cd "$1" && . ./dev-lib.sh && build_running' _ "$repo/tooling"
  [ "$RC" -eq 0 ]
}
printf '%s\n' 'siso ninja --quiet --batch=false --heartbeat_period=30s --offline -C out/release chrome' >"$WORK/processes"
running || fail "a siso build with a relative -C is not seen"
printf '%s\n' "siso ninja -C $WORK/chromium/src/out/release chrome" >"$WORK/processes"
running || fail "a siso build with an absolute -C is not seen"
printf '%s\n' 'siso ninja -C /elsewhere/out/release chrome' >"$WORK/processes"
if running; then fail "another checkout's build counts as this one's"; fi

# T03-07: a failed assertion leaves no capture behind.
cat >"$repo/tooling/capture-ui" <<'EOF2'
#!/usr/bin/env bash
while [ $# -gt 0 ]; do [ "$1" = --out ] && : >"$2"; shift; done
EOF2
printf '#!/usr/bin/env bash\nexit 1\n' >"$repo/tooling/assert-capture"
chmod +x "$repo/tooling/capture-ui" "$repo/tooling/assert-capture"
echo '{"capture":"tooling/capture-ui"}' >"$WORK/spec.json"
capture "$WORK/assert.out" env CHROMIUM_ROOT="$WORK/chromium" "$TEST_BASH" "$repo/tooling/dev" capture --assert "$WORK/spec.json"
[ "$RC" -ne 0 ] || fail "a failed assertion exits 0"
left="$(find "$TMPDIR" -name 'stedding-assert-*.png' 2>/dev/null)"
[ -z "$left" ] || fail "the failed assertion's capture is left: $left"
finish
