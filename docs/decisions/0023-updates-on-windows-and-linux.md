# 0023 — Updates on Windows and Linux

Status: Accepted. Windows signatures use a key of their own: [ADR 0026](0026-a-windows-update-key.md). Linux's part is carried out by [ADR 0039](0039-linux-ships.md) (2026-12-01): apt and dnf repositories on GitHub, signed with a key of Linux's own. Its sentence on a self-contained Linux build is settled by [ADR 0040](0040-linux-tarball-aur-appimage.md) (2026-12-03). Amended by [ADR 0041](0041-arm64-joins-the-main-line.md) (2026-12-06): ARM64 builds join every main release and update themselves. Amended by [ADR 0031](0031-main-and-side-releases.md) (2026-11-03): what the feed may carry, main releases only; and by [ADR 0042](0042-flexible-releases.md) (2026-12-06): a phased rollout, a beta channel and a pause. Amended on 2026-12-10: system installs (below; BACKLOG S-169).
Date: 2026-10-16

## Context

[ADR 0022](0022-sparkle-updates-the-mac.md) updates the Mac from a signed feed. Windows needs the same quiet: no window of the updater's own. WinSparkle reads a Sparkle feed but shows windows of its own. Chromium can place a newer install beside a running one and swap it in at the next start (`new_chrome.exe`). Two releases on one Chromium pin need distinct installer versions, or the second install is a repair while Stedding is running.

Chromium's upgrade detector does not run in these builds: it polls the installed version only with `enable_update_notifications`, which is `is_chrome_branded`, and no patch in the series turns that on.

## Decision

Windows uses the browser's own updater, behind `stedding::AppUpdater`, on `stedding.updates.automatic` (patch 0073). On the Mac's schedule (ADR 0022; patch 0078, updates Up14) it reads `updates/appcast-windows.xml` through Chromium's network stack, downloads a later per-user installer, checks its length and Ed25519 signature, and runs it hidden while the browser is open. The sidebar then shows "New Stedding Version Available", and a click restarts into the new version. About, the command bar and the Settings switch are the Mac's ([updates](../features/updates.md)).

The Windows installer version is `<milestone>.<100 × major + minor>.<patch>.<beta>`, with 999 for a release: 0.2.0-beta.19 on Chromium 156 is 156.2.0.19 (patch 0073, S-72). The user agent and client hints keep Chromium's version (updates Up22).

Windows signatures use a key of their own ([ADR 0026](0026-a-windows-update-key.md)). `updates/appcast.xml` stays the Mac's feed.

Linux, when it ships, is updated by its package system: a signed apt or dnf repository for a `.deb` or `.rpm`, and Flathub for a Flatpak. The browser downloads nothing, and the Settings switch is not shown. Since the upgrade detector does not run, S-216 either turns it on or checks with Stedding's own code. A self-contained build (an AppImage or a tarball), if M9 ships one, uses the Windows updater with a feed of its own. (Amended 2026-12-03 by [ADR 0040](0040-linux-tarball-aur-appimage.md): the tarball does not update itself, pacman updates the AUR package, and an AppImage is updated by its zsync file; Linux has no updater of Stedding's.)

The install page and the update page open as on the Mac, on both platforms (updates Up9, Up10).

### System installs

Added 2026-12-10 (BACKLOG S-169, updates Up30). A copy installed for every user, under Program Files, cannot take the swap at the next start: Chromium asks Google Update to swap `new_chrome.exe` in for a system install, and Stedding has no Google Update. So such a copy installs only while it is closed. It downloads and checks the installer as a per-user copy does, then offers the version. When the user clicks, it runs the installer through Windows' administrator prompt with `--system-level`, the browser's process id and its arguments, and quits as a restart does, keeping its tabs. The installer waits for that browser to quit and for `chrome.exe` to be free, installs over it, and starts it again as the user at the desktop. Should the installer end without having done so, a process the browser left behind, its own version's `setup.exe`, does (added 2026-12-24, BACKLOG S-667). Declining the prompt, cancelling the quit, another user's open Stedding, or a failed install each leave a running browser that says the update failed; a quit held past the installer's wait becomes a restart, since the installer has given up. No scheduled task or service runs as SYSTEM, and nothing installs without a click and the prompt.

## Consequences

A Windows install requests its feed on that schedule, and [PRIVACY.md](../PRIVACY.md) names the request. Apt and dnf repositories, if they ship, need an OpenPGP key of the project's, kept as the EdDSA keys are.

WinSparkle remains a fallback only if this updater proves too costly to keep. It would bring its own windows.
