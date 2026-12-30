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

Read the traps for what you are doing, not the whole list. Retired: 10, 18, 28, 132, 141. Pointers to a fuller trap: 11, 15, 74, 79, 100, 115, 123, 125, 130, 136.

| You are doing | Traps |
|---|---|
| Building; build failures; rebuild cost | 1, 9, 13, 14, 16, 19, 21, 23, 54, 57, 70, 73, 74, 83, 90, 100, 123, 144, 149, 156, 157 |
| Syncing, moving the pin, disk, leftovers | 16, 44, 45, 53, 146, 147 |
| Folding, porting, editing the series and the tooling | 5, 13, 17, 22, 44, 50, 51, 89, 92, 134, 139, 151 |
| Writing views and layout code | 6, 8, 20, 24, 25, 26, 33, 35, 41, 42, 43, 60, 72, 75, 92, 101, 108, 109, 135, 148 |
| Platform and Chromium behaviour to know | 25, 32, 38, 39, 42, 48, 55, 97, 104, 105, 107, 108, 109, 110, 111, 122, 125, 135, 148, 150 |
| Writing tests | 2, 26, 46, 52, 55, 68, 79, 81, 84, 86, 88, 98, 102, 106, 110, 111, 112, 113, 119, 120, 126, 127, 150, 153, 154 |
| Running tests and reading results | 4, 31, 46, 51, 56, 58, 59, 60, 66, 67, 69, 72, 77, 78, 80, 87, 88, 91, 99, 114, 115, 128, 138, 145 |
| Driving the Mac window | 3, 4, 7, 11, 15, 27, 63, 64, 82, 85, 94, 95, 96, 117, 130 |
| Driving Windows (the PC) | 34, 36, 40, 59, 61, 67, 71, 76, 93, 103, 116, 118, 121, 122, 143, 152, 155 |
| Capturing and timing the window | 2, 12, 29, 30, 36, 37, 65, 96, 107, 133, 136, 137, 142 |
| Installers, updaters, signing, release | 44, 47, 49, 62, 85, 117, 118, 124, 129, 131, 140 |

## Where things live

- This repository holds the docs, the tooling, the patch series (`patches/`) and the branding. It is public: never commit secrets or machine paths.
- The Chromium checkout is outside it: `tooling/lib.sh` uses `~/chromium` unless `CHROMIUM_ROOT` is set or recorded in `.stedding-local` (local state, never committed); on Windows its `src` is `STEDDING_CHROMIUM_SRC`. Each checkout is pinned to `tooling/chromium-version`, on branch `stedding-work`, whose commits are the source of truth while you work: `tooling/update-patches` writes them to `patches/`, which the other machine and CI apply, and `tooling/apply-patches` replays them on the pin (traps 89, 44).
- Build output is `out/release` on the Mac, proprietary codecs on (`tooling/args/release.gn`), and `out\win-release` on Windows. Quote performance numbers from `out/official` (`tooling/dev build official chrome`; `docs/ROADMAP.md#the-quality-bar`).
- The website, https://stedding.dev, is the private repository `ysalitrynskyi/stedding.dev` (Astro, static, Cloudflare Pages; its rules are its own `AGENTS.md` and `docs/DEPLOYMENT.md`). It reads the latest release from the GitHub Releases API at build time ("After a release"); the browser does not update from it (ADR 0014). It shares its facts with this repository's README, `docs/INSTALL.md`, `docs/SHORTCUTS.md` and `docs/FAQ.md`: keep those true.

## The loop that works

The procedure is `docs/AGENT-LOOP.md`; the command is `tooling/dev`. Two tools it leans on:

- `tooling/verify-build --app .../Stedding.app` checks that the app launches, renders a page, draws WebGL 1 and 2, decodes a real frame of VP9, AV1 and H.264 with AAC (any codec failing fails the run), fetches a page over the network (`--offline` skips that) and, opened full screen, has the page report ten seconds in that it is full screen and drawing, with the browser still up (`--no-fullscreen` skips that).
- `tooling/capture-state --out <prefix> --features 'SteddingArcStyleWindow:...' [switches] [URLs]` (Mac; Windows: "The Windows build", step 5) photographs a fresh profile in the state the params describe, with no input and no change of focus, so it is safe while someone is at the machine. A dialog is `<prefix>-2.png`, a `chrome://` page is `--page`, and an abort is reported from the browser log (traps 29, 92). For a context menu or a typed URL use `tooling/drive <profile> <steps>`, only when nobody is at the machine (traps 3, 27).

## What needs which machine

`docs/PLATFORMS.md` says which machine builds, tests and releases what. The configurations are under `tooling/args/`; `tooling/build-chromium` accepts the Mac on Apple silicon and Linux on x64 (`tooling/lib.sh`, `require_supported_host`), and Windows builds with `tooling\win\build.ps1`. No CI runner can build, run the suites, drive a window or sign: that is `S-49`. Three checks need no build:

- **The series applies.** `tooling/apply-patches --check` applies the series to the pinned tree in a temporary index with plain git: no depot_tools, build or macOS. The tree is a `git init` and one depth-1 fetch of the tag, without a working tree (about 1.4 GB), since `git apply --cached` reads objects, not files. The `series` workflow (`.github/workflows/series.yml`) runs it on every change to `patches/` or the pin, with the objects cached under the pin.
- **The window's geometry.** `tooling/check-geometry` (needs Pillow) re-measures the card's gutters and corner radius in the captures under `docs/images/` that `tooling/probes/geometry.json` names; it is not in CI, so run it after a recapture. Read a gutter as a band of window ground across the card, never one pixel, which answers with whatever the page shows. Fit the corner across the whole arc: the topmost scanline's inset is not the radius.
- **shellcheck.** `tooling/check-shell` runs shellcheck and `bash -n`, warning when the local version is not the one in `tooling/shellcheck-version`. CI installs that version and runs the same script; on Windows the pinned release's Windows build runs under Git Bash through a one-line shim on PATH.

## Dev parameters (all on `SteddingArcStyleWindow`, tunable without rebuilds)

Metrics: `contents_corner_radius`, `card_gutter`, `location_bar_height`, `location_bar_width` (0, as shipped, means no cap), `toolbar_vertical_margin`, `toolbar_button_height`, `toolbar_button_inset`, `toolbar_button_icon_size`. The row metrics `vertical_tab_height`, `vertical_tab_corner_radius`, `vertical_tab_pinned_height` and `tab_favicon_size` are the default Comfortable density's (`stedding.sidebar.density` 0); Compact and Dense have their own.

State, since a headless harness cannot pin, fold or press the command bar:

- `extra_spaces/N` adds N Spaces to the one every window has.
- `pin_tabs/N` pins the first N tabs (the essentials row).
- `space_pin_tabs/N` pins the first N tabs in their Space, their URL as home; `drift_tabs/N` then sends the first N of those to the next tab's page (a drifted pin, for pins H4 and H12).
- `folder_tabs/N` (N at least 2) wraps the first N tabs in a folder and nests the last one level down.
- `split_tabs` above zero puts the first two tabs side by side (toolbar T41).
- `open_command_bar/true` opens the command bar at startup.
- `drag_tabs_to_spaces` is on by default.
- `reduce_motion/true` turns Stedding's animation off, the same gate as the system's reduced motion (`docs/features/motion.md`).

These are compiled into `release` and `win-release`; an official build leaves the reads out (`#if !defined(OFFICIAL_BUILD)`).

Switches and seeds:

- `--stedding-welcome[=<step>]` forces the welcome flow, at its start or on a named step (`search`, `import`, `layout`, `fullscreen` on the Mac, `appearance`, `behaviour`, `privacy`, `default`, `keys`).
- `tooling/capture-state --seed collapsed` seeds the collapsed rail (`vertical_tabs.collapsed_state`); `--seed grey-dark`, dark mode and Customize Chrome's Grey (`browser.theme.color_scheme2` 2, `browser.theme.is_grayscale2`) in the ordinary coat, since Stedding's private window is a separate mark although Chromium keys incognito the same way (private V1); `--seed light` and `--seed dark`, the window's scheme whatever macOS says; `--seed horizontal` (or `horizontal-light`, `horizontal-dark`), Chromium's horizontal strip.
- `--sidebar-width N` sets the open sidebar's width in DIP (`vertical_tabs.uncollapsed_width`), with any seed.
- A split, a tab group or pinned tabs in the horizontal strip come from an unpacked extension passed as `--load-extension=<dir>` with `--features ApiTabsSplitView` (`chrome.tabs.createSplit`, `chrome.tabs.group`).

## Traps this project already paid for (do not rediscover)

Each trap is the symptom, the cause and the rule. Code and docs cite traps by number: never renumber. A trap whose cause is gone says "Retired"; one that repeats another points to it.

1. **An edit made during a build is missing from the binary**: siso stats sources once, near the start. Leave the checkout alone until the build ends (`tooling/dev build` refuses to start beside one; `tooling/build-chromium` on the Mac warns if the tree changed).

2. **A screenshot cannot see teardown or input.** Anything that owns a tab needs a test: a use-after-free on close never shows in a capture.

3. **Synthetic input on the Mac is `tooling/drive`**, which posts only while its window is frontmost at the point, else names what is in the way: move that window. Start with `activate`; grey traffic lights mean the window is not key. It moves the real pointer: never with someone at the machine. It quits by Apple Event.

4. **SIGTERM does not flush Chromium's session files.** Quit by Apple Event. The session service rebuilds its log at startup and every 250 writes, dropping a feature's extra data: re-emit it through `stedding_session_rebuild.h` once the window is tracked.

5. **macOS bash is 3.2**: no `mapfile` or associative arrays (`tooling/check-repo` rejects them). Only `tooling/check-shell`, at CI's version (`tooling/shellcheck-version`), gives a pass.

6. **APIs in this tree.** `base::Value::Dict` and `List` are `base::DictValue` and `base::ListValue`. Parse a token with `base::Token::FromString`, then `FromRawToken`. `BubbleDialogDelegateView` and `WidgetDelegateView` cannot be subclassed outside Views: change an existing view. `views::Separator` paints its whole bounds. FlexLayout stretches a child that declares no size; BoxLayout honours alignment.

7. **A tracked pref, the pinned-tab pref included, cannot be seeded from outside** (anti-tamper): seed pins with the `pin_tabs` feature param.

8. **Colour mixers hand out one colour.** The dark ground is one gradient on BrowserView (`SteddingWindowBackground`); the sidebar, top container and mat are invisible over it, not removed, as layout dereferences their backgrounds.

9. **A sleep loop is not supervision.** A build logs progress each minute and stops at its budget (`tooling/build-chromium --budget`, 15 minutes by default; `-BudgetMinutes` on Windows). On Windows run `tooling\win\build-until-done.ps1` detached and wait for `SUPERVISOR_EXIT=<n>` (4: a step is stuck, trap 57). Before a wait over ten minutes, report progress with a number.

10. **Retired.** `tooling/drive-window.py` sets the modifier flags on every mouse event. A Ctrl-click is still a right-click on macOS.

11. **A window capture does not show another app covering the target.** Same as trap 3.

12. **`shot` takes the largest window only**, by id. `shots` takes every window of the pid, dialogs included (the path, then `-2`, `-3`). `screen` takes the whole display: only for macOS full screen, where the address row is its own window.

13. **Branding is a copy, not a commit** (`tooling/apply-branding`): a forcing or stashing sync, rebase or checkout drops it, and the next build is `Chromium.app` (`tooling/fold-fix` keeps it). Run it before `gn gen`. `tooling/drive` launches the last non-helper `.app` in `out/release`: check `ls out/release/*.app` for a stale `Stedding.app`.

14. **A new `.grdp` part must be listed in `chrome/app/generated_resources.grd.gritdeps`**, sorted, or the build fails. Stedding's strings are `chrome/app/stedding_strings.grdp`; one in a macOS menu or a toast needs a real `IDS_` id.

15. **Keys and clicks go nowhere until the window is key.** Same as trap 3.

16. **The Mac build refuses under 60 GB free** (Finder's figure, purgeable included, not `df`'s; `STEDDING_MIN_FREE_GB` lowers it, to 20 at least). After a batch, delete drive scratch profiles and `$TMPDIR/dev.stedding.Stedding.chromium_chrome_url_fetcher_*`.

17. **The Chromium version may appear only in `tooling/chromium-version`**: `tooling/check-repo` fails other non-documentation files, patches included, that hold it (ADR 0007). Version-line tests use a made-up one (`150.0.1234.5`).

18. **Retired.** `type` in `tooling/drive-window.py` puts the character on the key event, so the input source no longer matters.

19. **A new id in `chrome/app/chrome_command_ids.h` rebuilds most of the browser.** Stedding's go in `chrome/browser/ui/stedding/stedding_command_ids.h`.

20. **On the Mac the focus manager sees a key before the focused view**, so a field wanting Tab never gets it, though a test calling `HandleKeyEvent` passes. Claim it in `SkipDefaultKeyEventProcessing`, as the command bar does, and test that. A panel sized from its rows recomputes its bounds on every rebuild path.

21. **Stedding's WebUI CSS and TypeScript are linted at build time**, before any compile: stylelint wants a blank line before each rule and short hex (`#fff`); a Lit handler is `on<Context><Event>_`. Read the first error.

22. **A fix folded into an earlier patch can conflict with a later patch in the same include block.** Take both sides' union, without duplicates (`tooling/fold-fix` stops before the branch moves on any conflict). After a hand rebase, restore branding (trap 13) and check `git status` shows nothing else.

23. **Three small ones, each a wasted build.** zsh does not split an unquoted `$var`: pipe file lists through `xargs`. Call `tooling/dev` and `tooling/check-repo` by absolute path from the checkout. Prime a command-bar row that awaits an asynchronous check at window creation, or the first actions-mode bar misses it.

24. **An unnamed Space takes its glyph and name from its index**, so reordering two shows only in the highlight and title row: give one an icon before capturing a drag.

25. **Views and build facts.** A `views::View` subclass, even in an anonymous namespace, needs `METADATA_HEADER` and `BEGIN_METADATA`/`END_METADATA`. `views::LabelButton::label()` is protected. `switches::kEnableFeatures` is in `base/base_switches.h`. A gn target is named after its directory unless BUILD says otherwise. A `Browser` has `GetProfile()`, no `window()` (use `BrowserWindow::FromBrowser`). `SkColorGetR` and kin are macros. chrome://settings search finds a row without scrolling to it.

26. **Test WebContents, popup bounds, extra Spaces.** `WebContentsTester::For` needs contents from the harness or `CreateTestWebContents`. A `ScopedUnownedUserData` must die before its host (a mark outliving a view goes on `BrowserWindowFeatures`). `--window-size`/`--window-position` apply to every sizer-placed window (`little_window.cc` sets bounds later). `extra_spaces` Spaces are shared by every new window.

27. **Real input only with the operator's yes, through a driver that can refuse** (`tooling/drive-window.py`, `tooling\win\drive.ps1`; trap 3; `drive.ps1` also waits six idle seconds). Without it use `tooling/capture-state` or `tooling\win\capture.ps1`. Quit with `tooling/window_by_pid.py --quit <pid>`: an `osascript` quit hits every running Stedding. Under `lldb --batch` a browser never becomes key.

28. **Retired.** The apply script is gone; `tooling/update-patches` exports the series.

29. **`tooling/capture-state` photographs a fresh profile with no input.** It refuses while a process with the same bundle id runs, launches in the background (`--stedding-stay-in-background`), captures that pid's windows by id (none if the browser comes forward), quits it and deletes the profile. State comes from "Dev parameters". `tooling/drive` omits the switch: a drive needs the focus.

30. **A button centred on the traffic-lights exclusion sits low** (sidebar Y7): the exclusion is a box padded equally on every side, with the 12 DIP glyphs at its top. Compare within one capture; `tooling/capture-windows` omits the shadow, so every pixel is the window's.

31. **Run Chromium's own suites over the code the series changes**: `tooling/dev test upstream` (in `test all`), and after a pin bump `tooling/dev test rebase`, a wider ring. `browser_tests` and `interactive_ui_tests` are not built. A crash or timeout prints no `FAILED` line: read the launcher's summary, which `tooling/dev test` prints.

32. **Read the exclusion on the strip's side.** The Mac's traffic lights are the leading exclusion, Windows' caption buttons the trailing one (`OverStrip` in `stedding_browser_view_layout.cc`, sidebar Y41, Y42); skipping every exclusion over a vertical strip hides the Windows buttons.

33. **A collapsed strip expanded on hover stays "collapsed" at the open width.** Key centring, icon-only rows, the stacked switcher and the opaque ground on `VerticalTabStripRegionView::IsRailWidth` (sidebar Y20), not on the collapsed state, or the hover overlay looks like a rail.

34. **A long virtualised `%LOCALAPPDATA%` blows past `MAX_PATH`**: a build started from an MSIX-packaged app inherits a redirected AppData, and vpython's venv path is too long. Set `STEDDING_VPYTHON_ROOT` to a short directory.

35. **A bubble asked for before the window is shown cannot anchor to a tracked element**, and the fallback anchor's `CHECK` kills the launch. With the app-menu button hidden, "Restore pages?" anchors to the top container (`AppMenuButton::GetAnchor`, toolbar T23); hiding a button a startup bubble uses leaves a drawn view in its place.

36. **On Windows, capture without taking the focus.** `tooling\win\capture.ps1` launches with `CalculateNativeWinOcclusion` off, renders the largest `Chrome_WidgetWin_1` (not `MainWindowHandle`) with `PrintWindow`, and clicks by posting `WM_LBUTTONDOWN`/`WM_LBUTTONUP`, never `SendInput`. The default is scale 1 at 1400×880 DIP; a larger scale narrows the window and folds the forward button into the overflow. A window started behind another one and brought forward by a script stays blank: launch it with `CalculateNativeWinOcclusion` off, or minimize and restore it (S-758).

37. **A layout a capture cannot explain is answered by the bounds.** Log every child's bounds after `Layout`, rebuild that file, read the log, and remove the logging before the patch is cut. On Windows `tooling\win\uia-dump.ps1` reads the same tree without a build.

38. **Chromium reads Google Chrome's extension list whatever the branding**: on Windows `ExternalRegistryLoader` installs what Chrome's registry key lists, from Google's update server. Stedding does not create that provider (privacy Q9, patch 0039), which also leaves the Mac's Chrome folder unread. Question any other lookup keyed to Chrome.

39. **A WebUI `chrome.send` with no handler kills the browser** (a browser-process `NOTREACHED`). A handler built for one platform needs a `loadTimeData` boolean the page checks first.

40. **Test an installer outside an MSIX app's virtualised AppData**, or it writes under the package's `LocalCache` and the installed exe fails to load. `tooling\win\test-installer.ps1` runs as the user's own scheduled task (a `/SC ONCE` task is gone the next day), never passes `--delete-profile`, upgrades only after `-Mode backup`. Stop test browsers by profile path (`Drive-Stop`), never by name (trap 143).

41. **Every Stedding build turns Chromium's field-trial testing config off**: each file under `tooling/args/` sets `disable_fieldtrial_testing_config = true` (privacy Q10), or Google's experiments run, official builds included. The 2026 refresh features it enabled are enabled in the source (patch 0042).

42. **Ctrl+Alt stays out of Chromium's main accelerator table**: AltGr sends Ctrl+Alt, so `GetDefaultAcceleratorList` DCHECKs on such a mapping and a DCHECK build dies at startup. Stedding's Ctrl+Alt chords go in `kSteddingCtrlAltAcceleratorMap` (patch 0043); where the layout gives one an AltGr character, `stedding::AltGrChords` runs it only for the left Alt (windows N14). A real AltGr layout is untried.

43. **A container takes its size from its layout.** A hand-set preferred height ignores a new child. A `BoxLayout` with a flexible child reports all the space offered: the sidebar's bottom row flexes the switcher only in the open form, or the rail's stack sits at the top (sidebar Y13).

44. **A fresh checkout needs 150 GB free** (`tooling/sync-chromium`, `STEDDING_SYNC_MIN_FREE_GB`, never under 100). After moving a Mac checkout run `tooling/repair-checkout`. Fold with `tooling/fold-fix`: an autosquash into an early patch rebuilds every later patch's files. Build a series on the other platform before its release.

45. **A point release is a delta, and nothing else may take the index while the series applies.** On the same milestone `tooling/update-pin` syncs with `--point-release`, a 25 GB floor (`STEDDING_SYNC_POINT_RELEASE_MIN_FREE_GB`, never under 20). `tooling/apply-patches` runs `git am`; a `git status` from another shell takes `index.lock` and stops it mid-series. Restore branding afterwards (trap 13).

46. **A green unit test is not a behaviour a person can reach.** Before a spec row says built, grep the checkout for a caller outside the tests. "Model only" means the helper and its test exist but no menu, key or setting reaches them; shipped means reachable, its test green.

47. **Try a release the way a person gets it: downloaded.** `tooling/verify-build` runs from the build directory without a quarantine attribute, so it never meets Gatekeeper. Before announcing, `syspolicy_check distribution` passes on the app in the image, and a downloaded copy opens.

48. **Full screen puts the toolbar in another widget**, an overlay for the top container: convert a view another window may own only after `GetWidget()` says it is still this window's, or a CHECK fires (toolbar T24). `tooling/verify-build` opens full screen for this.

49. **Sign with `tooling/sign-release`, and assess only after the ticket is stapled.** Before that a Developer ID app reads `Unnotarized Developer ID`; after, the script requires `source=Notarized Developer ID`. The signer waits two hours; Apple can take longer. Its tests need Python 3.11; on another version, compare failures with and without the change.

50. **A milestone rebase is two jobs**: conflicts (`zdiff3` on), then the port the compiler lists (`KEEP_GOING=1`, `-KeepGoing` on Windows). Fold each fix into its owning patch (`tooling/fold-fix`). Resolve a fixup's conflict from the stage's side, ported, a feature patch's from its own. Also trap 134.

51. **Chromium's search suites assert a Google default and an EEA-only choice.** Stedding falls back to DuckDuckGo and shows its choice screen everywhere (patch 0003); `tooling/dev test search` covers those two hunks. `DefaultSearchManagerTest`, `SearchEngineChoice*`, `RegionalCapabilitiesService*` and `TemplateURLPrepopulateDataTest` still assert the old defaults and are in no filter: check a change to either hunk against them by hand.

52. **On the Mac, `ui::test::EventGenerator::MoveMouseTo` runs past its target.** Use `stedding::test::SendLeftMouse`/`ClickLeftMouse` after `WaitForRowsToSettle`, `content::SimulateMouseClickAt` on pages. A background tab's renderer is slow: open it in front. After taking a fix out and putting it back, rebuild before a run that counts.

53. **`gclient sync --no-history` shallows a new clone, not an update**: an existing shallow dependency is fetched to its boundary, so a milestone move pulls history and the tree grows by many GB. Cloning the dependencies again keeps them shallow. Free space dips while packs arrive: do not read it a minute in.

54. **A full Windows build at siso's default parallelism runs out of memory** (compile failures, "paging file is too small", the starting shell can die and orphan siso: `taskkill /F /T /PID`). Keep `-Jobs 0`, the default: one job for each 1.1 GB free (1.3 for checks, 1.7 for ASan) after 4 GB for Windows and the largest link (7 GB for release, 18 for checks, 15 for ASan), after WSL drops its page cache; it changes while the build runs, and a run whose steps died for lack of memory goes on with half. The figures come from the `max_rss` of each step in `out/<config>/siso_metrics.*.json`; read them there before changing one. Until 2026-12-22 they were guesses of 2 to 4.5 GB a job, and ASan built on 8 of 32 threads.

55. **Tests written on the Mac carry the Mac.** On Windows `<windows.h>` makes `near`/`far` macros; `FilePath::Append` takes no narrow literal (`AppendASCII`, `FILE_PATH_LITERAL`); compare paths via `NormalizePathSeparatorsTo('/')`; use `ui::EF_PLATFORM_ACCELERATOR` (`EF_COMMAND_DOWN` is the Windows key); chords read `Ctrl+Shift+K`. Keep a tab's handle, not its title. One-platform assertions say why; the other platform gets its own case.

56. **On Windows, start a test binary through `timeout`** or detached. Started straight from an agent's shell, row drags and keys typed into a page fail, for a reason not settled (trap 67). `tooling/dev` does this.

57. **An ASan-built `nasm` does not finish large assembly files unless `malloc_context_size` is 0**: large media files take over 20 minutes each, and a budget kill leaves them the only `FAILED:` lines. `tooling\win\build.ps1` sets `ASAN_OPTIONS=malloc_context_size=0`. ASan splits `ASAN_OPTIONS` on `:` and space, so `tooling/dev` single-quotes the symbolizer's drive-letter path.

58. **Use the build before trusting the suites** (`docs/AGENT-LOOP.md`, "Order of evidence"): a fresh profile, pointer and keyboard, light and dark, find faults no test asked about.

59. **A disconnected remote-desktop session fails the tests that need an active window**: `qwinsta` says `Disc`, `GetForegroundWindow` returns nothing, drags find no window, and checks builds can fail at exit. `tooling/dev` warns but runs: check `qwinsta` first, and keep the session connected overnight.

60. **Collect every DCHECK failure in one run** (`--test-launcher-print-test-stdio=always`, then `tooling/digest-sanitizer`) on `win-checks` or `mac-checks`, before ASan. Its rules: a `Label` on a non-opaque layer loses subpixel text; `BlendForMinContrast` needs an opaque background; colour overrides start with `ColorRecipe::Invariant()`; focusable views need role and name; a `raw_ptr` into the window is cleared before its target (in `TearDownOnMainThread` for fixtures); renderer-initiated `NavigateParams` need `initiator_origin`.

61. **Two browsers from one executable on the same `--remote-debugging-port` leave the second with a window and no UI** (DevTools answers for the first). Give each its own port (`tooling\win\drive.ps1 -DebugPort`), or stop the first (trap 40).

62. **An installer of the file version already installed repairs in place; a later release installs beside a running Stedding.** `tooling\win\build.ps1` writes Stedding's version into `chrome/VERSION` ("The updater (Windows)"). A repair fails while a running browser holds the folder, so `tooling\win\test-installer.ps1` refuses while Stedding runs.

63. **A synthetic trackpad swipe that also sets the line delta travels eight times as far**: with `kCGScrollWheelEventDeltaAxis2` on a pixel-unit scroll event, macOS recomputes the point delta from the lines. Post the point delta and phases only; check the event through `[NSEvent eventWithCGEvent:]`.

64. **Arc takes ⌥⌘N from any app while it runs**, opening a Little Arc window that takes the focus. Drive Stedding's split with ⌃⌘N, or have Arc quit.

65. **Time a stall from a sample and in-process captures**: `sample <pid> 3 1 -file <out>` just before the action; `CGWindowListCreateImage` every few milliseconds (`screencapture` takes half a second). Known causes (spaces B36): setting an unchanged font lays the label out again; a glyph drawn repeatedly instead of once per colour and size.

66. **`CompleteShutdown took more than 30 seconds` is the machine**: tests crash there under heavy load with swap full, untouched ones too. Read `uptime` and `sysctl vm.swapusage` before a sweep's results, wait for a quiet machine, and leave other sessions' jobs running.

67. **Browser tests over SSH fail**: session 0 has no windows. With the operator's yes, use a `schtasks /Create ... /IT` task, deleted afterwards, its script setting `PriorityClass` `Normal` and the task priority 4 (trap 99). Row drags need the foreground: run them at the desk, or say they were not run.

68. **Off the Mac, `ui::test::EventGenerator` scales a pointer twice when the scale is not 1** (S-603). Aim through `stedding::test::ForTheEventGenerator`, or call `stedding::test::ForceScaleOneForEventGenerator`. A test of what a row fits sets the width (`stedding::test::SetWindowWidth`).

69. **A pointer at the edge of `GetWindowRect` is outside the window**: on Windows 10 and 11 it includes an invisible resize border of about 7 px. Aim inside `DWMWA_EXTENDED_FRAME_BOUNDS`, which `Drive-VisibleRect` returns.

70. **`SUPERVISOR_EXIT=6` means `build.ps1` refused to start**: a browser from that output directory runs, and the link cannot replace `chrome.dll`. Stop your own test browsers (trap 40), never an installed Stedding in use. A running test binary is not checked for and fails the link the same way: wait for the suite's last line first.

71. **`drive.ps1` sends no input while the foreground window is not the browser under test**, so a Windows Security prompt in front refuses every step. It is the operator's to answer: say so, and do screen-free work meanwhile.

72. **A `raw_ptr` to a view inside a widget you own dangles when your object goes**: a delegate owning its widget (`CLIENT_OWNS_WIDGET`) frees that view while its members are destroyed (a checks build crashes; a release build does not). Null the pointer in the destructor's body, as `WelcomeDialog` does, or declare it after the widget.

73. **`-Wunsafe-buffer-usage` is an error, so a loop that indexes a plain C array does not compile** in `chrome/`: use a `std::array` (`std::to_array`) or a range `for`.

74. **A fixed `-Jobs` above what free memory carries runs out of commit.** Same as trap 54; a fixed number is only for a measurement, read against the `memory:` lines in `supervisor.log`.

75. **A container that lays out in view order draws a reorder only if it reorders its views.** `TabCollectionNode` reorders its children, not its views, so `FolderView`'s `SyncRowOrder` puts the rows in the node's order before a `BoxLayout` lays them out (folders F31). A new such container does the same, its test reading drawn bounds.

76. **`Drive-Find` takes the first `Chrome_WidgetWin_1` wider than 300 px, which can be a dialog** (welcome, Chromium's search-engine chooser). Launch with `--no-first-run` unless the flow is the subject, and call `Drive-Find` again after a dialog closes.

77. **A test that starts failing between two runs may be the machine**, above all in untouched code: rebuild the last good code and rerun the same tests before bisecting.

78. **The real cursor over a test window fails hover and edge tests**, and captures keep the hover. `tooling/dev` and `tooling/capture-state` park it after ten idle seconds (`capture-state` also refuses while it is over the window). If not parked, rerun with nobody at the machine.

79. **A `base::test::RunUntil` check must only look.** Same as trap 127.

80. **A filter part naming a test one platform does not build stops `tooling/dev test` there**: the lister refuses a part matching nothing, and the sweep runs nothing. Such suites go in `MAC_FEATURE_FILTERS` or `WIN_FEATURE_FILTERS` in `tooling/dev`; build a new filter on both machines before the release that needs it.

81. **A bubble placed while a Mac test window is still moving keeps the old place**, following only later moves. Put test windows inside the screen's work area, and call `SizeToContents()` before measuring a bubble.

82. **`tooling/drive`'s `hover` posts one move, but leaving a view needs a path**: a hidden sidebar stays out when the pointer jumps away. Use `move X1 Y1 X2 Y2 SECONDS`. In the command bar send `key a+cmd` before `type`, or the old text stays in front.

83. **A file put back from an archive keeps its old time, and the build skips it**: `tar` restores modification times, so a file older than the objects just built (one copied to the PC too) is not compiled again. Extract with `tar xmf`, or `touch` it. On the Mac set `COPYFILE_DISABLE=1`, or the archive carries `._*` files.

84. **Browser tests pretend an OAuth client exists; a Stedding build has none.** `ChromeTestSuite` ignores the missing client, so `signin.allowed` is true in browser tests and false in a build: a signed-out test appends `--allow-browser-signin=false` in `SetUpCommandLine`.

85. **A per-program firewall holds a newly signed Mac build's connections**, its prompt stays above every app and a guarded driver refuses points under it: run `verify-build --offline` and say so. Launch test copies with `--disable-features=NetworkTimeServiceQuerying`. Crash dumps go to the default data folder's `Crashpad` whatever `--user-data-dir` says: move a test's out.

86. **A layout right at rest can be wrong during an animation**, which a test that settles first misses: step the animation (`BrowserAnimationController::SetAnimationContainerForTesting`) and check every step.

87. **A test that fails one run in a few can be the product's race.** Before trap 77's rebuild, `LOG(ERROR)` the calls that should run and loop that test with `STEDDING_TEST_LOG` set (`tooling/dev` appends each run). A view rebuilt between two passes has no bounds until the next layout.

88. **A few browser tests cannot share the desktop** (row drags, pointer, keys, clipboard, picture-in-picture, a held-open command bar, front window; Windows refuses `Activate()` from a background process). They are `SERIAL_BROWSER_TESTS` in `tooling/dev`, run one at a time after the rest; add new such fixtures. "M tests for serial" is part of "N tests for browser", not extra.

89. **`tooling/apply-patches` rewrites every file the series touches: hours of recompiling.** It refuses a checkout whose series is already built on this pin (`--rebuild-all` goes on), and the dirty tree branding leaves. To move off an older series use `tooling/move-series` (`--check` lists writes). `tooling/update-patches` writing no change proves the tree is the series.

90. **A hook in a widely included header rebuilds most of the tree.** Count the includers (`git grep -l`) first; hence the session-storage hook's own header (`stedding_session_storage.h`). Restoring a header, `touch -r` it from an untouched neighbour and delete objects built meanwhile (`find out/<dir> -name '*.o' -newer <marker> -delete`), or the build mixes two layouts of one class.

91. **Only the Windows checks build sees a pointer left dangling when a window closes**: a release build merely clears it, and its shutdown crash can name the wrong function. In a round adding a raw pointer on Windows, run the browser suite, and read release shutdown crashes, on `win-checks`.

92. **Sidebar rows live in the region view's `content_area_view_`** (a `FlexLayoutView`; the hover pill is a layer outside layout; rail margins are its interior margin). Its layer is not opaque: canvas text uses `gfx::Canvas::NO_SUBPIXEL_RENDERING`. On a port, append toast ids after upstream's and move `kMaxValue`, mark new upstream engines in the welcome table, and fix upstream default assumptions in the patch that changes them. `chrome://` pages need `capture-state --page` (`tooling/devtools-page`).

93. **A synthetic arrow without `KEYEVENTF_EXTENDEDKEY` is the numeric keypad's**: with Alt held, a text field starts an Alt code and accelerators never see the chord. The arrows, Home, End, PgUp, PgDn, Insert and Delete need the flag; `Drive-Key` sets it, and so must any other sender.

94. **A clipboard manager takes ⇧⌘C from every app while it runs** (as Arc does ⌥⌘N, trap 64): Copy Link shows no toast. Have both quit before a live keyboard check; when a chord does nothing, check what else runs before blaming the build.

95. **On macOS 27 the pointer is a window.** `tooling/drive-window.py` skips the "Cursor" window, the Dock's full-screen window and Notification Centre's except where notifications sit: keep targets left of that stack, never click to dismiss it. A new under-the-point check needs the same exceptions.

96. **In macOS full screen a window point is not a screen point.** A `click` is in window points (`tooling/drive-window.py` adds the window's origin); a `screen` capture is the display. Convert a point read off one, confirm with a capture, and reuse no fixed offset.

97. **On macOS 26 and later, a line under the full-screen title bar is the scroll pocket's**: `NSScrollPocket`'s hard edge ignores the window's separator settings. `HideTitlebarPocketSeparators` turns its private `allowsSeparator` off (patch 0071); look at the pocket before a separator view.

98. **On Windows `ui::test::EventGenerator` types the letter of every key it presses, Ctrl held or not**, a `WM_CHAR` that a `views::Textfield` takes as text. Press a Ctrl chord into a focused field by dispatching a `ui::KeyEvent` down and up through `Dispatch`.

99. **Unit tests on mock time time out from a scheduled task at the default priority, and pass over SSH**: priority 7 lowers disk and memory priority, which `PriorityClass` (trap 67) does not change, and `FastForwardBy` waits on databases opening on that disk. After `schtasks /Create`: `$t = Get-ScheduledTask -TaskName <name>; $t.Settings.Priority = 4; Set-ScheduledTask -InputObject $t`.

100. **A test binary still running from an output directory makes the next link into it fail.** Same as trap 70.

101. **A theme change rebuilds the Space chips, so a test cannot hold them across one**: the Space tint and a page colour arrive a turn later and rebuild the switcher, freeing a raw pointer held across the wait. Track chips with `views::ViewTracker`; take them again on `OnViewThemeChanged`.

102. **A drag that sends every move before any layout passes where a person's fails.** `TabDropTest::PressAndMove` does that, so a moved row is still drawn where pressed. A drop onto something the drag moves (a folder header, its rail glyph) uses `PointerPressAndMove`, which settles rows between moves. Assert `ShownWhole` first: in a short window or scrolled list a drag aims at stale coordinates.

103. **A slept tab may never answer DevTools, so every wait in a driver needs its own clock.** `tooling\win\drive.ps1` bounds each wait (`Drive-Bounded` for UI Automation and the clipboard; `Invoke-RestMethod -TimeoutSec` does not bound reading the answer) and logs `TIMEOUT` for a call left behind. Every new wait on the browser, on either platform, gets a bound and a log line.

104. **A title reaches the session file only when something writes the entry again.** Chromium writes an entry at its commit, before the title, then only from `NavigationEntryChanged`, later titles at most every 5 seconds (tabs R31). A loaded row shows the live title and hides an empty one in the file: check an unloaded restored row, or decode `Sessions/`.

105. **A quit records every window it closed, and the next launch opens them again.** Stedding marks their tabs `stedding.archive.reopens` on that relaunch, and the archive, the command bar, ⇧⌘T and the Recently Closed menus pass over them (archive A13, A15). Start such a check from a new profile.

106. **Expand-on-hover asks where the pointer is.** `SetHoveredForTesting`: `true` before enter and move, `false` before exit, `std::nullopt` after the last wait. Toggle hover, velocity and leading edge read `SetPointerForTesting`'s point, else the real pointer. A rail drag turns expand-on-hover off first.

107. **`--enable-automation` changes the browser under test**: no infobar slides, a "controlled by automated test software" bar, no other startup bars, `navigator.webdriver` set. In-process browser tests and `s173-live.ps1` do not pass it; a test of the unanimated path asks for it (`RemoveAllInfoBars(/*animate=*/false)`).

108. **The Mac's context menu draws a row's label and icon, never minor text, and vector icons only with `IsMenuSimplificationEnabled()` on macOS 26 or later.** So `MarkSpaceItem` puts the words in the Mac's label ("Work · Own session"), in minor text elsewhere: a Space row's label there is not the bare name.

109. **Replacing a tab's contents (jar rebind, sleep) closes a tab-scoped toast**: a toast that must survive is window-wide (`AddGlobalScoped`).

110. **App windows come back at start only after a restart or a crash**; otherwise `ShouldRestoreApps` is false. A `PRE_` step that just ends records the app window's close: end it with `chrome::AttemptRestart()` under a `ScopedRelaunchChromeBrowserOverride` that starts nothing, marking the next step a restart (`AppJarTest`).

111. **On Windows a new page's view reports the old page's background colour**, which Aura copies over until the new page draws: read the content area's solid-colour layer, not `GetBackgroundColor()` (dark pages Dk7).

112. **Test pages on `127.0.0.1` are local tabs**: `stedding::IsLocalPage` counts it as this computer, so the active row wears the tape and a Comfortable row shows a host line (local tabs Lt6). Serve a plain page with `GetURL("a.test", ...)` and `host_resolver()->AddRule("*", "127.0.0.1")`.

113. **Off the Mac a browser test draws nothing unless it asks**: on Aura `BrowserTestBase` adds `--disable-gl-drawing-for-tests`, so a read-back is transparent black. Call `EnablePixelOutput()` in the constructor, under `USE_AURA` only: it forces scale 1, and the Mac draws anyway.

114. **Run font-measuring unit tests on Windows in the desktop session**: outside it `unit_tests` reads the system font at the screen's scale (it skips `base::win::EnableHighDPISupport()`), so that font and the DPI `gfx::SystemFonts` divides by can disagree.

115. **Keys sent to a test window go nowhere once another test has the foreground.** Same as trap 88.

116. **A window that is not in front, or whose first page is not visible, takes no key.** Windows keeps a window launched just after a script's own keys behind the foreground, its pages hidden: `s173-live.ps1` brings it forward and waits up to 60 seconds for DevTools to call the first page visible. Blame a busy machine only once the window is in front.

117. **A Mac copy updated through the real feed opens the default profile**: Sparkle swaps a released copy started with its own `CrProductDirName` for the published bundle, which names the real profile folder, and relaunches it. Quit the installed Stedding first, read the relaunched window, and quit it at once.

118. **A one-off task's window cannot take the foreground**, so `drive.ps1` refuses there. `tooling\win\update-n1.ps1` presses the update pill through UI Automation's Invoke pattern, the Mac's check through `AXPress`: neither needs the pointer or the foreground.

119. **`host_resolver()` rules do not reach the tabs a launch opens**: rules from `SetUpOnMainThread` come after startup opened the command line's addresses as error pages. Map names with `--host-resolver-rules` in `SetUpCommandLine`, and check each page's title, not only its URL, which an error page commits too.

120. **Python's `http.server` resets a burst on the Mac**: its accept queue is five and Chromium does not retry, leaving a tab on the error page. A live check opening more connections at once serves with `ThreadingHTTPServer` and `request_queue_size = 64`.

121. **Keys sent while an elevated window (Task Manager) is in front are lost and modifiers stick**, so the next launch reads Ctrl+W as Ctrl+Shift+W. Close it before a run; release modifiers only with an ordinary window in front (`s173-live.ps1`'s `Quit` still sends `ctrl+shift+w`).

122. **Windows takes some chords before the window hears them.** Alt+Escape, Ctrl down or not, sends the foreground window back with no key message. Hot keys come first: the command bar registers Ctrl+Alt+Escape while the extensions chord holds (toolbar T39), and other programs' hot keys win likewise. Ctrl+Alt+F4 and Ctrl+Alt+Space are not Alt+F4 and Alt+Space.

123. **Files copied to the PC with `tar xf` keep their Mac times, and the build may skip them.** Same as trap 83.

124. **A Stedding waiting to install an update stops the Mac's n-1 copies from checking**: Sparkle first looks for an install in progress by the host's bundle id, so a test copy with the real id makes no request and shows no pill. Give a retargeted copy its own `CFBundleIdentifier`.

125. **`near` and `far` are macros on Windows.** Same as trap 55.

126. **On the Mac, a test window under the machine's resting pointer gets that pointer's events** when the window moves, which a test's drag cannot share. A drag test moves its window clear of the real pointer and fails if the pointer is still inside.

127. **A wait inside a `base::test::RunUntil` check hangs** (`DrawnRow`, `RowCentre`, `ShownWhole`, `WaitForRowsToSettle`): settle first; inside only lay out and find (`RunScheduledLayout`, `FindDrawnRow`). After a move into a nested folder use `WaitForRowsToSettleAtFramePace`. Neither covers a Space switch's slide (spaces B32).

128. **With no monitor on, the PC's console session can run at 1024×768 and the sidebar tests fail**, their windows too small. Check the resolution before the Windows legs (nothing in `tooling/` does); keep a remote-desktop window open, not minimized, and connected (trap 59).

129. **A real-feed check within five minutes of the feed's push sees the old feed**: GitHub serves `updates/appcast*.xml` with `max-age=300`. Wait five minutes after `publish-appcast`, or `curl` the served feed first; the scripts do not wait.

130. **On macOS 27 a waiting notification covers the screen, and only its stack takes the pointer.** Same as trap 95.

131. **A Windows update download at IDLE starves while a UI Automation client (a screen reader too) reads the window**: the `BEST_EFFORT` sequence writing the installer stalls and GitHub resets the stream. Patch 0078 downloads at `net::LOW` and retries within the hour. The cause is not proven whole (S-279).

132. **Retired.** `tooling/capture-windows` takes the largest window from another Space when a full-screen app leaves none on the current one.

133. **Record the window, not the screen.** `screencapture -v -R` and ffmpeg's screen input record the whole display, covering windows included; `tooling/record-window` records the browser's window alone. `tooling/readme/record-demo.sh` uses it and paints back the traffic lights macOS 27 badges; re-measure its scenes after a sidebar layout change.

134. **A clean rebase can still drop a dependency, brace or number**: read every merge that kept both sides; rebase in a sparse worktree so the main checkout keeps building. From M157: `//chrome/browser/ui:ui` is now `//chrome/browser` (fix `gn check` by hand, `--fix` makes cycles, S-335); per-tab helpers attach in `TabFeatures`; Stedding toast ids are 63–71, 68 unused; `kUseActionsForBrowserCommands` stays off (patch 0074); pinning an extension button on install fails a DCHECK (S-241).

135. **A row hears of a discard before its tab holds the discarded contents**: `TabDataObserver::OnTabDiscarded` runs from the will-discard callback, while `GetContents()` and `WasDiscarded()` still read the old page. Decide the row again after the swap, from a posted task (`TabView::UpdateTabData`, pins H29).

136. **A capture under the resting pointer keeps its hover.** Same as trap 78.

137. **A capture taken while another job loads the Mac shows pages still loading** at any `--settle`. Take README and site captures on a quiet machine: no `siso`, `autoninja` or test binary, a load under about 25.

138. **`--no-build` runs whatever test binary the output directory holds**, so a stale one passes without the newest tests. `tooling/dev test` names each binary older than a file the series changes; compare a sweep's test count with the other configuration's before trusting it.

139. **A shell script edited while it runs can run the wrong lines**: bash resumes at a byte offset. Edit `tooling/` only while no `tooling/dev` runs, or restore the file byte for byte until it ends.

140. **`tooling/sign-release` empties `dist/signed`, which may hold a running Stedding**, breaking it at its next helper. Sign from a worktree of this repository (`git worktree add --detach`, `.stedding-local` copied in), then run `tooling/package-dmg --app <worktree>/dist/signed/stable/Stedding.app` in the main checkout, where `tooling/publish-release` reads `dist/`.

141. **Retired.** `tooling/dev test` with `STEDDING_TEST_OUT` once built `out/release` and ran the other directory's binaries; it now builds what it runs. Trap 138 still applies.

142. **A shot is not taken at its step's moment**: `shot` runs `screencapture` and saves a file, so a second shot lands late. Time a change lasting a few seconds or less from a recording (`tooling/record-window <pid> out.mov <seconds>`), reading frames with `ffmpeg -ss <t> -frames:v 1`.

143. **On Windows Stedding's own process is `chrome.exe`: never tell Chrome is running by process name.** Read the profile's lock: `lockfile` in "User Data" on Windows, the `SingletonLock` link on the Mac (which may outlive a crash). The same holds for anything counting or killing processes (trap 40).

144. **A round shipped to the PC as a patch must not touch unchanged files**, or their includers rebuild. Apply to a scratch index (`GIT_INDEX_FILE`, `git apply --cached`) and write only files whose blob differs from disk.

145. **Windows browser tests assume scale 1.** `tooling/dev test` forces it for release browser legs (`STEDDING_TEST_SCALE=native` keeps the display's; checks and ASan use the display's). Window-size, restore or hit-testing changes owe a native run, as forcing leaves Windows' frame metrics alone (S-458). Overflow tests fill until overflow, not to a count.

146. **gclient refuses a git cache inside its checkout.** The cache lives beside it (`$CHROMIUM_ROOT-git-cache`); `tooling/sync-chromium` stops with the commands to move an old one. A failed sync is not a synced tree: read the line before "apply" before trusting a series applied after it.

147. **Mac browser tests leak WindowServer windows; at about 17,900 the login session ends** (only logout lowers the count). Read it with `tooling/window-count`; `tooling/dev` starts a browser leg only under `STEDDING_MAX_WINDOWS`. After any build, sweep or release run `tooling/leftovers --clean` (PC: `tooling\win\leftovers.ps1 -Clean`), which ends leftover processes, servers and mounted images and deletes build logs and temporary files.

148. **A page in no tab strip has none of the tab's helpers.** A tab's `TabFeatures` makes `CoreTabHelper`, the favicon driver and `extensions::TabHelper`; `TabHelpers::AttachTabHelpers` does not. A page outside the strip, such as the peek, makes what it needs (patch 0176), and code observing it assumes none: each missing helper shows only as the next failure.

149. **After an Xcode update `xcrun metal` is missing** and builds into an empty `out/` fail (`tooling/build-chromium` stops at the start). Run `xcodebuild -downloadComponent MetalToolchain`, or meanwhile point `STEDDING_METAL_TOOLCHAIN_DIR` at another toolchain's `usr/bin` (e.g. under `/private/var/run/com.apple.security.cryptexd/mnt/`); it reaches ANGLE as `angle_metal_toolchain_dir`.

150. **A layer-scrolled view caps scroll offset at the old size until a commit** (`ui::Layer::SetScrollOffset`, crbug.com/40772386). A test that just resized calls `ScheduleFullRedraw()` and waits in `ui::DrawWaiterForTest::WaitForCommit`. No Stedding code scrolls a sidebar row into view; Chromium's strip scrolls the active tab.

151. **`tooling/fold-fix` adds a hunk to the named commit and all later ones, even if the code it uses comes later**: the series breaks in between, the tip builds, nothing reports it (S-580). Fold each hunk into the patch that adds its code (`tooling/fold-all` for many; `--propose` drafts groups); check names with `git grep -n <name> <commit> -- <dir>`. Too early already: `STEDDING_FOLD_UNTIL=<owner> STEDDING_FOLD_FROM=<dir> tooling/fold-fix <early> <file>`, `<dir>/<file>` being the early version without the hunk (`STEDDING_FOLD_UNTIL_MESSAGE` for the owner's message); one run per version if later patches changed it.

152. **On Windows a chord that closes the window leaves modifiers held** for the next browser (after `Drive-Keys 'ctrl+shift+w'`, `x` arrives as `ctrl+X`). `Drive-ReleaseModifiers` (drive.ps1) resends key-ups once the browser is in front; `s173-live.ps1` calls it after a relaunch and before a fixture's first key.

153. **A `RunUntil` inside another `RunUntil`'s check never returns on the Mac**: CFRunLoop does not call the idle observer running the check again, so the inner wait times out. Windows does not show it. Lay out in the check, settle after the wait.

154. **A fixed port in a Linux test must be below 32768**: Linux hands out 32768 to 60999 to outgoing connections, so `EmbeddedTestServer::Start(port)` can fail with `ERR_ADDRESS_IN_USE`, a `PRE_` step's port too. The WebDAV restart tests use 20001 to 29000 on Linux. Windows and macOS hand out from 49152.

155. **An elevated window in front stops the cursor moving (Windows)**, such as Task Manager or an elevated console: `SetCursorPos` from a normal process fails, often leaving the cursor where test windows open (trap 78). `tooling/win/park-cursor.ps1` then says CURSOR NOT PARKED (exit 2), which fails a `tooling/pc-round` round; minimize that window (which takes an elevated console of its own) and run again.

156. **A script that stops processes by name reaches the real job too.** A trial of `build.ps1` on a made-up checkout stopped the release gate's build on 2026-12-22: both ran `siso` on `out\win-release`, and siso's command line does not say whose. `build.ps1` now also asks for the program's path. Try such a script on a machine with nothing running, or with the stop replaced.

157. **A list of files can outgrow a Windows command line.** Windows takes 32,767 characters; the Mac and Linux take far more, so only the Windows build fails, with "fork/exec ... The filename or extension is too long". The settings page's TypeScript list passed it on 2026-12-30 with one more Stedding card. `tools/typescript/ts_library.gni` now passes the list in a file (patch 0335). For another rule: `response_file_contents` and `{{response_file_name}}` in its `action`, and `siso_failed_commands.bat` in the output folder shows the command and its length.

## The Windows build

Git for Windows runs the bash tooling, PowerShell the rest, with the installed Visual Studio (`DEPOT_TOOLS_WIN_TOOLCHAIN=0`, set by the scripts). Machine paths are variables, never in the repository: `STEDDING_CHROMIUM_SRC` (the checkout's `src`), `STEDDING_DEPOT_TOOLS` when depot_tools is not on `PATH`, and `STEDDING_VPYTHON_ROOT` (trap 34). The bash tooling takes `CHROMIUM_ROOT`, the folder holding `src`, as a POSIX path.

1. `tooling/sync-chromium` moves the checkout to the pin and `tooling/apply-patches` puts the series on it, both before branding, which leaves tracked files modified on purpose (apply refuses uncommitted changes; `tooling/status` counts what else is left). Windows has no git cache: `src` is one commit of the pinned tag, fetched by name as `.github/workflows/series.yml` does, and `gclient sync` uses `--no-history`; `--all-tags` is refused. Disk floors: traps 44 and 45; a milestone move needs more (trap 53).
2. `tooling/apply-branding`, from Git for Windows, before `gn gen`: the BRANDING file, the logos, the Windows icons, and the product name in every locale's tables.
3. `tooling\win\build-until-done.ps1` runs `tooling\win\build.ps1` chunk by chunk, detached, until the build is done, has failed or is stuck (traps 9 and 57); its status is `out\<config>\supervisor.log`, ending in `SUPERVISOR_EXIT=<n>`.
   - `build.ps1` copies `tooling/args/<config>.gn` into the output directory, appends `stedding_version` from `VERSION`, runs `gn gen` and `autoninja`, and logs progress every minute (steps done, compilers, commit charge).
   - `-BudgetMinutes` ends a chunk: exit 2 if it was still moving (a rerun resumes), 3 if no step finished and no compiler ran. `-KeepGoing` is trap 50; `-Jobs`, traps 54 and 74.
   - Alone, `build.ps1` builds `win-release`'s `chrome` and `mini_installer`; the supervisor adds `unit_tests` and `stedding_browser_tests`, the targets of `win-checks` (DCHECKs and the dangling-pointer detector), `win-asan` and `win-debug` (`docs/ARCHITECTURE.md`, "Build configurations").
   - Off the Mac, `stedding_browser_tests` depends on `//chrome:packed_resources` (patch 0070), so its build repacks `resources.pak` and the locale paks and the tests read that build's pages (S-213).
   - A browser or test binary running from the output directory blocks the build or its link (traps 70, 100).
4. `tooling/dev test all --no-build` (or one feature) runs the same filters against `out/win-release`.
   - `tooling/dev test browser --no-build` runs `stedding_browser_tests` in two legs through `timeout` (traps 56, 88): four at a time, two in the checks and ASan builds, which were not timed at four (`STEDDING_BROWSER_JOBS`), then the serial list one at a time; the default cap is 900 seconds. Every failed test runs again alone (`STEDDING_RERUN_ALONE`). The session must be connected (trap 59).
   - For a sanitizer build set `STEDDING_TEST_OUT=win-checks` or `win-asan`: the run-time flags are set for you, and findings print through `tooling/digest-sanitizer`. `STEDDING_TEST_LOG=<path>` keeps the raw output, one file per binary, emptied when a run starts.
   - A browser suite under ASan takes over an hour: `STEDDING_TEST_BUDGET_S=18000`, as the release gate sets.
   - From the Mac, `tooling/pc-round` runs a fix round on the PC: it gives the PC's Chromium files the Mac's uncommitted content (only files that differ, so each machine keeps its branding), builds the test binaries, runs the new tests `--repeat` times (two at a time, the serial list alone) plus `--suites` once, and prints each failure's first lines. A PC at another series commit is first moved to the Mac's (a bundle and `git reset --mixed`, its files untouched). `--only` sends some paths, so work in progress stays on the Mac. The PC's paths are in `.stedding-local` (`tooling/pc-round --help`).
5. Looking and driving, with the scripts in `tooling\win\`:
   - `capture.ps1` captures the window with neither focus nor input (trap 36).
   - `cdp.ps1` runs JavaScript in a page over the DevTools websocket, and can screenshot that page.
   - `uia-dump.ps1` lists every accessible view with its name and bounds (trap 37).
   - `hit-test.ps1` asks what the frame answers at each row, with no input.
   - `drive.ps1` uses the real pointer and keyboard, takes window-only screenshots, and reads rows by UI Automation and the visible page by DevTools; its guards are trap 27. Ask the operator once first.
   - `package-installer.ps1` writes the release installer into `dist/`.
   - `tooling/publish-release`, from Git for Windows, publishes that installer beside the Mac's DMG (ADR 0018).

## The Linux build

Linux ships beside the Mac and Windows (ADR 0039; `docs/PLATFORMS.md`). It is built in WSL2 on the Windows PC (Ubuntu 24.04; a shallow checkout on the distro's own ext4 disk, never `/mnt/c`) with the Mac's bash tooling; its real screen is a Hyper-V VM on the same PC. Linux-only code is patch 0210.

1. **WSL.** Over SSH the inbox `wsl --install` claims WSL is not installed and does nothing: install Microsoft's signed MSI from the WSL releases on GitHub (`msiexec /i <msi> /qn /norestart`; no reboot once Virtual Machine Platform is on), then `wsl --install -d Ubuntu-24.04 --no-launch --web-download`.
   - `%USERPROFILE%\.wslconfig`: `[wsl2] memory=48GB swap=32GB processors=32`, `[experimental] autoMemoryReclaim=gradual sparseVhd=true`.
   - In the distro, as root: a user with passwordless sudo; `/etc/wsl.conf` with `systemd=true`, that user as `default`, `appendWindowsPath=false`; and `Acquire::ForceIPv4 "true";` in `/etc/apt/apt.conf.d/99force-ipv4` (there is no IPv6 route, and apt stalls on it).
2. **Keep it up.** Closing an SSH session ends its processes, `setsid nohup` jobs included, so a one-off task in the signed-in session holds the distro: `tooling\win\run-in-session.ps1 -Script <keepalive.sh>`, the script `exec "/c/Program Files/WSL/wsl.exe" -d Ubuntu-24.04 -- sleep infinity` (16 h limit; start it again after `wsl --shutdown` or a reboot).
   - A long job is a one-off task of its own there, a Git-bash script running `MSYS_NO_PATHCONV=1 "/c/Program Files/WSL/wsl.exe" -d Ubuntu-24.04 -u <user> -- bash -l <job script>` (without `MSYS_NO_PATHCONV`, Git's bash turns the Linux path into a Windows one).
   - Over SSH the shell is PowerShell: send a script as base64, `wsl -d Ubuntu-24.04 -- bash -c 'echo <base64> | base64 -d | bash -l'`.
3. **The checkout.** In the distro: `git clone` this repository, `tooling/bootstrap-depot-tools`, `tooling/sync-chromium` (about ten minutes and 29 GB), `sudo src/build/install-build-deps.sh --no-prompt --no-syms --no-arm --no-android --no-chromeos-fonts --no-nacl`, `sudo apt-get install fonts-noto-color-emoji apt-utils createrepo-c rpm qemu-utils cloud-image-utils` (without an emoji font the Spaces' icons are empty boxes), `tooling/apply-patches`, `tooling/apply-branding`.
4. **Build.** `tooling/build-chromium linux-release chrome unit_tests stedding_browser_tests --budget 0`. The first build takes about 2 h 30 min and 11 GB; an incremental one of a few files, 30 to 60 s. The job count follows WSL's available memory (`STEDDING_LINUX_JOBS` sets it). `chrome/VERSION` carries the product's version (BACKLOG S-72), as on Windows.
   - From 0.7.8 every release also carries ARM64 (ADR 0041): once, Chromium's arm64 sysroot (`build/linux/sysroot_scripts/install-sysroot.py --arch=arm64` in the checkout), then `tooling/build-chromium linux-arm64-release chrome --budget 0`, cross-compiled into `out/linux-arm64-release` from the same tree (over two hours, even incremental). Nothing here runs it: its suites and real screen are GitHub's ARM runners (S-604).
5. **Tests.** `tooling/dev test unit --no-build`, `tooling/dev test browser --no-build`. Each binary runs under Chromium's `testing/xvfb.py` (Xvfb and openbox, through depot_tools' `vpython3`) on a 1600×1000 screen (`tooling/linux/xvfb-run.py`, `STEDDING_XVFB_WHD`; BACKLOG S-216), so no test window reaches a real screen; `STEDDING_TEST_DISPLAY=native` uses `$DISPLAY`. Linux takes Windows' serial list plus its own (`tooling/dev`). A browser leg needs `STEDDING_TEST_BUDGET_S=10800`.
6. **The VM** (Hyper-V on, which took one reboot of the PC). In WSL, `tooling/linux/vm-image.sh /mnt/c/HyperV/stedding-linux <public key files>` writes a 64 GB disk from Ubuntu's checked cloud image and a cloud-init seed; then, elevated on Windows, `tooling\win\linux-vm.ps1 -Dir C:\HyperV\stedding-linux`. The first boot installs GNOME (about ten minutes) and restarts into it, signed in, on X11 at 1920×1080.
   - The VM is `stedding-linux.mshome.net` from the PC, `ssh -J <pc> <user>@stedding-linux.mshome.net` from the Mac; WSL cannot reach it (two NAT networks), so files go through `C:` and the PC's `scp`.
   - `tooling/linux/vm-states.sh` captures the installed package in ten states for the visual review, and `tooling/linux/vm-buttons.sh` the window's buttons under three GTK button layouts, four states each (linux X6).
   - A capture is one window by its X11 id: `xwininfo -root -tree`, the window whose `_NET_WM_PID` is the browser's, `import -window <id>`. When the VM does not answer, Hyper-V's `GetVirtualSystemThumbnailImage` shows its console without a window or input.
7. **Packages and repositories.**
   - `tooling/linux/package.sh` makes the `.deb` and `.rpm` and the tarball of the `.deb`'s files (ADR 0040). `--arm64` makes the ARM64 set from `out/linux-arm64-release` into the same `dist/linux` (`stedding-stable_*_arm64.deb`, `stedding-stable-*.aarch64.rpm`, `stedding-<version>-linux-arm64.tar.xz`, `stedding-<version>-aarch64.AppImage`); each run replaces its own architecture's files and keeps the other's.
   - `tooling/linux/repo.sh`, after both, signs every `.rpm`, tarball and AppImage and makes the signed flat apt repository in `dist/linux/apt/` (both `.deb`s, `Architectures: amd64 arm64`), dnf's `updates/rpm/x86_64/repodata` and `updates/rpm/aarch64/repodata` (the aarch64 package's repository file reads the second), and `updates/linux/stedding.asc`; without the ARM64 set it indexes x86_64 alone and says so.
   - The key is `tooling/linux/signing-key.sh`'s, on the PC in WSL under `~/.stedding/linux-signing` with its passphrase DPAPI-protected, backed up on the release Mac in `~/.stedding/linux-signing/` with its passphrase in the login Keychain ("Stedding Linux signing key passphrase"). `repo.sh` reads the passphrase through Windows (`powershell.exe`), which a detached process (`setsid nohup`) cannot reach ("UtilAcceptVsock: accept4 failed"): run it in the foreground of a WSL session.
   - Before publishing, check on the VM: copy `dist/linux/apt` there, add it as a `file:` source with the key, `apt install stedding-stable`, launch, and upgrade from the previous release's package. The tarball, unpacked in the VM's home folder, must stop at start until `chrome-sandbox` is setuid root, then start and load a page (a locked keyring holds pages at its prompt; a test profile takes `--password-store=basic`).
   - The AppImage (`package.sh` needs AppImage's tools in `~/appimage-tools` and `zsyncmake` from the `zsync` package; `--arm64` also needs `runtime-aarch64` from AppImage/type2-runtime beside `runtime-x86_64`) must refuse with its dialog and exit 1 on the VM's Ubuntu, and start in WSL with `APPIMAGE_EXTRACT_AND_RUN=1` under Xvfb, its renderers in a user namespace of their own. The VM and WSL are x86_64, so none of the ARM64 files is tried here.
   - The Flatpak: `tooling/linux/flatpak.sh build` after `repo.sh`, in the foreground of a WSL session (it signs through `signing-key.sh with-agent`, which reads the passphrase through Windows). It needs flatpak, flatpak-builder and, in the user installation, Flathub's `org.freedesktop.Platform`, `org.freedesktop.Sdk` (it builds zypak) and `org.chromium.Chromium.BaseApp` (25.08). If dl.flathub.org's `flathub.flatpakrepo` loops on redirects, add the remote from `https://dl.flathub.org/repo/flathub.gpg` and `https://dl.flathub.org/repo/`. When a runtime's static delta answers 503, install it with `--no-static-deltas`.
   - Then `tooling/linux/flatpak.sh build --arch aarch64` adds the ARM64 build to the same repository, from the arm64 tarball, by running the aarch64 Sdk through qemu-user: it needs `qemu-user-static` (its `qemu-aarch64` binfmt entry enabled with the F flag, which systemd registers when WSL starts) and the same three runtimes for aarch64 (`flatpak install --user --arch=aarch64 flathub <name>//25.08`); the script checks both before it builds.
   - Check the x86_64 Flatpak on the VM: `flatpak install --user` from a local `.flatpakref` pointing at the built repository, start it, load a page, and update from the previous version's commit.
8. **Publishing**, after `tooling/publish-release` has made `v<VERSION>`:
   - On a slow or lossy line, send every platform's files at the same time. `tooling/publish-release` on the Mac makes the release as a draft and publishes it once the Mac's image is up; as soon as `gh release view v<VERSION>` shows the draft, send the other platforms' files into it, from whichever machine has the better line (`tooling/upload-assets <owner/name> v<VERSION> <files>`). `publish-release` on Windows and `tooling/linux/publish.sh` afterwards pass over what is up and do the rest: the notes and the site. If the Mac's upload fails, the draft stays with everything in it; run `publish-release` there again. Send the two `.deb`s for `linux-apt` in the same go: they are large, and waited for the rest at 0.7.12.
   - Copy the WSL clone's `dist/linux` to the Mac (through `C:` and `scp`) and run `tooling/linux/publish.sh <dir>` there (`--check` first). It checks the tarballs' and AppImages' `.asc`, that an ARM64 set, when there is one, is whole and in the apt repository and `SHA256SUMS`, and the apt repository as apt will (Release's hashes, both signatures by the key in `updates/linux/stedding.asc`) before uploading anything. It uploads both architectures' files and both `.deb`s, then the index and the signed Release files, and only then removes the old ones, so an installed copy never finds the repository half gone. Rerun a run stopped part way.
   - With the WSL clone's `~/stedding-flatpak` copied over the same way (both architectures built into it), run `tooling/linux/flatpak.sh publish <dir>` with `STEDDING_FLATPAK_REMOTE` set to the R2 bucket's rclone destination.
   - The PC's Git Bash cannot do this: its gpg fails the InRelease check, and the WSL path is no directory there.
   - Then commit `updates/rpm` and `updates/linux` from the WSL clone to `main`. `tooling/check-repo` refuses the index until the release holds the packages it names.

On WSLg the custom frame is off (Chromium does not know its window manager) and the window has no buttons; on GNOME they sit on the address row (linux X6). What Linux still lacks is `BACKLOG.md` S-216.

## Open items

Everything open is `BACKLOG.md`, in priority order; `PLAN.md` holds the owner's standing decisions and when an item is done. This file keeps no list of its own. What was built is `docs/PROJECT-LOG.md`. The current release's notes are in `docs/release-notes/`; every release's are on the [Releases page](https://github.com/ysalitrynskyi/stedding-browser/releases).

## The updater (Mac)

Sparkle 2 (ADR 0022, `docs/features/updates.md`).

- `tooling/fetch-sparkle` puts Sparkle 2.10.1 in the checkout at `third_party/stedding_sparkle/` (gitignored), with a `README.chromium` for the credits page; `tooling/build-chromium` runs it on every Mac build and sets `stedding_sparkle = true`, without which a build has no updater.
- The feed URL and the EdDSA public key are in `chrome/app/app-Info.plist`; the feed is `updates/appcast.xml` on `main`, served from GitHub. `build/apple/tweak_info_plist.py` writes `CFBundleVersion` from `VERSION` (Up11).
- Only a team-signed bundle starts the updater, so the ad hoc `out/release/Stedding.app` never replaces itself; tests pass `--test-type` and use `stedding::FakeAppUpdater`.
- The private key is in the release Mac's login keychain under the account `stedding` (`generate_keys --account stedding`) and in an offline backup, never in the repository. Without it no installed copy can be offered an update, and a new key reaches people only in a release they install by hand (ADR 0022).
- Offering a release is `tooling/publish-appcast` after `tooling/publish-release` ("Release channel").
- With automatic updates on, a launch checks ten seconds in when the last check is over an hour old, then every six hours while the browser runs (Up1, patch 0078).

**The local n-1 check**, before a release that changes the updater or its feed:

1. Sign two copies of one `out/release` build with the Developer ID (`STEDDING_SIGN_IDENTITY`) via `tooling/sign-release release --development` (it calls `sign_chrome.py --development --notarize none`), the older with a lower `CFBundleVersion`. Only the Developer ID will do: an Apple Development identity makes macOS ask for the "Stedding Safe Storage" key, and a relaunch without `--use-mock-keychain` waits on it (`docs/ARCHITECTURE.md`).
2. Before signing, set three keys in each copy's `Info.plist` (a build has only `SUFeedURL`): `SUFeedURL` to a local server (`http://127.0.0.1:<port>/appcast.xml`, which `NSAllowsArbitraryLoads` allows), `CrProductDirName` to a test folder that the relaunched copy keeps, and `SUDefaultsDomain` to a test domain, keeping Sparkle's keys off the real app.
3. Put a `First Run` file in the test folder: an empty or missing folder is filled from `~/Library/Application Support/Chromium` when that holds a Stedding profile (a Chromium profile is left alone, windows N8), and an unfilled folder without the file is a first run that restores no tabs.
4. Put the newer copy in a DMG signed with `sign_update`, write the feed with `tooling/appcast.py write --url ...`, sign it, and serve both with `python3 -m http.server`.
5. Run the older copy from a folder of its own: it fetches the feed and the image, the sidebar shows the pill, and `AXPress` (no pointer) or a quit installs the newer copy in place; the relaunch has the newer `CFBundleVersion`, and the test profile's tabs come back.

Both copies share the real app's defaults domain (`dev.stedding.Stedding`, from `branding/BRANDING`), where Chromium writes `LastRunAppBundlePath` and the migration its decision: export it before; afterwards delete it and import the export (`defaults import` alone keeps the test's keys), stop both copies, delete the test profile and its cache, and `defaults delete` the test domain.

Before a release that moves the pin or changes the updater, run the same check **from the release people have installed**: take its app out of its DMG, change the same three keys, and re-sign only the outer bundle with the same Developer ID:

```
codesign --force --sign <identity> --options runtime,library,restrict,kill --timestamp=none --preserve-metadata=identifier,entitlements,requirements
```

Nested code keeps the release's signatures. `--options` has to name the release's flags: once `--options` is given, `--preserve-metadata=flags` does not keep them. The newer copy is the new build, signed as above, with the next release's `CFBundleVersion`. Start the older copy with `--no-first-run` and seed `Default/Preferences` with `{"stedding":{"welcome":{"shown":true}}}` so the relaunch skips the welcome flow; a profile with no engine recorded can still open Chromium's search-engine chooser over the window (trap 76).

## The updater (Windows)

The browser's own updater (ADR 0023; its key, ADR 0026; `docs/features/updates.md` Up14–Up22).

- `chrome/browser/ui/stedding/app_updater_win.cc` is `stedding::AppUpdater` on Windows, started from `ChromeBrowserMainPartsWin::PostProfileInit`. `update_feed.cc` checks the feed's and the installer's Ed25519 signatures and picks the item, through the sandboxed XML parser; the feed URL and public key are constants in `update_feed.h`. The feed is `updates/appcast-windows.xml` on `main`.
- The version: `tooling/win/build.ps1` writes it into the checkout's `chrome/VERSION` before `gn gen` (S-72) as `<milestone>.<100 × major + minor>.<patch>.<beta n, 999 for a release>`, the milestone being the pin's: 0.6.1 on M157 is `157.6.1.999`. Chromium's own version stays on the next line, `CHROMIUM_VERSION`, which `version_info::GetChromiumVersionNumber()` returns for the user agent, the client hints, the Web Store, the component updaters and About. The file shows as modified, like the branding; `git checkout -- chrome/VERSION` restores Chromium's, as `tooling/sync-chromium` does before a sync. An unchanged version rebuilds nothing; a change rebuilds what includes the version headers.
- Only a copy the installer put in `%LOCALAPPDATA%\Stedding\Application` starts the updater (Up21), not `out\win-release\chrome.exe` or a test.
- The installer runs hidden, with `--do-not-launch-chrome --verbose-logging --log-file=...`. Chromium's in-use update leaves `new_chrome.exe` and the rename command in `HKCU\Software\Stedding`; `chrome::AttemptRestart`, or any quit, swaps it in (`chrome/browser/first_run/upgrade_util_win.cc`). `InstallerError` in that key is the installer's status: 30 is `IN_USE_UPDATED`, 31 `SAME_VERSION_REPAIR_FAILED` (`chrome/installer/util/util_constants.h`; trap 62).
- The private key is on the Windows release PC at `%USERPROFILE%\.stedding\update-key`, encrypted, its passphrase under DPAPI; `tooling/win/update-key.ps1 -Create` refuses to replace one, and `-Backup <folder>` writes its offline backup. Without the key no installed Windows copy can be offered an update.
- Offering a release is `tooling/win/publish-appcast.ps1` after `tooling/publish-release`.
- The schedule matches the Mac's (Up14, patch 0078). `--stedding-update-feed` points a copy at a test feed, still checked with the same key; plain http is allowed only for that feed, and only to this computer.

**The local n-1 check** is `tooling\win\update-n1.ps1`:

1. Build A at one `VERSION` and B at the next, packaging each with `tooling\win\package-installer.ps1`.
2. Install A over the installed copy with `tooling\win\test-installer.ps1 -Mode upgrade` from a one-off task, and read the registry from that task: an MSIX-packaged app's shell sees a virtualised copy with no `pv` and no uninstall entry (trap 40).
3. Write B's feed with `tooling\win\publish-appcast.ps1 -Installer <B> -Feed <dir>\appcast-windows.xml -Url http://127.0.0.1:<port>/<B's name>`, put B's installer in that folder, and run `update-n1.ps1 -Feed <dir>` in the signed-in user's session: it serves the folder, launches the installed A on a scratch profile with `--stedding-update-feed`, `--no-first-run` and the welcome already shown, and presses the pill through UI Automation (trap 118).
4. The log ends in `N1_DONE`; About and `HKCU\Software\Stedding`'s `pv` should then show B's version, and `new_chrome.exe` be gone.

`-TwoWindowPins` also checks the first launch's merge of each window's pins into the profile's store (ADR 0035, windows G19): before the update two windows of A pin pages with Ctrl+D, one address in both; after the restart each window must show the three pins once (`PINS_MERGED`), and the closed profile's `stedding.pins.store` one record each (`STORE_MERGED`). It presses keys, so it needs a connected session with nobody at the keyboard (trap 59).

## Release channel

Releases are GitHub Releases. `tooling/publish-release` creates one as the repository's latest, shown on the repository page and at `/releases/latest`; a test release is a side release (`tooling/publish-side`). `gh release list` names the latest; `tooling/dev status`, the pin and the patches. `VERSION` names the latest release, so a release starts by bumping it; the tag is `v` plus `VERSION`. macOS, Windows and Linux ship (ADR 0039). Installed copies update from the feeds in `updates/`, served from GitHub (Sparkle on the Mac, Stedding's updater on Windows), and Linux through its package system ("The Linux build", step 8); the site is not on that path (ADR 0014).

The Mac image is a DMG: the app is signed with the Developer ID and notarized, and `tooling/package-dmg` signs, notarizes and staples the image when that app is notarized and `STEDDING_SIGN_IDENTITY` and `STEDDING_NOTARY_ARGS` are set (`STEDDING_DMG_UNSIGNED=1` leaves it unsigned). The Windows installer is unsigned (S-56). Each file has its sha256 beside it.

**The Mac**, from the repository root with a clean tree:

1. Bump `VERSION`.
2. `tooling/dev build release chrome chrome/installer/mac:mac` (the About line is `stedding_version`; the second target is the signer's packaging directory).
3. Empty `dist/` (trap 140); `tooling/sign-release release` (`--check` first; it signs, notarizes and staples into `dist/signed/stable/Stedding.app`).
4. `tooling/verify-build --app dist/signed/stable/Stedding.app`, then `tooling/package-dmg release --app dist/signed/stable/Stedding.app`, which writes `dist/Stedding-<VERSION>-arm64.dmg` and its `.sha256`.
5. Run `syspolicy_check distribution` on that app, paste the checksum into `docs/release-notes/v<VERSION>.md`, commit, and push.
6. `tooling/publish-release --check`, `tooling/publish-release`, and try the release the way a user gets it (trap 47).
7. Offer it: `tooling/publish-appcast --check`, then `tooling/publish-appcast --push` on the operator's yes for that release (ADR 0022), which signs the image, writes and signs `updates/appcast.xml`, and commits it.
8. Fetch the feed from its raw.githubusercontent.com URL: it should match the commit, `sign_update --account stedding --verify` should pass, and the image downloaded from the release should match the feed's `edSignature` (`sign_update --verify <image> <signature>`).

What `publish-release` enforces:

- The release commit must be on the remote (push first); it pins the tag with `--target`, then fetches the tag GitHub created.
- It takes the image named for this `VERSION` and no other (`package-dmg` names it so and warns about any other image left in `dist/`), checks the sha256 against the file beside the image and the release notes, and checks the image's `.build` record: built for this `VERSION` with the platform's shipping configuration from this commit's series, the app not signed for development ([ADR 0044](decisions/0044-the-configuration-that-ships.md)).
- Once the release is out, it deletes from `dist/` earlier releases' images that a GitHub release carries, keeping this release's (`publish-appcast` signs it next) and any no release carries.
- The notes must name the pinned Chromium version (`Chromium <CHROMIUM_TAG>`, the tag in `tooling/chromium-version`) before any other: the website reads the first one from the release body, and its build fails without one.

**Windows** joins the same release from the PC:

1. Start `tooling/win/release-gate.sh <version> <previous>` in the signed-in user's session: `tooling\win\run-in-session.ps1 -Script tooling\win\release-gate.sh -Arguments '<version> <previous>'`. It runs the shipping evidence first: the `win-release` build and its suites, `package-installer.ps1`, `installer-gate.ps1` (the previous release updated by its own updater with pins in two windows, then the installer's cycle), the acceptance parts (with the operator's yes; else `--no-drive`), then the DCHECK build and its suites, then the ASan build and its suites. A sanitizer build after a wide change can take hours, so it comes last. Its log, `%TEMP%\stedding-gate\gate-<version>.log`, ends in `GATE_DONE`.
2. Use the installed build as release checklist item 13 says (`docs/ROADMAP.md#release-checklist`).
3. Paste the checksum under *Windows* in the notes, commit, push, and run `tooling/publish-release` from Git for Windows. Whichever platform publishes first creates the release; the other uploads into it, and the notes are refreshed (ADR 0018).
4. The Windows feed, on the PC after `git pull`: `tooling\win\publish-appcast.ps1 -Check`, then `-Push` on the operator's yes (ADR 0023). Push one feed at a time; both are commits to `main`.

**ARM64** (ADR 0041), from 0.7.8:

- `package-installer.ps1 -Arch arm64` packs `win-arm64-release`'s build as `dist\Stedding-<VERSION>-win-arm64.exe`; its checksum goes under *Windows* beside the x64 one, `publish-release` uploads both, and `publish-appcast.ps1 -Arch arm64`, a run of its own once the ARM check has passed, writes its `windows-arm64` item, keeping the x64 one.
- `release-gate.sh` builds `win-arm64-release` and packs its installer after the acceptance parts (`--no-arm` skips it; its marker is `ARM_DONE`).
- The ARM check (ADR 0041 point 4) is `.github/workflows/arm.yml` in its `check` mode, run on the files of a side release. On the PC, `tooling/arm-check files --linux <WSL's dist/linux>` makes those files and prints the two commands that publish the side release and start the check; `tooling/arm-check passed` says how it went, and the publishing tools refuse an ARM64 item until it has passed. The workflow's header names each file.
- Only after it passes do the ARM items go into the feed and the Linux repositories.
- A beta's check is Windows alone, Linux having no beta channel (ADR 0042): the side release holds the previous release's own ARM64 installer as `-from-win-arm64.exe`, the beta's installer and the feed copy, which `publish-appcast.ps1` writes on the beta channel; the workflow turns on "Get beta versions" in the earlier copy before it starts and skips the Linux job.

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
| `docs/PRIVACY.md`, `docs/FAQ.md` and `docs/SHORTCUTS.md`, read on GitHub by people who have the last release | nothing: they describe `main`, and what the last release does not have yet is marked "which is not out yet" or "from <version>" | take the marks out in the release's own commits (`git grep -n "not out yet\|is not in 0" docs`); PRIVACY's section on what earlier versions send stays for people who have not updated |
| stedding.dev's page after an update (`/thanks/updated/`) | what the release brought, each change with a capture and where its setting is: an entry in that repository's `src/data/whats-new.mjs` and its captures in `assets/whats-new/<tag>/`, pushed before the release; `publish-release` refuses a tag without one (decided 2026-11-02, as the release notes do not reach most people who update) | the captures, from the release's own build, light, window only (that repository's `README.md`, "What's new after an update") |
| The Linux repositories (the rolling `linux-apt` release; `updates/rpm` on `main`) | `tooling/linux/publish.sh` on the Mac, then a commit of `updates/rpm` and `updates/linux` ("The Linux build", step 8) | an apt upgrade on the VM from the previous release's package, through GitHub |
| The Homebrew cask (`ysalitrynskyi/homebrew-stedding`, `Casks/stedding.rb`) | its Bump workflow reads the release marked latest and the DMG's `.sha256`; `publish-release` starts it once the Mac image is in, and it runs every six hours. A release with no Mac image yet changes nothing | `gh workflow run bump.yml -R ysalitrynskyi/homebrew-stedding` |
| byearc.com's Stedding page (`/browsers/stedding`): an independent comparison of Arc replacements; its "like Arc" figure is weighted Arc parity (`/how-we-score`: Yes 1, Partial ½, No 0, rows weighted ×2, ×1, ×½ or ×¼) | nothing: its owner edits it by hand, from suggestions and from reading the releases, citing this repository's lines pinned to a commit | one suggestion per row the release changed, at `/browsers/stedding/update`, signed in with the maintainer's account (ask the operator): "New feature or release" for what shipped (Latest version every time; Platforms, Status or a feature row when the release changes them), "Something is wrong" for a value that was already wrong; 20 to 2,000 characters saying what the page says, what it should say and since which version, with rows judged by `/how-we-score`'s "counts as partial" column; one https source, pinned to a commit or the release's tag. Sent ones are listed with their review state on that page |

byearc's scored rows short of full on 2026-12-24, and the work that raises each: DRM streaming (S-270, on Google); Passkeys, no system keychain (S-239, on Apple); Mobile app (not planned). When one of these ships, its suggestion goes with the release's. Its forum (`/browsers/stedding/forum`) is where its readers post wishes and bugs for Stedding: read it with the GitHub issues, and answer there only when the operator says so.

Then nothing of the release's builds, tests and checks is left running or on disk: `tooling/leftovers --clean` on the Mac and `tooling\win\leftovers.ps1 -Clean` on the PC both end with "nothing left over" (trap 147).

Within the hour, the home page's download section should name the release, and this should carry its version:

```
gh api repos/ysalitrynskyi/homebrew-stedding/contents/Casks/stedding.rb --jq .content | base64 -d
```

The cask depends on the image's name (`Stedding-<version>-arm64.dmg`) and the `.sha256` beside it: a change to either is a change to `Casks/stedding.rb` in the same round.

When what a user installs changes (a new platform, a requirement, a file name, an install step), change every place that tells them, together: `README.md` (Download), `docs/INSTALL.md`, `docs/FAQ.md`, the cask (`depends_on`, `url`, `zap`), and on stedding.dev the download section (`src/pages/index.astro`), `content/copy.md`, `public/llms.txt`, the press kit's Platforms line and `/arc/`. Homebrew installs with `brew install --cask ysalitrynskyi/stedding/stedding`; the README, `docs/INSTALL.md` and the site's download notes say so.

**Release at least every five weeks, on a pin whose build date moves.** Chromium stops applying its built-in list of HTTPS-only sites once the build is 70 days old: `TransportSecurityState::IsBuildTimely()` in `net/http/transport_security_state.cc` is `(base::Time::Now() - build_time).InDays() < 70`, after which `GetStaticSTSState()` returns false. The date is the pin's commit, not the day of the build (`build/compute_build_timestamp.py` reads `build/util/LASTCHANGE.committime`), rounded down, since this is not an official build (S-168), to 05:00 UTC on the first Sunday of its month or of the month before. Read it from `out/<config>/gen/base/generated_build_date.h` rather than working it out; the list lapses 70 days after it.
