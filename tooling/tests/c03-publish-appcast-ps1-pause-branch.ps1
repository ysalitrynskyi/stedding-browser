<#
tooling\win\publish-appcast.ps1 -Pause / -Resume with -Push refuses unless HEAD is the branch
main, as its offer path does: the feed is read from main, and a pause committed on another
branch or a detached HEAD, then pushed with `git push origin HEAD:main`, sent that branch's
commits to main with it. Windows PowerShell 5.1, on the PC:

  powershell -NoProfile -ExecutionPolicy Bypass -File tooling\tests\c03-publish-appcast-ps1-pause-branch.ps1

-Tooling names the tooling folder under test (default: the one holding this file). Everything is
made in a scratch folder under %TEMP% and deleted at the end.
#>
param([string]$Tooling = (Split-Path -Parent $PSScriptRoot))
# Native commands' stderr is not an error here: their exit codes are checked.
$ErrorActionPreference = 'Continue'
$failures = 0
function Fail($what) { "FAIL: $what"; $script:failures++ }
function Invoke-Git { & git.exe @args 2>&1 | Out-Null; if ($LASTEXITCODE -ne 0) { throw "git $args failed" } }

$work = Join-Path ([IO.Path]::GetTempPath()) ("stedding-test-" + [guid]::NewGuid().ToString('N').Substring(0, 8))
$repo = Join-Path $work 'repo'
$origin = Join-Path $work 'origin.git'
try {
  New-Item -ItemType Directory -Force $work | Out-Null
  # git's settings are the scratch folder's alone, as the PC's own may sign commits.
  $env:GIT_CONFIG_NOSYSTEM = '1'
  $env:GIT_CONFIG_GLOBAL = Join-Path $work 'gitconfig'
  Set-Content $env:GIT_CONFIG_GLOBAL "[init]`n`tdefaultBranch = main`n[commit]`n`tgpgsign = false`n[advice]`n`tdetachedHead = false"
  $env:GIT_AUTHOR_NAME = 'test'; $env:GIT_AUTHOR_EMAIL = 'test@example.invalid'
  $env:GIT_COMMITTER_NAME = 'test'; $env:GIT_COMMITTER_EMAIL = 'test@example.invalid'
  New-Item -ItemType Directory -Force (Join-Path $repo 'tooling\win'), (Join-Path $repo 'updates') | Out-Null
  Copy-Item (Join-Path $Tooling 'win\publish-appcast.ps1') (Join-Path $repo 'tooling\win\')
  Copy-Item (Join-Path $Tooling 'appcast.py') (Join-Path $repo 'tooling\')
  # The update key signs nothing here.
  Set-Content (Join-Path $repo 'tooling\win\update-key.ps1') "param([string]`$Sign = '')`n'AAAA'"
  $python = (Get-Command python -ErrorAction Stop).Source
  $feed = Join-Path $repo 'updates\appcast-windows.xml'
  foreach ($v in '0.2.0', '0.2.1') {
    & $python -I (Join-Path $repo 'tooling\appcast.py') write --platform windows --arch x64 --feed $feed `
      --repo test/stedding --version $v --bundle-version "150.2.$($v.Split('.')[2]).999" --minimum-system 10.0 `
      --length 1 --signature AAAA --date 'Thu, 10 Dec 2026 00:00:00 +0000'
    if ($LASTEXITCODE -ne 0) { throw 'appcast.py write failed' }
  }
  Invoke-Git -C $repo init -q
  Invoke-Git -C $repo add -A
  Invoke-Git -C $repo commit -q -m 'a release'
  Invoke-Git init -q --bare $origin
  Invoke-Git -C $repo remote add origin https://github.com/test/stedding
  Invoke-Git -C $repo config remote.origin.pushurl $origin
  Invoke-Git -C $repo push -q origin main
  Invoke-Git -C $repo checkout -q -b side
  Set-Content (Join-Path $repo 'work.txt') 'work'
  Invoke-Git -C $repo add work.txt
  Invoke-Git -C $repo commit -q -m 'work on a branch'
  $sideTip = (git.exe -C $repo rev-parse HEAD)

  foreach ($where in 'side', 'detached') {
    if ($where -eq 'detached') { Invoke-Git -C $repo checkout -q --detach side }
    $head = (git.exe -C $repo rev-parse HEAD)
    $remote = (git.exe -C $origin rev-parse main)
    $out = & powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $repo 'tooling\win\publish-appcast.ps1') `
      -Pause 0.2.1 -Push 2>&1 | Out-String
    $rc = $LASTEXITCODE
    if ($rc -eq 0) { Fail "on ${where}: -Pause -Push exited 0" }
    if ((git.exe -C $repo rev-parse HEAD) -ne $head) { Fail "on ${where}: a pause commit was made" }
    if ((git.exe -C $origin rev-parse main) -ne $remote) { Fail "on ${where}: origin's main moved" }
    if (git.exe -C $repo status --porcelain -- updates) { Fail "on ${where}: updates\ was changed" }
    Invoke-Git -C $repo checkout -q -f side
    Invoke-Git -C $repo reset -q --hard $sideTip
  }

  # On main the pause is committed and pushed.
  Invoke-Git -C $repo checkout -q main
  $out = & powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $repo 'tooling\win\publish-appcast.ps1') `
    -Pause 0.2.1 -Push 2>&1 | Out-String
  if ($LASTEXITCODE -ne 0) { Fail "on main: -Pause -Push exited ${LASTEXITCODE}: $($out.Trim())" }
  elseif ((git.exe -C $origin rev-parse main) -ne (git.exe -C $repo rev-parse HEAD)) { Fail 'on main: the pause was not pushed' }
} finally {
  Set-Location ([IO.Path]::GetTempPath())
  Remove-Item -Recurse -Force $work -ErrorAction SilentlyContinue
}
if ($failures -gt 0) { "$failures failure(s)"; exit 1 }
'pass'
exit 0
