# 0039 — Linux ships beside macOS and Windows

Status: Accepted (2026-12-01: every release ships for Windows, macOS and Linux; the signing key and the GitHub repository approved the same day). Amends ADR 0006 (Linux is no longer unshipped) and carries out ADR 0023's Linux part. Amended by ADR 0040 (2026-12-03: a signed tarball from 0.7.6, then the AUR and an AppImage). Amended by [ADR 0041](0041-arm64-joins-the-main-line.md) (2026-12-06): ARM64 builds join every main release and update themselves. Amended by [ADR 0042](0042-flexible-releases.md) (2026-12-06): Linux can be released alone, and a version can be paused in its repositories.
Date: 2026-12-01

## Context

ADR 0006 put Linux third and unshipped, and ADR 0023 designed its updates: the package system, a signed apt or dnf repository, the browser downloading nothing. On 2026-12-01 a trial build of the whole series compiled on Linux with no change and launched (`BACKLOG.md` S-216). It was then decided that every release carries all three platforms, from builds that run in parallel and rebuild little. Chromium already makes `.deb` and `.rpm` packages that add their own repository on install. Its Linux identity (profile folder, desktop entry, keyring secret) is Chromium's, which a Chromium installed beside Stedding would share.

## Decision

- **Linux x86_64 ships** in every release once its gate passes (`docs/PLATFORMS.md`), from the first release after this ADR. ARM64 Linux is not built.
- **Where it is made.** Built in WSL2 (Ubuntu 24.04) on the Windows PC, `tooling/args/linux-release.gn`, with the bash tooling the Mac uses; its suites run under Xvfb there. A Hyper-V VM on the same PC, an Ubuntu 24.04 GNOME desktop made by `tooling/win/linux-vm.ps1`, is the real screen: the window, the keys, installing and updating the packages.
- **What ships.** A `.deb` (Debian, Ubuntu and their derivatives) and an `.rpm` (Fedora, openSUSE, RHEL-likes), from Chromium's `chrome/installer/linux` targets: the package `stedding-stable`, installed in `/opt/stedding`, run as `stedding`, with Stedding's menu entry and icons (`tooling/linux/package.sh`). Their version is Windows' (`158.7.5.999` for 0.7.5 on M158, BACKLOG S-72), so every release upgrades the one before on the same pin. No tarball, AppImage or Flatpak yet.
- **How it updates.** By the package system alone (ADR 0023); the browser has no updater on Linux. Installing a package adds Stedding's repository and key, as Chrome's packages add Google's. apt reads a flat repository, the assets of a rolling GitHub release `linux-apt` (prerelease, so never "latest"). dnf and zypper read `updates/rpm/x86_64/repodata` from `main`, whose packages point at the version's own release. Everything is on GitHub, as the other feeds are (ADR 0014); no other service.
- **The key.** One OpenPGP key, RSA-4096, sign-only, five years (fingerprint `917230E352DF025D05562A2E8DBF07FB31834BCF`), signs apt's `InRelease`, dnf's `repomd.xml` and every `.rpm`. It lives on the release PC in WSL, its passphrase protected by DPAPI for the signing account, as the Windows update key is (ADR 0026); a backup is on the release Mac, the passphrase in its Keychain (`tooling/linux/signing-key.sh`). The public half is `updates/linux/stedding.asc` and in every package.
- **Linux's own identity.** `~/.config/stedding` (and `~/.cache/stedding`), `stedding.desktop`, the icon `stedding`, the keyring secret "Stedding Safe Storage": never Chromium's (`docs/features/linux.md` X2). Every Linux release has had them, from the first, 0.7.5: none used `~/.config/chromium` or "Chromium Safe Storage", so unlike the Mac's move ([0009](0009-macos-bundle-identifier.md)) nothing comes across, and a profile in Chromium's folder is Chromium's (recorded 2026-12-10, `BACKLOG.md` S-171).
- **Linux behaves as Windows** wherever the series wrote Windows for "not the Mac": the key map (Alt+1 to Alt+9, the Ctrl+Alt chords), the window's buttons on the address row, the device names, the print shortcut. Arc, which has no Linux version, is not offered there.
- **Linux-only changes are one patch** at the series' end, as Windows' were (patch 0039), so older patches are not rewritten and the other machines rebuild only the files it touches.

## Consequences

- A release is three builds and three gates. The Mac's image still needs the Mac; Windows and Linux are both on the PC and run at once (`docs/PLATFORMS.md`).
- Two keys on the PC now, one per platform, each with its own backup. Losing the Linux key means a new key carried by a package the user installs by hand, as for Windows.
- GNOME keeps Ctrl+Alt with the arrows for its workspaces, so there Stedding's Space chords on those keys never reach the browser; Alt+1 to Alt+9, the chips and the command bar still do (`docs/SHORTCUTS.md`).
- Gaps stay recorded in `BACKLOG.md` S-216 until fixed: Move to Trash, the DRM notice's other browser, links from other apps as little windows, the clipboard's privacy hints, the window's corner buttons with the row hidden.
