<#
tooling\win\leftovers.ps1 takes a process that names tooling\ in its command line for another
build or tooling run, and then -Clean cleans nothing. Its own callers name tooling\ too:
release-gate.sh runs it from bash, so after a gate it always found "a build or another tooling
script" running, itself. They are left out now; a parent started after its child is a reused
process id, not a caller, and still counts. Windows PowerShell 5.1, on the PC:

  powershell -NoProfile -ExecutionPolicy Bypass -File tooling\tests\c11-leftovers-ancestors.ps1

-Tooling names the tooling folder under test (default: the one holding this file). The script's
functions are read from it and run on a made-up process list: nothing is listed, ended or deleted.
#>
param([string]$Tooling = (Split-Path -Parent $PSScriptRoot))
$ErrorActionPreference = 'Stop'
$failures = 0
function Fail($what) { "FAIL: $what"; $script:failures++ }

$file = Join-Path $Tooling 'win\leftovers.ps1'
$errors = $null
$ast = [System.Management.Automation.Language.Parser]::ParseFile($file, [ref]$null, [ref]$errors)
if ($errors) { throw "$file does not parse: $($errors[0])" }
$functions = $ast.FindAll({ param($n) $n -is [System.Management.Automation.Language.FunctionDefinitionAst] }, $false)
foreach ($f in $functions) { . ([scriptblock]::Create($f.Extent.Text)) }

$t0 = Get-Date '2026-12-10T10:00:00'
function New-Process($id, $parent, $line, $minute) {
  [pscustomobject]@{ ProcessId = $id; ParentProcessId = $parent; Name = 'process.exe'; CommandLine = $line
                     ExecutablePath = ''; CreationDate = $t0.AddMinutes($minute) }
}
# The gate's bash (900, its parent long gone and its id 970 taken since by someone's tooling/dev),
# its subshell (901), this run; and another run's build (950).
$all = @(
  New-Process 900 970 'bash.exe tooling/win/release-gate.sh 0.2.1 0.2.0' 0
  New-Process 901 900 'bash.exe tooling/win/release-gate.sh 0.2.1 0.2.0' 1
  New-Process $PID 901 'powershell.exe -NoProfile -File C:/repo/tooling/win/leftovers.ps1' 2
  New-Process 950 1 'powershell.exe -File C:/repo/tooling/win/build-until-done.ps1 -Config win-release' 0
  New-Process 970 1 'bash.exe tooling/dev test' 5
)
$busy = @(Get-Busy | ForEach-Object { [int]$_.ProcessId } | Sort-Object)
foreach ($id in 900, 901) { if ($busy -contains $id) { Fail "its own caller $id counts as another run" } }
foreach ($id in 950, 970) { if ($busy -notcontains $id) { Fail "another run's $id does not count" } }
if ($failures -gt 0) { "$failures failure(s)"; exit 1 }
'pass'
exit 0
