# Vision, name, brand and competitors

Stedding Browser is an open-source, Chromium-based desktop browser (a sidebar of vertical
tabs, Spaces, pinned tabs and folders, split view, a command bar) for technical users who
want privacy, control and a productive UI without betting a daily workflow on a company's
pivot, acquisition or monetization. This page records why it exists, its values, audience
and non-goals, its name and brand, and the browsers it is measured against.

## Why this exists

Arc showed that a sidebar, workspaces and a command bar beat horizontal tabs, and its users
rarely went back. It was never open source, so when its maker moved on, nobody outside could
pick it up. The open browsers nearby do not fill the gap: Zen is Firefox, so no Chrome
extensions; Nook is WebKit, Mac-only and copyleft; Brave is Chromium with a conventional UI
and crypto and rewards ("Competitors", below). No permissively licensed Chromium browser
carries the workflow forward, UI included. Stedding does.

The core is BSD-3-Clause: if the maintainers stop, pivot or sell, anyone can fork it. The
licence is the exit Arc never gave anyone.

## What we are building

A patch series on Chromium stable (the Brave/Helium model, not a hard fork), UI as
high in the stack as it can go, and full Chrome extension compatibility as a hard
requirement, on macOS (Apple silicon), Windows and Linux in every release
([ADR 0039](decisions/0039-linux-ships.md)). Every milestone is installable, and a feature
ships with its shortcuts, settings, edge cases and polish, or not at all:
[PRODUCT.md](PRODUCT.md), [ARCHITECTURE.md](ARCHITECTURE.md),
[ROADMAP.md](ROADMAP.md#the-quality-bar).

## Values

**User control.** The browser answers to its user: opinionated defaults, everything
meaningful configurable, nothing that asks a server for permission. The profile, the data
and the machine stay the user's.

**Privacy by default.** No telemetry by default, and none in the builds to turn on. Privacy
protections are product features held to the same bar, not buried checkboxes
([PRIVACY.md](PRIVACY.md)).

**Openness.** Developed in public under BSD-3-Clause; a hard-to-reverse decision is an ADR
in [decisions/](decisions/), written before or with the change. Closed or paid add-ons may
exist someday; the core — everything needed to build, run and fork the browser — stays
permissively licensed.

**Craft.** Polished beats first; a feature 90% done is 0% done. Performance, keyboard
support and detail are part of every feature, not a later pass.

## Who it is for

Technical users — developers, researchers, power users — who live in a browser, keep dozens
of tabs across projects, rely on extensions, notice wasted time, and read privacy policies
or prefer software that makes them unnecessary; former Arc users who want that workflow on a
foundation nobody can take away. Not, at first, someone who wants a browser that manages
itself: Stedding is opinionated, and the payoff is in the Spaces, the command bar and the
keyboard.

## Non-goals

Commitments, not omissions: absence from this list is not a promise, presence is.

- **No crypto or web3 features:** no wallet, tokens, rewards program or blockchain
  integration. Extensions exist for that.
- **No ads or sponsored placements, ever:** no sponsored tiles, paid default shortcuts,
  affiliate-injected results or "partner" content. The new tab page belongs to the user.
- **No AI gimmicks bolted on.** No bundled model, no command-bar chat, no agent holding a
  Space's cookies ([ADR 0020](decisions/0020-no-bundled-model.md)). A later feature that
  sends page content or browsing data to a model needs its own ADR, and is opt-in, clearly
  labelled and off by default. Dia is the AI browser; Stedding is not.
- **No mobile, for now.** Desktop (macOS, Windows, Linux) is the whole scope until 1.0 is
  shipped and stable; mobile is a different product, and a poor one would break the quality
  bar.
- **Not a Chrome re-skin.** The point is the sidebar, Spaces, split view and the command
  bar; a mere recolour of Chrome is not worth a patch.

## What success looks like

A technical user downloads an installer, imports a profile, and prefers it to Chrome or Arc
within a day. Not an invented user count: success is being someone's daily browser that
they stop thinking about, and, if the project ends, users who are not stranded.

## The name

Decided 2026-08-30: the product is **Stedding Browser**, and the canonical domain is
**stedding.dev** ([ADR 0001](decisions/0001-product-name-stedding.md),
[ADR 0004](decisions/0004-domain-stedding-dev.md)). How to write the name, and what it
means: "Brand and voice", below.

### How it was chosen

Candidates came from invented and real English words, across nautical, avian, wayfinding
and shelter themes, each vetted with live web searches on the same day:

| Criterion | What we checked |
|---|---|
| Existing browsers | Any shipping or announced browser with the same or a confusable name |
| Software collisions | Apps, CLIs, SaaS products, packages or dev tools using the name |
| Trademark exposure | Active companies or rights-holders in adjacent markets, especially ones selling to our audience |
| Pronunciation | One obvious reading for an English speaker |
| SEO headroom | Realistic odds of ranking first for the exact phrase "{Name} Browser" |

A name failed if it collided with any browser, with software our audience already knows, or
with a rights-holder likely to contest it, or if it could not be used without implying
affiliation with anyone.

The early working name failed twice over. A well-funded software company sells to the same
technical audience under that name, a textbook trademark-confusion posture. And English
speakers pronounced it two ways: a name people cannot say the same way is a name they
cannot recommend out loud.

**Stedding won.** Its meaning matches the product: a haven, a settled, kept place. The field
was clean: no products, no live trademarks, and an effectively empty results page for
"Stedding Browser" on the day of the search. **Vesper** was the runner-up: brandable, with
an empty exact-phrase page for "Vesper Browser", but some small bare-name software, so not
as clean a field.

| Eliminated | Why |
|---|---|
| Heron | **Herond Browser**, an active Chromium-based privacy browser, one letter away |
| Vela | Three existing browsers already use the name |
| Rove | rovebrowser.com exists |
| Lumar | Lumar (formerly DeepCrawl), an SEO product sold to technical marketers; also a near-homophone of Lemur Browser |
| Skiff | A dead privacy brand (acquired by Notion, then shut down) |
| Scry | An existing "Scry browser app"; also rhymes with "spy" |
| Magpie, Lodestar, Cairn, Pharos | Saturated across apps and software products |
| Prow, Tern | Dev-tool collisions (Tern, the JavaScript analysis engine, among others) |

### Domain

- **stedding.dev**, a short brand domain. steddingbrowser.com was available, but
  exact-match-domain SEO is mostly obsolete: ranking depends on content and links.
- **.dev fits the audience**, and the whole zone is HSTS-preloaded, so the site is
  HTTPS-only by construction. DNS is on Cloudflare.
- **stedding.top was rejected**: the TLD's spam association hurts trust on a download page.
- **stedding.com, .app and .co** were registered by unrelated parties. People search for
  the browser by name; buying one is revisited only if the project grows enough to justify
  it.

The site is a website; update checks do not go through it
([ADR 0014](decisions/0014-github-releases-as-update-channel.md)).

## Brand and voice

How Stedding presents itself: the name, the voice, the look, and the rules that keep all
three safe.

### Using the name

**Stedding Browser** on first mention, **Stedding** after that. The app is `Stedding`; the
macOS bundle id is `dev.stedding.Stedding`
([ADR 0009](decisions/0009-macos-bundle-identifier.md)).

Stedding means a haven: a settled, kept place. It is shaped on the English word "steading",
a farmstead or homestead, from Middle English "steding" ("place, farm") and Old English
"stede" ("locality, place, site"). That is what this browser is for: a place to use the web
where surveillance and vendor control cannot reach. Tracking, telemetry, ad-driven defaults,
and a roadmap set by someone else's business stop at the door.

Say it **STED-ding**. It rhymes with "wedding": two syllables, stress on the first.

### Voice

Calm, precise, no hype. Write the way a good engineer explains something to a colleague:
plainly, accurately, without selling.

- **Say what the software does.** Not what it "revolutionizes", "supercharges" or
  "reimagines". A sentence that would survive unchanged on a competitor's site says
  nothing; cut it.
- **Be concrete.** "No telemetry by default" beats "privacy-first". A number only when it
  was measured; otherwise leave it out, or write TBD.
- **Be quiet.** No exclamation marks in product copy, no emoji in docs or release notes, no
  countdowns, no "last chance".
- **Respect the reader.** The audience is technical. Do not pad, over-explain or hide a
  limitation. State a trade-off plainly.
- **Admit what is unfinished.** "Not implemented yet" is a complete sentence.

The same register everywhere: the website, release notes, error messages, settings copy and
social posts. If it would sound wrong in a commit message, it is wrong on the website.

### Taglines

Chosen with the website (2026-09-16). **"Your haven on the web."** leads: the name's meaning
in five words. **"A quiet place to get things done."** is for where the workflow is the
subject: what daily use feels like.

### Visual direction

The mark is generated from one geometry file,
[`tooling/brand/mark.py`](../tooling/brand/mark.py), into
[`branding/`](../branding/README.md): an arch over a hearth. Its colours are slate
`#2F4858`, cream `#F2E9DE`, amber `#E8B04B` and ink `#1C2B33`.

The browser's light chrome is Tailwind's slate-300 (`#CBD5E1`); the dark chrome is a
blue-to-plum gradient, `#21263A` to `#31243A`. A Space's colour tints the sidebar and
nothing else. Chromium's own surfaces keep its baseline palette (patch 0105,
[S-310](history/archive.md)). The mark's amber dot is the one amber left. Neither the mark
nor the palette has an ADR.

Rules for any new visual work:

- **Mood: quiet and settled.** Calm, grounded, unhurried. Not neon gradients, glassy chrome
  or startup confetti.
- **Motifs: shelter and ground.** A roof line, an arch, a threshold, a hearth, stone:
  abstract geometry from these, not a literal illustration, and nothing from anyone else's
  work.
- **Both themes.** Light and dark. The chrome is where the brand lives daily.
- **Typography.** A clear sans-serif for the UI and the docs, nothing decorative in the
  product. A display face is for the website only, and its licence must allow open-source
  redistribution.
- **Iconography.** Simple, geometric, legible at 16 px. The app icon must read at dock size
  beside Chrome, Arc and Firefox.

The test for a visual proposal: does it feel like a place you would go to concentrate? If it
feels like a place someone is trying to sell you something, it fails.

### Trademark hygiene

- **Only the word.** Only "Stedding", as this browser's name. No artwork, logos, names,
  quotations or other material from any book, film, game or other brand, in the product,
  the website, the docs, marketing, or a community space we control. Every piece of artwork
  is our own.
- **No claimed affiliation.** We do not state or imply endorsement by, or association with,
  anyone. This is a hygiene policy, not legal advice. If anyone objects to the name, we
  engage in good faith.
- **BSD clause 3 protects the name from forks.** It forbids using the names of the copyright
  holder or contributors to endorse or promote a derived product without written
  permission. Anyone may fork the code; a fork may not market itself as endorsed by
  Stedding, or pass itself off as Stedding. Written guidance for naming a fork does not
  exist yet.
- **Registration: TBD.** No trademark registration is recorded in this repository. Whether
  and where to file is open; the decision gets an ADR when it is made.

When in doubt: the word, its meaning, our own artwork. Nothing else.

## Competitors

The browsers that matter to technical users who want an Arc-style workflow, privacy and
control. Nook and Aura were read on 2026-10-11
([ADR 0021](decisions/0021-ideas-from-nook-and-aura.md)); Arc's sunset notice and the four
browsers named after the summary table on 2026-10-22; the other rows were last checked on
2026-08-30. Re-check a rival, preferably on the vendor's own site, before quoting it.

### The reference point: Arc

**Arc** (The Browser Company of New York) defined the model — a sidebar of vertical tabs,
spaces, split view, a command bar, an opinionated macOS-first design — and showed demand for
tab management as a product problem. It is closed source: security and Chromium updates only
from May 2025 as the team moved to Dia; Atlassian announced buying the company in September
2025. On 2026-10-22 users were told that Arc would be sunset on December 22, 2026: basic updates
until then; that day the app stops working on the Mac and Windows, accounts close, and
account data is deleted within 30 days (the notice, read again on 2026-10-23).
stedding.dev/arc/ is the page for people moving. Stedding's core is BSD and forkable, so no
acquisition or pivot can take it away.

### Nook and Aura

Rebuilt from the descriptions here, never from their files (ADR 0021): copyleft would end
the all-BSD-3-Clause core. Their AI features are not taken
([ADR 0020](decisions/0020-no-bundled-model.md)); Boosts stay deferred
([ADR 0012](decisions/0012-defer-boosts-and-easels.md)). What is open is
[ROADMAP.md](ROADMAP.md) M10.

#### Nook

Open source, Arc-style, macOS on Apple silicon, Swift and SwiftUI on WebKit (`WKWebView`),
GPL-3.0, name and icon reserved. Chrome extensions only as far as WebKit supports them; no
Windows build.

| What was read | In Stedding |
|---|---|
| An ad blocker, with a "blocked page, continue?" screen | Blocking built, off by default (blocker Bk1–Bk13); the blocked-page screen is not (Bk20). |
| Tracking parameters stripped from every link opened | Built, off by default (clean links). |
| Child tabs under their opener, and Back returning to it | Built (tabs R56–R60). |
| A second press of a chord a web app also binds reaches the browser | Built, checks owed (shortcuts Z31, S-90). |
| Shortcuts the user can change | Built (shortcuts Z10–Z22). |
| A video left playing moves into the sidebar | A background-audio card and picture-in-picture pop-out (player Mp2–Mp10); the video in the sidebar's card is a setting (Mp1, Mp12). |
| Peek and a little window: one page that becomes a tab without reloading | Built (peek). |
| "This page is open in another window: show here / go to window" | Built (windows G12); pins and essentials in every window (G2, ADR 0035). |
| The sidebar on the right | Built (sidebar Y34–Y43). |
| Closed tabs reopened from a stack kept across launches | ⇧⌘T and Recently Closed; Undo after closing is a setting (tabs R25–R30). |
| History and Downloads in the sidebar | Built (sidebar panels). |
| Import from Dia, and from Safari's export file | Built (import I28–I42), but not Dia's sidebar (I33). |
| Folders in the pinned list | Built (folders F38). |
| A launch that loads only the selected tab | Built (tabs R45–R48). |
| Tabs that sleep on a timer | Built (tabs R39–R44). |
| One panel of site controls | Built into page info (site controls Si1–Si11). |
| A sidebar chat, a tab organizer, an agent-control server | Not taken (ADR 0020). |

#### Aura

Open source, Arc-style, iPad first (iPhone and visionOS too; the Mac through Catalyst), Swift
and SwiftUI on WebKit. MPL-2.0 since 2025-06-06, and archived since; its rewrite has no
licence.

| What was read | In Stedding |
|---|---|
| A free colour or gradient per Space, and a searchable icon picker | Any emoji and colour (spaces B41–B44); no two-colour gradient. |
| Per-site CSS ("Boosts"), written in a side panel with a live preview | Deferred (ADR 0012). |
| Dark mode forced on web pages | Built (dark pages). |
| The sidebar on the right | Built (sidebar Y34–Y43). |
| Every keystroke sent to Google's suggestions, whatever the engine; API keys logged; every third-party script blocked | Not copied. |

### Summary

| Browser | Engine | Arc-style workflow | Open source | Licence | Chrome extensions | Status |
|---|---|---|---|---|---|---|
| Arc | Chromium | Yes (defined it) | No | — | Yes | Ended on 22 December 2026, by its maker's notice |
| Dia | Chromium | No (AI-first) | No | — | Partial | Active (Atlassian) |
| Zen | Gecko | Yes | Yes | MPL-2.0 | No (Firefox add-ons) | Active |
| Helium | Chromium | Partial (tabs, split) | Yes | GPL-3.0 | Yes | Beta, active |
| Thorium | Chromium | No (stock UI) | Yes | BSD-3-Clause | Yes | Active |
| Brave | Chromium | No | Yes | MPL-2.0 | Yes | Active |
| Vivaldi | Chromium | Partial (power UI) | UI closed | Proprietary UI | Yes | Active |
| Floorp | Gecko | Partial | Yes | MPL-2.0 | No (Firefox add-ons) | Active |
| SigmaOS | WebKit | Partial (tasks) | No | — | Yes (vendor claim) | Active |
| Horse | Chromium | No (Trails) | No | — | Yes (recent) | Active, paid |
| Nook | WebKit | Yes | Yes | GPL-3.0 | Partial (WebKit's support) | Active (2026-10), macOS on Apple silicon |
| Aura | WebKit | Yes (iPad first) | Yes | MPL-2.0 | No | Archived (2025) |
| **Stedding** | Chromium | Yes | Yes | BSD-3-Clause | Yes | Before 1.0 ([releases](https://github.com/ysalitrynskyi/stedding-browser/releases)): macOS (Apple silicon) signed and notarized and Windows x64 unsigned ([S-56](../BACKLOG.md)), both self-updating; Linux x86_64 (`.deb`, `.rpm`) through its package system (ADR 0039). |

Also read on 2026-10-22, not re-checked: Ora and Refrax (WebKit, Mac, GPL-3.0), Crest
(WebKit and a second engine, Mac, iPhone and iPad, MPL-2.0), Nez (Chromium, Windows, no
source found).

### Chromium's own vertical tabs

Chromium has shipped vertical tabs since 153, and split view; a stock build hides the
vertical strip until turned on. Stedding's sidebar is built on that view
([ADR 0010](decisions/0010-ride-upstream-vertical-tabs.md)). Not upstream: Spaces, pinned
tabs and folders as Stedding does them, the command bar, the privacy defaults, and who
controls the roadmap. The positioning is [ADR 0011](decisions/0011-full-arc-parity.md):
full parity with Arc, plus what Arc could not offer.

### The gap

Already on offer: an open Arc-style UI on Gecko (Zen, Floorp), without Chrome extensions,
or on WebKit (Nook; Aura is archived), with partial or no Chrome extension support and no
Windows build from Nook; open
Chromium with part of the workflow (Helium has vertical tabs and split view but no Spaces or
command bar; Thorium keeps Chrome's UI) or with crypto (Brave); the workflow on closed
Chromium (Arc, being shut down; Vivaldi's UI layer). Stedding takes the remaining cell:
Chromium, for Chrome extensions and web compatibility; the UI open with the rest;
BSD-3-Clause, so it can be audited, forked and embedded without copyleft. No other project
in the table offers all three.

### Why a person might not switch yet

- **It is before 1.0.** Releases are on
  [GitHub](https://github.com/ysalitrynskyi/stedding-browser/releases), for macOS on Apple
  silicon (no Intel build), Windows x64 and Linux x86_64. The Windows installer is not
  code-signed, so SmartScreen asks once (S-56). Netflix, Disney+, Prime Video and Spotify's web player do
  not play: Widevine is not built (S-270).
- **The fork has to keep up** with Chromium stable's security updates, a treadmill that has
  broken larger teams; begun on 2026-08-30, it is still a bet on the work continuing.
- **No sync service of our own;** Google Sync is unavailable to a Chromium fork
  ([PRIVACY.md](PRIVACY.md)). Off by default, the sidebar, and optionally settings, the
  extension list, Boosts and each Space's open tabs, syncs through a folder the user picks, with no network request from
  Stedding ([ADR 0029](decisions/0029-sidebar-sync-through-a-folder.md)), or WebDAV or S3
  storage, with requests only to the address they typed
  ([ADR 0032](decisions/0032-sidebar-sync-through-webdav-or-s3.md),
  [ADR 0037](decisions/0037-settings-and-extensions-in-sync.md)). History and passwords stay on each machine.
- **One maintainer.** Brave has a company and Zen a large community. Under BSD anyone can
  pick the work up, but a licence is not a maintainer.

The bet is that this cell is worth occupying, and that shipping complete milestones
([the quality bar](ROADMAP.md#the-quality-bar)) earns the trust.
