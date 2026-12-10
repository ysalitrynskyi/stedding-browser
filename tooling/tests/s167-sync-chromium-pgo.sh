#!/usr/bin/env bash
# tooling/sync-chromium asks the gclient solution for PGO profiles on the Mac, whose
# official build needs them. The repair matched only an empty custom_vars: over one that
# held another variable it changed nothing and still printed "added checkout_pgo_profiles",
# and the build failed at gn gen long after. It adds the variable to any custom_vars now,
# and stops the sync when it cannot.
# shellcheck source-path=SCRIPTDIR
# shellcheck source=./lib.sh
. "$(cd "$(dirname "$0")" && pwd)/lib.sh"

stub_free_space
stub_mac_uname
repo="$WORK/repo"
make_sync_fixture "$repo" 100.0.1.2
mkdir -p "$CHROMIUM_ROOT"

solution() {  # <the solution's custom_vars line, or nothing>
  {
    echo 'solutions = ['
    echo '  { "name"        : "src",'
    echo '    "url"         : "https://chromium.googlesource.com/chromium/src.git",'
    echo '    "managed"     : False,'
    [ -z "$1" ] || echo "    $1"
    echo '  },'
    echo ']'
  } > "$CHROMIUM_ROOT/.gclient"
}
# What gclient itself would read: the file is Python.
asks_for_pgo() {
  python3 -I -c '
import sys
scope = {}
exec(open(sys.argv[1]).read(), {}, scope)
sys.exit(0 if scope["solutions"][0].get("custom_vars", {}).get("checkout_pgo_profiles") is True else 1)
' "$CHROMIUM_ROOT/.gclient"
}

for vars in '"custom_vars": {},' '"custom_vars": {"checkout_nacl": False},' "'custom_vars': {'checkout_nacl': False},"; do
  solution "$vars"
  capture "$WORK/sync.out" "$repo/tooling/sync-chromium" --nohooks
  [ "$RC" -eq 0 ] || fail "custom_vars $vars: the sync exited $RC: $(tail -1 "$WORK/sync.out")"
  asks_for_pgo || fail "custom_vars $vars: .gclient does not ask for PGO profiles after the sync"
  case "$vars" in
    *checkout_nacl*) grep -q checkout_nacl "$CHROMIUM_ROOT/.gclient" ||
                       fail "custom_vars $vars: the other variable was lost" ;;
  esac
done

# No custom_vars at all: said, and the sync stops before gclient syncs.
solution ""
rm -f "$WORK/calls.log"
capture "$WORK/none.out" "$repo/tooling/sync-chromium" --nohooks
[ "$RC" -ne 0 ] || fail "no custom_vars: the sync exited 0"
has "$WORK/none.out" 'added checkout_pgo_profiles' && fail "no custom_vars: it says it added the variable"
has "$WORK/calls.log" '^gclient sync' && fail "no custom_vars: gclient sync ran without PGO profiles"
finish
