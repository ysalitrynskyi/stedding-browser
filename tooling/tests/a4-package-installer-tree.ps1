<#
tooling\win\package-installer.ps1 packages only an installer built from this commit's series. It
checked the version and the processor, and a fix round changes neither: an installer from before
the last fixes was packaged and recorded as the commit that has them (audit 4). build.ps1 keeps
the tree each target was built from in out\<config>\.stedding-built-<target>. Windows PowerShell
5.1, on the PC:

  powershell -NoProfile -ExecutionPolicy Bypass -File tooling\tests\a4-package-installer-tree.ps1

-Tooling names the tooling folder under test (default: the one holding this file). The installer
is a small program compiled here with this VERSION's version resource.
#>
param([string]$Tooling = (Split-Path -Parent $PSScriptRoot))
$ErrorActionPreference = 'Continue'
$failures = 0
function Fail($what) { "FAIL: $what"; $script:failures++ }

$work = Join-Path ([IO.Path]::GetTempPath()) ("stedding-test-" + [guid]::NewGuid().ToString('N').Substring(0, 8))
$repo = Join-Path $work 'repo'
$src = Join-Path $work 'src'
$out = Join-Path $src 'out\win-release'
$tree = '1' * 40
try {
  New-Item -ItemType Directory -Force (Join-Path $repo 'tooling\win'), (Join-Path $repo 'patches'), $out | Out-Null
  Copy-Item (Join-Path $Tooling 'win\package-installer.ps1') (Join-Path $repo 'tooling\win\')
  Copy-Item (Join-Path $Tooling 'shipping-config') (Join-Path $repo 'tooling\')
  Set-Content (Join-Path $repo 'tooling\chromium-version') 'CHROMIUM_TAG=150.0.1.1'
  Set-Content (Join-Path $repo 'VERSION') '0.9.1'
  Set-Content (Join-Path $repo 'patches\series.tree') "base 0`ntree $tree"
  Push-Location $repo
  & git init -q . 2>$null
  & git add -A 2>$null
  & git -c user.name=t -c user.email=t@example.invalid commit -q -m '0.9.1' 2>$null
  Pop-Location

  $parameters = New-Object CodeDom.Compiler.CompilerParameters
  $parameters.GenerateExecutable = $true
  $parameters.OutputAssembly = Join-Path $out 'mini_installer.exe'
  $parameters.CompilerOptions = '/platform:x64'
  Add-Type -CompilerParameters $parameters -TypeDefinition @'
[assembly: System.Reflection.AssemblyFileVersion("150.9.1.999")]
class P { static void Main() { } }
'@
  if (-not (Test-Path (Join-Path $out 'mini_installer.exe'))) { Fail 'the test could not compile its installer' }

  $stamp = Join-Path $out '.stedding-built-mini_installer'
  $image = Join-Path $repo 'dist\Stedding-0.9.1-win-x64.exe'
  # Packages in a process of its own, as the gate does: its exit code and what it said.
  function Package {
    $said = & powershell.exe -NoProfile -ExecutionPolicy Bypass -File (Join-Path $repo 'tooling\win\package-installer.ps1') -Src $src 2>&1 | Out-String
    return @{ Code = $LASTEXITCODE; Said = ($said -replace '\s+', ' ') }
  }

  $r = Package
  if ($r.Code -eq 0 -or (Test-Path $image)) { Fail 'packaged an installer nothing says the tree of' }
  Set-Content $stamp ('2' * 40)
  $r = Package
  if ($r.Code -eq 0 -or (Test-Path $image)) { Fail 'packaged an installer built before the last fixes' }
  if ($r.Said -notmatch 'another build') { Fail "does not say it is another build: $($r.Said)" }
  Set-Content $stamp 'changed'
  $r = Package
  if ($r.Code -eq 0 -or (Test-Path $image)) { Fail 'packaged an installer built with uncommitted changes' }
  Set-Content $stamp $tree
  $r = Package
  if ($r.Code -ne 0 -or -not (Test-Path $image)) { Fail "refused this series' installer: $($r.Said)" }
  elseif ((Get-Content "$image.build") -notcontains "tree=$tree") { Fail 'the record does not name the tree' }
} finally {
  Remove-Item -Recurse -Force $work -ErrorAction SilentlyContinue
}
if ($failures) { exit 1 }
exit 0
