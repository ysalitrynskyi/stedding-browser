"""Makes the guest's screen ready for a driven run: its size, one question, and no banners.

The run needs a Retina screen of 1728 by 1117 points, macOS's question about recording the screen
answered (it asks once more after a new guest's first capture, and again every month), and no
notification or box of macOS's on top of the window: it takes the clicks meant for the browser.
"""
import subprocess
import sys
import time

import ApplicationServices as ax
import Quartz as q
from AppKit import NSScreen, NSWorkspace

SIZE = (1728, 1117, 3456)


def set_size():
    display = q.CGMainDisplayID()
    options = {q.kCGDisplayShowDuplicateLowResolutionModes: True}
    for mode in q.CGDisplayCopyAllDisplayModes(display, options):
        if (q.CGDisplayModeGetWidth(mode), q.CGDisplayModeGetHeight(mode),
                q.CGDisplayModeGetPixelWidth(mode)) == SIZE:
            _, change = q.CGBeginDisplayConfiguration(None)
            q.CGConfigureDisplayWithDisplayMode(change, display, mode, None)
            return q.CGCompleteDisplayConfiguration(change, q.kCGConfigurePermanently) == 0
    return False


def read(element, name):
    error, value = ax.AXUIElementCopyAttributeValue(element, name, None)
    return value if error == 0 else None


def buttons(element, depth=0):
    if read(element, "AXRole") == "AXButton":
        yield element
    if depth < 8:
        for child in read(element, "AXChildren") or []:
            yield from buttons(child, depth + 1)


def allow_recording():
    """Presses Allow in macOS's question about sshd-session, and in no other."""
    for app in NSWorkspace.sharedWorkspace().runningApplications():
        if "UserNotificationCenter" not in (app.bundleIdentifier() or ""):
            continue
        for window in read(ax.AXUIElementCreateApplication(app.processIdentifier()), "AXWindows") or []:
            words = " ".join(str(read(part, "AXValue") or "") for part in read(window, "AXChildren") or [])
            if "sshd-session" not in words:
                continue
            for button in buttons(window):
                if read(button, "AXTitle") == "Allow":
                    return ax.AXUIElementPerformAction(button, "AXPress") == 0
    return False


def banner():
    return any(w.get("kCGWindowOwnerName") == "Notification Center" and w["kCGWindowLayer"] > 0
               for w in q.CGWindowListCopyWindowInfo(q.kCGWindowListOptionOnScreenOnly, 0))


def question():
    """The words of a box of macOS's still on the screen: it takes every click under it."""
    for app in NSWorkspace.sharedWorkspace().runningApplications():
        if "UserNotificationCenter" in (app.bundleIdentifier() or ""):
            for window in read(ax.AXUIElementCreateApplication(app.processIdentifier()), "AXWindows") or []:
                words = [read(part, "AXValue") for part in read(window, "AXChildren") or []]
                return " ".join(str(word) for word in words if word) or "a box with no words"
    return ""


def pointer(kind, x, y):
    q.CGEventPost(q.kCGHIDEventTap, q.CGEventCreateMouseEvent(None, kind, (x, y), 0))
    time.sleep(0.15)


def close_banner():
    """The close button shows at a banner's corner once the pointer rests on it."""
    width = q.CGDisplayBounds(q.CGMainDisplayID()).size.width
    for step in range(6):
        pointer(q.kCGEventMouseMoved, width - 190 - step * 4, 88 + step)
    time.sleep(0.8)
    for kind in (q.kCGEventMouseMoved, q.kCGEventLeftMouseDown, q.kCGEventLeftMouseUp):
        pointer(kind, width - 355, 52)
    time.sleep(1.5)


sized = set_size()
time.sleep(1)
subprocess.run(["screencapture", "-x", "/tmp/ready.png"], check=False)
for _ in range(5):
    if allow_recording():
        print("recording the screen: allowed")
        break
    time.sleep(1)
for _ in range(8):
    if not banner():
        break
    close_banner()
subprocess.run(["screencapture", "-x", "/tmp/ready.png"], check=False)

faults = [text for ok, text in (
    (sized and NSScreen.mainScreen().backingScaleFactor() == 2, "the screen is not 1728x1117 Retina"),
    (q.CGPreflightScreenCaptureAccess(), "commands may not record the screen"),
    (ax.AXIsProcessTrusted() and q.CGPreflightPostEventAccess(), "commands may not use the pointer and keyboard"),
    (not banner(), "a notification is still on the screen"),
    (not question(), "macOS shows a box: " + question()),
) if not ok]
print("ready" if not faults else "not ready: " + "; ".join(faults))
sys.exit(bool(faults))
