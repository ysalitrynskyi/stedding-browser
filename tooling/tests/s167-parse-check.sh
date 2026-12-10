#!/usr/bin/env bash
# tooling/check-repo parse: every tracked Python file (and script with a python shebang)
# parses, and every PowerShell file where PowerShell is installed. CI parsed none of the
# Python that tooling/tests does not run, and no PowerShell at all.
# shellcheck source-path=SCRIPTDIR
# shellcheck source=./lib.sh
# shellcheck disable=SC2016  # PowerShell text, written as it is
. "$(cd "$(dirname "$0")" && pwd)/lib.sh"

repo="$WORK/repo"
make_repo "$repo"
install_tooling "$repo" check-repo || finish
printf 'def fine():\n    return 1\n' > "$repo/tooling/good.py"
printf '#!/usr/bin/env python3\nprint("fine")\n' > "$repo/tooling/good-script"
printf 'param([string]$Name)\nWrite-Output "hello $Name"\n' > "$repo/tooling/good.ps1"
git -C "$repo" add -A
git -C "$repo" commit -q -m "good"

capture "$WORK/good.out" python3 "$repo/tooling/check-repo" parse
[ "$RC" -eq 0 ] || fail "check-repo parse failed on files that parse: $(grep -v '^ *ok' "$WORK/good.out" | head -3)"

printf 'def broken(:\n    return 1\n' > "$repo/tooling/bad.py"
printf '#!/usr/bin/env python3\nprint("unclosed"\n' > "$repo/tooling/bad-script"
git -C "$repo" add -A
git -C "$repo" commit -q -m "bad python"
capture "$WORK/bad.out" python3 "$repo/tooling/check-repo" parse
[ "$RC" -ne 0 ] || fail "check-repo parse passed a Python file that does not parse"
has "$WORK/bad.out" 'tooling/bad\.py:1' || fail "the broken .py is not named"
has "$WORK/bad.out" 'tooling/bad-script:' || fail "the broken python script without .py is not named"

if command -v powershell >/dev/null 2>&1 || command -v pwsh >/dev/null 2>&1; then
  git -C "$repo" rm -q tooling/bad.py tooling/bad-script
  printf 'function Broken {\n  if ($true) {\n    Write-Output "no close"\n}\n' > "$repo/tooling/bad.ps1"
  git -C "$repo" add -A
  git -C "$repo" commit -q -m "bad powershell"
  capture "$WORK/ps.out" python3 "$repo/tooling/check-repo" parse
  [ "$RC" -ne 0 ] || fail "check-repo parse passed a PowerShell file that does not parse"
  has "$WORK/ps.out" 'tooling/bad\.ps1:' || fail "the broken .ps1 is not named"
  has "$WORK/ps.out" 'good\.ps1' && fail "a PowerShell file that parses is reported"
else
  echo "no PowerShell here: its half runs where powershell or pwsh is installed (CI)"
fi
finish
