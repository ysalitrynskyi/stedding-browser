# 0046 — One list of loose tabs in every window

Status: Accepted (2026-12-10). Amends [ADR 0035](0035-pins-in-every-window.md), whose unpinned tabs stayed each window's own: with the setting on, they are the profile's too. Built (BACKLOG S-572, GitHub issue 111); `docs/features/windows.md` G23 onward. On by default since 0.7.10 (decided 2026-12-14, `PLAN.md` decision 51).
Date: 2026-12-10

## Context

ADR 0035 put the pins and the essentials in every window, as Arc has them, and left the loose tabs (the rows under them) each window's own. Arc shows every window the same loose tabs too, and issue 111 asks for it. Of the three options studied (option A, one list with one page; B, copies when a window opens; C, a section listing the other windows' tabs), A was chosen on 2026-11-28 (`PLAN.md` decision 29). The study, the decisions D1 to D10 and what Arc was seen to do on 2026-12-10 are in the S-572 plan.

A loose tab's page cannot live in two windows: one renderer, one history, one form being filled. Two live copies of a page would send a form twice or run a web app twice.

## Decision

1. **One list per Space, one page.** While "Every window shows the same tabs" is on, every window that follows the profile's Spaces lists every loose tab of every Space, in one order. A tab's page lives in one window; each other window holds a *stand-in*: a tab asleep on the page's address, with no renderer, whose row is drawn from the page (its title, icon and address) and whose pane shows the page's still picture. Nothing loads a stand-in (G26).
2. **The list is held in memory, per profile** (`TabListStore`, beside ADR 0035's `PinStore`), and never written to a pref, sync or an export. Each window's `TabListMirror` publishes only what changed in that window since it last followed the list, and follows what changed elsewhere, with the pin side's merge (`PinStore::MergeOrder`).
3. **What stays a window's own:** pins and essentials (ADR 0035), tab groups (D6), agents' tabs, live folders, the empty Space's page, and every tab of a Blank, private, little or peek window. Whether a folder is open is each window's own; the folder itself is shared, by its id.
4. **Closing a row closes the page** in every window, the stand-in's close included (D9), with one Recently Closed entry. A window closing removes no row (D7); its pages move to a window left open, which is step 5 of the plan.
5. **The setting is on by default since 0.7.10**, for everyone who never touched it (`PLAN.md` decision 51); it was off in 0.7.9, while the list proved itself. Someone who turned it off keeps it off. The first time two windows' own tabs come together, each window's sidebar is backed up first (G47). Turned off, each window keeps the pages it holds and its stand-ins close.

## Consequences

- A stand-in is a `WebContents` with its tab helpers: about 420 KB of the browser process on Windows (G27); the Mac and Linux are TBD. The profile holds records × (windows − 1) of them.
- Every path that loads a tab must skip a stand-in, and every path that ends a tab must tell a user's close from the list's own: a stand-in closed by the list leaves no Recently Closed entry and is never archived.
- Extensions see each page once: a stand-in is hidden from them (D1, G23). Tab indexes that count only what they see are step 4.
- The steps after this one: taking the page into the window that chooses it (step 3), extensions (step 4), close, quit and relaunch (step 5), the rest of the browser and the Settings row (step 6), and the three platforms (step 7).
