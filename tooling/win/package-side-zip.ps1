<#
Package a Windows side release as a zip (ADR 0031): what an install puts in Application\, from
the archive a built mini_installer holds (out\<Config>\chrome.7z), in one folder that runs from
wherever it is unpacked. Made for the Windows on ARM test build (S-404). A copy started from
the zip never updates itself: the updater acts only on a copy installed under
%LOCALAPPDATA%\Stedding\Application (updates Up21). Its profile is the installed copy's.

Usage (PowerShell, from anywhere):
  tooling\win\package-side-zip.ps1 -Config win-arm64-release -Kind win-arm64 -Version 0.7.5.1 [-Src <checkout src>]

Writes dist\Stedding-side-<Kind>-<Version>.zip, with a setup.cmd that gives Chromium's sandbox
the read access an installer gives, and a README.txt; tooling/publish-side writes its .sha256
and publishes it. Checks that the archive holds this VERSION's build and that chrome.exe is built
for the configuration's processor (ARM64 for an arm64 configuration, x64 otherwise).
#>
param(
  [Parameter(Mandatory = $true)][string]$Config,
  [Parameter(Mandatory = $true)][string]$Kind,
  [Parameter(Mandatory = $true)][string]$Version,
  [string]$Src = $env:STEDDING_CHROMIUM_SRC
)
$ErrorActionPreference = "Stop"
$root = (Resolve-Path (Join-Path $PSScriptRoot "..\..")).Path
if (-not $Src) { throw "set STEDDING_CHROMIUM_SRC to the checkout's src directory, or pass -Src" }
if ($Kind -notmatch '^[a-z0-9]+(-[a-z0-9]+)*$') { throw "Kind '$Kind': lower-case words joined by hyphens" }
if ($Version -notmatch '^\d+\.\d+\.\d+(-beta\.\d+)?\.\d+$') { throw "Version '$Version': a main version and one more number, as 0.7.5.1" }
$archive = Join-Path $Src "out\$Config\chrome.7z"
if (-not (Test-Path $archive)) { throw "no chrome.7z in out\$Config; build mini_installer there first" }
# chrome.7z is written by mini_installer alone: one older than chrome.exe is the build
# before the last, which a rebuild of chrome alone leaves behind.
$exe = Join-Path $Src "out\$Config\chrome.exe"
if ((Test-Path $exe) -and ((Get-Item $archive).LastWriteTime -lt (Get-Item $exe).LastWriteTime)) {
  throw "chrome.7z in out\$Config is older than chrome.exe: build mini_installer again"
}
$sevenZip = Join-Path $Src "third_party\lzma_sdk\bin\win64\7za.exe"
if (-not (Test-Path $sevenZip)) { throw "no 7za.exe at $sevenZip" }

# The build's own version, as package-installer.ps1 derives it from VERSION and the pin.
$product = (Get-Content (Join-Path $root "VERSION") -Raw).Trim()
$tagLine = Select-String -Path (Join-Path $root "tooling\chromium-version") -Pattern '^CHROMIUM_TAG=(.+)$'
if (-not $tagLine) { throw "no CHROMIUM_TAG in tooling\chromium-version" }
$milestone = $tagLine.Matches[0].Groups[1].Value.Trim().Split('.')[0]
if ($product -notmatch '^(\d+)\.(\d+)\.(\d+)(-beta\.(\d+))?$') { throw "VERSION '$product' is not x.y.z or x.y.z-beta.n" }
$beta = if ($Matches[5]) { $Matches[5] } else { "999" }
$want = "$milestone.$(100 * [int]$Matches[1] + [int]$Matches[2]).$($Matches[3]).$beta"
# A side version is this VERSION and one more number, so the site's label is the build's.
if (-not $Version.StartsWith("$product.")) { throw "Version '$Version' does not start with VERSION ($product)." }

$name = "Stedding-side-$Kind-$Version"
$stage = Join-Path ([IO.Path]::GetTempPath()) "$name-stage"
if (Test-Path $stage) { Remove-Item -Recurse -Force $stage }
New-Item -ItemType Directory -Force $stage | Out-Null
try {
  & $sevenZip x $archive "-o$stage" -y | Out-Null
  if ($LASTEXITCODE -ne 0) { throw "7za could not unpack $archive" }
  $bin = Join-Path $stage "Chrome-bin"
  if (-not (Test-Path (Join-Path $bin "chrome.exe"))) { throw "$archive has no Chrome-bin\chrome.exe" }
  if (-not (Test-Path (Join-Path $bin $want))) {
    $has = (Get-ChildItem $bin -Directory | ForEach-Object Name) -join ", "
    throw "$archive holds $has, not $want (VERSION $product): build mini_installer again with this VERSION"
  }

  # The processor chrome.exe is built for: the PE header's machine field.
  $bytes = [IO.File]::ReadAllBytes((Join-Path $bin "chrome.exe"))
  $pe = [BitConverter]::ToInt32($bytes, 0x3C)
  $machine = [BitConverter]::ToUInt16($bytes, $pe + 4)
  $expect = if ($Config -match 'arm64') { 0xAA64 } else { 0x8664 }
  if ($machine -ne $expect) { throw ("chrome.exe is built for machine 0x{0:X4}, not 0x{1:X4}" -f $machine, $expect) }

  Rename-Item $bin $name
  $folder = Join-Path $stage $name

  # An installer gives Chromium's AppContainer sandbox (the network service's) read access to
  # what it installs (chrome/installer/setup/configure_app_container_sandbox.cc). Files
  # unpacked from a zip have no such grant: the sandboxed network service cannot start, crashes,
  # and runs again outside the sandbox (seen 2026-12-03 on the x64 build). setup.cmd makes the
  # same grant on the unpacked folder, once, as its owner, with no administrator.
  $sids = @("S-1-15-3-1024-3424233489-972189580-2057154623-747635277-1604371224-316187997-3786583170-1043257646",
            "S-1-15-3-1024-2302894289-466761758-1166120688-1039016420-2430351297-4240214049-4028510897-3317428798")
  $grants = ($sids | ForEach-Object { "`"*${_}:(OI)(CI)(RX)`"" }) -join " "
  $setup = @(
    "@echo off",
    "rem Stedding from a zip: lets Chromium's sandboxed services read this folder, as",
    "rem Stedding's installer does for an installed copy. Run it once; no administrator needed.",
    "icacls `"%~dp0.`" /grant $grants /Q",
    "if errorlevel 1 (echo Could not give the sandbox access to this folder. & pause & exit /b 1)",
    "echo Done. Start Stedding with chrome.exe in this folder.",
    "pause")
  $cpu = if ($expect -eq 0xAA64) { "Windows on ARM (ARM64)" } else { "Windows (x64)" }
  $readme = @(
    "Stedding $want for $cpu, a test build",
    "",
    "A side release: not the next version for everyone, and not offered as an update.",
    "",
    "1. Unpack this folder where you want to keep it.",
    "2. Run setup.cmd in it once. It lets Chromium's sandbox read the folder, as the",
    "   installer does for an installed copy; without it the network service runs",
    "   outside the sandbox.",
    "3. Start chrome.exe.",
    "",
    "It does not update itself: a newer build is a new zip. Its profile is the installed",
    "Stedding's (%LOCALAPPDATA%\Stedding\User Data), so quit an installed Stedding before",
    "starting it; both read the same Spaces, bookmarks and settings.")
  [IO.File]::WriteAllText((Join-Path $folder "setup.cmd"), (($setup -join "`r`n") + "`r`n"), (New-Object Text.UTF8Encoding $false))
  [IO.File]::WriteAllText((Join-Path $folder "README.txt"), (($readme -join "`r`n") + "`r`n"), (New-Object Text.UTF8Encoding $false))
  $dist = Join-Path $root "dist"
  New-Item -ItemType Directory -Force $dist | Out-Null
  $target = Join-Path $dist "$name.zip"
  if (Test-Path $target) { Remove-Item -Force $target }
  & $sevenZip a -tzip -mx=9 $target $folder | Out-Null
  if ($LASTEXITCODE -ne 0) { throw "7za could not write $target" }
  $mb = [math]::Round((Get-Item $target).Length / 1MB, 1)
  Write-Host ("$name.zip  ($mb MB), $want, chrome.exe for machine 0x{0:X4}" -f $machine)
} finally {
  if (Test-Path $stage) { Remove-Item -Recurse -Force $stage }
}
