<#
tooling\win\drive.ps1's Drive-Launch gave Start-Process its arguments as an array, which Windows
PowerShell joins with spaces and quotes nothing: an argument with a space reached the browser as
several, and "--host-resolver-rules=MAP * 127.0.0.1" opened a tab at "*" (2026-12-11). Each
argument is now quoted the way a program reads its command line back. Windows PowerShell 5.1, on
the PC:

  powershell -NoProfile -ExecutionPolicy Bypass -File tooling\tests\c24-drive-launch-quotes.ps1

-Tooling names the tooling folder under test (default: the one holding this file). Drive-Launch
starts a stand-in browser, built here, that writes down the arguments it was given and exits; no
window is waited for.
#>
param([string]$Tooling = (Split-Path -Parent $PSScriptRoot))
$ErrorActionPreference = 'Stop'
$failures = 0
function Fail($what) { "FAIL: $what"; $script:failures++ }

$work = Join-Path $env:TEMP "stedding-test-c24-$PID"
New-Item -ItemType Directory -Force $work | Out-Null
try {
  $exe = Join-Path $work 'stand-in.exe'
  Add-Type -OutputType ConsoleApplication -OutputAssembly $exe -TypeDefinition @'
public static class StandIn {
  public static void Main(string[] args) {
    System.IO.File.WriteAllLines(System.Environment.GetEnvironmentVariable("STAND_IN_ARGS"), args);
  }
}
'@
  $env:STAND_IN_ARGS = Join-Path $work 'args.txt'
  . (Join-Path $Tooling 'win\drive.ps1') -Exe $exe -DebugPort 9444
  # The stand-in opens no window: Drive-Launch is told it found one.
  function Drive-Find([string]$Profile) { return [IntPtr]1 }

  $profileDir = Join-Path $work 'a profile'
  $rules = '--host-resolver-rules=MAP * 127.0.0.1, EXCLUDE easylist.to'
  $quoted = 'say "hi" \ and \"'
  # Each case is launched on its own, so one that breaks the launch hides no other.
  $cases = @(
    @{ Name = 'spaces and quotes'; Extra = @($rules, '--plain', $quoted) },
    @{ Name = 'an empty argument'; Extra = @('--plain', '') }
  )
  foreach ($case in $cases) {
    Remove-Item $env:STAND_IN_ARGS -ErrorAction SilentlyContinue
    try {
      $null = Drive-Launch -Profile $profileDir -Extra $case.Extra -Urls @('http://a.test/')
    } catch {
      Fail "$($case.Name): Drive-Launch failed: $($_.Exception.Message)"
      continue
    }
    for ($i = 0; $i -lt 40 -and -not (Test-Path $env:STAND_IN_ARGS); $i++) { Start-Sleep -Milliseconds 250 }
    Start-Sleep -Milliseconds 500
    if (-not (Test-Path $env:STAND_IN_ARGS)) {
      Fail "$($case.Name): the stand-in browser was not started, or wrote nothing"
      continue
    }
    $got = @(Get-Content $env:STAND_IN_ARGS)
    $want = @("--user-data-dir=$profileDir", '--remote-debugging-port=9444') + $case.Extra + @('http://a.test/')
    if ($got.Count -ne $want.Count) {
      Fail "$($case.Name): the browser got $($got.Count) arguments, not $($want.Count): $($got -join ' | ')"
    }
    for ($i = 0; $i -lt [Math]::Min($got.Count, $want.Count); $i++) {
      if ($got[$i] -cne $want[$i]) { Fail "$($case.Name): argument $i arrived as '$($got[$i])', not '$($want[$i])'" }
    }
  }
} finally {
  Remove-Item -Recurse -Force $work -ErrorAction SilentlyContinue
}

if ($failures -gt 0) { "$failures failure(s)"; exit 1 }
'pass'
exit 0
