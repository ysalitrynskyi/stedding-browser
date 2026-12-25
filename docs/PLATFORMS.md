# Three platforms: what builds where, and when

From 2026-12-01 every release is macOS, Windows and Linux (`PLAN.md` decision 33, ADR 0039).
This is the plan for making all three in parallel with few rebuilds. The commands are in
`docs/HANDOFF.md` ("The Windows build", "The Linux build") and `docs/AGENT-LOOP.md`.

## The machines

| Machine | Builds | Tests | Release role |
|---|---|---|---|
| The Mac (Apple silicon) | `release`, `mac-checks` | the Mac's suites and acceptance, only while the Mac is free for them (`docs/AGENT-LOOP.md`) | signs, notarizes and publishes the DMG; the Sparkle feed (ADR 0022) |
| The Mac's own VM, macOS (hidden) | nothing | the browser suite, and the acceptance scripts on an app, while the Mac is in use (below) | none |
| The Windows PC, Windows | `win-release`, `win-checks`, `win-asan` | the Windows suites, in the signed-in session | the installer and its feed (ADR 0026 key) |
| The Windows PC, WSL2 Ubuntu 24.04 | `linux-release`, the `.deb` and `.rpm` | the Linux suites under Xvfb, which never reach a screen | signs the Linux repositories (ADR 0039 key) |
| The Windows PC, a Hyper-V VM: Ubuntu 24.04 GNOME | nothing | the real Linux desktop: launch, keys, the window's buttons, Wayland and X11, installing and upgrading the packages | none |

The PC has 32 threads and 64 GB. WSL may take up to 48 GB and 32 GB of swap; the VM 8 GB to
16 GB.

## The Mac's own VM

`tooling/mac-vm/vm.sh` makes and drives a macOS guest on the Mac: no window, no sound, a screen,
pointer and keyboard of its own. The checks that need nobody at the Mac run in it while somebody
is, and no other app takes a key there.

```
tooling/mac-vm/vm.sh make                    # once: 31 GB to download, 36 GB kept, 80 GB free to begin
tooling/mac-vm/vm.sh app dist/signed/.../Stedding.app && tooling/mac-vm/vm.sh accept all OUT_DIR
tooling/mac-vm/vm.sh tests && tooling/mac-vm/vm.sh test
tooling/mac-vm/vm.sh stop
```

Measured on 2026-12-22 with 0.7.11: the browser suite's 2,591 tests took 71 minutes, three at a time, a
test 1.6 times as long as on the Mac itself; the guest used 2.3 of the Mac's processors on average and
13 GB at most. Its failures were those of the tests themselves (S-728, S-733, both fixed since), two that passed
alone, and three for what the guest lacked: `make` and `tests` have given it that since. Every part of
the acceptance scripts runs there too.

- **Not there:** speed and smoothness (its graphics are Apple's virtual device), Touch ID, the notch,
  a second display, sleep, protected video, signing. Those stay on the Mac.
- **A failure in it is a failure** until the same test passes alone there and on the Mac.
- It holds 4 processors and up to 13 GB: stop it when no check uses it.
- `make` puts a key and a small helper on the guest's disk while it is off, and lets commands sent
  that way record the guest's screen and use its pointer. That is the guest's own permission
  list; the Mac's is not touched.

## Two builds on the PC

Windows and Linux can build at once. Both count what the PC has free, when they start and again
while they run (they stop and go on with fewer jobs when memory runs out, with more when there
is room for half as many again): `tooling/win/build.ps1`, and `tooling/build-chromium` in WSL,
by what Windows has left and not by WSL's own count. What a build takes: about
1.1 to 1.7 GB a job, and one large link of 7 GB (`win-release`), 18 (`win-checks`) or 15 (`win-asan`).

- The build that starts second gets the leftovers until the other ends or memory runs out.
  `STEDDING_LINUX_JOBS=6` fixes the Linux build's number. Tests in WSL and Windows' own suites
  run beside a build of the other.
- Save the VM when no check uses it (`Save-VM stedding-linux`): idle, it holds 6 GB.
- Never run a build script under test against a second checkout's output folder of the same
  name while a gate builds, unless it stops only its own processes (trap 156).

What is left to see is `BACKLOG.md` S-727.

## One series, four checkouts

`patches/` on `main` is the source. Each checkout (the Mac's, Windows', WSL's) holds it as
commits on `stedding-work` at the pin. A fix goes into the patch that owns the code
(`tooling/fold-fix`, `tooling/fold-all`); a change only Linux needs goes into the Linux patch
at the series' end (0210), as Windows' went into 0039, so no older patch is rewritten for it.

What keeps rebuilds few:

- **Move files, not trees.** Send another checkout only the files whose content changed
  (`tooling/pc-round` from the Mac to Windows; `tooling/move-series` for a pushed series); an
  unchanged file keeps its time, and siso rebuilds nothing for it (trap 44). Never
  `tooling/apply-patches` over a built tree (trap 89): on 2026-12-21 it turned a build of about
  20 minutes into one to three hours, for each gate.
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
4. The same on the Mac: its build when the Mac can spare it, the tests in its VM or, when nobody
   is at it, on the Mac.
5. Fold, `tooling/update-patches`, `tooling/check-repo`, commit, push (`docs/AGENT-LOOP.md`).

## Before a release

| | Mac | Windows | Linux |
|---|---|---|---|
| Build | `release` (and `mac-checks` for the suites) | `win-release`, `win-checks`, `win-asan` | `linux-release`; `tooling/linux/package.sh` |
| Suites | unit and browser, release and checks | the release gate, `tooling/win/release-gate.sh` | unit and browser under Xvfb |
| Real screen | acceptance on the Mac | acceptance on the PC | the VM: launch, the window's buttons, keys, a page, the welcome flow; Wayland and X11 |
| Install | the DMG; the update from the previous release | the installer; the update from the previous release | the `.deb` from the signed repository, then the upgrade from the previous release |

The three platforms build at once: the Mac on the Mac, Windows and Linux on the PC, sharing it
as above. The order of a round, and what may change once it has begun, is in
`docs/AGENT-LOOP.md`, "A release round".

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
