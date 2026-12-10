# Building Stedding

How to build Stedding from source on macOS, Windows and Linux. Why the project is built
this way is [ARCHITECTURE.md](../ARCHITECTURE.md); which machine builds what, and when, is
[PLATFORMS.md](../PLATFORMS.md); the traps already paid for are in
[HANDOFF.md](../HANDOFF.md).

`depot_tools` (`gclient`, `gn`, `autoninja`, a pinned Python), always local: every file in
`tooling/args/` sets `use_remoteexec = false`. `autoninja` picks siso at this pin, on both
platforms ([HANDOFF.md](../HANDOFF.md) traps 1 and 54). The scripts in `tooling/` are the
procedure; there is no second, hand-run list.

## Layout

| Path | Default | Override |
|---|---|---|
| This repository | the clone | `$STEDDING_ROOT` |
| depot_tools | `~/depot_tools` | `$DEPOT_TOOLS_DIR` |
| gclient checkout root | `~/chromium` | `$CHROMIUM_ROOT` |
| Chromium source | `~/chromium/src` | `$CHROMIUM_SRC` |
| depot_tools git cache | `~/chromium-git-cache` | `$GIT_CACHE_PATH` |

These are `tooling/lib.sh`'s defaults. A `CHROMIUM_ROOT` set on the first sync is recorded
by `tooling/sync-chromium` in `.stedding-local` (local state, never committed).

On Windows the PowerShell build has no default path: `STEDDING_CHROMIUM_SRC` is the
checkout's `src`, `STEDDING_DEPOT_TOOLS` depot_tools when not on `PATH`,
`STEDDING_VPYTHON_ROOT` a short vpython directory
([HANDOFF.md](../HANDOFF.md#the-windows-build), trap 34). The bash scripts take
`CHROMIUM_ROOT` as a POSIX path (`/c/...`). No git cache there: `tooling/sync-chromium`
unsets `GIT_CACHE_PATH`, fetches one commit of the pinned tag, and syncs dependencies with
`--no-history`.

## The pinned version

`tooling/chromium-version` is the only pin; `tooling/check-repo version` fails a
non-documentation file that hard-codes a Chromium version. Moving it: ADR 0007, and
"Upstream tracking" below.

## Prerequisites (macOS arm64)

`tooling/bootstrap-depot-tools` checks the host, then clones or updates depot_tools from
upstream `main` (observed, not pinned).

- **Full Xcode**, licence accepted, `xcode-select -p` inside the bundle:

  ```bash
  sudo xcodebuild -license accept
  sudo xcode-select --switch /Applications/Xcode.app/Contents/Developer
  ```

- **Python 3 and git** on `PATH` for the bootstrap.
- **RAM.** 16 GB is the practical floor, unchecked; with less, `autoninja -j4` rather than
  swap.
- **No `node_modules` above the checkout** ("Known failure modes").

## Disk

`tooling/sync-chromium` refuses below 150 GB free on `$CHROMIUM_ROOT`'s volume;
`STEDDING_SYNC_MIN_FREE_GB` lowers that, never under 100. The working set, measured on the
Mac at `153.0.8010.12` and not since (on the current pin: TBD): 65 GB checkout, 9.3 GB
release build, about 10 GB for `unit_tests`, about 85 GB together.

`tooling/sync-chromium --point-release`, for the checkout's own milestone (`tooling/update-pin
--apply` passes it), needs 25 GB (`STEDDING_SYNC_POINT_RELEASE_MIN_FREE_GB`, never under 20;
trap 45); a missing checkout or another milestone is a full sync at 150 GB (trap 44).
`tooling/build-chromium` wants 60 GB (`STEDDING_MIN_FREE_GB`, never under 20). Windows has
the same 150 GB sync floor for a shallow tree of about 26 GB of source; milestone moves and
build memory there: [HANDOFF.md](../HANDOFF.md) (traps 53 and 54).

| Check | Where |
|---|---|
| Full Xcode, accepted licence, `git`, `python3`, arm64 macOS | `tooling/bootstrap-depot-tools` |
| Free disk at the sync floor, no ancestor `node_modules` | `tooling/sync-chromium` |
| Tree is the pin or a descendant of it, no ancestor `node_modules`, free disk at the build floor | `tooling/build-chromium` |

## The build, end to end

Run these from the root of this repository.

```bash
# Install depot_tools and check the host toolchain. Idempotent.
tooling/bootstrap-depot-tools

# Check out Chromium at the pin and resolve its dependencies.
# Safe to re-run; an existing tree is moved to the pin.
tooling/sync-chromium

# Series first, then branding. Branding dirties tracked files on purpose,
# and apply-patches refuses a dirty tree. Branding must be in place before gn gen.
tooling/apply-patches
tooling/apply-branding

# The name is a file in tooling/args/. release is the default.
tooling/build-chromium release

# Launch, a page, WebGL, a royalty-free video frame, and H.264 with AAC.
tooling/verify-build --app ~/chromium/src/out/release/Stedding.app

open ~/chromium/src/out/release/Stedding.app
```

`tooling/build-chromium` copies `tooling/args/<config>.gn` to the output directory as
`args.gn`, and refuses a stray branch, a different pin, or mixed-in upstream commits.

Windows: Visual Studio's toolchain (`DEPOT_TOOLS_WIN_TOOLCHAIN=0`) and the Windows SDK,
through `tooling\win\build.ps1` (one chunk) or `tooling\win\build-until-done.ps1` (the
whole build) ([HANDOFF.md](../HANDOFF.md#the-windows-build)). Linux (ADR 0039): WSL2 on the
Windows PC, a shallow checkout, the bash tooling, ending in
`tooling/build-chromium linux-release` and `tooling/linux/package.sh`
([HANDOFF.md](../HANDOFF.md#the-linux-build); which machine builds what:
[PLATFORMS.md](../PLATFORMS.md)).

## Why the Mac sync goes through the git cache

A direct clone of `chromium/src`, with its hundred thousand or so tags, stalls ("Known
failure modes"). The Mac's `tooling/sync-chromium` fills depot_tools' git cache from a
bundle on Google Storage over HTTP and clones from it; `gclient` uses it for dependencies,
and it survives a pin move. It fetches only its tag
(`--no-fetch-tags --ref refs/tags/<pin>`); `tooling/sync-chromium --all-tags` fetches every
tag, and is refused on Windows, which has no cache.

## Build configurations

Every file in `tooling/args/` sets `disable_fieldtrial_testing_config` (privacy Q10) and
gives the reason for each arg. A released image is built with its platform's configuration
in `tooling/shipping-config`, and records it ([ADR 0044](../decisions/0044-the-configuration-that-ships.md)):
`release`, `win-release`, `win-arm64-release`, `linux-release` and `linux-arm64-release`.

| Config | Purpose | Notes |
|---|---|---|
| `release` | Day-to-day work on the Mac, and the published Mac images ([ADR 0044](../decisions/0044-the-configuration-that-ships.md)) | Optimised, no symbols, a single binary, no PGO or LTO. No performance numbers are quoted from it. |
| `debug` | Debugging on the Mac | A component build. |
| `official` | Performance baselines on the Mac | `is_official_build`: upstream's PGO profile for the pin, ThinLTO. Not shipped: each platform ships the configuration `tooling/shipping-config` names ([ADR 0044](../decisions/0044-the-configuration-that-ships.md)). |
| `vanilla` | The vanilla half of a performance comparison | `official`'s args at the bare pin, branding reverted ([perf/README.md](../perf/README.md)). |
| `win-release` | The Windows build and its installer | The Mac's `release` on Windows ([ADR 0018](../decisions/0018-windows-installer.md)). |
| `win-asan` | AddressSanitizer on Windows | `is_asan`, line-table symbols, for the lifetime tests the file names. Test targets only. The Mac has no ASan configuration. |
| `win-checks` | Dangling-pointer detector and DCHECKs on Windows | `dcheck_always_on` and BackupRefPtr; run with `--enable-features=PartitionAllocBackupRefPtr,PartitionAllocDanglingPtr`. Test targets only. |
| `mac-checks` | The same checks on the Mac | The Mac's own paths, which `win-checks` never compiles; no line tables, so it fits beside `out/release`. `STEDDING_TEST_OUT=mac-checks tooling/dev test` adds the run-time flag. Test targets only. |
| `win-debug` | A Windows debug build | Component build, test targets only; this project's largest output. |
| `win-arm64-release` | The Windows ARM64 build, cross-compiled on the x64 PC | `win-release` for arm64 ([ADR 0041](../decisions/0041-arm64-joins-the-main-line.md)); needs Visual Studio's ARM64 build tools. |
| `linux-release` | The Linux build and its packages, in WSL2 on the PC | The Mac's `release` on Linux x64, for the `.deb` and `.rpm` ([ADR 0039](../decisions/0039-linux-ships.md)). |
| `linux-arm64-release` | The Linux ARM64 build, cross-compiled in WSL on the PC | `linux-release` for arm64, after Chromium's arm64 sysroot is installed; `tooling/linux/package.sh --arm64` packages it ([ADR 0041](../decisions/0041-arm64-joins-the-main-line.md)). |

`win-asan`, `win-checks`, `mac-checks` and `win-debug` are throwaway: build the test
targets, run them, delete the output.

Without DCHECKs (`release`, `win-release` and the rest), a soft check
(`CHECK(..., base::NotFatalUntil::M<n>)`, `DUMP_WILL_BE_CHECK`, `DUMP_WILL_BE_NOTREACHED`)
logs and dumps without crashing, as in an official build; the checks configurations stop.
Past its milestone it is fatal everywhere (patch 0069,
[ADR 0024](../decisions/0024-soft-checks-report-in-releases.md)).

## Known failure modes

Failures the scripts still guard or a build will hit again; the longer record is the traps
in [HANDOFF.md](../HANDOFF.md).

- **A `node_modules` above the checkout breaks the TypeScript build:** its `@types` leak in,
  and the error names them (`undici-types`, `@types/node`), not the directory.
  `tooling/lib.sh` checks every ancestor.
- **A direct `git clone` of `chromium/src` stalls** in the ref advertisement, plain, shallow
  or partial; hence the Mac's git cache.
- **The first `gclient` run is silent for minutes,** fetching `cipd` and `vpython`. It
  finishes.
- **Moving a checkout breaks it quietly:** the cache's absolute path is in each
  dependency's `.git/objects/info/alternates` and `.git/config`, git says
  `unable to normalize alternate object path`, and version stamping can go wrong without
  the build stopping. `tooling/repair-checkout` rewrites the paths; `--check` only reports.
- **`mapfile: command not found`:** macOS's bash, which `#!/usr/bin/env bash` finds, is
  3.2. `tooling/check-repo shell` rejects bash-4-only constructs.
- **`gn gen` of an official build fails for a missing PGO profile:** `gclient runhooks`
  fetches profiles only if `.gclient` asks for `checkout_pgo_profiles`, which
  `tooling/sync-chromium` sets on the Mac; Windows configurations are not official builds.
- **Editing a long-running script corrupts the running shell,** which reads by byte offset.
  `build-chromium` and `sync-chromium` wrap the body in `main()` called on the last line, as
  any hours-long script should.
- **An unsigned Mac build can hang on its first Keychain access:** OSCrypt's cookie
  encryption raises a prompt that a headless run waits on. `--use-mock-keychain` is for
  unattended tests only (cookies then unencrypted at rest); signed releases get no prompt.
- **`gn` says a build argument "has no effect":** upstream removed it; delete it.
