# Project log

What was built, newest first. Nothing here is needed to do a task: `AGENTS.md` carries what is true
now, `BACKLOG.md` the order of work, `PLAN.md` the owner's decisions. Until 2026-09-30 this file was
the "State of the project" section of `AGENTS.md`. The entries of October and
November 2026 are in
[docs/history/project-log-2026-10-11.md](history/project-log-2026-10-11.md); work closed before
2026-10-15 is the table in [docs/history/archive.md](history/archive.md).

## 2026-12-23 -- 0.8.0: a release's upload can be run again

S-706. `tooling/publish-release` refused a release that already held one of this machine's files, so an upload that
stopped half way was finished by hand. It now compares each file that is up with this one by SHA-256, adds the rest,
and refuses only another build of the same file. `tooling/check-repo` has a new check, "dnf": the dnf index on `main`
is live the moment it is pushed, so an index `main` does not have yet passes only when GitHub's release holds each
package it names, in that build. Both have a test that fails on the scripts as they were. Neither has been used in a
real release yet.

## 2026-12-23 -- 0.8.0: Web Push in a Space with its own session

Not released. S-699 is fixed (patch 0265, sessions S56). A site in a Space with its own session was subscribed to
push messages and got none: the message went to the profile's own storage, where that Space's service worker is not,
and the subscription was ended. The push service knows a subscription by its site and its worker's number, so that
number names the session now, and nothing the profile's own subscriptions have stored changes. That is 10 files of
Chromium's in place of the 12 to 15 that a session beside the number would have taken.

On the Mac (`release`) the five new tests pass; four of them fail with the part they cover taken out, the fifth is a
case that did not exist before. Chromium's own unit tests of push messages pass, and so does the whole unit suite.
Push messages are sent by Chromium's test driver there: no message from a real push server has been tried yet. On
Windows (`win-release`) and Linux (`linux-release`) the five tests pass too.

## 2026-12-23 -- 0.8.0: tab group styles, and what the last two entries missed

Not released. S-659 (GitHub issue 170) is built (patch 0264): "Tab group style" in the Sidebar card, with Line, the
default, Tinted header and Filled block, and "Show the Space's name and Clear" (sidebar Y64 and Y65). They were
looked at on the Mac, light and dark, with the sidebar open and as a rail. The looks changed two things: in the rail
the block stuck out to the left of the icons, and the tints were stronger than a title's contrast in the dark allows.
Measured on the first captures, a title on them had 7.3:1 in a light window and 4.8:1 in a dark one; both are
paler now.

A test of the filled block found an older fault (S-746): a group named and folded in one step, as an extension does
it, kept its rows for the keyboard and a screen reader.

The whole unit suite had not been run after S-617 and S-238 went into their patches, and it found two things: the
kept switches were in neither list of what sync carries (they stay on the computer), and three of Chromium's tests of
its HTTPS-First mode expected Enhanced protection, which is never offered here. Both are corrected, in patches 0263
and 0262. The checks build on Windows (`win-checks`) found a third, in a test of ours: a saved password reported as
reused, with no account named. On Windows (`win-release`, `win-checks`) and Linux the tests of these three pass.

## 2026-12-23 -- 0.8.0: the Mac's owed looks, and two faults they found

Not released. The looks at a real build that open items waited for were done on the Mac, light and dark. Closed by
them: the row that fills the title bar in full screen (S-590), a right-to-left window with nothing above the page
(S-558), the rail and the welcome's steps (S-582), a double-click on an Essential (S-593) and the export's Save dialog
(S-592). S-601, S-607, S-654 and S-655 keep what is left of them.

Two faults were found and fixed. In full screen and in a maximized window the address row's last buttons sat 6 DIP too
far from the window's edge, and stayed there until the next layout after leaving (S-744): measured on the real window,
30.5 DIP before and 24.5 in every state after. The welcome's window had square corners (S-745), its page covering the
frame's round ones. Each has a test that fails with the fix taken out. On the Mac (`release`) the address row's tests
(85) and the welcome's (49) pass. On Windows (`win-release`)
and Linux the two new tests pass.

## 2026-12-23 -- 0.8.0: switches kept in Settings, and a seventh Google service

Not released. S-617 (GitHub issue 159) is built (patch 0263, `docs/features/command-line.md`): the Command-line
switches card of Settings › Stedding keeps Chromium's switches for every start. A list kept by Chromium says which
switches turn off a protection; those are not kept, and a test holds the two lists together at the next pin. The
card was looked at on the Mac, light and dark. That look changed three things: Tab from the text box reached the
window and not the Relaunch button, which was drawn only after the box was left; the box was a heavy grey; and the
red of a problem's line was too dark in the dark theme, in the Boosts and Live Folders cards too.

S-238 has a seventh service: "Get image descriptions from Google", for people with a screen reader (privacy Q28,
in patch 0262). It is off until someone switches it on, and then sends pictures to a service that refuses them.

On the Mac (`release`) the twelve new tests pass, and fail with the changes taken out. On Windows
(`win-release`) and Linux they pass too.

## 2026-12-23 -- 0.8.0: no Google service without its key, and a region screenshot measured

Not released. S-238 is done (patch 0262, privacy Q22 to Q27, ADR 0047). A network log of a fresh profile on Linux
(`linux-release`, the code before the change; local pages only) showed what was sent and refused: a request for
each downloaded program; one for each sign-in, saved or not, where `docs/PRIVACY.md` said "when a password is
saved"; and a page's voice input, the microphone opened first. Reading for the others that need the key found
three more: the enhanced spell check, the check of a page where a password saved for another site is typed, and
the location service. The log also gave the host `redirector.gvt1.com` sends a spell check dictionary's request
to (S-669). A log of a build with the change is still owed.

S-702 is closed with no fault. A drag posted as real events, in a window and in full screen with the address row
and without, gives the picture of what it went round. The drag had no test before; it has one on the Mac now.

On the Mac (`release`) the new tests pass, and the seven that look for something no longer sent or offered fail
with the change taken out. `GoogleLocationTest`, for Windows and Linux, has not run yet: that computer was busy
with the AddressSanitizer build's browser tests.

## 2026-12-23 -- 0.8.0, the first batch: the faults people meet first, and what was decided on 2026-12-18

Not released. The first batch of the plan in `BACKLOG.md` ("The next release"): 36 rows closed and 27 cut to
what is left (`docs/history/archive.md`), in 118 of the 260 patches and a new one, Report a Problem (0261,
S-737). The pin has not moved.

Found by the full suite on the way: S-742, a page dragged into another window's list went back to the Space it
came from, in 0.7.11 too. Two explanations made by reading were each half of it; a trace of one run showed the
rest. Every part of the fix, switched off alone, turns a test of it red.

Of the 202 new tests, 190 failed on the code before the change or with their fix switched off; the commit says
of each of the other 12 why it was not seen to. Nine of the new tests matched no filter in `tooling/dev`, so the
suites below ran none of them. They were run by hand on each platform that builds them, pass, and are in the
filters now.

On Windows (`win-release`): 2,288 unit tests pass. Of the 2,732 browser tests four failed, alone too: three
looked for something this batch had moved and are corrected, the fourth is S-742. On Linux (WSL2,
`linux-release`): 2,229 unit tests pass; of 2,440 browser tests eight failed, three of them S-742. The other five pass
alone, four of them for the keyboard focus another test's window took: they run alone now (`tooling/dev`).
With S-742 fixed, the tests about it and those beside it pass on both. On the Mac (`release`): the unit
tests pass (2,289 in that binary); of the 2,747 browser tests four failed, three of them on a stalled machine
(they pass alone, twice), the fourth looked for the outgoing Space's row where it was drawn before S-729.
On Windows with DCHECKs and the dangling-pointer detector (`win-checks`): the unit tests pass, and one browser
test of 2,736 ended the browser: S-743, a check of Chromium's that a key given to the toolbar runs into on a Mac
with full keyboard access, and that is a crash from Chromium 163. The check is out. No dangling pointer.
In the AddressSanitizer build (`win-asan`) the unit tests pass, and there is no report in the browser tests
either; one of them, `SplitPanesWindowTest.AHandleSaysTheSharesItMoves`, failed among the others and passed
alone, twice.

The address row was looked at in splits of two, three and four on Windows and on the Mac, light and dark.
Left: S-739's motion, which waits for a choice between recordings; S-737's form on the site; the choices on
which S-685 and others wait.

## 2026-12-22 -- 0.7.11: the gates of the frozen tree, and the release

The tree is `ecf5e621` (260 patches on Chromium 159.0.8154.113), the same on all three machines: the
one of the entry above it, the fourth audit's fixes folded in. Every gate ran again on it, and the
release waited for the last of them, ASan (`PLAN.md` decision 55).

One test fails alone everywhere, `CommandBarActionsTest.EveryRowRuns`, and the fault is the test's:
it never leaves an empty Space's own page. With only the test corrected it passed three times of
three on the same build (S-728).

On Windows, `win-release`: 2,240 unit tests pass; of the 2,585 browser tests one more failed among the
others and passed alone, `MotionFramesTest.TheSlideNeverStopsWhereTheSpaceChanges`. The installer took
an installed 0.7.10 to 0.7.11 and kept its pins. `win-checks` (DCHECKs, the dangling-pointer
detector): 2,240 unit tests pass; two browser tests failed among the others and passed alone,
`FindWordsTest.ArcsWordsFindTheRoutes` and
`SidebarSyncTest.AChangeMadeWhileTheFolderWasAwayIsWrittenOnItsReturn`. `win-asan`: 2,240 unit tests
pass, and AddressSanitizer found no fault in the memory of the 2,585 browser tests: its three reports are
the machine's memory running out at one moment. Six tests failed among the others, four of them then.
Alone, four passed; `CommandBarActionsTest.EveryRowRuns` failed, as in every sweep (S-728), and
`BoostsTest.ATapsTouchesStopAtThePicker` failed once of twice, at its own premise (S-734). At the display's
own 150% S-661's thirteen pass on `win-release` and `win-checks`; its split restored off screen and the
two tests of S-646 passed three times of three on `win-asan`. On the installed 0.7.11, with real keys and pointer:
TST-7 all 5, TST-6 all 14, TST-9 all 20 and the split part all 8, the last two after the harness had been
given the build's version (`docs/features/acceptance.md`). The ARM64 installer is built from the same tree.

On Linux (WSL2, `linux-release`): 2,192 unit tests pass, and 2,288 of the 2,289 browser tests. The x64
and ARM64 packages are built and signed, the apt and dnf repositories and both Flatpaks made from
them. On the GNOME VM (Ubuntu 24.04, X11) an installed 0.7.10 took 0.7.11 by
apt from the signed repository's files and started named as GNOME, as XFCE and not named; the tarball
stops with its message until its sandbox helper is set up, then starts; the AppImage says why it cannot
start there; ten states were captured and looked at. An installed Flatpak of an
earlier build of 0.7.11 took this one with `flatpak update` from the release's own repository (commit 57153e5c), and started.

On the Mac: the image is signed with the Developer ID, notarized and stapled, and `verify-build` passes
(full screen left out). 2,252 unit tests pass in `release` and in `mac-checks` (DCHECKs). The whole browser suite of `release`, 2,591 tests, ran on the
frozen build in the Mac's virtual machine (macOS 27.0, `docs/PLATFORMS.md`) in 71 minutes; seven failed.
`EmptySpacePageW2B04Test.EnterOnSupportOpensSponsors` and `PinsEveryWindowTest.ANewWindowWithManyPinsOpensSoon`
passed alone. Three failed for what the guest lacked, a data file of upstream's fake account server and a
screen as tall as the Mac's, and passed once it had both. Two are faults of the tests: `EveryRowRuns` (S-728)
and `PageColourRowTest.AColourOfTheSameLevelsPaintsTheRowAlone` (S-733), which passed there with its correction. The 83 tests
this round's fixes added or changed ran there on `mac-checks` too: all pass but that colour test, as frozen. A first run of
them was thrown away: each window waited 30 seconds for the guest's graphics device, and a restart of the guest
ended that. From a local signed feed, a copy of the released 0.7.10 took
the image, quit, came back as 0.7.11 with its two tabs, its signature valid. On the real screen the page
after an update takes clicks in a window restored into full screen, with the toolbar shown and hidden;
0.7.10 passes the same script, so the proof of that fix stays the browser test (S-649).

The Mac's acceptance and its browser suite ran for the first time in a macOS guest of its own
(`docs/PLATFORMS.md`, "The Mac's own VM"), so the screen was needed for the update and the full-screen
checks alone. TST-6, TST-7 and TST-9 on the signed app: every part exit 0, and all 87 captures read as each
step means.

Not checked on this build: the notch, a second display and smoothness on a real screen, which a guest
does not have.

Checksums are in the release notes.

Published on 2026-12-22 on all three platforms (release commit 54197d8). ADR 0041's check ran before any ARM64 item
went out: on GitHub's ARM runners the 0.7.10 release updated itself to this one, on Windows from a copy of the
feed and on Linux from a copy of the apt repository (`arm.yml`, run 51167311735). It had not been run for 0.7.9 and
0.7.10 (S-736). Then each update was taken from what is live, starting at the released 0.7.10: on macOS in the
Mac's virtual machine, from its public image, 0.7.11 came back two seconds after the press with its tabs and a valid signature, and the
page after the update took clicks; on Windows the pill came after 25 seconds and the restart kept the tabs; apt on
Ubuntu 24.04, dnf in a Fedora 45 container and `flatpak update` each took 0.7.10 to 0.7.11. The AppImage's own
update was not tried.

## 2026-12-22 -- Audit 4: the series read a fourth time, and what it found fixed

0.7.11's gates had passed on the tree of the entry below when a fourth audit of the whole series,
by reading, found faults that should not ship. It ran in three waves (seven parts, nineteen, then
six) and five reviews of its own fixes, which found faults in them too. Most of what it found is
older than 0.7.10. What was left is BACKLOG S-696 to S-726. The tree of the entry below is not the
one 0.7.11 is built from: every gate runs again on the folded one.

Fixed, by area:

- **One tab list in every window.** A split can hold a page of one window beside a page of another.
  Brought to a window, or handed on by one that closes, it was moved whole, stand-ins and all; its
  pages now go one by one, each into its own pane (windows G31, G34, G39). The new test for it found
  one more: a split undone while its active pane showed only a picture left the other pane holding
  its page, and the browser crashed when another window took that page. A peek stays, as a tab, when
  the page under it goes to another window (G36). An extension that moves a tab group names the
  place it sees (G43).
- **Speed with many tabs.** A switch read the whole tree of child tabs once for each row, and an
  extension's look at a window read the list once for each tab (tabs R56, windows G43).
- **Pins** on an extension's page outlive its reload and update (pins H33).
- **Links from other apps** stay over the session they brought back, and a file leaves no empty
  little window (little E1, E10).
- **Peek over the page:** the blocker, the settings a page is told of, the warning on a site with
  no HTTPS, Darken This Site, and no card form where there is no place for it (peek P20, blocker
  Bk1, dark-pages Dk14).
- **A Space's own session:** what is deleted when Stedding closes, a search fetched ahead, and what
  a restart keeps (sessions S20, S24, S29, S31; `docs/PRIVACY.md`).
- **Sync:** the ledger's saves in order, what a deleted Space held, an Undo that would delete a
  Space, the backups at Stop, and a pin put back after another computer removed it (sidebar-file
  Sf18, Sf20 to Sf23, Sf26, Sf35, Sf37).
- **Import and welcome:** another browser's data is read at the Import step alone; a refused or
  empty import can be tried again; bookmarks added after a conversion can be converted (import I13,
  I42, I46, I56; welcome W3).
- **The rest:** an extension's suggestions and the chosen row in the command bar (commandbar K5,
  K18), an empty Space's page counted as a tab (tabs R66), Translate's changed text (translate Tr4,
  Tr6), a zoomed page's screenshot, Escape and an administrator's policy there (screenshot C2, C3,
  C13), a blocking list turned off and on on Windows (blocker Bk11), a letter as a Space's icon
  (spaces B42), the switcher right to left (switcher X7), the important update's bar (updates Up24).

Tooling: each build keeps the tree it was made from beside it, and a package is made only from a
build of the commit's own patches; an app or installer built before the last fixes could have been
packaged again as the commit that has them (ADR 0044).

Checked so far, on Windows (`win-release`): the new and changed unit tests with their whole suites,
and the round's 63 browser tests, twice over. Then every new test with its fix off: 75 of the 81
fail, each for its own reason, and the commit says why the other six do not.

## 2026-12-22 -- 0.7.11's gates on the folded tree

The tree is `7e756e79` (260 patches on Chromium 159.0.8154.113), the same on all three machines.

On Linux (WSL2, `linux-release`): 2,170 unit tests pass. Of the 2,219 browser tests three failed
in the parallel leg and passed alone, then three of three again. Each needs the window in front or
the pointer, which four windows on one display take from each other, so `tooling/dev` now runs
them one at a time (peek P20, boosts Bo2, translate Tr8). The x64 and ARM64 packages are built and
signed, and the apt and dnf repositories and both Flatpaks made from them. On the GNOME VM (Ubuntu
24.04, X11) an installed 0.7.10 took 0.7.11 from the signed apt repository's files and started
named as GNOME, as XFCE and not named; the tarball stops with its message until its sandbox helper
is set up, then starts; the AppImage says why it cannot start there; the installed Flatpak took
the new build and started. Ten states were captured and looked at. Two of them had shown the wrong
thing for some time: `vm-states.sh` wrote the Dark choice without leaving the desktop's GTK theme,
as Settings does, so "dark" came out light, and "hidden" named another setting.

On Windows: every unit test passes in `win-release`, `win-checks` and `win-asan`, and so does every
browser test in `win-release` and in `win-checks` at the display's own 200%. The installer took an
installed 0.7.10 to 0.7.11. Both installers are built. The ASan browser sweep, S-661's tests at
150% and acceptance follow.

On the Mac: 2,230 unit tests pass in `release` and in `mac-checks`. Of the 2,520 browser tests 12
failed in `release` and 22 in `mac-checks`, and all 34 passed alone. Every crash and most of the
timeouts fell in four short moments in which every test running at once stopped: the crash each
time is Chromium's own guard at shutdown (`CompleteShutdown took more than 30 seconds`), and the
task it names, where it names one, is the media router's reading of the network. Two more,
`AgentCallsAnswerTest`'s, met their own limit of 5 seconds in the run's first minute. The 34 are to
be run again on an idle Mac.

## 2026-12-21 -- Audit 3's part-by-part read and four diagnosed faults, folded into their patches

Audit 3's part-by-part read of the series, which the round below left open, finished the same day,
as did the ninth of its sweeps, which found nothing. The read's 34 parts gave 56 findings; each was
checked again against the code, two were refuted, and 53 of the other 54 are fixed here. The one
left, high contrast in the sidebar and the address row, needs a pick from renders (S-685). Beside
it, four rows long open were diagnosed (S-450, S-646, S-619, S-661), and so were three tests that
failed in a sweep: two showed faults in the product, the third only itself.

Fixed, by area:

- **Tabs and pins.** With the same tabs in every window, folders nested the other way round in two
  windows could crash the browser (windows G30; pinned folders had the same fault, G13). A pin
  dragged to another window while sync read the sidebar was written twice (G20). Pins are on disk
  before the session and sync's stamps (G13). Child tabs of popups and of pins (tabs R56, R60), an
  extension's keep-awake flag on new contents (R69, R70), a popped-out video whose tab or page
  changes windows (player Mp4, Mp14), the important update's bar (updates Up24), a page that stays
  when its group closes (archive A15).
- **Spaces and their sessions.** A Space deleted under the agents' view in a Blank Window crashed
  (agents Ag7). Clear Session Data reloaded tabs of other jars, left what the network service keeps
  for sites, and could clear a session chosen after its question was asked (sessions S13, S17, S46;
  `docs/PRIVACY.md`). A session's change and the pages that came from forms (S9, S21), the drop
  beside the Agents dot (Ag4), the essentials after a session is turned on or off (spaces B6).
- **Sync.** The far-ahead check now covers Boosts and open tabs (sidebar-file Sf27, Sf37); a join
  takes the sidebar as it is at the answer (Sf9); an edit just before an answer is stamped first
  (Sf12); what a removed folder still holds is in the backups and the files (Sf21); a failed write
  is tried again after 10 and 60 seconds, then by no read within a minute of a failure, where every
  read had tried it (Sf31, Sf52); and three faults in testing and
  leaving a place on a server (Sf48, Sf49).
- **Keys, the sidebar's field and splits.** Ctrl-Tab when a tab closes in mid-run, and the
  essentials in its strip (switcher X1, X3); Reload and Copy Link in the sidebar's field (sidebar
  Y46, Y51); a split of essentials takes no pane more (splits J20, J23); stacked panes' corners and
  a drag of their edge (J7, J26); the command bar's keywords and what is pasted into it (commandbar
  K18, K46); the list of sites that showed "Press again for Stedding" goes with the history
  (shortcuts Z31).
- **Peek and Translate.** The end of a long host in a peek's bar, the window's own keys over it,
  a Ctrl-Tab run that never ended there, Open as Tab while it closes, one active tab for extensions
  (peek P7, P20, P26; switcher X3); Show Original ends
  another language's translation (translate Tr9, Tr17).
- **Stedding's own pages.** The panels' page in a private or Guest window, a second click on
  Imported, the Sidebar width slider by key, a recording left on, a name typed for a Space, a live
  folder before its first answer, the blocker's wider exceptions, About's "Checking" and the
  Archive's "Yesterday" (sidebar-panels Pn3, welcome W3, shortcuts Z19, settings T9, live-folders
  Lf5, blocker Bk5, updates Up5, archive A9).

The diagnoses. S-450, issue 90: Chromium's bounce tracking mitigation, on since third-party cookies
are blocked, took finished downloads from another site's host off the list an hour or two later; it
no longer does (privacy Q21), which waits for the reporter to confirm. S-619, issue 162: a page's or
a Space's colour changed the profile's stored avatar colours, and on Windows each change redraws the
shell's icons; those colours now follow the look alone (toolbar T71), likely the cause and not
proven. S-646: a toast placed a DIP too high, and a row that stopped reading its page's colour
(T35, T31). S-661: a DevTools window at 125% or 150% keeps its size (windows G60), and a page is
taken only if its row is still on screen (G38). The split restore that fails under ASan has a likely
cause, not yet confirmed there: the session file could be rebuilt while a tab or a split was between
two windows, and the next launch came back without it; the rebuild now waits for the next save (G50).
S-575's two tests put the pointer and the focus where they need them, and a Linux drag test
now runs alone (`tooling/dev`) and fails at once with its reason where it had waited for the run's
timeout.

S-628's draft, the Space slide that does not wait for the page, is not in this round: the wait is
not measured as the cause, and the change trades the pause for a moment of the page's background.

Two reviews of the fixes found faults in three of them, corrected before the fold: a change made
while a sync place was away would have waited for the next change (Sf52), a held Ctrl-Tab over a peek
would have taken one step, and a theme set by policy would have lost its colour in the profile's icon
(T71).

Tests: 78 new and 12 changed. On Linux (linux-release), with every fix in, 630 unit and 58 component
tests passed, and 877 browser tests, of which the ones that depend on the screen were run again one
at a time and passed. With the fixes switched off there, 73 of the new tests and seven of the
changed ones failed, each at what its fix is for; four of them needed a build with only their own
fix off to show it. The other five changed ones pass either way: the test itself was what changed.
Two of the new ones are guards (`SharedTabsRestoreAsSavedTest.ASplitComesBackAsSaved`,
`SidebarSyncTest.AChangeMadeWhileTheFolderWasAwayIsWrittenOnItsReturn`), and three can fail only
elsewhere: the right ⌘ on the Mac, About's "Checking" on the Mac and Windows, the DevTools window on
Windows. Neither the Mac nor Windows has run the folded tree yet.

Owed: the gates on the folded tree on all three platforms; `win-asan` for S-646 and S-661's split
restore; S-575's runs on the Mac; the reporters' answers on issues 90 and 162. What was found and
not fixed is S-685 to S-695.

## 2026-12-21 -- Audit 3 and a second review of audit 2's fixes, folded into nine patches

A second reading review of audit 2's folded fixes, at `a25bcef67c3a`, confirmed 23 findings in five
areas. Five were important: in sync, a tab still open here was written as closed, and the next read
closed it, when a session's stand-in gave its place or another tab of its address closed
(sidebar-file Sf81, Sf82); in Translate, a ticking value put its sentence back into the page's
language until the new answer came, and a title a page hides and puts back was translated twice.
Audit 3 was to read the series part by part and in nine sweeps across it. Eight sweeps finished,
with 20 findings, 19 confirmed: three crashes an extension could cause by calling `tabs.group`,
`tabs.discard` or `sidePanel.close` with the tab id of a peek's page; Translate's ranker asking
`www.gstatic.com` for a model, and spell check's dictionary download on Linux, two connections
`docs/PRIVACY.md` did not list; a Settings handler that stopped the browser on a message of the
wrong shape; a form whose controls are named after DOM members, which hung or broke Translate; a
page's write that split a translated sentence; and eleven faults left unfixed. The part-by-part
read did not finish and left no findings. 0.7.11's first Linux gate failed one test,
`SharedTabsTest.AWindowReopenedHasItsSpaceSplitFolderAndPins`: audit 2's change to where a stand-in
goes put a window's first stand-in of a Space at the strip's end.

Each fix was reviewed and repaired, then folded into the patch that owns its code: the crashes in
0176 (peek P24); the ranker turned off in 0195 (privacy Q20, now in `docs/PRIVACY.md`); Translate's
handling of what a page writes into translated text and attributes, and the named controls, in 0207
(translate Tr3, Tr4, Tr6); the handler's checks in 0217 (Tr10); Boosts' card and picker in 0238
(Bo2, Bo8); older Chromium cookie files in 0149 (import I51); the Windows updater's 1002 line in 0249
(updates Up30); a reopened row's place before a folder or split, a close called off at "Leave
site?", and the stand-in's place, which mends the gate's test, in 0254 (windows G29); sync in 0256.

On Linux (linux-release), 26 of the 30 new tests failed with the round's fixes taken out and passed
with them in, and so did the gate's failing test. Three are guards that pass before the fixes too;
the Windows updater's test waits for the Windows gate. In that run, two at a time, two tests that
`tooling/dev` runs alone failed (`SharedTabsPictureTest.ShowHeresRingFollowsTheKeyboard`,
`OnDeviceTranslateDownloadTest.TheFirstTranslationSaysTheSizeAndDownloads`); run alone afterwards
on the same build, one at a time, each passed three times out of three.

Owed: the gates on the folded tree on all three platforms; the part-by-part read; S-669, spell
check's download, the owner's choice; the eleven faults left unfixed, S-670 to S-680; what the
fixes left, S-681 to S-684, among it Q20 seen on the wire.

## 2026-12-21 -- Audit 2's fixes, each seen red, folded into their patches

A reading audit of the series at `cee3db72969b` on 2026-12-20 listed 26 faults and the small
things beside them. This round fixed what could be fixed without the owner (the rest is
S-662 to S-668), had the fixes reviewed, fixed the review's five important and thirteen minor
findings, and folded each file's change into the patch that owns its code (18 patches, from
0016 to 0256; two test files split by hunk). S-649's cause, found on 0.7.10 in a window restored
into macOS full screen, is fixed in patch 0249; S-661's fractional-scale overlap in 0071.

Green with every fix in: Windows `win-release` (15 unit tests and 52 browser tests, scale forced
to 1), the Mac's `release` (the unit tests built there, and 51 browser tests with S-649's), and
Linux (the unit tests built there, and 51 browser tests). Red first: 47 of the new tests failed
on Windows with all eight areas' fixes taken out at once, and passed with them back. One stayed
green: the Boosts picker's named-elements test, because Blink gives a document's named items to
the main world only (`html_document.cc`), so the picker's isolated world never saw them. Its page
now puts the paragraph in a form whose controls are named after the members the picker reads, which
shadow a form's members in every world; with the picker reading members off each element it
fails, through the prototypes it passes. Four guards of the review's fixes were seen red with
their first versions put back, `setup_unittests`' path test with the updater's fix out, and
S-649's test on the Mac with the native view host's change out. One test is a guard on release
builds only (`AgentManyGroupsTest.AFolderDroppedFromAnotherSpaceGivesEveryCopy`, red under ASan).

Not yet run: the thirteen tests of S-661 at the PC's own 150%, and the DCHECK and ASan sweeps;
the next gate runs them. `tooling/seen-red --pc` copied two diffs of one file name to one place
on the PC; each copy now has a name of its own (e52b5f6). Its new tooling test failed twice on the
script before the fix, but that commit carries no `Seen red:` line, so its CI run's seen-red step failed.

## 2026-12-18 -- 0.7.10 on Chromium 159.0.8154.113, the gate on three platforms, the release

Chromium 159.0.8154.113 (Chrome's stable update of 17 December: 16 more security fixes, one of
them critical) came in over 159.0.8154.108; upstream's focus-listener fix in the Mac full-screen
controller met patch 0120, and both are kept. One fix came with it: the sidebar's list could lay
itself out on every frame (sidebar Y30), because a measured height lower than its rows made the
list take its room and then give it back, so the main thread never went idle (a Windows test
hung in about three runs of four). The test that covers it,
`TabRowRulesTest.TheListAsksTheSameHeightWithItsRoomAndWithout`, was seen red on the Mac (314
against 301) before the fix; its commit went out without the `Seen red:` line, so that one CI
run's `check-seen-red` failed, and this is its record. The release's tree is `1d02231c`.

On Linux (WSL2, `linux-release`): units all passed; of the browser tests (1,694, 378 of them
serial) two failed among the others and passed alone,
`PinnedRunTest.APrivateWindowsEmptyEssentialsSayNothing` and
`SidebarSyncTest.AFailedWriteIsTriedAfterTenAndSixtySeconds`. The x64 and ARM64 packages were
built and signed, the apt and dnf repositories and both Flatpak builds made from them. On the
GNOME VM 0.7.9 took 0.7.10 from the signed apt repository and started, with and without
`XDG_CURRENT_DESKTOP`.

On Windows (`win-release`): units all passed (2,180); of the browser tests (1,995 and 367 serial)
four failed among the others and passed alone twice, `CompactRowTest.TheKeyboardInTheRowKeepsIt`
and three of `PeekOverPageTest`'s leave-site cases. The installer updated an installed 0.7.9 and
kept its pins. Acceptance on the installed copy: TST-7 5 of 5, TST-6 14 of 14, TST-9 20 of 20.
The first try failed at its start because the shell's search panel stayed over the browser after
eight days of uptime; with that panel's process restarted the run was clean. The ARM64
installer was built from the same tree.

On the Mac (`release`): units all passed, and the browser tests 2,023 of 2,023 (348 of them
serial). The image was signed with the Developer ID, notarized and stapled, `verify-build` passed
(full screen left out) and `syspolicy_check distribution` passes. From a local signed feed, a copy
of the released 0.7.9 took the image and relaunched as 0.7.10 with its tabs. Acceptance on a copy
of the image: TST-6 and TST-7 exit 0 with every capture as each step means; TST-9 exit 0, with every capture
as each step means but steps 14 and 15, where another app took ⇧⌘C (trap 94); driven alone on
the same copy, Copy Link from the File menu shows the link toast, ⌃⌘N splits with its tab picker,
and ⇧⌘] and ⇧⌘[ step to the next and the previous row.

Checksums are in the release notes.

## 2026-12-17 -- 0.7.10's Mac round at the series' tip

At tree `e5332dcb` (S-654 to S-658 folded), on the Mac's `release` build: units all passed,
browser tests 2,023 of 2,023 (347 of them serial), and `run-mac.sh all` exit 0 for TST-6, TST-7
and TST-9, with all 87 captures read as each step means but TST-9 steps 14 and 15, where another
app took ⇧⌘C (trap 94); driven alone on a copy of the run's profile, Copy Link from the File menu
shows the link toast, ⌃⌘N splits with its tab picker, and ⇧⌘] and ⇧⌘[ step to the next and the
previous row. CI passed on the pushed series.

The `mac-checks` build at the same tree passed its units. Of its browser tests 35 crashed in
four stretches, each with `CompleteShutdown took more than 30 seconds` (S-257), and passed alone
twice. One more, `ExternalExtensionsTest.ChromesFolderIsNotRead`, crashed among the others and
alone: the dangling-pointer detector found the test's visitor holding the providers
it had just shut down. The Windows branch of the same test already forgot them first; the Mac
and Linux branch now does too (patch 0057), and it passes alone twice on `mac-checks`. The
change is to the test alone; the tree is now `7eaa114d`.

The Mac's image was built at that tree, signed with the Developer ID, notarized and stapled:
`Stedding-0.7.10-arm64.dmg`, SHA-256 `42044a11...`, and `syspolicy_check distribution` passes.
From a local signed feed, a copy of the released 0.7.9 was offered it 25 seconds in, installed it
and relaunched as 0.7.10 with its tabs, and so did a copy of 0.7.10 given a lower bundle version.
Acceptance on a copy of the image: every part exit 0, the 87 captures as on `release`, and TST-9
steps 14, 15 and 20 driven alone pass.

## 2026-12-14 -- 0.7.9: the round's last fixes, the gate on three platforms, the release

The night of 2026-12-13 to 14 finished S-572's step 7 on the Mac, the Linux half of S-328 (the
Chromium family's cookies under the XDG folder, "v11" values opened with the keyring's password
over D-Bus), S-349's recorder, S-176's shortcut dump, the rest of S-579's review and S-344's
scrollbars after a full-page capture. Real-build passes: on Windows fifteen checks with the real
pointer and keyboard (eleven rows closed); on the Mac the looks of S-95, S-98, S-118, S-441, S-600,
S-616, S-622 and S-630, which found S-96's hover edge on the wrong side with the sidebar on the
right; on the Linux VM S-572's 107 tests and the whole suite under X11 and Wayland.

Full runs at the series tip: the Mac 1,956 of 1,957 browser tests and 2,191 units; Windows
win-release 1,925 of 1,926 and 2,171 units, each run's one failure passing alone twice. The
Windows gate's win-checks build found the app menu holding Import twice (menus M3 and Chromium's
Bookmarks and lists), caught by upstream's `BrowserViewTest.ClosesAppMenuOnGlobalErrorsChanged`,
and a unit test that waited where its task's traits forbid it; both fixed. Acceptance passed on
Windows (TST-6 14 of 14, TST-7 5 of 5, TST-9 20 of 20) and on the Mac's signed image (TST-6, TST-7
and TST-9's nineteen driven steps; ⇧⌘[ and ⇧⌘] were not driven), with `verify-build` passing its
full-screen check.

The first Windows gate ran at tree `08ab0323`, before those two fixes. Its ASan sweep found no
sanitizer or dangling-pointer report; of its browser tests three failed among the others and
passed alone, and two time out under ASan alone (S-646). The gate then ran again at the release's
tree, `9c4ac026`, without the sanitizer builds: units 2,171 of 2,171, browser tests 1,925 of 1,926
(`CompactRowTest.TheKeyboardInTheRowKeepsIt` failed among the others and passed alone twice, as
in the first run), the installer's cycle, the update from 0.7.8 with its pins, and acceptance
(TST-7 5 of 5, TST-9 20 of 20, TST-6 14 of 14). The Linux packages were built at the same tree in
WSL for x86_64 and ARM64 and the x86_64 `.deb` installed over 0.7.8 on the GNOME VM with apt.
On `win-checks` at that tree, `BrowserViewTest.ClosesAppMenuOnGlobalErrorsChanged` and the unit
`ArcDataImporterTest.AQuitDoesNotWaitForARead` passed twice each.

## 2026-12-11 -- The tree after the round stopped: two folds in, five held

The 0.7.9 round stopped at 02:40 with the Chromium checkout folded further than `main`: 36
patch files and 12 feature specs changed and not committed, and six new patches at the tip
(0247 to 0252). Each fold was sorted by its evidence: a test seen red, a pass on a release build
of the series as it is, and its spec row.

Committed:

- S-98 Pn12 and Pn16 (0099, 0108; 0211's context): on the Mac a finished download dragged out of
  the Downloads panel was offered with every operation and the Finder moved it; it is now offered
  as a copy or a link only. Chromium's own Downloads page and bubble share that drag and are fixed
  with it. An empty panel says so under its field. Seen red and passing on the Mac's release build.
- S-160 (0247): an Arc `tabGroup` comes in as a folder, the result line names Arc's other profiles
  whose history and passwords were not read, and a quit no longer waits for an import. Four unit
  tests seen red on the Mac, passing on the Mac and on win-release.
- S-174's dead pinned-run flag (642dd76), from before the stop.

Held, with the checkout keeping them:

- S-156's screenshot fold into 0094: `ScreenshotCaptureTest.ALongPageHoldsTheUIThreadNoTaskPast100Ms`
  fails with the change in, on the Mac and on win-release (a UI-thread task of 0.3 to 0.4 s on the
  PC against the 0.1 s it allows). The other four tests are seen red and pass. `main` keeps 0094's
  earlier form.
- S-90 (0248): both `SecondPressBrowserTest` tests time out on win-release, three runs of three;
  the "Press again" note never shows. The unit tests pass.
- S-169 (0249): built, never run and never seen red.
- S-61's Sc2 and Fc3 (0250, 0251) and S-572 step 3 (0252) are finished, each seen red and passing on
  a release build (win-release for all three), and wait only for 0248 and 0249 below them,
  since the series has no gaps.

S-572 step 4 (extensions see each shared page once, windows G42 to G46) passed its round on
win-release, unit, browser and suites twice each, with its eight new tests seen red, minutes before
the stop.

## 2026-12-11 -- S-174: the nine surviving mutants, each seen red

The first mutation pass left nine mutants alive. Each now has a test that fails with its break
and passes without it, on the Mac's `release` build, one break at a time:

- sd04 `SpaceDragTargetTest.EssentialsRestOnlyBetweenSpacesThatShowThem`
  (space_drag_target_unittest.cc:153); sd05 `SpaceDragTargetTest.ARestKeepsTheDraggedTabOnScreen`
  (:191).
- fd04 `FolderDragTargetTest.AnEssentialAmongTheDroppedTabsStaysOut`
  (folder_drag_target_unittest.cc:155); fd03 `FolderDragTargetTest.ATabDroppedOnAPinnedFolderIsItsPin`
  (:178).
- sm02 `RestoreTest.ABlankWindowSavesItsSpacesOrder` (restore_browsertest.cc:1452); sm04
  `SpaceWindowTest.ATabShownDuringARunIsNoUse` (space_model_window_unittest.cc:1537); sm05
  `SpaceModelTest.NotifiesObservers` (space_model_unittest.cc:283).
- vc05 `FolderTabsTest.ASplitKeepsItsRowWhileAPaneIsAwake` (folder_tabs_browsertest.cc:944, the
  drawn row; the checks before it passed).
- TAB-8 `FolderViewTest.AFolderFreedBeforeItsNodeGivesNoFolder` (folder_view_unittest.cc:116); the
  run then aborts reading the freed folder, which is the bug coming back.

vc04 is equivalent: it removes a flag nothing reads.

Two test faults were found on the way. The split-row test woke one pane of a sleeping split, but
Stedding wakes a split whole and puts the rest of a split to sleep a turn after one pane sleeps
(R42), so the test raced under load (the failure S-640 had put down to memory pressure). It now
keeps one pane in use and puts the other to sleep alone, the state a user can reach (0112 holds
the first form, 0229 the change, since keeping a tab awake arrives there). The Space observer test
returned early on its failure and left a dead observer in the list; one expectation over the whole
list reports the same failure and ends cleanly (0064).

S-640: with memory pressure held calm, two 4-at-a-time runs of the eight files' tests and the
memory tests passed 153 of 153 each on the Mac.

## 2026-12-10 -- S-174: tests that can fail, seen red, and Chromium's suites in the browser leg

TST-25 (`docs/history/plan-2026-09-26.md`): four unit tests whose names claimed more than they
checked now check it, and two new ones cover what the audit found missing. Each failed with the
code broken on purpose and passed with it whole, on the Mac's `release` unit_tests (155 tests of
the six suites green). Folded into 0064, except the archiver's two (0071, which gives the archiver
its clock) and the command bar's (0105).

TST-24: `tooling/seen-red` takes a fix out with a diff, builds, sees each named test fail, puts
the fix back and sees it pass, on the Mac or on the PC (`--pc`), and stops if a file it broke is
not back as it was; `--any` is a mutation pass. `tooling/check-seen-red` (CI) holds a commit that
adds a test to a `Seen red:` or `Not seen red:` line. `tooling/fold-fix` folds from a folder
(`STEDDING_FOLD_FROM`), so one change to a file others are editing can be folded alone. The
first mutation pass, unit_tests on the Mac: killed 6 (three of `space_drag_target.cc`, one of
`folder_drag_target.cc`, two of `space_model.cc`); survived 9, each a gap in the unit tests (two
drag-target rests, two folder drops, two visibility rules, `MoveSpace` not saving the order, a
Ctrl-Tab run recorded as uses, a rename telling no observer); not judged 8 (the mutant did not
build, unit_tests did not link while another change was in progress, or the run was lost); 3 not
run.

Crash fixes taken out, each crash's test run with its fix reverted, on the PC (`win-release`
unless named): seen red for T23, SPC-L10, TAB-18 (its browser test), N5, TAB-5, TAB-9, TAB-12
(its browser test), TAB-7, GH-44, TAB-6, TAB-F20, TAB-F21 (its unit test), TAB-F42, TAB-F49,
SPC-4, CMD-1, and on `win-asan` SPC-1, SPC-2, SPC-3 and WIN-2 (five browser tests crashed, heap
use-after-free or a live observer, with the four fixes out together). TAB-8 on the Mac's `release`
unit_tests: `FolderViewTest.HeaderSurvivesItsNodeGoing` crashed with the fix out, and the crash
took `FolderViewTest.AFolderFreedBeforeItsNodeGivesNoFolder`'s batch, so that one did not run; both
green with the fix back. Not red: CMD-F48 (`LittleWindowTest.ShiftCmdOSplitsOrOpensATab` passes
without the split guard, which no path on M159 reaches), `TabMenuVerbsTest`'s two tests for
TAB-18, `FolderSessionB22Test` for TAB-12 and `FolderTabsTest.MovingTabsOutOfANestedFolderKeepsThem`
for TAB-F21. With every fix back, all
those tests are green on `win-release`.

Chromium's own browser tests of the window (PLT-12): `search_browsertest.cc`,
`browser_command_controller_browsertest.cc`, `app_menu_model_browsertest.cc`,
`browser_view_browsertest.cc` and `location_bar_view_browsertest.cc` link into
stedding_browser_tests on Windows (0196), and the browser leg runs them. Of their 233 tests, 19
are red on `win-release`, every one a behaviour the series changes on purpose, and tooling/dev
leaves each out by name with its reason; the rest ran in 94 s at two jobs. The Mac's, Linux's,
`win-checks`' and `win-asan`'s red cases are not measured.

TST-22: every spec in `docs/features/` has an acceptance script in `acceptance.md`; the 37 added
on 2026-12-10 have not been run.

## 2026-12-10 -- 0.7.9 beta 1's gate on Windows and the Mac

The series is 240 patches on Chromium 159.0.8154.59, with the evening's small items folded in
(S-627, S-615, S-158, S-164, the sidebar backup's lock) and the gate's findings fixed in the
patches that own them.

Evidence, Windows (`tooling/win/release-gate.sh`): on `win-release` unit_tests (2100) and
stedding_browser_tests (1535) green, two tests failing only among the others; installers for
x64 and ARM64; the installer gate updates 0.7.8 to the beta once the older copy has betas on.
`win-checks` and `win-asan` failed alone on 0.7.8's set (S-603's tests at 200%, the number
badge) and four new ones, fixed: the mini player's observer reentrancy (0231), the separator
label test's paint root (0233), the welcome's Finish race (0239) and a panel's Escape race
(0196). Acceptance TST-6 14/14, TST-7 5/5, TST-9 20/20. TST-6's steps 11 and 12 failed first
from the harness: the closing chord's key-ups were lost and the next browser read Ctrl and
Shift as held (trap 152).

Evidence, Mac (`out/release`, Apple silicon): unit_tests (2121) green once the update feed's
and Keep Awake's tests stopped assuming an Intel Mac. stedding_browser_tests (1597): seven
failed alone, each a test that the Mac's first run of it showed wrong. The edge sweep's last
row was the window's own resize edge, which AppKit keeps (0240); S-399's guard found no card
under the title bar on the Mac either, and is gone (0119); the separator label test hung in a
`RunUntil` inside another's check (trap 153, 0233); the private window's drag test dragged
above the strip, where the "Private" title is the strip's top row on the Mac, so the tab tore
off into a window whose move loop held the run (0228). All four green on both platforms after
the fix. `WindowButtonsTest.OnTheRightTheLightsSitOnTheRow` is S-605's;
`WindowButtonsTest.InFullScreenTheLightsShareTheRow` timed out entering full screen in the
sweep and once of two alone, and passed twice after. Acceptance TST-6 14/14, TST-7, TST-9
00 to 19 (14 through the menu bar and 15 alone, with a clipboard manager holding the
shortcut). The DMG is signed and notarized from a worktree; from a copy of the beta feed, copies of 0.7.8 and 0.7.0 with betas on updated to it, and one with betas off was offered nothing.

Windows on ARM (`arm.yml` in check mode, which now takes a beta on Windows alone): on GitHub's ARM runner the 0.7.8 release's ARM64 installer, with "Get beta versions" on, updated itself to the beta from a copy of its feed in 40 s and showed a page; then the ARM64 item went into the Windows feed.

## 2026-12-09 -- 0.7.9's in-flight items land in the series (patches 0233 to 0240)

Fixes folded into the patches that own the code: an agent's group made on a pin keeps the pins
under it (S-626, 0220), the Space swipe's halfway stall (S-628, 0197), the waiting move's mark
(S-601 Ag24, 0232) and the player card's controls (Mp1, 0231). New patches: a separator's label
(S-286, 0233), memory limits (S-624, 0234), Sleep Tab in the Task Manager (S-625, 0235), quiet
agents and many agent groups (S-629, 0236), splits of up to four panes (S-632, 0237), Boosts'
zap and site CSS (S-633, 0238), the welcome's layout step with pictures (S-630, 0239) and the
sidebar's edge (S-631, 0240). The series is 240 patches on Chromium 159.0.8154.59.

Evidence, Windows (`win-release`, `tooling/pc-round`): each item's unit and browser tests green.
The last rounds found and fixed: Boosts' Esc tests sent keys that content keeps from the
browser's key listeners (`content::SimulateKeyPress` marks them `skip_if_unhandled`), so the
tests now send the key as the platform's view does; on Windows the sidebar's bottom corner took
the last row of the edge's band (S-631's sweep, the first time it ran); the welcome's layout
tests built a selector `JsReplace` took apart; the horizontal strip test needed more tabs in the
PC's wide window. Not yet run: the whole suites after the folds, the Mac, Linux.

## 2026-12-07 -- 0.7.8 released on macOS, Windows and Linux

Decided on 2026-12-07 (`PLAN.md` decision 42): 0.7.8 goes out with what is built, and S-572,
S-95's Mp1 and S-601 move to 0.7.9. It carries ARM64 builds that update themselves on Windows
and Linux (S-604), the beta channel, phased rollout and pause (S-611 to S-613), Keep Awake
(S-616, issue 158, patch 0229), a pin dropped on a pin making a pinned split (S-596, issue 155,
patch 0226), separators in sync and the command bar (S-286, patch 0227), the empty essentials
row, each session's size and the extensions that are not agents (S-125, S-602, patch 0228),
the Mac's full-screen fixes (S-590, S-591, S-607, S-558) and the night's other fixes. The
series is 229 patches on Chromium 159.0.8154.59, tree e0c74600.

Evidence, by platform:

- **Linux** (WSL, `linux-release`): unit 1878 green; browser all green but
  `PinnedRunTest.TheEmptyEssentialsSayATabDropsThere`, which timed out among the others and
  passed alone. Packages for x86_64 and ARM64 (`.deb`, `.rpm`, tarball, AppImage with
  `.zsync`), the apt repository naming `amd64 arm64`, dnf's `x86_64` and new `aarch64` indexes,
  all signed; the Flatpak for both architectures, the aarch64 one installed from a bundle and
  started on GitHub's ARM runner (ADR 0041's check). On the GNOME VM: signatures good, apt updated 159.7.7.999 to
  159.7.8.999 from a copy of the repository, the window showed on GNOME, and the Flatpak updated
  to 0.7.8 and showed its window.
- **Windows** (`release-gate.sh 0.7.8 0.7.6`): the shipping suites found three faults the
  night's work had made, all fixed and folded before release: the badge's colour search never
  tried darker (0220), the command bar's every-row test met rows of the active row's state
  (0227), and the agents' place test read a tab before its first page committed (0220). On the
  final tree: unit 1908 green, the fixed tests green; the installer updated 0.7.6 to 0.7.8 by
  its own updater; acceptance TST-7 5/5, TST-9 20/20, TST-6 14/14; the ARM64 installer built
  and packed. `NumberBadgeTest.TheNumbersAreTheKeysAndLeaveWithTheWindow` failed alone, as in
  the 0.7.6 sweep. DCHECK (`win-checks`): unit green; in the browser suite only the S-603
  tests at 200% and that badge test failed alone. ASan (`win-asan`): unit 1908 green, no
  sanitizer report in either suite; in the browser suite the S-603 tests failed alone, with
  `MotionFramesTest.ASpaceSwitchAfterTheSidebarsMotionsSlides` on frame timing as S-603 notes,
  and `PageColourRowTest.TheRowsButtonsShowAHoverAndAPress` timed out once of two alone, as
  S-302 records.
- **macOS**: built, signed with the Developer ID, notarized and stapled; Gatekeeper accepts
  the DMG. The Mac was in use, so its unit and browser suites and acceptance did not run before
  release (decision 42).

## 2026-12-06 -- ARM64 updates proved on ARM machines (S-604), and 0.7.8's ready items

Patch 0224: a Windows copy takes only its own architecture's feed items (`windows-arm64` in an
ARM64 build), and its replay guard counts only those (updates Up29). The Windows gate builds
`win-arm64-release` and packs its installer. The first real runs of the ARM64 packaging made
`Stedding-0.7.8-win-arm64.exe`, the arm64 `.deb`, the aarch64 `.rpm`, the tarball and the
aarch64 AppImage, and `repo.sh` signed an apt repository for both architectures. ADR 0041's
check then ran on GitHub's ARM runners from the side release `side-arm-check-0.7.8`: on Windows 11
ARM a 0.7.8-beta.1 copy found 0.7.8 in a copy of the feed, staged it in 40 seconds and came
back as 159.7.8.999 with its tabs; on Ubuntu 24.04 ARM apt updated 159.7.8.1-1 to 159.7.8.999-1
from a copy of the repository and the window showed a page; the `.rpm` installed in Fedora,
and the AppImage and the tarball started. The ARM items are still to be published with 0.7.8.

The series' comments and messages no longer attribute decisions to a person or quote them;
three patch files took new names. The backlog's ready items were built and folded the same
night, untested until the suites below run: sync's Delete here counting reorders and the join's
backup tests (S-342, S-497), Settings and the welcome (S-161, new patch 0225 for the strings),
Windows 11's snap layouts from the sidebar's maximize button (S-374), the Mac's full-screen
title bar filled by the row and a right-to-left band (S-590, S-558), and the agents' place's
small points and stronger tests (S-600, S-602). The beta and rollout settings joined sync's
list, which `SidebarSyncSettingsTest.EverySettingIsInOneList` found missing on Linux and
Windows. 0.7.8 waits for S-572, S-95's Mp1 and S-601 (`PLAN.md` decision 39).

## 2026-12-06 -- the row beside the camera under a title bar (S-591)

With "Use the row beside the camera in full screen" on, the first ⌃⌘F on macOS 27 left the
window over the whole screen but titled: AppKit's title bar and traffic lights in the row
beside the camera and the address row 32 points below it. The browser window's class gave every
style mask the titled frame view, and a PyObjC window with the same override showed AppKit
keeping the title bar and its buttons when the style turns borderless. Patch 0120 now gives a
window that is not titled the borderless frame. With no close button, File > Close Window
(⇧⌘W) had gone grey and `performClose:` only beeped; the window now validates and closes
itself for it. `CameraRowTest` checks the missing close button, a content area over the whole
window and the menu item; its 11 tests pass on the Mac in a real full screen. A test copy showed
the row in the top line from the chord and the green button, the traffic lights back after
leaving, and ⇧⌘W closing the window. `WindowButtonsTest.OnTheRightTheLightsSitOnTheRow` still
fails on S-605's padding, as before.

## 2026-12-06 -- 0.7.7 released for Linux alone

The first release for one platform (ADR 0042, `tooling/publish-release --linux-only`): the fix
for 0.7.5 and 0.7.6 stopping at start on GTK desktops (GitHub issue 156, patch 0210), with
S-605's sidebar spacing, S-606's pinned-tab title and S-609's Space pill. The Linux suites
passed under Xvfb apart from S-216's known flakes. In containers, the packages installed and
`stedding --version` ran on twelve distributions with no desktop set and with GNOME's, XFCE's
and KDE's set, where 0.7.6 crashed under GNOME's and XFCE's. On the GNOME VM the signatures
checked, the `.deb` went from 159.7.6.999 to 159.7.7.999 through apt and showed a window, and
the Flatpak updated to 0.7.7 and showed one; that window is the site's what's-new capture. The
release, linux-apt, the dnf repository (`updates/rpm`, base v0.7.7) and flatpak.stedding.dev
serve 0.7.7. The Mac and Windows stay on 0.7.6 until 0.7.8.

## 2026-12-06 -- the Spaces with the tabs along the top (S-609)

With the tabs along the top the sidebar, and its row of Spaces, is not shown, and on 0.7.6 the
Spaces were reachable there only by their shortcuts and the menus. Three forms were rendered from
a real Windows build (the sidebar's chips before the tabs, the chips at the strip's end, the Space
on screen by glyph and name) and the third was chosen. Patch 0222 starts the horizontal tab strip
with a pill of the Space's colour: its glyph, its name and a caret; a click, Enter or a
right-click lists the window's Spaces, the one on screen checked, and New Space (spaces B53).
`StripSpacesTest` checks the pill's place before the tabs, that it follows a switch and a rename
and is gone with vertical tabs, and the list's switch and New Space. With `SpaceSwitchTest` and
the horizontal strip's tests they pass on the Mac (52) and on Linux under Xvfb (44), and on
Windows (44) before the last change: on Linux the pill's 130 DIP cut the titles of
`HorizontalStripTest.ASplitHalfIsAsWideAsATab`'s six tabs in a 1600 DIP window, and the test now
opens five. Captures of the Mac and Windows builds, light and dark, show the pill, its list, and a
switch that tints the pill with the frame.

## 2026-12-06 -- the Mac's full screen with the bookmarks bar (S-607)

In full screen with the bookmarks bar shown, the title bar's row held the row and the bar
together (S-454) and AppKit cut the top off the two rows: the toggle sat half off the screen
above the traffic lights, and the bar did not show. Patch 0120 now puts the overlay in the title
bar's row only while it is the row alone; with the bar it sits under the title bar as before
S-454, and hiding the bar puts the row back beside the lights (sidebar Y17, toolbar T61).
`WindowButtonsTest.InFullScreenTheLightsShareTheRow` failed before the fix and passes on the Mac
in a real full screen; captures of the test window in full screen and in a window show the row,
the toggle and the bar where a window has them. The same run found
`WindowButtonsTest.OnTheRightTheLightsSitOnTheRow` failing on S-605's padding, in a window.

## 2026-12-05 -- 0.7.6 released on macOS, Windows and Linux

- **The last review's findings** (patch 0220's model and view faults, S-602 for what is left)
  and four test faults the gates found: a provider test's set of pointers outlived the
  providers (dangling at exit, `win-checks`); the sidebar file tests' Save dialog held the
  settings page; the agents' place test ended while a jar's wipe still held its files, which
  Windows cannot delete; and a right-to-left full-screen test converted a rect between two
  widgets, which Chromium 159 checks. Each fix is in the patch that owns the test.
- **Windows** (the PC's own screen, 4K at 200%, no remote desktop): the shipping suites green;
  the installer over 0.7.5, pins kept; TST-7 5/5, TST-9 20/20, TST-6 14/14. The DCHECK and ASan
  builds found no dangling pointer and no AddressSanitizer report. Nine browser tests fail
  there at 200% alone, on the shipping build too, and pass at 100% and 150%: this was the
  first Windows run at that scale. The installed 0.7.6 at 200% does what they check, with the
  real pointer and posted clicks: a pinned extension shows and goes at once, the window's
  buttons come from the corner's strip, and the hidden row comes in from the top edge (S-603).
- **Mac:** unit and browser suites green; the signed, notarized image passed `verify-build`
  and `syspolicy_check`; `run-mac.sh all` on a test copy of the release image under a Latin
  layout, every part exit 0 and all 87 captures read as each step means.
- **Linux:** unit 1851 and the browser suite green but for two known flakes under Xvfb. The
  packages were signed again from a live session: a detached WSL job loses Windows interop, so
  the signing key's passphrase (DPAPI) could not be read and nothing was signed. On the VM:
  every signature good, the `.deb` from the signed local repository opens a page, the Flatpak
  updates and opens a page, and after the release an apt upgrade from 0.7.5 through GitHub
  reached 0.7.6. On that VM every format waits for ever on the keyring when it is used: an
  automatic login leaves no login keyring, so GNOME asks to make one; with
  `--password-store=basic` the pages load.
- **Published:** v0.7.6 with the DMG, the installer, the `.deb`, `.rpm`, tarball and AppImage
  with their signatures, and `stedding.flatpakref`; the `linux-apt` repository, `updates/rpm`,
  flatpak.stedding.dev, both feeds, the Homebrew cask and the site. The ARM test builds
  (`side-win-arm64-0.7.6.1`, `side-linux-arm64-0.7.6.1`) follow when their builds finish.

## 2026-12-04, afternoon -- every branch merged for 0.7.6; the Flatpak; the site's downloads

- **Every pending branch merged, with nothing left over:** `agent-groups` (S-598, patch 0216) and
  `s577-tr10` (Tr10 and Tr17, now patches 0217 and 0218), so 0.7.6's tree is `36995a65`, the three
  patches applied cleanly in order on the PC, in WSL and on the Mac. An October docs branch's rows
  were folded in as they stand now (S-328 and S-331 open; S-329 and S-330 closed by what shipped).
  Superseded branches (`pr49-s324`, `s272-wip`, `chromium-158`, `m157`) and merged ones were deleted
  with their worktrees, and the Chromium checkouts' scratch branches with them (141 on the PC).
- **The Windows gate** was stopped in its DCHECK build and started again on the new tree
  (`--tree 36995a65`); the Linux build, suites and packages run again; the Mac's paused build
  takes the new files.
- **The Flatpak (S-597, ADR 0040's amendment):** `tooling/linux/flatpak.sh` builds
  `dev.stedding.Stedding` from the tarball on Flathub's Platform and Chromium BaseApp 25.08 with
  zypak built in (the BaseApp no longer carries it; its cobalt starts the app), signed with the
  packages' key into an OSTree repository for the R2 bucket `stedding-flatpak` at
  flatpak.stedding.dev. On the VM it installed through its `.flatpakref`, updated from an
  earlier build, ran with its renderers under seccomp and loaded a page. Flathub's Sdk static
  delta answered 503 for over an hour; `--no-static-deltas` fetched it.
- **stedding.dev:** the download section offers every build of the current release (the
  tarball, the AppImage and, once its `.flatpakref` is on the release, the Flatpak) and the ARM
  test builds in a "Test builds" card (ADR 0031's amendment); live with the Windows ARM64 zip.
- **Linux ARM64:** `tooling/args/linux-arm64-release.gn` and `package.sh --arm64` made a test
  tarball from the 0.7.6 tree (every binary ARM64, not run on an ARM computer), to publish after
  0.7.6 as `side-linux-arm64-0.7.6.1`.

## 2026-12-04, afternoon -- a tab group is in one Space (patch 0216)

- **Cause (S-598):** an agent extension opens each tab of its task in the background of the Space
  on screen and adds it to its group by id, so the group spread over every Space it worked in; no
  group could be moved. Patch 0216: a tab joining a group of another Space joins that Space
  (spaces B51), and a group moves whole from its header's Move to Space (menus M15) or by its
  header dropped on a chip (B52, B12).
- **Evidence:** a Linux release build in WSL on the M159 series plus that patch: unit tests for the
  spaces and folders filters with `GroupSpacesTest.*`, 369 passed; the twelve group, drop and Space
  browser tests, run one at a time, passed. Not yet built on the Mac or Windows, and not tried with
  the agent extension itself.
- **S-599 (Bitwarden):** reproduced on the VM with 0.7.6's `.deb`, Bitwarden 2026.11.0 unpacked
  with a locked test account: a stand-in agent focuses a login field in its background tab, the
  tab is discarded (new tab id), Bitwarden's `chrome.tabs.get` of the old id throws, and its
  suggestion stream stays ended through later updates. Closing the tab instead
  leaves it working. Decided the same day: Stedding's fix and a pull request to Bitwarden, both for
  0.7.6 (BACKLOG S-599 has the plan).

## 2026-12-04, morning -- Chromium 159 on main; 0.7.6's Linux packages; the Windows gate

- **Main on Chromium 159:** `m159-port` merged into main (`ab433f0`), checks and series runs green;
  the same 215 patches on the PC and in WSL (tree `355fc8ce`).
- **Linux 0.7.6 (WSL, `VERSION` set to 0.7.6 there only):** unit 1,797 green; browser 1,310 (320
  serial) with one failure, `PeekOverPageTest.TheCommandBarClosesThePeekAndShows`, which passed
  alone twice (the PC's DCHECK build ran beside the sweep). Packaged by `tooling/linux/package.sh`
  (`.deb` and `.rpm` 159.7.6.999, the tarball, the AppImage with its `.zsync`) and `repo.sh` (the
  signed apt repository, the dnf metadata, the tarball's and the AppImage's signatures).
- **On the VM (Ubuntu 24.04, GNOME):** the three signatures and the checksums verify against the
  installed key. The released 0.7.5 (158.7.5.999) upgraded to 159.7.6.999 through the signed
  repository as a `file:` source, leaving the package's GitHub source as it was. The ten states and
  twelve button captures look as in 0.7.5, the row kept when the sidebar is in the rail (toolbar
  T22). The tarball stopped at start with Chromium's setuid message; with `chrome-sandbox` setuid
  root it ran its renderers under seccomp and loaded a page. The AppImage showed its dialog, printed
  the message and exited 1, leaving nothing mounted.
- **stedding.dev:** the after-update page's 0.7.6 entry, with three captures from the VM's build
  (six essentials on a row, a separator between a folder's rows, the double-click switch in Settings
  › Stedding › Tabs), shown once the release exists.
- **Windows:** the release gate (`tooling/win/release-gate.sh 0.7.6 0.7.5`) on the same tree,
  started 07:43. win-release took the new version in 5 minutes (281 steps); the DCHECK and ASan
  builds (whole rebuilds for 159), the suites, the installer, the update from 0.7.5 and acceptance
  follow.
- **Docs:** no button is called "Export sidebar…"; the FAQ and shortcuts Z27 now name Export Space…
  and Export all Spaces…. The M159 port's Linux browser count was the two legs added (1,623); the
  suite was 1,304, 319 serial.

## 2026-12-04, night -- Chromium 159 on Windows; Translate's settings for 0.7.7

On the PC and in WSL, the Mac not used for this round:

- **Windows on Chromium 159 (S-595):** the PC's checkout took the 215 patches on 159.0.8154.59;
  win-release built chrome, mini_installer and the test binaries in one pass with no error (202
  minutes). Sweep: unit 1,827, components 60 and content 1 green (the last two rebuilt for 159 after
  a first sweep ran 158's); browser 1,356 with two failures.
  `ScreenshotCaptureTest.EachToastRevealsItsOwnFile` passes alone.
  `NumberBadgeTest.TheNumbersAreTheKeysAndLeaveWithTheWindow` timed out through the runner three
  times right after the sweep, then passed twice run directly and once through the runner; it sends
  no input, so the machine's state then is the likely cause. The Remote Desktop session was
  disconnected all night; the drag tests passed anyway.
- **Translate's settings, Tr10 (S-577), for 0.7.7:** patch 0216, branch `s577-tr10`. Where the
  on-device translator runs, Settings › Languages shows Translate's rows again, worded for
  translation on this computer, with "Downloaded for translation": each language, its pack's size
  and Remove, which unregisters the pack. The engine is deleted at the next start after its last
  language goes, before anything loads it. Two layouts, rendered on Linux in light and dark, await a
  choice. The two new browser tests and the engine's unit test are green on Linux, the translate
  suites run alone.

## 2026-12-03, evening and night -- 0.7.6's features on Chromium 159; the ARM64 test zip

On the PC and in WSL, the Mac not used for this round:

- **S-592, S-593 and S-286 (issues 151, 154, 149):** three new patches at the end of the M159 series
  (`m159-port`): a Save dialog for the sidebar's exports, a double-click that sends an essential
  back to its pinned page (on by default, with a switch), and separators between a folder's rows.
  Each test was red on the old code and green on Linux; each change was seen on the VM's GNOME with
  a 159 `.deb`. The VM first showed a line in the light accent under the next row right after Add
  Separator Above on a folder's row: under Xvfb the row after the folder was cut by the band's
  height, set in a layout pass after the list had measured the folder. The row now sets its folder's
  margins as its separator changes; the line is gone.
- **S-594 (issues 150 and 130):** keyboard shortcuts travel. Sync carries one set per kind of
  keyboard (`stedding.shortcuts.user.mac` and `.other`), so a Mac and a PC keep their own chords;
  the export file carries the set, and Import sidebar… fills only commands still at their defaults.
  Planned for 0.7.7, built on the 0.7.6 branch, so it ships with 0.7.6 (ADR 0037's amendment;
  shortcuts Z27, sidebar-file Sf71 and Sf72).
- **Issue 155** (a pinned tab dropped on another makes no split) is the split spec's own refusal;
  changing it is a feature, waiting on a decision (a row on the branch's backlog).
- **The ARM64 test build (S-404)** is the side release `side-win-arm64-0.7.5.1`: 0.7.5's tree as
  `win-arm64-release` (chrome in 443 minutes, partly shared with WSL's builds), the installer
  archive repacked by `tooling/win/package-side-zip.ps1` (184 MB). All 12 programs and libraries are
  ARM64; the zip downloaded from the release matches its checksum. Nobody has run it on an ARM
  computer yet; issue 69 asks. `tooling/publish-side` failed after publishing, on its exit trap's
  local variable; fixed.
- **Windows' move to Chromium 159** started once the zip was packed: the PC's checkout is syncing to
  159.0.8154.59, to take the series and build every target with each error listed.

## 2026-12-03, afternoon -- Chromium 159 builds on Linux; the Linux tarball; tooling for the ARM64 test build

On the PC, the Mac not used for this round:

- **Chromium 159 on Linux (S-595).** The 211 patches were picked onto 159.0.8154.59 in WSL,
  conflicts resolved by hand, then built with every error listed in one pass, each fixed in its
  owning patch: 60 failed steps in the first build, 12 in the second, 1 in the third, none in the
  fourth. M159 moved the tab menu to tab handles; gated confirm infobars behind an allowlist (naming
  Stedding's four bars and one test); moved page actions, tab dialogs and the hover-card update
  type; renamed the flyout durations and the layout manager's snap; added a context-menu switch and
  a toast id range, which Stedding's ids now follow; and writes the clipboard managers' marker
  itself. Under Xvfb the unit suite (1,793) failed two tests and the browser suite (1,304, 319
  serial) one, all Stedding's code or tests meeting M159 (the commit names them), fixed in their
  patches and seen passing. The series is on `m159-port`; main stays on M158 until Windows and the
  Mac are ported too.
- **The Linux tarball (S-586, ADR 0040).** `tooling/linux/package.sh` repacks the `.deb`'s
  `/opt/stedding`, `repo.sh` signs it, `publish.sh` checks the signature and uploads it. On the VM
  (Ubuntu 24.04) it stopped at start until `chrome-sandbox` was setuid root, then ran its renderers
  under seccomp and loaded a page. It ships with 0.7.6.
- **The ARM64 test build (S-404).** The Windows SDK's debuggers were installed with the owner's
  approval (Chromium copies `dbghelp.dll` for the target processor); `win-arm64-release` is
  building. `tooling/win/package-side-zip.ps1` makes the zip. On the x64 build the unpacked copy's
  sandboxed network service could not read its folder (an installer grants that), so it crashed and
  ran unsandboxed; the zip's `setup.cmd` makes the installer's grant, after which the copy ran as
  the installed one does.
- **Tooling.** `tooling/fold-fix` rewrites only the trees along the fixed paths (36 s for 126
  commits, where reading Chromium's whole tree into an index took 10 to 20 minutes), checks that
  each rewritten commit differs in the fixed files alone, and places a change whose neighbouring
  lines moved by exact match. Windows' build no longer puts other versions' assembly manifests into
  the installer (0.7.5's carried 62).

## 2026-12-03 -- 0.7.5's Mac suites, a swipe test's clock, the tour again and S-589 closed

After midnight, with the Mac idle, 0.7.5's own builds ran their whole suites:

- **The release build** (kept aside from 0.7.5's image) passed everything: unit 1,778, components
  71, content 1, browser 1,411 and 285 serial.
- **The DCHECK build** failed three browser tests, each run again alone twice:
  - `AddressBandTest.TheAddressIsOnThePagesMiddleAtEveryWidth` failed alone: that binary predated
    0.7.5's last fold, which narrows the window on the Mac until the field is under its cap. Rebuilt
    from the tip, it passed twice.
  - `MotionFramesTest.ASpaceSwitchAfterTheSidebarsMotionsSlides` stood still 325 ms with 1 frame of
    4 in the serial leg and passed alone: S-372.
  - `SpaceSwitchTest.ASwipeDrawsTheSpaceBesideWhereItWasLeft` failed alone every time: its 50 DIP
    swipe switched the Space instead of springing back. The tests stamped each swipe event with its
    send time, and with DCHECKs drawing the long Space beside took 20 to 80 ms, so the two moves
    read as a flick (`SpaceSwipeIsFlick`: 0.5 DIP/ms over at least 20 ms). A trackpad's events carry
    the times the fingers moved, which drawing cannot stretch, so the product is right. The
    space-switch tests' swipe events now carry times a tenth of a second apart (patch 0202). On the
    tip's DCHECK build that test passed 3 of 3 alone; the nine swipe tests passed twice there and
    twice on the release build.
- Not checked: the whole DCHECK suite on the tip; 0.7.6 owes it.

Later that night the site's tour was recorded again on the tip build (its day and hide takes), and
S-589 closed:

- **S-589 is a recording artifact of macOS 27.** In the hide take the lights still sat over the
  page. A probe in `UpdateWindowLights` logged them hidden the moment the sidebar finished closing,
  and AppKit reported the three buttons hidden; window-id stills from those moments of the same take
  show the page under them, while the ScreenCaptureKit recording drew the lights there. Making the
  buttons transparent too changed nothing in the recording. The tour's hide shot has its corner put
  back from a window-id still.
- **The tour** (`stedding-tour-2026-12-03`): the Spaces shot with one quick, continuous swipe, the
  hide shot from the new take, the same length and music. Live on stedding.dev, its files matching
  the site's commit, every earlier name answering 301 to it. The README's animation is made again
  from it.
- The swipe tests' event clock (`NextSwipeEventTime`, patch 0202) serves only the Mac's swipe tests,
  and on Windows and Linux an unused function fails the build (`-Wunused-function`), which stopped
  the first Windows round on the new series. It now sits inside the Mac's guard; on Windows
  (win-release) `SpaceSwitchTest.*` builds and passes, 26 in parallel and 6 alone.

## 2026-12-02 -- 0.7.5's acceptance on the Mac; S-587 and S-588 on the Mac and Linux; S-589 not reproduced

In the evening, on a quiet Mac with no other Stedding running:

- **0.7.5's acceptance on the Mac** (`run-mac.sh all`, a test copy from the released image, under a
  Latin layout): TST-7 and TST-9 passed. TST-6's first run exited 0, but its setup's first capture
  showed the window inactive, so the folder its steps need was never made; alone, it passed. All 87
  captures differ from 0.7.2's only where 0.7.5 meant them to (the address over the page's middle,
  the Archived icon right above History).
- **S-587 and S-588 on the Mac** (release build of the tip): unit 1,779; the rail, player, settings,
  window-button and compact-row suites (82); the two new tests three times each; the playing card's
  menu looked at. **On Linux** (WSL): unit 1,737, the whole browser suite (1,623), the two new tests
  three times each. A first Linux run overlapped an earlier run of the same job, and its failures
  were that overlap: alone, the suite passed, and each test that had failed passed three times alone
  except `WelcomeFocusW2B05Test.AKeyboardRingSurvivesARedrawInAnotherWindow` (2 of 3).
- **S-589**, the traffic lights over the page in the tour's hide shot: the raw 0.7.2 take shows them
  there for about three seconds after the sidebar closes. Nothing reproduces it on 0.7.2's released
  image, 0.7.5's or the tip: not the T64 test, not a new one that reads AppKit's own buttons under a
  still pointer with a row and with an Essential active (patch 0120), not a real window of each
  build closed from its menu item with the pointer parked on the page. Left: the driven hide take;
  it and the Spaces shot's retake wait for the build Mac's firewall prompts to be answered.
- 0.7.5's own release build is kept aside for its full Mac suites after midnight. Not checked: the
  tour's retakes.

## 2026-12-02 -- the site: Linux everywhere, a changelog, the tour with music

stedding.dev, revised through the day after reviews of the live site:

- **The look.** Slate, lit from the top, with hills drawn inline at the hero's foot (the site's
  Content-Security-Policy blocks `data:` images, so the first hills never drew; a test now fails a
  stylesheet with one). The dark hero takes dusk, picked from rendered options. Linux is
  named wherever the platforms are, its download carries a larger New tag inside the button, and the
  share image and web manifest follow.
- **A changelog.** `/changelog/` lists every release newest first, each with the after-update page's
  pictures, a date and a link to its notes, plus an index by line and an ItemList in its structured
  data. The home page's "What's new" pill opens the current release there; every page's footer links
  it.
- **The tour.** The end card names Linux. The Spaces shot is cut around its stalled swipe until
  retaken (S-589). A quiet music track, no speech, picked from five. Every player is built
  muted and without autoplay, and no script turns the sound on, so sound starts only from the
  player's controls (a rule of the site: nothing starts sound in a visitor's browser). The captions
  say it has music and plays muted. The site's tests fail a build with a video that is not muted, a
  script that unmutes one, or a tour file without its sound track. The README's animation comes from
  the same cut.
- Checked: the site's checks and the Cloudflare Pages build green on each push, the live files'
  checksums equal to the commit's, every earlier tour name answering 301 to the current one, the
  changelog live with 23 dated releases. Not checked: the tour's music on a phone's speaker.

## 2026-12-02 -- 0.7.5's Mac image

In a 15-minute window on the Mac (06:30-06:45), from the release's series: S-582's three
tests three times each, the Sparkle update from the installed 0.7.4, signing and notarizing in a
worktree; then the image added to `v0.7.5`, the appcast and the Homebrew cask.

- Checked: `SidebarRailTest.TheArchivedIconSitsRightAboveHistory` and
  `AddressBandTest.AnEmptyFieldShowsItsWholePlaceholder` 3 of 3.
  `AddressBandTest.TheAddressIsOnThePagesMiddleAtEveryWidth` failed 3 of 3 on its premise (the field
  kept its 800 DIP cap in a 1340 DIP window, which only Windows' caption buttons narrow); the test
  now narrows the window until the field is under its cap (patch 0160) and passed 3 of 3, with
  `AddressBandTest.*` and `SidebarRailTest.*` (34). The n-1: both legs (the released 0.7.4, and this
  build lowered) offered, downloaded, verified and relaunched into 100705.999 with their windows.
  Signing: `verify-build`'s checks passed, `syspolicy_check` ready for distribution. The image
  downloaded from the release matched its checksum `2442809d...`; Gatekeeper accepted the app as
  notarized, the ticket stapled. The feed on GitHub equals the repository's and its signature
  verifies; the cask names 0.7.5 and the checksum; the site links the image.
- Not checked: the Mac's full release and DCHECK suites (after midnight); acceptance on the Mac (any
  other running Stedding has to be quit first).

## 2026-12-02 -- 0.7.5 released for Windows and Linux, Linux's first

`v0.7.5` (`PLAN.md` decision 34), from the series of main `f039c6a` (stedding-work `d0847ed5d9`):
Linux's first release, translation's Tr11 and Tr13-Tr15, issue 153, S-582's three fixes. The Mac's
image follows once its checks have run on the Mac, when the Mac is free.

- Windows: the release gate (`tooling/win/release-gate.sh 0.7.5 0.7.4`) on the series before the
  translate bubble's last fix. win-release: unit 1,766, browser 1,650 (`SiteControlsInstallTest`
  failing only among the others, now run alone), the installer's cycle, the update from the
  installed 0.7.4 with both windows' pins, acceptance 39 of 39 with real input. win-checks the same,
  no DCHECK, no dangling pointer. win-asan: unit 1,766, browser four failing only among the others,
  no ASan report. Then on the final series: the translate suites and the bubble's tests, the
  installer packaged again (`124c101f...`, its version resource checked), the update from 0.7.4 and
  the cycle again. Published with `tooling/publish-release` from the PC; the installer downloaded
  from the release is the one tested; the feed offers it (`af52ab7`).
- Linux: built in WSL (unit 1,736; browser 1,622, `FolderTabsTest.TheMinusShowsOnlyOverItsHeader`
  flaky under Xvfb's pointer), packaged, the repositories signed (`repo.sh`). On the GNOME VM: the
  upgrade from 158.7.4.999 through the signed repository, ten states and twelve button captures
  reviewed, the translate bubble on a real Swahili page. Published with `tooling/linux/publish.sh`
  from the Mac (the PC's gpg failed its InRelease check); the dnf repository on main (`c038cba`).
  Then, as a user gets it: the VM's 0.7.4 upgraded through GitHub's `linux-apt` to 158.7.5.999.
- Found on the VM and fixed before release: the translate bubble's error title ran under its close
  button (patch 0207). Found and recorded: S-585, the window's buttons with the address in the
  sidebar never show on GNOME (the 0.7.4-series package too), a known limit in the notes.
- stedding.dev: the Linux downloads (shown once a release carries the packages), the after-update
  page with two GNOME captures, its text naming Linux.

## 2026-12-02 -- Translation's rows that need no pick, and a peek that hid the command bar

For 0.7.5 (`PLAN.md` decision 34). Patch 0207 (S-577):

- Tr11: Translate offers only the on-device translator's languages, the 39 of
  `on_device_translation::kSupportedLanguageCodes`, also from a list Google's server would send a
  build with a key. A Swahili page shows no icon, and the page menu's Translate says at once, in the
  bubble, "Swahili cannot be translated on this computer", running nothing in the page. On the
  installed `.deb` under GNOME that sentence ran under the bubble's close button and its focus ring;
  the error title now wraps and keeps a label's distance from it
  (`OnDeviceTranslateTest.ALanguageNotOnTheComputerIsNotOffered` checks the gap: red on the old
  layout under Xvfb, green three times; the bubble captured on the VM).
- Tr13: offline, a page is still offered and translated (Chromium's offline check had turned
  Translate off). Tr14: a private window translates, and its Always and Never choices are not saved
  to the profile (they stay in its in-memory prefs, as in Chromium).
- Tr15: Stedding detected no language at all. Chromium's TFLite model comes from the optimization
  guide only with a Google API key (`PredictionModelDownloadManager::ShouldFetchModels`), so it
  never arrived, and a page's language was only what the page declared: a page without `lang` was
  never offered. Detection is CLD3 now, built in, nothing downloaded; the web's LanguageDetector
  reports unavailable instead of waiting for that download (`PRIVACY.md`).
- Tests: `OnDeviceTranslateTest.ALanguageNotOnTheComputerIsNotOffered`,
  `.ADownloadedLanguageWorksOffline`, `.APrivateWindowSavesNoChoice`,
  `.APagesLanguageIsDetectedOnTheComputer`,
  `TranslateLanguageListTest.SteddingOnlyOnDeviceLanguagesAreOffered`,
  `TranslateManagerTest.SteddingOfflineStillTranslatesOnTheComputer`,
  `TranslateUtilTest.SteddingDetectsWithTheBuiltInModel`; three times each on Windows' win-release,
  with the translate, language, detection, peek, command-bar and little-window suites around them
  (148 browser tests, the `Translate*` components and unit tests). Sixteen of Chromium's tests that
  use languages the translator lacks (Zulu, Tagalog, Afrikaans, Ilocano) get Chromium's whole list
  (`TranslateLanguageList::ScopedAllLanguagesForTesting`, or Chromium's own script).

GitHub issue 153 (S-583), patches 0119 and 0204: with a peek over the page, Cmd-T and the New Tab
row did nothing; the command bar opened unseen under the peek's widget. It now closes the peek
first, as a click beside the card does. `PeekOverPageTest.TheCommandBarClosesThePeekAndShows` failed
on the old code 2 of 2 and passed 3 of 3 with the fix.

Found on the way: S-584, translate tests whose translation sometimes never ended (also on the series
without these changes). Not a hang: a probe in the page's script showed no request to translate for
30 s; the test's window was behind another, so its page's timers ran seldom. The tests' pages now
come to the front first: 32 of 32 runs passed. `tooling/pc-round` had left the files a fold changed
at their old content when it moved the PC's series (it now takes them from the new commit), and no
longer sends macOS's `._` files to the PC. `tooling/win/package-installer.ps1` had packaged an
installer built at 0.7.4 under 0.7.5's name (it now refuses an installer whose own version is not
VERSION's). Three of Chromium's context-menu unit tests fail on the series as it was, outside the
project's filters (the page and subframe menu's order, Lens's video search icon).

## 2026-12-01 -- Three visual defects every platform shared (S-582)

The Linux build's visual review found them; the code showed the Mac and Windows have them too.

- Sidebar Y44, patch 0104: in the rail the archive line stood upright but kept the Archived row's
  flex, so it took the height offered (trap 43): with one tab the Archived icon stood 319 DIP above
  History; with a long list the row shrank to nothing. In the rail the row now has no flex, and the
  icon sits right above History's.
- Toolbar T18, patch 0037: an empty field not being edited measured its box by its text alone, 5
  DIP, so the placeholder showed a sliver of its first letter (the welcome flow). It is now measured
  by the placeholder, 182 DIP on Windows.
- Toolbar T48, patch 0120, by decision: a centred field gathered the address on its own
  middle less its page actions, 37 to 50 DIP left of the page's middle, and 105 in a row too tight
  for the cap. It now gathers on the page's middle, as full width does, as far as the field allows;
  `LocationBarView` lays the cluster out again when the toolbar moves a field without resizing it.
  In a 1200 DIP window Windows' caption buttons leave the field too narrow, and the address stops at
  the page actions, 32 DIP short.
- Tests, in patches 0104 and 0160: `SidebarRailTest.TheArchivedIconSitsRightAboveHistory`,
  `AddressBandTest.AnEmptyFieldShowsItsWholePlaceholder`,
  `AddressBandTest.TheAddressIsOnThePagesMiddleAtEveryWidth`. All three failed on the old code on
  Windows, with the figures above, and passed 3 of 3 on Windows and Linux; the suites around them
  passed (55 tests on Windows, 149 on Linux under Xvfb). Real windows, captured with no input:
  Windows' win-release (the rail with 1 and 31 tabs, the welcome flow, Wide at 1400 and 1340 DIP)
  and the `.deb` on the GNOME VM (the rail with 3 and 30 tabs, the welcome flow); in each the
  address's cluster sits within 3 DIP of the page's middle.
- The Mac built the series (release, `chrome` and `stedding_browser_tests`); its browser tests and a
  look at its rail wait for the Mac to be free.
- Patch 0210 failed Windows' and the Mac's builds: `leading_buttons_reach_`, read only on Linux, was
  declared for every platform (`-Wunused-private-field`). It is guarded now, and `docs/PLATFORMS.md`
  says to build Windows' touched files before pushing a Linux patch.

## 2026-12-01 -- Linux's gaps closed, a review, and its window's buttons on GNOME

The aim: three equal versions, tested and reviewed, updates and sync working.

- Closed in patch 0210 (`docs/features/linux.md` X6, X10–X14): the window's buttons at the corner
  and on the sidebar's top line with the address in the sidebar or the row hidden, as on Windows
  (sidebar Y48, Y54, toolbar T64); Move to Trash into the freedesktop.org Trash; the DRM notice's
  "Open in Chrome" or "Open in Firefox"; links from other apps through the desktop entry; the
  mouse's side buttons and the wheel over the sidebar; the clipboard hint that keeps a private
  window's copies out of clipboard managers. X7 got its test.
- A code review of the Linux work found ten things, all acted on: the apt repository's upload order
  (an installed copy could find it half gone) and a check of its signatures before upload; a Trash
  folder another user made, or a link, now refused; machine-wide policies read from
  `/etc/stedding/policies`, not Chromium's; a change that reached Windows' code guarded to Linux;
  the private copy's hint on the middle click's selection too; the window's buttons following the
  desktop's button layout (GNOME's own has Close alone); the DRM notice's look-up made once,
  Flatpak's browsers found; the key backup without its passphrase; an unsigned `.rpm` refused. The
  null check in `NativeWidgetAura::Show` stays on every platform: it only ends a call whose delegate
  is gone.
- A visual review on the VM's GNOME found the window's glyphs in the frame's colour, not the row's
  (white on a private window's light row): the colour check asked whether the buttons overlapped the
  row's container, which on Linux ends short of them. Captures under three button layouts
  (`tooling/linux/vm-buttons.sh`) then found buttons at the leading edge over the page's corner, now
  replaced by Stedding's stand-ins; the row hiding beside the rail with them over it, now kept as on
  Windows (T22), its contents past them; and a layout changed while the browser ran leaving the row
  where it was. Two more defects, and a question on where the address centres, are shared with the
  Mac and Windows, so Linux was left as they are: S-582.
- Checked on the last build: unit 1,736, all passing; browser 1,608 under Xvfb, two failing only
  among the others (waiting on a window's focus) and a third in a second pass of the serial tests,
  all three passing alone. On the VM: the package installed, ten states and twelve button captures
  reviewed.
- Not done: a Linux release; sync between two live computers; the site's Linux downloads.

## 2026-12-01 -- Three platforms: Linux's patch, packages, repositories and test VM

Decided: every release is Windows, macOS and Linux from now on (`PLAN.md` decision 33, ADR 0039),
with a plan of what builds where (`docs/PLATFORMS.md`).

- Patch 0210, Linux's own (`docs/features/linux.md` X1–X9): Windows' key map on Linux (Alt+1–9 for
  the Spaces, the Ctrl+Alt chords, no tab group chords); the window's buttons centred on the address
  row; `~/.config/stedding` and its own desktop entry, icon and keyring secret; the packages'
  identity and repositories; Arc's tests kept to the Mac and Windows; "Linux PC" in a synced
  sidebar; neither Chrome's nor the distribution's extensions folder read; and a peek closed as it
  shows no longer crashing `NativeWidgetAura::Show` (Linux's child widget outlived its Widget).
  Shared code changed only by widening guards or by Linux-only lines.
- Checked on Linux: unit 1,733, all passing once the paths test learned Stedding's folder; browser
  tests failing among the others fell from 60 to 27 (S-216 lists them; not yet told apart from
  Xvfb). Not built or run on the Mac or Windows this round: their preprocessed code is unchanged
  except `native_widget_aura.cc`'s added null check.
- Packages: `stedding-stable` `.deb` and `.rpm` (136 MB, xz), version `158.7.4.999-1` from
  `chrome/VERSION` as on Windows. Repositories signed with a new OpenPGP key (fingerprint
  `9172 30E3 … 3183 4BCF`), kept on the PC in WSL with a DPAPI-protected passphrase, backed up on
  the Mac with the passphrase in its Keychain; the backup was restored and signed with. On the VM
  the `.deb` installed from the signed apt repository and launched.
- The VM: Hyper-V turned on (one reboot of the PC), Ubuntu 24.04 GNOME from a checked cloud image
  and a cloud-init seed (`tooling/linux/vm-image.sh`, `tooling/win/linux-vm.ps1`). The first try
  failed on Ubuntu's snap-only Firefox package; the seed now pins it out and adds the kernel's extra
  modules for a 1920×1080 screen.
- Tooling: `tooling/linux/` (`package.sh`, `repo.sh`, `publish.sh`, `signing-key.sh`, the VM image),
  Linux job counts from WSL's memory, the Linux icons in `apply-branding`, a Linux filter table in
  `tooling/dev`.
- Not done: a Linux release, an upgrade through the repository, Wayland, the 27 browser tests on the
  VM, the site's Linux downloads, the gaps in S-216.

## 2026-12-01 -- A trial Linux build in WSL2 on the PC (S-216)

Decided the same day: the Linux work starts in WSL on the Windows PC. WSL 3.0.5 and Ubuntu 24.04 on
the PC, no reboot; the checkout on the distro's own disk, shallow as on Windows; 0.7.4's series (209
patches on 158.0.8127.89) applied with the branding over it, and `tooling/update-patches` from that
checkout gives `patches/` byte for byte. The steps are `docs/HANDOFF.md`, "The Linux build".

- Built: `linux-release` (new `tooling/args/linux-release.gn`), `chrome`, `stedding_browser_tests`
  and `unit_tests`, 67,151 steps in 2 h 28 min. The series compiled on Linux unchanged, so no fix
  was folded. `chrome --version` says Stedding 158.0.8127.89.
- Launched under WSLg (X11 through XWayland) and captured by window id: the sidebar, the Space's
  header and three Space chips, two tabs and the page. The Spaces' icons are empty boxes until an
  emoji font is installed; the window has no minimise, maximise or close buttons.
- Tests under Xvfb: unit 1,727 run, 3 fail (Stedding's Ctrl+Alt map is Windows-only); browser 1,297
  run, 60 fail, grouped in S-216's row. Three are product findings: a CHECK crash when a peek closes
  as it shows, Chrome's machine-wide extensions folder read on Linux, and the missing window
  buttons. None was re-run alone (over the 30-name limit).
- Tooling: the bash scripts take Linux x86_64 (`is_linux`, `shallow_checkout_host`); `tooling/dev`
  runs Linux tests under Chromium's `testing/xvfb.py`; a Dia-only unit filter moves to a
  Mac-and-Windows table that `tooling/check-repo` reads.
- Not done: a Linux key map, the window buttons, the failures above, packages and updates, a run on
  real hardware or Wayland. Nothing was released; the Mac and Windows checkouts and builds were not
  touched.

## 2026-12-01 -- 0.7.4: translation on the computer, issues 148 and 149

`PLAN.md` decision 32: 0.7.4 now, S-572 and Mp1 to 0.7.5. Released for Windows on 2026-12-01 (GitHub
v0.7.4 from e4dd021, installer sha256 18101f86..., feed fd41717); the Mac's image joins after the
Mac's half of the gate, which waits for the Mac to be free. Series stedding-work 8b76544b91449, 209
patches: Tr9 in 0207 (a language not on the computer is downloaded at the first translation, with
its size and progress), 0208 (issue 148, a search engine's keyword and Space make its chip), 0209
(issue 149, a separator above a folder's header).

- Checked on Windows: win-release unit 1,765, browser 1,340 + 296 serial; win-checks all passed;
  win-asan unit passed, and browser passed but two tests that passed alone three times;
  `SpaceJarFullscreenB07Test.APopupFromAFullScreenPageLoadsInItsSpacesJar` and the two held-Esc peek
  tests failed or ran out of time only among the others and passed alone five times each. ASan's one
  report, a read past `MockTranslateClient`'s virtual table in
  `TranslateManagerTest.DoTranslatePagePDF`, came from an object compiled before `TranslateClient`
  gained its new methods (files copied to the PC under a running build); rebuilt, the translate
  component tests passed three times under ASan. The installed 0.7.3 found, installed and restarted
  into 0.7.4; acceptance TST-6, TST-7 and TST-9 passed on the installed copy (14, 5 and 20 steps).
- Live: the release as latest, the installer downloads, the Windows feed byte-equal to the
  repository, the site's download and after-update page with two captures; Homebrew on 0.7.3 until
  the Mac image.
- The Mac's image followed the same day, in an hour the Mac was free: signed, notarized
  and stapled (DMG sha256 3351550d...), `syspolicy_check` passed; the Sparkle update from the
  released 0.7.3, and from a lowered copy of this build, each found, installed and relaunched into
  0.7.4 with its tabs; the Mac feed 68d8e34 live and byte-equal; Homebrew's cask 0.7.4; the site
  offers both images. On the Mac release build unit 1,777 passed, and 147 browser tests
  (translation, the command bar's keys, the folder separator, every window's pins, every
  `SpaceSwitchTest` with the swipe tests, the side buttons, the drop at the edge, the peeks).
- Not run on the Mac, so the gate's first two lines are short there and no exception is recorded:
  the whole browser suite and the serial list on the release build, the DCHECK build's suites
  (built, not run), and acceptance (TST-6/7/9 needs any other running Stedding quit). Not taken:
  dark captures, the folder separator's capture.
- Tooling: `tooling/pc-round` (a PC test round from the Mac's uncommitted changes, moving the PC's
  series itself) and `tooling/fold-all` (many fixes into many patches in one pass).
