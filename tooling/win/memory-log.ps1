# Writes down the memory in use while a suite runs (BACKLOG S-783): every -Seconds, one line
# in -Log with the time, the megabytes Windows has promised to programs, its limit, the free
# physical memory, and the three programs holding most, each name with all its processes.
# Windows refuses memory (error 1455) once the promised megabytes reach the limit.
# It ends when -Stop, a file, is there; tooling/win/release-gate.sh starts and stops it.
param(
  [Parameter(Mandatory = $true)][string]$Log,
  [Parameter(Mandatory = $true)][string]$Stop,
  [int]$Seconds = 10
)
$ErrorActionPreference = 'SilentlyContinue'
while (-not (Test-Path -LiteralPath $Stop)) {
  $os = Get-CimInstance Win32_OperatingSystem
  $most = Get-Process | Group-Object ProcessName | ForEach-Object {
    [pscustomobject]@{
      Name = $_.Name; Count = $_.Count
      MB   = [int](($_.Group | Measure-Object PrivateMemorySize64 -Sum).Sum / 1MB)
    }
  } | Sort-Object MB -Descending | Select-Object -First 3
  $line = '{0} promised={1} limit={2} free={3} {4}' -f (Get-Date -Format 'HH:mm:ss'),
    [int](($os.TotalVirtualMemorySize - $os.FreeVirtualMemory) / 1KB),
    [int]($os.TotalVirtualMemorySize / 1KB), [int]($os.FreePhysicalMemory / 1KB),
    (($most | ForEach-Object { '{0}({1})={2}' -f $_.Name, $_.Count, $_.MB }) -join ' ')
  Add-Content -LiteralPath $Log -Value $line -Encoding ascii
  Start-Sleep -Seconds $Seconds
}
