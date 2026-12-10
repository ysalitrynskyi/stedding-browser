#!/usr/bin/env bash
# lib.sh's frontmost_pid, which the focus guards of tooling/launch-app's waits and
# tooling/capture-state read, names the app in front in both of lsappinfo's ways of
# printing a pid: '"pid"=123' before macOS 27 and '    pid = 123 ...' on it. It read only
# the first, so on macOS 27 no app was ever in front and a launched browser that took the
# focus went unnoticed.
# shellcheck source-path=SCRIPTDIR
# shellcheck source=./lib.sh
. "$(cd "$(dirname "$0")" && pwd)/lib.sh"

repo="$WORK/repo"
make_repo "$repo"
install_tooling "$repo" lib.sh
write_pin "$repo" 100.0.1.2

stub lsappinfo <<STUB
case "\$1" in
  front) echo 'ASN:0x0-0x2d02d:' ;;
  info)
    echo '[ NULL ]  [ NULL ]  '
    echo '    bundleID=[ NULL ] '
    printf "\$(cat "$WORK/format")\n" 4321
    echo '    ppid = 1' ;;
esac
STUB

for format in '"pid"=%s' '    pid = %s !cgsConnection !signalled type=[ NULL ]  Arch=!!none '; do
  printf '%s\n' "$format" > "$WORK/format"
  # shellcheck disable=SC2016  # expanded by the bash that sources lib.sh
  front="$(STEDDING_ROOT="$repo" "$TEST_BASH" -c '. "$1/tooling/lib.sh"; frontmost_pid' _ "$repo" 2>&1)" || true
  [ "$front" = 4321 ] || fail "'$format': frontmost_pid said '$front', not 4321"
done

finish
