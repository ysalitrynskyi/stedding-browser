# Product specification

**Stedding targets full functional parity with Arc** (`decisions/0011-full-arc-parity.md`),
and goes past it where newer Arc-style browsers showed what people want (`ROADMAP.md` M10,
`decisions/0021-ideas-from-nook-and-aura.md`). This is the inventory, in Arc's terms, with
Stedding's names where they differ: Favorites are **essentials**, Air Traffic Control is
**routing**, Little Arc is the **little window**. Arc is a fixed target: it stopped on
2026-12-22 (`VISION.md`, "Competitors").

Each item names its tier and its home: a spec under `features/` (**the detailed truth**,
with tests and build state), a `BACKLOG.md` id, or the decision that deferred or cut it.
The order of work is `BACKLOG.md`.

An item's status is the state of the spec rows it cites: built, partial, gap, planned or
withdrawn, each built or partial row's test one the series defines and a sweep runs
(`tooling/check-repo tests`). `tooling/check-repo status` fails a citation of a row that
does not exist.

## How to read this

| Tier | Meaning |
|---|---|
| **[1.0]** | Required for parity. Ships before 1.0. |
| **[post-1.0]** | Real Arc behaviour, deferred deliberately, with the reason stated. |
| **[needs decision]** | Conflicts with an out-of-scope item in `ROADMAP.md`, or needs infrastructure we lack. |
| **[not applicable]** | A property of Arc's business, not a browser capability. |
| **[deferred]** | Real Arc behaviour, not in the first releases (ADR 0012). |
| **[never]** | Decided against for good (ADR 0020). |
| **[cut]** | Taken out by the owner's decision of 2026-09-26 (`PLAN.md`, decision 4; patch 0055 applied them). |
| **[M10]** | Beyond parity: `ROADMAP.md` M10, from written descriptions (ADR 0021). Not a condition of 1.0 unless it says so. |

"No spec row yet" marks a feature whose only home is this document.

All three platforms ship in every release (`decisions/0039-linux-ships.md`, amending
`decisions/0006-platform-order-macos-first.md`); one-platform behaviour is in its spec,
Linux's in `features/linux.md`. Shortcuts are Arc's macOS chords; on Windows and Linux ⌘
reads as Ctrl and ⌥⌘ as Ctrl+Alt (`features/windows.md` N7) unless a row names Chromium's
chord. Every chord and divergence: `features/shortcuts.md`, `SHORTCUTS.md`.

---

## 1. Sidebar and tabs

The sidebar's layout is in "UI spec" below (`features/sidebar.md` Y44).

- **Sidebar** **[1.0]** — vertical tabs on Chromium's own (ADR 0010). `⌘S` closes it to a
  rail or, as a setting, hides it (`features/sidebar.md` Y19, Y59–Y61;
  `features/settings.md` T37, T38; GitHub issue 138). Chromium's horizontal tabs stay, with
  Spaces, pins and folders (`PLAN.md` decision 1); the strip starts with the Space on screen,
  which lists the Spaces (`features/spaces.md` B53).
- **Row height, text size and appearance** **[1.0]**, Stedding's own (`features/sidebar.md`
  Y1, Y2; `features/settings.md` T41–T43).
- **The address in the sidebar** **[1.0]** — as in Arc; a setting, off by default
  (`features/sidebar.md` Y46).
- **Pinned Tabs** **[1.0]** — per Space, never auto-archived; `⌘D` pins. **A link leaving the
  site opens Peek (§5).** Option-click on the favicon, or Reset to Pinned Page, goes home;
  `⌘W` sleeps a pin at home while "⌘W on a pinned tab puts it to sleep" is on, as it is at
  first (`PLAN.md` decision 11). In every window (ADR 0035; `features/pins.md`).
- **Favorites** **[1.0]** — essentials, in every Space and window; a Space with its own
  session has its own (`PLAN.md` decision 14, ADR 0028; `features/spaces.md` B6,
  `features/sidebar.md` Y33).
- **Unpinned Tabs** **[1.0]** — auto-archived only once the user picks a time (§11); `⇧⌘K`
  clears them (`features/spaces.md` B17, B20).
- **Folders** **[1.0]** — not tab groups (ADR 0013). They nest, **their tabs never
  auto-archive**, and a folder can join the pinned run, its tabs then pins (`features/folders.md` F38). Essentials
  take no folder.
- **Separators** **[1.0]** — `features/sidebar.md` Y45; `features/folders.md` F50, F51.
- **Bookmarks** **[1.0]**, diverging — Arc has none; Stedding keeps Chromium's, and **Turn
  Bookmarks into Pinned Tabs** converts them on request (`features/import.md` I13–I16).
  Converting them automatically after an import is **[cut]**.
- **Tab switching** **[1.0]** — `⌥⌘↑/↓` in sidebar order; `⌘1`…`⌘8` the Nth visible row,
  `⌘9` the last (`PLAN.md` decision 5; `features/tabs.md` R10–R13); `⌃⇥` recent tabs
  (`features/switcher.md`).
- **Favicons, audio indicator and mute** **[1.0]** — mute with `⌃M` (`features/tabs.md` R18,
  R29, R54).
- **Collapse Pinned Tabs** **[1.0]** — per Space (`features/pins.md` H17).
- **Previews on hover** — Arc's per-site glance (mail, events, pull requests) is
  **[post-1.0]**, a bespoke integration each; the hover card, a picture of the page, is
  **[1.0]** (ADR 0020; `features/pins.md` H8, H19–H23).
- **Rename tab** **[1.0]** (`features/tabs.md` R14–R17). **Multi-select tabs** **[1.0]**
  (R20–R22).
- **Sleeping tabs** **[1.0]** — by hand, per Space once left (Never by default, `PLAN.md`
  decision 3), on a timer, and at launch for all but the selected tab (`features/tabs.md`
  R6, R39–R48).
- **Drag a tab out** **[1.0]** — into a window with the same Spaces (`features/windows.md`
  G1); else a Blank Window (§5).
- **Sidebar export** **[1.0]** — Export Space…, Export all Spaces…, Import sidebar…
  (`features/sidebar-file.md` Sf2, Sf6; `features/import.md` I18, I20). Scheduled backups
  and the version-2 catalog are **[cut]**; sync is §10.
- **Copy URL, and copy as Markdown** **[1.0]** — `⇧⌘C`, `⌥⇧⌘C`, without tracking parameters
  (`features/copy-link.md`).
- **Reopen closed tab** **[1.0]** — `⇧⌘T`, Chromium's.
- **Child tabs** **[M10]** — opened under their page; indenting is a setting, off by default
  (`features/tabs.md` R56–R60).
- **Undo after closing tabs** **[M10]** — off by default (`features/tabs.md` R25–R30).
- **The sidebar on the right** **[M10]** — `features/sidebar.md` Y34–Y43.

## 2. Spaces

- **Spaces** **[1.0]** — one tab strip filtered by the active Space (ADR 0015), one Space
  list for every window (ADR 0016; `features/spaces.md`). `⌃1`…`⌃9`, `⌥⌘←/→` or a sideways
  scroll switch (`PLAN.md` decision 15); a swipe follows the fingers on the Mac and steps on
  Windows (B35, B39).
- **Create, rename, reorder, delete** **[1.0]** — deleting asks and moves the tabs; only the
  last Space cannot be deleted (`PLAN.md` decision 7; `features/spaces.md` B5, B27).
- **Theme and icon** **[1.0]** — any emoji and colour, one per look or a gradient of two if
  wanted (`features/spaces.md` B41–B44, B54). Not built: the command bar's selected row in the
  Space's colour.
- **Locked Spaces** **[1.0]** — a Space's tabs hidden until Touch ID, Windows Hello or the
  account's password; hidden, not encrypted (`features/spaces.md` B55, ADR 0049).
- **Per-Space sessions** **[1.0]** — a Space's own cookies, cache and site storage, shareable
  by name; off by default. Extensions, settings, history and passwords stay on the profile.
  A `StoragePartition`, not a profile (ADR 0019, ADR 0034; `features/sessions.md`).
  Per-Space extensions need a later ADR.
- **Move tabs between Spaces** **[1.0]** — `⌥⇧⌘←/→` among others (`features/spaces.md` B12,
  B22).
- **Air Traffic Control** **[1.0]** — routing rules and a default Space for outside links
  (`features/routing.md`); Arc's routes are imported (`features/import.md` I48).
- **Focus and Hide Other Spaces** **[1.0]**, Stedding's own (`features/focus.md`,
  `features/share-coat.md`; the rest is `S-61`).
- **Live Folders** — a pinned folder of the user's open GitHub pull requests, by a read-only token they make.
  Planned **[post-1.0]**, released early in 0.6.0 (ADR 0036, `features/live-folders.md`). From 0.8.2 also a
  folder of an RSS or Atom feed's newest posts (ADR 0050).
- **Live Calendars** **[post-1.0]** — a pinned countdown to the next event, with a Join button. No spec row yet.
- **Share Space**, **Share Quote** **[needs decision]** — a hosted link: needs hosting we do
  not have, and the sharer cannot delete it. Exporting a Space is §1.
- **A throwaway Space, Copy Tab to Space, a clipboard fenced per Space** — **[cut]**
  (`features/throwaway.md`, `features/clipboard.md`, `features/sessions.md` S14–S15).

## 3. Command bar

- **Command bar** **[1.0]** — Arc's new tab, URL entry, search, tab switcher and action
  palette in one. `⌘T` opens it, open tabs from every Space first; `⌘L` with the page's
  address (`features/commandbar.md`). The address row shows the whole address
  (`features/toolbar.md`).
- **Actions mode** **[1.0]** — `⇥` in an empty bar, a leading `>`, or `⇧⌘P`
  (`features/commandbar.md` K8–K17, K22, K28, K29). Not every setting has a row (`S-158`).
- **Site Search** **[1.0]** — a search engine's keyword, then the query; `@Space` narrows to
  a Space (`features/commandbar.md` K18, K19, K27).
- **Full URL in Toolbar** **[1.0]** — on by default; `⇧⌘D` toggles it (`features/toolbar.md`
  T8–T12).
- **Instant Links** **[needs decision]** — `⇧↵` opens the top result, not the results page. No spec row yet. The
  "Folder of …" variant is AI and **[never]** (§8).
- **Ranking** **[1.0]** — a fixed order, not a score (`features/commandbar.md` K2).

## 4. Split View

- **Split View** **[1.0]** — on Chromium's own: `⌃⌘N`, Chromium's `⌥⌘N` (which Arc takes
  while it runs, `S-79`), a tab dropped on the page (`features/splits.md` J10–J15) or on
  another tab's row, as in Arc (J17, J18; GitHub issue 131). Stacked panes are drawn (J7).
  A split holds up to four panes, in a row or a grid of two by two, as Arc's does: a tab
  dropped on a pane's half or on the split's row, `⌃⌘N` or the command bar's "Add Tab to
  Split" adds one (J20–J30, `S-632`).
- **A split is a tab** **[1.0]** — one row and one unit; it survives a restart, and `⌘W`
  closes the pane on screen (`features/splits.md` J1–J5).

## 5. Transient windows

- **Peek** **[1.0]** — a pin's or essential's link that leaves its site opens over the page
  or, as a setting, in a little window; "Open as Tab" (`⌘O`) and "Open in Split View"
  (`⇧⌘O`) move it in without a reload. On by default (`PLAN.md` decisions 2 and 19; `features/peek.md`).
- **Little Arc** **[1.0]** — the little window, for links from other applications; `⌘O` and
  `⇧⌘O` as in Peek. No Space commands (`PLAN.md` decision 9); never closed for idling (the
  idle close is **[cut]**) (`features/little.md`).
- **Folder peek** **[post-1.0]** — hover a closed folder, search or scroll it, and open one
  tab without expanding it. No spec row yet.
- **Blank Window** **[1.0]** — shares no Spaces, `⌥⇧⌘N` (`features/windows.md` G4).
- **Incognito Window** **[1.0]** — nothing reaches the sidebar, session or archive
  (`features/private.md`).
- **A page already open in another window** **[M10]** — Show Here or Go to Window
  (`features/windows.md` G12).

## 6. Boosts — [basic part built; the rest deferred]

Zap and a site's own CSS are built (`features/boosts.md`; `PLAN.md` decision 47), with no
scripts; sync carries them. The rest stays deferred by
`decisions/0012-defer-boosts-and-easels.md`, amended 2026-12-09; why, and what brings it
back: `ROADMAP.md` ("Deferred, with the intent to return").

- **Boosts** — per-site restyling (colour, inverted lightness, contrast, font presets, size),
  with **full CSS and JavaScript editors**.
- **Zap** — hide a page element on that site.
- **Sharing Boosts** — Arc's hosted gallery; worth having only as a Boost file.

## 7. Easels and captures

- **Captures** **[1.0]** — the page, a region or the whole document, as a PNG in Downloads
  and on the clipboard (`features/screenshot.md`).
- **Easels** **[deferred]** — whiteboards (ADR 0012).
- **Arc Notes** **[not applicable]** — Arc removed them.
- **New Documents** **[1.0]** — rows opening a service's .new address
  (`features/commandbar.md` K28).

## 8. Arc Max (AI) — [never]

Arc Max: previews on hover, tidy titles, downloads and tabs, Ask on Page, Instant Links,
ChatGPT in the command bar.

**Stedding ships no bundled model** (`decisions/0020-no-bundled-model.md`): no command-bar
chat, Ask on Page, "Folder of …", agent holding a Space's cookies, or Nook's and Aura's AI
features (ADR 0021). The halves without a model stay: downloads by day
(`features/sidebar-panels.md`), the hover picture (§1), and perhaps tidy titles as an optional
local heuristic (no spec row yet).

## 9. Media and downloads

- **Picture-in-picture** **[1.0]** — `⌥⇧⌘P`; popping out when the tab is left is a setting,
  off by default (`features/player.md` Mp2, Mp4, Mp5).
- **What's playing** **[1.0]** — a sidebar card for background sound, on by default
  (`features/player.md` Mp3, Mp7–Mp11). The card can hold the video too (Mp1, Mp12).
- **Downloads** **[1.0]** — Chromium's, with a progress ring (`features/toolbar.md` T14,
  `features/sidebar-panels.md`).
- **History and Downloads panels** **[M10]** — on by default (`features/sidebar-panels.md`).
- **Library** **[1.0]** — archive, captures and downloads together. Not built
  (`features/library.md`, `S-61`).

## 10. Profiles, windows, sync

- **Profiles** **[1.0]** — Chromium's. Where Arc binds a profile to a Space, Stedding gives
  the Space its own cookies (§2); Arc's profiles import as sessions (`features/import.md`
  I8).
- **Multi-window and multi-display** **[1.0]** — the same Spaces, pins and essentials in
  every window but a Blank Window (ADR 0016, ADR 0035; `features/windows.md`).
- **Arc Sync** **[1.0, without a service]** — no account or server (`ROADMAP.md`). Off by
  default, the sidebar syncs through the user's own synced folder (ADR 0029) or WebDAV or
  S3 storage (ADR 0032), and with it, each by its own box, open tabs, Boosts, settings and the
  extension list (ADR 0037); history and passwords never (`features/sidebar-file.md`; what each
  sends, `PRIVACY.md`).
- **Recovery Card**, **Arc account and sign-in** **[not applicable]** — no account.

## 11. Archive, history, search

- **Auto Archive** **[1.0]** — Arc's is 12 hours, always on; Stedding's is Never until the
  user sets a time, which the welcome flow asks (`features/archive.md` A6,
  `features/welcome.md` W12).
- **View and restore the archive** **[1.0]** — `features/archive.md` A7–A11.
- **History** **[1.0]** — `⌘Y` on the Mac, Ctrl+H on Windows; a sidebar panel **[M10]**
  (§9).
- **Find in page** **[1.0]** — `⌘F`, Chromium's.

## 12. The rest

- **Keyboard shortcut customisation** **[1.0]** — `features/shortcuts.md` Z5, Z10–Z22.
- **Site Control Center** **[1.0]** — Chromium's page info with Stedding's controls
  (`features/site-controls.md`); the blocker's switch is the address row's shield
  (`features/blocker.md`).
- **Developer Mode** **[1.0]** — a localhost page keeps the address row and a marked tab
  (`features/toolbar.md` T11, `features/local-tabs.md`). The rest is `S-117`.
- **Extensions** **[1.0]** — full Chrome Web Store compatibility, a hard requirement. `⌘E`
  (Ctrl+Alt+E on Windows) runs one (`features/toolbar.md` T13, T39, T40).
- **Import from another browser** **[1.0]** — Arc in one step, on the Mac and Windows; Dia,
  Safari's export file, Chrome, Edge, Brave, Vivaldi and Opera **[M10]**; Chromium's
  importers beside them (`features/import.md`, `features/welcome.md` W3). Not Dia's
  sidebar (I33).
- **Page translation** — shipped in 0.7.4: Chromium's Translate on the computer, no key, no
  page text sent (ADR 0038, `features/translate.md`, `S-577`).
- **Progressive Web Apps** — Arc does not install them; no tier is decided. Any page can
  become an app ("Add to Dock…" on the Mac, "Install page as app…" on Windows) with its
  Space's session (ADR 0025; `features/web-apps.md`).
- **Arc Search (iOS/Android)** **[not applicable]** — mobile is out of scope
  (`ROADMAP.md`).

## 13. Beyond parity (M10)

What Arc never had, rebuilt from written descriptions of Nook and Aura, never copied
(ADR 0021). Besides the **[M10]** items above:

- **Ad and tracker blocking built in**, on Chromium's subresource filter, a switch per site.
  Off by default; lists fetched at run time, never built in (ADR 0030, still proposed;
  `features/blocker.md`). Later slices: `S-88`.
- **Clean links on every page opened** — tracking parameters removed, known redirect pages
  skipped; off by default (`PLAN.md` decision 20;
  `features/clean-links.md`).
- **Web apps keep their own keys** — the first press goes to the page, a second within a
  second to Stedding (`features/shortcuts.md` Z31; checks owed, `S-90`).
- **Dark mode for web pages**, on Chromium's own — off by default
  (`features/dark-pages.md`).
- **Smaller things.** Built: clear a site's cookies and reload (`features/commandbar.md`
  K24), folder verbs (`features/folders.md` F30–F33), a pin's home edited by hand
  (`features/pins.md` H15), Close Duplicate Tabs (K26), the page flush against the window
  (`features/sidebar.md` Y23), a middle click on empty sidebar opening the command bar
  (Y24), a switch for the hover link address (`features/page.md` U9), a PDF opened in the
  system's viewer (`features/toolbar.md` T65).

---

## What parity does not cover

**AI (§8)**, closed by ADR 0020; **sync (§10)**, with no account or server; **hosted
sharing (§2, §6)**: Share Space, Share Quote, the Boost gallery. So "full parity" means
Arc's local, offline capabilities, gaps listed. With Boosts and Easels deferred
(ADR 0012), the target until that is revisited is **parity minus Boosts and Easels**.

## Where we deliberately differ

No account. Auto Archive off until you pick a time, and little windows never closed for
idling. An address row with the whole address. Bookmarks beside pinned tabs. Chromium's
horizontal tabs one switch away. No telemetry (`PRIVACY.md`). No bundled model, Space intern
or command-bar chat (ADR 0020). Open source under BSD (ADR 0002).

## UI spec

A close, measured match of Arc's window chrome, from screenshots of Arc on macOS; where this
section disagrees with one, the screenshot wins and this is corrected. Behaviour and tests
are in `features/sidebar.md`, `features/toolbar.md`, `features/tabs.md`, `features/page.md`
and `features/commandbar.md`. Chromium's vertical tab strip supplies the tab model
(`decisions/0010-ride-upstream-vertical-tabs.md`), not the appearance.

### The layout

The page sits on a rounded card, the window's ground a mat around it (the `card_gutter`,
6 DIP; none on the sidebar side). The address row is the card's top, in the page's colour
(its top edge, else `theme-color`, else its background; `features/toolbar.md` T3, T7, T15,
T31). With the sidebar hidden, or in full screen with no address row, the page is edge to
edge (`features/sidebar.md` Y19, `features/toolbar.md` T33); "Page flush against the
window", off by default, does it beside an open sidebar (`features/sidebar.md` Y23).

### Targets and shipped values

Arc's values are pixels measured on a 2000×1293 screenshot. Stedding's are DIP, the
`SteddingArcStyleWindow` feature parameters' defaults
(`chrome/browser/ui/stedding_ui_metrics.cc`, patch 0002), unless measured on a capture.
Comfortable density is the match below (sidebar Y1).

| Element | Arc reference | Stedding |
|---|---|---|
| Sidebar width | ~352 px, user-resizable, persisted | 352 default; 126 to 480 (`features/settings.md` T7, `features/sidebar.md` Y18) |
| Card corner radius | ~12 | 12 (`contents_corner_radius`); the address row owns the top corners while it shows (toolbar T16) |
| Card gutter | the mat around the page | 6 (`card_gutter`) at the top, right and bottom |
| Address row | thin, on the window ground | 33 on the capture below: 28 DIP buttons (`toolbar_button_height`), a 25 DIP field (`location_bar_height`); Chromium's is 46 |
| Tab row height | ~48 | 44 (`vertical_tab_height`); 36 and 30 at Compact and Dense (sidebar Y1) |
| Favicon | ~18, left inset ~28 | 18 (`tab_favicon_size`), 16 at Compact and Dense; in the rail 22, 20 at Compact and Dense (sidebar Y1, Y8) |
| Active tab | a filled rounded rect, radius ~10, inset ~10 | radius 10 (`vertical_tab_corner_radius`); 8 and 6 at Compact and Dense (Y1) |
| Essentials | cards at the very top, ~150×50, radius ~12, icon only | 50 tall (40 and 34 at Compact and Dense); up to four a row by default, a lone card spanning it; 2, 3, 5 or 6 from Settings (Y33) |
| Space switcher | ~24 icons at the bottom, one per Space, then `+` | 24 DIP chips, 12 DIP apart; when crowded, 4 DIP gaps, then 16 DIP chips, then 6 DIP dots for inactive Spaces (`features/spaces.md` B11, B24). In the rail past four Spaces, the active chip leads, with dots two to a line under it (`features/sidebar.md` Y56) |

### Sidebar, top to bottom

| Element | What it is |
|---|---|
| **Essentials** | In every Space, but a Space with its own session shows its own (ADR 0028) |
| Space title | With two or more Spaces; opens the Space menu (spaces B16) |
| Space-pinned tabs | Pins and pinned folders (folders F38) |
| Clear line | `Clear` closes the unpinned tabs (spaces B17, B20) |
| `New Tab` row | Opens the command bar |
| Unpinned tabs | The rest, folders among them |
| Archive line | Archived at the start, History at the end (sidebar Y44, sidebar-panels Pn15) |
| **Space switcher** | Downloads button, Space chips, `+` |

### Address row

Back, forward and reload at the left; extension icons and the app menu at the right; no
avatar, no omnibox background or border. At rest the whole address sits centred, the host
brighter (`features/toolbar.md` T18, T28–T30). Arc's bare host is Chromium's "Always show
full URLs" switched off from the field's menu; it starts on.

### Command bar

![The command bar](images/ui-command-bar.png)

⌘T opens a centred overlay, not a focused omnibox, mixing tabs from every Space (labelled
with their Space) and suggestions (`features/commandbar.md`); hence one tab strip for every
Space's tabs (ADR 0015).

### How it is checked

![The Stedding window, 0.4.0 beta 1](images/ui-current.png)

The pictures are 0.4.0 beta 1, dark, two essentials, a page that stays light (Hacker News).
The four Spaces add `extra_spaces/3/space_pin_tabs/1`, the command bar
`open_command_bar/true`, the welcome flow `--stedding-welcome=search`. Retina captures
halved to 1400 × 880, one pixel to a DIP:

```
tooling/capture-state --size 1400x880 --seed dark --settle 30 \
  --features 'SteddingArcStyleWindow:pin_tabs/2' \
  'https://news.ycombinator.com/front?day=2026-10-24' \
  https://en.wikipedia.org/wiki/Web_browser https://www.iana.org/
```

![Four Spaces, 0.4.0 beta 1](images/ui-spaces.png)

Captures: `tooling/capture-state` (macOS), `tooling/win/capture.ps1` (Windows).
`tooling/dev capture --assert tooling/probes/window.json` checks the probe spec;
`tooling/check-geometry` re-measures the committed images' gutters and corner radius. The
corner radius, row height and pill radius are feature parameters, tried on an existing
build:

```
tooling/capture-state --size 1400x880 --features \
  'SteddingArcStyleWindow:contents_corner_radius/16/vertical_tab_height/48'
```

Capture parameters (`pin_tabs`, `space_pin_tabs`, `folder_tabs`, `open_command_bar`):
`HANDOFF.md` ("Dev parameters").
