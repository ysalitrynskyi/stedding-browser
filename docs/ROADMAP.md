# Roadmap

Milestones to 1.0, each ending in something a person can install and done when its
criteria pass. A sequence, not a schedule; the order changes only by an ADR in
`docs/decisions/`. Releases: the
[GitHub Releases page](https://github.com/ysalitrynskyi/stedding-browser/releases) and
`docs/release-notes/`; open work: `BACKLOG.md`; features: `docs/features/`.

"Installable": a fresh account installs and runs it without developer tools, a terminal or
the build docs. The quality bar at the end applies to every release.

Every acceptance criterion carries its status against the series and the releases:
**Met**, **Partial**, **Not met**, **No tooling** (nothing can check it yet) or **TBD** (not
measured), with the evidence or the backlog id. A milestone with criteria is done only when
all of them are met; the ones before M8 are summed up below with what is still open.
`tooling/check-repo status` fails a criterion without a status, and a citation of a spec row
that does not exist, here and in `PRODUCT.md`.

## Done so far

| Milestone | State | Still open |
|---|---|---|
| M0 — A vanilla Chromium build, reproduced (macOS arm64) | Done. The pin moves by `tooling/update-pin --apply` (ADR 0007). | — |
| M1 — Branded build, installable image | Done: `Stedding.app`, `dev.stedding.Stedding` (ADR 0009), `tooling/package-dmg`, codecs (ADR 0008). | A recorded idle-network run on a real keychain, long enough for the push service (S-50) |
| M2 — Sidebar with vertical tabs | Done on Chromium's vertical tabs (ADR 0010), folders included (ADR 0013). | — |
| M3 — Workspaces | Done as Spaces (ADR 0015, ADR 0016), with a Space's own cookies (ADR 0019). | — |
| M4 — Command bar | Done (`docs/features/commandbar.md`), ⌘L and editing the address in place included (K12). | The leftovers in S-158 |
| M5 — Split view | Done on Chromium's split view (J2, J3, J5, J10–J15). | — |
| M6 — Settings, import, polish | Done except the open rows. | Cookies from Chrome, Brave and Edge (S-328). A 400-tab import inside the budgets (S-103, I5). Rows short of a test or a look, including a screen reader on the rail's New Tab and Archived rows (S-129, sidebar Y15). |
| M7 — Signed, notarized, auto-updating; site live | Mac signed and notarized from 0.2.0 beta 10, self-updating from 0.2.0 beta 16 (ADR 0022); Windows self-updating from 0.2.0 beta 19 (ADR 0023, ADR 0026); https://stedding.dev. | The rollback path tried for real. Linux updates through its package system from 0.7.5 (M9). |

## M8 — Windows port

**Goal:** feature parity on Windows x64, with a signed installer and updates.

Windows x64 ships and updates itself in every release (branding N3–N4, `mini_installer`
ADR 0018, keyboard N7, little windows E10, the Arc import). Left, in S-56:

- Signing and SmartScreen.
- A builder for the product; CI checks the repository only (S-49, `docs/ARCHITECTURE.md`,
  "CI reality").
- Performance budgets on Windows: `tooling/measure/harness.py` measures Windows (S-331), but
  no vanilla build has been measured there, so no budget is checked.
- A Space swipe that follows the fingers, as on the Mac (B35); Windows steps (B39), tested
  but not tried on a real touchpad.

Acceptance criteria:

- A signed Windows installer is published, its SmartScreen state stated as it is.
  **Not met:** the installer is not signed (S-56).
- Everything shipped in M2–M6 works on Windows and passes the same criteria. **Partial:**
  every release's suites run on `win-release` (`tooling/win/release-gate.sh`), and the
  acceptance scripts have Windows runs (`features/acceptance.md`); what is short on Windows
  is in the specs and S-56.
- An update from the previous Windows release works, with M7's n-1 and rollback gates.
  **Partial:** the release gate installs the previous release and updates it, every
  release; the rollback path has not been tried for real (M7).

## M9 — Linux port

**Goal:** feature parity on Linux x64, with packaging that can be kept up.

Shipped from 0.7.5 (2026-12-02), in every release since (ADR 0039): `.deb` and `.rpm` for
x86_64, built in WSL2 on the PC, checked on a GNOME VM, updated from signed apt and dnf
repositories on GitHub (ADR 0023). Left: S-216's "Left after" (suites on a real desktop,
GNOME's Wayland session, ARM64), S-585 and S-586 (tarball, AppImage, Flatpak, Arch's AUR);
the plan is [PLATFORMS.md](PLATFORMS.md).

Acceptance criteria:

- A package format installs and runs on a clean install of a named mainstream distribution
  from the published instructions alone. **Met:** the `.deb` on Ubuntu 24.04 under GNOME,
  from the signed apt repository, on the VM.
- Everything shipped works on Linux and passes its criteria. **Partial:** the suites pass
  under Xvfb; the acceptance scripts have not run on a Linux desktop.
- Each shipped format's update story is documented and tested. **Partial:** `.deb`: documented
  (`INSTALL.md`), tested 0.7.4 to 0.7.5 through `linux-apt` on the VM. `.rpm`: documented;
  an update on Fedora or openSUSE is TBD.

## M10 — Beyond parity

**Goal:** behaviour Arc lacks, from what Nook and Aura showed people want (ADR 0021),
without their code; each item behind its spec rows and the quality bar, in `BACKLOG.md`'s
order, alongside M8 and M9. Built-in AI stays out (ADR 0020). Released: `docs/VISION.md`
("Competitors") and **[M10]** in `docs/PRODUCT.md`; left out: ADR 0021. Still open:

- Blocking's later slices: element hiding, the blocked-page card, optional lists, a count
  (S-88, Bk20–Bk23); lists fetched at run time, never built in. ADR 0030 waits on the
  owner's acceptance.
- A web app binding the same chord gets the first press, Stedding the second (S-90).
- A window whose pinned run holds a split does not follow another window's order
  (windows G13); the Mac's checks are owed (S-94).
- The player inside the sidebar's audio card (S-95, Mp1).
- A Space's two-colour gradient; the command bar's selected row in the Space's colour.
- Dia's sidebar (S-101, I33).
- Site controls' captures (S-118, Si12).
- Three conveniences (S-125): an empty essentials row as a drop target; each Space's stored
  size in Settings; "Open in the system viewer" on the PDF toolbar.

Acceptance criteria:

- Each item meets its spec rows on macOS, Windows and Linux, with tests that failed before
  the change, and the UX completeness definition in "The quality bar". **Not met:** the
  items above are open.
- With blocking on, a fresh profile's idle-network list in `docs/PRIVACY.md` gains only the
  filter-list fetches its ADR names, and a site it breaks is fixed by its switch in one
  click. **TBD:** no idle-network record with blocking on (S-50, S-88).
- Nothing in the series comes from Nook's or Aura's files (ADR 0021). **No tooling:** a rule
  of how the work is done (`CONTRIBUTING.md`), not something a check can read.

## 1.0 — Quality gate

**Goal:** nothing new. 1.0 is a claim about quality.

Acceptance criteria:

- Every gate in "The quality bar" is green on every shipping platform against the current
  release, with the measurements, test runs and checklists linked from the release notes.
  **Not met:** performance is not measured on the current pin, and M8 to M10 are open.
- No open release-blocker. **TBD:** judged at the 1.0 release, from `BACKLOG.md`.
- The base is current stable, and the security-update gate was met for the releases before.
  **TBD:** the pin's state is `tooling/check-pin`; no record of the gate across releases is
  kept yet.

## Out of scope for this ladder

Mobile, a built-in model, a Stedding sync service and paid add-ons each need an ADR and a
revision of this file to join. Sync through the user's own folder, or WebDAV or S3 storage,
is not a service (ADR 0029, ADR 0032); ADR 0020 keeps models out, Nook's and Aura's AI
included (ADR 0021).

## Deferred, with the intent to return

Arc features in `docs/PRODUCT.md` that are not released, kept visible. Deferred is not
cancelled (`docs/decisions/0012-defer-boosts-and-easels.md`).

| Feature | Why deferred | What brings it back |
|---|---|---|
| **Boosts** (per-site CSS/JS, Zap) | Extensions cover it (Stylus, Violentmonkey, uBlock's element picker), and extension support stays a hard requirement; a script host is security work nothing else here does. | The workflow features shipped at the quality bar, and a threat model, which comes first. Then Aura's editor is the model: live preview while typing, a per-site switch in the page menu (ADR 0021). |
| **Easels** (whiteboards) | A drawing application in a browser, the largest item in `docs/PRODUCT.md`, barely about browsing. | Capacity after the features people stay in Arc for, or evidence users want it. |

Page capture is not deferred: a capture is useful without a canvas.

## The quality bar

This is what "ready to use" means, as gates a person can check. A gate is green (the
check passed, and the evidence is recorded) or red. Aspirations that cannot be checked
do not belong here.

The gates apply from the milestone each one names: update safety and signing from M7,
Windows from M8. 1.0 needs all of them green on every platform that ships.

Some gates have no tooling and no record yet, and each of those says so. Until a gate
has both, it is a target, and no release may be described as passing it.

### Performance budgets (relative to vanilla Chromium)

The budget is overhead against vanilla Chromium at the same pin, the same configuration and
the same hardware. Absolute numbers depend on the machine and are not promised. How to
measure, and the records so far, are in `docs/perf/README.md`: there is no current
comparison with vanilla, on any platform. The budgets are re-measured when the Chromium base
changes, and on each new platform (M8, M9).

| Metric | Method | Budget vs. vanilla |
|---|---|---|
| Cold startup to usable window | Median of 10 runs, fresh profile, timed launch to first accepted input | ≤ 10% overhead |
| Warm startup | Median of 10 runs, existing profile with 10 restored tabs | ≤ 10% overhead |
| Memory, 10-tab session | Physical footprint summed over the browser process tree after loading the fixed 10-site list and idling 60 s, median of 5 runs | ≤ 10% overhead |
| Input latency, tab switch via sidebar | Keypress or click to the target tab painted, median of 20 switches | ≤ 16 ms added over a vanilla tab-strip switch |
| Command bar open | Shortcut press to the bar rendered and accepting input, median of 20 | ≤ 100 ms absolute |
| Page load / rendering | Identical to vanilla | No measurable regression. The series patches no renderer code. Its hunks in the network stack are listed in `docs/ARCHITECTURE.md` ("Where patches are allowed to live"). |

The sidebar tab switch and the command bar have no measurement in the harness, so both of
those budgets are TBD. They are added to the harness rather than stubbed. Published images
are `release` builds, and the budgets are measured on `official`. Which configuration ships
is TBD (S-168).

A miss is a release blocker. The regression is fixed, or the budget is changed by an ADR
with the reason on record.

### Stability

- **Crash-free sessions.** There is no telemetry, so there is no fleet crash rate, and
  none is invented. The gate is local: a scripted 8-hour soak (tab churn across Spaces,
  splits, the command bar, restarts) finishes with no browser-process crash. A UI-process
  crash a user reports with steps to reproduce is a release blocker until it is fixed or
  shown to be upstream. No soak script exists yet.
- **No data loss on crash.** Kill the browser processes (`SIGKILL`) during use. On
  relaunch, session restore brings back every Space, tab, split and the sidebar state
  from a few seconds before the kill. This is to be tested before every release. There
  is no script and no record of it yet. Restarts and restores are covered by browser
  tests with `PRE_` steps, and by real use (`docs/features/spaces.md` B9).
- **No data loss on upgrade.** Covered under update safety below.
- **Unit tests stay out of the user's data folder.** `unit_tests` use a directory of
  their own in the system's temporary folder, and `tooling/dev test` fails a run that
  leaves a test's folder in Stedding's or Chromium's data folder (S-220).
- Chromium's own recovery ("Restore pages?") keeps working.

### UX completeness — the definition of "shipped"

A feature is shipped only when all of the following exist. Missing any of them, it is
not shipped, whatever the merge state.

1. **Keyboard shortcuts** for its primary actions, listed in the in-product shortcut
   reference, and not conflicting with each other or with Chromium shortcuts that
   `docs/PRODUCT.md` does not deliberately remap. Every deliberate remap is in the
   shortcut reference.
2. **A settings entry** for every behaviour a reasonable user would want to change,
   findable in settings search and the command bar.
3. **Edge cases:** 0 items, 1 item, hundreds of items; extreme window sizes; fullscreen;
   several windows and displays; RTL text where user content is shown.
4. **Empty states** designed — a new Space, an empty sidebar, no command-bar matches —
   worded as `docs/VISION.md` ("Brand and voice") asks, never a blank panel.
5. **Interruptions.** The feature behaves sanely across restart, crash recovery and
   update.
6. **Documented** in the feature's spec (`docs/features/`), the user pages it changes
   (README, SHORTCUTS, FAQ) and the release notes.

The check is a written pass per feature per release, stored with the release. No release
has stored one yet. Each spec's rows and their tests are the record so far.

### Accessibility

- **VoiceOver.** Every Stedding surface (sidebar, Spaces, command bar, split controls,
  settings) is navigable and operable with VoiceOver: correct roles and labels, focus
  announced, no unreachable control. A scripted VoiceOver pass per release. Not done for
  any release yet (S-140, S-141, S-148; sidebar Y15 in S-129).
- **Full keyboard use.** Every action the mouse can do has a key. Focus is always
  visible. There is no focus trap. Checked by completing the UX walkthrough with the
  mouse disconnected.
- **Contrast and scaling.** Stedding's UI meets WCAG 2.1 AA contrast, follows the
  system's "increase contrast" and "reduce motion", and stays usable at 200% display
  scaling.
- Chromium's existing accessibility does not regress. Patches do not break what upstream
  already does.

### Update safety

Applies from M7 (the first auto-updating release) on.

- **n-1 upgrade.** Before publishing version N, a machine running N-1 with a populated
  profile (Spaces, splits, pinned tabs, extensions, passwords) receives the update
  through the real channel, applies it, and relaunches with the state intact. This is
  part of the release checklist.
- **Skip-version upgrade.** The updater handles a user who missed releases. The oldest
  version that can upgrade directly is documented.
- **Rollback.** A documented, tested procedure returns a user from N to N-1 with the
  profile intact, or with a loss that is written down and bounded if a migration is
  one-way. A one-way migration takes an ADR.
- **What the updater sends.** What it transmits, and how often, is in `docs/PRIVACY.md`.
  No identifier beyond what the mechanism needs.
- A failed or interrupted update leaves the installed version working.

How it works (ADR 0022, ADR 0023, ADR 0031, `docs/features/updates.md`,
`docs/HANDOFF.md`): a published release reaches installed copies only once it is offered
in the signed feed (`tooling/publish-appcast`, `tooling/win/publish-appcast.ps1`), after it
has been tried the way a user gets it. On the Mac the feed keeps the newest five releases,
and Sparkle takes the newest one the system can run, so a copy that has the updater goes
to the latest. Sparkle never installs an older version over a newer one. A bad release is
taken back by removing it from the feed at once (a `git revert` of its offer commit) and
fixing it in a later version. A profile a newer Chromium has opened is not promised to open
in an older one.

### Security

- **Upstream security bumps.** When Chromium stable ships a security update, the target
  is a rebased release within **7 days** for a fix of a vulnerability exploited in the
  wild, and within **14 days** otherwise. The gate is checked per upstream release. A
  miss is recorded in the release notes, with the reason.
- **The clock is started by a machine.** `.github/workflows/upstream.yml` runs daily,
  asks `tooling/check-pin` where the pin stands, and opens one tracking issue while the
  pin is not current. The check reads stable on every desktop platform, so a point release
  on the milestone that ships is seen even when a macOS rollout is pulled.
- **No bundled analytics or tracking SDKs.** No third-party analytics, no crash
  reporting to a third party, no advertising SDK, no attribution SDK. Checked by a
  dependency audit and by the network capture below.
- **Network conduct.** Each release re-runs the M1 network audit. Every request from a
  fresh profile at first run and at idle matches the list in `docs/PRIVACY.md`. An
  endpoint the list does not name is a release blocker.
- **Signed releases** (from M7; on Windows from M8). Every published artifact is signed,
  and notarized on macOS, and the checksums are published with the release. The Windows
  installer is not signed yet (S-56).
- Vulnerability reports are handled as `SECURITY.md` says.

### Release checklist

Every public release, from M7 on, ships only after each item is checked and the
completed list is stored with the release records. No complete checklist has been stored
with a release yet. Before a public 1.0, the codec licence terms are recorded in an ADR
that supersedes `docs/decisions/0008-proprietary-codecs.md`.

1. The Chromium base is current stable, or the release notes say how it differs.
2. The full patch series applies cleanly, and the build can be reproduced from the
   documented steps.
3. Performance budgets are re-checked if the base version or the platform changed.
4. Stability: the soak, and the kill-and-restore test.
5. The UX completeness list passes for every shipped feature.
6. The accessibility walks pass (VoiceOver, and keyboard only).
7. The network audit matches the documented request list.
8. The artifact is signed, and notarized on macOS. Checksums are generated.
9. The n-1 auto-update is tested end to end on a real machine.
10. The rollback procedure is verified against this release.
11. The changelog is written: user-facing changes, known limits, the Chromium base. The
    page the browser opens after an update shows the release's new features and settings,
    each with a capture from the release build (stedding.dev, `src/data/whats-new.mjs`;
    `tooling/publish-release` checks it).
12. The git tag matches the artifact. The release is published with the checksums and
    the changelog.
13. The build is used for real on the platform being released, from the installer a user
    gets: a fresh profile, the first launch and its welcome flow, light and dark, a click
    on every kind of row, and the gestures the specs name, with the real pointer and
    keyboard (`docs/AGENT-LOOP.md`, "Real use, safely"). The core-loop script in
    `docs/features/acceptance.md` passes on that build, on each platform released, and
    the run is recorded in that file's table. A failed step gets a BACKLOG row and a
    failing test before the release goes out.
14. Both suites are clean with DCHECKs and the dangling-pointer detector on
    (`STEDDING_TEST_OUT=win-checks tooling/dev test all --no-build` on Windows,
    `STEDDING_TEST_OUT=mac-checks` on the Mac), and the lifetime suites are clean under
    ASan. A green release suite does not excuse a DCHECK failure, and a check that stops
    at the first failure hides the rest (trap 60).

If any item fails, the release does not go out. An exception is an ADR.
