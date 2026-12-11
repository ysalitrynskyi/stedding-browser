# 0018 — Windows: Chromium’s own installer, per user, under Stedding’s name

Status: Accepted. Windows applies updates itself: [0023](0023-updates-on-windows-and-linux.md) and [0026](0026-a-windows-update-key.md), in the product since patch 0073. Signing is still open (`BACKLOG.md` S-56).
Date: 2026-09-09

## Context

Chromium’s `mini_installer` is a self-extracting archive of `setup.exe` and the browser. It installs per user without elevation, registers the browser with the shell, and uninstalls cleanly. Google’s updater is a separate component.

An MSIX package is not useful without a signing certificate. A second installer, such as Inno Setup or NSIS, would repeat what `setup.exe` already does. A zip registers nothing and cannot be the default browser.

Before patch 0041 the Windows build was Chromium in every key Windows uses: `%LOCALAPPDATA%\Chromium`, the name, the ProgIDs, the COM classes and the sandbox prefix. An installer from that build would have replaced a Chromium install.

## Decision

- **The installer is Chromium’s `mini_installer`.** `tooling/win/build.ps1` builds it from `win-release` ([win-release.gn](../../tooling/args/win-release.gn): non-component, no symbols), `tooling/win/package-installer.ps1` packages it as `dist/Stedding-<VERSION>-win-x64.exe` with its sha256, and `tooling/publish-release` publishes it, joining a release the other platform already made.
- **The published install is per user.** The browser is `%LOCALAPPDATA%\Stedding\Application`, the profile `%LOCALAPPDATA%\Stedding\User Data` ([windows.md](../features/windows.md) N3, N6). A system-wide install is not part of what we publish (`BACKLOG.md` S-169).
- **The install mode is Stedding’s** (`chrome/install_static/chromium_install_modes.h`, patch 0041). The product path, app name, app id and ProgIDs (`SteddingHTM`, `SteddingPDF`) are Stedding’s, the launch scheme is `stedding:`, and the Active Setup GUID, the toast activator, the elevator, the tracing service and the sandbox SID prefix are Stedding’s own. A Stedding install and a Chromium install share no registry key, COM class or app container. The two interface IIDs are Stedding’s own as well. An IID names an interface the elevation or tracing service is compiled with, so the `dynamic_guids` of `chrome/elevation_service/BUILD.gn` and `chrome/windows_services/elevated_tracing_service/BUILD.gn` give `IElevator2Chromium` and `ISystemTraceSessionChromium` Stedding’s IIDs when the IDL is compiled, and the mode names the same ones (since 2026-12-10, `BACKLOG.md` S-169). An uninstall deletes the Interface and TypeLib keys of the IIDs it registered, so an IID shared with Chromium would take a system Chromium’s App-Bound Encryption with it. The IIDs the mode named before 2026-12-10 matched no interface either service implements; an update deletes their keys. The Chromium-branded installer packs `elevation_service.exe` as well (`chrome/installer/mini_installer/chrome.release` listed it for Google Chrome alone): setup registers the service for every system-level install, and without its file the service could not start. Tried on 2026-12-10 on a Windows 10 virtual machine: 0.7.8 installed system-wide made no App-Bound Encryption key (the encrypt call failed with 0x80070002, the service’s file missing); the update to the fixed build deleted 0.7.8’s interface keys and registered Stedding’s, the service started when the browser asked for it, the key was made, and a cookie stored App-Bound (`v20`) read back after a restart; the uninstall left no Stedding key, service or file, and left the interface keys a system Chromium registers in place.
- **Policies are Stedding's own.** Decided on 2026-12-10 (`BACKLOG.md` S-171): every policy is read from `HKLM` and `HKCU\SOFTWARE\Policies\Stedding` (`Recommended` beneath it), the key `install_static` already read `UserDataDir` and `MetricsReportingEnabled` from; the browser's other policies and the installer's crash reporting had read `Policies\Chromium`. Nothing falls back to Chromium's key: a policy set for Chromium is not one for Stedding, as on Linux (`/etc/stedding/policies`, [linux.md](../features/linux.md) X2).
- **The installer is unsigned.** SmartScreen warns; each release's notes give the two clicks: More info, then Run anyway. Signing is S-56.
- **Windows updates itself.** The updater, the feed and the key are 0023 and 0026. [ROADMAP.md](../ROADMAP.md) M8: from 0.2.0 beta 19.

## Consequences

`tooling/publish-release --check` refuses the installer when the checksum does not match the file, the notes do not carry that checksum, the tree is dirty, or the commit is not pushed. The same checks apply to the Mac image.

`win-release` is not the Mac’s `official` configuration, which carries PGO and ThinLTO (`tooling/args/official.gn`), so performance numbers are not taken from `win-release`. M8 still has signing, CI and the Windows performance budgets left ([ROADMAP.md](../ROADMAP.md)).

A machine can have Stedding and Chromium installed together (windows N3).
