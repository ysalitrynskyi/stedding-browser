<#
tooling\win\update-n1.ps1 serves the update's feed with python's http.server. Start-Process joins
its arguments with spaces, so a feed folder with a space in it reached the server as two
arguments and the server stopped at once; nothing noticed, and the run blamed the updater for a
feed nobody served. The folder is quoted now, and a server that stops at once ends the run with
its error. Windows PowerShell 5.1, on the PC, with python on PATH:

  powershell -NoProfile -ExecutionPolicy Bypass -File tooling\tests\s579-update-n1-feed-server.ps1

-Tooling names the tooling folder under test (default: the one holding this file). update-n1 runs
from a scratch copy under %TEMP% with a stub drive.ps1 whose Drive-Launch reads the feed and
stops the run; %LOCALAPPDATA% is a scratch folder and nothing is launched.
#>
param([string]$Tooling = (Split-Path -Parent $PSScriptRoot))
$ErrorActionPreference = 'Continue'
$failures = 0
function Fail($what) { "FAIL: $what"; $script:failures++ }

$work = Join-Path ([IO.Path]::GetTempPath()) ("stedding-test-" + [guid]::NewGuid().ToString('N').Substring(0, 8))
$repo = Join-Path $work 'repo'
$feed = Join-Path $work 'the feed'
$saved = @{ LOCALAPPDATA = $env:LOCALAPPDATA }
$taken = $null
try {
  New-Item -ItemType Directory -Force (Join-Path $repo 'tooling\win'), $feed, (Join-Path $work 'local') | Out-Null
  $env:LOCALAPPDATA = Join-Path $work 'local'
  $env:STEDDING_TEST_SEEN = Join-Path $work 'seen.txt'
  Copy-Item (Join-Path $Tooling 'win\update-n1.ps1') (Join-Path $repo 'tooling\win\')
  Set-Content (Join-Path $feed 'marker.txt') 'the feed'
  Set-Content (Join-Path $repo 'tooling\win\drive.ps1') @'
param([string]$Exe)
$script:Drive = @{ Profile = ''; Pid = 0; Hwnd = [IntPtr]::Zero; Port = 0; Shots = '' }
function Drive-Launch {
  $got = try { (New-Object Net.WebClient).DownloadString("http://127.0.0.1:$Port/marker.txt").Trim() } catch { "unserved: $($_.Exception.Message)" }
  Set-Content $env:STEDDING_TEST_SEEN $got
  throw 'the stand-in launch stops here'
}
function Drive-Stop { }
function Drive-Shot { }
'@
  $n1 = Join-Path $repo 'tooling\win\update-n1.ps1'

  # 1. A feed folder with a space in its path is served.
  $threw = ''
  try { & $n1 -Feed $feed -Port 8799 -Profile (Join-Path $work 'profile') 2>&1 | Out-Null } catch { $threw = $_.Exception.Message }
  $seen = Get-Content $env:STEDDING_TEST_SEEN -ErrorAction SilentlyContinue
  if ($seen -ne 'the feed') { Fail "the feed in '$feed' was not served: $seen" }

  # 2. A server that cannot start (its port taken) ends the run with its error, before a launch.
  Remove-Item $env:STEDDING_TEST_SEEN -ErrorAction SilentlyContinue
  $taken = New-Object Net.Sockets.TcpListener([Net.IPAddress]::Loopback, 8798)
  $taken.Start()
  $threw = ''
  try { & $n1 -Feed $feed -Port 8798 -Profile (Join-Path $work 'profile') 2>&1 | Out-Null } catch { $threw = $_.Exception.Message }
  if ($threw -notlike '*feed server stopped*') { Fail "a server on a taken port: the run ended with '$threw'" }
  if (Test-Path $env:STEDDING_TEST_SEEN) { Fail 'a server on a taken port: the browser was launched anyway' }
} finally {
  if ($taken) { $taken.Stop() }
  Get-CimInstance Win32_Process -Filter "Name='python.exe'" -OperationTimeoutSec 15 |
    Where-Object { $_.CommandLine -like '*http.server*' -and $_.CommandLine -like "*$work*" } |
    ForEach-Object { Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue }
  $env:LOCALAPPDATA = $saved.LOCALAPPDATA
  Set-Location ([IO.Path]::GetTempPath())
  Start-Sleep -Milliseconds 500
  Remove-Item -Recurse -Force $work -ErrorAction SilentlyContinue
}
if ($failures -gt 0) { "$failures failure(s)"; exit 1 }
'pass'
exit 0
