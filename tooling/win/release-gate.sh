#!/usr/bin/env bash
# The Windows release gate on the PC, in one detached job: the shipping build and its whole
# suites, the installer, the update from the previous release, the installer's cycle, the
# acceptance parts, then the DCHECK build and its suites, then the ASan build and its suites.
# Then the ARM64 build and its per-user installer (ADR 0041), which no suite runs: nothing here
# is ARM64, and GitHub's ARM runner tries it (.github/workflows/arm.yml).
# The shipping evidence comes first: a sanitizer build after a wide change can take hours
# (a cold win-asan build is a few of them), and no build runs beside a suite. One log, one
# finish line.
#
#   tooling/win/release-gate.sh <version> <previous version> [--tree <hash>] [--no-drive] [--no-sanitizers] [--no-arm]
#
# Start it in the signed-in user's session, detached (docs/AGENT-LOOP.md, "Long jobs"; trap 40):
#   powershell -File tooling\win\run-in-session.ps1 -Script tooling\win\release-gate.sh -Arguments '0.6.1 0.6.0'
# Wait for its log, %TEMP%\stedding-gate\gate-<version>.log, to end in GATE_DONE. Markers on
# the way: BUILDS_DONE, RELEASE_DONE, INSTALLER_DONE, ACCEPTANCE_DONE, ARM_DONE, CHECKS_DONE,
# ASAN_DONE.
#
# --tree <hash>    stop unless the checkout's tree is that one (the Mac's, after a bundle sync)
# --no-drive       skip the acceptance parts, which press real keys (ask the operator first;
#                  AGENTS.md, red lines)
# --no-sanitizers  skip the win-checks and win-asan builds and their suites
# --no-arm         skip the win-arm64-release build and its installer
#
# Needs STEDDING_CHROMIUM_SRC (the checkout, as Windows writes it), STEDDING_DEPOT_TOOLS and
# STEDDING_VPYTHON_ROOT, as tooling/win/build.ps1 does. dist\Stedding-<previous>-win-x64.exe must be
# there for the update and the cycle (`gh release download v<previous> -p '*win-x64.exe' -D dist`).
# VERSION is set to <version> for the run and put back at the end; a run that is killed leaves
# it set: `git checkout -- VERSION`.
set -u

usage() { sed -n '6,7p' "$0" | sed 's/^# *//' >&2; exit 2; }
[ $# -ge 2 ] || usage
version="$1" from="$2"
shift 2
tree="" drive=1 sanitizers=1 arm=1
while [ $# -gt 0 ]; do
  case "$1" in
    # An empty or missing hash is refused: it skipped the tree check without a word.
    --tree) [ -n "${2:-}" ] || usage; tree="$2"; shift ;;
    --no-drive) drive=0 ;;
    --no-sanitizers) sanitizers=0 ;;
    --no-arm) arm=0 ;;
    *) usage ;;
  esac
  shift
done

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
: "${STEDDING_CHROMIUM_SRC:?set it to the Chromium checkout, as Windows writes it}"
: "${STEDDING_DEPOT_TOOLS:?set it as for tooling/win/build.ps1}"
: "${STEDDING_VPYTHON_ROOT:?set it as for tooling/win/build.ps1}"
CHROMIUM_SRC="$(cygpath -u "$STEDDING_CHROMIUM_SRC")"
export CHROMIUM_SRC STEDDING_CHROMIUM_SRC STEDDING_DEPOT_TOOLS STEDDING_VPYTHON_ROOT
export STEDDING_TEST_BUDGET_S="${STEDDING_TEST_BUDGET_S:-18000}"
D="$(cygpath -u "${TEMP:-/tmp}")/stedding-gate"
mkdir -p "$D"
LOG="$D/gate-$version.log"
exec >"$LOG" 2>&1
win() { cygpath -w "$1"; }
mark() { echo "== $* $(date +%T)"; }

PICK='==> [a-z_]+: [0-9]+ tests|wall time|SUCCESS|tests? (failed|crashed|timed out|skipped|not run|had unknown result)|did not run|^\[  FAILED  \]|^    [A-Za-z]+Test\.|Tests took|again alone|fails alone|passed alone|DCHECK|dangling|AddressSanitizer|Check failed'

mark "gate $from -> $version, tree $(git -C "$CHROMIUM_SRC" rev-parse 'HEAD^{tree}')"
if [ -n "$tree" ] && [ "$(git -C "$CHROMIUM_SRC" rev-parse 'HEAD^{tree}')" != "$tree" ]; then
  mark "the checkout is not on tree $tree: stop"
  mark GATE_DONE
  exit 1
fi
cd "$ROOT" || exit 1
mark "repo $(git log --oneline -1 | cut -c1-80)"
old_version="$(cat VERSION)"
printf '%s\n' "$version" >VERSION
restore_version() { printf '%s\n' "$old_version" >VERSION; }
trap restore_version EXIT

build() {  # <config> <jobs> <targets>
  local status="$CHROMIUM_SRC/out/$1/supervisor.log" rc
  mark "build $1 $3"
  # The verdict is this build's alone. build-until-done.ps1 only appends to its log, so a
  # supervisor that died before its finish line left the last build's SUPERVISOR_EXIT=0
  # as the last line: the old log moves aside, and the supervisor's exit status counts too.
  [ ! -f "$status" ] || mv -f "$status" "$status.previous"
  powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$(win "$ROOT/tooling/win/build-until-done.ps1")" \
    -Config "$1" -Jobs "$2" -ChunkMinutes 60 -MaxChunks 8 -Src "$STEDDING_CHROMIUM_SRC" -Targets "$3" 2>&1 | tail -1
  rc="${PIPESTATUS[0]}"
  if [ "$rc" -ne 0 ] ||
     ! grep -a 'SUPERVISOR_EXIT=' "$status" 2>/dev/null | tail -1 | grep -q 'SUPERVISOR_EXIT=0'; then
    mark "$1 BUILD FAILED (supervisor exit $rc)"
    grep -a -E 'error' "$CHROMIUM_SRC/out/$1/build.log" | grep -v clang-cl | tail -20
    return 1
  fi
}
# The memory in use through a leg, in gate-<version>-<config>-<leg>.memory, and its highest
# line in the gate's log: ASan's browser leg has run Windows out of it (BACKLOG S-783).
memory_log() {  # start|stop <file>
  if [ "$1" = start ]; then
    rm -f "$2" "$2.stop"
    powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$(win "$ROOT/tooling/win/memory-log.ps1")" \
      -Log "$(win "$2")" -Stop "$(win "$2.stop")" >/dev/null 2>&1 &
  else
    : >"$2.stop"
    mark "most memory: $(tr -d '\r' <"$2" 2>/dev/null | sort -t= -k2,2nr | head -1)"
  fi
}
legs() {  # <config> <leg>...
  local cfg="$1" leg
  shift
  for leg in "$@"; do
    memory_log start "$D/gate-$version-$cfg-$leg.memory"
    STEDDING_TEST_OUT="$cfg" STEDDING_TEST_LOG="$D/gate-$version-$cfg-$leg" \
      tooling/dev test "$leg" --no-build >"$D/gate-$version-$cfg-$leg.out" 2>&1
    mark "$cfg $leg exit=$?"
    memory_log stop "$D/gate-$version-$cfg-$leg.memory"
    grep -aE "$PICK" "$D/gate-$version-$cfg-$leg.out" | cut -c1-240 | tail -40
  done
}
clean() {
  local _ r
  for _ in 1 2 3; do
    r="$(powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$(win "$ROOT/tooling/win/leftovers.ps1")" \
      -Clean -Src "$STEDDING_CHROMIUM_SRC" 2>&1 | tr -d '\r')"
    printf '%s\n' "$r" | tail -1
    printf '%s\n' "$r" | grep -q 'nothing left over' && break
    sleep 15
  done
}
run_ps() { powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$(win "$ROOT/tooling/win/$1")" "${@:2}"; }
# <windows path>: the FileVersion of its version resource, or nothing when it is not there.
file_version() {
  powershell.exe -NoProfile -Command \
    "(Get-Item -LiteralPath '$1' -ErrorAction SilentlyContinue).VersionInfo.FileVersion" 2>/dev/null |
    tr -d '\r'
}

ok_release=0 ok_checks=0 ok_asan=0 ok_arm=0
# Jobs 0: build.ps1 sizes each chunk from the free memory (trap 54), so a Linux build in WSL
# can run at the same time; each build's memory line lands in supervisor.log.
build win-release 0 chrome,unit_tests,stedding_browser_tests,mini_installer && ok_release=1
mark "BUILDS_DONE release=$ok_release"
if [ "$ok_release" -ne 1 ]; then
  mark GATE_DONE
  exit 1
fi
clean
legs win-release unit browser
mark RELEASE_DONE

# package ARCH [package-installer.ps1's arguments]: this gate's installer, or none. One of
# this version from an earlier round stays in dist/ when packaging fails, and was then
# checked, and counted for ARM64, as this gate's.
package() {
  local arch="$1" name rc
  shift
  name="dist/Stedding-$version-win-$arch.exe"
  rm -f "$name" "$name.sha256" "$name.build"
  run_ps package-installer.ps1 -Arch "$arch" "$@" -Src "$STEDDING_CHROMIUM_SRC" 2>&1 | tail -4
  rc="${PIPESTATUS[0]}"
  if [ "$rc" -ne 0 ] || [ ! -f "$name" ]; then
    mark "packaged $arch: FAILED (exit $rc)"
    return 1
  fi
  mark "packaged $arch: $(cat "$name.sha256" 2>/dev/null)"
}
ok_package=0
package x64 -Config win-release && ok_package=1
if [ "$ok_package" -ne 1 ]; then
  mark "no installer of this build: the installer checks did not run"
elif [ -f "dist/Stedding-$from-win-x64.exe" ]; then
  run_ps installer-gate.ps1 -Version "$version" -From "$from" -Log "$(win "$D/installer-$version.log")"
  grep -a -E 'refusing|installed:|after install|pill:|before the update|pins after|pin store|application dir|uninstall entry|^---|INSTALLER_CHECKS_DONE' \
    "$D/installer-$version.log" | cut -c1-240
else
  mark "no dist/Stedding-$from-win-x64.exe: the update and the cycle did not run"
fi
mark INSTALLER_DONE

if [ "$drive" -eq 1 ]; then
  sleep 120
  results="$(cygpath -u "$TEMP")/stedding-s173/results.txt"
  # The parts drive the installed Stedding, which is this gate's build only when the
  # installer gate put it there: with no previous installer, a refused install or a failed
  # package it is whatever was installed before, and its passes were credited to this
  # release (BACKLOG S-579).
  exe="${LOCALAPPDATA:?}\\Stedding\\Application\\chrome.exe"
  built="$(file_version "$(win "$ROOT/dist/Stedding-$version-win-x64.exe")")"
  installed="$(file_version "$exe")"
  parts="tst7 tst9 tst6"
  if [ -z "$built" ] || [ "$installed" != "$built" ]; then
    for part in $parts; do
      mark "acceptance $part: NOT RUN, the installed Stedding is ${installed:-missing} and this build's installer ${built:-missing}"
    done
    parts=""
  fi
  for part in $parts; do
    run_ps quiet-desktop.ps1
    # Each part's own results or none: one that stops before s173-live.ps1 writes them
    # must not be read as the part before it.
    rm -f "$results"
    powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$(win "$ROOT/tooling/acceptance/win/s173-live.ps1")" \
      -Part "$part" -Exe "$exe" 2>&1 | tail -1
    rc="${PIPESTATUS[0]}"
    if [ ! -f "$results" ]; then
      mark "acceptance $part: FAILED, no results.txt (exit $rc)"
    else
      cp "$results" "$D/gate-$version-acceptance-$part.txt" 2>/dev/null
      counts="pass=$(grep -a -c ' PASS ' "$results") fail=$(grep -a -c ' FAIL ' "$results")"
      if [ "$rc" -ne 0 ]; then
        mark "acceptance $part: FAILED, exit $rc; $counts"
      else
        mark "acceptance $part: $counts"
      fi
      grep -a -E ' FAIL |REFUSED|^ERROR ' "$results" | cut -c1-200 | head -12
    fi
    sleep 90
  done
fi
mark ACCEPTANCE_DONE

# ADR 0041: the ARM64 installer of the same tree, packed and checked (its version resource and
# its PE header's machine) by package-installer.ps1; publish-release uploads it beside the x64
# one, and publish-appcast.ps1 -Arch arm64 signs it and writes its feed item.
if [ "$arm" -eq 1 ]; then
  if build win-arm64-release 0 chrome,mini_installer; then
    package arm64 && ok_arm=1
  fi
fi
mark "ARM_DONE built=$ok_arm"

if [ "$sanitizers" -eq 1 ]; then
  build win-checks 0 unit_tests,stedding_browser_tests && ok_checks=1
fi
if [ "$ok_checks" -eq 1 ]; then
  clean
  legs win-checks unit browser
fi
mark "CHECKS_DONE built=$ok_checks"
if [ "$sanitizers" -eq 1 ]; then
  build win-asan 0 unit_tests,stedding_browser_tests && ok_asan=1
fi
if [ "$ok_asan" -eq 1 ]; then
  clean
  legs win-asan unit browser
fi
mark "ASAN_DONE built=$ok_asan"
clean
mark GATE_DONE
