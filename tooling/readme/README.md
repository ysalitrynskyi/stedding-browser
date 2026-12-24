# tooling/readme/

The README's pictures and animation, made on a Mac from a build, the same way every time. What the animation shows: [docs/images/readme/STORYBOARD.md](../../docs/images/readme/STORYBOARD.md). [README.md](../../README.md) is written by `promote-readme.py` from `docs/readme-draft.md`.

| File | What it does |
|---|---|
| `capture-stills.sh` | **(macOS)** Every still, through `tooling/capture-state`: no input or focus change, so it runs while someone works. |
| `make-animation.sh` | The README's current animation, `demo.webp` and `demo-dark.webp`: the site's tour cut in each look as animated WebP, at the lowest priority, each shot on a whole frame once it settles, ending on the end card as one lossless frame. `START`, `SHOTS_END` and `END_FRAME` are times in the cut: measure them again for a new one. `make-animation.sh <tour-video> <out>`; copy the pair into `docs/images/readme/` after a look. Needs `img2webp` (`brew install webp`). |
| `record-demo.sh` | **(macOS)** The storyboard's animation, driven by `tooling/drive` with real input, recorded, then made into a GIF and an MP4. Modes: `check`, `layout`, `rehearse`, `record`, `convert`, `slideshow`, `probe`. |
| `steps/` | One steps file per scene, plus `setup` (the fixture) and `preroll` (pages loaded first), in `tooling/drive`'s language plus `glide` (one eased `move`, rendered by `media.py render`). |
| `captions.tsv` | One caption per scene and still: keys, then words. |
| `arc-demo-sidebar.py` | A made-up Arc sidebar for the `welcome-import` still, under a scratch home folder. |
| `media.py` | Seeded profiles, rendered steps, caption strips, the window's rectangle, the timeline that cuts the recording. |
| `common.sh` | Shared by both scripts: pages, local servers, pre-launch checks. |
| `pages/` | Two local pages, on localhost:5173 and localhost:8797 during a run. |
| `promote-readme.py` | Checks `docs/readme-draft.md`; `--write` replaces `README.md`. |
| `win-stills.ps1` | **(Windows)** `win-wide` and `win-rail`, light and dark, through `tooling/win/capture.ps1`. |
| `round-corners.py` | Clears a Windows capture's corners as Windows 11 rounds the window. |

## What it needs

- **Screen Recording** and **Accessibility** for the terminal (System Settings → Privacy and Security).
- A build in `out/release` (`tooling/dev build`), or an installed copy with `--app`, that has the capture params (`pin_tabs`, `folder_tabs`, `space_pin_tabs`, `drift_tabs`, `open_command_bar`); an official build lacks them.
- `python3` with PyObjC; `ffmpeg` and `ffprobe` (`brew install ffmpeg`, or `FFMPEG` and `FFPROBE`).
- Your own Stedding quit (no launching mode starts beside the same bundle id), or a copy passed as `--app`: `ditto` `out/release/Stedding.app`, give its `Info.plist` its own `CFBundleIdentifier`, `CrProductDirName` and `SUDefaultsDomain`, point `SUFeedURL` at nothing, and `codesign --force --deep --sign -`.
- Ports 5173 and 8797 free.

## Order of work

```bash
# 1. The stills. No input. <out> is any folder outside the repository.
tooling/readme/capture-stills.sh ~/Desktop/readme-media/stills
tooling/readme/capture-stills.sh ~/Desktop/readme-media/stills --with-new

# 2. The animation. Real input: only with the operator's yes, then hands off.
tooling/readme/record-demo.sh check    ~/Desktop/readme-media/demo
tooling/readme/record-demo.sh probe    ~/Desktop/readme-media/demo
tooling/readme/record-demo.sh layout   ~/Desktop/readme-media/demo
tooling/readme/record-demo.sh rehearse ~/Desktop/readme-media/demo
tooling/readme/record-demo.sh record   ~/Desktop/readme-media/demo
tooling/readme/record-demo.sh convert  ~/Desktop/readme-media/demo --offset -0.3

# 3. Look at every file, copy the chosen ones into docs/images/readme/, then:
tooling/readme/promote-readme.py
tooling/readme/promote-readme.py --write
```

`--with-new` adds `dark-pages`, `local-tabs` and `isolated-space` to the stills and to `slideshow`.

The scripts write only under their folder, never inside `docs/` or `tooling/`, and a rerun replaces a step's output. Pictures go into `docs/images/readme/` by hand, after a look. Never edit these scripts or `common.sh` mid-run: bash reads a running script by offset (`-z: command not found`).

The site keeps its own copies; its repository's README ("Screenshots and their close-ups") says which file goes where, and its close-ups are cut again after a change.

## The stills

`capture-stills.sh <out> [still ...]`, with `--list`, `--build` (the directory under `out/`, `release` by default), `--scheme light` or `dark` (all but `hero-dark`, always dark), `--keep-profiles`, and `--settle S` (seconds for pages, 18 by default). `capture-state` parks the pointer off the window once the Mac is idle ten seconds and will not capture under a resting pointer, which leaves a hover (`docs/HANDOFF.md`, trap 136).

Each still is `<out>/<still>.png`, 1800 px wide as `docs/images/readme/` keeps it (a narrower window as captured); raw captures are in `<out>/raw/`, a second window as `raw/<still>-2.png`; `<out>/captures.tsv` records still, file, version, time, fixture and arguments.

| Still | The state |
|---|---|
| `hero`, `hero-dark` | The demo fixture (`pin_tabs/4/folder_tabs/6`): four essentials, a nested folder, three Spaces |
| `spaces` | Five Spaces (the `spaces` fixture, `pin_tabs/2`) |
| `command-bar` | The bar open (`open_command_bar/true`) |
| `folders` | Two essentials and a nested folder (`pin_tabs/2/folder_tabs/5`) |
| `pins` | Three pins, the first wandered off (`space_pin_tabs/3/drift_tabs/1`) |
| `rail` | The rail (the seed's `collapsed`) |
| `private` | A private window (`--incognito`) |
| `welcome-<step>` | The welcome flow on `search`, `import`, `appearance`, `behaviour`, `default` or `keys` (`--stedding-welcome=<step>`); the dialog may be the second window |
| `dark-pages` | Dark pages (the seed's `force_dark_mode_enabled`) over Hacker News |
| `local-tabs` | The sample app and sample API, the app on screen |
| `isolated-space` | The `isolated` fixture: Personal, with its own session |

`media.py seed` writes the fresh profile, passed as a second `--user-data-dir` after `capture-state`'s, which Chromium's last-switch-wins rule makes the one used. Essentials, folders and pins come from the testing params about a second after the tabs exist.

`welcome-import` gets a scratch home holding `arc-demo-sidebar.py`'s sidebar, handed to the browser alone through `STEDDING_LAUNCH_ENV` (`tooling/lib.sh`).

### Looking at a still

A capture can pass every check and still be wrong. Look for:

- **No hover:** no bar along the sidebar's edge, no lit row (trap 136).
- **Every tab's icon:** a plain globe, or one with a spinner or dot, is still loading
  (trap 137); retake with `--settle 60` on a quiet machine.
- **Transparent corners**, not desktop or a solid colour.
- **A clean page:** no advert, banner, pop-up, cookie notice, political headline or AI
  product. Live pages change: on 2026-10-28 Wikipedia, MDN, GitHub and Hacker News each showed
  one of these, and example.com a dark theme (git history). Hence the map, GitHub's trending page, the
  Python tutorial and one day's Hacker News (`URL_HN_DAY` in `common.sh`).

## The pictures the README shows

`tooling/check-repo pictures` holds this table to `README.md`: a picture without a row, or
without words under it, fails. Fill in the third column from the picture itself, at the width
the README gives it. If nothing of Stedding is in it, the picture does not go in: until
2026-12-23 "apps from any page" was shown by another site filling its whole window, a stand-in
from before the feature was built.

| Picture, in `docs/images/` | What it is there to show | What of Stedding is in sight | Taken from |
|---|---|---|---|
| `readme/demo.webp`, `readme/demo-dark.webp` | The tour, in the reader's look | The window in every shot, with the shot's name over it | The tour film of 2026-12-22, 0.7.11 for Linux (`make-animation.sh`) |
| `readme/sign-in-work.webp` | Two sign-ins: the team's | The sidebar in the Studio Space, its session's dot, the address row | The tour's captures, 0.7.11 for Linux |
| `readme/sign-in-own.webp` | Two sign-ins: the same site, another account | The sidebar in the Weekend Space, its session's dot, the address row | The same |
| `readme/dark-before-after.webp` | Dark pages, off and on | The sidebar, and the address row with the moon lit; two captures of one page, joined along a slanted edge | The same |
| `readme/page-as-app.webp` | A page made into an app | The app's window, with its own icon and name, over a browser window with its sidebar | The same |

The last four are 2800 × 1760 captures cut by 3 px a side, 1600 px wide, corners rounded at
18 px, WebP at quality 88.

## The Windows pictures

`docs/images/win-wide.png` and `win-rail.png` come from the PC's `win-release` build (not
official, so the capture params work), with the demo fixture on GitHub's trending page.

1. On the Mac, seed four profiles: `media.py seed <dir>/wide-light --fixture demo
   --version-file VERSION --scheme light`, the same for `wide-dark` with `--scheme dark`,
   and `rail-light` and `rail-dark` with `--collapsed` added. Copy them to the PC.
2. Run `win-stills.ps1 -Exe <src>\out\win-release\chrome.exe -Profiles <dir> -Out <folder>`
   in the signed-in session; over SSH, register a one-off task with an interactive token
   (`New-ScheduledTaskPrincipal -LogonType Interactive`, `-Priority 4`), start it, read
   `<folder>\run.log` until it says `end`, then unregister it (trap 67).
3. `round-corners.py <in> <out>`: PrintWindow gives square corners where Windows 11 draws
   an 8 px radius.
4. Look at each as "Looking at a still" says.

A Windows page shows its scrollbar while it can scroll; the sidebar does not.

## The animation

`record-demo.sh <mode> <out>`, modes in the order of use:

- `check` renders the scenes' steps into `<out>/steps/`, checks them with `tooling/drive-window.py --check`, and checks each scene has a caption. Launches nothing.
- `probe` says whether `screencapture` or ffmpeg records frames, from two seconds of a screen corner.
- `layout` seeds a profile, starts the pages, waits for `--idle` seconds of no use (15 by default, at most ten minutes), and builds the fixture with `steps/setup.steps`. Fix the GUESS coordinates in `steps/` from `<out>/shots/` before a take.
- `rehearse` also runs the scenes unrecorded, each scene's start in `<out>/marks/`.
- `record` also records the window, then converts.
- `convert` remakes the GIF and MP4 from `raw.mov`, `recording.env` and `marks/`; `--offset` shifts cut and captions, which otherwise sync on the command bar opening.
- `slideshow --stills <capture-stills out>` makes a GIF and an MP4 from the stills, crossfaded, with captions: the fallback when the Mac cannot be left alone.

Default scenes: `hero colour bar spaces split dark end` (`--scenes` for others, `end` last); `rail` and `local` are out to stay under 40 seconds (`rail` anywhere before `end`, `local` after `colour`). Also `--scheme dark`, `--max-mb` (the GIF's budget, 8), `--show-clicks` (a ring at each click; `screencapture` only), `--keep-profile`.

The recorder is `tooling/record-window` when `swiftc` exists: the window alone ([docs/HANDOFF.md](../../docs/HANDOFF.md) trap 133). `--recorder screencapture` or `--recorder ffmpeg` record the screen (ffmpeg the whole display); the parser takes `auto`, `screencapture` and `ffmpeg`. Composition and the GIF: the storyboard's "Recording and conversion".

Between fixture and scenes the script stops if anyone used the Mac, as `tooling/acceptance/mac/run-mac.sh` does. Ctrl-C releases every key and button and stops browser, recorder and pages. `check`, `convert` and `slideshow` start no browser, so they run beside your own Stedding.

Outputs under `<out>`: `demo.gif`, `demo.mp4`, `timeline.txt` (scene starts and lengths, the offset and its source), `raw.mov` (delete it and `raw-clean.mov` when done), `steps/`, `marks/`, `shots/`, `logs/`, `work/`.

From `layout` and `rehearse`, check the coordinates against `shots/` and `marks/`: the essentials card, the two pinned rows, the folder headers, the sample app's row, the rest point, Reading's rows (`marks/split.png`). Chips and sidebar toggles use the acceptance runs' coordinates.

## Promoting the README

`promote-readme.py` rewrites `docs/readme-draft.md`'s links (written from `docs/`, where `tooling/check-repo` checks them) for the root and drops the HTML comment opening with "draft notes". It refuses while a `confirm-when-built` marker remains, a linked file is missing, or the animation (`demo.gif`, or `demo.webp` and `demo-dark.webp`) is over 8 MB. After `--write`, run `tooling/check-repo links` and delete the draft.
