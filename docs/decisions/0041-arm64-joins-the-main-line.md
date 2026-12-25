# 0041 — ARM64 joins the main line and updates itself

Status: Accepted (2026-12-06). Amends ADR 0031 (point 5 and its amendment of 2026-12-04: the ARM test builds), ADR 0023 (the Windows feed's items), ADR 0039 and ADR 0040 (what each Linux release carries). Built and shipped in 0.7.8 (BACKLOG S-604).
Date: 2026-12-06

## Context

Since 0.7.5 the Windows and Linux builds for ARM64 have been side releases (ADR 0031): a zip and a tarball, tagged `side-<kind>-<version>.1`, never in a feed, shown on the site as test builds. Neither updates itself. The zip cannot: the Windows updater acts only on a copy installed under `%LOCALAPPDATA%\Stedding\Application` (updates Up21), and the feed reader takes only `windows-x64` items (`update_feed.cc`), so an installed ARM copy would be offered the x64 installer. Decided on 2026-12-06: the ARM builds update themselves from the next version.

Nothing here runs ARM64: the PC cross-compiles both builds, and the Mac is the only ARM machine, without Windows or Linux on it.

## Decision

1. **ARM64 is built, tested and published with every main release**, as x64 is, under the same tag and the same rule that every platform is released together (`PLAN.md` decision 35). The side track for ARM ends; the last side builds are 0.7.6.1.
2. **Windows on ARM gets a per-user installer**, `Stedding-<version>-win-arm64.exe`, from the ARM64 `mini_installer`. The feed gains one item per release for it, `sparkle:os="windows-arm64"`, signed with the Windows update key (ADR 0026). The browser reads the items for its own architecture only: an ARM64 build `windows-arm64`, an x64 build `windows-x64`. Both architectures install to the same folder and share the profile.
3. **Linux on ARM gets the x86_64 set:** an arm64 `.deb` and an aarch64 `.rpm` in the same apt and dnf repositories (the apt repository lists both architectures; dnf reads `updates/rpm/aarch64`, where the package's repository file already points), an aarch64 AppImage with its `.zsync`, an aarch64 Flatpak in the same Flatpak repository, and a tarball that does not update itself, as on x86_64.
4. **No ARM item reaches a feed or a repository before an ARM machine has run it:** a workflow on GitHub's ARM runners installs the previous release, updates it from a copy of the feed or the repositories, starts it and checks its version. Until that has passed once, the release's notes say the ARM builds have not run on ARM hardware. The publishing tools hold to it: `tooling/arm-check`.
5. **Moving over:** a zip or tarball from a side release stays as it is. The site and the release notes ask its users to install the installer or a package once.

## Consequences

- Every release costs the PC an ARM64 Windows build (131 minutes on 2026-12-05, incremental) and WSL an ARM64 Linux build (143 minutes on 2026-12-05, incremental), beside the x64 work.
- `tooling/publish-release`, `tooling/win/package-installer.ps1`, `tooling/win/publish-appcast.ps1`, `tooling/appcast.py`, `tooling/linux/package.sh`, `repo.sh`, `publish.sh` and `flatpak.sh` each take the second architecture; `tooling/win/release-gate.sh` builds it.
- The site offers ARM64 as a download of each platform, not as a test build; ADR 0031's test-build card is retired.
- A feed item cannot be withdrawn (the updater's replay guard), so ARM items are written only by the publishing tools, after point 4.
