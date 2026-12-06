# Three platforms: what builds where, and when

From 2026-12-01 every release is macOS, Windows and Linux (`PLAN.md` decision 33, ADR 0039).
This is the plan for making all three in parallel with few rebuilds. The commands are in
`docs/HANDOFF.md` ("The Windows build", "The Linux build") and `docs/AGENT-LOOP.md`.

## The machines

| Machine | Builds | Tests | Release role |
|---|---|---|---|
| The Mac (Apple silicon) | `release`, `mac-checks` | the Mac's suites and acceptance, only while the Mac is free for them (`docs/AGENT-LOOP.md`) | signs, notarizes and publishes the DMG; the Sparkle feed (ADR 0022) |
| The Windows PC, Windows | `win-release`, `win-checks`, `win-asan` | the Windows suites, in the signed-in session | the installer and its feed (ADR 0026 key) |
| The Windows PC, WSL2 Ubuntu 24.04 | `linux-release`, the `.deb` and `.rpm` | the Linux suites under Xvfb, which never reach a screen | signs the Linux repositories (ADR 0039 key) |
| The Windows PC, a Hyper-V VM: Ubuntu 24.04 GNOME | nothing | the real Linux desktop: launch, keys, the window's buttons, Wayland and X11, installing and upgrading the packages | none |

The PC has 32 threads and 64 GB. WSL gets 48 GB and 32 GB of swap; the VM 8 GB to 16 GB.
Windows and Linux builds run at once: `tooling/win/build.ps1` sizes its jobs from free memory
after asking WSL to give back its page cache, and `tooling/build-chromium` on Linux sizes its
jobs from the memory WSL has available. Side by side for 21 minutes on 2026-12-01, neither ran
out of memory; the link steps, and an ASan build beside a Linux build, were not measured.

## One series, four checkouts

`patches/` on `main` is the source. Each checkout (the Mac's, Windows', WSL's) holds it as
commits on `stedding-work` at the pin. A fix goes into the patch that owns the code
(`tooling/fold-fix`, `tooling/fold-all`); a change only Linux needs goes into the Linux patch
at the series' end (0210), as Windows' went into 0039, so no older patch is rewritten for it.

What keeps rebuilds few:

- **Move files, not trees.** Send another checkout only the files whose content changed
  (`tooling/pc-round` from the Mac to Windows); an unchanged file keeps its time, and siso
  rebuilds nothing for it (trap 44). Never `tooling/apply-patches` over a built tree
  (trap 89).
- **Fold with plumbing.** `fold-fix` and `fold-all` rewrite commits without checking files
  out, so the tree's times stay.
- **Widen, don't move.** A Linux fix adds `|| BUILDFLAG(IS_LINUX)` to a guard or adds
  Linux-only code, so only the touched files recompile on the Mac and Windows. Guard what
  that code alone uses too, a member or a helper: a private field read only under `IS_LINUX`
  but declared for every platform failed Windows' and the Mac's `-Werror` builds
  (`-Wunused-private-field`, 2026-12-01). Build Windows' touched files before pushing a Linux
  patch; a Linux build cannot show it.
- **Build only what is asked:** `chrome`, `unit_tests` and `stedding_browser_tests`. An
  incremental Linux build of a few files took 30 to 60 seconds on 2026-12-01.
- **Keep the output directories.** A full Linux build took 2 h 28 min; an incremental one
  takes minutes.

## The loop for a change

1. Edit in the checkout that builds first. On the PC that is WSL's: Linux builds there in
   place, the bash tooling runs natively, and its file system is fast.
2. Build `linux-release` and run the feature's tests (`tooling/dev test <feature> --no-build`
   and its browser tests). Under Xvfb they run beside anything else.
3. Send the changed files to the Windows checkout, build `win-release`, and run the same
   tests there, in the signed-in session.
4. When the Mac is free, the same on the Mac.
5. Fold, `tooling/update-patches`, `tooling/check-repo`, commit, push (`docs/AGENT-LOOP.md`).

## Before a release

| | Mac | Windows | Linux |
|---|---|---|---|
| Build | `release` (and `mac-checks` for the suites) | `win-release`, `win-checks`, `win-asan` | `linux-release`; `tooling/linux/package.sh` |
| Suites | unit and browser, release and checks | the release gate, `tooling/win/release-gate.sh` | unit and browser under Xvfb |
| Real screen | acceptance on the Mac | acceptance on the PC | the VM: launch, the window's buttons, keys, a page, the welcome flow; Wayland and X11 |
| Install | the DMG; the update from the previous release | the installer; the update from the previous release | the `.deb` from the signed repository, then the upgrade from the previous release |

The three builds run at once: the Mac's on the Mac, Windows' and Linux's on the PC.

## Publishing

`tooling/publish-release` publishes the release; whichever platform is first creates it and
the others add their files. The Mac adds the DMG and Windows the installer. Linux, from the
Mac (`tooling/linux/publish.sh`, with WSL's `dist/linux` copied over), adds the `.deb`, the
`.rpm`, the tarball and the AppImage (with its `.zsync`), with their checksums, after
`tooling/linux/repo.sh` signed them in WSL. Then the feeds: the Mac's appcast, Windows'
appcast, and for Linux the `linux-apt` release's assets and `updates/rpm` on `main`.
`docs/HANDOFF.md` ("After a release") lists every place a release must reach.

## Development, by kind of work

| Work | Where |
|---|---|
| Views, sidebar, Spaces, WebUI: most of the series | WSL on the PC first, then Windows, then the Mac |
| Mac-only code (AppKit, Sparkle, the menu bar) | the Mac |
| Windows-only code (installer, updater, DWM, AltGr) | Windows on the PC |
| Linux-only code (frame, packaging, desktop integration) | WSL; checked on the VM |
| Tooling, docs | any; `tooling/check-repo` before a commit |
