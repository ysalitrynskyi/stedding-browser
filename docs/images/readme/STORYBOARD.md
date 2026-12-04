# The README's animation: storyboard

Since 0.4.0 beta 7 the README shows the site's tour cut, `demo.webp` and `demo-dark.webp` from `tooling/readme/make-animation.sh`, in the reader's look; `demo.gif` and `demo.mp4` are gone from it. This is the storyboard of the animation `tooling/readme/record-demo.sh` makes from [tooling/readme/steps/](../../../tooling/readme/steps/) (how to run it: [tooling/readme/README.md](../../../tooling/readme/README.md)): `docs/images/readme/demo.gif` and `demo.mp4` of the same take, what Stedding is in under 40 seconds, at a followable pace, looping without a seam. `media.py` flags a `timeline.txt` length outside 25 to 40 seconds.

## The picture

| | |
|---|---|
| Window | 1400 × 880 points (`tooling/drive`'s size), top left of the main display |
| Colours | Light; `--scheme dark` for dark. Page colours read best on light pages, and a night gradient bands in 256 colours |
| Frame | The window, rounded, on the brand's slate (#2F4858): a 28 px margin, then 12 px, then the caption lane, 1400 px wide |
| Captions | A 64 px lane; keys #99F6E4, words #F1F5F9; one per scene, a short blank between two in a long scene |
| Pointer | Visible, gliding on one eased `move` (0.3 to 0.6 s; 0.5 s by default), never jumping; no click ring unless `--show-clicks` (`screencapture` only) |
| GIF | 15 fps at 1200 px, then 12 fps at 1200, 1120 and 1040 px, until within 8 MB |
| MP4 | The same picture, 1400 px, 30 fps, H.264 (CRF 18, faststart) |

The pace: one idea per scene, opening on a still frame (its marker); one thing moving at a time; typing in two short bursts; dark pages on for two seconds.

## What is in the window

The fixture is built unrecorded from `common.sh`'s `DEMO_URLS`: `pin_tabs/4/folder_tabs/6` makes four essentials and a folder with a nested last tab; `steps/setup.steps` files four tabs into other Spaces, pins Django and PyPI, and names the folders by double-click (folders F4).

| Space | Colour, icon | Its tabs |
|---|---|---|
| Essentials | shared | GitHub trending, Swift, this week; MDN; DuckDuckGo; Hacker News. Not in Personal, which has its own session (spaces B6) |
| Work | Moss, 💼 | Pins Django and PyPI; folder Docs (MDN's CSS reference, nested folder Python with the tutorial); the sample app on localhost:5173; the project's repository |
| Personal | Plum, 🏠, its own session | OpenStreetMap, Lobsters |
| Reading | Clay, 📚 | NASA, Apollo 11 (Wikipedia) |

The first and last frames are Work on the Swift trending essential, the pointer at rest (150, 720).

## Pages

Still, sign-in-free, banner-free sites, plus a local page. A page that moves can steal the command bar's sync point. A split page is half the window wide and must keep its top colour there. If a header changes colour, pick a page with one strong top colour, put it in `common.sh` and the steps, and rehearse.

| Page | Address | Where it is | Check at rehearsal |
|---|---|---|---|
| Swift trending | github.com/trending/swift?since=weekly | First and last frame; first essential | Still; the row in its colour |
| Django | www.djangoproject.com | Work's first pin | The row is green |
| PyPI | pypi.org | Work's second pin; preroll clicks off any notice | The row is blue, no notice bar |
| OpenStreetMap | www.openstreetmap.org | Personal, in the command-bar scene; preroll closes its welcome and promotions | Tiles loaded; only the search in the side panel |
| NASA | www.nasa.gov | Reading; the split's dark left half | The row's left part is dark |
| Apollo 11 | en.wikipedia.org/wiki/Apollo_11 | Reading's page; the split's white right half | The page is white |
| Sample app | localhost:5173 (`tooling/readme/pages/sample-app/`) | A Work tab, teal top (#14B8A6), host and port in its row at Comfortable | The outline and host:port |
| Sample API | localhost:8797 (`tooling/readme/pages/sample-api/`) | The `local-tabs` still only | |

## Scenes

Coordinates are window points, reread from a layout run's `shots/setup-*.png` and a rehearsal's `marks/` when rows move. A scene runs from its marker to the next.

| # | Scene (`steps/`) | What the steps do | On screen | Caption |
|---|---|---|---|---|
| | `setup`, `preroll` | Cut: fixture built, quit, reopened; pages loaded; back to rest | | |
| 1 | `hero` | Nothing | Work: essentials, pins, folder, tabs; the address row in the page's colour | Stedding: an open-source, Arc-style browser built on Chromium |
| 2 | `colour` | Click Django's row, then PyPI's | The row turns green, then blue | The address row takes each page's own colour |
| 3 | `bar` | ⌘T, "open", a beat, "street", ↓, Return | The OpenStreetMap tab and its Space; Personal slides in, plum, with its session's mark | **⌘T** Search, open a site, or jump to any tab in any Space |
| 4 | `spaces` | Click the third chip | Reading slides in, clay, on Apollo 11 | **⌃1–⌃9** Spaces, each in its own colour, with its own cookies if you like |
| 5 | `split` | Drag NASA's row level onto the page's left half, hold, drop | Apollo 11 stays during the drag (tabs R61, splits J10); "Create split view" in clay; NASA left, Apollo 11 right, the address row dark over one and white over the other, ground over the gap (toolbar T41); the sidebar row becomes the split's two halves | Drag a tab onto the page for split view, the address row in each page's colour |
| 6 | `dark` | ⌥⇧⌘D, two seconds, ⌥⇧⌘D | Both pages and the row dark, then back | **⌥⇧⌘D** Every website dark at once, with no white flash |
| 7 | `end` | First chip, first essential, rest, hold | Work on PyPI, then the first frame; the split stays in Reading | stedding.dev · free and open source · macOS and Windows |

The split is made in Reading so the last frame equals the first. NASA's row is dragged because it is not on screen: a page dropped on itself makes no split (splits J13); confirm it from `marks/split.png`. `rail` (⌘S) and `local` (a click on the sample app) are written but left out to stay under 40 seconds; `--scenes` adds them, `local` right after `colour`. Spaces switch by chip and the fixture returns with ⌥⌘←, since macOS takes ⌃1–⌃9 once a second desktop exists.

## Left out of the animation

Folders and a wandered pin are too small at GIF size; the rail, archive, little windows, page apps, the Arc import, the welcome flow and private windows would each push past 40 seconds. Stills, clips or README lines show them.

## The clips

Four clips, once in the README under Highlights; no longer carried, and their steps files are not in `steps/`. Each was one `tooling/drive` run on a fresh demo fixture (`steps/setup.steps`), synced by opening the command bar once, 1200 px wide with no caption lane; the two sidebar clips show the top left 760 × 478 points at 1.5 times.

| File | What happens |
|---|---|
| `clip-pinned-folder.gif` | Work: the Docs folder dragged by its header to between the Django and PyPI pins |
| `clip-space-scroll.gif` | Work on Django: four sideways wheel notches, Personal, Reading, Personal, Work, back to its last tab |
| `clip-little-window.gif` | Reading: `open -a <app> https://docs.djangoproject.com/en/stable/` opens the little window; Open in Stedding moves it in |
| `clip-pin-close.gif` | Work: ⌘W sleeps Django's wandered pin at home; a click wakes it there |

A take needs glides that do not ease out over a tab row (its hover card stays up through a drag), and a little window launched without `--window-size` and `--window-position`, which `tooling/drive` passes to every window ([docs/HANDOFF.md](../../HANDOFF.md) trap 26).

## Real input only where nothing else shows it

Stills and everything a seed or param can make need no input (`tooling/readme/capture-stills.sh`, through `tooling/capture-state`). Motion takes one driven run with the real pointer and keys, after the Mac has been idle and stopping if anyone touches it; else `record-demo.sh slideshow`.

## Recording and conversion

- **Recorder.** `tooling/record-window` when `swiftc` exists (trap 133); else `--recorder screencapture` (the window's rectangle) or `--recorder ffmpeg` (the whole display), tested by `record-demo.sh probe`. Both need Screen Recording.
- **Clock.** Each scene's `shot` file time is its boundary. The command bar opening in scene 3, about 0.15 s after its marker, is the largest change near it and gives the recorder's delay; `--offset` overrides it.
- **Composition.** The first marker, captured by window id, has transparent corners whose alpha cuts every frame; the window sits on slate over the caption lane. Convert paints an active window's traffic lights over the system's capture badge, kept as `raw-clean.mov`.
- **GIF.** `palettegen` (256 colours, every frame), then `paletteuse` with ordered (Bayer) dithering at scale 4, redrawing only changed rectangles, so flat colour does not shimmer; `mpdecimate` drops repeated frames.
- **MP4.** H.264, CRF 18, faststart.

## Before a take

- The operator's yes for real input; nobody at the Mac.
- Their Stedding quit, and Arc and any clipboard manager, which take chords from every app.
- Do Not Disturb on with a screen recorder.
- One desktop in Mission Control is safest.
- At least 1400 × 880 points of display under the menu bar.

## Checks on the result

- `layout`: the coordinates in `steps/` match the fixture's pictures.
- `rehearse`: each frame in `marks/` is its scene's start; `marks/dark.png` is the split as dropped.
- `demo.mp4`: captions on their scenes, no pointer jump, white flash, banner or hover link address, first and last frames the same.
- `timeline.txt`: 25 to 40 seconds. `demo.gif`: 8 MB or less.
