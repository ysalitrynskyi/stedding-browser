<#
tooling\win\park-cursor.ps1 said "cursor parked" whatever SetCursorPos did: with Task Manager
in front the move did nothing and the cursor stayed where it was, over a test window, while the
script reported it parked. It now reads the cursor back and says CURSOR NOT PARKED (exit 2)
unless it is there. Windows PowerShell 5.1, on the PC:

  powershell -NoProfile -ExecutionPolicy Bypass -File tooling\tests\c14-park-cursor-reads-back.ps1

-Tooling names the tooling folder under test (default: the one holding this file). The script's
Invoke-Park is read from it and run on stand-ins for the screen, the idle time and the cursor:
the real cursor never moves.
#>
param([string]$Tooling = (Split-Path -Parent $PSScriptRoot))
$ErrorActionPreference = 'Stop'
$failures = 0
function Fail($what) { "FAIL: $what"; $script:failures++ }

$file = Join-Path $Tooling 'win\park-cursor.ps1'
$errors = $null
$ast = [System.Management.Automation.Language.Parser]::ParseFile($file, [ref]$null, [ref]$errors)
if ($errors) { throw "$file does not parse: $($errors[0])" }
$park = $ast.FindAll({ param($n) $n -is [System.Management.Automation.Language.FunctionDefinitionAst] -and
    $n.Name -eq 'Invoke-Park' }, $false) | Select-Object -First 1
if (-not $park) { "FAIL: $file has no Invoke-Park to check"; exit 1 }
. ([scriptblock]::Create($park.Extent.Text))

# The stand-ins: a 1920 x 1080 screen; the cursor at 300,200, over where test windows open.
$script:idle = 60
$script:movesTake = $true
$script:moveSays = $true
$script:readable = $true
$script:cursor = @(300, 200)
function Get-IdleSeconds { $script:idle }
function Get-ScreenSize { , @(1920, 1080) }
function Set-CursorAt([int]$X, [int]$Y) {
  if ($script:movesTake) { $script:cursor = @($X, $Y) }
  $script:moveSays
}
function Get-CursorAt { if ($script:readable) { , @($script:cursor[0], $script:cursor[1]) } else { $null } }

function Check($name, $code, $pattern) {
  $script:cursor = @(300, 200)
  $r = Invoke-Park
  if ($r.Code -ne $code) { Fail "$($name): exit $($r.Code), not $code ($($r.Line))" }
  elseif ($r.Line -notmatch $pattern) { Fail "$($name): said '$($r.Line)'" }
}

Check 'a move that takes' 0 '^cursor parked at 1918,1078$'
# Task Manager in front: SetCursorPos returns false and nothing moves.
$script:movesTake = $false; $script:moveSays = $false
Check 'a move refused' 2 '^CURSOR NOT PARKED: it is at 300,200, not at 1918,1078; SetCursorPos failed\. Most likely an elevated window is in front, e\.g\. Task Manager: minimize it'
# A move that reports success and still leaves the cursor where it was.
$script:moveSays = $true
Check 'a move that says it moved and did not' 2 '^CURSOR NOT PARKED: it is at 300,200, not at 1918,1078; SetCursorPos said it moved'
# A session without a desktop: the cursor cannot be read at all.
$script:movesTake = $true; $script:readable = $false
Check 'a cursor that cannot be read' 2 '^CURSOR NOT PARKED: it cannot be read'
# Someone at the machine: nothing is moved.
$script:readable = $true; $script:idle = 3
Check 'the machine in use' 1 '^cursor not parked: the mouse or keyboard was used 3 s ago'
if ($script:cursor[0] -ne 300) { Fail 'the machine in use: the cursor was moved' }

if ($failures -gt 0) { "$failures failure(s)"; exit 1 }
'pass'
exit 0
