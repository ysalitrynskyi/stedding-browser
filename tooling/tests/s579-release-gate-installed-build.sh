#!/usr/bin/env bash
# tooling/win/release-gate.sh drives the installed Stedding for its acceptance parts, and
# never checked that it was the gate's build: with no previous installer in dist/, a
# refused install or a failed package, the parts ran on whatever was installed before and
# their passes were credited to this release (BACKLOG S-579, the 2026-11-22 review's unread
# chunk T08). They run only when the installed copy is this build's installer's version.
# shellcheck source-path=SCRIPTDIR
# shellcheck source=./lib.sh
. "$(cd "$(dirname "$0")" && pwd)/lib.sh"

repo="$WORK/repo"
make_gate_repo "$repo"
echo ok > "$WORK/build-win-release"
for part in tst7 tst9 tst6; do echo ok > "$WORK/part-$part"; done

# The release before is installed; this build's installer is another version.
echo 159.209.0.999 > "$WORK/version-chrome.exe"
echo 159.209.1.999 > "$WORK/version-Stedding-0.2.1-win-x64.exe"
capture "$WORK/old.out" "$repo/tooling/win/release-gate.sh" 0.2.1 0.2.0 --no-sanitizers --no-arm
has "$GATE_LOG" 'ACCEPTANCE_DONE' || fail "the gate did not reach ACCEPTANCE_DONE"
for part in tst7 tst9 tst6; do
  line="$(grep -a "acceptance $part" "$GATE_LOG" | head -1)"
  case "$line" in
    *"NOT RUN"*159.209.0.999*) ;;
    *) fail "$part ran on the release before installed: ${line:-nothing}" ;;
  esac
done

# This build installed: the parts run.
echo 159.209.1.999 > "$WORK/version-chrome.exe"
capture "$WORK/new.out" "$repo/tooling/win/release-gate.sh" 0.2.1 0.2.0 --no-sanitizers --no-arm
for part in tst7 tst9 tst6; do
  has "$GATE_LOG" "acceptance $part: pass=3 fail=0" ||
    fail "$part with this build installed: $(grep -a "acceptance $part" "$GATE_LOG" | head -1)"
done
finish
