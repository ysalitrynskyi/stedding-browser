# 0040 — A Linux tarball, then the AUR and an AppImage

Status: Accepted (the owner, 2026-12-03, `PLAN.md` decision 36). Amends ADR 0039 ("No tarball,
AppImage or Flatpak yet") and settles ADR 0023's sentence on a self-contained Linux build.
Date: 2026-12-03

## Context

Linux ships a `.deb` and an `.rpm` that add Stedding's signed repository, so the package system
updates them (ADR 0039). Arch and its derivatives, openSUSE's and Fedora's immutable editions,
and people who keep programs in their home folder use neither. The owner asked for more ways to
install (BACKLOG S-586). Flatpak runs Chromium's sandbox only through zypak and keeps a profile
of its own; Flathub wants a build from source and turns away young projects; Snap adds only
Ubuntu, which the `.deb` covers. ADR 0023 said a self-contained build would use Windows'
updater with a feed of its own; that updater has never run on Linux.

## Decision

- **A signed tarball from 0.7.6**, in every release beside the packages:
  `stedding-<version>-linux-x86_64.tar.xz`, the `.deb`'s `/opt/stedding` in one folder of that
  name, without the parts that name `/opt/stedding` (the repository job, the AppArmor profile,
  GNOME's default-browser entry), and with a short `README` (`tooling/linux/package.sh`). It
  is signed with the packages' key (`<tarball>.asc`, `tooling/linux/repo.sh`) and listed in
  `stedding-linux-SHA256SUMS`.
- **The tarball does not update itself** and adds no repository: the next version is the next
  tarball, unpacked beside the old one. No Linux updater is written for it.
- **Its sandbox.** On Ubuntu 23.10 and later, AppArmor denies user namespaces to a program
  without a profile, so the tarball's Chromium sandbox needs `chrome-sandbox` made setuid root
  once (`sudo chown root:root` and `chmod 4755`), as Chromium's own documentation says. The
  tarball does not install an AppArmor profile: one for a folder the user can write would
  lift the restriction for anything placed there.
- **Then the AUR package** `stedding-bin`, built from the tarball, once the owner has an AUR
  account (registration was closed on 2026-12-03); pacman updates it. **Then an AppImage**,
  updated through its own zsync file on the release. Each gets its own amendment here when it
  is built.
- **No Flatpak, Flathub or Snap for now**, and no ARM64 tarball until Linux ARM64 is built.

## Amendment, 2026-12-04: the AppImage

The owner, 2026-12-04, from the options shown: build it, with AppImage's own tools. The AppImage,
`stedding-<version>-x86_64.AppImage`, is the tarball's files in one file, made with
`appimagetool` and AppImage's type-2 runtime (downloaded from the AppImage/appimagetool and
AppImage/type2-runtime releases on GitHub, kept beside the build, not in this repository). It is
signed like the tarball (`.asc`), listed in `stedding-linux-SHA256SUMS`, and carries
`gh-releases-zsync` update information, with its `.zsync` on the release, so AppImage's own
updaters fetch the next version; Stedding does not update it.

- **Its sandbox.** An AppImage is mounted nosuid, so the setuid helper cannot work in it, and
  Chromium's sandbox there is the one on unprivileged user namespaces. Where those are denied
  to it (Ubuntu 23.10 and later, by AppArmor), it cannot run sandboxed. It then refuses to
  start, says why, and names the `.deb`, the `.rpm` and the tarball. It never starts without its
  sandbox: no `--no-sandbox`, and no AppArmor profile for a path a user can write
  (`tooling/linux/AppRun`).
- Its profile is `~/.config/stedding`, as every Linux format's.

## Consequences

- Every Linux release is one more file to build, sign and upload, and one more check: the
  tarball unpacked on the VM, refused without the setuid helper, started with it. The AppImage
  adds two files and a check of its own: refused on the VM's Ubuntu, started where user
  namespaces are allowed.
- A tarball copy stays on its version until its user fetches the next one. The release notes
  and `docs/INSTALL.md` say so.
- The profile is `~/.config/stedding` for every Linux format, so a user can move between the
  tarball and a package without losing anything; a second copy started while one runs opens
  its window in the one already running.
