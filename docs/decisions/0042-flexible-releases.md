# 0042 — Flexible releases: one platform, a phased rollout, a beta channel, a pause

Status: Accepted (2026-12-06). Amends `PLAN.md` decision 35 (every release on all three platforms together), ADR 0022 and ADR 0023 (what the feeds carry and how a copy reads them), ADR 0031 (main and side releases) and ADR 0039 (Linux's repositories). Built: a release for one platform (BACKLOG S-610); the phased rollout, the beta channel and the pause are built with checks still owed (S-611 to S-613).
Date: 2026-12-06

## Context

A release has been one version for all three platforms, published together, offered to every installed copy at once, with no way back. Three things that happened show what that costs. 0.7.5 and 0.7.6 crash at start on GTK desktops on Linux (GitHub issue 156), and the fix waited for the Mac's and Windows' builds and gates to be ready. A feature release reaches everyone on the day it is published, with no smaller group first. People who want to try a version early have no way to, short of a side release that never updates. And a bad version, once in a feed, cannot be stopped: the Windows updater refuses a feed whose newest version is older than one it has seen (its replay guard, ADR 0031), so withdrawing an item would stop that copy's updates for good.

## Decision

1. **A release for one platform.** A fix that cannot wait for the others is released for its platform alone. It takes the next patch number, as every release does (`PLAN.md` decision 28); the platforms it skips take the number after it with their next release (a Linux-only 0.7.7, then 0.7.8 for all three). The release's notes say which platforms it is for. `tooling/publish-release` accepts a release that carries one or two platforms' files when the notes name those platforms. The README names the newest version of each platform. The site already shows each platform's newest main release; Homebrew moves only with a Mac image. Releasing the three platforms together stays the default.
2. **A phased rollout**, chosen per release: `tooling/publish-appcast --phased <duration>` (and the same for Windows) offers the new version to installed copies in seven groups, one group more every seventh of the duration, as Sparkle's phased rollout does (`sparkle:phasedRolloutInterval`, counted from the item's `pubDate`). On the Mac, Sparkle keeps each copy's group. On Windows the updater draws a group once, at random, and keeps it in the copy's local state; nothing about it leaves the computer. A release without `--phased` goes to every copy at once, as before. Linux's package systems offer every version to everyone.
3. **A beta channel.** A beta is a main-line pre-release, tagged `v<x.y.z>-beta.<n>`, published with `tooling/publish-release --beta`, never GitHub's latest, so the site, Homebrew and the README do not show it. Its feed items carry `sparkle:channel` `beta`. Settings › Stedding › Updates gains "Get beta versions", off by default: a copy with it on takes beta items and every stable one, and the newest of them wins; a copy with it off ignores beta items. Mac and Windows first; Linux betas, which need repositories of their own, later.
4. **A pause.** `tooling/pause-release <version>` stops offering a release, and `--resume` offers it again:
   - **Mac:** the item leaves the feed. Sparkle has no replay guard, so a copy already on it keeps it and the others stay where they are.
   - **Windows:** the item stays in the feed, marked `stedding:paused`. An updater from 0.7.8 on skips a paused item. Its replay guard still counts every item, paused or not: a feed that listed a release and then paused it is no older than before, so a copy that saw the release never reads the paused feed as one served again. Copies before 0.7.8 do not read the mark; the tool says so, and the way to stop them is a newer release.
   - **Linux:** the apt and dnf indexes are made again without that version, so a copy not yet on it is offered the one before; a copy already on it keeps it.
   - **Flatpak:** a commit cannot be paused, since moving the branch back moves every copy back. The tool refuses and says so.

## Consequences

- `PLAN.md` decision 35 reads: the three platforms together by default; one platform alone when a fix cannot wait.
- The feeds gain three elements (`sparkle:channel`, `sparkle:phasedRolloutInterval`, `stedding:paused`); `tooling/appcast.py` keeps them when it rewrites a feed, and the Windows updater's parser learns them (S-611). A beta's notes live in `docs/release-notes/beta/`, so the stable release's notes, README and site stay the stable one's. A pause is `tooling/pause-release`, which does the Mac's part and prints the PC's and WSL's, where their keys are; the Mac's feed is signed again by Sparkle's key.
- The Windows updater keeps one more value in local state (its rollout group) and reads a new preference (`stedding.updates.beta`).
- A release's notes and the site's what's-new page name the platforms it is for.
