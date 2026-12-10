#!/usr/bin/env bash
# tooling/leftovers stands back while a build or another tooling command runs, and took
# its own caller for one: tooling/seen-red runs `leftovers --clean` after every browser
# round, and leftovers found seen-red running, so it never cleaned anything (BACKLOG
# S-579, the 2026-11-22 review's unread chunk T04; tooling\win\leftovers.ps1 had the
# same fault, c11). Its callers are left out now; any other tooling command still counts.
# Only the list runs here, never --clean, and `ps` shows only this test's processes.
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
# A caller named as seen-red is, running leftovers and waiting for it.
cat > "$repo/tooling/seen-red" <<'EOF2'
#!/usr/bin/env bash
"$(dirname "$0")/leftovers"
EOF2
# Another tooling command, running beside it.
cat > "$repo/tooling/dev" <<'EOF2'
#!/usr/bin/env bash
sleep 30
EOF2
chmod +x "$repo/tooling/seen-red" "$repo/tooling/dev"

capture "$WORK/caller.out" "$repo/tooling/seen-red"
has "$WORK/caller.out" 'another tooling command is running' &&
  fail "leftovers took its caller for another tooling command: $(grep -m1 'tooling command' "$WORK/caller.out")"

"$repo/tooling/dev" &
sibling=$!
sleep 1
capture "$WORK/sibling.out" "$repo/tooling/leftovers"
kill "$sibling" 2>/dev/null || true
wait "$sibling" 2>/dev/null || true
has "$WORK/sibling.out" 'another tooling command is running' ||
  fail "leftovers did not see another tooling command running beside it"
finish
