#!/usr/bin/env bash
# tooling/linux/AppRun asked `unshare` whether the sandbox's user namespaces are allowed. AppArmor
# answers by program: where unshare has a profile that allows them and the browser has none, the
# check passed and the browser then stopped with nothing said (docs/features/linux.md X16, BACKLOG
# S-836). Here unshare always succeeds, and the two files of /proc are the test's own.
# shellcheck source-path=SCRIPTDIR
# shellcheck source=./lib.sh
. "$(cd "$(dirname "$0")" && pwd)/lib.sh"

image="$WORK/image"
proc="$WORK/proc"
mkdir -p "$image/opt/stedding" "$proc"
sed -e "s|/proc/self/attr/current|$proc/current|" \
  -e "s|/proc/sys/kernel/apparmor_restrict_unprivileged_userns|$proc/restrict|" \
  "$TOOLING/linux/AppRun" >"$image/AppRun"
printf '#!/bin/sh\necho started\n' >"$image/opt/stedding/stedding"
chmod +x "$image/AppRun" "$image/opt/stedding/stedding"
for tool in unshare zenity kdialog notify-send; do
  stub "$tool" <<'SH'
exit 0
SH
done

# expect started|stopped CONTEXT RESTRICTED: "" for a file that is not there.
expect() {
  rm -f "$proc/current" "$proc/restrict"
  [ -z "$2" ] || printf '%s\n' "$2" >"$proc/current"
  [ -z "$3" ] || printf '%s\n' "$3" >"$proc/restrict"
  capture "$WORK/out" sh "$image/AppRun"
  if [ "$1" = started ]; then
    { [ "$RC" -eq 0 ] && [ "$(cat "$WORK/out")" = started ]; } ||
      fail "'$2', restricted '$3': did not start: $(head -1 "$WORK/out")"
  else
    { [ "$RC" -eq 1 ] && has "$WORK/out" 'cannot start here' && ! has "$WORK/out" '^started$'; } ||
      fail "'$2', restricted '$3': went on to the browser with no word"
  fi
}
expect stopped unconfined 1
expect started 'stedding-appimage (unconfined)' 1
expect started unconfined 0
expect started unconfined ""
expect started "" ""
finish
