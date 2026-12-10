<#
tooling\win\installer-gate.ps1 backs up the installed copy into a folder of the run's own.
test-installer.ps1 leaves a backup that exists in place, and every gate used dist\installer-test\
gate-backup: a later gate kept the first one's profile as its backup, and restored that. Windows
PowerShell 5.1, on the PC:

  powershell -NoProfile -ExecutionPolicy Bypass -File tooling\tests\c13-installer-gate-backup.ps1

-Tooling names the tooling folder under test (default: the one holding this file). The gate runs
twice in a scratch copy under %TEMP%, with test-installer.ps1, publish-appcast.ps1 and
update-n1.ps1 played by stubs and %TEMP% and %LOCALAPPDATA% in the scratch folder: nothing is
installed, uninstalled, ended or backed up for real.
#>
param([string]$Tooling = (Split-Path -Parent $PSScriptRoot))
# As the gate runs for real: an error is reported and the run goes on.
$ErrorActionPreference = 'Continue'
$failures = 0
function Fail($what) { "FAIL: $what"; $script:failures++ }

$work = Join-Path ([IO.Path]::GetTempPath()) ("stedding-test-" + [guid]::NewGuid().ToString('N').Substring(0, 8))
$repo = Join-Path $work 'repo'
$saved = @{ TEMP = $env:TEMP; LOCALAPPDATA = $env:LOCALAPPDATA }
try {
  New-Item -ItemType Directory -Force (Join-Path $repo 'tooling\win'), (Join-Path $repo 'dist'),
    (Join-Path $work 'temp'), (Join-Path $work 'local') | Out-Null
  Copy-Item (Join-Path $Tooling 'win\installer-gate.ps1') (Join-Path $repo 'tooling\win\')
  foreach ($v in '0.2.0', '0.2.1') { Set-Content (Join-Path $repo "dist\Stedding-$v-win-x64.exe") 'an installer' }
  # test-installer.ps1 as it treats a backup: one that exists is left in place.
  Set-Content (Join-Path $repo 'tooling\win\test-installer.ps1') @'
param([string]$Mode, [string]$Log, [string]$Backup = '', [string]$Installer = '')
Add-Content $env:STEDDING_TEST_CALLS "$Mode|$Backup"
if ($Mode -eq 'backup' -and -not (Test-Path $Backup)) {
  New-Item -ItemType Directory -Force (Join-Path $Backup 'User Data') | Out-Null
  Set-Content (Join-Path $Backup 'User Data\run') $env:STEDDING_TEST_RUN
}
Set-Content $Log "$Mode done"
'@
  Set-Content (Join-Path $repo 'tooling\win\publish-appcast.ps1') "'feed written'"
  Set-Content (Join-Path $repo 'tooling\win\update-n1.ps1') "param(`$Feed, [switch]`$TwoWindowPins, `$Beta)`n'n1 done'"
  # The gate's waits and its sweep of the update test's processes.
  function global:Start-Sleep { }
  function global:Get-CimInstance { }
  function global:Stop-Process { }
  $env:TEMP = Join-Path $work 'temp'
  $env:LOCALAPPDATA = Join-Path $work 'local'
  $env:STEDDING_TEST_CALLS = Join-Path $work 'calls.txt'

  $backups = @()
  foreach ($run in 1, 2) {
    $env:STEDDING_TEST_RUN = "$run"
    Remove-Item $env:STEDDING_TEST_CALLS -ErrorAction SilentlyContinue
    & (Join-Path $repo 'tooling\win\installer-gate.ps1') -Version 0.2.1 -From 0.2.0 | Out-Null
    $line = @(Get-Content $env:STEDDING_TEST_CALLS -ErrorAction SilentlyContinue | Where-Object { $_ -like 'backup|*' })[0]
    if (-not $line) { Fail "run ${run}: the gate made no backup"; continue }
    $backup = $line.Substring('backup|'.Length)
    $backups += $backup
    $made = Get-Content (Join-Path $backup 'User Data\run') -ErrorAction SilentlyContinue
    if ($made -ne "$run") { Fail "run ${run}: its backup holds run ${made}'s profile ($backup)" }
    $used = @(Get-Content $env:STEDDING_TEST_CALLS | Where-Object { $_ -match '\|.' } | ForEach-Object { ($_ -split '\|', 2)[1] } | Sort-Object -Unique)
    if ($used.Count -ne 1) { Fail "run ${run}: its steps used more than one backup: $($used -join ', ')" }
  }
  if ($backups[0] -eq $backups[1]) { Fail "both runs used $($backups[0])" }
} finally {
  $env:TEMP = $saved.TEMP
  $env:LOCALAPPDATA = $saved.LOCALAPPDATA
  Remove-Item Function:\Start-Sleep, Function:\Get-CimInstance, Function:\Stop-Process -ErrorAction SilentlyContinue
  Set-Location ([IO.Path]::GetTempPath())
  Remove-Item -Recurse -Force $work -ErrorAction SilentlyContinue
}
if ($failures -gt 0) { "$failures failure(s)"; exit 1 }
'pass'
exit 0
