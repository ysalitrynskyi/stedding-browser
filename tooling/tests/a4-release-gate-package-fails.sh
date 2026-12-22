#!/usr/bin/env bash
# tooling/win/release-gate.sh dropped the packager's exit code: with this version's
# installer of an earlier round in dist/, a failed package was marked "packaged", the
# installer checks ran on the old file and ARM64 counted as built (audit 4).
# shellcheck source-path=SCRIPTDIR
# shellcheck source=./lib.sh
. "$(cd "$(dirname "$0")" && pwd)/lib.sh"

repo="$WORK/repo"
make_gate_repo "$repo"
echo ok > "$WORK/build-win-release"
echo ok > "$WORK/build-win-arm64-release"
mkdir -p "$repo/dist"
echo old > "$repo/dist/Stedding-0.2.0-win-x64.exe"
for arch in x64 arm64; do
  echo old > "$repo/dist/Stedding-0.2.1-win-$arch.exe"
  echo "old  Stedding-0.2.1-win-$arch.exe" > "$repo/dist/Stedding-0.2.1-win-$arch.exe.sha256"
  echo fail > "$WORK/package-$arch"
done
capture "$WORK/fail.out" "$repo/tooling/win/release-gate.sh" 0.2.1 0.2.0 --no-sanitizers
for arch in x64 arm64; do
  has "$GATE_LOG" "packaged $arch: FAILED" || fail "a failed $arch package is not marked failed"
  [ ! -f "$repo/dist/Stedding-0.2.1-win-$arch.exe" ] || fail "the earlier round's $arch installer is still in dist/"
done
has "$GATE_LOG" 'the installer checks did not run' || fail "the installer checks ran without this build's installer"
has "$GATE_LOG" 'ARM_DONE built=0' || fail "ARM64 counts as built: $(grep -a ARM_DONE "$GATE_LOG")"

rm "$WORK"/package-*
capture "$WORK/good.out" "$repo/tooling/win/release-gate.sh" 0.2.1 0.2.0 --no-sanitizers
has "$GATE_LOG" 'packaged x64: new' || fail "a good x64 package: $(grep -a 'packaged' "$GATE_LOG" | head -1)"
has "$GATE_LOG" 'ARM_DONE built=1' || fail "a good ARM64 package does not count"
finish
