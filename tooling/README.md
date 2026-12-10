# tooling/

Scripts that build, test, capture and release Stedding. Anything a contributor is told to do is a script here, so the procedure in [AGENTS.md](../AGENTS.md) and the command that runs it stay the same thing. The Chromium pin is [chromium-version](chromium-version), and only there ([ADR 0007](../docs/decisions/0007-chromium-version-pin.md)).

Shell scripts run on macOS arm64 and, unless marked **(macOS)**, in Git for Windows' bash on x86_64; `win/` is PowerShell. Real input (`drive`, `acceptance/`, `win/drive.ps1`) runs only with the operator's yes, and publishing (`publish-release`, `publish-side`, `linux/publish.sh`) only with the operator's word in chat for that release ([AGENTS.md](../AGENTS.md), red lines). `drive` checks every step before launching anything; it and `capture-state` refuse to start beside another app with the same bundle id, and start the browser in the background. The Linux build (x86_64, in WSL2 on the PC) runs `bootstrap-depot-tools`, `sync-chromium`, `apply-patches`, `apply-branding`, `build-chromium`, `update-patches`, `fold-fix`, `fold-all` and `dev test`; `linux/` holds its packaging ([docs/HANDOFF.md](../docs/HANDOFF.md), "The Linux build"; [docs/PLATFORMS.md](../docs/PLATFORMS.md)).

## The files

| File | What it does |
|---|---|
| `dev` | **Start here.** `build`, `test`, `capture`, `patch`, `check`, `status`, `features`: the loop of [docs/AGENT-LOOP.md](../docs/AGENT-LOOP.md), owning the feature filters for `unit_tests` and `components_unittests`. `build` is macOS and Linux (Windows: `win/build.ps1`, then `test --no-build`). `test` takes `<feature>`, `unit`, `browser`, `all` or `rebase` (Chromium's wider tab suites after a pin move); a filter part matching nothing runs nothing, `--list` only lists, nothing retries. With no filter, `test browser` runs `STEDDING_BROWSER_JOBS` at a time (4 Mac, 2 Windows), then `SERIAL_BROWSER_TESTS` singly ([docs/HANDOFF.md](../docs/HANDOFF.md) trap 88; on the Mac also `WindowButtonsTest`'s three full-screen cases), then each failure alone `STEDDING_RERUN_ALONE` times (2; 0 skips), saying which fail alone; all stay failures. A command-line filter runs one at a time. `STEDDING_TEST_OUT` picks another output (`win-checks`, `mac-checks`, `win-asan`): with `checks` in the name the dangling-pointer detector is on, with `asan` an unset `ASAN_OPTIONS` is set. |
| `assert-capture` | Checks a capture against a probe spec (DIP points, expected colour or luminance), optionally a golden PNG; `--record` fills RGB probes from an inspected capture. `tooling/dev capture --assert <spec>` runs the spec's `capture` command first, as `probes/window.json` expects. |
| `probes/` | `window.json`, the reference window; `ntp.json`, a fresh new tab page ([docs/features/new-tab.md](../docs/features/new-tab.md)); `settings.json`, Settings, Stedding; `geometry.json`, for `check-geometry`. Probes with `w` and `h` check a box, for text and icons. |
| `drive` | **(macOS)** Synthetic clicks, drags and keys from a steps file (`drive-window.py`), with captures: `shot` the window, `screen` its display (in macOS full screen the address row is only there). Input goes only to the launched pid while frontmost, a click only where its window is on top (macOS 27's "Cursor" window aside); any exit, Ctrl-C or kill quits, then kills, that pid so session files flush. Moves the real pointer: only when nobody is at the machine. |
| `capture-state` | **(macOS)** Captures a browser state with no input: a fresh profile set by `--features`, `--stedding-welcome=<step>` or `--seed collapsed`, or a page Chromium will not open from its command line (`--page chrome://settings/stedding`, via `devtools-page`). Takes every window of the pid by id, quits it, checks the log for an abort, and fails if the browser comes to the front. Safe while someone works ([docs/HANDOFF.md](../docs/HANDOFF.md) trap 29). |
| `capture-ui` | **(macOS)** `capture-state` under its old name, for `tooling/dev capture`. Defaults: `ui-capture.png` in the repo root with no `--out`; example.com with no `--url`, `--page` or URL. |
| `capture-windows` | **(macOS)** A pid's on-screen windows by id, largest first (a dialog such as the welcome flow second), for `capture-state`; `--largest PID OUT.png` only the largest, even off screen (`drive`'s `shot`). With none on this Space, the first form takes the largest from another (trap 132). |
| `record-window` | **(macOS)** One window of a pid as video, by ScreenCaptureKit's single-window filter (`record-window.swift`, built on first use into a cache outside the repository): `record-window PID OUT.mov MAX_SECONDS`, SIGINT stops it early. The README demo's recorder when `swiftc` exists (trap 133). |
| `devtools-page` | Opens a page through the DevTools endpoint (`/json/new`) of a browser launched with `--remote-debugging-port=0`, with no input or focus change, failing unless the tab reports that address and a title; `--close-new-tab` closes the launch's new tab page. For `capture-state --page`. |
| `readme/` | **(macOS)** The README's pictures and animation: `capture-stills.sh` (no input), `record-demo.sh` ([docs/images/readme/STORYBOARD.md](../docs/images/readme/STORYBOARD.md), real input), `make-animation.sh` (the current animation: the site's tour as animated WebP), `promote-readme.py` (`README.md` from `docs/readme-draft.md`, refusing a `confirm-when-built` marker, a missing linked file, or an animation over 8 MB). [Its own README](readme/README.md) has the order of work. |
| `acceptance/` | The scripts of [docs/features/acceptance.md](../docs/features/acceptance.md), real input on a real build. `mac/run-mac.sh` **(macOS)** (`layout`, `tst6`, `tst7`, `tst9` or `all`; an app path instead of `out/release`) seeds three Spaces (`seed-profile.py`), files `pages/` into the fixture, renders `templates/` for `drive`, and keeps each run's captures and logs. `win/s173-live.ps1` (`-Part layout`, `tst6`, `tst7`, `tst9` or `all`; `-Exe` for an installed copy) does the same through `win/drive.ps1`, UI Automation and DevTools. |
| `drive-window.py` | **(macOS)** `drive`'s step runner; `--check <steps>` posts nothing. It always releases what it pressed. Each `hover` re-checks the window (about 0.2 s a step); `move X1 Y1 X2 Y2 SECONDS` glides on time, its ends checked once. |
| `window_by_pid.py` | **(macOS)** A launched pid's (or its children's) windows, and `--quit <pid>` to quit that browser cleanly, so no tool touches another Stedding. |
| `window-count` | **(macOS)** WindowServer's window count for the session, opening no window (`window-count.swift`; `--owners [N]` lists owners). `tooling/dev` starts no browser leg over `STEDDING_MAX_WINDOWS` (12,000): at about 17,900 WindowServer restarts and logs the person out ([docs/HANDOFF.md](../docs/HANDOFF.md) trap 147). |
| `leftovers` | **(macOS)** What jobs left (processes from the output directory, local servers, mounted Stedding images, siso's logs, tooling temporary files) and the window count; `--clean` ends and deletes them unless a build or tooling command runs. Run it after every job (trap 147). |
| `status` | Prints what the repo and checkout contain (pin, patch count, tests per feature, backlog), for docs to quote; `tooling/dev status` runs it. |
| `chromium-version` | The pinned upstream Chromium version, the single source of truth ([ADR 0007](../docs/decisions/0007-chromium-version-pin.md)). |
| `lib.sh` | Shared paths, logging and preflight checks. Sourced, never executed. |
| `bootstrap-depot-tools` | **(macOS, Linux)** Checks the host toolchain (Xcode on the Mac), then installs or updates `depot_tools`. |
| `sync-chromium` | The Chromium tree at the pin, outside this repository: 150 GB free for a full sync (`STEDDING_SYNC_MIN_FREE_GB`, never under 100; [docs/HANDOFF.md](../docs/HANDOFF.md) trap 44), 25 GB for `--point-release` on the pin's milestone (`STEDDING_SYNC_POINT_RELEASE_MIN_FREE_GB`, at least 20). Refuses, moving nothing, a checkout whose tracked files hold changes other than the branding and `chrome/VERSION`: its forced checkout would discard them. |
| `build-chromium` | **(macOS, Linux)** `gn gen` and `autoninja` for a named configuration (`linux-release` on Linux), in a default budget of 15 minutes (`--budget 0`: none). Runs `fetch-sparkle` first on the Mac; stops without Xcode's Metal toolchain (`STEDDING_METAL_TOOLCHAIN_DIR` names another; [docs/HANDOFF.md](../docs/HANDOFF.md) trap 149). |
| `fetch-sparkle` | **(macOS)** Sparkle 2.10.1's framework, no XPC services, into the checkout's `third_party/stedding_sparkle/`, from the release archive checked against the script's pinned digest; the archive and tools (`sign_update`, `generate_keys`) are cached in `~/Library/Caches/Stedding` (`STEDDING_CACHE_DIR`); `--tools` prints their directory. |
| `apply-branding` | Copies `../branding/` over the checkout and runs `brand/product_name.py`. Not a patch. |
| `apply-patches` | Replays the series onto the pin as commits on `stedding-work`. `--check`, touching nothing and needing only git, says whether it applies and which patches need a three-way merge; [`.github/workflows/series.yml`](../.github/workflows/series.yml) runs it. |
| `update-patches` | Turns those commits back into `../patches/`. |
| `fold-fix` | Folds working-tree fixes into an earlier series commit with git plumbing, no checkout, so siso rebuilds only the fixed files ([docs/HANDOFF.md](../docs/HANDOFF.md) trap 44); a file the tip lacks joins that commit and every later one. A conflict stops it before anything moves; the branch moves only to the old tip plus the fix. Then `update-patches` and `check-repo`. |
| `fold-all` | `fold-fix` for many files and patches at once, from a groups file of each patch's files; `--messages DIR` replaces messages (`NNNN.txt`); `--propose` drafts groups by the newest patch touching each file, but a fix belongs in the patch owning the code it uses, never an earlier one (trap 151); `--dry-run` moves nothing. A file conflicting above its patch moves to its newest patch, with a note. |
| `pc-round` | **(macOS)** A Windows PC test round from the Mac's uncommitted Chromium changes: copies the differing files (aligning the PC's series first; `--only` for some paths), builds the test binaries there, runs the new tests `--repeat` times (serial ones alone) and `--suites` once, prints failures. The PC's paths: `.stedding-local`. |
| `repair-checkout` | Rewrites git cache paths after a checkout moves, leaving sources alone; `--check` changes nothing. |
| `update-pin` | Alone, reports whether a newer stable exists and changes nothing. `--apply` moves the pin, syncs and checks the series; `--to <version>` names the version. Versions compare by number: a stable older than the pin (the pin ahead, [ADR 0007](../docs/decisions/0007-chromium-version-pin.md)) is reported and never taken unless `--to` names it. No commit, push or build. |
| `field-trials` | Chrome Stable's field trials (Google's variations seed, which Stedding never receives) where the checkout's code defaults differ: feature, Chrome's share on the Mac and Windows (100% is every client), Stedding's default per platform, study, limits, the default's `file:line`; decoded with the checkout's `components/variations/proto`. `--save DIR` keeps the seeds; `--seed` reads them offline. A step of every pin move ([docs/AGENT-LOOP.md](../docs/AGENT-LOOP.md); `S-240`). |
| `check-disclosure` | Checks a pull request against [CONTRIBUTING.md](../CONTRIBUTING.md), "AI tools": the AI assistance section answered, the commits agreeing (`Assisted-by:` on each when a tool helped, no tool as co-author). [`.github/workflows/disclosure.yml`](../.github/workflows/disclosure.yml) runs the base branch's copy; `--self-test` checks its verdicts. |
| `check-pin` | Reports the pin `current`, `behind` or `ahead` of stable on Mac, Windows and Linux; `--self-test` uses offline fixtures. [`.github/workflows/upstream.yml`](../.github/workflows/upstream.yml) calls it; [`.github/workflows/checks.yml`](../.github/workflows/checks.yml) runs `--self-test`. |
| `sign-release` | **(macOS)** Signs and notarises a built app with Chromium's signing pipeline. `--check` lists what is missing (identity, notary arguments, provisioning profile, packaging directory, the app). |
| `publish-release` | A main release ([ADR 0031](../docs/decisions/0031-main-and-side-releases.md)) from `dist/`: tag `v<VERSION>`, notes `docs/release-notes/<tag>.md`, marked latest; the second platform adds its image. Windows adds its ARM64 installer beside the x64 one when `dist/` has it. Refuses `--prerelease`, a draft or pre-release tag, and a tag stedding.dev's after-update page (`src/data/whats-new.mjs` there) does not show yet. Then starts the site's rebuild and, for a Mac image, the Homebrew cask bump, and deletes from `dist/` every earlier release's image a GitHub release carries (one no release carries stays). Feeds are separate; `--check` changes nothing. |
| `publish-side` | A side release ([ADR 0031](../docs/decisions/0031-main-and-side-releases.md)), such as a Linux, ARM or test build: `publish-side <kind> <version> --notes <file> <file>...`, a never-latest pre-release tagged `side-<kind>-<version>`, files `Stedding-side-<kind>-...` with `.sha256`. Never touches a feed, the site, the cask, the README or `docs/release-notes/`; refuses a main tag or file name and an existing tag, and reads GitHub's latest release back afterwards. `--check` changes nothing. |
| `publish-appcast` | **(macOS)** Offers the release to installed copies ([ADR 0022](../docs/decisions/0022-sparkle-updates-the-mac.md)): checks `dist/`'s image is the release's and its app carries the updater, signs it with Sparkle's `sign_update`, writes `updates/appcast.xml` via `appcast.py`, signs, verifies and commits the feed; `--push` pushes to `main`, `--check` changes nothing. Only after the release was tried the way a user gets it ([docs/HANDOFF.md](../docs/HANDOFF.md) trap 47). |
| `win/publish-appcast.ps1` | The Windows feed ([ADR 0023](../docs/decisions/0023-updates-on-windows-and-linux.md), [ADR 0026](../docs/decisions/0026-a-windows-update-key.md)), after `publish-release` and once the release was tried the way a user gets it (trap 47): signs the installer, writes `updates/appcast-windows.xml`, signs and commits the feed; `-Arch arm64` writes the ARM64 installer's item. `-Check` changes nothing; `-Push` pushes the commit to `main`; `-Feed` and `-Url` write a local feed for `win/update-n1.ps1` instead. |
| `appcast.py` | Writes and reads both feeds, `updates/appcast.xml` and `updates/appcast-windows.xml`: newest first, five kept (on Windows five of each architecture, x64 and ARM64, ADR 0041). `selftest` checks it. |
| `win/update-key.ps1` | The Ed25519 key that signs Windows updates ([ADR 0026](../docs/decisions/0026-a-windows-update-key.md)), kept outside this repository: `-Create`, `-PublicKey`, `-Sign`, `-Verify`, `-Backup`. |
| `package-dmg` | **(macOS)** A built app as an installable `.dmg`; with a notarized app, `STEDDING_SIGN_IDENTITY` and `STEDDING_NOTARY_ARGS`, it also signs, notarizes and staples the image. |
| `brand/` | `generate.py` regenerates the mark's assets from `mark.py`, its one geometry file; `win_icons.py` the Windows icons; `favicon.py` the default-favicon PNGs from `branding/favicon/world-www.svg`; `product_name.py` rewrites the product name in Chromium's string tables (for `apply-branding`). |
| `verify/` | The probe page and media clips `verify-build` serves to the built app. |
| `shellcheck-version` | The shellcheck version `check-shell` and CI pin. |
| `check-repo` | Repository hygiene, as CI runs it: no bash 4 syntax, links, ADRs, the series, the pin, trap numbers, LF endings, no tracked ignored files or machine paths; every test a built or partial spec row names exists in the series or is a Chromium test the check allows by name (unless that column starts with `none`), and every series test a spec row or BACKLOG cites runs in a `dev` sweep; added sources in a GN list; `args/` shared settings; no phrase listed as no longer true; `tests/run`. No argument runs every check; a name runs one. |
| `check-shell` | shellcheck at the pinned version over every script here, plus `bash -n`; CI calls this exact script. |
| `tests/` | Tests of the release and checkout scripts: each runs a real script on a scratch repository with stubs for `gh`, `gclient`, `curl` and the rest, and fails on something the script was found doing. `tests/run` runs them all, one line each (`tests/run c04` one); the `.ps1` ones run on the PC. `tests/lib.sh` says how to run them against an older commit's scripts. |
| `digest-sanitizer` | A test run's output in a few lines: crashed, failed and timed-out tests; each distinct DCHECK or FATAL once, with this project's first frames; dangling raw_ptrs as freed in / still held in; AddressSanitizer report heads. `tooling/dev` applies it (`STEDDING_TEST_LOG` keeps the raw log). Read findings through it (trap 60). |
| `win/build.ps1` | One Windows build chunk: `gn gen` with `args/<config>.gn`, `autoninja`, a progress line a minute (steps, compilers, commit charge), a budget; `-Jobs` caps steps. Exit 0 built, 1 failed, 2 budget stop, 3 stuck. |
| `linux/package.sh` | **(Linux)** From `out/linux-release`, through Chromium's installer targets: the `.deb` and `.rpm` (`stedding-stable`, xz-compressed), a tarball of the `.deb`'s files (`stedding-<version>-linux-x86_64.tar.xz`, ADR 0040) and an AppImage (`stedding-<version>-x86_64.AppImage` with `.zsync`; `linux/AppRun` refuses to start where Chromium's sandbox cannot run), into `dist/linux/` with a `SHA256SUMS`. `--no-build` packages what is built; `--tarball <deb>` or `--appimage <deb>` makes one. The AppImage needs AppImage's tools in `~/appimage-tools` and `zsyncmake` ([ADR 0039](../docs/decisions/0039-linux-ships.md)). `--arm64` makes the same set for ARM64 ([ADR 0041](../docs/decisions/0041-arm64-joins-the-main-line.md)) from `out/linux-arm64-release` (`tooling/args/linux-arm64-release.gn`): an arm64 `.deb`, an aarch64 `.rpm`, `stedding-<version>-linux-arm64.tar.xz` and `stedding-<version>-aarch64.AppImage` (with `runtime-aarch64` beside the x86_64 tools), into the same folder; `SHA256SUMS` lists both architectures. |
| `linux/repo.sh` | **(Linux)** Signs each `.rpm`, tarball and AppImage (`.asc`), makes the flat apt repository (`dist/linux/apt/`, both architectures' `.deb`s, signed `InRelease` and `Release.gpg`) and dnf's `updates/rpm/x86_64/repodata` and `updates/rpm/aarch64/repodata` (signed `repomd.xml`, packages through `xml:base` on the version's release), and writes `updates/linux/stedding.asc`. A release without the ARM64 set is indexed for x86_64 alone. `--index-from <version>` (ADR 0042's pause) makes the indexes alone from that release's packages, both architectures' when it has both. |
| `linux/flatpak.sh` | **(Linux)** `build`: the Flatpak `dev.stedding.Stedding` from the release's tarball (manifest, launcher, desktop entry and metadata in `linux/flatpak/`), on Flathub's freedesktop runtime and Chromium BaseApp (25.08), into the OSTree repository `~/stedding-flatpak/repo` on the branch `stable`, signed with the packages' key, the last three versions kept, plus `stedding.flatpakref` and `stedding.flatpakrepo`. `build --arch aarch64` adds the ARM64 build from the arm64 tarball to the same repository, through qemu-user (`qemu-user-static`, and the aarch64 runtime, Sdk and BaseApp). `publish <dir>` (where rclone reaches the R2 bucket, `STEDDING_FLATPAK_REMOTE`): objects first, then refs and summary, then what was pruned; served at `https://flatpak.stedding.dev` (ADR 0040). |
| `linux/publish.sh` | Where `gh` is signed in: checks the apt repository's, tarballs' and AppImages' signatures, adds the `.deb`, `.rpm`, tarball and AppImage with their `.asc` (and the AppImage's `.zsync`), for x86_64 and, when the release has them, ARM64, and `stedding-linux-SHA256SUMS` to the `v<VERSION>` release, and replaces the rolling `linux-apt` release's repository files, both `.deb`s among them. `--check` changes nothing; `--index-only` puts up the apt repository alone. |
| `linux/signing-key.sh` | **(Linux)** The Linux packages' OpenPGP key on the release PC: `create` (once), `fingerprint`, `public`, `key-include` (Chromium's `key.include`), `backup <dir>`, `gpg <args>` with the key's home and its DPAPI-protected passphrase. `with-agent <command>` runs a tool that signs through gpg-agent (Flatpak, OSTree) with a private copy of the key's home whose agent holds the passphrase. |
| `linux/vm-image.sh`, `linux/vm-user-data.yaml` | **(Linux)** The test VM's disk (Ubuntu 24.04's cloud image, checked against Ubuntu's SHA256SUMS, converted for Hyper-V) and cloud-init seed (installs GNOME, signs in by itself). |
| `win/linux-vm.ps1` | Makes and starts the Hyper-V VM from that disk and seed (generation 2, Default Switch, 1920×1080). |
| `win/build-until-done.ps1` | The whole build, detached: `build.ps1` chunks, status in `out\<config>\supervisor.log` ending `SUPERVISOR_EXIT=<n>`; exit 4 when the same steps are killed at three stops in a row. Wait for that line; never poll a clock (traps 9, 54, 57). |
| `win/drive.ps1` | Real use of the window: pointer, keyboard, a screenshot around it, rows and buttons by UI Automation, the page by DevTools. Input only into that window, and only while nobody else is using the keyboard or pointer (trap 27). |
| `win/capture.ps1`, `win/cdp.ps1`, `win/uia-dump.ps1`, `win/hit-test.ps1` | Looking without the pointer or the foreground, when real input is not allowed (trap 36): `capture.ps1` renders the window with `PrintWindow` and can post it a click; `cdp.ps1` runs page JavaScript over DevTools; `uia-dump.ps1` lists accessible views and bounds (trap 37); `hit-test.ps1` reports what the frame answers at each row. |
| `win/leftovers.ps1` | `leftovers` on the PC: processes from the output directory, siso and ninja, local servers, siso's logs, tooling temporary folders, one-time scheduled tasks that ran a script from `%TEMP%`. `-Clean` ends and deletes them unless a build or tooling script runs (trap 147). |
| `win/park-cursor.ps1` | Before each Windows browser leg (from `tooling/dev`), moves the real cursor to the primary screen's bottom-right corner only if the mouse and keyboard have been idle ten seconds, so it cannot expand a sidebar on hover (trap 78). |
| `park-cursor` | **(macOS)** The same on the Mac: the main screen's right edge, halfway down (a corner may be a hot corner). |
| `win/test-installer.ps1` | The installer against a real install, one step per call (`status`, `backup`, `upgrade`, `uninstall-keep`, `install`), logged in `dist\installer-test\`. Deletes no profile, removes nothing unbacked. Run as the user's scheduled task, not from an MSIX-packaged app's shell (trap 40). |
| `win/update-n1.ps1` | The Windows updater's n-1 check: an installed copy pointed at a local feed (`-Feed`) installs the next build and the pill restarts into it. Run in the user's own session (trap 40). |
| `win/package-installer.ps1` | The release image in `dist/` from a built `mini_installer` ([ADR 0018](../docs/decisions/0018-windows-installer.md)); `-Arch arm64` the ARM64 one from `win-arm64-release` ([ADR 0041](../docs/decisions/0041-arm64-joins-the-main-line.md)). |
| `win/package-side-zip.ps1` | A Windows side release zip (ADR 0031) from a built `mini_installer`'s `chrome.7z`: the files, a `setup.cmd` granting Chromium's sandbox an installer's read access, a `README.txt`; checks the version and `chrome.exe`'s processor. For the ARM64 test build (S-404), published by `tooling/publish-side`. |
| `test-copy` | **(macOS)** The one test copy, beside an installed Stedding: `make` clones `out/release/Stedding.app` to `$TMPDIR/stedding-test-copy` with its own bundle id, ad hoc signed; `launch` opens it with `--use-mock-keychain` and the network-time flags (trap 85), printing its pid; `quit`. |
| `win/release-gate.sh` | The Windows release gate, one detached job in Git for Windows' bash: every build, the shipping suites, the installer, `win/installer-gate.ps1`, the acceptance parts (`--no-drive` skips), the DCHECK and ASan suites. `release-gate.sh <version> <previous>`; log `%TEMP%\stedding-gate\gate-<version>.log`, ending `GATE_DONE`. |
| `win/installer-gate.ps1` | A release's installer as users meet it: the previous release self-updated with pins in two windows (`win/update-n1.ps1`), then upgrade, uninstall and install. Refuses while the installed Stedding runs. |
| `win/run-in-session.ps1` | Runs a bash script in the signed-in user's session as a one-off scheduled task that deletes itself (trap 40: SSH lands in session 0). |
| `win/quiet-desktop.ps1` | Minimises File Explorer and Task Manager before driven checks so they cannot hold the foreground. Closes nothing. |
| `check-geometry` | Re-measures the card's gutters and corner radius in the captures `probes/geometry.json` names. Needs Pillow; runs anywhere; `--report` prints the measurements. Not a CI check. |
| `verify-build` | **(macOS)** Checks that a built browser launches, renders a page, draws WebGL 1 and 2, and decodes video, H.264 and AAC included; it also opens full screen for about ten seconds (`--no-fullscreen` skips that). |
| `measure/` | **(macOS)** Performance harness: ten live sites (`sites.txt`) and ten local pages (`sites-local.txt`) for the quality bar's budgets ([docs/ROADMAP.md](../docs/ROADMAP.md#the-quality-bar), [docs/perf/README.md](../docs/perf/README.md)). |
| `args/` | `gn` argument files, one per build configuration, with the reasoning per flag. |

## Normal use

On the Mac:

```bash
tooling/bootstrap-depot-tools     # once per machine
tooling/sync-chromium             # once per pin change
tooling/apply-patches             # the patch series
tooling/apply-branding            # name and icon
tooling/build-chromium release --budget 0   # 0 = no time limit; the default stops at 15 min
tooling/verify-build --app "$CHROMIUM_SRC/out/release/Stedding.app"
tooling/package-dmg release
```

On Windows: the same sync, patches and branding in Git for Windows' bash, with `depot_tools` already at `DEPOT_TOOLS_DIR` (`bootstrap-depot-tools` does not run there); then `win/build-until-done.ps1` (wait for `SUPERVISOR_EXIT=`) and `win/package-installer.ps1`, which read `STEDDING_CHROMIUM_SRC`.

## Following upstream

```bash
tooling/update-pin                # is there a newer stable? changes nothing
tooling/update-pin --apply        # take it, sync, check the series still applies
tooling/field-trials --save DIR   # Chrome Stable's field trials against the new pin's code defaults
```

[`.github/workflows/upstream.yml`](../.github/workflows/upstream.yml) runs `tooling/check-pin` daily, keeping one tracking issue open while the pin is not `current` (`behind` or `ahead`); it fails only when it cannot answer. A point release that keeps needing a manual merge means patches in the wrong layer ([docs/ARCHITECTURE.md](../docs/ARCHITECTURE.md)). Prerequisites and disk floors: [docs/ARCHITECTURE.md](../docs/ARCHITECTURE.md#build-system) (no wall-clock build times are recorded) and [Known failure modes](../docs/ARCHITECTURE.md#known-failure-modes).

## Branding

Asset replacement, not patching: grit hardcodes the `chromium/` theme path, so our files overwrite it ([docs/ARCHITECTURE.md](../docs/ARCHITECTURE.md#branding)), after `apply-patches`, which needs a clean tree, and before `gn gen`. The checkout stays dirty on purpose, so `git status` shows the changes.

```bash
tooling/apply-branding --check     # what would change; touches nothing
tooling/apply-branding             # copy branding/ into the checkout
tooling/apply-branding --revert    # restore Chromium's originals
```

## Patch workflow

Commits are the working form; `../patches/` is the serialised one.

```bash
tooling/apply-patches             # series -> commits on stedding-work
# ... edit, commit, reorder, rebase ...
tooling/update-patches            # commits -> series
tooling/check-repo patches        # verify the result
```

`update-patches` refuses to export a commit without `Why:` and `Removable when:`: a patch nobody can justify or delete is how a minimal patch set stops being minimal.

## Paths

All overridable by environment variable; the defaults suit a fresh machine. The Chromium tree is never committed here.

| Variable | Default | What |
|---|---|---|
| `STEDDING_ROOT` | the repository root | This repository |
| `DEPOT_TOOLS_DIR` | `~/depot_tools` | Chromium's `depot_tools` |
| `CHROMIUM_ROOT` | `~/chromium`, or where the first sync recorded it in `.stedding-local` (local state, never committed) | `gclient` checkout root |
| `CHROMIUM_SRC` | `$CHROMIUM_ROOT/src` | Chromium source tree, for the shell scripts |
| `GIT_CACHE_PATH` | `$CHROMIUM_ROOT-git-cache` | depot_tools git cache, beside the checkout (trap 146); none in the Windows sync |
| `STEDDING_CHROMIUM_SRC` | none; the PowerShell scripts require it | The checkout's `src` for `win/` |
