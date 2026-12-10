# Parks the real cursor in the bottom-right corner of the primary screen before a run of
# the browser tests (docs/HANDOFF.md, trap 78): test windows open at the screen's top
# left, and a cursor resting over a test window's sidebar expands it on hover and fails
# the hover and edge tests. It moves the cursor only when nobody has touched the mouse or
# keyboard for ten seconds, so it never takes the pointer from someone using the machine; then
# it says so and does nothing.
#
# A move can fail without a word: SetCursorPos does nothing while an elevated window is in
# front (Task Manager starts elevated) or the session has no desktop to draw on (trap 155).
# So the cursor is read back (GetCursorPos), and the script says it was parked only when it
# is there.
#
# Windows PowerShell 5.1; tooling/dev and tooling/pc-round run it before each browser leg:
#
#   powershell -NoProfile -File tooling\win\park-cursor.ps1
#
# The exit code is 0 when the cursor is parked, 1 when the machine was in use, 2 when the
# cursor did not get there (the line printed starts "CURSOR NOT PARKED").
Add-Type @"
using System;
using System.Runtime.InteropServices;
public static class StedPark {
  [StructLayout(LayoutKind.Sequential)] public struct LASTINPUTINFO { public uint cbSize; public uint dwTime; }
  [StructLayout(LayoutKind.Sequential)] public struct POINT { public int X; public int Y; }
  [DllImport("user32.dll")] public static extern bool GetLastInputInfo(ref LASTINPUTINFO p);
  [DllImport("kernel32.dll")] public static extern uint GetTickCount();
  [DllImport("user32.dll", SetLastError = true)] public static extern bool SetCursorPos(int x, int y);
  [DllImport("user32.dll", SetLastError = true)] public static extern bool GetCursorPos(out POINT p);
  [DllImport("user32.dll")] public static extern int GetSystemMetrics(int i);
}
"@

function Get-IdleSeconds {
  $info = New-Object StedPark+LASTINPUTINFO
  $info.cbSize = 8
  [void][StedPark]::GetLastInputInfo([ref]$info)
  ([StedPark]::GetTickCount() - $info.dwTime) / 1000
}

# SM_CXSCREEN, SM_CYSCREEN: the primary screen, where test windows open.
function Get-ScreenSize { , @([StedPark]::GetSystemMetrics(0), [StedPark]::GetSystemMetrics(1)) }

function Set-CursorAt([int]$X, [int]$Y) { [StedPark]::SetCursorPos($X, $Y) }

# Where the cursor is, or $null when it cannot be read.
function Get-CursorAt {
  $p = New-Object StedPark+POINT
  if (-not [StedPark]::GetCursorPos([ref]$p)) { return $null }
  , @($p.X, $p.Y)
}

# Parks the cursor; returns the exit code and the line to print.
function Invoke-Park {
  $idle = Get-IdleSeconds
  if ($idle -lt 10) {
    return [pscustomobject]@{ Code = 1
      Line = "cursor not parked: the mouse or keyboard was used $([int]$idle) s ago (trap 78)" }
  }
  $size = Get-ScreenSize
  $x = $size[0] - 2
  $y = $size[1] - 2
  $moved = Set-CursorAt $x $y
  $at = Get-CursorAt
  # Two pixels of slack: a scaled display can round the position read back.
  if ($moved -and $at -and [Math]::Abs($at[0] - $x) -le 2 -and [Math]::Abs($at[1] - $y) -le 2) {
    return [pscustomobject]@{ Code = 0; Line = "cursor parked at $($at[0]),$($at[1])" }
  }
  $where = if ($at) { "is at $($at[0]),$($at[1])" } else { 'cannot be read (GetCursorPos failed)' }
  $why = if ($moved) { 'SetCursorPos said it moved' } else { 'SetCursorPos failed' }
  [pscustomobject]@{ Code = 2
    Line = "CURSOR NOT PARKED: it $where, not at $x,$y; $why. Most likely an elevated window is in front, e.g. Task Manager: minimize it (a normal console cannot; use an elevated one) and run again. A session without a desktop stops the move too. Until then the hover and edge tests may fail (traps 78, 155)" }
}

$result = Invoke-Park
Write-Output $result.Line
exit $result.Code
