<#
Build a Windows configuration from the repository's gn args, the way
tooling/build-chromium does on the Mac: the args file is copied into the output
directory verbatim with stedding_version appended from VERSION, so the args of any
build are recoverable from the build itself.

Usage (PowerShell, from anywhere):
  tooling\win\build.ps1                          # win-release: chrome and mini_installer, 15 minutes
  tooling\win\build.ps1 -Config win-release -Targets chrome
  tooling\win\build.ps1 -Targets unit_tests,stedding_browser_tests -KeepGoing
  tooling\win\build.ps1 -Jobs 20                 # at most 20 steps at a time (0, the default: from free memory)
  tooling\win\build.ps1 -BudgetMinutes 45        # allow 45 minutes; 0 = unlimited
  tooling\win\build.ps1 -GenOnly                 # gn gen and stop

Environment:
  STEDDING_CHROMIUM_SRC   the checkout's src directory (or -Src)
  STEDDING_DEPOT_TOOLS    depot_tools, if it is not already on PATH
  STEDDING_VPYTHON_ROOT   a short directory for vpython's venv (docs/HANDOFF.md,
                          trap 34: a long %LOCALAPPDATA% blows past MAX_PATH)
  STEDDING_BUILD_BUDGET_MIN   the default for -BudgetMinutes

Budget: a build gets 15 minutes of wall clock by default, as on the Mac
(docs/AGENT-LOOP.md). Every minute it prints the steps finished and the compilers
running; when the budget runs out it stops the build and says so, and the next run
resumes where it stopped, because siso keeps what it built. Anything longer is a
decision the operator makes: ask, then pass -BudgetMinutes. A build that stops on the
budget exits 2 (still making progress) or 3 (no step finished and no compiler
running: treat it as stuck, not slow); a build that fails exits 1.

-KeepGoing passes -k 0 to autoninja, so one pass lists every error a batch of edits
introduced (docs/HANDOFF.md, trap 50) instead of stopping at the first.

-Jobs passes -j to autoninja. siso's own default (one step per thread) is too many: with 32
GB the first full build of the M155 tree ran out of commit (46 "LLVM ERROR: out of memory",
MemoryError in Blink's Python binding generators, even the tool's own shell dying). -Jobs 0,
the default, sizes the build from the memory free when it starts (Get-JobCount below, its
figures read from siso's own record of each step). A Linux build in WSL shares the PC: the VM
keeps its page cache, up to its memory cap, until something takes it back, so before sizing, a
running WSL distro holding more than 4 GB is told to drop its cache (measured 2026-12-01: 21
GB came back to Windows within a minute). The number then follows the memory while the build
runs: when memory has all but run out for two minutes, or there has been room for half as many
jobs again for three, the build stops and goes on at once with the count that fits (siso keeps
what it built); a run whose steps died for lack of memory goes on with half the jobs. The progress line shows the commit charge and the
free memory; every run of a minute or more appends its start and lowest free memory and its
peak commit to out\<config>\memory.log, which build-until-done.ps1 copies into supervisor.log
(docs/HANDOFF.md, trap 54).

Two rules this script keeps for you: the Windows toolchain is the installed Visual
Studio, never Google's (DEPOT_TOOLS_WIN_TOOLCHAIN=0), and a build is refused while a
browser from the same output directory is running, because the link would fail with
"permission denied" a long way into it. Never edit the checkout while a build runs:
siso stats the sources once, near its start (trap 1).
#>
param(
  [string]$Config = "win-release",
  [string[]]$Targets = @("chrome", "mini_installer"),
  [string]$Src = $env:STEDDING_CHROMIUM_SRC,
  [switch]$GenOnly,
  [switch]$KeepGoing,
  [int]$Jobs = $(if ($env:STEDDING_BUILD_JOBS) { [int]$env:STEDDING_BUILD_JOBS } else { 0 }),
  [int]$BudgetMinutes = $(if ($env:STEDDING_BUILD_BUDGET_MIN) { [int]$env:STEDDING_BUILD_BUDGET_MIN } else { 15 })
)
$ErrorActionPreference = "Stop"
$root = (Resolve-Path (Join-Path $PSScriptRoot "..\..")).Path

# What a build takes, for -Jobs 0: this much for each compile, and one large link on top
# (chrome.dll, unit_tests, stedding_browser_tests). From the peak memory siso_metrics.json
# records for each step (2026-12-22, twelve builds): a compile averages 0.4 to 1.1 GB over its
# time in every configuration. Until then this said 2, 3 and 4.5 GB a job, and an ASan build
# kept 8 of 32 threads busy. The checks and ASan builds have more here than was read, since
# both have run out before: win-checks of commit at 22 jobs, win-asan at 16 on 32 GB of RAM
# (77 GB of commit, 2026-11-06). At 1.4 an ASan build took 16 jobs of 42 GB free and came
# down to 1 GB (2026-12-22). memory.log says what each run came down to.
$GbPerCompile = @{ "win-release" = 1.1; "win-arm64-release" = 1.1; "win-checks" = 1.3; "win-asan" = 1.7 }
$LinkGb = @{ "win-release" = 7; "win-arm64-release" = 7; "win-checks" = 18; "win-asan" = 15 }
$KeepFreeGb = 4

# How many jobs this much free memory carries: room for the largest link, and compiles in the
# rest; with too little for that, half the compiles the whole would carry, since links are few
# and come late. Between 2 and the number of threads.
function Get-JobCount([double]$FreeGb, [string]$Config, [int]$Threads) {
  $link = if ($LinkGb.ContainsKey($Config)) { $LinkGb[$Config] } else { 18 }
  $each = if ($GbPerCompile.ContainsKey($Config)) { $GbPerCompile[$Config] } else { 1.4 }
  $room = $FreeGb - $KeepFreeGb
  $byLink = [math]::Floor(($room - $link) / $each)
  $byHalf = [math]::Floor($room / (2 * $each))
  return [int][math]::Max(2, [math]::Min($Threads, [math]::Max($byLink, $byHalf)))
}

# What a minute of a running build says about its job count: "low" when memory has all but run
# out, "high" when there is room for half as many jobs again (and four more), "" otherwise.
# $OwnGb is what this build's own processes hold, which a restart gives back. A build with few
# compilers left has only its links to do: more jobs would not help it.
function Get-JobPressure([int]$Jobs, [int]$Compilers, [double]$FreeGb, [double]$OwnGb, [double]$CommitGb, [double]$LimitGb, [string]$Config, [int]$Threads) {
  if ($Jobs -gt 2 -and ($FreeGb -lt 1.5 -or $CommitGb -gt $LimitGb - 3)) { return "low" }
  if ($Compilers -lt 0.75 * $Jobs) { return "" }
  $fits = Get-JobCount ($FreeGb + $OwnGb) $Config $Threads
  if ($fits -ge 1.5 * $Jobs -and $fits - $Jobs -ge 4) { return "high" }
  return ""
}

# What a build is made from: the tree of the checkout's HEAD, or "changed" when tracked files
# other than the branding differ from it (tooling/lib.sh: BRANDING_PATHS_ERE, built_tree).
# Kept per target in out\<config>\.stedding-built-<target> for package-installer.ps1.
function Get-BuiltTree {
  $line = Get-Content (Join-Path $root "tooling\lib.sh") | Where-Object { $_ -match "^BRANDING_PATHS_ERE='(.*)'$" } | Select-Object -First 1
  if (-not $line -or $line -notmatch "^BRANDING_PATHS_ERE='(.*)'$") { throw "tooling/lib.sh has no BRANDING_PATHS_ERE" }
  $branding = $Matches[1]
  $changed = @(& git -C $Src -c core.quotePath=false diff --name-only --no-renames --ignore-submodules=all HEAD --)
  if ($LASTEXITCODE -ne 0) { throw "git could not compare the checkout at $Src with its HEAD" }
  if (@($changed | Where-Object { $_ -and $_ -cnotmatch $branding }).Count -gt 0) { return "changed" }
  # Not rev-parse "HEAD^{tree}": depot_tools' git.bat would lose the caret.
  foreach ($line in @(& git -C $Src cat-file -p HEAD)) { if ($line -match '^tree ([0-9a-f]+)$') { return $Matches[1] } }
  throw "git could not read the tree of the checkout at $Src"
}
function Get-StampPath([string]$target) { Join-Path $Src "$out\.stedding-built-$($target -replace '[^A-Za-z0-9_.-]', '_')" }

# Whether a build's log says a step died for lack of memory.
function Test-OutOfMemory([string]$Path) {
  return [bool](Select-String -LiteralPath $Path -Quiet -Pattern 'LLVM ERROR: out of memory',
    'paging file is too small', 'MemoryError', 'std::bad_alloc', 'not enough memory resources',
    'virtual memory exhausted')
}

# Stops the build started as $Id: its processes, and any siso of this checkout and output
# directory that outlived the cmd it was started from. Returns once that siso is gone, so
# another can start. The checkout counts: siso's command line names only out\<config>, and a
# run on a second checkout once stopped a release build of the first (2026-12-22).
function Stop-ThisBuild([int]$Id) {
  & taskkill /F /T /PID $Id | Out-Null
  for ($i = 0; $i -lt 15; $i++) {
    $left = @(Get-CimInstance Win32_Process -Filter "Name='siso.exe'" -ErrorAction SilentlyContinue | Where-Object { $_.CommandLine -like "*$out*" -and $_.ExecutablePath -like "$Src\*" })
    if ($left.Count -eq 0) { return }
    $left | ForEach-Object { Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue }
    Start-Sleep -Seconds 2
  }
}

function Get-FreeGb { (Get-CimInstance Win32_OperatingSystem).FreePhysicalMemory / 1MB }

# A running WSL distro keeps its page cache, up to the VM's memory cap, until it is told to
# drop it; the memory then returns to Windows within about a minute.
function Release-WslCache {
  if (-not (Get-Command wsl.exe -ErrorAction SilentlyContinue)) { return }
  $held = ((Get-Process vmmem, vmmemWSL -ErrorAction SilentlyContinue | Measure-Object WorkingSet64 -Sum).Sum) / 1GB
  if ($held -le 4) { return }
  $ErrorActionPreference = "Continue"
  $all = @(& wsl.exe -l -q 2>$null | ForEach-Object { ($_ -replace "`0", "").Trim() } | Where-Object { $_ })
  $running = @(& wsl.exe -l --running -q 2>$null | ForEach-Object { ($_ -replace "`0", "").Trim() } | Where-Object { $all -contains $_ })
  if ($running.Count -eq 0) { return }
  $before = Get-FreeGb
  foreach ($d in $running) { & wsl.exe -d $d -u root -- sh -c "sync; echo 1 > /proc/sys/vm/drop_caches" 2>$null | Out-Null }
  $last = $before
  for ($i = 0; $i -lt 12; $i++) {
    Start-Sleep -Seconds 5
    $now = Get-FreeGb
    if ($i -ge 2 -and $now - $last -lt 0.5) { break }
    $last = $now
  }
  Write-Host ("WSL ({0}) held {1:n0} GB; dropped its page cache: free memory {2:n0} -> {3:n0} GB" -f ($running -join ", "), $held, $before, (Get-FreeGb))
}
if (-not $Src) { throw "set STEDDING_CHROMIUM_SRC to the checkout's src directory, or pass -Src" }
if (-not (Test-Path (Join-Path $Src "BUILD.gn"))) { throw "no Chromium checkout at $Src" }
$Src = (Resolve-Path $Src).Path
$argsFile = Join-Path $root "tooling\args\$Config.gn"
if (-not (Test-Path $argsFile)) { throw "no gn args for '$Config' (expected $argsFile)" }
$version = (Get-Content (Join-Path $root "VERSION") -Raw).Trim()
if (-not $version) { throw "VERSION is empty" }
if ($BudgetMinutes -lt 0) { throw "-BudgetMinutes takes whole minutes, 0 for unlimited" }
$out = "out\$Config"

$outExe = Join-Path (Join-Path $Src $out) "chrome.exe"
$running = Get-Process chrome -ErrorAction SilentlyContinue | Where-Object { $_.Path -eq $outExe }
if ($running) {
  throw "a browser from $out is running (pid $($running[0].Id)); close it, or the link fails with permission denied"
}

$env:DEPOT_TOOLS_WIN_TOOLCHAIN = "0"
if ($env:STEDDING_DEPOT_TOOLS) { $env:PATH = "$($env:STEDDING_DEPOT_TOOLS);$($env:PATH)" }
if ($env:STEDDING_VPYTHON_ROOT) { $env:VPYTHON_ROOT = $env:STEDDING_VPYTHON_ROOT }
# In an ASan build the assembler is ASan-built too, and with ASan recording a stack for
# every allocation it needs more than 20 minutes for each of three of the assembly files
# (under 4 without): a build that never links, and a few "FAILED" nasm steps at the end of
# every chunk that read as errors (docs/HANDOFF.md, trap 57).
if (-not $env:ASAN_OPTIONS -and ((Get-Content $argsFile -Raw) -match '(?m)^\s*is_asan\s*=\s*true')) {
  $env:ASAN_OPTIONS = "malloc_context_size=0"
}
if (-not (Get-Command gn -ErrorAction SilentlyContinue)) {
  throw "gn is not on PATH; set STEDDING_DEPOT_TOOLS to your depot_tools directory"
}

# Object files rewritten since $since: the count of finished compile steps, the way
# tooling/build-chromium reads it. siso compacts its own log on start, so the log
# says nothing reliable about a resumed build; a fresh object is newer than the run.
function Get-StepsDone([string]$dir, [datetime]$since) {
  $objDir = Join-Path $dir "obj"
  if (-not (Test-Path $objDir)) { return 0 }
  $n = 0
  $sinceUtc = $since.ToUniversalTime()
  foreach ($f in [IO.Directory]::EnumerateFiles($objDir, "*.obj", [IO.SearchOption]::AllDirectories)) {
    if ([IO.File]::GetLastWriteTimeUtc($f) -gt $sinceUtc) { $n++ }
  }
  return $n
}

# BACKLOG S-72 (ADR 0023, docs/features/updates.md Up14): the Windows build carries the
# product's version in chrome/VERSION, so every release's installer is higher than the one
# before it on one Chromium pin and installs as an update beside a running Stedding, not as a
# repair: <milestone>.<100 x major + minor>.<patch>.<beta n, 999 for a release>, so
# 0.2.0-beta.19 on Chromium 156 is 156.2.0.19. Chromium's own version is kept on the line
# after (CHROMIUM_VERSION) for what the web and Google's services see. Written only when it
# changes, so an unchanged version rebuilds nothing; `git checkout chrome/VERSION` puts
# Chromium's back (tooling/sync-chromium does, before a sync).
$pinLine = Get-Content (Join-Path $root "tooling\chromium-version") | Where-Object { $_ -match '^CHROMIUM_TAG=' }
$chromiumVersion = ($pinLine -replace '^CHROMIUM_TAG=', '').Trim()
if ($chromiumVersion -notmatch '^(\d+)\.\d+\.\d+\.\d+$') { throw "tooling/chromium-version has no CHROMIUM_TAG" }
$milestone = [int]$Matches[1]
if ($version -notmatch '^(\d+)\.(\d+)\.(\d+)(-beta\.(\d+))?$') { throw "VERSION '$version' is not <major>.<minor>.<patch>[-beta.<n>]" }
$productMajor = [int]$Matches[1]; $productMinor = [int]$Matches[2]; $productPatch = [int]$Matches[3]
$beta = if ($Matches[5]) { [int]$Matches[5] } else { 999 }
# The Mac's CFBundleVersion has less room (_SteddingBundleVersion in
# build/apple/tweak_info_plist.py: minor and patch up to 99, beta 1 to 998), so a VERSION the
# Mac cannot build is refused here too, not first found at the Mac's release.
if ($productMinor -gt 99 -or $productPatch -gt 99 -or ($Matches[5] -and ($beta -lt 1 -or $beta -ge 999)) -or (100 * $productMajor + $productMinor) -gt 65535) {
  throw "VERSION '$version' does not fit the Windows version's fields and the Mac's CFBundleVersion (minor up to 99, patch up to 99, beta 1 to 998)"
}
$windowsVersion = "$milestone.$(100 * $productMajor + $productMinor).$productPatch.$beta"
$versionText = "MAJOR=$milestone`nMINOR=$(100 * $productMajor + $productMinor)`nBUILD=$productPatch`nPATCH=$beta`nCHROMIUM_VERSION=$chromiumVersion`n"
$versionPath = Join-Path $Src "chrome\VERSION"
if (-not (Test-Path $versionPath) -or ([IO.File]::ReadAllText($versionPath) -ne $versionText)) {
  [IO.File]::WriteAllText($versionPath, $versionText, (New-Object Text.UTF8Encoding $false))
  Write-Host "chrome/VERSION: $windowsVersion (Chromium $chromiumVersion)"
}

Push-Location $Src
try {
  New-Item -ItemType Directory -Force $out | Out-Null
  $gnArgs = (Get-Content $argsFile -Raw) -replace "`r`n", "`n"
  $gnArgs += "`n# Set by tooling/win/build.ps1 from VERSION; do not edit here.`nstedding_version = `"$version`"`n"
  # UTF-8 without a BOM, LF: gn reads the file as bytes.
  [IO.File]::WriteAllText((Join-Path (Get-Location).Path "$out\args.gn"), $gnArgs, (New-Object Text.UTF8Encoding $false))
  Write-Host "gn gen $out (stedding_version $version)"
  gn gen $out
  if ($LASTEXITCODE -ne 0) { throw "gn gen failed" }
  if ($GenOnly) { return }

  # The installer's file list takes every *.*.*.*.manifest in the out directory
  # (chrome/installer/mini_installer/chrome.release), and each build leaves its version's
  # assembly manifest there: 0.7.5's installer carried 62 of them, back to 153.0.8010.12.
  # Only this version's belongs in the installer.
  Get-ChildItem $out -File -Filter "*.manifest" |
    Where-Object { $_.Name -match '^\d+\.\d+\.\d+\.\d+\.manifest$' -and $_.Name -ne "$windowsVersion.manifest" } |
    ForEach-Object { Remove-Item -LiteralPath $_.FullName }

  $ninjaArgs = @("-C", $out)
  if ($KeepGoing) { $ninjaArgs += @("-k", "0") }
  $jobsHow = "set"
  $threads = (Get-CimInstance Win32_ComputerSystem).NumberOfLogicalProcessors
  if ($Jobs -le 0) {
    Release-WslCache
    $Jobs = Get-JobCount (Get-FreeGb) $Config $threads
    $jobsHow = "auto"
    Write-Host ("jobs: {0} from free memory ({1:n0} GB free) for {2}" -f $Jobs, (Get-FreeGb), $Config)
  }
  $budgetNote = if ($BudgetMinutes -eq 0) { "no budget: -BudgetMinutes 0" } else { "budget: $BudgetMinutes min; progress every minute" }

  # Forget what this build may change: its own targets' records, and those of another tree.
  $builtFrom = Get-BuiltTree
  $Targets | ForEach-Object { Remove-Item -LiteralPath (Get-StampPath $_) -Force -ErrorAction SilentlyContinue }
  Get-ChildItem $out -File -Force -Filter ".stedding-built-*" |
    Where-Object { (Get-Content $_.FullName -Raw).Trim() -ne $builtFrom } | Remove-Item -Force

  $log = Join-Path (Get-Location).Path "$out\build.log"
  $start = Get-Date
  $stoppedByBudget = $false
  $steps = 0
  $ramGB = (Get-CimInstance Win32_ComputerSystem).TotalPhysicalMemory / 1GB
  $resizeTo = $Jobs
  while ($resizeTo -gt 0) {
    $Jobs = $resizeTo
    $resizeTo = 0
    $runArgs = $ninjaArgs + @("-j", "$Jobs") + $Targets
    Write-Host "autoninja $($runArgs -join ' ')  ($budgetNote)"
    $runStart = Get-Date
    $stepsBefore = $steps
    # autoninja is a batch file; cmd runs it and owns the redirect, so the output
    # reaches the log whole and this script only reads the log's tail at the end.
    $cmdLine = "/c autoninja $($runArgs -join ' ') > `"$log`" 2>&1"
    $proc = Start-Process -FilePath "cmd.exe" -ArgumentList $cmdLine -NoNewWindow -PassThru
    # Touching the handle keeps the exit code readable after the process is gone
    # (Windows PowerShell 5.1 returns $null for a -PassThru process otherwise).
    $null = $proc.Handle
    $peakGB = 0
    $limitGB = 0
    $startFreeGB = Get-FreeGb
    $lowFreeGB = $startFreeGB
    $lowMinutes = 0
    $highMinutes = 0
    while (-not $proc.WaitForExit(60000)) {
      $elapsed = (Get-Date) - $start
      $steps = Get-StepsDone (Join-Path (Get-Location).Path $out) $start
      $compilers = @(Get-Process clang-cl -ErrorAction SilentlyContinue).Count
      $os = Get-CimInstance Win32_OperatingSystem
      $commitGB = ($os.TotalVirtualMemorySize - $os.FreeVirtualMemory) / 1MB
      $limitGB = $os.TotalVirtualMemorySize / 1MB
      if ($commitGB -gt $peakGB) { $peakGB = $commitGB }
      $freeGB = $os.FreePhysicalMemory / 1MB
      if ($freeGB -lt $lowFreeGB) { $lowFreeGB = $freeGB }
      Write-Host ("progress: {0} min, {1} steps done, {2} compilers, commit {3:n0} of {4:n0} GB, {5:n0} GB free" -f [int]$elapsed.TotalMinutes, $steps, $compilers, $commitGB, $limitGB, $freeGB)
      if ($BudgetMinutes -gt 0 -and $elapsed.TotalMinutes -ge $BudgetMinutes) {
        Write-Warning "build budget of $BudgetMinutes min exceeded at $steps steps; stopping it."
        $stoppedByBudget = $true
        Stop-ThisBuild $proc.Id
        $compilers = @(Get-Process clang-cl -ErrorAction SilentlyContinue).Count
        break
      }
      if ($jobsHow -ne "auto") { continue }
      $ownGB = ((Get-Process clang-cl, lld-link, siso -ErrorAction SilentlyContinue | Measure-Object WorkingSet64 -Sum).Sum) / 1GB
      $pressure = Get-JobPressure $Jobs $compilers $freeGB $ownGB $commitGB $limitGB $Config $threads
      $lowMinutes = if ($pressure -eq "low") { $lowMinutes + 1 } else { 0 }
      $highMinutes = if ($pressure -eq "high") { $highMinutes + 1 } else { 0 }
      if ($lowMinutes -lt 2 -and ($highMinutes -lt 3 -or ((Get-Date) - $runStart).TotalMinutes -lt 10)) { continue }
      Stop-ThisBuild $proc.Id
      Release-WslCache
      $fits = Get-JobCount (Get-FreeGb) $Config $threads
      $resizeTo = if ($lowMinutes -ge 2) { [math]::Max(2, [math]::Min($fits, [math]::Floor($Jobs / 2))) } else { [math]::Max($Jobs, $fits) }
      Write-Host ("jobs: {0} -> {1}, {2:n0} GB free" -f $Jobs, $resizeTo, (Get-FreeGb))
      break
    }

    if ($peakGB -gt 0) {
      # The measurement the figures above are checked against: kept, one line per run.
      $peakLine = "{0:yyyy-MM-dd HH:mm} jobs {1} ({2}), free {3:n0} GB at start, lowest {4:n0} GB, peak commit {5:n0} of {6:n0} GB, RAM {7:n0} GB, {8:n0} min, {9} steps" -f (Get-Date), $Jobs, $jobsHow, $startFreeGB, $lowFreeGB, $peakGB, $limitGB, $ramGB, ((Get-Date) - $runStart).TotalMinutes, ($steps - $stepsBefore)
      Write-Host "memory: $peakLine"
      Add-Content -Path (Join-Path (Get-Location).Path "$out\memory.log") -Value $peakLine
    }
    # Out of memory between two looks: the failed steps are memory's fault, not the code's.
    if ($resizeTo -eq 0 -and -not $stoppedByBudget -and $jobsHow -eq "auto" -and $Jobs -gt 2 -and
        $proc.ExitCode -ne 0 -and (Test-OutOfMemory $log)) {
      $resizeTo = [math]::Max(2, [math]::Floor($Jobs / 2))
      Write-Host "jobs: $Jobs -> $resizeTo, steps failed for lack of memory"
    }
  }
  if (Test-Path $log) {
    Write-Host "--- build.log (last 12 lines)"
    Get-Content $log -Tail 12 | ForEach-Object { Write-Host $_ }
  }
  if ($stoppedByBudget) {
    if ($steps -gt 0 -or $compilers -gt 0) {
      Write-Host "stopped by the budget while still making progress; a rerun resumes where it stopped. Ask the operator, then rerun with -BudgetMinutes <minutes> (0 = unlimited)."
      exit 2
    }
    Write-Host "stopped by the budget with no step finished and no compiler running: treat as stuck, not slow. Read $log before rerunning."
    exit 3
  }
  if ($proc.ExitCode -ne 0) {
    Write-Host "autoninja failed (exit $($proc.ExitCode)); the failing steps:"
    Select-String -Path $log -Pattern "^FAILED:" | Select-Object -First 40 | ForEach-Object { Write-Host $_.Line }
    exit 1
  }
  if ((Get-BuiltTree) -ne $builtFrom) {
    Write-Warning "the checkout changed while this build was running; build again before trusting or packaging it"
    $builtFrom = "changed"
  }
  $Targets | ForEach-Object { [IO.File]::WriteAllText((Get-StampPath $_), "$builtFrom`n", (New-Object Text.UTF8Encoding $false)) }
  Write-Host "built: $($Targets -join ', ') in $out"
} finally {
  Pop-Location
}
