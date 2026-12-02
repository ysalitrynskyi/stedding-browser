<#
Package the Windows installer for a release: the mini_installer.exe a win-release
build produced, named for the product version and platform beside its sha256, in
dist/ -- the Windows half of what tooling/package-dmg does on the Mac (ADR 0018).

Usage (PowerShell, from anywhere):
  tooling\win\package-installer.ps1 [-Config win-release] [-Src <checkout src>]

The checksum file is "<sha256>  <name>", the shape shasum writes and
tooling/publish-release reads; paste the number into docs/release-notes/v<VERSION>.md
under Windows, or publish-release refuses the notes.
#>
param(
  [string]$Config = "win-release",
  [string]$Src = $env:STEDDING_CHROMIUM_SRC
)
$ErrorActionPreference = "Stop"
$root = (Resolve-Path (Join-Path $PSScriptRoot "..\..")).Path
if (-not $Src) { throw "set STEDDING_CHROMIUM_SRC to the checkout's src directory, or pass -Src" }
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

$dist = Join-Path $root "dist"
New-Item -ItemType Directory -Force $dist | Out-Null
$name = "Stedding-$version-win-x64.exe"
$target = Join-Path $dist $name
Copy-Item $installer $target -Force
$hash = (Get-FileHash $target -Algorithm SHA256).Hash.ToLower()
[IO.File]::WriteAllText("$target.sha256", "$hash  $name`n", (New-Object Text.UTF8Encoding $false))

$mb = [math]::Round((Get-Item $target).Length / 1MB, 1)
Write-Host "$name  ($mb MB)"
Write-Host "sha256 $hash"
Get-ChildItem $dist -File | Where-Object { $_.Name -ne $name -and $_.Name -ne "$name.sha256" } | ForEach-Object {
  Write-Warning "also in dist/: $($_.Name) -- publish-release takes the image named for this version"
}
