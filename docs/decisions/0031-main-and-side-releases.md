# 0031 — Main and side releases, and an important update shown as one

Status: Accepted (2026-11-03). Amends ADR 0014 on tags and ADR 0022 and 0023 on what the feeds may carry. Built in 0.4.0 beta 8 (S-405, S-406). Amended by [ADR 0041](0041-arm64-joins-the-main-line.md) (2026-12-06): ARM64 builds join every main release and update themselves. Amended by [ADR 0042](0042-flexible-releases.md) (2026-12-06): a release for one platform, and a beta, which is a main-line pre-release.
Date: 2026-11-03

## Context

Stedding will publish builds that are not the next version for everyone: a Linux build, a Windows build for ARM, a test build for the Mac or Windows. Decided on 2026-11-03: none of them reaches the updaters, the site, Homebrew or the README; a test copy never updates by surprise; and the scheme applies to every later release.

What read the releases on 2026-11-03:

- **The browsers** read only the two feeds on main (ADR 0022, ADR 0023). A GitHub release of any kind offers nobody an update; only a commit to a feed does.
- **The site, Homebrew and the README** read `/releases/latest`. The site fills a platform that release lacks from older releases by file name, and its what's-new code throws on a tag that is not `v<x.y.z[-beta.n]>`.
- **`tooling/publish-release`** joins an existing release of the same tag, and **`tooling/check-repo`** wants one notes file in `docs/release-notes/`.
- **The Windows updater** takes items whose `sparkle:os` is `windows-x64` and refuses a feed whose newest version is older than one it has seen (its replay guard), so a test item put in the feed and taken out again would stop that copy's updates for good.
- **Neither feed** said whether one update matters more than another.

## Decision

1. **Two kinds of release.** A *main* release is the next version for everyone: a tag `v<x.y.z[-beta.n]>`, made by `tooling/publish-release`, GitHub's latest, in the feeds, on the site, in Homebrew and in the README, with its notes in `docs/release-notes/`. Every other build is a *side* release.
2. **A side release never touches the main line.** `tooling/publish-side` makes it: a GitHub pre-release never marked latest, under a `side-` tag (`side-linux-0.4.0-beta.8.1`), with files named `Stedding-side-…` and its notes on its GitHub page. It refuses a main tag, a main file name and a tag that exists, and never writes a feed, the site, the cask or the README.
3. **The feeds carry main releases only.** A test item is never added to a feed, not even briefly. A test of the updater runs against a copy of the feed (`--stedding-update-feed`).
4. **Every reader keys on the main tag.** The site reads only main tags that are not pre-releases; the README's badge stops counting pre-releases.
5. **A side build's own updates.** A side build with an updater keeps reading the main feed, so the next main release returns it to the main line. A build for another architecture reads only items for its own `sparkle:os` (S-404). A Linux build is updated by its package system (S-216).
6. **An important update.** `tooling/publish-appcast --important "<reason>"` marks a release's items, as Sparkle's `criticalUpdate` with the reason beside it. The browser shows it strongly and never forces it: the sidebar's pill turns red as "Important update", and a bar under the page at every launch gives the reason with Restart now, until it is installed. A copy with automatic updates off is not reached.

## Consequences

- A Linux, ARM or test build can be published at any time without a release of the main line; the tool refuses what would leak.
- The site, Homebrew and the README stay on the main line however many side releases there are.
- `docs/HANDOFF.md` ("After a release") names both tools. The `updates.md` spec has rows for the important update.
- The feeds' format grows one element; `tooling/appcast.py` keeps it when it rewrites a feed.

## Amendment, 2026-12-04: test builds on the site

Decided on 2026-12-04: the site lets a visitor choose among the current builds for each platform, and offers the Windows build for ARM marked as a test build that does not update. So the site now reads two kinds of side release as **test builds**: `side-win-arm64-<version>` (`Stedding-side-win-arm64-<version>.zip`) and `side-linux-arm64-<version>` (`Stedding-side-linux-arm64-<version>.tar.xz`). The newest published one of each kind is shown in a "Test builds" card of its own under the platforms, with its own version, checksum and a link to its notes, marked as a test build that has not been tried on an ARM computer and does not update itself.

Point 4 still holds for everything else: a test build is never a platform's download, never in the hero or the site's structured data, and never lends a file to a main release; every other side release stays off the site. `tooling/publish-side` still writes nothing to the site, which reads the release list at build time (that repository's `src/lib/release.mjs`, `TEST_BUILD_FILES`).
