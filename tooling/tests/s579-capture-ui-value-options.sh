#!/usr/bin/env bash
# tooling/capture-ui adds the default page unless a URL is given, and must skip the value
# of every option of capture-state's that takes one. It did not know --sidebar-width, so
# "--sidebar-width 300" read 300 as the page and the default page was dropped. Each option
# capture-state reads with a value is tried here, so a new one cannot drift the same way.
# shellcheck source-path=SCRIPTDIR
# shellcheck source=./lib.sh
. "$(cd "$(dirname "$0")" && pwd)/lib.sh"

repo="$WORK/repo"
make_repo "$repo"
install_tooling "$repo" capture-ui
cat > "$repo/tooling/capture-state" <<'STUB'
#!/usr/bin/env bash
printf '%s\n' "$@"
STUB
chmod +x "$repo/tooling/capture-state"

options="$(sed -n 's/^ *\(--[a-z-]*\)).*shift 2.*$/\1/p' "$TOOLING/capture-state")"
[ -n "$options" ] || fail "read no value-taking options from capture-state"
for option in $options; do
  case "$option" in --url|--page|--out) continue ;; esac
  capture "$WORK/out" "$TEST_BASH" "$repo/tooling/capture-ui" "$option" 300
  [ "$RC" -eq 0 ] || fail "$option 300: exit $RC"
  has "$WORK/out" '^https://example\.com/$' || fail "$option 300: the default page was dropped"
done

finish
