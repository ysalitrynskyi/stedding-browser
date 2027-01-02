# Project log

What was built, newest first. Nothing here is needed to do a task: `AGENTS.md` carries what is true
now, `BACKLOG.md` the order of work, `PLAN.md` the owner's decisions. Until 2026-09-30 this file was
the "State of the project" section of `AGENTS.md`. Older entries:
[1 to 14 December 2026](history/project-log-2026-12-01-14.md), and
[October and November](history/project-log-2026-10-11.md); work closed before
2026-10-15 is the table in [docs/history/archive.md](history/archive.md).

## 2027-01-01 -- 0.8.2: a Space that locks, feeds in the sidebar, and a long search for faults

The code was frozen on 2026-12-31 on patch 0339, and the gates ran again on that series.

- Windows, `win-release`: 2,490 unit tests and every browser test pass. The installer's round trip from 0.8.1 passed,
  and the scripts driven by pointer and keyboard: 39 steps of 39. The ARM64 installer ran in the
  release's own check (below).
- Windows, `win-checks` and `win-asan`: the unit tests pass, and there was no failed DCHECK, no dangling pointer and no
  memory fault. Among the browser tests 26 failed on both, alone too: that run had a screen of 1024x768, too small for
  what they measure, and at that size the same 26 failed on the release build, which had passed them on a larger one.
  On a screen of 1728x1084 they pass on all three builds, `ThinStripTest.TheNameAndTheMarksStandAlone`
  in a window of 1280 (S-855).
- One test fails on `win-asan` each time, and on `win-checks` once in five: `PeekOverPageTest.WhatWaitsForThePeekRunsOverItsTab`.
  It shows a fault of the product too small to meet in use (S-854): a page's answer to a close, come a moment before a
  press on Open as Tab has run, closes the page in its new tab. It waits for the next release.
- Linux, x64: 2,443 unit tests pass. Two browser tests failed among their neighbours and passed alone twice. A second
  build for each processor came out the same, file for file. 480 random walks,
  each with a restart, found nothing. On Ubuntu 24.04 in a virtual machine the package updated from 0.8.1 through a signed
  repository and showed a page under GNOME, under XFCE and with no desktop named; the tarball stopped with its message
  until its sandbox helper was set up, then started; the AppImage said why it cannot start there. The Flatpak
  updated from 0.8.1 and showed a page. Ten states of the window were looked at. The ARM64 packages ran
  in the release's own check (below).
- macOS: the unit tests pass on `release` and on `mac-checks`. Of the browser tests two failed among others on `release`
  and one on `mac-checks`, and passed alone twice (S-852, S-853). The image is signed, notarized and was installed in the
  virtual Mac, where the acceptance scripts passed; their 87 pictures were looked at.

Not done: the two checks on a real Mac's screen, S-807's cost to the graphics chip and S-786 with the real pointer beside
a camera housing (issue 172).

Published on 2027-01-02. The ARM64 files went out after GitHub's ARM64 computers had run them: the Windows installer and
its update, and the Linux packages, the AppImage, the tarball and the Flatpak. Then 0.8.1 was updated to 0.8.2 from the
public addresses: on macOS in the virtual Mac, on Windows, with apt on Ubuntu, with dnf in Fedora, and the Flatpak. The
public image passes Gatekeeper; both feeds, the Homebrew cask and stedding.dev name 0.8.2; the three installers and an
ARM64 package downloaded from the release have the checksums of the notes.

## 2026-12-31 -- 0.8.2 through its gates, not released

Two faults came out of the full runs and were fixed: S-828, how a feed's Last-Modified is read, and S-829, the early
shaders of patch 0317, which crashed the unit tests on the Mac as they closed. S-829's code is for the Mac alone. After it
the packages for Windows and Linux were made again, so that they come from the released series.

On the final series:

- Windows, `win-release`: 2,461 unit tests pass. One of 2,670 browser tests failed among its neighbours and passed alone
  twice. The installer's round trip from 0.8.1 passed, an update with two windows and their pins in it. The ARM64
  installer was built and has not run on ARM64 hardware.
- Linux, x64: 2,415 unit tests pass. One of 2,365 browser tests ran out of time among its neighbours and passed alone
  twice. The `.deb`, `.rpm`, tarball and AppImage were made for x64 and ARM64. A second build of the browser
  for each came out the same, file for file.
- macOS, `mac-checks` and `release`: the unit tests pass on both. Every browser test passes on `mac-checks`, 221 of them
  in a second run, because the virtual Mac's disk was full in the first. The acceptance scripts passed there on
  the release build, and their 87 pictures were looked at.

Run on the series before S-829, and not again: the browser tests on the Mac's release build, `win-checks` and
`win-asan`. On `win-asan` there was no memory fault; `CommandBarActionsTest.EveryRowRuns` needs 131 seconds there,
more than the limit, and passes with a longer one. Every failure in those runs passed alone, but for one test that
expected the wrong place for the sidebar's rows on the Mac, corrected since.

The two tests that failed among others now run one at a time. Not done: the scripts driven by pointer and keyboard on
Windows, signing on the Mac, and the two checks on a real Mac's screen (S-807, S-786).

## 2026-12-30 -- 0.8.2 in everyday use, on Linux

A release build used by hand with a real pointer and keyboard on a hidden Linux screen: the nine setup screens from
an empty profile, light and dark; seven public sites, find in page, pins, a restart, peeks, a saved password filled
in one, Tidy Tabs, Archived and History, downloads with the recent screenshots, an essential's live page, the
gradient editor, the sidebar on the right, closed to icons and hidden, a split, private and second windows, the light
look, tabs along the top.

Twelve faults, all but S-822 and S-827 fixed with a test seen to fail without the fix:

- S-817 (patch 0336): on a page with adverts, a silent one took away the card of what is playing. Chromium keeps one
  muted flag for a page, set by whichever player spoke last. It showed on one page, not at every try; a build
  that logged each player named the advert.
- S-816 (patch 0075): a pin's hover card named its site twice.
- S-818 (patch 0075): a tab just pinned had a card that did not say so. The test of S-816 found it.
- S-819 (patch 0221): a hidden sidebar slid in had its rows lower and nearer the page than the open one.
- Patch 0337, four more: in a narrow sidebar "Archived" was cut to "Ar..." (S-820); with a split on screen, dragging
  another tab's row closed the split to one page and then showed its pages in the wrong panes (S-821); a sidebar
  slid in by a drag showed another row's hover card (S-822); a quick drag back to the hidden edge slid nothing in
  (S-823). Two browser tests had failed on it since 2026-12-24 on Linux, in runs whose logs were cut to their
  last seventy lines: a run is read from its whole output. The card of S-822 was seen once and no test shows it.
- S-824 (patch 0338): a live folder's refresh scrolled the sidebar to the active tab, away from where the person had it. Its
  test found S-825: a tab made active just after many came at once could stay out of the sidebar's view.
- S-826 (patch 0323): on the player's card, Next came with the pointer and took Pause's place, so a press meant for
  Pause skipped the track.
- S-827 (branding): a split's "Choose a tab" wore Chromium's logo in the sidebar. Seen on Windows, where the same day's
  use went by the keyboard: the command bar, a split, a download, find, History, Downloads, the menu, a second window.

## 2026-12-30 -- three more for 0.8.2

Patches 0333 to 0335: a switch each for the Space's name and the line with Clear (S-814, issue 173), saved passwords
in a peek (S-696), and live folders of RSS and Atom feeds (S-793, ADR 0050). For the last, the rows of a live folder
moved out of the GitHub folder's service into a class both sources use. `MenuTextTest.NoRowIsMissingFromTheTable`
failed on Windows on two rows of the Space lock's menu that its table lacked; the menu itself was right (patch 0327).

Run on Linux and on Windows, release build: each change's own tests, the older live folder tests among them, all
pass. On Linux every new test was seen to fail with the behaviour it holds taken out. Windows did not build at first:
the settings page's file list had outgrown its command line, and goes in a file now (trap 157).

By hand on Windows, light and dark, with the keyboard: two public feeds made into folders, a post opened, an address
with no feed, one that is no address and one followed already each refused with the reason, and the sidebar without
the line with Clear. It found S-815, the Space's name missing from the line under a feed, fixed and looked at again.
The browser tests of the three, and of the live folders before them, pass on a virtual Mac too. Not run: their unit
tests on the Mac; the pointer on Windows; the peek's saved passwords by hand.

The same day the whole suite ran on `win-asan`, on the series before these three (0001 to 0332): 2,654 browser tests
and 2,450 unit tests, no memory fault. One unit test failed, the menu table's above. Two browser tests stopped because
the computer had no memory left and one failed beside them; all three pass alone. The memory log says why: two tests
that open tabs until the list is full ran at once, with 231 processes. They share four renderers now (S-783).

## 2026-12-30 -- 0.8.2 under DCHECKs, on Windows

The whole browser suite (2,654 tests) and the 1,026 unit tests ran on `win-checks`. One fault of the product: S-813,
colours of the sidebar under a browser theme, fixed in patch 0330; its test fails without the fix. No other DCHECK
and no dangling pointer. 233 browser tests had stopped at once, on a scale switch the run passed and pixel tests
refuse in such a build; without it they pass. The 19 others that failed are Chromium's own tests that `tooling/dev`
leaves out, where Stedding differs on purpose. After the fix the colour tests ran again on Linux and Windows and
pass; the rest of the suites did not run again. Not run: ASan, and the new colours on the Mac.

## 2026-12-29 -- 0.8.2's second half is in the series

Fourteen patches, 0319 to 0332: S-795 to S-809, S-812, and one small fix to a restart that was called off. Nine are
features of their own; the five of fixes stand at the end, so that none of the 318 before them changed.

Run on the same code before it was cut into patches: the whole Stedding browser suite on Linux (2,349 tests) and on
Windows (2,654), where two tests still expected the old motion and one lost its network to a full socket buffer; the
three pass since. On the virtual Mac 848 of 851 chosen tests, and the three that ran out of time pass alone.
Not run: ASan, a build with DCHECKs, the whole suite on the Mac, a day of everyday use.

Bitwarden itself was timed before and after on both systems (S-808, in the archive). Neither of S-810's two
reports is in Stedding. S-811 waits for a second sighting.

## 2026-12-28 -- 0.8.2's second half written, not yet tested

The code of S-795 to S-797, S-799 to S-808 is written and outside the series. Its C++ files were checked for syntax,
an app with most of it was built on the Mac, and no test of it has run. S-795 has two versions to choose from.
Left out: S-798 and one rule of S-797, which wait for the owner.

Bitwarden, slow at a passkey request (S-808): the first `chrome.storage.managed.get()` after a start waits for the
policies, loaded at the lowest priority. 1 to 2 seconds on an idle virtual Mac, no answer in 40 seconds on a busy
one; Chrome for Testing waits too. Timed with a small extension; Bitwarden itself with the fix is still to time.

Bitwarden's open pull requests (905, sorted by title, those on browser behaviour read) and the open reports of
twelve other extensions gave S-809, reproduced once on the virtual Mac, and S-810, not tried. Slow popups (S-776),
a passkey window in full screen (S-427) and the id of a tab that sleeps (S-599) were already mended here.

## 2026-12-28 -- A wider search for 0.8.2

No code changed. The code was read for faults in three parts, and the sidebar's collapse was filmed slowed down
(`PLAN.md` decision 68). New rows: S-795 to S-802. All but the first come from reading the code and are to be
reproduced before they are fixed. Not read: the rail and the hidden sidebar, the Space switcher, the essentials'
container and tab group views. The other browsers were compared from their release notes and requests, not run.

## 2026-12-28 -- 0.8.2 held, its faults first

No release and no more features for now (`PLAN.md` decision 67). Two reviews of the new patches found fourteen
faults, all fixed: seven in the page of an empty Space (S-788), among them what was typed in it lost as the
Space was left; the rest in Tidy Tabs' Undo, the History row, the row beside the camera and the screenshots,
where a picture whose bytes look like a template stopped the browser. None of that code had been released.

S-714: a Space of 400 tabs took half a second to show. A profile named the cause: each row shown or hidden laid
the whole list out again. The tool for it was there, made for a new window's pins (S-546), and now holds over a
switch of Space and a window's restore too; loops that looked each tab up by its place walk the list instead.
The figures are in the row.

S-628's second suspect, the wait for a page with no frame, was measured and is out.

## 2026-12-28 -- 0.8.2's list built

Everything planned for 0.8.2 is in the series; what is left before the release is in `BACKLOG.md`.

- **Faults:** the menu bar no longer comes down over the row beside the camera (S-786, issue 172); the first
  Space switch no longer waits for its shaders (S-372); Light and Dark can be chosen on Linux with the
  system's theme in use (S-790).
- **Asked for:** a clicked History row shows that it was taken (S-787, issue 177); a page of one's own for an
  empty Space (S-788, issue 175); the address at the left or the right (S-789, issue 176).
- **From Arc:** an essential's live page on its card (S-660, issue 171) and recent screenshots in the Downloads
  panel (S-791), both off by default; Tidy Tabs into Folders, by site (S-792).
- **Tests:** S-781 and S-782 mended (S-782: 20 of 20 on `mac-checks`, where 8 of 20 failed); the release gate writes down the memory in use through each leg (S-783).

S-372's cause was named from a trace of a cold start: three Metal pipelines made on first use, which
Chromium's own preparation does not cover. With the system's shader cache emptied before each run the
switch passed 4 of 4 with them made ahead (longest wait 33 to 57 ms), and failed 4 of 4 without (283 to 332).

Looking at the Mac's build found what no test had: macOS asked for the Desktop with the words of sidebar sync,
then asked again for Downloads, a folder read only to find Stedding's own captures. The text covers both uses
now, and on the Mac Stedding remembers what it saved in place of reading that folder. The screenshots also
stood under the note that nothing was downloaded. And one new test passed with its feature taken out:
Chromium's own capture follows a page for two seconds after a hover starts, which the test took for the live
picture. It waits for that to end now.

- Seen to fail without its code: every new test, on Linux or, where it is the Mac's own, on the Mac.
- The tests of what changed and their neighbours pass on `linux-release`, `win-release`, and the Mac's release
  build and `mac-checks` in a guest. On Windows some fail beside the others and pass alone:
  `MotionFramesTest.{ASpaceSwitchAfterTheSidebarsMotionsSlides,TheSlideNeverStopsWhereTheSpaceChanges}`,
  `MotionFramesTest.TheOmniboxDropdownOpensAtTheFieldAfterTheWindowChanges` and
  `SidebarPanelsTest.APanelTakesTheFocusAndLetsItGo`.
- `tooling/check-gn` found two dependencies of this round undeclared, added; eleven older ones are S-794.
- Looked at on the Mac: the address, Tidy Tabs, the screenshots, the History row, the live card, an empty
  Space's chosen page, and the rows in Settings for the last three. Not looked at by eye: Windows and Linux.
- Not tried: the real pointer on a Mac with a camera housing, the build with ASan, and the whole suites.

## 2026-12-28 -- After 0.8.1: the side panel beside the page (S-784, S-785)

With a side panel open the page was framed twice (GitHub issue 174): Chromium's box and shadow, and the 8 DIP
inset that comes with them, stood round a page that is a card already. Stedding's window no longer has them.

Looking at that fix in every layout found a worse fault, also in 0.8.1: with the sidebar on the right the panel's
place opened empty, whichever side the panel was on. The clip that keeps a panel from sliding over the sidebar
took the sidebar for one on the left, and cut the whole panel away.

`AddressBandTest.ASidePanelStandsBesideThePagesCard` covers both, and was seen red for each: for the frame on
Windows, for the empty panel on the Mac, there in the two layouts with the sidebar on the right and no other.

- The Mac's release build, in a guest: looked at with an extension's panel in light and dark, the rail, the hidden
  sidebar, a page with no gutter, the sidebar and the panel each on either side, tabs along the top, a split, right
  to left and full screen. The neighbouring browser tests pass.
- Windows, `win-release`: the neighbouring browser tests pass, 12 of them only when run alone. Eight of
  Chromium's own browser tests and three of its unit tests fail, and fail at the same lines without the two fixes.
- Linux, `linux-release` under Xvfb: the new test and its neighbours pass, 96 of 96. Not looked at on a desktop.
- Not tried: the builds with DCHECKs or ASan.

## 2026-12-28 -- 0.8.1: an AI extension leaves sleeping tabs asleep

0.8.0 was paused an hour after it came out (S-780). 0.8.1 is 0.8.0 with that mended, an extension's popup
that opens in time on a busy computer (S-776), and a tab group as one filled block by default (S-779). The
stall as a Space switches (S-372) is not in it: preparing the Mac's shaders after the start was built, and
taken out again when a cold start still waited 349 ms.

The fault was first made to happen on 0.8.0's own build: 60 sleeping tabs of the person's and 8 of the
agent's, then one script to every tab, and all 68 loaded. On 0.8.1 none of the 60 did.

The gates, on one frozen series (310 patches):

- Windows: `win-release`, `win-checks` and `win-asan`. 2,419 unit tests and 3,060 browser tests in each; what
  failed beside other tests passed alone, twice. No DCHECK, no dangling pointer. One report under ASan is a
  test's own (S-781). In the shared leg under ASan the computer's memory ran out during two tests; both pass alone.
- The Mac, in a guest: the release build and `mac-checks`, 2,620 browser tests in each. One test stops at a DCHECK
  of Chromium's on `mac-checks`, not on the release build (S-782).
- Linux: the unit tests pass, six component tests fail as they did in 0.8.0, and what the browser suite failed
  beside other tests passes alone. The check of a frame's length as a Space switches ran 117 ms against its 100 beside other work, and passed five times of five on a quiet computer.
- Both Linux builds were made twice from the same source, and every file and object is the same.
- The installers: 0.7.12 to 0.8.1, removed, installed anew; the acceptance scripts on Windows (39 of 39) and on
  the signed app on the Mac.
- Live, after it was out: 0.7.12 updated itself on the Mac and on Windows, through apt, through dnf and as a
  Flatpak. The ARM64 files ran on GitHub's ARM machines before any feed offered them.

## 2026-12-27 -- 0.8.0 paused (S-780)

An hour after 0.8.0 came out, a restart with hundreds of tabs loaded all of them: 0.8.0 wakes a sleeping
tab for a script of an AI agent's extension (S-641), and Claude's extension runs one in every tab. Read in
both codes; a test is still to be written. 0.8.0 was paused the same day (ADR 0042): out of the Mac's
feed, marked in Windows', the apt and dnf indexes made again from 0.7.12, and 0.7.12 GitHub's latest
release again, which the site and Homebrew follow. A copy already on 0.8.0 keeps it, and a Flatpak
cannot be paused. For such a copy the way out until 0.8.1 is Settings › Stedding, "Not an agent" beside
the extension.

## 2026-12-26 -- 0.8.0: what the reviews and the looks found

Six reviews of the series since 0.7.12, by area, found nothing that must be fixed and nine things
worth fixing before the freeze. The looks, with a pointer on Linux and on the Mac, found more:

- With the tabs in the address row and more of them than fit, the last ones were not drawn, the tab on
  screen among them. The tabs take more of the row for their icons, and then a row of their own (toolbar T75).
- With DevTools docked, the page and DevTools jerked for two or three frames as the sidebar began to
  close and as it had opened: DevTools says where the page lies in its new size a frame or two late. The
  page takes that place at once, and DevTools' picture is waited for as the page's is (motion O11).
- Right to left in full screen on the Mac, the traffic lights stood on a square of the window's
  colour at the end of a row in the page's colour (sidebar Y41).
- The thin strip's way back to the sidebar pointed out of the window right to left (toolbar T73).
- In high contrast the globe of a page without an icon was lost on the highlight (1.1:1 to 2.6:1),
  Archived and History did not change under the pointer, Find's box had no outline, and a menu's
  chosen row and a toolbar button under the pointer were a faint grey (sidebar Y69).
- An essential's ring was the browser's own blue whatever colour the Space had (pins H34).
- Holding the key over a peek did not number the sidebar's rows (peek P20).
- On Windows and Linux a new window took the system's accent for a tint, brown-red on Ubuntu, where a
  Space never given a colour has the plain ground (spaces B31).
- The welcome's search step did not show DuckDuckGo, the engine in use, where the chooser's list
  lacks it (welcome W2).
- Settings' Shortcuts named a keyboard's browser keys "VKA6" and the like, left AltGr out, and put a
  wrapped row's switch at the row's start (shortcuts Z16, Z26). "Tabs and the bar" stood there twice.
- With the thin strip on, the page jumped up by 10 DIP as the sidebar had closed: the row stayed whole
  until the last step. Its height goes with the sidebar's edge (toolbar T73).
- On Windows at 125, 150 and 175 percent a peek's page was laid out once more as a motion ended: the
  peek's window is its place in whole pixels, a DIP larger (motion O11).
- Pins that 0.7.12 had saved under the line (S-768) are above it again as 0.8.0 starts (pins H14).

The fixes were read once more before they were folded, and two of them were wrong. In high contrast on
the Mac and Linux the new fill of a toolbar button lay over its text, so a bookmark lost its title under
the pointer: the fill is translucent (sidebar Y69). Whether the tabs fit the address row was asked of
every Space's tabs, so three tabs beside a Space with many had a row of their own (toolbar T75). Also
found: Find's outline kept the ordinary border's colour when high contrast was turned on in a running
browser; a menu of a window in GTK's colours kept GTK's fill under the look's text; the Mac's lights
were placed for the strip as the sidebar opened (toolbar T73); and an important update that followed an
ordinary one was said as an ordinary one (updates Up3).

A look at Windows, filmed at a tenth of the speed, found the last: after Ctrl-Tab away from a peek every
key went to the hidden peek until a click, as Windows leaves a hidden window the active one (peek P20);
a page closed to the window's edges jumped by the card's gutter in the last step, and the sidebar's foot
stood on the page for the last steps to icons (motion O11); and with a contrast theme three rows lost
their icons, and the thin row the site's name, under the pointer (sidebar Y69). With DevTools beside the
page the line between them still moves once at each end (S-774).

A second look, at the build with those fixes, found two more. A click on the sidebar's empty ground with a
peek open gave the window the keyboard and left the focus with the page under the peek, which takes no
input, so every key was lost until a click in the peek; minimised and restored, the same. The peek has the
keys again a tenth of a second later, unless the focus was put somewhere else (peek P20). And the thin row's
name was still lost under a contrast theme's fill: the test had asked whether it had a layer, not which one
is on top (sidebar Y69).

The gates, all on tree `28fb884b` (309 patches on Chromium 159.0.8154.113). No fault of the product came out of
them, so the code is as it was frozen on 2026-12-26. Three tests were at fault themselves (below).

On Windows, `win-release`: 2,417 unit tests pass, and of the 3,054 browser tests one failed,
`MotionFramesTest.TheSlideNeverStopsWhereTheSpaceChanges`, with a Linux build beside it. On a quiet PC it passes five times
of five, 25.8 to 30.6 ms against a limit of 33.3. The installer took an installed 0.7.12 to 0.8.0 and kept its pins;
uninstalled and installed again it starts. `win-checks` (DCHECKs, the dangling-pointer detector): no dangling pointer.
Six unit tests, five of `FindWordsTest` and that same motion test failed beside other builds and pass on a quiet PC. Three of `ContrastTest`
stopped at a DCHECK in the test's own helper, which painted a view as the root of a canvas that is not one of pixels.
`win-asan`: AddressSanitizer reported nothing in Stedding or Chromium. Its only reports are of its own memory running out
(error 1455), in seven minutes in which the second Linux builds took what the PC had. One unit test and 32 browser tests
failed; alone all pass but `ScreenshotCaptureTest.ThePolicyTurnsCapturesOff`, whose picture did not come in time, as in the
sweeps of 0.7.11 and 0.7.12. There it passed alone; now it fails alone too. A capture gives up when the page has
drawn nothing for five seconds, and this build is slower than that: with a longer limit, in a trial build, it passes three
times of three, and it passes on `win-release` and `win-checks` as it is (S-777).

On Linux, `linux-release`: the Stedding suites pass, some browser tests on a second run alone. The programs were built
twice from nothing and compared: x86_64, 824 files and 47,814 objects; ARM64, 798 files and 47,650 objects; none differ.
The signed `.deb`, the tarball, the AppImage and the Flatpak were each taken from 0.7.12 to 0.8.0 in a GNOME VM.

On the Mac, `release`: the unit tests pass. Of the browser tests in the Mac's own VM 33 failed, 27 of them in its first
minutes, on a busy Mac; alone 31 pass. `LittleWindowPromoteTest.WithNoNormalWindowEveryCommandOpensOne` still
wanted one tab where the closed window's tabs now come back with it (little E14); corrected, it passes with the rest of
its group. `MotionFramesTest.ASpaceSwitchAfterTheSidebarsMotionsSlides` is over its limit when the Mac is busy and
passes otherwise (S-372). `mac-checks` (DCHECKs, the dangling-pointer detector): the unit tests pass, and of 2,615 browser tests two failed that pass alone, 25 times of 25 (S-778); no DCHECK and no dangling pointer. `MotionFramesTest.ASpaceSwitchAfterTheSidebarsMotionsSlides`, on the release build with the Mac left alone, passed three times of five: once a frame took 103 ms against a limit of 100, and once, on the first run after the VM's start, the switch to a sleeping Space stood still for 298 ms, the stall S-372 already named. It goes to 0.8.1.

The two corrected tests went into the series after the release (patches 0279 and 0303): they change no program, and an
installer is tied to the exact series it was built from. Checksums are in the release notes.

The ARM check failed once on Windows: it closed the browser before the installer had finished, so the update was not
taken over. It waits for the installer's last record now, and passed. After publishing, an installed 0.7.12 took 0.8.0
from the live feeds and repositories: on the Mac in its VM, on Windows with its tabs, and on Linux by apt, dnf and Flatpak.

## 2026-12-24 -- 0.7.12: Settings in a tab of a Space with its own session (S-751)

The series is 0.7.11's, 260 patches on Chromium 159.0.8154.113, with one fix folded into patch 0232;
in 0233, 0237, 0243 and 0258 only line numbers and the lines beside a change moved. Its tree is
`5d427832`. Nothing of 0.8.0's work is in it.

`chrome://settings` typed in a tab of a Space with its own session ended the browser: found by hand on
Linux, four times of four, and once of once in the published 0.7.11. The tab is made again in the
profile's jar for such a page, and `RebindTab` began the page's load before
`TabStripModel::DiscardWebContents` had given the new contents the tab's helpers. Settings asks for
autofill's as its page is made. `DiscardWebContents` now takes a callback that runs once the contents
are the tab's, and the load begins there. A tab moved to such a Space before its first page came had
the same wrong order, and stayed marked asleep with its page loaded; both are mended. Three browser
tests, in `space_jar_browsertest.cc`.

Gates, all on this tree. Everywhere one browser test fails alone for a known fault of its own,
`CommandBarActionsTest.EveryRowRuns` (S-728).

On Windows, `win-release`: 2,240 unit tests pass, and of the 2,588 browser tests only that one fails.
The installer took an installed 0.7.11 to 0.7.12 and kept its pins; uninstalled and installed again it
starts. `win-checks` (DCHECKs, the dangling-pointer detector): neither found anything. Seven unit tests
ran out of time beside another build and pass alone. Two browser tests more failed alone beside it:
`MotionFramesTest.TheSlideNeverStopsWhereTheSpaceChanges` passes three times of three on a quiet PC, and
`FindWordsTest.ArcsWordsFindTheRoutes` needs 40 seconds in that build, past its limit, and passes with more
time. `win-asan`: 2,240 unit tests pass, and
AddressSanitizer reported nothing in them or in the 2,588 browser tests. Seven of those failed: `EveryRowRuns`,
`BoostsTest.ATapsTouchesStopAtThePicker` at its own premise, alone too, as before (S-734; it passes on
`win-release`), and five of `ScreenshotCaptureTest` that ran out of time one after the other; the five pass
alone, and all 13 of `ScreenshotCaptureTest` pass twice, run two at a time as in the sweep.

On Linux, `linux-release`: the whole browser suite passes but for that one. The x86_64 programs were built
twice from nothing: 824 files and 47,802 objects compared, none differ. Of the ARM64 build the 1,966 objects
compiled that day and every program were built again: none differ. The signed `.deb`, apt's upgrade of an
installed 0.7.11 from the repository's files, the tarball, the AppImage's refusal and the Flatpak's update
were tried in a GNOME VM. GitHub's own ARM machines installed 0.7.11 on
Windows and Linux, took it to 0.7.12 by its own updater and by apt, and opened a page in it; the `.rpm` in
Fedora, the tarball, the AppImage and the Flatpak start there.

On the Mac, `release`: 2,252 unit tests pass, and in the Mac's own VM 2,594 browser tests, but for that one,
`PageColourRowTest.AColourOfTheSameLevelsPaintsTheRowAlone` (S-733) and two that time frames,
`MotionFramesTest.ASpaceSwitchAfterTheSidebarsMotionsSlides` and `TheSlideNeverStopsWhereTheSpaceChanges`
(S-372). Beside other work on that Mac both pass in two repeats of three, and the first failed in the
third; a repeat on a quiet Mac is still owed. Both pass on Windows and Linux.

The crash itself: with the change of `DiscardWebContents` taken out, the three new tests fail on Windows
and Linux, one by the crash. By hand the published 0.7.11 ended on all three systems when Settings was typed
in such a tab; 0.7.12 opens it there, Back and Forward keep the Space's session, and a pinned tab, a named
tab and a pane of a split stay what they were. The same in an agent's tab with a session of its own, on
Windows and Linux. A profile of 0.7.11 comes over whole. One thing is as in 0.7.11 and waits for the next
release: `chrome://newtab` typed over a web page in such a Space leaves the keyboard nowhere (S-751).
Found on the way, in 0.7.11 too: a window that opens behind another on Windows shows no page when it comes
to the front (S-758). Checksums are in the release notes.

Out on 2026-12-24 on every platform. The Mac's, Windows' and Linux's files went into one draft at the same
time, so the release held all of them within a minute of being public. On a lossy line ten files at once
went up about ten times as fast as one (S-759). The Mac's image was downloaded and
passes `syspolicy_check distribution`. Then an installed 0.7.11 took 0.7.12 from the live feeds: on a Mac (the
virtual machine) and on Windows by the sidebar's button, both with their tabs back, in Fedora 45 by dnf, on
Ubuntu 24.04 by apt, and as a Flatpak. The site's downloads, its page after an update and the Homebrew cask
name 0.7.12.

## 2026-12-24 -- 0.8.0: the third wave

Not released. What the second wave had left, what the pictures of the final build and of 0.7.12 on GNOME showed, and one
thing found on the wire.

- **AI Mode is off.** With Google as the search engine the browser asked Google at each start, with Google's cookies,
  whether the person may have AI Mode; a yes put a button into the address row. A log of 0.7.11 on Linux shows it. An
  earlier measurement had missed it, because its profile searched with DuckDuckGo: a start is measured with Google as
  the engine too from now on (privacy Q39, ADR 0020). Google Lens, which sends a picture of the page, is not
  offered without a key (Q38, S-750).
- **Reading mode downloads less.** The reader of text in pictures, 65 MB, came with the first opening on any page. It comes
  when a page needs it, and at once then (Q40). The voices still come at the opening (S-756).
- **Spaces with their own session.** A file, a stopped page or an address for another app no longer empties or closes a
  tab that left a browser page for it, a page's source typed there shows the source, and `chrome://newtab` leaves the
  keyboard in the address field (S-751, sessions S20, S21). Background sync taken back ends in every session, and stays
  ended after a restart, which it had not even in the shared one (S-748, S57).
- **Import and sync.** Cookies a site has renewed for over a year come in; they had been counted and then called
  unreadable (S-684, import I51). A removed folder's record is kept while a pin still stands in it (S-688, sidebar-file
  Sf26).
- **Peeks.** The page's Find bar goes while a peek covers the page and comes back with its words and its match (S-754).
- **Looks.** On GNOME a GTK theme's window buttons take the row's colour, Settings fits a narrow pane, and a new profile's
  first window holds the welcome (S-757). A finished download says its time, a tooltip is as dark as its window, the Dark
  Pages row has its moon, the sound card and the agents' tray end where the rows do, and an app from a page gets its
  launcher on a Linux without `xdg-utils` (S-755). In dark a grey tab group no longer looks like the selected tab, and
  a pale Space icon keeps its drawing.

The first run on Linux found faults in the new code that reading had not: an app reinstalled on a full disk lost the
launcher the fix was there to keep, because the old one was deleted first; with an administrator's address for new tabs a
new tab's page loaded in the shared session, which was older than this wave; after Back from a new tab page nothing had the
keyboard; and two of Chromium's own unit tests crashed, one of them showing a narrow moment as a window closes in which
Reading mode had no frame to read. The rest were the tests' own: a file that waits for a question, a server without
encryption that the updater rightly does not ask.

Tests. On Linux (`linux-release`) the whole sweep of the final code passes, 2,183 browser and 3,030 unit tests; 64 browser
tests failed beside other builds on the same machine and passed alone. Windows and the Mac are still to come. Of the 60 new tests 53 were seen to fail without their fixes.
Six guard what was right before, and one runs only on Windows and the Mac, where its red run is owed; the commit names them.

## 2026-12-24 -- 0.8.0: the second wave

Not released. Reviews of what 0.8.0 had so far, looks at real builds on Windows 11 and on GNOME, and a second look at
what is asked of Google's servers. Each fix is in the patch that owns the code, but for the updaters' (patch 0267, new).

- **A crash.** Settings opened in a tab of a Space with its own session could end the browser, in 0.7.11 too. The page
  began to load before the tab's new contents had their helpers. It begins once they are the tab's (S-751, sessions S20,
  S21).
- **One tab list in every window.** `windows.remove` closes the pages opened in that window and hands on the others
  (windows G44): until now an extension that saved a window and closed it found its tabs in the next one. A tab moved to
  another window stays where it was put, last session's stand-ins are no tabs to extensions, and a pin sent home says so
  (S-698, parts 1 to 4). A row moved up the list moves that one row elsewhere (S-662), and a page told to stay at its
  "Leave site?" is listed again at once (S-684).
- **Peeks and splits.** Find has a bar over the peek, Cast takes the peek's page, a payment sheet and the question about
  writing to a file show over the card, and the window's keys for a page act on the peek's (S-741, peek P20). A
  permission given for "this time" in a peek had outlived it, in 0.7.11 too. A page that takes full screen in a pane has
  the whole of a full-screen window, and the split comes back with every page (S-703, splits J31).
- **Google's servers.** The updaters of components and extensions report nothing and send nothing that counts a copy, and
  a new profile fetches only what protects people or what pages need (ADR 0048, privacy Q35, Q36). Reset settings sends
  no report, no page is loaded before Enter, no page brings the speech engine, and the Passwords page and Settings ask no
  site for an icon (ADR 0047's amendment, privacy Q29 to Q34, Q37). Two features had used lists that no longer come,
  History's "By group" and the offer of a saved IBAN; a review found it before a build did.
- **Switches kept in Settings.** A list that stops the browser is left out at the third start whatever ends the first
  two, since each try is on the disk before a switch can act; a computer that needs its list is given it again
  (command-line Sw7). Fewer switches can be kept (Sw4, Sw5).
- **Windows, installed for every user.** An installer that ends without starting the browser again is made good by a
  process the browser leaves behind (S-667, updates Up30).
- **Looks.** A light window's group tints come from the light palette, and a title on them has 4.5:1 or better (sidebar
  Y64). The empty Space's page can be read, a grey Space icon no longer vanishes in dark, the page menu names the keys
  that work, the welcome fits a small screen, and the video's buttons go with a hidden card.

Seen on real builds that day, before these fixes: GNOME keeps nine of the documented chords for itself, now in
`docs/SHORTCUTS.md` (S-711); the Flatpak's Trash and web app launchers, a closed window brought back, the snap layouts,
the beta setting and the site controls held (S-675, S-712, S-655, S-374, S-612, S-118).

Tests. On Windows (`win-release`) the whole sweep of `stedding_browser_tests` ran on this code but for its last fixes;
what failed was fixed, and those tests, the new ones and the suites around them pass on the final code, but for the
five tests written or changed last (`QuietPromptsTest.*`, `RestoreTest.WindowsComeBackWithNameAndPlace`,
`SharedTabsExtensionTest.APageJustMovedOutOutlivesItsWindow`), which have run on Linux only.
`MotionFramesTest.TheSlideNeverStopsWhereTheSpaceChanges` failed, alone too, while the machine was building: it is owed
a run on a quiet one. On Linux (`linux-release`) all 2,139 browser tests and 2,308 unit tests
pass on the final code; 60 browser tests failed beside a Windows build on the same machine and passed alone. Still to come:
`win-checks` and everything on the Mac. The new tests were seen to fail without their fixes, but for
the few the commit names. 39 of Chromium's own tests of sessions and of permission prompts failed with our defaults
alone (one list in every window, quiet questions, tabs that sleep after a restart, a sidebar that sets the least width
of a window); none showed a fault, and they set the defaults they need now. A network log of a new profile on
this code (Linux) shows ten component downloads, 11.1 MB, where it was eighteen, 21.2 MB, and no report after them.

## 2026-12-24 -- 0.8.0: Windows' own material behind the window, and four small faults

Not released. S-644 (GitHub issue 164) is patch 0266: "Window material" in Settings puts Windows 11's Mica or Acrylic
behind the sidebar and the ground round the page (sidebar Y67, settings T96). None is the default. How much of the
Space's colour lies over the material is still the owner's choice. Its three tests were seen to fail on Windows
with its parts switched off, and so was the test of the updater's hand-off (updates Up30), which was still owed.

Four faults, each in the patch that owns the code:

- S-703: a peek and an open find bar go with the page when the sidebar changes sides. Where the page kept its size
  they stayed at the old place. A peek hears of a move from its own pane's dialog host, which was told of the pane's
  place in its parent alone; it is told now when what holds the pane moves, as any dialog of a tab is.
- S-664: choosing another tab no longer brings an address's write to the synced file forward from 30 seconds to two.
  A pin or a folder renamed just before is still stamped first, which the first form of the fix had lost; a review
  found it before it was pushed.
- S-691: `tabs.get` answers for a shown peek's page as `tabs.query` does, and says that it is not active while another
  tab hides the peek.
- S-688: a WebDAV folder another computer made while this one was testing the place is not taken for this one's, so
  Cancel leaves it.

Their tests, the 378 browser tests of the parts they touch (sync, peeks, splits, the sidebar's forms, full screen) and
275 unit tests pass on Windows (`win-release`), and with DCHECKs and the dangling-pointer detector (`win-checks`). On
Linux (`linux-release`) four of 377 failed four at a time and pass alone. On the Mac the tests of the faults were seen
to fail without the fixes; with them they have not run there yet.

S-747: Chromium's own tests of restoring tabs and windows failed with our defaults because a second window's tabs are
listed in the first. They run with "Every window shows the same tabs" off now, and all of `TabRestore*` passes on Windows.

## 2026-12-23 -- 0.7.12: a release's upload can be run again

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

