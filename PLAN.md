# Plan: the owner's decisions and the rules of done

The order of work is [BACKLOG.md](BACKLOG.md). This file holds what does not change from
item to item: the owner's standing decisions, and when an item counts as done. The audit of
2026-09-26, with every item it raised (TAB-1, SPC-4, WIN-29, ...), is
[docs/history/plan-2026-09-26.md](docs/history/plan-2026-09-26.md); an item from it that is
still open is a BACKLOG row naming its id.

## The owner's decisions (2026-09-26)

1. Horizontal tab mode stays; do not remove or hide the toggle. Switching either way must
   not crash, Stedding's views are torn down and rebuilt with the strip, menu ids are
   range-checked, and Spaces, pins and folders keep working in horizontal mode
   (`docs/features/spaces.md` B34, `docs/features/menus.md` M9).
2. Peek is on by default (2026-10-25; `S-93`): `stedding.peek.enabled` registers true.
3. The Space sleep timer defaults to Never (`stedding.spaces.sleep_minutes` is 0). A tab
   sleeps only when `MaySleep` in `sleep_tabs.cc` allows it; a pin or essential sent home by
   decision 11 is unloaded whatever it is doing (`docs/features/tabs.md` R6).
4. The cuts in patch 0055's message are approved and applied (`S-61`). The old sidebar
   folder stays withdrawn (`docs/features/sidebar-file.md` Sf3); sync through a folder,
   decision 18, replaced it.
5. ⌘9 selects the last visible row (`docs/features/tabs.md` R10, R11).
6. Collapsing the folder that holds the active tab keeps that tab showing under the header,
   with no tab switch (`docs/features/folders.md` F3).
7. Deleting a Space asks first; deleting the active Space then shows its neighbour. Only the
   last Space cannot be deleted (`docs/features/spaces.md` B5).
8. Document an importer only once it exists. Since 2026-11-01 Chrome, Edge, Brave, Vivaldi
   and Opera come in as Dia does (`docs/features/import.md` I43; the earlier reader was
   dropped, WEB-15).
9. Little windows get no Space commands; "Open in Stedding" is the way into the main window
   (`docs/features/little.md` E2, E7).
10. Tests that pin a bug are decided from the spec row and Arc's behaviour. Ask the owner
    only where the two disagree.

## Later decisions

11. ⌘W, a middle click and the tab menu's Close unload a Space pin or an essential and send
    it back to its home, in its place, whatever it is doing, after the page's own "Leave
    site?" if it asks (2026-10-20; `docs/features/pins.md` H3, H16). The close button on an
    awake Space pin is a minus that does the same. Once the pin is asleep at its home the
    button is an x that asks "Remove this pinned tab?" before removing it (2026-10-28; pins
    H29, GitHub issue 50). With the setting off, ⌘W, the close button and a middle click
    close the pin (H9).
12. A top-level folder can join a Space's pinned run, and its tabs are then pins (2026-10-20;
    `docs/features/folders.md` F38). Essentials take no folder.
13. On Windows the extension chord is Ctrl+Alt+E (2026-10-20; `docs/features/toolbar.md`
    T39).
14. Essentials stay shared by every Space, as in Arc (2026-10-21). A Space with an
    Independent session shows essentials of its own instead (2026-10-22, ADR 0028; `S-254`,
    GitHub issue 8). When every Space has its own session, the shared essentials show in
    each, so they can still be reached. There is no setting for them.
15. Spaces switch with a sideways scroll over the sidebar, as in Arc (2026-10-21, GitHub
    issue 10): a tilt wheel and Shift with the wheel, and on Windows also a touchpad's
    sideways scroll and Ctrl with the wheel. No Control with the wheel on the Mac. A
    vertical scroll never switches (`docs/features/spaces.md` B39), except over the Space
    chips (decision 29).
16. An issue a user files on GitHub is a suggestion unless it reports a bug (2026-10-21).
    Bugs are fixed; a requested feature is built only once the owner has said yes. Nothing
    is said or closed on GitHub (`AGENTS.md`, red lines), except decision 36's notes that
    something shipped or was fixed. Labels only when the owner asks (2026-10-23, widened
    2026-11-07 and -08): a kind (`bug`, `enhancement`, `question`; `crash` or `regression`
    beside a bug), an `area: …`, a `platform: …` where it is one platform's, and a status,
    each as `status: …`: `needs decision`, `needs info` (waits on the reporter), `planned`,
    `later` (in the backlog), `in progress`, `fixed on main` (ships next), `released`,
    `verify` (released, waiting for the reporter). `upstream` is the pin workflow's own.
17. The address does not jump when the field takes focus (2026-10-23, GitHub issue 14;
    `S-275`; `docs/features/toolbar.md` T18). The field is the whole row in every state
    (2026-10-24; toolbar T34). Its width is a setting: full width, or a field centred on the
    page at 800, 640 or 480 DIP (2026-10-28; toolbar T48). Wide and centred, 800, is the
    default (2026-11-02).
18. Sync has no account and no Stedding server. It goes through a folder the user picks, and
    is off by default (2026-10-23, GitHub issue 20; `S-282`; ADR 0029;
    `docs/features/sidebar-file.md` Sf7–Sf41). WebDAV or S3 storage the user sets up is an
    alternative to the folder, never a replacement, and nothing for it ships with the
    browser: no provider, key or sign-in client (2026-11-06, GitHub issue 77;
    `S-426`; ADR 0032; Sf43–Sf57).
19. A peek shows over the page, inside the pinned tab's window, as Arc's does (2026-11-01,
    GitHub issue 62), and the earlier behaviour stays available as a setting: "Show a peek:
    In a small window" keeps the little window; over the page is the default
    (`stedding.peek.style`, `docs/features/peek.md` P20). Its card wears a frosted rim, so
    it shows on a page as dark as itself; a soft glow or none is a setting (2026-11-02,
    chosen from four rendered styles; peek P21).
20. Privacy choices that cost the user something are theirs, asked in the welcome flow's
    privacy step (2026-11-02; `docs/features/welcome.md` W19): Global Privacy Control
    stays on by default, ad and tracker blocking stays off until chosen, and link cleaning
    is off by default because it can strip the code a site credits a referral by. The
    blocker's step says how it works and that an extension can block more, without running
    Stedding down.
21. A release goes out only when everything in it has passed and nothing published with it
    is in doubt: the build, the notes, the feeds, and the site's text and captures, each
    looked at as a user meets it (2026-11-10). An item that is not ready moves to the
    next release rather than going out half-checked. A capture that makes the browser look
    wrong is a defect, even when the browser is right.
22. The 0.4.0 betas ended at 0.5.0 (2026-11-13). A release's pin is its milestone's
    newest point release at more than 1% of users when the release is cut (ADR 0007), unless
    the owner names another.
23. Superseded by decision 28. It had made a release that carries features a new minor
    version (0.6.0, 2026-11-15: pins in every window, ADR 0035; settings in sync,
    ADR 0037; Live Folders, ADR 0036), which moved the version a minor every week or so.
24. From pictured options (2026-11-16): (a) on Windows with the address in the
    sidebar, the window's buttons show only from a thin strip along the window's top edge,
    never over the page, and stay while the pointer is on them (GitHub issues 118, 119);
    (b) closing the last tab of a Space shows only a row or essential that is awake, else
    the Space's own page: nothing asleep or never opened is woken (issue 121); (c) compact
    mode can hide the title bar too, shown on hover, in 0.6.0 (issue 120); (d) the player
    inside the window is option A, the audio card grows a 16:9 video above its row (S-95's
    Mp1, discussion 104), built after 0.6.0.
25. Decided on 2026-11-19: the next release moves to Chromium 158 now, due 2026-11-26 under the
    14-day promise, rather than waiting for M159, whose rollout began that day; it carries
    S-547 and S-548 (GitHub issues 123 and 122) with the move, as 0.7.0 (`BACKLOG.md`, "The
    next release").
26. Decided on 2026-11-21: Stedding stays on Chromium 158 until the owner says to move. This
    holds over decision 22 and over ADR 0007's 7- and 14-day rebase for M159 and later; a
    point release of M158 is still M158. While M159 is ahead, `tooling/check-pin` reporting
    the pin behind and the `upstream` workflow keeping its issue open are both expected.
    Ended on 2026-12-03 by decision 36: 0.7.6 moves to M159.
27. Decided on 2026-11-21: the next release carries every fix that can be made and some
    small backlog items, and it is 0.7.1, not 0.8.0 (decision 28). Three looks: the other
    Spaces' icons grey at 50%, not 35% (option A of four rendered; S-555; decision 60 makes them
    lighter in a dark window); a Space switch
    pushes the old list out as a page dragged across, the two joined, rather than one fading
    out and the other in (S-554); each Space keeps its list's scroll (S-553).
28. Version numbers move slowly (2026-11-21). Every release takes the next patch number
    after the latest release, whatever it carries: 0.7.1, 0.7.2, 0.7.3 and on, past 0.7.9
    to 0.7.10. A new minor or major version comes only when the owner names it in chat for
    that release; an agent never proposes one in notes, docs, the backlog or a tag.
    `tooling/publish-release` refuses any other version unless `STEDDING_OWNER_VERSION`
    names it.
29. 0.7.3's contents, decided on 2026-11-28 from a form of the open GitHub issues and
    discussions. The release carries: the mouse's back and forward buttons over the sidebar
    switching Spaces (issue 139); the wheel over the Space chips switching Spaces
    (discussion 128), a narrow exception to decision 15 that holds only over the chips;
    Collapse and Expand All Folders in a folder's own menu (discussion 128); Option-click
    (Alt-click) a link to open it in split view, a setting off by default (discussion 125);
    Right arrow at the end of the command bar's text to edit the selected row's address
    (issue 135; not Tab); hold Esc to close a peek, a setting off by default (issue 132); a
    tab dropped on another tab to make a split (issue 131); a drag to the hidden sidebar's
    edge revealing it, and drops on its rows (issue 138); a setting to allow new extensions
    in private windows (issue 143); the player inside the window, off by default (S-95's
    Mp1, discussion 104), later moved to 0.7.4 (about 11 to 13 days; plan in
    S-95's row). A pin's drift mark counts the query and the fragment too (issue 147).
    Translate, which has no key, keeps no dead settings (issue 133); nothing translates a
    page in 0.7.3 (superseded for 0.7.4 by decision 30: pages are translated on the
    computer). Reading List stays hidden (issue 142). A new window lists the same unpinned
    tabs as the others, as Arc's do (issue 111): option A was chosen, one list per
    Space in every window with each page live in one window at a time, for 0.7.4 rather
    than holding 0.7.3 for it. Chromium stays on 158 (decision 26; issue 141). The Windows
    build for ARM (issue 69) is not in it.
30. Decided on 2026-11-29: pages are translated on the computer, planned for 0.7.4 (issue
    133, ADR 0038, `docs/features/translate.md`, S-577). Chromium's Translate UI stays, over
    Chromium's on-device translator, with no key and no page text leaving the machine. It is
    offered by an icon only, never by a bubble that opens by itself. The first translation
    into a language starts its download at once and says its size. The icon, in the address
    field, the bubble, the page menu and the toast, is Chromium's neutral translate glyph,
    not Google Translate's G (2026-11-29, option B of rendered options). A fact of the
    build, not a further decision: the page's right-click Translate row and a Translate
    button pinned to the WebUI toolbar show the same glyph (`docs/features/translate.md`
    Tr7).
31. Decided on 2026-11-29: 0.7.4 carries all four of its items, S-573 (the first Option-click
    on a page did nothing), S-577 (translation), S-572 (issue 111, option A) and S-95's Mp1,
    with S-578 already on main, and waits for all of them rather than shipping the smaller
    ones first. They are built one at a time in one checkout, in that order; Arc's own
    behaviour with two windows, which S-572 needs, is checked early, before Arc shuts down on
    2026-12-22. Superseded on 2026-11-30 by decision 32.
32. Decided on 2026-11-30: 0.7.4 is released by the next morning, with S-573, S-578, the
    review fixes of 2026-11-30 and translation (S-577) as far as it is finished overnight;
    S-572 (issue 111) and S-95's Mp1 move to 0.7.5. The Mac's real-input checks run late
    that night; until then the Mac gets builds only, nothing on its screen. Quick fixes from
    the latest issues may join. First, the work's own processes and tests are improved.
33. Decided on 2026-12-01: every release is Windows, macOS and Linux from now on, tested
    well, with a plan of what builds where and when that rebuilds little and runs in
    parallel (`docs/PLATFORMS.md`, ADR 0039). Linux's updates come from a signed apt and dnf
    repository on GitHub; its signing key has a backup on the Mac. The PC may run a Hyper-V
    VM for Linux's real screen, and reboot for it.
34. Decided on 2026-12-02, choosing the next releases: Linux comes first. 0.7.5 ships
    within days, the first release on all three platforms, with S-582's fixes, translation's
    remaining rows that need no pick (Tr11, Tr13-Tr15) and bug fixes. S-572 (issue 111) and
    S-95's Mp1 move to 0.7.6 and after; the check of Arc's own two-window behaviour that
    S-572 needs still happens before Arc shuts down on 2026-12-22.
35. Decided on 2026-12-02: a release is published on the three platforms together, once
    every platform's build is ready: no platform's image goes out ahead of the others' (0.7.5
    went out for Windows and Linux first, the Mac's image after). On the Mac, short checks
    run in short idle stretches and the long suites in long ones. Amended on 2026-12-06 (ADR
    0042): together stays the default, and a fix that cannot wait goes out for its platform
    alone, with the next patch number.
36. Decided on 2026-12-03, from a page of choices on every open issue and discussion:
    - 0.7.6 moves to Chromium 159, the newest M159 stable at release time, which ends
      decision 26's hold (S-595, issue 141). It goes out by about 9 December if the port
      allows, small and safe: M159, S-587, S-588, a Save dialog for the sidebar's exports
      (S-592, issue 151), a double-click on an Essential that sends it back to its pinned
      page, on by default with a setting in Settings › Stedding › Tabs (S-593, issue 154),
      separators between a folder's rows (S-286, issue 149), and bug fixes. S-572 and S-95's
      Mp1 go to 0.7.7.
    - A Windows ARM64 test build (S-404, issue 69) now, before 0.7.6's own builds: a zip
      that does not update itself, marked untested. Linux ARM64 too, if it can be built.
    - Linux (S-586): a signed tarball in 0.7.6, the AUR package once an AUR account exists,
      the AppImage next; no Flatpak, Flathub or Snap for now.
    - S-572 (issue 111) is a setting. A page live in one window moves to another only on a
      click or a keyboard choice there, never because a window was focused. Each Space keeps
      its own pins.
    - Keyboard shortcuts go into the sidebar's export file and sync (S-594, issue 150, with
      issue 130's shortcut part); issue 130's other half, Chromium's own settings, stays
      later.
    - GitHub: the agent posts only short notes that something shipped or was fixed, with the
      closes that go with them (issues 148 and 153 and discussion 128, 2026-12-03). The
      owner posts every other comment and moves issues to Discussions (146 and 152 are to
      move).
    - Amended on 2026-12-04: Linux also ships a Flatpak from Stedding's own repository at
      flatpak.stedding.dev, not Flathub, with 0.7.6 (S-597, ADR 0040); the AppImage ships in
      0.7.6 too. The tab-group fix ships in 0.7.6 (S-598), and so do Translate's settings and
      shortcut (S-577's Tr10 and Tr17), once planned for 0.7.7, since every pending branch
      was to be merged. The site offers every build of the current release and the ARM test
      builds in a card of their own (ADR 0031's amendment).
37. Decided on 2026-12-06: the ARM builds join every main release. From 0.7.8 the Windows
    and Linux builds for ARM64 are built, tested and published with each release and update
    themselves: an ARM64 installer on Windows with its own items in the feed, arm64 packages
    in the apt and dnf repositories, an aarch64 AppImage and Flatpak on Linux (S-604, ADR
    0041). The ARM side releases end at 0.7.6.1.
38. Decided on 2026-12-06 (ADR 0042): releases gain four kinds of flexibility. A fix that cannot
    wait goes out for its platform alone, with the next patch number (first: 0.7.7 for Linux);
    a release may be offered in seven groups over a chosen time; a beta channel, off by
    default in Settings, takes pre-releases on the Mac and Windows; and a release can be
    paused where the platform allows it. The updater's parts reach the Mac and Windows in
    0.7.8 (S-610 to S-613).
39. Decided on 2026-12-06: 0.7.8 waits for its three features: one list of tabs in every
    window (S-572), the player inside the sidebar's card (S-95's Mp1) and a session of their
    own for agents' groups (S-601), with the fixes and the updater's parts already on main.
    Each sidebar keeps its own width (S-152 closed as it behaves).
40. Decided on 2026-12-06, for 0.7.8: a pin dropped on a pin makes a pinned split in the
    target's place, the dragged pin's place closing up, and splitting it again returns both
    pins (S-596, issue 155); an extension's tab groups count as an agent's unless that
    extension is marked "not an agent" in Settings (S-602); all three of S-125's conveniences;
    and the agents' "needs you" badge follows the same contrast rule in light as in dark.
41. Decided on 2026-12-06, for S-601 (agents.md Ag20): agents' tabs open in the Space's own
    session unless Settings chooses another for all agents or one agent; every tab an agent's
    extension opens takes the chosen session, before its first request; Move to Session waits
    for the group's quiet moment with no time limit, the group's menu offering Move Now (which
    asks first) and Cancel; the choice stays on the computer, out of sync and the export file.
42. Decided on 2026-12-07, replacing decision 39's hold: 0.7.8 is released now on all three
    platforms with what is built, and S-572, S-95's Mp1 and S-601 move to 0.7.9. GitHub issue
    158's "keep a tab awake for a while" joins 0.7.8 (S-616). While the Mac is in use, its half
    of the gate is what needs no screen: the build, the unit suites, signing, notarization and
    the feed; the Mac's browser suites and acceptance run at the next time the Mac is free.
43. Decided on 2026-12-09: 0.7.9 waits for every step of its plan (BACKLOG, "The next
    release"), with no cut. S-95's Mp1 takes its plan's answers: with the sidebar closed the
    video goes to Chromium's picture-in-picture window; there is one player for the app and the
    card is not dragged (Mp4's drag inside the card is dropped); a minimized window keeps its
    video in the card; the hover controls' look is picked from renders. Arc's two-window check
    for S-572 is driven on the Mac the next time it is free, before 2026-12-22. A Windows 10
    test VM is made on the PC for S-619. A beta, v0.7.9-beta.1, goes out before 0.7.9 to try
    the phased rollout and the pause (S-611, S-613) on a real copy.

44. Decided on 2026-12-09: the address row always shows a colour taken from the page, never
    the window's own ground for want of a read: a page whose top changes after its load is read
    again without the person scrolling, and an edge of several colours still gives the row a
    colour from that edge (S-621). The row beside the camera in Mac full screen takes the page's
    colour too (S-622). That full screen stays Stedding's own window over the whole screen,
    since macOS's own full screen keeps the row beside the camera for the menu bar (toolbar
    T55).
45. Decided on 2026-12-09, from rendered options: an agents' group's header marks the session
    its tabs live in with a disc in the session's colour (S-601, option A), and a move waiting
    with an arrow and the target session's disc (option B's waiting mark); the video in the
    sidebar's card shows a large round play or pause in the middle and small round back-to-tab
    and close buttons in the top corners, with no wash over the video (S-95's Mp1, option D);
    a separator may carry a label, at its start in the rows' muted colour with the line after
    it (S-286, option A).
46. Decided on 2026-12-09: Chromium's "started debugging this browser" banner stays for every
    extension unless the person marks one quiet, from the banner's own "Don't show for" button or
    a per-agent switch in Settings › Stedding › Spaces; an extension marked quiet drives pages
    without the banner while its groups' headers and the agents' tray show that it is driving,
    with Cancel there (S-629). Everything agents touch holds with many groups at once: one agent
    extension running several tasks, each in a group of its own, beside other agents (sessions,
    Move to Session, the agents' place, pins, the banner).
47. Decided on 2026-12-09, for 0.7.9, after byearc.com's comparison (which counts Arc's features
    a browser has): a split holds up to four panes, as Arc's did (S-632); and a basic Boosts
    is built after all, ending ADR 0012's deferral for that part: a page element zapped
    (hidden) for good on its site, and a site's own CSS, both kept on this computer and listed
    in Settings, with no scripts (S-633). Easels stay deferred.
48. Decided on 2026-12-10, after v0.7.9-beta.1: decision 43 stands, so 0.7.9 waits for all six
    steps, S-572 included. No more betas before it: 0.7.9 follows beta 1 directly, and its feed
    items go to every copy at once, with no phased rollout.
49. Decided on 2026-12-14, after 0.7.9: Boosts travel with sync, on by default and possible to
    turn off. A site's zapped elements and CSS, and Boosts' switch, become a third box of sync
    beside Settings and Extensions (sidebar-file Sf58), ticked by default; the same holds for
    whatever else sync comes to carry where it makes sense. This ends the "until carrying them is
    decided" of Sf59 and boosts Bo9 (S-648). What an update does on computers already syncing
    is the owner's next choice.
50. Decided on 2026-12-14: the pin stays on Chromium 159 for now. Chromium 160 reached 0.5% of
    Mac and Windows stable users that day; the move waits a week or two for it to settle, then
    goes ahead without a further word, as its own step of 0.7.10 or the release after.
51. Decided on 2026-12-14, for 0.7.10, four of the open questions:
    - Sync: what sync carries by default reaches every computer, including ones already
      syncing at the update, with a one-time notice that says what now travels and a button
      to turn it off (S-648).
    - Each Space's open tabs travel with sync, shown asleep on the other computers, on by
      default with a box in sync to turn it off; the first-run screen offers the same choice
      (S-643, GitHub issue 166; decision 60 keeps an agent's tabs out and lets untouched ones
      leave).
    - Same tabs in every window becomes the default in 0.7.10 for everyone who never touched
      the setting, once the checks ADR 0046 names pass, tested thoroughly (S-572).
    - A page showing in another window draws as its last picture, blurred, with "Open in
      another window" and Show Here (S-572 D8).
52. Decided on 2026-12-17, for 0.7.10:
    - It ships sooner, with what is built and four things left: S-654, a calmer look for a page
      showing in another window, closed windows in Recently Closed, and the gate. The rest of
      its plan moves to 0.7.11 (`BACKLOG.md`, "The next release").
    - A page showing in another window: two or three new versions are rendered from a real build,
      light and dark, to pick from; until then decision 51's blurred picture stands (S-572 D8).
    - A window closed while another window shows the same tabs gets one entry in Recently Closed,
      which opens the window again with no tab doubled; marking the entry as a window is welcome,
      not required (S-655).
    - A pin open in two windows and unpinned leaves a tab in each, as built (windows G15).
53. Decided on 2026-12-17, for 0.7.10: a page showing in another window is drawn with no card,
    "Open in another window" and a quiet Show Here on the page's picture, well blurred and
    faded into the Space's colour (S-572 D8; replaces decision 51's look).
54. Decided on 2026-12-18, for 0.7.11 unless a row says otherwise:
    - Help › Report a Problem opens GitHub's new-issue form, prefilled with the version, the
      system and steps to fill in; for people without a GitHub account, a short form on
      stedding.dev that files the issue itself, through a Cloudflare Worker on the free plan,
      rate limited and behind Turnstile so it cannot be used to spam GitHub or run up a bill,
      and that also emails the owner. Nothing is sent without the person's click. No crash
      reporter.
    - S-641: an extension closing a pin with unsaved text asks "Leave site?" as ⌘W does (pins
      H31); a pane moved out of a split leaves the rest a split (splits J25); an extension's
      script or message aimed at an asleep tab wakes it (S-627; decision 60 replaces this: only an
      agent's does); a tab an agent opened before
      grouping it moves to the agents' session, reloading once (agents Ag20).
    - A tab whose address changes does not change on the other computers (Sf80, as built).
    - The copy of a PDF opened in the system viewer is deleted at quit (S-125; decision 60
      replaces this on the Mac and Linux). A fresh
      profile's first launch writes no backup (S-497). A Space duplicated by an old sync is
      offered for merging once, only where one exists (S-494). A notification of a Space whose
      own session was turned off opens in the Space on screen (S-318, as built). Corrected on
      2026-12-22: since S-338 it opens in its own Space while that Space still names the
      session, and in the Space on screen once no Space does.
    - The Google services that cannot work here are removed or turned off, each checked with a
      network log first, with ADRs (S-238). A new extension is not pinned to the toolbar
      (S-241). Dark pages gets its app-menu row and a mode that follows the window (S-100).
      Dia's sidebar is not imported, and Import says so (S-101 I33).
    - Issues: 159, 161 and 164 for 0.7.11, or later if large; 167, 168 and 170's filled
      group style for 0.7.11 after renders to pick from; 170's switch hiding the Space's
      header for 0.7.11; both layouts of 163 for 0.7.11, shown first in real captures; 152,
      146, 40 (a bookmarks row, as Zen has) and 171 (a live preview of an essential's page on
      hover) in the backlog; 100 stays closed, its row kept. S-57 waits on captures.
    - Once 0.7.10 is out, issues 144, 165 and 166 get their one shipped note and are closed.
55. Decided on 2026-12-22: 0.7.11 goes out only when every check of its frozen code has ended
    clean on all three platforms, the ASan sweep included.
56. Decided on 2026-12-22: the next release is 0.8.0 and holds the whole plan in `BACKLOG.md`, "The
    next release", with no fixed date. The motion of the sidebar as it collapses and expands is
    reworked in it (S-739). What is large and matters little may move to a later release, each
    only once the owner has confirmed it. Confirmed the same day: issue 161 is not built (S-620);
    saved passwords in a peek (S-696), S-682, S-687 and S-714 wait for a later release.
57. Decided on 2026-12-24: the fix for the crash when Settings is opened in a Space with its own
    session (BACKLOG S-751) goes out on its own, as 0.7.12, before 0.8.0, once it is proven on
    macOS, Windows and Linux.
58. Decided on 2026-12-24: 0.7.12 stays as it is. A rarer crash found the same day waits for
    0.8.0, where it is fixed (BACKLOG S-751): a Space's session changed while a split is on screen
    and the pane that is not active asks before opening a page without a secure connection.
59. Decided on 2026-12-24: once 0.7.12 is out, the open GitHub issues are gone through. One that a
    published release answers gets decision 36's note and is closed; one that is new and can be
    built goes into 0.8.0. Issue 173 is met by S-659's switch, built for 0.8.0; issue 172 is
    S-760.
60. Decided on 2026-12-25, for 0.8.0:
    - Looks:
      - The sidebar closes and opens with the glide, the page sliding with its edge (S-739).
      - A filled tab group is one block with no line (S-659).
      - The essential whose page is on screen has a ring in the Space's colour (S-652).
      - A folder given a colour has its own row tinted (S-652).
      - The strip over a hidden sidebar shows the site's name alone, in the Space's colour (S-653).
      - In high contrast the sidebar is plain and the tab on screen has the system's highlight colour (S-685).
      - With tabs along the top, the address in the same row is a choice; two rows stay the default (S-645).
      - The address in the sidebar is enough as built, with no more buttons (S-645).
      - Over Windows' materials 60 percent of the Space's colour stays (S-644).
      - A sidebar that slides out over the page stays a plain colour (S-644).
      - A tab group's line and dot take the stronger colours in a light window (S-752).
      - "Archived" and "History" are as strong as "Clear" (S-753).
      - The words of a Space with nothing open are one readable grey (tabs R66).
      - The other Spaces' grey icons are lighter in a dark window (spaces B11).
    - Peeks and splits:
      - A page read in a peek is in History (S-696).
      - A peek is out of sight while Ctrl-Tab's strip shows (S-694).
      - A page that is not secure is marked in a peek as in the address row (S-691).
      - New Split View on an essential opens nothing and says why (S-692).
      - A pressed "Sign in with" button turns the peek into a tab first (S-696).
      - In a split of three or four a pane with little room has its own short address over it (S-740).
    - Spaces, sync and sessions:
      - A greyed row's commands act on its page, and a drag brings the page here first (S-662).
      - A little window left open does not stop the main window's tabs coming back (S-700).
      - A Space with its own session asks for search suggestions with no sign-in (S-726).
      - Clear Session Data forgets the zoom of each site (S-689).
      - Keep Awake stays on when a Space changes its session (S-666).
      - A clock that was far ahead is not repaired at launch, not in 0.8.0 (S-687).
      - A window follows its page when another window moves it to another Space (S-704).
      - A link dropped below a folder's last tab opens below the folder (S-668).
      - An open tab untouched for 30 days leaves the other computers' lists (S-708).
    - Extensions and agents:
      - A Space's pin is not reported to extensions as pinned, not in 0.8.0 (S-698).
      - The ring beside Agents stops with sidebar animation off (S-725).
      - An agent's tabs do not travel in sync (S-664).
      - Only an agent's extension wakes a sleeping tab (S-641).
    - Downloads and privacy:
      - A translated page's title is translated too (S-666).
      - Spell check word lists are fetched only once asked for (S-669).
      - Reading mode offers the computer's own fonts (S-749).
      - Reading mode fetches its voices at the first Play (S-756).
      - What Stedding downloads from Google stays as it is (S-241, ADR 0048).
    - Menus and settings:
      - A zap that could not be saved says why (S-663).
      - A search engine with no icon yet shows the welcome flow's coloured letter (S-750).
      - The list of switches that may be kept in Settings stays as it is (S-617).
      - "New Session…" is a plain row (S-755).
      - A tab group's editing box has no line on saved groups (S-755).
      - Menus on Windows and Linux are written one way, as "Mute site"; the Mac's stay (S-769).
    - Platforms:
      - On the Mac and Linux a PDF's copy is left to the system to clear (toolbar T68).
      - A system install on Windows shows a small window while it updates (S-667).
      - The Flatpak's DRM notice has one button, "Open in another browser" (S-679).
    - Site and film:
      - The report form files its issues as a GitHub App of the project's own (S-737).
      - The film of the split view is made again (S-740).
61. Decided on 2026-12-26: 0.8.0 is finished, tested and looked at on every platform, and then
    released, with no further word needed.
62. Decided on 2026-12-27: 0.8.0 goes out with S-372 open. S-776 (an extension's popup that is slow to
    open) and S-372 (the stall as a Space switches) are for 0.8.1, and work on 0.8.1 waits for the
    owner's word.
63. Decided on 2026-12-27: "Tab group style" is Filled block by default, from 0.8.1 (S-779). It was
    Line (S-659).
64. Decided on 2026-12-27: 0.8.0 is no longer offered, on any platform where that can be done (ADR 0042),
    because of S-780: with an AI extension that speaks to every tab, a restart loads every tab at once.
    0.7.12 is the newest release again until 0.8.1. The leaning is that 0.8.1 carries everything planned
    for it, S-780 first, and not that fix alone; work on it starts on the owner's word.
65. Decided on 2026-12-27: 0.8.1 carries everything planned for it, and is released once its checks
    pass, with no further word needed.
66. Decided on 2026-12-28: the next release, 0.8.2, takes from the backlog, from the GitHub issues and
    from new ideas alike. Its list and its order are in `BACKLOG.md`, "The next release". The whole of
    it is built, the new features too.
67. Decided on 2026-12-28: 0.8.2 is held. Four releases came out in seven days, and 0.8.0 had to be
    replaced the day after. No more features go into it: the faults still open in the code are fixed
    first, its new code is reviewed, and it is used day to day before the code is frozen for the gate.
68. Decided on 2026-12-28: 0.8.2 is in no hurry, and decision 67's "no more features" is lifted. A wider
    search for faults and improvements comes first, with a comparison against the leading browsers of its
    kind. The motion of the sidebar's own parts as it closes to icons is reworked (S-795). A feature found by
    the comparison is built only once the owner has picked it.
69. Decided on 2026-12-28: 0.8.2 takes five features from the comparison: a switch for the hidden sidebar's
    edge, previous, next and seek on the player's card, a Space that can be locked, two-colour Space
    gradients, and a translucent sidebar on the Mac, off by default (S-803 to S-807).
70. Decided on 2026-12-29: as the sidebar closes to icons and opens from them, its old form fades out as
    the new one fades in, and no icon travels (S-795). A split pinned or unpinned moves to its side of the
    Clear line as one row (S-797). ⌘W on pins and loose tabs together puts the pins to sleep and closes
    the loose tabs (S-798). The setup screens gain the choices of S-812, in 0.8.2.
71. Decided on 2026-12-30, for 0.8.2: the Space's name and the line with Clear each have a switch of their
    own (S-814, GitHub issue 173), and whatever else of the backlog can be finished whole goes in too.
    Whether 0.8.2 moves to Chromium 160 is decided by 2027-01-04, once it is close to everyone.
72. Decided on 2026-12-31: 0.8.2 waits for one more search for faults in all of the code, and carries the
    fixes (S-830 to S-851). Its gates run again on the final series.
The operator's own request in chat comes before any of this and before BACKLOG's order.

## When an item is done

A green unit test closes nothing. An item is closed when all of these hold:

1. Its check passes on a real build: the shipping configuration of the current pin, launched
   as the app and used through its interface. The date, the commit and the result go into
   the item's row or `docs/PROJECT-LOG.md`.
2. A test that goes through the user's path, not a helper, was seen red before the fix and
   green after, and a `tooling/dev test` filter runs it. Input, focus, drag and restore need
   a browser test (`chrome/test/stedding/`, with `PRE_` steps for a restart). A unit test is
   fine for pure logic but never proves a spec row on its own. A capture proves pixels only.
3. The spec row cites that test, and the spec and the code's comments say what the code now
   does.
4. Suites that touch lifetimes ran clean with DCHECKs and the dangling-pointer detector on
   (`win-checks`, `mac-checks`), and under ASan before a release
   (`docs/ROADMAP.md#the-quality-bar`).

## How items are taken

- **One root cause is one change.** Items that share a cause are fixed together. Finish one
  change's check before starting the next. A fix goes into the patch that owns the code
  (`tooling/fold-fix`, `patches/README.md`).
- **Confirm before fixing.** A finding read in the code but not seen happening is reproduced
  first: a failing test, or the failure on a real build. If an honest attempt does not
  reproduce it, record the attempt and close it as not reproduced. Nothing is fixed blind.
- **Defects before features.** New features wait until the core-loop gate passes (`S-173`;
  its script and the record of each run are `docs/features/acceptance.md`), unless the
  operator asks for one in chat. A crash, data loss or a broken privacy promise is built at
  once.
