<#
tooling\win\drive.ps1's Drive-Keys sends a chord's keys by their virtual key, from VkKeyScan. It
was declared without a character set, so it was VkKeyScanA: a character the ANSI code page lacks
reached it as '?', and Ctrl+<snowman> went out as Ctrl and the '?' key. As VkKeyScanW it says -1
for a character the layout cannot type, whose low byte, 0xFF, is no key either. Such a key is
refused now, before any key goes down. Windows PowerShell 5.1, on the PC:

  powershell -NoProfile -ExecutionPolicy Bypass -File tooling\tests\s579-drive-keys-unmappable.ps1

-Tooling names the tooling folder under test (default: the one holding this file). drive.ps1 is
dot-sourced and its guard and key sender are stubs: no key is pressed and no window is touched.
#>
param([string]$Tooling = (Split-Path -Parent $PSScriptRoot))
$ErrorActionPreference = 'Continue'
$failures = 0
function Fail($what) { "FAIL: $what"; $script:failures++ }

. (Join-Path $Tooling 'win\drive.ps1') -Exe (Join-Path $env:TEMP 'no-such\chrome.exe')
$script:sent = @()
function Drive-Guard { $true }
function Drive-Mark { }
function Drive-Key([byte]$Vk, [switch]$Up) { $script:sent += "$Vk$(if ($Up) { ' up' })" }

if ((Drive-VkOf 'a') -ne 0x41) { Fail "Drive-VkOf 'a' is $(Drive-VkOf 'a'), not 0x41" }
$snowman = [string][char]0x2603
$threw = ''
try { $null = Drive-VkOf $snowman } catch { $threw = $_.Exception.Message }
if ($threw -notlike '*no key*') { Fail "Drive-VkOf of a character the layout cannot type gave $(Drive-VkOf $snowman)" }

$threw = ''
$result = $null
try { $result = Drive-Keys "ctrl+$snowman" } catch { $threw = $_.Exception.Message }
if ($threw -notlike '*no key*') { Fail "Drive-Keys 'ctrl+<snowman>' was not refused (it returned '$result')" }
if ($script:sent.Count -gt 0) { Fail "keys went out for it: $($script:sent -join ', ')" }

$script:sent = @()
if (-not (Drive-Keys 'ctrl+a')) { Fail "Drive-Keys 'ctrl+a' was refused" }
if (($script:sent -join ',') -ne '17,65,65 up,17 up') { Fail "Drive-Keys 'ctrl+a' sent $($script:sent -join ', ')" }

if ($failures -gt 0) { "$failures failure(s)"; exit 1 }
'pass'
exit 0
