<#
tooling\win\drive.ps1 decides whether a person is at the keyboard from the ticks since the last
input: GetTickCount minus the last input's tick, both 32-bit counts that wrap every 49.7 days.
After a wrap with the last input from before it, the difference was a huge negative number, below
the six seconds that count as "active", and every Drive-* call then waited two minutes and
refused (BACKLOG S-579, the 2026-11-22 review's T08-06). Windows PowerShell 5.1, on the PC:

  powershell -NoProfile -ExecutionPolicy Bypass -File tooling\tests\s579-drive-idle-wraps.ps1

-Tooling names the tooling folder under test (default: the one holding this file). Drive-IdleMs
is called with made-up ticks; no window is touched.

tooling\win\uia-dump.ps1 is checked here too (T08-04): it must make its process DPI-aware before
it asks for a window's client origin, as hit-test.ps1 does.
#>
param([string]$Tooling = (Split-Path -Parent $PSScriptRoot))
$ErrorActionPreference = 'Stop'
$failures = 0
function Fail($what) { "FAIL: $what"; $script:failures++ }

. (Join-Path $Tooling 'win\drive.ps1') -Exe 'C:\none\chrome.exe' -DebugPort 9445
if (-not (Get-Command Drive-IdleMs -ErrorAction SilentlyContinue)) {
  Fail 'drive.ps1 has no Drive-IdleMs: the idle time is not computed apart from the wrap'
} else {
  $cases = @(
    @{ Name = 'no wrap'; Now = 100000; Last = 94000; Want = 6000 },
    @{ Name = 'just after a wrap, the input just before it'; Now = 400; Last = 4294967000; Want = 696 },
    @{ Name = 'a long idle across the wrap'; Now = 50000; Last = 4294917296; Want = 100000 }
  )
  foreach ($c in $cases) {
    $got = Drive-IdleMs ([uint32]$c.Now) ([uint32]$c.Last)
    if ($got -ne $c.Want) { Fail "$($c.Name): idle $got ms, wanted $($c.Want)" }
  }
}

$uia = Get-Content (Join-Path $Tooling 'win\uia-dump.ps1') -Raw
$aware = $uia.IndexOf('[SteddingUia]::SetProcessDPIAware()')
$origin = $uia.IndexOf('[SteddingUia]::ClientToScreen(')
if ($aware -lt 0) { Fail 'uia-dump.ps1 never makes its process DPI-aware' }
elseif ($origin -lt 0 -or $aware -gt $origin) { Fail 'uia-dump.ps1 asks for the client origin before it is DPI-aware' }

if ($failures -gt 0) { "$failures failure(s)"; exit 1 }
'pass'
exit 0
