# Handoff — how to pick this project up cold

AGENTS.md is the project context; this file is the operational knowledge behind it. Read both.

## Fast path (the first hour)

Follow `AGENTS.md`, "Your first fifteen minutes": `tooling/dev status`, `PLAN.md`, `BACKLOG.md`,
one message of questions to the operator (`docs/AGENT-LOOP.md`, "Ask once, up front"), then use
the product before any long job. The commands:

| To do this | Run |
|---|---|
| Build on Windows, to the end | `tooling\win\build-until-done.ps1 -Config win-checks -Targets unit_tests,stedding_browser_tests` (detached; wait for `SUPERVISOR_EXIT=`) |
| Build on the Mac | `tooling/dev build release chrome` |
| Checks build on the Mac | `tooling/dev build mac-checks unit_tests stedding_browser_tests` |
| Run the suites | `tooling/dev test all --no-build`; `STEDDING_TEST_OUT=win-checks` (`mac-checks`, `win-asan`) for a sanitizer build |
| Read a failing run | `tooling/digest-sanitizer <log>` (`tooling/dev` prints it when a run has a finding) |
| The Windows release gate | `tooling/win/release-gate.sh <version> <previous>`, started with `tooling\win\run-in-session.ps1` ("Release channel") |
| A test copy on the Mac | `tooling/test-copy make`, then `launch` and `quit` |
| Use the window | `tooling/drive <profile> <steps>` on the Mac; `. tooling\win\drive.ps1` on Windows |
| Find a string in the tree | `git grep -n <pattern> -- <dir>` in the checkout |

### Trap index

Read the trap for the topic in front of you, not the list. Retired: 10, 18, 28, 132, 141. Pointers to a fuller trap: 11, 15, 74, 79, 100, 115, 123, 125, 130, 136.

| Topic | Traps |
|---|---|
| Building, disk, rebuild cost, what a run leaves behind | 1, 16, 19, 23, 44, 45, 53, 54, 57, 70, 73, 83, 89, 90, 144, 146, 147, 149 |
| The working loop and the series | 5, 9, 13, 14, 17, 22, 50, 51, 89, 92, 134, 139, 151 |
| Driving and capturing the window | 3, 7, 12, 24, 27, 29, 30, 36, 37, 52, 56, 59, 61, 63, 64, 65, 76, 78, 82, 93, 94, 95, 96, 103, 105, 107, 116, 121, 133, 137, 142, 155 |
| What a test can and cannot prove | 2, 4, 31, 46, 48, 51, 52, 55, 56, 58, 59, 60, 66, 68, 69, 72, 75, 77, 78, 80, 81, 84, 86, 87, 88, 91, 98, 99, 101, 102, 104, 106, 107, 110, 111, 112, 113, 114, 119, 120, 126, 127, 138, 145, 150, 153, 154 |
| Windows | 32, 34, 36, 38, 40, 42, 53, 54, 55, 56, 57, 59, 62, 67, 68, 69, 70, 71, 91, 93, 98, 99, 101, 103, 106, 111, 113, 114, 116, 118, 121, 122, 128, 143, 145, 152, 155 |
| Release and signing | 44, 47, 49, 62, 85, 117, 118, 124, 129, 131, 140 |
| Chromium's and the platforms' own behaviour to know | 6, 8, 20, 21, 25, 26, 33, 35, 39, 41, 43, 60, 72, 73, 92, 95, 97, 98, 104, 105, 107, 108, 109, 110, 111, 113, 122, 135, 148, 150 |

## Where things live

- This repo holds the docs, the tooling, the patch series (`patches/`) and the branding. It is public: never commit secrets or machine paths.
- The Chromium checkout is outside it: `tooling/lib.sh` uses `~/chromium` unless `CHROMIUM_ROOT` is set or recorded in `.stedding-local` (local state, never committed); on Windows its `src` is `STEDDING_CHROMIUM_SRC`. Each checkout is pinned to `tooling/chromium-version`, on branch `stedding-work`, whose commits are the source of truth while you work: `tooling/update-patches` writes them to `patches/`, which the other machine and CI apply, and `tooling/apply-patches` replays them on the pin (traps 89, 44).
- Build output is `out/release` on the Mac, proprietary codecs on (`tooling/args/release.gn`), and `out\win-release` on Windows. Quote performance numbers from `out/official` (`tooling/dev build official chrome`; `docs/ROADMAP.md#the-quality-bar`).
- The website, https://stedding.dev, is the private repository `ysalitrynskyi/stedding.dev` (Astro, static, Cloudflare Pages; its rules are its own `AGENTS.md` and `docs/DEPLOYMENT.md`). It reads the latest release from the GitHub Releases API at build time ("After a release"); the browser does not update from it (ADR 0014). It shares its facts with this repository's README, `docs/INSTALL.md`, `docs/SHORTCUTS.md` and `docs/FAQ.md`: keep those true.

## The loop that works

The procedure is `docs/AGENT-LOOP.md`; the command is `tooling/dev`. Two tools it leans on:

`tooling/verify-build --app .../Stedding.app` checks that the app launches, renders a page, draws WebGL 1 and 2, decodes a real frame of VP9, AV1 and H.264 with AAC, fetches a page over the network (`--offline` skips that) and, opened full screen, has the page report ten seconds in that it is full screen and drawing, with the browser still up (`--no-fullscreen` skips that). A failure of any codec fails the run.

On the Mac (Windows: "The Windows build", step 5), `tooling/capture-state --out <prefix> --features 'SteddingArcStyleWindow:...' [switches] [URLs]` photographs a fresh profile in the state the params describe, with no input and no change of focus, so it is safe while someone is at the machine; a dialog is `<prefix>-2.png`, a `chrome://` page is `--page`, and an abort is reported from the browser log (traps 29, 92). `tooling/drive <profile> <steps>` clicks, drags and types, for a context menu or a typed URL, only when nobody is at the machine (traps 3, 27).

## What needs which machine

The build configurations under `tooling/args/` are macOS, Windows, and `linux-release` for Linux in WSL2 on the PC ("The Linux build"). `tooling/build-chromium` accepts the Mac on Apple silicon and Linux on x64 (`tooling/lib.sh`, `require_supported_host`); Windows builds with `tooling\win\build.ps1`.

The Windows PC is the development machine: it builds the series, runs both suites and drives the window ("The Windows build"). The Mac builds the macOS image (the series' Objective-C++, against AppKit, with Xcode), runs its suites and the Mac-only checks, and signs and notarizes (`tooling/sign-release`). Three checks need no build:

- **The series applies.** `tooling/apply-patches --check` applies the series to the pinned tree in a temporary index with plain git: no depot_tools, build or macOS. The tree is a `git init` and one depth-1 fetch of the tag, without a working tree (about 1.4 GB), since `git apply --cached` reads objects, not files; applying takes about twenty seconds. The `series` workflow runs it on every change to `patches/` or the pin, with the objects cached under the pin (`.github/workflows/series.yml`).
- **The window's geometry.** `tooling/check-geometry` (it needs Pillow) re-measures the card's gutters and corner radius in the captures `tooling/probes/geometry.json` names (under `docs/images/`); it is not in CI, so run it after a recapture. Read a gutter as a band of window ground across the card, never one pixel, which answers with whatever the page shows. Fit the corner across the whole arc: the topmost scanline's inset is not the radius (it reads 8.7 for a 12 px corner).
- **shellcheck at the pinned version.** `tooling/check-shell` runs shellcheck and `bash -n`, warning when the local version is not the one in `tooling/shellcheck-version`. CI installs that version and runs the same script; on Windows the pinned release's Windows build runs under Git Bash through a one-line shim on PATH, so the script gives CI's answer there too.

No CI runner can build, run the suites, drive a window or sign: that is `S-49`.

## Dev parameters (all on `SteddingArcStyleWindow`, tunable without rebuilds)

Metrics: `contents_corner_radius`, `card_gutter`, `location_bar_height`, `location_bar_width` (0, as shipped, means no cap), `toolbar_vertical_margin`, `toolbar_button_height`, `toolbar_button_inset`, `toolbar_button_icon_size`. The row metrics `vertical_tab_height`, `vertical_tab_corner_radius`, `vertical_tab_pinned_height` and `tab_favicon_size` are the default Comfortable density's (`stedding.sidebar.density` 0); Compact and Dense have their own.

State, since a headless harness cannot pin, fold or press the command bar: `extra_spaces/N` adds N Spaces to the one every window has. `pin_tabs/N` pins the first N tabs (the essentials row). `space_pin_tabs/N` pins the first N tabs in their Space, their URL as home; `drift_tabs/N` then sends the first N of those to the next tab's page (a drifted pin, for pins H4 and H12). `folder_tabs/N` (N at least 2) wraps the first N tabs in a folder and nests the last one level down. `split_tabs` above zero puts the first two tabs side by side (toolbar T41). `open_command_bar/true` opens the command bar at startup. `drag_tabs_to_spaces` is on by default. `reduce_motion/true` turns Stedding's animation off, the same gate as the system's reduced motion (`docs/features/motion.md`). These are compiled into `release` and `win-release`; an official build leaves the reads out (`#if !defined(OFFICIAL_BUILD)`).

Switches: `--stedding-welcome[=<step>]` forces the welcome flow, at its start or on a named step (`search`, `import`, `layout`, `fullscreen` on the Mac, `appearance`, `behaviour`, `privacy`, `default`, `keys`). `tooling/capture-state --seed collapsed` seeds the fresh profile with the collapsed rail (`vertical_tabs.collapsed_state`), `--seed grey-dark` with dark mode and Customize Chrome's Grey (`browser.theme.color_scheme2` 2, `browser.theme.is_grayscale2`), in the ordinary coat, since Stedding's private window is a separate mark although Chromium keys incognito the same way (private V1), `--seed light` and `--seed dark` with the window's scheme whatever macOS says, and `--seed horizontal` (or `horizontal-light`, `horizontal-dark`) with Chromium's horizontal strip. `--sidebar-width N` sets the open sidebar's width in DIP (`vertical_tabs.uncollapsed_width`), with any seed. A split, a tab group or pinned tabs in that strip come from an unpacked extension passed as `--load-extension=<dir>` with `--features ApiTabsSplitView` (`chrome.tabs.createSplit`, `chrome.tabs.group`).

## Traps this project already paid for (do not rediscover)

Each trap is the symptom, the cause and the rule. Code and docs cite traps by number: never renumber. A trap whose cause is gone says "Retired"; one that repeats another points to it.

1. **siso stats sources once, near the start of a build.** An edit made mid-build is missing from the binary, though the build succeeds: leave the checkout alone until the build ends. `tooling/dev build` refuses to start during a build; on the Mac `tooling/build-chromium` warns if the tree changed.

2. **A screenshot cannot see teardown or input.** Anything that owns a tab needs a test: a use-after-free on close never shows in a capture.

3. **Synthetic input is `tooling/drive`.** It posts only while its process is frontmost and its window topmost at the point, else the step stops and names what is in the way: move that window rather than photographing the display to find it. Start with `activate`; grey traffic lights mean the window is not key, so check them before blaming a chord. It moves the real pointer unwatched: never while someone is at the machine. It quits through an Apple Event, not ⌘Q.

4. **SIGTERM does not flush Chromium's session files.** Quit through an Apple Event, as `tooling/drive` does. The session service rebuilds its log at startup and every 250 writes, dropping a feature's extra data: re-emit it through `stedding_session_rebuild.h` once the window is tracked, or it survives only one restart.

5. **macOS bash is 3.2.** No `mapfile` or associative arrays (`tooling/check-repo` rejects them). Only `tooling/check-shell`, at CI's version (`tooling/shellcheck-version`), gives a pass.

6. **APIs in this tree.** `base::Value::Dict` and `List` are `base::DictValue` and `base::ListValue`. Parse a token with `base::Token::FromString`, then `FromRawToken`. `BubbleDialogDelegateView` and `WidgetDelegateView` cannot be subclassed outside Views: change an existing view. `views::Separator` paints its whole bounds. FlexLayout stretches a child that declares no size; BoxLayout honours alignment.

7. **A tracked pref cannot be seeded from outside**, the pinned-tab pref included (anti-tamper): seed pins with the `pin_tabs` feature param.

8. **Colour mixers hand out one colour.** The dark ground is one gradient on BrowserView (`SteddingWindowBackground`); the sidebar, top container and mat are invisible over it, not removed, as layout dereferences their backgrounds.

9. **A sleep loop is not supervision.** A build logs progress each minute and stops at its budget (`tooling/build-chromium --budget`, 15 minutes by default; `-BudgetMinutes` on Windows). On Windows run `tooling\win\build-until-done.ps1` detached and wait for `SUPERVISOR_EXIT=<n>` (4: one step was killed at the end of three chunks in a row, trap 57). Before a wait over ten minutes, report progress with a number.

10. **Retired.** `tooling/drive-window.py` sets the modifier flags on every mouse event. A Ctrl-click is still a right-click on macOS.

11. **A window capture does not show another app covering the target.** Same as trap 3.

12. **`shot` is the largest window only**, by id. `shots` takes every window of the pid, dialogs included (the path, then `-2`, `-3`). `screen` is the whole display: only for macOS full screen, where the address row is its own window.

13. **Branding is a copy, not a commit** (`tooling/apply-branding`): a forcing or stashing sync, rebase or checkout drops it, and the next build is `Chromium.app` (`tooling/fold-fix` keeps it). Run it before `gn gen`. `tooling/drive` launches the last non-helper `.app` in `out/release`: check `ls out/release/*.app` for a stale `Stedding.app`.

14. **A new `.grdp` part must be listed in `chrome/app/generated_resources.grd.gritdeps`**, sorted, or the build fails. Stedding's strings are `chrome/app/stedding_strings.grdp`; one in a macOS menu or a toast needs a real `IDS_` id.

15. **Keys and clicks go nowhere until the window is key.** Same as trap 3.

16. **The Mac build refuses when free space is under the floor**: 60 GB by Finder's figure (purgeable included), not `df`'s; `STEDDING_MIN_FREE_GB` lowers it, to 20 at least. After a batch, delete drive scratch profiles and piled-up `$TMPDIR/dev.stedding.Stedding.chromium_chrome_url_fetcher_*` directories.

17. **The pin is scanned in every tracked file, patches included.** Only `tooling/chromium-version` may hold the Chromium version; `tooling/check-repo` fails other non-documentation files that do (ADR 0007). Version-line tests use a made-up one (`150.0.1234.5`).

18. **Retired.** `type` in `tooling/drive-window.py` puts the character on the key event, so the input source no longer matters.

19. **A new id in `chrome/app/chrome_command_ids.h` rebuilds most of the browser.** Stedding's go in `chrome/browser/ui/stedding/stedding_command_ids.h`.

20. **On the Mac the focus manager sees a key before the focused view**: a field wanting Tab never gets it, though a test calling `HandleKeyEvent` passes. Claim it in `SkipDefaultKeyEventProcessing`, as the command bar does, and test that. A panel sized from its rows recomputes its bounds on every rebuild path.

21. **Stedding's WebUI CSS and TypeScript are linted at build time**, before any compile: stylelint wants a blank line before each rule and short hex (`#fff`); a Lit handler is `on<Context><Event>_`. Read the first error.

22. **A fix folded into an earlier patch can conflict with a later patch in the same include block.** Take both sides' union, without duplicates (`tooling/fold-fix` stops before the branch moves on any conflict). After a hand rebase, restore branding (trap 13) and check `git status` shows nothing else.

23. **Three small ones, each a wasted build.** zsh does not split an unquoted `$var`: pipe file lists through `xargs`. Call `tooling/dev` and `tooling/check-repo` by absolute path from the checkout. Prime a command-bar row that awaits an asynchronous check at window creation, or the first actions-mode bar misses it.

24. **An unnamed Space takes its glyph and its name from its index**, so reordering two shows only in the highlight and title row: give one an icon before capturing a drag.

25. **Views and build facts.** A `views::View` subclass, even in an anonymous namespace, needs `METADATA_HEADER` and `BEGIN_METADATA`/`END_METADATA`. `views::LabelButton::label()` is protected. `switches::kEnableFeatures` is in `base/base_switches.h`. A gn target is named after its directory unless BUILD says otherwise. A `Browser` has `GetProfile()`, no `window()` (use `BrowserWindow::FromBrowser`). `SkColorGetR` and kin are macros. chrome://settings search finds a row without scrolling to it.

26. **A test WebContents, a popup's bounds, and a shared extra Space.** `WebContentsTester::For` needs contents from the harness or `WebContentsTester::CreateTestWebContents`. A `ScopedUnownedUserData` must die before its host: a mark outliving a view goes on `BrowserWindowFeatures`. `--window-size` and `--window-position` apply to every window the sizer places; a little window sets its bounds later (`little_window.cc`). `extra_spaces` adds its Space through the profile registry, so every new window shares it.

27. **Real input only with the operator's yes, and only through a driver that can refuse.** `tooling/drive-window.py` and `tooling\win\drive.ps1` send nothing unless the browser is in front (trap 3); `drive.ps1` also waits until there has been no other input for six seconds. Without the yes, use `tooling/capture-state` or `tooling\win\capture.ps1`. Quit a launched browser with `tooling/window_by_pid.py --quit <pid>`: an `osascript` quit addressed to the app quits every other running Stedding too. Under `lldb --batch` a browser never becomes key.

28. **Retired.** The apply script is gone; `tooling/update-patches` exports the series.

29. **`tooling/capture-state` photographs a fresh profile with no input.** It refuses while a process with the same bundle id runs, launches in the background (`--stedding-stay-in-background`), captures that pid's windows by id (none if the browser comes forward), quits it and deletes the profile. The state comes from "Dev parameters". `tooling/drive` omits the switch: a drive needs the focus.

30. **The traffic-lights exclusion is a padded box**, equal on every side, the 12 DIP glyphs at its top: a button centred on it sits low (sidebar Y7). Compare within one capture; `tooling/capture-windows` omits the shadow, so every pixel is the window's.

31. **Run Chromium's own suites over the code the series changes**: `tooling/dev test upstream` (in `test all`), and after a pin bump `tooling/dev test rebase`, a wider ring. `browser_tests` and `interactive_ui_tests` are not built. A crash or timeout prints no `FAILED` line: read the launcher's summary, which `tooling/dev test` prints.

32. **Read the exclusion on the strip's side.** The Mac's traffic lights are the leading exclusion, Windows' caption buttons the trailing one (`OverStrip` in `stedding_browser_view_layout.cc`, sidebar Y41, Y42); skipping every exclusion over a vertical strip hides the Windows buttons.

33. **The rail's look follows the width being laid out.** A collapsed strip expanded on hover stays collapsed at the open width: key centring, icon-only rows, the stacked switcher and the opaque ground on `VerticalTabStripRegionView::IsRailWidth` (sidebar Y20), not on the collapsed state, or the hover overlay looks like a rail.

34. **A long virtualised `%LOCALAPPDATA%` blows past `MAX_PATH`**: a build started from an MSIX-packaged app inherits a redirected AppData, and vpython's venv path is too long. Set `STEDDING_VPYTHON_ROOT` to a short directory.

35. **A bubble asked for before the window is shown cannot anchor to a tracked element**: the tracker knows a view only once its widget is visible, and the fallback anchor's `CHECK` kills the launch. With the app-menu button hidden, "Restore pages?" anchors to the top container (`AppMenuButton::GetAnchor`, toolbar T23); hiding a button a startup bubble uses leaves a drawn view in its place.

36. **On Windows, capture without taking the focus.** `tooling\win\capture.ps1` launches with `CalculateNativeWinOcclusion` off, renders the largest `Chrome_WidgetWin_1` (not `MainWindowHandle`) with `PrintWindow`, and clicks by posting `WM_LBUTTONDOWN`/`WM_LBUTTONUP`, never `SendInput`. The default is scale 1 at 1400×880 DIP; a larger scale narrows the window and folds the forward button into the overflow.

37. **A layout a capture cannot explain is answered by the bounds.** Log every child's bounds after `Layout`, rebuild that file, read the log, and remove the logging before the patch is cut. On Windows `tooling\win\uia-dump.ps1` reads the same tree without a build.

38. **Chromium reads Google Chrome's extension list whatever the branding**: on Windows `ExternalRegistryLoader` installs what Chrome's registry key lists, from Google's update server. Stedding does not create that provider (privacy Q9, patch 0039), which also leaves the Mac's Chrome folder unread. Question any other lookup keyed to Chrome.

39. **A WebUI `chrome.send` with no handler kills the browser** (a browser-process `NOTREACHED`). A handler built for one platform needs a `loadTimeData` boolean the page checks first.

40. **Test an installer outside an MSIX app's virtualised AppData**, where it writes under the package's `LocalCache` and the installed exe fails to load. `tooling\win\test-installer.ps1` runs as the user's own scheduled task (a `/SC ONCE` task is gone the next day), never passes `--delete-profile`, and upgrades only after `-Mode backup`. Stop a test browser by its command line's profile path (`Drive-Stop`), never by process name: an installed Stedding in use is `chrome.exe` too (trap 143).

41. **Every Stedding build turns Chromium's field-trial testing config off**: each file under `tooling/args/` sets `disable_fieldtrial_testing_config = true` (privacy Q10), or Google's experiments run, official builds included. The 2026 refresh features it enabled are enabled in the source (patch 0042).

42. **Ctrl+Alt stays out of Chromium's main accelerator table**: `GetDefaultAcceleratorList` DCHECKs on a mapping with both modifiers (AltGr sends Ctrl+Alt), killing a DCHECK build at startup. Stedding's Ctrl+Alt chords go in `kSteddingCtrlAltAcceleratorMap` (patch 0043); where the layout gives one an AltGr character, `stedding::AltGrChords` runs it only for the left Alt (windows N14). A real AltGr layout is untried.

43. **A container takes its size from its layout.** A hand-set preferred height ignores a new child. A `BoxLayout` with a flexible child reports all the space offered: the sidebar's bottom row flexes the switcher only in the open form, or the rail's stack sits at the top (sidebar Y13).

44. **A fresh checkout needs the full disk floor, and an early autosquash rebuilds the rest.** `tooling/sync-chromium` wants 150 GB free (`STEDDING_SYNC_MIN_FREE_GB`, never under 100). After moving a Mac checkout, run `tooling/repair-checkout`: its dependencies borrow from the git cache by absolute path. Fold with `tooling/fold-fix`; an autosquash into an early patch checks out every later patch's files for siso to rebuild. Build a series on the other platform before the release that carries it.

45. **A point release is a delta, and nothing else may take the index while the series applies.** On the same milestone `tooling/update-pin` syncs with `--point-release`, a 25 GB floor (`STEDDING_SYNC_POINT_RELEASE_MIN_FREE_GB`, never under 20). `tooling/apply-patches` runs `git am`; a `git status` from another shell takes `index.lock` and stops it mid-series. Restore branding afterwards (trap 13).

46. **A green unit test is not a behaviour a person can reach.** Before a spec row says built, grep the checkout for a caller outside the tests. "Model only" means the helper and its test exist but no menu, key or setting reaches them; shipped means reachable, its test green.

47. **Try a release the way a person gets it: downloaded.** `tooling/verify-build` runs from the build directory without a quarantine attribute, so it never meets Gatekeeper. Before announcing, `syspolicy_check distribution` passes on the app in the image, and a downloaded copy opens.

48. **Full screen puts the toolbar in another widget**, an overlay for the top container: convert a view another window may own only after `GetWidget()` says it is still this window's, or a CHECK fires (toolbar T24). `tooling/verify-build` opens full screen for this (`--no-fullscreen` skips it).

49. **Sign with `tooling/sign-release`, and assess only after the ticket is stapled.** Before that a Developer ID app reads `Unnotarized Developer ID`; after, the script requires `source=Notarized Developer ID`. The signer waits two hours; Apple can take longer. Its tests need Python 3.11; on another version, compare failures with and without the change.

50. **A milestone rebase is two jobs**: the conflicts (`zdiff3` on), then the port the compiler lists. Build with `KEEP_GOING=1` (`-KeepGoing` on Windows) for every error at once, and fold each fix into its owning patch with `tooling/fold-fix`. Resolve a fixup's conflict from the stage's side, ported, a feature patch's from its own; the tree-identity check catches a feature's dropped lines. The M157 port is trap 134.
51. **Chromium's search suites assert a Google default and an EEA-only choice.** Stedding falls back to DuckDuckGo and shows its choice screen everywhere (patch 0003); `tooling/dev test search` covers those two hunks. `DefaultSearchManagerTest`, `SearchEngineChoice*`, `RegionalCapabilitiesService*` and `TemplateURLPrepopulateDataTest` still assert the old defaults and are in no filter: check a change to either hunk against them by hand.

52. **On the Mac, `ui::test::EventGenerator::MoveMouseTo` runs past its target**, re-basing each step on the point just sent. Drag and click the sidebar with `stedding::test::SendLeftMouse` and `ClickLeftMouse` after `WaitForRowsToSettle`, page content with `content::SimulateMouseClickAt`. A background tab's renderer runs at low priority on the Mac: open it in front, or do not wait on it. A fix taken out and put back leaves old objects: rebuild before a run that counts.

53. **`gclient sync --no-history` shallows a new clone, not an update.** An existing shallow dependency is fetched to its boundary, so a milestone move pulls history (M155 grew the Windows tree from 26 GB to 46 GB); cloning the dependencies again keeps them shallow. Free space dips while packs arrive: do not read it a minute in.

54. **A full Windows build at siso's default parallelism runs out of memory.** Commit runs out: compilers and Blink's generators fail, the paging file is too small, and the starting shell can die and orphan siso (`taskkill /F /T /PID`); none of it is the code. Measured on the PC's former 32 GB: `win-release` at 22 jobs reached 45 GB of commit, `win-checks` at 22 ran out, and `win-asan` at 16 reached 77 GB. The PC has had 64 GB since 2026-11-16 (page file 16 to 48 GB, commit limit 80 to 112 GB). `tooling\win\build.ps1 -Jobs 0` (the default, passed by the supervisor, `release-gate.sh` and `pc-round`) sizes each chunk from free memory: free GB less 4, over 2 GB a job for release, 3 for checks, 4.5 for ASan, between 2 and 32. A Linux build in WSL can run alongside. WSL keeps page cache up to its cap (`.wslconfig`, 48 GB), so `build.ps1` first tells a distro holding over 4 GB to drop it. On 2026-12-01 the drop returned 21 GB within a minute with WSL idle and 2 GB beside a Linux build at 32 jobs, with WSL holding 27 GB and a Windows build sizing itself to 10 jobs from 24 GB free. Each build appends its start and lowest free memory and its peak commit to `out\<config>\memory.log`, copied into `supervisor.log`: correct the per-job numbers from those. Not yet measured: a long overlap of both builds at full size (Linux sizes from WSL's available memory: "The Linux build", step 4).

55. **Tests written on the Mac carry the Mac.** Before a new test's Windows build: `<windows.h>` defines `near` and `far` away (name no variable so); `FilePath::Append` takes no narrow literal (`AppendASCII`, `FILE_PATH_LITERAL`); compare paths through `NormalizePathSeparatorsTo('/')`; the selection chord is `ui::EF_PLATFORM_ACCELERATOR` (`EF_COMMAND_DOWN` is the Windows key); chords read `Ctrl+Shift+K` off the Mac. A tab found by title is lost once its page loads: keep the handle. A one-platform assertion says which and why; the other platform gets its own case.

56. **On Windows, start a test binary through `timeout`.** Started straight from an agent's shell, row drags and keys typed into a page fail; under `timeout` they pass, for a reason not settled (trap 67). `tooling/dev` does this; anything else uses `timeout` or starts the binary detached.

57. **An ASan-built `nasm` does not finish large assembly files unless `malloc_context_size` is 0**: in `win-asan` three large media files take over 20 minutes each, and a budget kill leaves them the only `FAILED:` lines. `tooling\win\build.ps1` sets `ASAN_OPTIONS=malloc_context_size=0`. ASan splits `ASAN_OPTIONS` on `:` and space, so `tooling/dev` single-quotes the symbolizer's drive-letter path.

58. **Use the build before trusting the suites.** A fresh profile, the pointer and the keyboard, light and dark, find faults no test asked about (`docs/AGENT-LOOP.md`, "Order of evidence").

59. **A disconnected remote-desktop session fails the tests that need an active window**: `qwinsta` says `Disc`, `GetForegroundWindow` returns nothing, drags find no window, and checks builds can fail at exit. `tooling/dev` warns but runs: check `qwinsta` before chasing such failures, and keep the session connected overnight.

60. **Collect every DCHECK failure in one run.** On `win-checks` or `mac-checks`, print every failure (`--test-launcher-print-test-stdio=always`), read them with `tooling/digest-sanitizer`, fix in batches, and run that build before ASan. Rules it enforced: `BlendForMinContrast` needs an opaque background; a colour override starts with `ColorRecipe::Invariant()`; a `Label` on a non-opaque layer loses subpixel text; every focusable view has a role and an accessible name; a `raw_ptr` into the window is cleared before its target goes (a fixture's in `TearDownOnMainThread`); a renderer-initiated `NavigateParams` has an `initiator_origin`.

61. **Two browsers from one executable on the same `--remote-debugging-port` leave the second with a window and no UI** (DevTools answers for the first). Give each its own port (`tooling\win\drive.ps1 -DebugPort`), or stop the first (trap 40).

62. **An installer of the file version already installed repairs in place. A later release installs beside a running Stedding.** `tooling\win\build.ps1` writes Stedding's version into `chrome/VERSION` (`<milestone>.<100 × major + minor>.<patch>.<beta n, 999 for a release>`, updates Up14); the web still sees Chromium's. A repair fails while a running browser holds the folder, so `tooling\win\test-installer.ps1` refuses while Stedding runs.

63. **A synthetic trackpad swipe that sets the line delta as well travels eight times as far**: with `kCGScrollWheelEventDeltaAxis2` on a pixel-unit scroll event, macOS recomputes the point delta from the lines. Post the point delta and phases only; check the event through `[NSEvent eventWithCGEvent:]`.

64. **Arc takes ⌥⌘N from any app while it runs**, opening a Little Arc window that takes the focus. Drive Stedding's split with ⌃⌘N, or have Arc quit.

65. **Time a stall from a sample and from captures taken in process.** Run `sample <pid> 3 1 -file <out>` just before the action and read the main thread under the slow call; photograph the window by id with `CGWindowListCreateImage` every few milliseconds (`screencapture` takes half a second). Found so (spaces B36): set a label's font only on change, as each set lays it out; draw a glyph once per colour and size.

66. **`CompleteShutdown took more than 30 seconds` is the machine**: tests crash there under heavy load with swap full, untouched ones too. Read `uptime` and `sysctl vm.swapusage` before a sweep's results, wait for a quiet machine, and leave other sessions' jobs running.

67. **Browser tests started over SSH need the signed-in session at normal priority, and their drags need the foreground.** `ssh` on the PC runs in session 0, where every browser test fails waiting for its window. Use a scheduled task with an interactive token (`schtasks /Create ... /IT`), only with the operator's yes, deleted afterwards. It runs in the signed-in user's session but below normal priority, so its script sets `PriorityClass` to `Normal` and the task priority 4 (trap 99), or Chromium stops before listing a test. Run row drags at the desk, or say they were not run.

68. **Off the Mac, `ui::test::EventGenerator` scales a pointer's point a second time when the display scale is not 1**: it passes DIPs and aura scales them again, so at 200% a point 633 DIP into the window arrived 316.5 DIP in (S-603). Aim it through `stedding::test::ForTheEventGenerator`, which hands it the host's pixels, or call `stedding::test::ForceScaleOneForEventGenerator` in the fixture. A test of what a row has room for sets the window's width (`stedding::test::SetWindowWidth`): Windows' default window at 200% left the address row too narrow for a pinned extension's button.

69. **A pointer at the edge of `GetWindowRect` is outside the window**: on Windows 10 and 11 it includes an invisible resize border of about 7 px, where only the frame answers. Aim inside `DWMWA_EXTENDED_FRAME_BOUNDS`, which `Drive-VisibleRect` returns.

70. **`SUPERVISOR_EXIT=6` means `build.ps1` refused to start**: a browser from that output directory runs, and the link cannot replace `chrome.dll`. Stop your own test browsers (trap 40), never an installed Stedding in use. A running test binary is not checked for and fails the link the same way: wait for the suite's last line before building into its directory.

71. **`drive.ps1` sends no input while the foreground window is not the browser under test**, so a Windows Security prompt in front refuses every step. It is the operator's to answer: say so, and do screen-free work meanwhile.

72. **A `raw_ptr` to a view inside a widget you own dangles when your object goes**: a delegate owning its widget (`CLIENT_OWNS_WIDGET`) frees that view while its members are destroyed (a checks build crashes; a release build does not). Null the pointer in the destructor's body, as `WelcomeDialog` does, or declare it after the widget.

73. **`-Wunsafe-buffer-usage` is an error, so a loop that indexes a plain C array does not compile** in `chrome/`: use a `std::array` (`std::to_array`) or a range `for`.

74. **A fixed `-Jobs` above what the free memory carries runs out of commit.** Same as trap 54; a fixed number is only for a measurement, read against the `memory:` lines in `supervisor.log`.

75. **A container that lays out in view order draws a reorder only if it reorders its views.** `TabCollectionNode` reorders its children, not its views, so `FolderView`'s `SyncRowOrder` puts the rows in the node's order before a `BoxLayout` lays them out (folders F31). A new such container does the same, its test reading drawn bounds.

76. **`Drive-Find` takes the first `Chrome_WidgetWin_1` wider than 300 px, which can be a dialog** (welcome, Chromium's search-engine chooser). Launch with `--no-first-run` unless the flow is the subject, and call `Drive-Find` again after a dialog closes.

77. **A test that starts failing between two runs may be the machine**, above all in untouched code: rebuild the last good code and rerun the same tests (one incremental build) before bisecting.

78. **The real cursor over a test window fails the hover and edge tests**: a window opening under a still pointer hovers what lies there, and a capture keeps it. `tooling/dev` parks the cursor before the browser suite and serial leg, and `tooling/capture-state` before each launch, only after ten idle seconds; `capture-state` also refuses while the pointer is over the window. If it was not parked, rerun while nobody is using the machine.

79. **A `base::test::RunUntil` check must only look.** Same as trap 127.

80. **A filter part that names a test one platform does not build stops `tooling/dev test` on the other**: the lister refuses a part matching nothing, and the sweep runs nothing. Such suites go in `MAC_FEATURE_FILTERS` or `WIN_FEATURE_FILTERS` in `tooling/dev`; build a new filter on both machines before the release that needs it.

81. **A bubble placed while a Mac test window is still moving keeps the old place**, following only later moves. Put test windows inside the screen's work area, and call `SizeToContents()` before measuring a bubble.

82. **`hover` posts one move. Leaving a view needs a path**: a hidden sidebar stays out when the pointer jumps away. Use `move X1 Y1 X2 Y2 SECONDS` (`tooling/drive`). In the command bar send `key a+cmd` before `type`, or the old text stays in front.

83. **A file put back from an archive keeps its old time, and the build skips it**: `tar` restores modification times, so a file older than the objects just built, one copied to the PC too, is not compiled again. Extract with `tar xmf`, or `touch` it. On the Mac set `COPYFILE_DISABLE=1`, or the archive carries `._*` files.

84. **Browser tests pretend an OAuth client exists. A Stedding build has none.** `ChromeTestSuite` ignores the missing client, so `signin.allowed` is true in browser tests, false in a build: a signed-out test appends `--allow-browser-signin=false` in `SetUpCommandLine`.

85. **A firewall that asks per program holds a newly signed build's connections.** On the Mac each signed build or test copy is a new program, and an unanswered prompt stays above every app: `verify-build`'s network check stalls (run `--offline`, and say so) and a guarded driver refuses points under it. Launch test copies with `--disable-features=NetworkTimeServiceQuerying`, as every launch queries network time. Crash dumps go to the default data folder's `Crashpad` whatever `--user-data-dir` says: move a test's out of that folder.

86. **A layout that is right at rest can be wrong for the length of an animation**, which a test that settles first misses: step the animation (`BrowserAnimationController::SetAnimationContainerForTesting`) and check every step.

87. **A test that fails one run in a few can be the product's race.** Before trap 77's rebuild, `LOG(ERROR)` the calls that should run and loop that test with `STEDDING_TEST_LOG` set (`tooling/dev` appends each run). A view rebuilt between two passes has no bounds until the next layout.

88. **Most browser tests share the desktop. A few cannot.** Row drags, the pointer over the window, keys, the clipboard, picture-in-picture and a command bar held open across a wait time out when another window covers them or takes the focus (Windows refuses `Activate()` from a background process). They are `SERIAL_BROWSER_TESTS` in `tooling/dev`, run one at a time after the rest; a new fixture that drags, hovers, types or needs its window in front joins them. "M tests for serial" is a subset of "N tests for browser", not an addition.

89. **`tooling/apply-patches` rewrites every file the series touches, and the next build recompiles for hours.** It checks out the pin, `git am`s the series, and refuses the dirty tree branding leaves. To move a checkout off an older series, `tooling/move-series` (`--check` lists what it would write) rewrites only differing files. `tooling/update-patches` writing no change proves the tree is the series.

90. **A hook in a header much of the tree includes rebuilds most of the tree.** Count the includers (`git grep -l`) first; hence the session-storage hook's own header (`stedding_session_storage.h`). Restoring a header, `touch -r` it from an untouched neighbour and delete objects built meanwhile (`find out/<dir> -name '*.o' -newer <marker> -delete`), or the build mixes two layouts of one class.

91. **Only the Windows checks build sees a pointer left dangling when a window closes**: a release build merely clears it, and its shutdown crash can name the wrong function. In a round adding a raw pointer on Windows, run the browser suite, and read release shutdown crashes, on `win-checks`.

92. **The sidebar's rows live in the region view's content area.** `content_area_view_`, a `FlexLayoutView`, holds the switcher, the Archived row, the bottom row and the update pill; the hover pill has its own layer, outside layout. The rail's side margins are its interior margin. Its layer is not opaque: labels lose subpixel text (trap 60); canvas text uses `gfx::Canvas::NO_SUBPIXEL_RENDERING`. On a port, append toast ids after upstream's last and move `kMaxValue` (trap 134), mark a new upstream engine in the welcome table, and fix an upstream test assuming a default in the patch that changes it. `tooling/capture-state` opens a `chrome://` page with `--page` (through `tooling/devtools-page`); on the command line Chromium opens the new tab page.

93. **A synthetic arrow without `KEYEVENTF_EXTENDEDKEY` is the numeric keypad's**: with Alt held, a text field starts an Alt code and the accelerators never see the chord. The arrows, Home, End, PgUp, PgDn, Insert and Delete need the flag; `Drive-Key` sets it, and so must any other sender.

94. **A clipboard manager takes ⇧⌘C from every app while it runs, as Arc takes ⌥⌘N (trap 64)**: Copy Link shows no toast. Have both quit before a live keyboard check, and when a chord does nothing, check what else runs before blaming the build.

95. **On macOS 27 the pointer is a window, and a guard that asks what is on top finds it.** `tooling/drive-window.py` skips Window Server's "Cursor" window, the Dock's full-screen window and Notification Centre's full-screen window while a notification waits, except where its accessibility tree puts the notifications: keep targets left of that stack, and never click to dismiss it. A new under-the-point check needs the same exceptions.

96. **In macOS full screen a window point is not a screen point.** A `click` is in window points (`tooling/drive-window.py` adds the window's origin); a `screen` capture is the display. Convert a point read off one, confirm with a capture, and reuse no fixed offset.

97. **On macOS 26 and later, a line under the full-screen title bar is the scroll pocket's**: `NSScrollPocket`'s hard edge ignores the window's separator settings. `HideTitlebarPocketSeparators` turns its private `allowsSeparator` off (patch 0071); look at the pocket before a separator view.

98. **On Windows `ui::test::EventGenerator` types the letter of every key it presses, Ctrl held or not**, a `WM_CHAR` that a `views::Textfield` takes as text. Press a Ctrl chord into a focused field by dispatching a `ui::KeyEvent` down and up through `Dispatch`.

99. **Unit tests on mock time time out when their leg runs from a scheduled task at the default priority, and pass over SSH**: priority 7 lowers the processes' disk and memory priority, which `PriorityClass` (trap 67) does not change, and `FastForwardBy` waits on databases opening on that disk. After `schtasks /Create`: `$t = Get-ScheduledTask -TaskName <name>; $t.Settings.Priority = 4; Set-ScheduledTask -InputObject $t`.

100. **A test binary still running from an output directory makes the next link into it fail.** Same as trap 70.
101. **A theme change rebuilds the Space chips, so a test cannot hold them across one**: the Space tint and a page colour arrive a turn later and rebuild the switcher, freeing a raw pointer held across the wait. Track chips with `views::ViewTracker`; take them again on `OnViewThemeChanged`.

102. **A drag that sends every move before any layout passes where a person's drag fails.** `TabDropTest::PressAndMove` sends all moves before the window lays out, so a moved row is still drawn where pressed. A drop onto something the drag moves (a folder header, its rail glyph) uses `PointerPressAndMove`, which settles rows between moves. Assert `ShownWhole` first: in a short window or scrolled list a drag aims at stale coordinates.

103. **A slept tab may never answer DevTools, so every wait in a driver needs its own clock.** `tooling\win\drive.ps1` bounds each wait (`Drive-Bounded` for UI Automation and the clipboard; `Invoke-RestMethod -TimeoutSec` does not bound reading the answer) and logs `TIMEOUT` for a call left behind. Every new wait on the browser, on either platform, gets a bound and a log line.

104. **A title reaches the session file only when something writes the entry again.** Chromium writes an entry at its commit, before the title, then only from `NavigationEntryChanged`, later titles at most every 5 seconds (tabs R31). A loaded row shows the live title and hides an empty one in the file: check an unloaded restored row, or decode `Sessions/`.

105. **A quit records every window it closed, and the next launch opens those windows again.** Stedding marks their tabs `stedding.archive.reopens` on that relaunch, and the archive, the command bar, ⇧⌘T and the Recently Closed menus pass over them (archive A13, A15). Start such a check from a new profile.

106. **Expand-on-hover asks where the pointer is, not only the events a test plays.** `SetHoveredForTesting` stands in for the event, the on-strip and frame-active checks and the Windows exit debounce: `true` before the enter and move, `false` before the exit, `std::nullopt` after the last wait. The toggle's hover, the velocity heuristic and the leading edge read `SetPointerForTesting`'s point, else the real pointer. A rail drag turns expand-on-hover off first, or a pointer resting on the rail opens it.

107. **`--enable-automation` changes the browser under test**: no infobar slides, a "controlled by automated test software" bar, no other startup bars, `navigator.webdriver` set. In-process browser tests and `s173-live.ps1` do not pass it; a test of the unanimated path asks for it (`RemoveAllInfoBars(/*animate=*/false)`).

108. **The Mac's context menu draws the title, and a vector icon only where its menu icons are on**: a row's label and icon, never minor text, and vector icons only with `IsMenuSimplificationEnabled()` on macOS 26 or later. So `MarkSpaceItem` puts the words in the Mac's label ("Work · Own session"), in minor text elsewhere: a Space row's label there is not the bare name.

109. **Replacing a tab's contents closes a tab-scoped toast.** A jar rebind and a sleep both replace them, and Chromium then clears tab-scoped toasts as a navigation does: register a toast that must survive window-wide (`AddGlobalScoped`).

110. **App windows come back at start only after a restart or a crash**; otherwise `ShouldRestoreApps` is false and "Continue where you left off" restores none. A `PRE_` step that just ends records the app window's close: end it with `chrome::AttemptRestart()` under a `ScopedRelaunchChromeBrowserOverride` that starts nothing, marking the next step a restart (`AppJarTest`).

111. **On Windows a new page's view reports the old page's background colour**, which Aura copies over until the new page draws: read the content area's solid-colour layer, not `GetBackgroundColor()` (dark pages Dk7).

112. **Test pages on `127.0.0.1` are local tabs**: `stedding::IsLocalPage` counts it as this computer, so the active row wears the tape and a Comfortable row shows a host line (local tabs Lt6). Serve a plain page with `GetURL("a.test", ...)` and `host_resolver()->AddRule("*", "127.0.0.1")`.

113. **Off the Mac a browser test draws nothing unless it asks.** On Aura `BrowserTestBase` adds `--disable-gl-drawing-for-tests` unless the fixture calls `EnablePixelOutput()`, so a read-back is transparent black. Call `EnablePixelOutput()` in the constructor, under `USE_AURA` only: it forces scale 1, and the Mac draws anyway.

114. **Unit tests outside the desktop session on Windows read the system font at the screen's scale**: `unit_tests` skips `base::win::EnableHighDPISupport()`, so the system font and the DPI `gfx::SystemFonts` divides by can disagree (over SSH at 150%, a font-size test fails). Run font-measuring unit tests in the desktop session.

115. **Keys sent to a test window go nowhere once another test has the foreground.** Same as trap 88.

116. **A window that is not in front, or whose first page is not visible, takes no key.** Windows keeps a window launched just after a script's own keys behind the foreground, its pages hidden: `s173-live.ps1` brings it forward and waits up to 60 seconds for DevTools to call the first page visible. Blame a busy machine only once the window is in front.

117. **A Mac copy updated through the real feed opens the default profile**: Sparkle swaps a released copy started with its own `CrProductDirName` for the published bundle, which names the real profile folder, and relaunches it. Quit the installed Stedding first, read the relaunched window, and quit it at once.

118. **A one-off task's window cannot take the foreground**, so `drive.ps1` refuses there. `tooling\win\update-n1.ps1` presses the update pill through UI Automation's Invoke pattern, the Mac's check through `AXPress`: neither needs the pointer or the foreground.

119. **`host_resolver()` rules do not reach the tabs a launch opens**: rules from `SetUpOnMainThread` come after startup opened the command line's addresses as error pages. Map names with `--host-resolver-rules` in `SetUpCommandLine`, and check each page's title, not only its URL, which an error page commits too.

120. **Python's `http.server` resets a burst on the Mac**: its accept queue is five, macOS resets the overflow and Chromium does not retry, leaving a tab on the error page. A live check opening more connections at once serves with `ThreadingHTTPServer` and `request_queue_size = 64`.

121. **On the PC, keys sent while an elevated window is in front are lost, and the modifiers stay down.** Windows drops a script's keys while a higher-integrity window such as Task Manager has the foreground; a Ctrl+Shift+W quit that hands it the foreground loses its key-ups, so the next launch reads Ctrl+W as Ctrl+Shift+W. Close Task Manager before a run, and release stuck modifiers only with an ordinary window in front (`s173-live.ps1`'s `Quit` still sends `ctrl+shift+w`).

122. **Windows takes some chords before the window hears them.** Alt+Escape, Ctrl down or not, sends the foreground window back with no key message. Hot keys come first: the command bar registers Ctrl+Alt+Escape while the extensions chord holds (toolbar T39), and other programs' hot keys win likewise. Ctrl+Alt+F4 and Ctrl+Alt+Space are not Alt+F4 and Alt+Space.

123. **Files copied to the PC with `tar xf` keep their Mac times, and the build may skip them.** Same as trap 83.

124. **A Stedding waiting to install an update stops the Mac's n-1 copies from checking**: Sparkle first looks for an install in progress by the host's bundle id, so a test copy with the real id makes no request and shows no pill. Give a retargeted copy its own `CFBundleIdentifier` (no script does).

125. **`near` and `far` are macros on Windows.** Same as trap 55.

126. **On the Mac, a test window under the machine's resting pointer gets that pointer's events**, sent when a window moves under a still pointer, which a test's drag cannot share. A drag test moves its window clear of the real pointer and fails if the pointer is still inside.

127. **A wait inside a `RunUntil` check never ends, and a settle loop can keep a layout from settling.** `base::test::RunUntil` checks while the loop is idle, so a check that waits (`DrawnRow`, `RowCentre`, `ShownWhole`, `WaitForRowsToSettle`) hangs until the test times out: settle first, and inside the check only lay out and find (`RunScheduledLayout`, `FindDrawnRow`). After a row moves into a nested folder, settle with `WaitForRowsToSettleAtFramePace`, as layouts with no frame between can find the folder at two heights forever. Neither covers a Space switch's slide (spaces B32).

128. **With no monitor on, the PC's console session can run at 1024×768 and the sidebar tests fail**, their windows too small. Check the resolution before the Windows legs (nothing in `tooling/` does); keep a remote-desktop window open, not minimized, and connected (trap 59).

129. **A real-feed check within five minutes of the feed's push sees the old feed**: GitHub serves `updates/appcast*.xml` with `max-age=300`. Wait five minutes after `publish-appcast`, or `curl` the served feed first; the scripts do not wait.

130. **On macOS 27 a waiting notification covers the screen, and only its stack takes the pointer.** Same as trap 95.

131. **A Windows update download at IDLE starves while a UI Automation client reads the window**: polling starved the `BEST_EFFORT` sequence writing the installer, and GitHub reset the stalled stream. Patch 0078 downloads at `net::LOW` and retries within the hour. A screen reader is a UI Automation client too. The cause is not proven whole (S-279).

132. **Retired.** `tooling/capture-windows` takes the largest window from another Space when a full-screen app leaves none on the current one.

133. **Record the window, not the screen.** `screencapture -v -R` and ffmpeg's screen input record the whole display, covering windows included; `tooling/record-window` records the browser's window alone. `tooling/readme/record-demo.sh` uses it and paints back the traffic lights macOS 27 badges; re-measure its scenes after a sidebar layout change.

134. **A rebase that merges cleanly can still drop a dependency, a brace or a number.** Read the end of every merge that kept both sides; trust no enumerator, default or dependency that merged cleanly. Rebase in a sparse worktree so the main checkout keeps building. From M157: a dependency on the removed `//chrome/browser/ui:ui` belongs on `//chrome/browser` (`gn check` lists the includes, S-335; `--fix` makes cycles, so fix by hand); per-tab helpers attach in `TabFeatures`; Stedding's toast ids are 63 to 71, 68 unused; `kUseActionsForBrowserCommands` stays off (patch 0074), or every Stedding command reads as disabled; Chromium pins an extension's toolbar button on install, and pinning it again fails a DCHECK (S-241).

135. **A row hears of a discard before its tab holds the discarded contents**: `TabDataObserver::OnTabDiscarded` runs from the will-discard callback, while `GetContents()` and `WasDiscarded()` still read the old page. Decide the row again after the swap, from a posted task (`TabView::UpdateTabData`, pins H29).

136. **A capture under the resting pointer keeps its hover.** Same as trap 78.

137. **A capture taken while another job loads the Mac shows pages still loading**: page scripts time out and tabs spin at any `--settle`. Take README and site captures on a quiet machine: no `siso`, `autoninja` or test binary, a load under about 25.

138. **`--no-build` runs whatever test binary the output directory holds**, so a stale one passes without the round's newest tests. `tooling/dev test` names each binary older than a file the series changes; compare a sweep's test count with the other configuration's before trusting it.

139. **A shell script edited while it runs can run the wrong lines when it returns**: bash resumes at a byte offset. Edit `tooling/` only while no `tooling/dev` runs, or restore the file byte for byte until it ends.

140. **`tooling/sign-release` empties `dist/signed`, which may hold a Stedding that is running**, breaking it at its next helper. Sign from a worktree of this repository (`git worktree add --detach`, `.stedding-local` copied in), then run `tooling/package-dmg --app <worktree>/dist/signed/stable/Stedding.app` in the main checkout, where `tooling/publish-release` reads `dist/`.

141. **`tooling/dev test` with `STEDDING_TEST_OUT` built `out/release` and ran the other directory's binaries.** Retired: it now builds what it runs. Trap 138 still applies.

142. **A shot is not taken at its step's moment: time a change that lasts under a few seconds from a recording.** `shot` runs `screencapture` and saves a file, so a second shot lands well after its `wait` says. Record the window (`tooling/record-window <pid> out.mov <seconds>`) and read frames with `ffmpeg -ss <t> -frames:v 1`.

143. **On Windows Stedding's own process is `chrome.exe`: never tell Chrome is running by the process name.** Read the profile's lock: `lockfile` in "User Data" on Windows, the `SingletonLock` link on the Mac (which may outlive a crash). The same holds for anything counting or killing processes by name (trap 40).

144. **A round shipped to the PC as a patch must not rewrite files whose content did not change**: a `git checkout` of the last round and an apply of the next give every file of both a new time, and their includers rebuild. Apply the patch to a scratch index (`GIT_INDEX_FILE`, `git apply --cached`) and write out only files whose blob differs from the disk.

145. **Windows browser tests assume a display scale of 1**: at 150% geometry tests read an edge a DIP off from rounding alone. `tooling/dev test` forces scale 1 for a Windows release build's browser legs (`STEDDING_TEST_SCALE=native` keeps the display's); checks and ASan builds run at the display's. Forcing leaves Windows' frame metrics alone (S-458), so a change to window sizes, restore or hit-testing owes a native run. A test needing a list to overflow fills it until it does, not to a fixed count.

146. **gclient refuses a git cache inside its checkout (depot_tools of 2026-11-09).** The cache lives beside it (`$CHROMIUM_ROOT-git-cache`); `tooling/sync-chromium` stops with the commands to move it when it finds the old place. A failed sync is not a synced tree: read the line before "apply" before trusting a series applied after it.

147. **Mac browser tests leave windows in WindowServer, and at about 17,900 it ends the login session**: it restarts, logging the person out and quitting every app, and only logging out lowers the count. `tooling/window-count` reads the count; `tooling/dev` starts a Mac browser leg only under `STEDDING_MAX_WINDOWS`. After a build, sweep or release, `tooling/leftovers --clean` (`tooling\win\leftovers.ps1 -Clean` on the PC) ends leftover processes, servers and mounted images and deletes build logs and temporary files.

148. **A page in no tab strip has none of the tab's helpers.** A tab's `TabFeatures` makes `CoreTabHelper`, the favicon driver and `extensions::TabHelper`; `TabHelpers::AttachTabHelpers` does not. A page outside the strip, such as the peek, makes what it needs (patch 0176), and code observing it assumes none: each missing helper shows only as the next failure.

149. **Xcode's Metal toolchain is a component of its own, and an Xcode update leaves it uninstalled.** ANGLE compiles its Metal shaders through `xcrun metal` (`third_party/angle`, `metal_backend.gni`); since Xcode 26 that toolchain downloads apart, and as incremental builds keep old shaders only a build into an empty `out/` fails (docs/PROJECT-LOG.md, 2026-11-20). `tooling/build-chromium` stops at the start when `xcrun metal` cannot run. The fix is `xcodebuild -downloadComponent MetalToolchain`; meanwhile `STEDDING_METAL_TOOLCHAIN_DIR` names another toolchain's `usr/bin` (such as one an earlier Xcode left mounted under `/private/var/run/com.apple.security.cryptexd/mnt/`), passed to ANGLE as `angle_metal_toolchain_dir`.

150. **A scroll view that scrolls with layers keeps its old size on the compositor's side until the next commit.** `ui::Layer::SetScrollOffset` caps the offset at the compositor's last committed size (crbug.com/40772386), cutting short a scroll made in the step that grew the contents (Y26 on M158: docs/PROJECT-LOG.md, 2026-11-20). Before scrolling a view it just resized, a test calls `ScheduleFullRedraw()` on the widget's compositor and waits in `ui::DrawWaiterForTest::WaitForCommit`. No Stedding code scrolls a sidebar row into view; Chromium's strip scrolls the active tab itself.

151. **`tooling/fold-fix` puts a fix into the commit you name and every commit after it, whatever code the fix uses.** A hunk folded into a patch earlier than the one adding a function, header, field or constant it uses leaves the series unable to compile or link in between, though the tip builds; nothing reports it, as the `series` workflow only applies patches (the 2026-11-22 review's folds left such places: BACKLOG S-580). Fold such a hunk into the patch that adds the code: one run per patch for a file whose hunks belong to several, or `tooling/fold-all` for many files into many patches in one pass (`--propose` writes a first groups file, from the newest patch touching each file). Before folding into an early patch, check each name the hunk uses is in that patch's tree: `git grep -n <name> <commit> -- <dir>` in the checkout. To move a hunk already folded too early, take it out of the patches before its owner alone: `STEDDING_FOLD_UNTIL=<owner> STEDDING_FOLD_FROM=<dir> tooling/fold-fix <early> <file>`, with `<dir>/<file>` the early patch's version without the hunk; the owner and the tip keep their trees (`STEDDING_FOLD_UNTIL_MESSAGE` for the owner's message). A hunk a later patch changes before the owner takes one such run per version.

152. **A chord that closes the window under test can leave its modifiers held for the next browser (Windows).** `Drive-Keys 'ctrl+shift+w'` sends W's, Shift's and Ctrl's key-ups after the window is gone; on 2026-12-10 the browser relaunched next read every key with Ctrl and Shift held (`x` arrived as `ctrl+X`), so TST-6's Alt+2 and Ctrl+T after the relaunch did nothing while Ctrl+L, sent after typed text had released Shift, worked. A fresh browser later still saw Shift held. `Drive-ReleaseModifiers` (drive.ps1) sends the key-ups again once the browser is in front; `s173-live.ps1` calls it after a relaunch and before a fixture's first key. A person's own key-ups are not lost this way.

153. **A `RunUntil` inside another `RunUntil`'s check never returns on the Mac.** The check runs from the message pump's idle observer, and CFRunLoop does not call an observer again while it is still running, so the inner wait's loop never goes idle and times out at the test's limit (measured on 2026-12-10, `SeparatorLabelTest.AFoldersLinesTakeLabels`: a `sample` of the hung test showed the nested `RunUntil` blocked in `mach_msg`). Windows does not show it. Keep waits out of checks: lay out in the check, settle after the wait.

154. **A fixed port in a Linux test must be below 32768.** Linux hands out 32768 to 60999 (`ip_local_port_range`), and `connect()` takes even ports there for its own end (400 of 400 in WSL on 2026-12-10), so a fixed even port in that range can be held by a loopback connection, or for 60 s by its TIME_WAIT, and `EmbeddedTestServer::Start(port)` fails with `ERR_ADDRESS_IN_USE`. The WebDAV restart tests' `Port() + 1` failed the 0.7.9 Linux round so, with its PRE_ step; on Linux their ports are now 20001 to 29000. Windows and macOS hand out from 49152.

155. **An elevated window in front stops the cursor moving (Windows).** Windows keeps a process from driving input into a window of a higher integrity level, so while one is in front, such as Task Manager (it starts elevated) or an elevated console, `SetCursorPos` from a normal process fails and the cursor stays where it was, often over where test windows open (trap 78). `tooling/win/park-cursor.ps1` reads the cursor back and says CURSOR NOT PARKED (exit 2), which fails a `tooling/pc-round` round; minimize the elevated window, which takes an elevated console of its own, and run again.

## The Windows build

Git for Windows runs the bash tooling, PowerShell the rest, with the installed Visual Studio (`DEPOT_TOOLS_WIN_TOOLCHAIN=0`, set by the scripts). Machine paths are variables, never in the repo: `STEDDING_CHROMIUM_SRC` (the checkout's `src`), `STEDDING_DEPOT_TOOLS` when depot_tools is not on `PATH`, and `STEDDING_VPYTHON_ROOT` (trap 34). The bash tooling takes `CHROMIUM_ROOT`, the folder holding `src`, as a POSIX path.

1. `tooling/sync-chromium` moves the checkout to the pin and `tooling/apply-patches` puts the series on it, both before branding, which leaves tracked files modified on purpose (apply refuses uncommitted changes; `tooling/status` counts what else is left). Windows has no git cache: `src` is one commit of the pinned tag, fetched by name as `.github/workflows/series.yml` does, and `gclient sync` uses `--no-history`; `--all-tags` is refused. The disk floors are traps 44 and 45; a milestone move needs more (trap 53).
2. `tooling/apply-branding`, from Git for Windows, before `gn gen`: the BRANDING file, the logos, the Windows icons, and the product name in every locale's tables.
3. `tooling\win\build-until-done.ps1` builds to the end, detached, running `tooling\win\build.ps1` chunk by chunk until the build is done, has failed, is stuck, or the same steps were killed at the end of three chunks (traps 9 and 57); its status is `out\<config>\supervisor.log`, ending in `SUPERVISOR_EXIT=<n>`. `build.ps1` copies `tooling/args/<config>.gn` into the output directory, appends `stedding_version` from `VERSION`, runs `gn gen` and `autoninja`, and logs progress every minute (steps done, compilers, commit charge). `-BudgetMinutes` ends a chunk: exit 2 if it was still moving (a rerun resumes), 3 if no step finished and no compiler ran. `-KeepGoing` is trap 50; `-Jobs`, traps 54 and 74. Alone, `build.ps1` builds `win-release`'s `chrome` and `mini_installer`; the supervisor adds `unit_tests` and `stedding_browser_tests`, the targets of `win-checks` (DCHECKs and the dangling-pointer detector), `win-asan` and `win-debug` (`docs/ARCHITECTURE.md`, "Build configurations"). Off the Mac, `stedding_browser_tests` depends on `//chrome:packed_resources` (patch 0070), so its build repacks `resources.pak` and the locale paks and the tests read that build's pages (S-213). A browser or test binary running from the output directory blocks the build or its link (traps 70, 100).
4. `tooling/dev test all --no-build` (or one feature) runs the same filters against `out/win-release`. `tooling/dev test browser --no-build` runs `stedding_browser_tests` in two legs through `timeout` (traps 56, 88): two at a time (`STEDDING_BROWSER_JOBS`, default 2 here and 4 on the Mac), then the serial list one at a time; the default cap is 900 seconds. For a sanitizer build set `STEDDING_TEST_OUT=win-checks` or `win-asan`: the run-time flags are set for you, and findings print through `tooling/digest-sanitizer`. `STEDDING_TEST_LOG=<path>` keeps the raw output, one file per binary, emptied when a run starts. Every failed test runs again alone (`STEDDING_RERUN_ALONE`). A browser suite under ASan takes over an hour: `STEDDING_TEST_BUDGET_S=18000`, as the release gate sets. Run ASan builds at 10 jobs; more ran the PC out of memory. The session must be connected (trap 59).
   From the Mac, `tooling/pc-round` runs a fix round on the PC: it gives the PC's Chromium files the Mac's uncommitted content (only files that differ, so each machine keeps its branding), builds the test binaries, runs the new tests `--repeat` times (two at a time, the serial list alone) plus `--suites` once, and prints each failure's first lines. A PC at another series commit is first moved to the Mac's (a bundle and `git reset --mixed`, its files untouched). `--only` sends some paths, so work in progress stays on the Mac. The PC's paths are in `.stedding-local` (`tooling/pc-round --help`).
5. Looking and driving, with the scripts in `tooling\win\`:
   - `capture.ps1` captures the window with neither focus nor input (trap 36).
   - `cdp.ps1` runs JavaScript in a page over the DevTools websocket, and can screenshot that page.
   - `uia-dump.ps1` lists every accessible view with its name and bounds (trap 37).
   - `hit-test.ps1` asks what the frame answers at each row, with no input.
   - `drive.ps1` uses the real pointer and keyboard, takes window-only screenshots, and reads rows by UI Automation and the visible page by DevTools; its guards are trap 27. Ask the operator once first.
   - `package-installer.ps1` writes the release installer into `dist/`.
   - `tooling/publish-release`, from Git for Windows, publishes that installer beside the Mac's DMG (ADR 0018).

## The Linux build

Linux ships beside the Mac and Windows (ADR 0039; which machine does what, and when:
`docs/PLATFORMS.md`). It is built in WSL2 on the Windows PC (Ubuntu 24.04; the checkout shallow,
as on Windows, on the distro's own ext4 disk, never `/mnt/c`) with the Mac's bash tooling; its
real screen is a Hyper-V VM on the same PC. Linux-only code is patch 0210.

1. **WSL.** Over SSH the inbox `wsl --install` claims WSL is not installed and does nothing:
   install Microsoft's signed MSI from the WSL releases on GitHub (`msiexec /i <msi> /qn /norestart`;
   no reboot once Virtual Machine Platform is on), then
   `wsl --install -d Ubuntu-24.04 --no-launch --web-download`. `%USERPROFILE%\.wslconfig`:
   `[wsl2] memory=48GB swap=32GB processors=32`, `[experimental] autoMemoryReclaim=gradual sparseVhd=true`.
   In the distro, as root: a user with passwordless sudo; `/etc/wsl.conf` with `systemd=true`,
   that user as `default`, `appendWindowsPath=false`; and `Acquire::ForceIPv4 "true";` in
   `/etc/apt/apt.conf.d/99force-ipv4` (there is no IPv6 route, and apt stalls on it).
2. **Keep it up.** Closing an SSH session ends its processes, `setsid nohup` jobs included
   (2026-12-02, git history), so a one-off task in the signed-in session holds the
   distro: `tooling\win\run-in-session.ps1 -Script <keepalive.sh>`, the script
   `exec "/c/Program Files/WSL/wsl.exe" -d Ubuntu-24.04 -- sleep infinity` (16 h limit; start
   it again after `wsl --shutdown` or a reboot). A long job is a one-off task of its own there,
   a Git-bash script running
   `MSYS_NO_PATHCONV=1 "/c/Program Files/WSL/wsl.exe" -d Ubuntu-24.04 -u <user> -- bash -l <job script>`
   (without `MSYS_NO_PATHCONV`, Git's bash turns the Linux path into a Windows one). Over SSH
   the shell is PowerShell: send a script as base64,
   `wsl -d Ubuntu-24.04 -- bash -c 'echo <base64> | base64 -d | bash -l'`.
3. **The checkout.** In the distro: `git clone` this repository, `tooling/bootstrap-depot-tools`,
   `tooling/sync-chromium` (about ten minutes and 29 GB),
   `sudo src/build/install-build-deps.sh --no-prompt --no-syms --no-arm --no-android --no-chromeos-fonts --no-nacl`,
   `sudo apt-get install fonts-noto-color-emoji apt-utils createrepo-c rpm qemu-utils cloud-image-utils`
   (without an emoji font the Spaces' icons are empty boxes), `tooling/apply-patches`,
   `tooling/apply-branding`.
4. **Build.** `tooling/build-chromium linux-release chrome unit_tests stedding_browser_tests --budget 0`.
   The first build was 67,151 steps, 2 h 28 min, 11 GB; an incremental one of a few files, 30
   to 60 s. The job count follows WSL's available memory (`STEDDING_LINUX_JOBS` sets it).
   `chrome/VERSION` carries the product's version (BACKLOG S-72), as on Windows. From 0.7.8
   every release also carries ARM64 (ADR 0041): once, Chromium's arm64 sysroot
   (`build/linux/sysroot_scripts/install-sysroot.py --arch=arm64` in the checkout), then
   `tooling/build-chromium linux-arm64-release chrome --budget 0`, cross-compiled into
   `out/linux-arm64-release` from the same tree (143 minutes incremental on 2026-12-05).
   Nothing here runs it: its suites and its real screen are GitHub's ARM runners (S-604).
5. **Tests.** `tooling/dev test unit --no-build`, `tooling/dev test browser --no-build`. Each
   binary runs under Chromium's `testing/xvfb.py` (Xvfb and openbox, through depot_tools'
   `vpython3`) on a 1600×1000 screen (`tooling/linux/xvfb-run.py`, `STEDDING_XVFB_WHD`), so no
   test window reaches a real screen; `STEDDING_TEST_DISPLAY=native` uses `$DISPLAY`. Five
   browser tests read the screen's size; 1600×1000 suits all five (BACKLOG S-216). Linux takes
   Windows' serial list (one window manager gives the focus) plus its own (`tooling/dev`). A
   browser leg needs `STEDDING_TEST_BUDGET_S=10800`, beyond the 900-second cap; the whole suite
   took about 15 minutes, six at a time.
6. **The VM** (Hyper-V on, which took one reboot of the PC: docs/PROJECT-LOG.md, 2026-12-01). In
   WSL, `tooling/linux/vm-image.sh /mnt/c/HyperV/stedding-linux <public key files>` writes a 64 GB
   disk from Ubuntu's checked cloud image and a cloud-init seed; then, elevated on Windows,
   `tooling\win\linux-vm.ps1 -Dir C:\HyperV\stedding-linux`. The first boot installs GNOME
   (about ten minutes) and restarts into it, signed in, on X11 at 1920×1080. The VM is
   `stedding-linux.mshome.net` from the PC, `ssh -J <pc> <user>@stedding-linux.mshome.net` from
   the Mac; WSL cannot reach it (two NAT networks), so files go through `C:` and the PC's `scp`.
   `tooling/linux/vm-states.sh` captures the installed package in ten states for the visual
   review, and `tooling/linux/vm-buttons.sh` the window's buttons under three GTK button
   layouts, four states each (linux X6). A capture is one window by its X11 id:
   `xwininfo -root -tree`, the window whose `_NET_WM_PID` is the browser's,
   `import -window <id>`. When the VM does not answer, Hyper-V's
   `GetVirtualSystemThumbnailImage` shows its console without a window or input.
7. **Packages and repositories.** `tooling/linux/package.sh` makes the `.deb` and `.rpm`
   (about 136 MB each) and the tarball of the `.deb`'s files (ADR 0040; its `xz -9` takes about
   seven minutes beside a build). `tooling/linux/package.sh --arm64` makes the ARM64 set from
   `out/linux-arm64-release` into the same `dist/linux`: `stedding-stable_*_arm64.deb`,
   `stedding-stable-*.aarch64.rpm`, `stedding-<version>-linux-arm64.tar.xz` and
   `stedding-<version>-aarch64.AppImage`; each run replaces its own architecture's files and
   keeps the other's. `tooling/linux/repo.sh`, after both, signs every `.rpm`, tarball and
   AppImage and makes the signed flat apt repository in `dist/linux/apt/` (both `.deb`s,
   `Architectures: amd64 arm64`), dnf's `updates/rpm/x86_64/repodata` and
   `updates/rpm/aarch64/repodata` (the aarch64 package's repository file reads the second),
   and `updates/linux/stedding.asc`; without the ARM64 set it indexes x86_64 alone and says
   so. The key is
   `tooling/linux/signing-key.sh`'s, on the PC in WSL under `~/.stedding/linux-signing` with its
   passphrase DPAPI-protected, backed up on the release Mac in `~/.stedding/linux-signing/` with
   its passphrase in the login Keychain ("Stedding Linux signing key passphrase"). `repo.sh`
   reads the passphrase through Windows (`powershell.exe`), which a detached process
   (`setsid nohup`) cannot reach ("UtilAcceptVsock: accept4 failed"): run it in the foreground
   of a WSL session. Before publishing, check on the VM: copy `dist/linux/apt` there, add it as
   a `file:` source with the key, `apt install stedding-stable`, launch, and upgrade from the
   previous release's package. The tarball, unpacked in the VM's home folder, must stop at start
   until `chrome-sandbox` is setuid root, then start and load a page (a locked keyring holds
   pages at its prompt; a test profile takes `--password-store=basic`). The AppImage
   (`package.sh` needs AppImage's tools in `~/appimage-tools` and `zsyncmake`, the `zsync`
   package; `--arm64` also needs `runtime-aarch64` from AppImage/type2-runtime beside
   `runtime-x86_64`) must refuse with its dialog and exit 1 on the VM's Ubuntu, and start in
   WSL with `APPIMAGE_EXTRACT_AND_RUN=1` under Xvfb, its renderers in a user namespace of their
   own. The VM and WSL are x86_64, so none of the ARM64 files is tried here. The Flatpak: `tooling/linux/flatpak.sh build` after `repo.sh`, in the foreground of a WSL
   session (it signs through `signing-key.sh with-agent`, which reads the passphrase through
   Windows). It needs flatpak, flatpak-builder and, in the user installation, Flathub's
   `org.freedesktop.Platform`, `org.freedesktop.Sdk` (it builds zypak) and
   `org.chromium.Chromium.BaseApp` (25.08). If dl.flathub.org's `flathub.flatpakrepo` loops on redirects, add the remote from
   `https://dl.flathub.org/repo/flathub.gpg` and `https://dl.flathub.org/repo/` instead. When a
   runtime's static delta answers 503 (the Sdk did for hours on 2026-12-04), install it with
   `--no-static-deltas`. Then `tooling/linux/flatpak.sh build --arch aarch64` adds the ARM64
   build to the same repository, from the arm64 tarball, by running the aarch64 Sdk through
   qemu-user: it needs `qemu-user-static` (its `qemu-aarch64` binfmt entry enabled with the F
   flag, which systemd registers when WSL starts) and the same three runtimes for aarch64
   (`flatpak install --user --arch=aarch64 flathub <name>//25.08`); the script checks both
   before it builds. Check
   the x86_64 build on the VM: `flatpak install --user` from a local `.flatpakref` pointing at the built
   repository, start it, load a page, and update from the previous version's commit.
8. **Publishing.** After `tooling/publish-release` has made `v<VERSION>`, copy the WSL clone's
   `dist/linux` to the Mac (through `C:` and `scp`) and run `tooling/linux/publish.sh <dir>`
   there (`--check` first; it checks the tarballs' and the AppImages' `.asc` too, and that an
   ARM64 set, when there is one, is whole and in the apt repository and `SHA256SUMS`; it
   uploads both architectures' files and both `.deb`s), then, with the
   WSL clone's `~/stedding-flatpak` copied over the same way (both architectures built into it), `tooling/linux/flatpak.sh publish
   <dir>` with `STEDDING_FLATPAK_REMOTE` set to the R2 bucket's rclone destination. The PC's Git
   Bash cannot: its gpg fails the InRelease check, and the WSL path is no directory there
   (docs/PROJECT-LOG.md, 2026-12-02). Then commit `updates/rpm` and `updates/linux` from the WSL
   clone to `main`. `publish.sh` checks the apt repository as apt will (Release's hashes, both
   signatures by the key in `updates/linux/stedding.asc`) before uploading anything, uploads the
   new `.deb`s, the index and the signed Release files in that order, and only then removes the
   old ones, so an installed copy never finds the repository half gone. Rerun a run stopped
   part way.

On WSLg the custom frame is off (Chromium does not know its window manager) and the window
has no buttons; on GNOME they sit on the address row (linux X6). What Linux still lacks is
`BACKLOG.md` S-216.

## Open items

Everything open is `BACKLOG.md`, in priority order; `PLAN.md` holds the owner's standing decisions and when an item is done. This file keeps no list of its own. What was built is `docs/PROJECT-LOG.md`. The current release's notes are in `docs/release-notes/`; every release's are on the [Releases page](https://github.com/ysalitrynskyi/stedding-browser/releases).

## The updater (Mac)

Sparkle 2 (ADR 0022, `docs/features/updates.md`).

- `tooling/fetch-sparkle` puts Sparkle 2.10.1 in the checkout at `third_party/stedding_sparkle/` (gitignored), with a `README.chromium` for the credits page; `tooling/build-chromium` runs it on every Mac build and sets `stedding_sparkle = true`, without which a build has no updater.
- The feed URL and the EdDSA public key are in `chrome/app/app-Info.plist`; the feed is `updates/appcast.xml` on `main`, served from GitHub. `build/apple/tweak_info_plist.py` writes `CFBundleVersion` from `VERSION` (Up11).
- Only a team-signed bundle starts the updater, so the ad hoc `out/release/Stedding.app` never replaces itself; tests pass `--test-type` and use `stedding::FakeAppUpdater`.
- The private key is in the release Mac's login keychain under the account `stedding` (`generate_keys --account stedding`) and in an offline backup, never in the repository. Without it no installed copy can be offered an update, and a new key reaches people only in a release they install by hand (ADR 0022).
- Offering a release is `tooling/publish-appcast` after `tooling/publish-release` ("Release channel").

With automatic updates on, a launch checks ten seconds in when the last check is over an hour old, then every six hours while the browser runs (Up1, patch 0078).

The local n-1 check, before a release that changes the updater or its feed: sign two copies of one `out/release` build with the Developer ID (`STEDDING_SIGN_IDENTITY`) via `tooling/sign-release release --development` (it calls `sign_chrome.py --development --notarize none`), the older with a lower `CFBundleVersion`. Only the Developer ID will do: an Apple Development identity makes macOS ask for the "Stedding Safe Storage" key, and a relaunch without `--use-mock-keychain` waits on it (`docs/ARCHITECTURE.md`). Before signing, set three keys in each copy's `Info.plist` (a build has only `SUFeedURL`): `SUFeedURL` to a local server (`http://127.0.0.1:<port>/appcast.xml`, which `NSAllowsArbitraryLoads` allows), `CrProductDirName` to a test folder that the relaunched copy keeps, and `SUDefaultsDomain` to a test domain, keeping Sparkle's keys off the real app. Put a `First Run` file in the test folder: an empty or missing folder is filled from `~/Library/Application Support/Chromium` when that holds a Stedding profile (a Chromium profile is left alone, windows N8), and an unfilled folder without the file is a first run that restores no tabs. Put the newer copy in a DMG signed with `sign_update`, write the feed with `tooling/appcast.py write --url ...`, sign it, and serve both with `python3 -m http.server`. Run the older copy from a folder of its own: it fetches the feed and the image, the sidebar shows the pill, and `AXPress` (no pointer) or a quit installs the newer copy in place; the relaunch has the newer `CFBundleVersion`, and the test profile's tabs come back.

Both copies share the real app's defaults domain (`dev.stedding.Stedding`, from `branding/BRANDING`), where Chromium writes `LastRunAppBundlePath` and the migration its decision: export it before; afterwards delete it and import the export (`defaults import` alone keeps the test's keys), stop both copies, delete the test profile and its cache, and `defaults delete` the test domain.

Before a release that moves the pin or changes the updater, run the same check from the release people have installed: take its app out of its DMG, change the same three keys, and re-sign only the outer bundle with the same Developer ID:

```
codesign --force --sign <identity> --options runtime,library,restrict,kill --timestamp=none --preserve-metadata=identifier,entitlements,requirements
```

Nested code keeps the release's signatures. `--options` has to name the release's flags: once `--options` is given, `--preserve-metadata=flags` does not keep them. The newer copy is the new build, signed as above, with the next release's `CFBundleVersion`. Start the older copy with `--no-first-run` and seed `Default/Preferences` with `{"stedding":{"welcome":{"shown":true}}}` so the relaunch skips the welcome flow; a profile with no engine recorded can still open Chromium's search-engine chooser over the window (trap 76).

## The updater (Windows)

The browser's own updater (ADR 0023; its key, ADR 0026; `docs/features/updates.md` Up14–Up22).

- `chrome/browser/ui/stedding/app_updater_win.cc` is `stedding::AppUpdater` on Windows, started from `ChromeBrowserMainPartsWin::PostProfileInit`. `update_feed.cc` checks the feed's and the installer's Ed25519 signatures and picks the item, through the sandboxed XML parser; the feed URL and the public key are constants in `update_feed.h`. The feed is `updates/appcast-windows.xml` on `main`.
- The version: `tooling/win/build.ps1` writes it into the checkout's `chrome/VERSION` before `gn gen` (S-72) as `<milestone>.<100 × major + minor>.<patch>.<beta>`, 999 for a release, the milestone being the pin's: 0.6.1 on M157 is `157.6.1.999`. Chromium's own version stays on the next line, `CHROMIUM_VERSION`, which `version_info::GetChromiumVersionNumber()` returns for the user agent, the client hints, the Web Store, the component updaters and About. The file shows as modified, like the branding; `git checkout -- chrome/VERSION` restores Chromium's, as `tooling/sync-chromium` does before a sync. An unchanged version rebuilds nothing; a change rebuilds what includes the version headers.
- Only a copy the installer put in `%LOCALAPPDATA%\Stedding\Application` starts the updater (Up21), not `out\win-release\chrome.exe` or a test.
- The installer runs hidden, with `--do-not-launch-chrome --verbose-logging --log-file=...`. Chromium's in-use update leaves `new_chrome.exe` and the rename command in `HKCU\Software\Stedding`; `chrome::AttemptRestart`, or any quit, swaps it in (`chrome/browser/first_run/upgrade_util_win.cc`). `InstallerError` in that key is the installer's status: 30 is `IN_USE_UPDATED`, 31 `SAME_VERSION_REPAIR_FAILED` (`chrome/installer/util/util_constants.h`; trap 62).
- The private key is on the Windows release PC at `%USERPROFILE%\.stedding\update-key`, encrypted, its passphrase under DPAPI; `tooling/win/update-key.ps1 -Create` refuses to replace one, and `-Backup <folder>` writes its offline backup. Without the key no installed Windows copy can be offered an update.
- Offering a release is `tooling/win/publish-appcast.ps1` after `tooling/publish-release`.

The schedule matches the Mac's (Up14, patch 0078). `--stedding-update-feed` points a copy at a test feed, still checked with the same key; plain http is allowed only for that feed, and only to this computer.

The local n-1 check is `tooling\win\update-n1.ps1`. Build A at one `VERSION` and B at the next, packaging each with `tooling\win\package-installer.ps1`. Install A over the installed copy with `tooling\win\test-installer.ps1 -Mode upgrade` from a one-off task, and read the registry from that task: an MSIX-packaged app's shell sees a virtualised copy with no `pv` and no uninstall entry (trap 40). Write B's feed with `tooling\win\publish-appcast.ps1 -Installer <B> -Feed <dir>\appcast-windows.xml -Url http://127.0.0.1:<port>/<B's name>`, put B's installer in that folder, and run `update-n1.ps1 -Feed <dir>` in the signed-in user's session: it serves the folder, launches the installed A on a scratch profile with `--stedding-update-feed`, `--no-first-run` and the welcome already shown, and presses the pill through UI Automation (trap 118). The log ends in `N1_DONE`; About and `HKCU\Software\Stedding`'s `pv` should then show B's version, and `new_chrome.exe` be gone. `-TwoWindowPins` also checks the first launch's merge of each window's pins into the profile's store (ADR 0035, windows G19): before the update two windows of A pin pages with Ctrl+D, one address in both; after the restart each window must show the three pins once (`PINS_MERGED`), and the closed profile's `stedding.pins.store` one record each (`STORE_MERGED`). It presses keys, so it needs a connected session with nobody at the keyboard (trap 59).

## Release channel

Releases are GitHub Releases. `tooling/publish-release` creates one as the repository's latest, shown on the repository page and at `/releases/latest`; `--prerelease` marks a test release instead. `gh release list` names the latest; `tooling/dev status`, the pin and the patches. `VERSION` names the latest release, so a release starts by bumping it; the tag is `v` plus `VERSION`. macOS, Windows and Linux ship (ADR 0039). Installed copies update from the feeds in `updates/`, served from GitHub (Sparkle on the Mac, Stedding's updater on Windows), and Linux through its package system ("The Linux build", step 7); the site is not on that path (ADR 0014).

The Mac image is a DMG: the app is signed with the Developer ID and notarized, and `tooling/package-dmg` signs, notarizes and staples the image when that app is notarized and `STEDDING_SIGN_IDENTITY` and `STEDDING_NOTARY_ARGS` are set (`STEDDING_DMG_UNSIGNED=1` leaves it unsigned). The Windows installer is unsigned (S-56). Each file has its sha256 beside it.

On the Mac, from the repo root, with a clean tree: bump `VERSION`; run `tooling/dev build release chrome chrome/installer/mac:mac` (the About line is `stedding_version`; the second target is the signer's packaging directory); empty `dist/`; run `tooling/sign-release release` (`--check` first; it signs, notarizes and staples into `dist/signed/stable/Stedding.app`), `tooling/verify-build --app dist/signed/stable/Stedding.app`, then `tooling/package-dmg release --app dist/signed/stable/Stedding.app`, which writes `dist/Stedding-<VERSION>-arm64.dmg` and its `.sha256`. Run `syspolicy_check distribution` on that app, paste the checksum into `docs/release-notes/v<VERSION>.md`, commit, and push. Then `tooling/publish-release --check` and `tooling/publish-release`, and try the release the way a user gets it (trap 47). Then offer it: `tooling/publish-appcast --check`, then `tooling/publish-appcast --push` on the operator's yes for that release (ADR 0022), which signs the image, writes and signs `updates/appcast.xml`, and commits it. Fetch the feed from its raw.githubusercontent.com URL: it should match the commit, `sign_update --account stedding --verify` should pass, and the image downloaded from the release should match the feed's `edSignature` (`sign_update --verify <image> <signature>`).

`publish-release` refuses to run until this commit is on the remote, and pins the tag with `--target`, so push the commit first; it then fetches the tag GitHub created. It takes the image named for this `VERSION` and no other (`package-dmg` names it so and warns about any other image left in `dist/`), checks the sha256 against the file beside the image and the release notes, and checks the image's `.build` record: built for this `VERSION` with the platform's shipping configuration from this commit's series, the app not signed for development ([ADR 0044](decisions/0044-the-configuration-that-ships.md)). Once the release is out, it deletes from `dist/` earlier releases' images that a GitHub release carries, keeping this release's (`publish-appcast` signs it next) and any no release carries. The notes must name the pinned Chromium version (`Chromium <CHROMIUM_TAG>`, the tag in `tooling/chromium-version`) before any other: the website reads the first one from the release body, and its build fails without one.

Windows joins the same release from the PC. `tooling/win/release-gate.sh <version> <previous>`, started in the signed-in user's session with `tooling\win\run-in-session.ps1 -Script tooling\win\release-gate.sh -Arguments '<version> <previous>'`, runs all of it, the shipping evidence first: the `win-release` build and its suites, `package-installer.ps1`, `installer-gate.ps1` (the previous release updated by its own updater with pins in two windows, then the installer's cycle), the acceptance parts (with the operator's yes; else `--no-drive`), then the DCHECK build and its suites, then the ASan build and its suites. A sanitizer build after a wide change can take hours (a cold `win-asan` build was still going after three on 2026-12-04), so it comes last and never holds up the rest. Its log, `%TEMP%\stedding-gate\gate-<version>.log`, ends in `GATE_DONE`. Use the installed build as release checklist item 13 says (`docs/ROADMAP.md#release-checklist`). Paste the checksum under *Windows* in the notes, commit, push, and run `tooling/publish-release` from Git for Windows. Whichever platform publishes first creates the release; the other uploads into it, and the notes are refreshed (ADR 0018). Then the Windows feed, on the PC after `git pull`: `tooling\win\publish-appcast.ps1 -Check`, then `-Push` on the operator's yes (ADR 0023). Push one feed at a time; both are commits to `main`. From 0.7.8 the release also carries the ARM64 installer (ADR 0041): `package-installer.ps1 -Arch arm64` packs `win-arm64-release`'s as `dist\Stedding-<VERSION>-win-arm64.exe`, its checksum goes under *Windows* beside the x64 one, `publish-release` uploads both, and `publish-appcast.ps1 -Arch arm64`, a run of its own once the ARM check on GitHub's ARM runner has passed, writes its `windows-arm64` item, keeping the x64 one. `release-gate.sh` builds `win-arm64-release` and packs its installer after the acceptance parts (`--no-arm` skips it; its marker is `ARM_DONE`). The ARM check (ADR 0041 point 4) is `.github/workflows/arm.yml` in its `check` mode, on the files of a side release, `tooling/publish-side arm-check <version>`: an earlier ARM installer and `.deb` (a build of the same tree with VERSION set to `<version>-beta.1`), the release's installer, a copy of the Windows feed written by `publish-appcast.ps1 -Arch arm64 -Installer <the release's> -Feed <dir>\appcast-windows.xml -Url http://127.0.0.1:8766/Stedding-side-arm-check-<version>-win-arm64.exe`, and a copy of the apt repository made by `tooling/linux/repo.sh` in a scratch clone; the workflow's header names each file. Only after it passes do the ARM items go into the feed and the Linux repositories. A beta's check is Windows alone, Linux having no beta channel (ADR 0042): the side release holds the previous release's own ARM64 installer as `-from-win-arm64.exe`, the beta's installer and the feed copy, which `publish-appcast.ps1` writes on the beta channel; the workflow turns on "Get beta versions" in the earlier copy before it starts and skips the Linux job.

A newer Windows build installs over an older one as an ordinary upgrade, even on the same Chromium milestone (patch 0073, S-72); an installer of the installed version repairs, with Stedding closed (trap 62). A browser suite started over SSH fails (traps 67, 68).

**A release for one platform** (ADR 0042). A fix that cannot wait goes out alone with the next patch number; the platforms it skips take the number after it. The Mac or Windows alone: `tooling/publish-release` from that machine, and the other one does not join. Linux alone: on the Mac, `tooling/publish-release --linux-only` makes the release from its notes (which must name no DMG or installer), then `tooling/linux/publish.sh <dist/linux>` adds Linux's files and updates its repositories. The feeds are not touched; the site shows each platform's newest release and Homebrew moves only with a Mac image.

**Side releases.** An ARM build (Windows or Linux) or a test build is a side release (ADR 0031): `tooling/publish-side`, never `publish-release`. It reaches no feed and none of the places below, except that the site shows the newest ARM test build of each platform in a "Test builds" card of its own (ADR 0031, amendment of 2026-12-04). A test item put in a feed, even for a moment, makes the Windows updater refuse every later feed on the copies that saw it.

**After a release.** Every place that names the release:

| Where | What follows the release | By hand |
|---|---|---|
| GitHub Releases | `tooling/publish-release` | |
| README, Download ("The newest release is ...") | written in the release commit; `publish-release` refuses a README that does not name the release | |
| The feeds (`updates/appcast.xml`, `updates/appcast-windows.xml`) | `tooling/publish-appcast --push` and `tooling\win\publish-appcast.ps1 -Push`, each on the operator's yes | |
| stedding.dev | its Rebuild workflow reads GitHub's latest release, and older main releases for a platform that one lacks (ADR 0031: of the side releases, it reads only the ARM test builds, for their own card); `publish-release`, `tooling/linux/publish.sh`, `flatpak.sh publish` and `publish-side` start it, and it runs every six hours | `gh workflow run rebuild.yml -R ysalitrynskyi/stedding.dev` |
| stedding.dev's page after an update (`/thanks/updated/`) | what the release brought, each change with a capture and where its setting is: an entry in that repository's `src/data/whats-new.mjs` and its captures in `assets/whats-new/<tag>/`, pushed before the release; `publish-release` refuses a tag without one (decided 2026-11-02, as the release notes do not reach most people who update) | the captures, from the release's own build, light, window only (that repository's `README.md`, "What's new after an update") |
| The Linux repositories (the rolling `linux-apt` release; `updates/rpm` on `main`) | `tooling/linux/publish.sh` on the Mac, then a commit of `updates/rpm` and `updates/linux` ("The Linux build", step 8) | an apt upgrade on the VM from the previous release's package, through GitHub |
| The Homebrew cask (`ysalitrynskyi/homebrew-stedding`, `Casks/stedding.rb`) | its Bump workflow reads the release marked latest and the DMG's `.sha256`; `publish-release` starts it once the Mac image is in, and it runs every six hours. A release with no Mac image yet changes nothing | `gh workflow run bump.yml -R ysalitrynskyi/homebrew-stedding` |
| byearc.com's Stedding page (`/browsers/stedding`): an independent comparison of Arc replacements; its "like Arc" figure is weighted Arc parity (`/how-we-score`: Yes 1, Partial ½, No 0, rows weighted ×2, ×1, ×½ or ×¼) | nothing: its owner edits it by hand, from suggestions and from reading the releases, citing this repository's lines pinned to a commit | one suggestion per row the release changed, at `/browsers/stedding/update`, signed in with the maintainer's account (ask the operator): "New feature or release" for what shipped (Latest version every time; Platforms, Status or a feature row when the release changes them), "Something is wrong" for a value that was already wrong; 20 to 2,000 characters saying what the page says, what it should say and since which version, with rows judged by `/how-we-score`'s "counts as partial" column; one https source, pinned to a commit or the release's tag. Sent ones are listed with their review state on that page |

byearc's rows short of full, and the work that raises each: Split View, two panes only (S-632); Boosts (S-633); DRM streaming (S-270, on Google); Passkeys, no system keychain (S-239, on Apple); Swipe between Spaces, a touchpad swipe on Windows and Linux not yet tried there; Mobile app (not planned). Sync is a Yes by its rule (automatic, Spaces, pins and settings), not a Partial: if the page still says Partial, suggest it again with `docs/features/sidebar-file.md` Sf12, Sf13, Sf36 and Sf58. When one of these ships, its suggestion goes with the release's. Its forum (`/browsers/stedding/forum`) is where its readers post wishes and bugs for Stedding: read it with the GitHub issues, and answer there only when the operator says so.

Then nothing of the release's builds, tests and checks is left running or on disk: `tooling/leftovers --clean` on the Mac and `tooling\win\leftovers.ps1 -Clean` on the PC both end with "nothing left over" (trap 147).

Within the hour, the home page's download section should name the release, and this should carry its version:

```
gh api repos/ysalitrynskyi/homebrew-stedding/contents/Casks/stedding.rb --jq .content | base64 -d
```

The cask depends on the image's name (`Stedding-<version>-arm64.dmg`) and the `.sha256` beside it: a change to either is a change to `Casks/stedding.rb` in the same round.

When what a user installs changes (a new platform, a requirement, a file name, an install step), change every place that tells them, together: `README.md` (Download), `docs/INSTALL.md`, `docs/FAQ.md`, the cask (`depends_on`, `url`, `zap`), and on stedding.dev the download section (`src/pages/index.astro`), `content/copy.md`, `public/llms.txt`, the press kit's Platforms line and `/arc/`. Homebrew installs with `brew install --cask ysalitrynskyi/stedding/stedding`; the README, `docs/INSTALL.md` and the site's download notes say so.

**Release at least every five weeks, on a pin whose build date moves.** Chromium stops applying its built-in list of HTTPS-only sites once the build is 70 days old: `TransportSecurityState::IsBuildTimely()` in `net/http/transport_security_state.cc` is `(base::Time::Now() - build_time).InDays() < 70`, after which `GetStaticSTSState()` returns false. The date is the pin's commit, not the day of the build (`build/compute_build_timestamp.py` reads `build/util/LASTCHANGE.committime`), rounded down, since this is not an official build (S-168), to 05:00 UTC on the first Sunday of its month or of the month before. Read it from `out/<config>/gen/base/generated_build_date.h` rather than working it out; the list lapses 70 days after it.
