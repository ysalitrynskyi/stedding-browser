<#
tooling\win\publish-appcast.ps1 -Arch arm64 wrote the ARM64 installer's item, which cannot be
withdrawn, with no ARM machine having run it (ADR 0041, point 4; S-736). It asks
tooling\arm-check first, -Check too, and stops unless the version's ARM check has passed. The
local feed (-Feed), which that check reads, and the x64 item are not asked about. Windows
PowerShell 5.1, on the PC:

  powershell -NoProfile -ExecutionPolicy Bypass -File tooling\tests\s736-publish-appcast-arm-check.ps1

-Tooling names the tooling folder under test (default: the one holding this file). gh is a
stand-in, and the installer a text file, which the script refuses for its version right after
the ARM check: that refusal is how a passed check shows here. Everything is made in a scratch
folder under %TEMP% and deleted at the end.
#>
param([string]$Tooling = (Split-Path -Parent $PSScriptRoot))
# Native commands' stderr is not an error here: their exit codes are checked.
$ErrorActionPreference = 'Continue'
$failures = 0
function Fail($what) { "FAIL: $what"; $script:failures++ }

$work = Join-Path ([IO.Path]::GetTempPath()) ("stedding-test-" + [guid]::NewGuid().ToString('N').Substring(0, 8))
$repo = Join-Path $work 'repo'
$stubs = Join-Path $work 'stubs'
$path = $env:PATH
try {
  New-Item -ItemType Directory -Force (Join-Path $repo 'tooling\win'), (Join-Path $repo 'dist'), $stubs | Out-Null
  Copy-Item (Join-Path $Tooling 'win\publish-appcast.ps1') (Join-Path $repo 'tooling\win\')
  Copy-Item (Join-Path $Tooling 'arm-check') (Join-Path $repo 'tooling\') -ErrorAction SilentlyContinue
  Set-Content -Encoding ascii (Join-Path $repo 'VERSION') '0.9.1'
  Set-Content -Encoding ascii (Join-Path $repo 'tooling\chromium-version') 'CHROMIUM_TAG=150.0.1.1'
  foreach ($arch in 'arm64', 'x64') { Set-Content -Encoding ascii (Join-Path $repo "dist\Stedding-0.9.1-win-$arch.exe") 'not a program' }
  & git.exe -C $repo init -q 2>&1 | Out-Null
  & git.exe -C $repo remote add origin https://github.com/test/stedding 2>&1 | Out-Null
  # gh, first on PATH: `run list` prints runs.json and ends with the number in status.txt;
  # `release view` prints side.json, the files the check ran.
  Set-Content -Encoding ascii (Join-Path $stubs 'gh.cmd') @'
@echo off
if "%1 %2"=="release view" type "%~dp0side.json" & exit /b 0
if not "%1 %2"=="run list" exit /b 1
type "%~dp0runs.json"
set /p status=<"%~dp0status.txt"
exit /b %status%
'@
  $env:PATH = "$stubs;$path"
  # The side release holds this installer.
  function Hold([string]$digest) {
    Set-Content -Encoding ascii (Join-Path $stubs 'side.json') ('{"assets":[{"name":"Stedding-side-arm-check-0.9.1-win-arm64.exe","digest":"sha256:' + $digest + '","updatedAt":"2026-11-30T00:00:00Z"}]}')
  }
  $digest = (Get-FileHash (Join-Path $repo 'dist\Stedding-0.9.1-win-arm64.exe')).Hash.ToLower()
  Hold $digest

  # Runs the script with these runs on GitHub, gh ending with $status: its exit code and words.
  function Offer([string]$runs, [int]$status, [string[]]$with) {
    Set-Content -Encoding ascii (Join-Path $stubs 'runs.json') $runs
    Set-Content -Encoding ascii (Join-Path $stubs 'status.txt') "$status"
    $said = & powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $repo 'tooling\win\publish-appcast.ps1') @with 2>&1 | Out-String
    # The console's width breaks the words of an error over lines.
    @{ Code = $LASTEXITCODE; Said = ($said -replace '\s+', ' ') }
  }
  $run = '[{"displayTitle":"arm check 0.9.1","status":"completed","conclusion":"RESULT","createdAt":"2026-12-01T00:00:00Z","databaseId":77,"url":"https://github.com/test/stedding/actions/runs/77"}]'
  $passed = $run -replace 'RESULT', 'success'
  $after = "file version"   # what the script says next, of the text file

  foreach ($case in @(
      @{ Name = 'no check'; Runs = '[]'; Status = 0 },
      @{ Name = 'a failed check'; Runs = ($run -replace 'RESULT', 'failure'); Status = 0 },
      @{ Name = 'GitHub out of reach'; Runs = $passed; Status = 1 })) {
    foreach ($with in @(, @('-Arch', 'arm64')), @(, @('-Arch', 'arm64', '-Check'))) {
      $r = Offer $case.Runs $case.Status $with[0]
      if ($r.Code -eq 0) { Fail "$($case.Name): exit 0" }
      if ($r.Said -notmatch 'REFUSED: ') { Fail "$($case.Name): not refused for its ARM check: $($r.Said.Substring(0, [Math]::Min(200, $r.Said.Length)))" }
      if ($r.Said -match "$after is ") { Fail "$($case.Name): it went on to the installer" }
    }
  }
  $r = Offer $passed 0 @('-Arch', 'arm64')
  if ($r.Said -match 'REFUSED: ' -or $r.Said -notmatch $after) { Fail "a passed check was refused: $($r.Said)" }
  Hold ('0' * 64)
  $r = Offer $passed 0 @('-Arch', 'arm64')
  if ($r.Said -notmatch 'REFUSED: ' -or $r.Said -match "$after is ") { Fail "an installer built again after the check was let through: $($r.Said)" }
  $r = Offer '[]' 0 @('-Arch', 'x64')
  if ($r.Said -match 'REFUSED: ' -or $r.Said -notmatch $after) { Fail "the x64 item was held back for an ARM check: $($r.Said)" }
  $r = Offer '[]' 0 @('-Arch', 'arm64', '-Feed', (Join-Path $work 'feed.xml'), '-Url', 'http://127.0.0.1:8766/x.exe')
  if ($r.Said -match 'REFUSED: ' -or $r.Said -notmatch $after) { Fail "the local feed was held back for an ARM check: $($r.Said)" }
} finally {
  $env:PATH = $path
  Set-Location ([IO.Path]::GetTempPath())
  Remove-Item -Recurse -Force $work -ErrorAction SilentlyContinue
}
if ($failures) { "$failures failure(s)"; exit 1 }
'pass'
exit 0
