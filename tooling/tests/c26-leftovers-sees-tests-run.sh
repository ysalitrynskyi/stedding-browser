#!/usr/bin/env bash
# tooling/leftovers --clean stands back while another tooling command runs, but it looked
# only for a command directly in tooling/: tooling/tests/run and the tests it runs were not
# seen. A --clean beside them deleted a running test's stedding-test.* folder, and the test
# failed with no output at all (s579-readme-idle-over-ten-minutes, 2026-12-11). Here a
# tooling/tests/run is running and a folder like a test's is in the temporary folder;
# --clean must say another tooling command is running and leave the folder. Then, with
# nothing running, a test's fresh folder must stay too. `ps` shows only this test's
# processes, and no output directory, server or disk image is in reach.
# shellcheck source-path=SCRIPTDIR
# shellcheck source=./lib.sh
. "$(cd "$(dirname "$0")" && pwd)/lib.sh"

stub_mac_uname
repo="$WORK/repo"
make_repo "$repo"
install_tooling "$repo" lib.sh leftovers
write_pin "$repo" 150.0.1.1
stub pgrep <<'EOF2'
exit 1
EOF2
stub lsof <<'EOF2'
exit 0
EOF2
stub hdiutil <<'EOF2'
exit 0
EOF2
stub ps <<EOF2
if [ "\$*" = "-axo pid=,command=" ]; then
  /bin/ps -axo pid=,command= | grep -F "$WORK/" || true
else
  /bin/ps "\$@"
fi
EOF2
# A test run under way: tooling/tests/run, and the folder its test made.
mkdir -p "$repo/tooling/tests" "$TMPDIR/stedding-test.running"
echo out > "$TMPDIR/stedding-test.running/out"
cat > "$repo/tooling/tests/run" <<'EOF2'
#!/usr/bin/env bash
sleep 120
EOF2
chmod +x "$repo/tooling/tests/run"
# Its output goes nowhere, and its sleep is ended with it: a sleep left holding this test's
# output would keep tooling/tests/run waiting for it.
"$repo/tooling/tests/run" >/dev/null 2>&1 &
runner=$!
# Until ps shows it, not for a second.
for _ in $(seq 1 200); do
  /bin/ps -o command= -p "$runner" | matches -F "$repo/tooling/tests/run" && break
  sleep 0.1
done
capture "$WORK/clean.out" "$repo/tooling/leftovers" --clean
# It failed once in a full run on a loaded Mac and never alone (2026-12-22, cause not found).
shown="$(/bin/ps -o stat=,etime=,command= -p "$runner" || echo gone)"
pkill -P "$runner" 2>/dev/null || true
kill "$runner" 2>/dev/null || true
wait "$runner" 2>/dev/null || true
has "$WORK/clean.out" 'another tooling command is running' ||
  fail "leftovers --clean did not see tooling/tests/run running beside it: ps shows [$shown], it said: $(tail -1 "$WORK/clean.out")"
[ -f "$TMPDIR/stedding-test.running/out" ] ||
  fail "leftovers --clean deleted a running test's folder"

# With nothing else running, a test may start after --clean has looked: a test's folder
# under ten minutes old stays, an older one (a killed test's) goes, as does any other
# stedding-* folder.
rm -rf "$TMPDIR/stedding-test.running"
mkdir -p "$TMPDIR/stedding-test.fresh" "$TMPDIR/stedding-test.old" "$TMPDIR/stedding-copy.fresh"
touch -t 202601010000 "$TMPDIR/stedding-test.old"
capture "$WORK/quiet.out" "$repo/tooling/leftovers" --clean
[ "$RC" -eq 0 ] || fail "leftovers --clean with nothing running failed: $(tail -1 "$WORK/quiet.out")"
[ -d "$TMPDIR/stedding-test.fresh" ] || fail "leftovers --clean deleted a test's folder made a moment ago"
[ -d "$TMPDIR/stedding-test.old" ] && fail "leftovers --clean left a test's folder an hour old"
[ -d "$TMPDIR/stedding-copy.fresh" ] && fail "leftovers --clean left another stedding-* folder"
finish
