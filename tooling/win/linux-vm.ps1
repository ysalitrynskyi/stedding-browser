<#
Makes and starts the Linux test VM in Hyper-V (docs/HANDOFF.md, "The Linux build"): a
generation 2 VM on the Default Switch, booting the disk and first-boot seed that
tooling/linux/vm-image.sh wrote into -Dir. The first boot installs the desktop, about ten
minutes, and restarts into GNOME signed in. From the PC the VM is <Name>.mshome.net, and from
another machine an SSH jump through the PC reaches it.

  tooling\win\linux-vm.ps1 -Dir <folder with disk.vhdx and seed.iso> [-Name stedding-linux]
                           [-MemoryGB 8] [-Cpus 8] [-Replace]

-Replace removes a VM of that name first (its disk is the new one in -Dir). Needs an elevated
shell and Hyper-V turned on.
#>
param(
  [Parameter(Mandatory = $true)][string]$Dir,
  [string]$Name = 'stedding-linux',
  [int]$MemoryGB = 8,
  [int]$Cpus = 8,
  [switch]$Replace
)
$ErrorActionPreference = 'Stop'
$disk = Join-Path $Dir 'disk.vhdx'
$seed = Join-Path $Dir 'seed.iso'
foreach ($f in @($disk, $seed)) { if (-not (Test-Path $f)) { throw "missing $f (run tooling/linux/vm-image.sh first)" } }

$old = Get-VM -Name $Name -ErrorAction SilentlyContinue
if ($old) {
  if (-not $Replace) { throw "a VM named $Name exists; pass -Replace to make it again" }
  if ($old.State -ne 'Off') { Stop-VM -Name $Name -TurnOff -Force }
  Remove-VM -Name $Name -Force
}

$vm = New-VM -Name $Name -Generation 2 -MemoryStartupBytes ([int64]$MemoryGB * 1GB) `
  -VHDPath $disk -SwitchName 'Default Switch' -Path $Dir
# Ubuntu boots with Secure Boot under the Microsoft UEFI CA, not the Windows template.
Set-VMFirmware -VMName $Name -EnableSecureBoot On -SecureBootTemplate 'MicrosoftUEFICertificateAuthority'
Set-VMProcessor -VMName $Name -Count $Cpus
Set-VMMemory -VMName $Name -DynamicMemoryEnabled $true -MinimumBytes 2GB `
  -StartupBytes ([int64]$MemoryGB * 1GB) -MaximumBytes ([int64]$MemoryGB * 2GB)
Add-VMDvdDrive -VMName $Name -Path $seed
# The disk first, so the seed is read as data and never booted.
Set-VMFirmware -VMName $Name -FirstBootDevice (Get-VMHardDiskDrive -VMName $Name)
Set-VMVideo -VMName $Name -ResolutionType Single -HorizontalResolution 1920 -VerticalResolution 1080
Set-VM -Name $Name -AutomaticCheckpointsEnabled $false -AutomaticStartAction Nothing `
  -AutomaticStopAction ShutDown -CheckpointType Standard
Enable-VMIntegrationService -VMName $Name -Name 'Guest Service Interface'
Start-VM -Name $Name
"$Name started: $((Get-VM -Name $Name).State); first boot installs the desktop and restarts"
