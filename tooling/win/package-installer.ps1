<#
Package the Windows installer for a release: the mini_installer.exe a win-release
build produced, named for the product version and platform beside its sha256, in
dist/ -- the Windows half of what tooling/package-dmg does on the Mac (ADR 0018).
-Arch arm64 packages the ARM64 installer from win-arm64-release (ADR 0041), which
every release carries beside the x64 one.

Usage (PowerShell, from anywhere):
  tooling\win\package-installer.ps1 [-Config win-release] [-Src <checkout src>]
      dist\Stedding-<VERSION>-win-x64.exe
  tooling\win\package-installer.ps1 -Arch arm64 [-Config win-arm64-release] [-Src <checkout src>]
      dist\Stedding-<VERSION>-win-arm64.exe

The checksum file is "<sha256>  <name>", the shape shasum writes and
tooling/publish-release reads; paste the number into docs/release-notes/v<VERSION>.md
under Windows, or publish-release refuses the notes.

The installer must be built from this commit's series: build.ps1 keeps the tree each target
was built from in out\<config>\.stedding-built-<target>, and one that is not
patches/series.tree's, such as an installer from before the last fixes, is refused.

<image>.build beside it records the build the installer came from (ADR 0044): VERSION,
the configuration, the commit and series (the tree of patches/) it was packaged at, the
tree it was built from, and how it is signed. publish-release publishes only an installer of the configuration
tooling/shipping-config names for its architecture.
#>
param(
  [ValidateSet("x64", "arm64")]
  [string]$Arch = "x64",
  [string]$Config = "",
  [string]$Src = $env:STEDDING_CHROMIUM_SRC
)
$ErrorActionPreference = "Stop"
$root = (Resolve-Path (Join-Path $PSScriptRoot "..\..")).Path
if (-not $Src) { throw "set STEDDING_CHROMIUM_SRC to the checkout's src directory, or pass -Src" }
# The shipping configuration for this architecture (tooling/shipping-config, ADR 0044).
$platform = "win-$Arch"
$shipping = Get-Content (Join-Path $root "tooling\shipping-config") | ForEach-Object {
  if ($_ -match "^$([regex]::Escape($platform))\s+(\S+)") { $Matches[1] }
} | Select-Object -First 1
if (-not $Config) { $Config = $shipping }
if (-not $Config) { throw "tooling/shipping-config names no configuration for $platform" }
$version = (Get-Content (Join-Path $root "VERSION") -Raw).Trim()
$installer = Join-Path $Src "out\$Config\mini_installer.exe"
if (-not (Test-Path $installer)) { throw "no mini_installer.exe in out\$Config; run tooling\win\build.ps1 -Config $Config" }

# The installer's own version (its version resource, chrome/VERSION when it was built) must be
# the one this VERSION makes: an installer built before VERSION changed carries the old number
# under the new name (2026-12-02: "Stedding-0.7.5-win-x64.exe" installed 158.7.4.999).
$tagLine = Select-String -Path (Join-Path $root "tooling\chromium-version") -Pattern '^CHROMIUM_TAG=(.+)$'
if (-not $tagLine) { throw "no CHROMIUM_TAG in tooling\chromium-version" }
$milestone = $tagLine.Matches[0].Groups[1].Value.Trim().Split('.')[0]
if ($version -notmatch '^(\d+)\.(\d+)\.(\d+)(-beta\.(\d+))?$') { throw "VERSION '$version' is not x.y.z or x.y.z-beta.n" }
$beta = if ($Matches[5]) { $Matches[5] } else { "999" }
$want = "$milestone.$(100 * [int]$Matches[1] + [int]$Matches[2]).$($Matches[3]).$beta"
$built = (Get-Item $installer).VersionInfo.FileVersion
if (-not $built) { throw "mini_installer.exe in out\$Config has no version resource" }
if ($built.Trim() -ne $want) {
  throw "mini_installer.exe in out\$Config is $built, not $want (VERSION $version): build it again with this VERSION"
}

# The processor the installer is built for, from its PE header's machine field: an x64 installer
# under the ARM64 name would put the x64 build on an ARM computer, and the ARM64 feed item with it.
$stream = [IO.File]::OpenRead($installer)
try {
  $head = New-Object byte[] 4096
  [void]$stream.Read($head, 0, $head.Length)
} finally { $stream.Dispose() }
$pe = [BitConverter]::ToInt32($head, 0x3C)
$machine = [BitConverter]::ToUInt16($head, $pe + 4)
$expect = if ($Arch -eq "arm64") { 0xAA64 } else { 0x8664 }
if ($machine -ne $expect) {
  throw ("mini_installer.exe in out\$Config is built for machine 0x{0:X4}, not {1} (0x{2:X4})" -f $machine, $Arch, $expect)
}

# The installer must be this commit's series: a fix round changes the patches and not the
# version, so one built before it passes everything above (tooling/lib.sh, built_write).
$tree = ""
foreach ($line in @(& git -C $root show HEAD:patches/series.tree)) { if ($line -match '^tree ([0-9a-f]+)') { $tree = $Matches[1] } }
if (-not $tree) { throw "patches/series.tree names no tree at this commit" }
$stamp = Join-Path $Src "out\$Config\.stedding-built-mini_installer"
$from = if (Test-Path $stamp) { (Get-Content $stamp -Raw).Trim() } else { "" }
if ($from -ne $tree) {
  $why = if (-not $from) { "nothing says which tree it was built from" }
    elseif ($from -eq "changed") { "it was built from a checkout with uncommitted changes, or one that changed during the build" }
    else { "it was built from tree $($from.Substring(0, 12)), and this commit's series is $($tree.Substring(0, 12))" }
  throw "mini_installer.exe in out\$Config is another build: $why. Build it at this commit: tooling\win\build.ps1 -Config $Config"
}

$dist = Join-Path $root "dist"
New-Item -ItemType Directory -Force $dist | Out-Null
$name = "Stedding-$version-win-$Arch.exe"
$target = Join-Path $dist $name
Copy-Item $installer $target -Force
$hash = (Get-FileHash $target -Algorithm SHA256).Hash.ToLower()
[IO.File]::WriteAllText("$target.sha256", "$hash  $name`n", (New-Object Text.UTF8Encoding $false))
# The record publish-release checks: the shape tooling/lib.sh's build_record writes.
$commit = (& git -C $root rev-parse HEAD).Trim()
$patches = try { (& git -C $root rev-parse HEAD:patches 2>$null) } catch { $null }
if (-not $patches) { $patches = "none" }
$record = @(
  "# Written by tooling/package-dmg or tooling/win/package-installer.ps1 (ADR 0044).",
  "version=$version", "platform=$platform", "config=$Config", "commit=$commit",
  "patches=$($patches.Trim())", "tree=$tree", "signing=unsigned"
) -join "`n"
[IO.File]::WriteAllText("$target.build", "$record`n", (New-Object Text.UTF8Encoding $false))

$mb = [math]::Round((Get-Item $target).Length / 1MB, 1)
Write-Host "$name  ($mb MB)"
Write-Host "sha256 $hash"
$note = if ($Config -ne $shipping) { ", not the shipping config $shipping; publish-release refuses it" } else { "" }
Write-Host "build  $name.build ($Config$note)"
# This version's installer for the other architecture belongs beside this one (ADR 0041).
$thisVersion = "^Stedding-$([regex]::Escape($version))-win-(x64|arm64)\.exe(\.sha256|\.build)?$"
Get-ChildItem $dist -File | Where-Object { $_.Name -notmatch $thisVersion } | ForEach-Object {
  Write-Warning "also in dist/: $($_.Name) -- publish-release takes the installers named for this version"
}
