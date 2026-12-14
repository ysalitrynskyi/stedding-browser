<#
tooling\win\drive.ps1's Drive-Find took the browser's first wide Chrome_WidgetWin_1 window in
z-order for its main frame. A download bubble shown at launch is above the frame and wide enough,
so a driven run went on with the bubble's handle, which died when Esc closed the bubble
(2026-12-11). It now takes only a window nothing owns, with a BrowserView in it. Windows
PowerShell 5.1, on the PC, in the signed-in session (the stand-in's windows must be on a desktop):

  powershell -NoProfile -ExecutionPolicy Bypass -File tooling\tests\c25-drive-find-frame.ps1

-Tooling names the tooling folder under test (default: the one holding this file). Drive-Launch
starts a stand-in browser, built here as chrome.exe, that opens a frame like the browser's (a
Chrome_WidgetWin_1 window holding a window of class BrowserView, which UI Automation reports as
that class) and then, above it, either a bubble the frame owns or a window nothing owns that holds
no BrowserView, as a picture-in-picture window is. Both are wider than the old 300-pixel test.
#>
param([string]$Tooling = (Split-Path -Parent $PSScriptRoot))
$ErrorActionPreference = 'Stop'
$failures = 0
function Fail($what) { "FAIL: $what"; $script:failures++ }

$work = Join-Path $env:TEMP "stedding-test-c25-$PID"
New-Item -ItemType Directory -Force $work | Out-Null
try {
  $exe = Join-Path $work 'chrome.exe'
  Add-Type -OutputType WindowsApplication -OutputAssembly $exe -TypeDefinition @'
using System;
using System.IO;
using System.Runtime.InteropServices;
public static class StandIn {
  delegate IntPtr WndProc(IntPtr h, uint m, IntPtr w, IntPtr l);
  [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)]
  struct WNDCLASSEX {
    public uint cbSize, style; public WndProc lpfnWndProc; public int cbClsExtra, cbWndExtra;
    public IntPtr hInstance, hIcon, hCursor, hbrBackground; public string lpszMenuName, lpszClassName; public IntPtr hIconSm;
  }
  [StructLayout(LayoutKind.Sequential)]
  struct MSG { public IntPtr hwnd; public uint message; public IntPtr wParam, lParam; public uint time; public int x, y; }
  [DllImport("user32.dll", CharSet = CharSet.Unicode)] static extern ushort RegisterClassEx(ref WNDCLASSEX c);
  [DllImport("user32.dll", CharSet = CharSet.Unicode)] static extern IntPtr CreateWindowEx(uint ex, string cls, string name, uint style, int x, int y, int w, int h, IntPtr parent, IntPtr menu, IntPtr inst, IntPtr param);
  [DllImport("user32.dll")] static extern IntPtr DefWindowProc(IntPtr h, uint m, IntPtr w, IntPtr l);
  [DllImport("user32.dll")] static extern int GetMessage(out MSG m, IntPtr h, uint min, uint max);
  [DllImport("user32.dll")] static extern bool TranslateMessage(ref MSG m);
  [DllImport("user32.dll")] static extern IntPtr DispatchMessage(ref MSG m);
  [DllImport("kernel32.dll", CharSet = CharSet.Unicode)] static extern IntPtr GetModuleHandle(string n);
  static readonly WndProc Proc = DefWindowProc;
  static void Register(string name) {
    var c = new WNDCLASSEX();
    c.cbSize = (uint)Marshal.SizeOf(typeof(WNDCLASSEX));
    c.lpfnWndProc = Proc;
    c.hInstance = GetModuleHandle(null);
    c.hbrBackground = (IntPtr)6;
    c.lpszClassName = name;
    RegisterClassEx(ref c);
  }
  public static void Main(string[] args) {
    string kind = "bubble";
    foreach (string a in args) { if (a.StartsWith("--stand-in=")) { kind = a.Substring(11); } }
    Register("Chrome_WidgetWin_1");
    Register("BrowserView");
    const uint Overlapped = 0x00CF0000, Visible = 0x10000000, Child = 0x40000000, Popup = 0x80000000;
    IntPtr inst = GetModuleHandle(null);
    IntPtr frame = CreateWindowEx(0, "Chrome_WidgetWin_1", "Stand-in frame", Overlapped | Visible,
                                  100, 100, 900, 700, IntPtr.Zero, IntPtr.Zero, inst, IntPtr.Zero);
    CreateWindowEx(0, "BrowserView", "", Child | Visible, 0, 0, 880, 650, frame, IntPtr.Zero, inst, IntPtr.Zero);
    IntPtr above = CreateWindowEx(0, "Chrome_WidgetWin_1", "Stand-in " + kind, Popup | Visible, 200, 150, 420, 320,
                                  kind == "bubble" ? frame : IntPtr.Zero, IntPtr.Zero, inst, IntPtr.Zero);
    File.WriteAllText(Environment.GetEnvironmentVariable("STAND_IN_WINDOWS"), frame.ToInt64() + " " + above.ToInt64());
    MSG m;
    while (GetMessage(out m, IntPtr.Zero, 0, 0) > 0) { TranslateMessage(ref m); DispatchMessage(ref m); }
  }
}
'@
  $env:STAND_IN_WINDOWS = Join-Path $work 'windows.txt'
  . (Join-Path $Tooling 'win\drive.ps1') -Exe $exe -DebugPort 9445

  foreach ($kind in @('bubble', 'unowned')) {
    Remove-Item $env:STAND_IN_WINDOWS -ErrorAction SilentlyContinue
    $script:Drive.Profile = $null
    $picked = [IntPtr]::Zero
    try {
      $picked = Drive-Launch -Profile (Join-Path $work "profile $kind") -Extra @("--stand-in=$kind")
    } catch {
      Fail "${kind}: Drive-Launch found no window: $($_.Exception.Message)"
    }
    for ($i = 0; $i -lt 40 -and -not (Test-Path $env:STAND_IN_WINDOWS); $i++) { Start-Sleep -Milliseconds 250 }
    if (-not (Test-Path $env:STAND_IN_WINDOWS)) {
      Fail "${kind}: the stand-in browser was not started, or opened no window"
    } else {
      $frame, $above = (Get-Content $env:STAND_IN_WINDOWS -Raw).Trim() -split ' ' | ForEach-Object { [IntPtr][long]$_ }
      if ($picked -ne [IntPtr]::Zero -and $picked -ne $frame) {
        $what = if ($picked -eq $above) { "the $kind window above it" } else { "window $picked" }
        Fail "${kind}: Drive-Launch took $what, not the frame"
      }
      if ($picked -ne [IntPtr]::Zero -and $script:Drive.Hwnd -ne $frame) { Fail "${kind}: the window driven is not the frame" }
      if (Get-Command Drive-IsFrame -ErrorAction SilentlyContinue) {
        if (Drive-IsFrame $above) { Fail "${kind}: Drive-IsFrame takes the $kind window for a frame" }
        if (-not (Drive-IsFrame $frame)) { Fail "${kind}: Drive-IsFrame does not take the frame for one" }
      }
    }
    Get-CimInstance Win32_Process -Filter "Name='chrome.exe'" |
      Where-Object { $_.ExecutablePath -eq $exe } | ForEach-Object { Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue }
  }
} finally {
  Get-CimInstance Win32_Process -Filter "Name='chrome.exe'" |
    Where-Object { $_.ExecutablePath -like "$work\*" } | ForEach-Object { Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue }
  Start-Sleep -Milliseconds 500
  Remove-Item -Recurse -Force $work -ErrorAction SilentlyContinue
}

if ($failures -gt 0) { "$failures failure(s)"; exit 1 }
'pass'
exit 0
