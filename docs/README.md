# Documentation

Everything under `docs/`, grouped by reader.

## For users

| Document | Contents |
|---|---|
| [INSTALL.md](INSTALL.md) | Installing on macOS (Apple silicon), Windows and Linux (x64 and ARM64; on Linux a `.deb`, an `.rpm`, a tarball, an AppImage and a Flatpak): the checksum, updating, uninstalling, and where your data lives |
| [SHORTCUTS.md](SHORTCUTS.md) | Every shortcut Stedding adds or changes, on macOS, Windows and Linux, and where it differs from Chromium |
| [FAQ.md](FAQ.md) | The project, installing and updating, using it (including what Stedding has that Arc did not, and the reverse), privacy, contributing |
| [PRIVACY.md](PRIVACY.md) | The privacy principles, and every network connection the browser makes |
| [release-notes/v0.7.12.md](release-notes/v0.7.12.md) | What the current release changed, with checksums. Earlier releases are on the [Releases page](https://github.com/ysalitrynskyi/stedding-browser/releases) |
| [../LICENSE](../LICENSE) | The BSD-3-Clause licence |

## About the project

| Document | Contents |
|---|---|
| [VISION.md](VISION.md) | Why this exists, values and non-goals, the name, the brand and voice, the competitors |
| [ROADMAP.md](ROADMAP.md) | Milestones from zero to 1.0 with acceptance criteria; the quality bar: performance budgets and the release checklist |
| [PRODUCT.md](PRODUCT.md) | The feature specification: Arc parity, what goes beyond it, where each feature lives, the UI spec |
| [../BACKLOG.md](../BACKLOG.md) | The open work |

## For contributors

| Document | Contents |
|---|---|
| [../AGENTS.md](../AGENTS.md) | Start here: the project, the rules, how to work, the red lines |
| [../PLAN.md](../PLAN.md) | The owner's standing decisions, and when an item is done |
| [HANDOFF.md](HANDOFF.md) | The fast path, where things live, the dev parameters, the traps (with an index) |
| [PLATFORMS.md](PLATFORMS.md) | Which machine builds and tests what for macOS, Windows and Linux, when, and how the three run in parallel with few rebuilds |
| [AGENT-LOOP.md](AGENT-LOOP.md) | How a change is made: what to ask first, which evidence to trust, how to run a long job, the loop for one change |
| [PROJECT-LOG.md](PROJECT-LOG.md) | What was built since 2026-12-15, round by round, with the evidence. Earlier: [1 to 14 December](history/project-log-2026-12-01-14.md), [October and November](history/project-log-2026-10-11.md) |
| [ARCHITECTURE.md](ARCHITECTURE.md) | Fork strategy, patch management, branding, the updater, signing |
| [dev/BUILD.md](dev/BUILD.md) | Building from source on macOS, Windows and Linux: layout, prerequisites, disk, the configurations, known failure modes |
| [features/](features/) | One specification per feature: each behaviour, its test, and whether it is built, partial or planned |
| [features/acceptance.md](features/acceptance.md) | The scripts run on a real build before a release, the core loop first, with a table of every run |
| [decisions/](decisions/) | Architecture decision records |
| [history/](history/) | The 2026-09-26 audit ([plan-2026-09-26.md](history/plan-2026-09-26.md), whose ids the code cites: TAB-1, SPC-4, and the rest); [archive.md](history/archive.md), the closed backlog items, including the 2026-10-15 code review (S-179 to S-210); [what Arc switchers asked for](history/arc-switchers-2026-08-31.md) in 2026-08 |
| [perf/](perf/) | How to measure the performance budgets. The one comparison is from 2026-09-02, on Chromium 153; nothing current |
| [images/readme/STORYBOARD.md](images/readme/STORYBOARD.md) | How the README's animation is made |
| [../tooling/README.md](../tooling/README.md) | The build, capture and release scripts |
| [../branding/README.md](../branding/README.md) | The mark, the palette, and how the assets are generated |
| [../CONTRIBUTING.md](../CONTRIBUTING.md) · [../SECURITY.md](../SECURITY.md) | How to contribute; how to report a vulnerability |

`images/` holds the captures the docs show. `tooling/check-geometry` re-measures the card
gutters and corner radius in the captures named in `tooling/probes/geometry.json`.
