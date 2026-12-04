# tooling/

Scripts that build, test, capture and release Stedding. Anything a contributor is told to do is a script here, so the procedure in [AGENTS.md](../AGENTS.md) and the command that runs it stay the same thing.

The Chromium pin is [chromium-version](chromium-version), and only there ([ADR 0007](../docs/decisions/0007-chromium-version-pin.md)). Scripts that need the pin read that file.

Shell scripts run on macOS arm64; those not marked **(macOS)** also run in Git for Windows' bash on x86_64. `win/` is PowerShell. The Linux build (x86_64, in WSL2 on the PC) runs `bootstrap-depot-tools`, `sync-chromium`, `apply-patches`, `apply-branding`, `build-chromium`, `update-patches`, `fold-fix`, `fold-all` and `dev test`, and `linux/` holds its packaging ([docs/HANDOFF.md](../docs/HANDOFF.md), "The Linux build"; [docs/PLATFORMS.md](../docs/PLATFORMS.md)).

## The files

| File | What it does |
|---|---|
| `dev` | **Start here.** `build`, `test`, `capture`, `patch`, `check`, `status`, `features`: the loop in [docs/AGENT-LOOP.md](../docs/AGENT-LOOP.md) as one command. `build` is macOS and Linux; on Windows it refuses (the build is `win/build.ps1`) and `test` takes `--no-build`. It owns the feature filters for `unit_tests` and `components_unittests`. `test` takes `<feature>`, `unit`, `browser`, `all` or `rebase` (Chromium's wider tab suites after a pin move). It lists what each part of the filter matches and runs nothing when a part matches nothing; `--list` only lists. There are no retries. With no filter, `test browser` runs two legs: the rest of the suite `STEDDING_BROWSER_JOBS` at a time (4 on the Mac, 2 on Windows), then `SERIAL_BROWSER_TESTS` one at a time ([docs/HANDOFF.md](../docs/HANDOFF.md) trap 88); on the Mac that serial list also includes `WindowButtonsTest`'s three full-screen cases. Then each test that failed runs again alone, `STEDDING_RERUN_ALONE` times (2; 0 skips it), and the run says which fail on their own and which failed only among the others; all of them stay failures. A filter on the command line runs one at a time. `STEDDING_TEST_OUT` names another output directory (`win-checks`, `mac-checks`, `win-asan`): a name containing `checks` turns on the dangling-pointer detector, and one containing `asan` sets `ASAN_OPTIONS`, with the symbolizer path quoted, when that variable is unset. |
| `assert-capture` | Checks a capture against a probe spec (points in DIPs, expected colour or luminance), and optionally a golden PNG. `--record` fills RGB probes from a capture you have inspected. `tooling/dev capture --assert <spec>` runs the spec's `capture` command and checks it. `probes/window.json` is the spec written that way. |
| `probes/` | Probe specs. `window.json` is the reference window: sidebar, content card and its corner, address row, essentials, gutters, the Space chip at the bottom, and no tab-search combo, avatar or new-tab pill. `ntp.json` is a fresh profile's new tab page: theme ground, the hint line, no shortcut tile ([docs/features/new-tab.md](../docs/features/new-tab.md)). `settings.json` is Settings, Stedding. `geometry.json` is what `check-geometry` measures. Probes with `w` and `h` check a box, for text and icons. |
| `drive` | **(macOS)** Drives the built browser with synthetic clicks, drags and keys from a steps file (`drive-window.py`), captures after steps, and quits the launched pid so session files flush. It checks every step before launching anything, refuses to start while another app with the same bundle id runs, and starts the browser in the background. Any exit, Ctrl-C or kill quits that pid, then kills it. Input goes only to that pid while it is frontmost, and a click only where its window is on top; the pointer's own image, which macOS 27 draws as a Window Server window named "Cursor", does not count as a window on top. `shot` captures the window, `screen` the display it is on. In macOS full screen the address row is drawn in windows of its own, so it is in `screen` and not in `shot`. The real pointer moves: run it only when nobody is using the machine. |
| `capture-state` | **(macOS)** Photographs a browser state without input: a fresh profile in the state the feature params and switches describe (`--features`, `--stedding-welcome=<step>`, `--seed collapsed`), or a page Chromium will not open from its command line (`--page chrome://settings/stedding`, through `devtools-page`). Captures every window of the launched pid by id, quits that pid, and checks the log for an abort. Refuses to start while another app with the same bundle id runs, starts the browser in the background, and fails if it becomes the frontmost app. Safe while someone is at the machine ([docs/HANDOFF.md](../docs/HANDOFF.md) trap 29). |
| `capture-ui` | **(macOS)** Runs `capture-state` with the same arguments, so older commands still work. With no `--out` the image is `ui-capture.png` in the repo root; with no `--url`, `--page` or positional URL, the page is example.com. `tooling/dev capture` calls it. |
| `capture-windows` | **(macOS)** Captures every on-screen window a pid owns, by window id, largest first; a dialog such as the welcome flow is the second file. Used by `capture-state`. `--largest PID OUT.png` captures only the largest, on screen or not: `drive`'s `shot` step. With none on the current Space (the operator in a full-screen app), the first form takes the largest from another (trap 132). |
| `record-window` | **(macOS)** Records one window of a pid and nothing else, as video (ScreenCaptureKit's single-window filter, built from `record-window.swift` into a cache outside the repository on first use): `record-window PID OUT.mov MAX_SECONDS`, stopped early by SIGINT. The README demo's default recorder when `swiftc` is available (trap 133). |
| `devtools-page` | Opens a page in a browser tooling launched with `--remote-debugging-port=0`, through its local DevTools endpoint (`/json/new`), with no input and no focus change. `--close-new-tab` closes the launch's new tab page. Fails unless the tab reports the address asked for and a title, so a capture cannot pass for a page it does not show. Used by `capture-state --page`. |
| `readme/` | **(macOS)** The README's pictures and animation, made from a build the same way every time. `capture-stills.sh` takes every still with `capture-state` (no input). `record-demo.sh` drives the storyboard ([docs/images/readme/STORYBOARD.md](../docs/images/readme/STORYBOARD.md)) with real input, records the window with `record-window` by default, and makes the GIF and the MP4 with ffmpeg. `make-animation.sh` makes the README's current animation, the site's tour cut as animated WebP in each look. `promote-readme.py` writes `README.md` from `docs/readme-draft.md` once the draft has no `confirm-when-built` marker, every linked file exists, and the animation is at most 8 MB. [Its own README](readme/README.md) has the order of work. |
| `acceptance/` | The acceptance scripts of [docs/features/acceptance.md](../docs/features/acceptance.md), run with real input on a real build. `mac/run-mac.sh` **(macOS)** (`layout`, `tst6`, `tst7`, `tst9` or `all`) seeds a fresh profile with three Spaces (`seed-profile.py`), files the local pages of `pages/` into the fixture, renders the steps files of `templates/` for `drive`, and keeps each run's captures and logs in a directory of its own; an app path drives an installed copy instead of `out/release`. `win/s173-live.ps1` (`-Part layout`, `tst6`, `tst7`, `tst9` or `all`; `-Exe` for an installed copy) is the same on Windows through `win/drive.ps1`: it finds rows, chips and buttons by UI Automation, and reads what a step did from UI Automation and DevTools. Both move the real pointer and press real keys: only with the operator's yes. |
| `drive-window.py` | **(macOS)** The step runner behind `drive`. `--check <steps>` checks a steps file and posts nothing. A button or modifier it pressed is always released, on an error or an interrupt too. Each `hover` checks the window anew, about 0.2 s a step. `move X1 Y1 X2 Y2 SECONDS` glides the pointer on time; its two ends are checked once, as a drag's are. |
| `window_by_pid.py` | **(macOS)** The windows a launched pid (or its children) owns, and `--quit <pid>` for a clean quit of that one browser. Used by the capture and drive tools so they never touch another Stedding. |
| `window-count` | **(macOS)** WindowServer's window count for the login session, read without opening a window (`window-count.swift`, built into a cache outside the repository; `--owners [N]` lists the owners). `tooling/dev` will not start a browser leg over `STEDDING_MAX_WINDOWS` (12,000): at about 17,900 WindowServer restarts and logs the person out ([docs/HANDOFF.md](../docs/HANDOFF.md) trap 147). |
| `leftovers` | **(macOS)** What builds, tests and releases left: processes running from the output directory, local servers a check started, mounted Stedding images, siso's logs, the tooling's temporary files, and the window count. `--clean` ends and deletes them, and refuses while a build or another tooling command runs. Run it when a job is done (trap 147). |
| `status` | Prints what the repo and checkout actually contain (pin, patch count, tests per feature, backlog). Docs quote this instead of typing numbers. `tooling/dev status` runs it. |
| `chromium-version` | The pinned upstream Chromium version. Single source of truth. Policy: [ADR 0007](../docs/decisions/0007-chromium-version-pin.md). |
| `lib.sh` | Shared paths, logging, and preflight checks. Sourced, never executed. |
| `bootstrap-depot-tools` | **(macOS, Linux)** Verifies the host toolchain (Xcode on the Mac), then installs or updates `depot_tools`. |
| `sync-chromium` | Materialises the Chromium tree at the pin, outside this repository. A full sync refuses under 150 GB free; `STEDDING_SYNC_MIN_FREE_GB` lowers that floor, never under 100 ([docs/HANDOFF.md](../docs/HANDOFF.md) trap 44). `--point-release`, when the checkout is already on the pin's milestone, uses 25 GB (`STEDDING_SYNC_POINT_RELEASE_MIN_FREE_GB`, at least 20). |
| `build-chromium` | **(macOS, Linux)** `gn gen` and `autoninja` for a named configuration (`linux-release` on Linux), with a default budget of 15 minutes (`--budget 0` has no limit). Runs `fetch-sparkle` before a Mac build. Stops at the start when Xcode's Metal toolchain is not installed; `STEDDING_METAL_TOOLCHAIN_DIR` names another one ([docs/HANDOFF.md](../docs/HANDOFF.md) trap 149). |
| `fetch-sparkle` | **(macOS)** Puts Sparkle 2.10.1's framework, without the XPC services, at `third_party/stedding_sparkle/` in the checkout, from its release archive checked against the digest pinned in the script. Keeps the archive and Sparkle's tools (`sign_update`, `generate_keys`) in `~/Library/Caches/Stedding` (`STEDDING_CACHE_DIR` overrides the cache root). `--tools` prints the tools' directory. |
| `apply-branding` | Copies `../branding/` assets over the checkout, and runs `brand/product_name.py`. Not a patch. |
| `apply-patches` | Replays the patch series onto the pin as commits on `stedding-work`. `--check` answers whether it would apply without touching anything, needs only git (no depot_tools, no Mac, no build), and reports which patches would need a three-way merge; [`.github/workflows/series.yml`](../.github/workflows/series.yml) runs `--check`. |
| `update-patches` | Turns those commits back into `../patches/`. |
| `fold-fix` | Folds fixes in the working tree into an earlier commit of the series with git plumbing, no checkout. Only the fixed files get a new modification time, so siso rebuilds nothing else ([docs/HANDOFF.md](../docs/HANDOFF.md) trap 44). A file the tip does not have is a new file of the fix, added to that commit and every later one. A conflict stops it before anything moves, and the branch moves only when the new tip's tree is the old tip's plus the fix. Run `update-patches` and `check-repo` after it. |
| `fold-all` | `fold-fix` for many files and many patches in one rewrite: a groups file names, per patch, the files whose fixes go there, and `--messages DIR` replaces patch messages (`NNNN.txt`). `--propose` writes a first groups file, each changed file with the newest patch that touches it; a fix goes in the patch that owns the code it uses, never an earlier one (trap 151). A file that conflicts above its patch moves to its newest patch and says so. `--dry-run` checks everything and moves nothing. |
| `pc-round` | **(macOS)** A test round on the Windows PC from the Mac's uncommitted Chromium changes: the PC's files are made the same (only those whose content differs), the test binaries built there, the new tests run `--repeat` times (the serial list alone) and `--suites` once, and the failures printed. The PC's series is first moved to the Mac's when they differ; `--only` sends just some paths. The PC's paths are in `.stedding-local`. |
| `repair-checkout` | Rewrites git cache paths after a checkout is moved, leaving source files alone. `--check` changes nothing. |
| `update-pin` | With no flag, reports whether a newer stable exists and changes nothing. `--apply` moves the pin, syncs, and checks the series still applies; `--to <version>` names the version. It does not commit, push or build. |
| `field-trials` | What Chrome Stable turns on or off by field trial (Google's variations seed, which Stedding never receives) where the checkout's code defaults differ: feature, Chrome's share on the Mac and on Windows (100% is every client), Stedding's default per platform, the study, its limits and the `file:line` of the default. The request is Stable, for the pin's milestone, on the Mac and on Windows, decoded with the checkout's own `components/variations/proto`. `--save DIR` keeps the seeds; `--seed` reads saved seeds and uses no network. A standing step of every pin move ([docs/AGENT-LOOP.md](../docs/AGENT-LOOP.md); `S-240`). |
| `check-disclosure` | Checks a pull request against [CONTRIBUTING.md](../CONTRIBUTING.md), "AI tools": the form's AI assistance section answered, and its commits agreeing (an `Assisted-by:` trailer on each when a tool helped, no tool as a co-author). [`.github/workflows/disclosure.yml`](../.github/workflows/disclosure.yml) runs it on every pull request from the base branch's copy. `--self-test` runs its verdicts on fixtures. |
| `check-pin` | Is the pin current? Reports `current`, `behind` or `ahead` against stable on Mac, Windows and Linux. `--self-test` runs the verdict on offline fixtures. [`.github/workflows/upstream.yml`](../.github/workflows/upstream.yml) calls it; [`.github/workflows/checks.yml`](../.github/workflows/checks.yml) runs `--self-test`. |
| `sign-release` | **(macOS)** Sign and notarise a built app with Chromium's signing pipeline. `--check` lists what is missing (identity, notary arguments, provisioning profile, packaging directory, the app). |
| `publish-release` | A main release ([ADR 0031](../docs/decisions/0031-main-and-side-releases.md)) from `dist/`: tag `v<VERSION>`, notes from `docs/release-notes/<tag>.md`, created as the repository's latest release. It refuses `--prerelease`, a tag that exists as a draft or a pre-release, and a tag that stedding.dev's page after an update does not show yet (`src/data/whats-new.mjs` in that repository). The platform that publishes second adds its image to the same release. `--check` changes nothing. Afterwards it starts the website's rebuild and, for a Mac image, the Homebrew cask bump, and deletes from `dist/` every image of an earlier release that a GitHub release carries (an image no release carries stays). The update feeds are a separate step. Only with the operator's word in chat ([AGENTS.md](../AGENTS.md), red lines). |
| `publish-side` | A side release ([ADR 0031](../docs/decisions/0031-main-and-side-releases.md)): a Linux or ARM build, a test build. `publish-side <kind> <version> --notes <file> <file>...` makes a pre-release that is never latest: tag `side-<kind>-<version>`, files named `Stedding-side-<kind>-...` with their `.sha256`, notes not in `docs/release-notes/`. It never touches a feed, the site, the cask or the README; it refuses a main tag, a main file name or a tag that exists, and reads GitHub's latest release back afterwards. `--check` changes nothing. Only with the operator's word in chat. |
| `publish-appcast` | **(macOS)** Offers the release to installed copies ([ADR 0022](../docs/decisions/0022-sparkle-updates-the-mac.md)). Checks that `dist/`'s image is the release's and its app carries the updater, signs it with Sparkle's `sign_update`, writes `updates/appcast.xml` through `appcast.py`, signs and verifies the feed, and commits it; `--push` pushes that commit to `main`. Run it after the release has been tried the way a user gets it ([docs/HANDOFF.md](../docs/HANDOFF.md) trap 47). `--check` changes nothing. |
| `win/publish-appcast.ps1` | The Windows feed ([ADR 0023](../docs/decisions/0023-updates-on-windows-and-linux.md), [ADR 0026](../docs/decisions/0026-a-windows-update-key.md)). After `publish-release`, once the release was tried the way a user gets it (trap 47): signs the installer, writes `updates/appcast-windows.xml`, signs the feed, and commits. `-Check` changes nothing; `-Push` pushes the commit to `main`. `-Feed` and `-Url` write a local feed for `win/update-n1.ps1` and do not touch the repository. |
| `appcast.py` | Writes and reads both update feeds, `updates/appcast.xml` and `updates/appcast-windows.xml`: newest item first, five kept. `selftest` checks it. |
| `win/update-key.ps1` | The Ed25519 key that signs Windows updates ([ADR 0026](../docs/decisions/0026-a-windows-update-key.md)), kept outside this repository. `-Create`, `-PublicKey`, `-Sign`, `-Verify`, `-Backup`. |
| `package-dmg` | **(macOS)** Packages a built app into an installable `.dmg`. With a notarized app and `STEDDING_SIGN_IDENTITY` and `STEDDING_NOTARY_ARGS` set, it also signs, notarizes and staples the image. |
| `brand/` | `generate.py` regenerates the mark's assets from `mark.py`, the mark's one geometry file. `win_icons.py` makes the Windows icons from the same mark. `favicon.py` renders the default-favicon PNGs from `branding/favicon/world-www.svg`. `product_name.py` rewrites the product name in Chromium's string tables (`apply-branding` runs it). |
| `verify/` | The probe page and the media clips `verify-build` serves to the built app. |
| `shellcheck-version` | The shellcheck version `check-shell` and CI pin. |
| `check-repo` | Repository hygiene, the same command CI runs: no bash 4 syntax, links, ADRs, the patch series, the pin, trap numbers, LF line endings, nothing tracked that is ignored, no machine paths; every test a built or partial row names exists in the series, or is a Chromium test the check allows by name, unless that column starts with `none`; every test the series defines that a spec row or BACKLOG cites is one a `dev` sweep runs; added sources are in a GN list; every file in `args/` keeps the shared settings; and none of a list of phrases that are no longer true. With no arguments it runs every check; a name runs one. |
| `check-shell` | shellcheck at the pinned version over every script here, plus `bash -n`. CI calls this exact script. |
| `digest-sanitizer` | A test run's output as a few lines: the tests that crashed, failed or timed out; each distinct DCHECK or FATAL once, with the first frames that are this project's; each dangling raw_ptr as a pair (freed in / still held in); each AddressSanitizer report's head. `tooling/dev` calls it when the log has an AddressSanitizer report, a dangling-pointer report or a FATAL line; `STEDDING_TEST_LOG` keeps the raw output. Read those findings through it, not raw (trap 60). |
| `win/build.ps1` | One Windows build chunk: `gn gen` with the args file of `args/<config>.gn`, `autoninja`, a progress line a minute (steps, compilers, commit charge), a budget. `-Jobs` caps the steps. Exit 0 built, 1 failed, 2 budget stop, 3 stuck. |
| `linux/package.sh` | **(Linux)** The `.deb` and `.rpm` (`stedding-stable`) from `out/linux-release` through Chromium's installer targets, xz-compressed; the tarball of the `.deb`'s files (`stedding-<version>-linux-x86_64.tar.xz`, ADR 0040); and an AppImage of them (`stedding-<version>-x86_64.AppImage` with its `.zsync`, started by `linux/AppRun`, which refuses to start where Chromium's sandbox cannot run). All go into `dist/linux/` with a `SHA256SUMS`. `--no-build` packages what is built; `--tarball <deb>` and `--appimage <deb>` make only one of them. The AppImage needs AppImage's tools in `~/appimage-tools` and `zsyncmake` ([ADR 0039](../docs/decisions/0039-linux-ships.md)). |
| `linux/repo.sh` | **(Linux)** Signs the `.rpm` and the tarball (`.asc`), then makes the flat apt repository (`dist/linux/apt/`, signed `InRelease` and `Release.gpg`) and dnf's `updates/rpm/x86_64/repodata` (signed `repomd.xml`, packages through `xml:base` on the version's release), and writes `updates/linux/stedding.asc`. |
| `linux/publish.sh` | Where `gh` is signed in: checks the apt repository's and the tarball's signatures, adds the `.deb`, `.rpm`, the tarball with its `.asc` and `stedding-linux-SHA256SUMS` to the published `v<VERSION>` release, and replaces the rolling `linux-apt` release's repository files. `--check` changes nothing. Only with the operator's word for that release. |
| `linux/signing-key.sh` | **(Linux)** The Linux packages' OpenPGP key on the release PC: `create` (once), `fingerprint`, `public`, `key-include` (Chromium's `key.include`), `backup <dir>`, `gpg <args>` with the key's home and its DPAPI-protected passphrase. |
| `linux/vm-image.sh`, `linux/vm-user-data.yaml` | **(Linux)** The Linux test VM's disk and first-boot seed: Ubuntu 24.04's cloud image checked against Ubuntu's SHA256SUMS and converted for Hyper-V, and a cloud-init seed that installs GNOME and signs in by itself. |
| `win/linux-vm.ps1` | Makes and starts the Hyper-V VM from that disk and seed (generation 2, Default Switch, 1920×1080). |
| `win/build-until-done.ps1` | The build to the end, detached: `build.ps1` chunk after chunk, status in `out\<config>\supervisor.log` ending in `SUPERVISOR_EXIT=<n>`. Exit 4 when the same steps are killed at three stops in a row. Wait for that line; do not poll a clock (traps 9, 54, 57). |
| `win/drive.ps1` | The window used for real: pointer, keyboard, a screenshot of the screen around the window, rows and buttons by UI Automation, the visible page by DevTools. Input goes only into the window under test, and only while the operator's hands are off. Ask the operator first (trap 27). |
| `win/capture.ps1`, `win/cdp.ps1`, `win/uia-dump.ps1`, `win/hit-test.ps1` | Looking without taking the pointer or the foreground, for when real input is not allowed (trap 36). `capture.ps1` renders the window with `PrintWindow` and can post a click to that window's queue. `cdp.ps1` runs JavaScript in a page over DevTools. `uia-dump.ps1` lists every accessible view and its bounds (trap 37). `hit-test.ps1` reports what the frame answers at each row. |
| `win/leftovers.ps1` | The same on the PC: processes running from the output directory, siso and ninja, local servers, siso's logs, the tooling's temporary folders, and one-time scheduled tasks that ran a script from `%TEMP%`. `-Clean` ends and deletes them, and refuses while a build or another tooling script runs (trap 147). |
| `win/park-cursor.ps1` | Moves the real cursor to the primary screen's bottom-right corner before the browser tests, so a cursor resting where test windows open does not expand a sidebar on hover (trap 78). It moves it only when nobody has touched the mouse or keyboard for ten seconds. `tooling/dev` runs it before each browser leg on Windows. |
| `park-cursor` | **(macOS)** The same on the Mac: the real cursor to the main screen's right edge, halfway down (not a corner, which may be a hot corner), under the same ten-second rule. `tooling/dev` runs it before each browser leg on the Mac. |
| `win/test-installer.ps1` | The installer against a real install, one step per call (`status`, `backup`, `upgrade`, `uninstall-keep`, `install`), logged in `dist\installer-test\`. It never deletes a profile and refuses to remove anything without a backup. Run it as a scheduled task of the user's, not from an agent's shell (trap 40). |
| `win/update-n1.ps1` | The Windows updater's n-1 check: an installed copy, pointed at a local feed (`-Feed`), finds the next build, installs it, and the pill restarts into the new version. Run it in the user's own session (trap 40). |
| `win/package-installer.ps1` | The release image in `dist/` from a built `mini_installer` ([ADR 0018](../docs/decisions/0018-windows-installer.md)). |
| `win/package-side-zip.ps1` | A Windows side release as a zip (ADR 0031), from a built `mini_installer`'s `chrome.7z`: the installed files in one folder, a `setup.cmd` that gives Chromium's sandbox the read access an installer gives, and a `README.txt`. Checks the version and that `chrome.exe` is built for the configuration's processor. Made for the ARM64 test build (S-404); `tooling/publish-side` publishes it. |
| `test-copy` | **(macOS)** The one test copy beside the owner's Stedding: `make` clones `out/release/Stedding.app` to `$TMPDIR/stedding-test-copy`, with its own bundle id, signed ad hoc; `launch` opens it with `--use-mock-keychain` and the network-time flags (trap 85) and prints its pid; `quit`. |
| `win/release-gate.sh` | The Windows release gate as one detached job, in Git for Windows' bash: every build, the shipping build's suites, the installer, `win/installer-gate.ps1`, the acceptance parts (`--no-drive` skips them), then the DCHECK and ASan builds' suites. `release-gate.sh <version> <previous>`; its log is `%TEMP%\stedding-gate\gate-<version>.log`, ending in `GATE_DONE`. |
| `win/installer-gate.ps1` | A release's installer the way users meet it: the previous release updated to this one by its own updater with pins in two windows (`win/update-n1.ps1`), then the installer's upgrade, uninstall and install cycle. Refuses while the installed Stedding runs. |
| `win/run-in-session.ps1` | Runs a bash script in the operator's session as a one-off scheduled task that deletes itself when done (trap 40: SSH lands in session 0). |
| `win/quiet-desktop.ps1` | Minimises File Explorer and Task Manager before driven checks, so they cannot hold the foreground. Closes nothing. |
| `check-geometry` | Re-measures the card's gutters and corner radius in the captures named in `probes/geometry.json`. Needs Pillow; runs anywhere. `--report` prints the measurements. Not a CI check. |
| `verify-build` | **(macOS)** Runs a built browser and checks that it launches, renders a page, draws WebGL 1 and 2, and decodes video, including H.264 and AAC. It also opens full screen for about ten seconds; `--no-fullscreen` skips that. |
| `measure/` | **(macOS)** Performance harness: the ten live sites (`sites.txt`) and the ten local pages (`sites-local.txt`) for the quality bar's budgets ([docs/ROADMAP.md](../docs/ROADMAP.md#the-quality-bar), [docs/perf/README.md](../docs/perf/README.md)). |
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

On Windows, from Git for Windows' bash, run the same sync, patches and branding. `bootstrap-depot-tools` does not run there, so `depot_tools` has to be at `DEPOT_TOOLS_DIR` already. The build runs detached with `win/build-until-done.ps1` (wait for its `SUPERVISOR_EXIT=` line), and `win/package-installer.ps1` makes the installer. Both read `STEDDING_CHROMIUM_SRC`.

## Following upstream

```bash
tooling/update-pin                # is there a newer stable? changes nothing
tooling/update-pin --apply        # take it, sync, check the series still applies
tooling/field-trials --save DIR   # Chrome Stable's field trials against the new pin's code defaults
```

[`.github/workflows/upstream.yml`](../.github/workflows/upstream.yml) runs `tooling/check-pin` every day. When the pin is not `current` (`behind` or `ahead`) it opens one tracking issue, or updates the open one, and closes it when the pin is `current` again. The run fails only when the question could not be answered.

If a routine point release regularly needs a manual merge, those patches are in the wrong layer ([docs/ARCHITECTURE.md](../docs/ARCHITECTURE.md)).

Prerequisites, disk floors and the sizes those floors cite are in [docs/ARCHITECTURE.md](../docs/ARCHITECTURE.md#build-system), which records no wall-clock build times. [Known failure modes](../docs/ARCHITECTURE.md#known-failure-modes) follow that section.

## Branding

Branding is asset replacement, not patching. Upstream's switch is boolean and grit hardcodes the `chromium/` theme path, so our files overwrite that tree in place. It must run before `gn gen`, and it leaves the Chromium checkout dirty on purpose, so `git status` shows what changed.

```bash
tooling/apply-branding --check     # what would change; touches nothing
tooling/apply-branding             # copy branding/ into the checkout
tooling/apply-branding --revert    # restore Chromium's originals
```

The order is `apply-patches` first (it requires a clean tree), then `apply-branding`, then build.

## Patch workflow

Commits are the working representation; `../patches/` is the serialised form.

```bash
tooling/apply-patches             # series -> commits on stedding-work
# ... edit, commit, reorder, rebase ...
tooling/update-patches            # commits -> series
tooling/check-repo patches        # verify the result
```

Every patch commit message must carry `Why:` and `Removable when:`. `update-patches` refuses to export a series without them: a patch nobody can justify or delete is how a minimal patch set stops being minimal.

## Paths

All overridable by environment variable. Defaults suit a fresh machine.

| Variable | Default | What |
|---|---|---|
| `STEDDING_ROOT` | the repository root | This repository |
| `DEPOT_TOOLS_DIR` | `~/depot_tools` | Chromium's `depot_tools` |
| `CHROMIUM_ROOT` | `~/chromium`, or the location the first sync recorded in `.stedding-local` (local state, never committed) | `gclient` checkout root |
| `CHROMIUM_SRC` | `$CHROMIUM_ROOT/src` | Chromium source tree, for the shell scripts |
| `GIT_CACHE_PATH` | `$CHROMIUM_ROOT-git-cache` | depot_tools git cache, beside the checkout (trap 146). The Windows sync does not use one |
| `STEDDING_CHROMIUM_SRC` | none; the PowerShell scripts require it | The checkout's `src` for `win/` |

The Chromium tree is never committed to this repository.
