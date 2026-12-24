#!/usr/bin/env bash
# A Linux build kept the job count it began with: started beside a Windows build it ran on with
# its few jobs once that had ended, and one started first left the other no memory. Its count
# follows the memory while it runs now, by the rules of the Windows build
# (a5-win-build-jobs.ps1); a5-linux-build-memory.sh has what each minute says.
#
# A change of the count, the budget, Ctrl-C and kill all have to stop siso, which outlives the
# autoninja that started it. The stand-in siso stands where the real one does, in its output
# folder: looked for in the source folder it was never found on Linux, and built on. Another
# checkout's goes on: on the Mac it was stopped too, by any test that stopped a build beside it.
# shellcheck source-path=SCRIPTDIR
# shellcheck source=./lib.sh
. "$(cd "$(dirname "$0")" && pwd)/lib.sh"

stub_free_space
stub uname <<'EOF'
case "${1:-}" in -m) echo x86_64 ;; *) echo Linux ;; esac
EOF
stub nproc <<'EOF'
echo 32
EOF
tag=100.0.1.2
repo="$WORK/repo"
make_repo "$repo"
install_tooling "$repo" lib.sh build-chromium
mkdir -p "$repo/tooling/args"
echo 'is_debug = false' > "$repo/tooling/args/test.gn"
printf '0.2.1\n' > "$repo/VERSION"
# The memory the test says there is, whatever is kept of it.
cat >> "$repo/tooling/lib.sh" <<EOF
linux_memory_gb() { cat "$WORK/left"; }
linux_build_gb() { echo 0; }
EOF

export DEPOT_TOOLS_DIR="$WORK/depot_tools"
export CHROMIUM_ROOT="$WORK/chromium"
src="$CHROMIUM_ROOT/src"
make_repo "$src"
mkdir -p "$src/chrome"
echo "/out/" > "$src/.gitignore"
echo "MAJOR=100" > "$src/chrome/VERSION"
git -C "$src" add -A
git -C "$src" commit -q -m "upstream"
git -C "$src" tag "$tag"
write_pin "$repo" "$tag" "$(git -C "$src" rev-parse HEAD)"
lock="$src/out/test/.stedding-build.lock.d"

# siso: goes into its output folder, notes its process, and builds until $WORK/done exists
# (another checkout's, until its own does).
# Told to stop, it says so in $WORK/told and takes a moment, or as long as $WORK/slow exists.
cat > "$WORK/siso" <<EOF
#!/usr/bin/env bash
while [ "\$1" != -C ]; do shift; done
cd "\$2" || exit 1
trap 'echo \$\$ >> "$WORK/told"; while [ -f "$WORK/slow" ]; do /bin/sleep 0.05; done; /bin/sleep 0.3; exit 143' TERM
until="$WORK/other/done"
if [ "\$PWD" -ef "$src/out/test" ]; then
  until="$WORK/done"
  if [ -s "$WORK/siso.pid" ] && kill -0 "\$(cat "$WORK/siso.pid")" 2>/dev/null; then touch "$WORK/beside"; fi
  echo \$\$ > "$WORK/siso.pid"
fi
while [ -d "$WORK" ] && [ ! -f "\$until" ]; do /bin/sleep 0.05; done
EOF
mkdir -p "$DEPOT_TOOLS_DIR"
printf '#!/usr/bin/env bash\nexit 0\n' > "$DEPOT_TOOLS_DIR/gn"
cat > "$DEPOT_TOOLS_DIR/autoninja" <<EOF
#!/usr/bin/env bash
echo "\$*" >> "$WORK/runs"
"$WORK/siso" ninja --offline "\$@" &
wait \$!
EOF
chmod +x "$WORK/siso" "$DEPOT_TOOLS_DIR/gn" "$DEPOT_TOOLS_DIR/autoninja"
# As many compilers as there can be jobs, and the siso that are there.
real_pgrep="$(command -v pgrep)"
stub pgrep <<EOF
case "\$*" in *clang*) seq 32 ;; *) exec "$real_pgrep" "\$@" ;; esac
EOF
# The script's seconds and minutes are moments. While a siso is slow to end they are longer, or
# the script would lose patience and end it by force.
stub sleep <<EOF
if [ -f "$WORK/slow" ]; then exec /bin/sleep 1; fi
exec /bin/sleep 0.05
EOF
# Half a minute goes by at each look at the clock, once $WORK/clock exists.
real_date="$(command -v date)"
stub date <<EOF
if [ -f "$WORK/clock" ] && [ "\$*" = +%s ]; then
  now=\$((\$(cat "$WORK/clock") + 30))
  echo "\$now" | tee "$WORK/clock"
else
  exec "$real_date" "\$@"
fi
EOF

# The same build in another checkout, which none of this may stop.
mkdir -p "$WORK/other/out/test"
(cd "$WORK/other" && exec "$WORK/siso" ninja --offline -C out/test chrome) &
other=$!

# soon COMMAND...: waits until COMMAND succeeds, and no longer than the build runs. The two
# minutes only end a test that hangs.
soon() {
  local tries=1200
  until "$@"; do
    tries=$((tries - 1))
    [ "$tries" -gt 0 ] || return 1
    if over; then "$@"; return; fi
    /bin/sleep 0.1
  done
}
over() { ! kill -0 "$build" 2>/dev/null; }
runs() { if [ -f "$WORK/runs" ]; then grep -c . "$WORK/runs" || true; else echo 0; fi; }
# shellcheck disable=SC2329  # called through soon
ran() { [ "$(runs)" -ge "$1" ] && [ -s "$WORK/siso.pid" ]; }
siso_runs() { [ -s "$WORK/siso.pid" ] && kill -0 "$(cat "$WORK/siso.pid")" 2>/dev/null; }
# looked N OUT: the build has looked at its job count N times.
# shellcheck disable=SC2329  # called through soon
looked() { [ "$(grep -c 'progress:' "$2" || true)" -ge "$1" ]; }
# begin OUT ARGS...: a build in the background, its process in $build, once its siso runs. In a
# group of its own that heeds Ctrl-C, as in a terminal: tooling/tests/run starts the tests in the
# background, where INT is ignored, and a bash cannot take that back.
begin() {
  out="$1"
  shift
  rm -f "$WORK/done" "$WORK/runs" "$WORK/siso.pid" "$WORK/told"
  perl -e 'setpgrp(0, 0); $SIG{INT} = "DEFAULT"; exec @ARGV' \
    "$TEST_BASH" "$repo/tooling/build-chromium" test chrome "$@" > "$out" 2>&1 &
  build=$!
  soon ran 1 || fail "the build never started: $(tail -1 "$out")"
}
# ended WANT WHAT: the build's exit code, once it has ended.
ended() {
  local status=0
  if ! soon over; then
    fail "$2: it goes on"
    kill -9 "$build"
  fi
  wait "$build" 2>/dev/null || status=$?
  [ "$status" -eq "$1" ] || fail "$2: exit $status, not $1: $(tail -1 "$out")"
}
# all_gone WHAT: a build that was stopped has left no siso and no lock.
all_gone() {
  if siso_runs; then
    fail "$1: siso still runs"
    kill -9 "$(cat "$WORK/siso.pid")"
  fi
  [ ! -d "$lock" ] || fail "$1: the lock is left"
}
# run_is N JOBS
run_is() {
  local got
  got="$(sed -n "$1p" "$WORK/runs")"
  [ "$got" = "-C out/test -j $2 chrome" ] || fail "start $1 of the build: '$got', not $2 jobs"
}

# Another build takes the memory, and gives it back: fewer jobs, then more, though not as many
# as ran out of it. One siso at a time.
echo 20 > "$WORK/left"
begin "$WORK/build.out" --budget 0
run_is 1 20
echo 0 > "$WORK/left"
soon ran 2 || fail "with no memory left the build was not started again: $(tail -1 "$out")"
run_is 2 4
echo 30 > "$WORK/left"
soon ran 3 || fail "with memory again the build was not started again: $(tail -1 "$out")"
run_is 3 16
touch "$WORK/done"
ended 0 "a build whose count changed"
has "$WORK/build.out" 'jobs:    20 -> 4' || fail "the log does not say that the count changed"
[ ! -e "$WORK/beside" ] || fail "a siso was started beside the one it follows"

# A number the person set stays.
echo 0 > "$WORK/left"
STEDDING_LINUX_JOBS=20 begin "$WORK/set.out" --budget 0
soon looked 15 "$WORK/set.out" || fail "a build with a set count did not go on"
run_is 1 20
[ "$(runs)" -eq 1 ] || fail "a count the person set was changed"
touch "$WORK/done"
ended 0 "a build with a set count"

# kill, Ctrl-C and the budget.
echo 20 > "$WORK/left"
begin "$WORK/term.out" --budget 0
kill -TERM "$build"
ended 143 "a build sent TERM"
all_gone "after TERM"
begin "$WORK/int.out" --budget 0
# To the whole group, as a terminal sends it.
kill -INT -- "-$build"
ended 130 "a build sent INT"
all_gone "after INT"
echo 1000 > "$WORK/clock"
begin "$WORK/budget.out" --budget 2
ended 1 "a build over its budget"
rm "$WORK/clock"
has "$WORK/budget.out" 'stopped by the budget' || fail "the budget did not stop the build: $(tail -1 "$WORK/budget.out")"
all_gone "after the budget"

# kill while the build waits for the old siso to end before it goes on with fewer jobs.
touch "$WORK/slow"
begin "$WORK/between.out" --budget 0
echo 0 > "$WORK/left"
soon test -s "$WORK/told" || fail "the first siso was not told to stop"
kill -TERM "$build"
soon has "$WORK/between.out" 'terminated: stopping the build' || fail "TERM was not heeded"
[ -d "$lock" ] || fail "the lock is gone while siso still runs"
rm "$WORK/slow"
ended 143 "a build sent TERM between two starts"
all_gone "after TERM between two starts"
[ "$(runs)" -eq 1 ] || fail "the build was started again after TERM"

kill -0 "$other" 2>/dev/null || fail "another checkout's build was stopped"
touch "$WORK/other/done"
wait "$other" || true
finish
