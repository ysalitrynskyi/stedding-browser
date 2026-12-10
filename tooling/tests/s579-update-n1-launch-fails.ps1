<#
A browser that shows no window ended tooling\win\update-n1.ps1 with a throw from drive.ps1's
Drive-Launch: the feed server went on serving its port, n1.log said nothing, and the throw ended
tooling\win\installer-gate.ps1 too, before its install cycle and with no INSTALLER_CHECKS_DONE.
Now update-n1 logs N1_FAILED, stops the server and the browser and passes the error on; the gate
logs it and runs the cycle. Windows PowerShell 5.1, on the PC, with python on PATH:

  powershell -NoProfile -ExecutionPolicy Bypass -File tooling\tests\s579-update-n1-launch-fails.ps1

-Tooling names the tooling folder under test (default: the one holding this file). Both scripts run
from a scratch copy under %TEMP%: drive.ps1, test-installer.ps1 and publish-appcast.ps1 are stubs,
%LOCALAPPDATA% is a scratch folder, the server is the real python http.server on port 8799, and
nothing is launched, installed or uninstalled.
#>
param([string]$Tooling = (Split-Path -Parent $PSScriptRoot))
$ErrorActionPreference = 'Continue'
$failures = 0
function Fail($what) { "FAIL: $what"; $script:failures++ }
$port = 8799
function Servers($feed) {
  Get-CimInstance Win32_Process -Filter "Name='python.exe'" -OperationTimeoutSec 15 |
    Where-Object { $_.CommandLine -like '*http.server*' -and $_.CommandLine -like "*$feed*" }
}

$work = Join-Path ([IO.Path]::GetTempPath()) ("stedding-test-" + [guid]::NewGuid().ToString('N').Substring(0, 8))
$repo = Join-Path $work 'repo'
$feed = Join-Path $work 'feed'
$saved = @{ TEMP = $env:TEMP; LOCALAPPDATA = $env:LOCALAPPDATA }
try {
  New-Item -ItemType Directory -Force (Join-Path $repo 'tooling\win'), (Join-Path $repo 'dist'), $feed,
    (Join-Path $work 'temp'), (Join-Path $work 'local') | Out-Null
  $env:TEMP = Join-Path $work 'temp'
  $env:LOCALAPPDATA = Join-Path $work 'local'
  $env:STEDDING_TEST_CALLS = Join-Path $work 'calls.txt'

  # 1. update-n1 itself, its browser never showing a window.
  Copy-Item (Join-Path $Tooling 'win\update-n1.ps1') (Join-Path $repo 'tooling\win\')
  Set-Content (Join-Path $repo 'tooling\win\drive.ps1') @'
param([string]$Exe)
$script:Drive = @{ Profile = ''; Pid = 0; Hwnd = [IntPtr]::Zero; Port = 0; Shots = '' }
function Drive-Launch { $script:Drive.Profile = 'n1-profile'; throw "no window for the browser started on $($script:Drive.Profile)" }
function Drive-Stop { Add-Content $env:STEDDING_TEST_CALLS "stop|$($script:Drive.Profile)" }
function Drive-Shot { }
'@
  $threw = ''
  try {
    & (Join-Path $repo 'tooling\win\update-n1.ps1') -Feed $feed -Port $port -Profile (Join-Path $work 'profile') 2>&1 | Out-Null
  } catch { $threw = $_.Exception.Message }
  if ($threw -notlike '*no window for the browser*') { Fail "update-n1 did not pass the launch's error on (it threw '$threw')" }
  $log = Get-Content (Join-Path $feed 'n1.log') -Raw -ErrorAction SilentlyContinue
  if ($log -notmatch 'N1_FAILED: no window for the browser') { Fail "n1.log does not say why it stopped: $log" }
  if (@(Get-Content $env:STEDDING_TEST_CALLS -ErrorAction SilentlyContinue) -notcontains 'stop|n1-profile') {
    Fail 'the browser it launched was not stopped'
  }
  # @(): one process comes back unwrapped, and Windows PowerShell 5.1 gives it no Count.
  for ($i = 0; $i -lt 20 -and @(Servers $feed).Count -gt 0; $i++) { Start-Sleep -Milliseconds 250 }
  $left = @(Servers $feed)
  if ($left.Count -gt 0) { Fail "the feed server still runs (pid $($left[0].ProcessId))" }

  # 2. The gate around it: it logs the error and runs its cycle.
  Copy-Item (Join-Path $Tooling 'win\installer-gate.ps1') (Join-Path $repo 'tooling\win\')
  foreach ($v in '0.2.0', '0.2.1') { Set-Content (Join-Path $repo "dist\Stedding-$v-win-x64.exe") 'an installer' }
  Set-Content (Join-Path $repo 'tooling\win\test-installer.ps1') @'
param([string]$Mode, [string]$Log, [string]$Backup = '', [string]$Installer = '')
Add-Content $env:STEDDING_TEST_CALLS "$Mode"
Set-Content $Log "$Mode done"
'@
  Set-Content (Join-Path $repo 'tooling\win\publish-appcast.ps1') "'feed written'"
  Set-Content (Join-Path $repo 'tooling\win\update-n1.ps1') "param(`$Feed, [switch]`$TwoWindowPins, `$Beta)`nthrow 'no window for the browser started on n1-profile'"
  # The gate's waits and its sweep of the update test's processes.
  function global:Start-Sleep { }
  function global:Get-CimInstance { }
  function global:Stop-Process { }
  Remove-Item $env:STEDDING_TEST_CALLS -ErrorAction SilentlyContinue
  $gateLog = Join-Path $work 'gate.log'
  try {
    & (Join-Path $repo 'tooling\win\installer-gate.ps1') -Version 0.2.1 -From 0.2.0 -Log $gateLog | Out-Null
  } catch { Fail "the gate ended at update-n1's error: $($_.Exception.Message)" }
  $lines = @(Get-Content $gateLog -ErrorAction SilentlyContinue)
  if (-not ($lines | Where-Object { $_ -like 'update-n1: *no window for the browser*' })) { Fail "the gate's log does not quote update-n1's error" }
  if ($lines.Count -eq 0 -or $lines[-1] -notlike 'INSTALLER_CHECKS_DONE*') { Fail "the gate's log does not end in INSTALLER_CHECKS_DONE: $($lines | Select-Object -Last 1)" }
  if (@(Get-Content $env:STEDDING_TEST_CALLS -ErrorAction SilentlyContinue) -notcontains 'upgrade') { Fail 'the gate skipped its install cycle' }
} finally {
  Remove-Item Function:\Start-Sleep, Function:\Get-CimInstance, Function:\Stop-Process -ErrorAction SilentlyContinue
  Servers $feed | ForEach-Object { Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue }
  $env:TEMP = $saved.TEMP
  $env:LOCALAPPDATA = $saved.LOCALAPPDATA
  Set-Location ([IO.Path]::GetTempPath())
  Start-Sleep -Milliseconds 500
  Remove-Item -Recurse -Force $work -ErrorAction SilentlyContinue
}
if ($failures -gt 0) { "$failures failure(s)"; exit 1 }
'pass'
exit 0
