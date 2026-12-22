<#
tooling\win\build.ps1 sized a build by a guess of 2 to 4.5 GB a job, so an ASan build ran 8
jobs on 32 threads with 20 GB free, and it kept the count it began with: a Windows build
started beside a Linux one ran an hour at 5 jobs. Its count now comes from the memory siso
records for each step, and follows the memory while it runs. Windows PowerShell 5.1, on the PC:

  powershell -NoProfile -ExecutionPolicy Bypass -File tooling\tests\a5-win-build-jobs.ps1

-Tooling names the tooling folder under test (default: the one holding this file). The
functions that decide are read from the script and called on stand-ins; nothing is built or
stopped.
#>
param([string]$Tooling = (Split-Path -Parent $PSScriptRoot))
$ErrorActionPreference = 'Stop'
$failures = 0
function Fail($what) { "FAIL: $what"; $script:failures++ }

$file = Join-Path $Tooling 'win\build.ps1'
$errors = $null
$ast = [System.Management.Automation.Language.Parser]::ParseFile($file, [ref]$null, [ref]$errors)
if ($errors) { throw "$file does not parse: $($errors[0])" }
foreach ($name in 'Get-JobCount', 'Get-JobPressure', 'Stop-ThisBuild', 'Test-OutOfMemory') {
  $f = $ast.FindAll({ param($n) $n -is [System.Management.Automation.Language.FunctionDefinitionAst] -and
      $n.Name -eq $name }, $false) | Select-Object -First 1
  if (-not $f) { "FAIL: $file has no $name to check"; exit 1 }
  . ([scriptblock]::Create($f.Extent.Text))
}
foreach ($name in 'GbPerCompile', 'LinkGb', 'KeepFreeGb') {
  $a = $ast.FindAll({ param($n) $n -is [System.Management.Automation.Language.AssignmentStatementAst] -and
      $n.Left.Extent.Text -eq "`$$name" }, $false) | Select-Object -First 1
  if (-not $a) { "FAIL: $file sets no `$$name"; exit 1 }
  . ([scriptblock]::Create($a.Extent.Text))
}

function Count($free, $config, $low, $high) {
  $n = Get-JobCount $free $config 32
  if ($n -lt $low -or $n -gt $high) { Fail "$config with $free GB free: $n jobs, not $low to $high" }
}
# A PC with nothing else running has about 40 GB free.
Count 40 'win-asan' 11 13
Count 40 'win-checks' 12 16
Count 40 'win-release' 22 28
Count 40 'win-arm64-release' 22 28
# Beside a Linux build: fewer, not two.
Count 14 'win-release' 3 6
Count 14 'win-checks' 3 6
# The ends.
Count 3 'win-release' 2 2
Count 200 'win-release' 32 32
Count 40 'win-something-new' 11 14

function Pressure($want, $what, $jobs, $compilers, $free, $own, $commit) {
  $p = Get-JobPressure $jobs $compilers $free $own $commit 80 'win-release' 32
  if ($p -ne $want) { Fail "$($what): '$p', not '$want'" }
}
Pressure 'low' 'no memory left' 18 18 1 16 70
Pressure 'low' 'no commit left' 18 18 6 16 78
Pressure '' 'two jobs cannot be fewer' 2 2 1 2 79
Pressure 'high' 'the other build ended' 5 5 34 4 50
Pressure '' 'the count that fits' 26 26 14 24 66
Pressure '' 'a little more room is not worth a restart' 18 18 16 17 60
Pressure '' 'only links left' 5 1 34 4 50

# A step that died for lack of memory is told from one that does not compile.
$log = [IO.Path]::GetTempFileName()
foreach ($c in @(@($true, 'LLVM ERROR: out of memory'), @($true, 'OSError: [WinError 1455] The paging file is too small for this operation to complete'),
    @($false, "error: use of undeclared identifier 'memory'"))) {
  Set-Content -LiteralPath $log -Value "FAILED: 1 CXX obj/a.obj`n$($c[1])"
  if ((Test-OutOfMemory $log) -ne $c[0]) { Fail "a log saying '$($c[1])' reads as out of memory: $(-not $c[0])" }
}
Remove-Item -LiteralPath $log

# Stopping one checkout's build leaves another's alone: both run siso on out\win-release.
$Src = 'C:\one\src'; $out = 'out\win-release'
$script:alive = @(
  [pscustomobject]@{ ProcessId = 11; CommandLine = 'siso.exe ninja -C out\win-release'; ExecutablePath = 'C:\one\src\third_party\siso\cipd\siso.exe' },
  [pscustomobject]@{ ProcessId = 12; CommandLine = 'siso.exe ninja -C out\win-asan'; ExecutablePath = 'C:\one\src\third_party\siso\cipd\siso.exe' },
  [pscustomobject]@{ ProcessId = 21; CommandLine = 'siso.exe ninja -C out\win-release'; ExecutablePath = 'C:\two\src\third_party\siso\cipd\siso.exe' })
$script:stopped = @()
function taskkill { }
function Start-Sleep { }
function Get-CimInstance { $script:alive | Where-Object { $script:stopped -notcontains $_.ProcessId } }
function Stop-Process([int]$Id) { $script:stopped += $Id }
Stop-ThisBuild 999
if (($script:stopped -join ',') -ne '11') { Fail "stopping the first checkout's win-release build stopped siso '$($script:stopped -join ',')', not 11" }

if ($failures) { "$failures failed"; exit 1 }
'the job count follows the memory'
