# Closed backlog items

Every item that left [BACKLOG.md](../../BACKLOG.md), with how it closed. Ids are never reused;
specs, patches and notes cite them, and `tooling/check-repo` resolves every id cited in the
docs here or in the backlog. What each feature does now is its spec under
[features/](../features/); the 2026-09-26 audit, whose ids the code cites, is
[plan-2026-09-26.md](plan-2026-09-26.md). How an item was found, fixed and checked is in git
history and, from 2026-10-15, under its date in [PROJECT-LOG.md](../PROJECT-LOG.md) or, before
2026-12-01, [project-log-2026-10-11.md](project-log-2026-10-11.md).

| Id | Item | Closed by |
|---|---|---|
| S-766 | A release's draft was deleted with the other machines' files in it when one file could not go up | Fixed 2026-12-25, found by reading. `tooling/publish-release` keeps the draft and the next run goes on with it, if it is of the same commit; where this machine's files are all up it still brings the notes and the site up to date; making the release public is asked about again when the answer is lost, in `publish-side` too. `tooling/upload-assets` tries for longer and refuses a name GitHub would change. `tooling/tests/s706-*`, `s759-*`. |
| S-323 | ⌘Q may open an empty window, as the close button did (GitHub issue 43) | With On startup set to New Tab or specific pages, pins and folders stayed in Recently Closed after ⌘Q. Decided 2026-10-30: they come back whatever On startup says; built in patch 0114 (`docs/features/windows.md` G10), seen on the Mac and a Windows dev build. Seen on Windows' installed 0.7.12 on 2026-12-25, On startup on the New Tab page: after Exit in the app menu, and after closing the window by its key, the next launch had both pins and a New Tab page. |
| S-601 | A session of their own for agents' groups, without stopping them (asked for 2026-12-04) | Built for 0.8.0 (patch 0232; agents Ag20, Ag22 to Ag26, settings T87, menus M17, sessions S54, S55; `PLAN.md` decision 45): agents' tabs can have their own session, and Move to Session waits for the group's quiet moment. A tab changes session only with new contents, so its page loads again and a debugger detaches. Looked at on the Mac and on Linux, light and dark; a session chosen before the agent starts, a Space's session changed while its agent works and the last Space of the agents' session deleted tried by hand on Linux. The rows' 50 tests pass on the three platforms (0.8.0's runs, 2026-12-24 and 25; Windows with DCHECKs too). |
| S-763 | On the Mac, a check for updates carried Google Chrome's brand code | Fixed for 0.8.0 (patch 0267; privacy Q35). A build without Google's branding read the file Google Chrome keeps its code in, and sent the code with each check for an update of a component, and Reset settings asked Google for the start settings of that code. Up to 0.7.12 it does (`docs/PRIVACY.md`). `ComponentUpdatesTest.ACheckTellsNoCopyFromAnother`, on a Mac that has Google Chrome. |
| S-760 | "Use the row beside the camera in full screen" does nothing for a window that is in macOS full screen already (GitHub issue 172) | Fixed for 0.8.0 (patch 0120; toolbar T55, settings T51): turned on, a window in macOS's full screen changes over, and so does one that macOS restores into it. Tests in `CameraRowTest`; tried on a real screen with a camera housing. Whether that is what the reporter met is not known: macOS 27.3 is not tried, and a display resolution that ends below the camera has no such row. |
| S-101 | Import from Dia and from Safari, the rest | Built (patches 0097, 0150; import I28 to I42). For 0.8.0 Import says that Dia's sidebar is not imported (I33), and `chrome://settings/importData` opens the import step (I45). |
| S-758 | On Windows, a window that opens behind another one shows no page when it comes to the front | Closed 2026-12-24: Chromium's own, no fix here. Its tracker of covered windows (`NativeWindowOcclusionTrackerWin`) works from window events, and misses a window that Windows first refused the foreground and that a program then brings forward. Blank 4 of 4 on 0.7.12, drawn 4 of 4 with `--disable-features=CalculateNativeWinOcclusion`; Microsoft Edge 159 does it too (1 launch); the files are the pin's own. A person meets it by clicking another window while Stedding starts (1 try of 3); a click in the page ends it. A fix belongs upstream. |
| S-707 | The welcome flow on a small or strongly scaled screen: the dialog's bottom edge lay under the taskbar | Fixed for 0.8.0 (import I42, I58; welcome W1). Seen on Windows on 2026-12-24 on a screen as small as 1366 by 768 at 125%, by the browser's own scale: the first step's dialog ends above the taskbar, its buttons whole. Windows itself set to 125% was not tried. |
| S-286 | Separators, the rest (GitHub issues 19, 149) | Closed 2026-12-24. Built (patches 0107, 0185, 0227 and 0233; sidebar Y45, folders F50 and F51; `PLAN.md` decision 45, option A): separators on rows, in export and sync, above folder headers, between a folder's rows, and with a label. The rows' tests pass on the three platforms (0.7.12's runs). |
| S-594 | Keyboard shortcuts in the sidebar's export file and in sync (GitHub issue 150; issue 130's shortcut part) | Closed 2026-12-24. Shipped in 0.7.6 (patch 0215; shortcuts Z27, sidebar-file Sf71 and Sf72; ADR 0037). The rows' tests pass on the three platforms (0.7.12's runs). |
| S-595 | Chromium 159 (GitHub issue 141) | Closed 2026-12-24. Merged in `ab433f0` (`PLAN.md` decision 36; ADR 0007), in every release from 0.7.6; 0.7.12's suites ran on the three platforms on 159. |
| S-600 | A place for agents' tab groups (proposed 2026-12-04) | Closed 2026-12-24. Built in patch 0220 (agents Ag1 to Ag19), shipped in 0.7.6. The rows' tests pass on the three platforms (0.7.12's runs). |
| S-606 | A pinned tab closed by its minus shows its home's address instead of its title | Closed 2026-12-24. Fixed in patch 0077, shipped in 0.7.8 (pins H3 and H29, tabs R69). `SidebarClickTest.ClosingAPinSendsItHomeByOneRule` passes on the three platforms (0.7.12's runs). |
| S-638 | Chromium's split discard tests fail since in-place discards | Closed 2026-12-24. The eight upstream discard cases assert the discard in place (patch 0219) and pass on the three platforms (0.7.12's runs); `DiscardSharedProcessFastShutdown` is left out by name, with its reason in `tooling/dev`. |
| S-736 | Nothing stops an ARM64 item from going into a feed or a repository before ADR 0041's check has passed | Closed 2026-12-24. `tooling/arm-check passed` guards `linux/publish.sh`, `linux/flatpak.sh publish` and `win/publish-appcast.ps1 -Arch arm64`, and `arm-check files` makes the side release's files; 0.7.12 went out through it. It also compares the files about to go out with those the check ran, by SHA-256, so an installer, `.rpm`, tarball or AppImage built again after its check is refused. The `.deb` and the Flatpak, which the check holds inside other files, are not compared. |
| S-95 | The mini player | Built (patches 0180, 0182, 0231; player Mp1 to Mp16, settings T86; `PLAN.md` decisions 24, 29, 36, 45): picture in picture, the background audio card and the video inside the card. Seen on the Mac and, on 2026-12-24, on Linux, where the buttons over the video stayed when the sidebar closed under the pointer; fixed for 0.8.0. `MiniPlayerCardTest.TheControlsGoWithAHiddenVideo`. |
| S-703 | A pane's own full screen, in a full-screen window, fills only its pane | Fixed for 0.8.0 (splits J31): only a change of the window's own state took the split down and put it back; now the page's does too, and a peek or a dialog over another pane goes and comes with that pane. A peek or an open find bar left behind when the sidebar changes sides in full screen was fixed first (sidebar Y36). `SplitPanesWindowTest.APanesOwnFullScreenHasTheScreenAndTheSplitComesBack`, `.APeekOverAnotherPaneGoesWithIt`. |
| S-693 | Translate's button in the sidebar's address field may vanish during a row drag | Three of its four parts are fixed for 0.8.0 (shortcuts Z19, Z31; copy-link L7; sidebar Y51). The fourth, its title, did not hold: the window keeps the page on screen before a drag chooses the row's tab. `OnDeviceTranslateSidebarTest.ARowsDragLeavesTheIcon` holds that. |
| S-654 | The bar under the page covers the other pane's label in a split | Fixed (patch 0119; toolbar T54, page U8): a pane's mini toolbar grows while the bar shows. `AddressBandTest.ASplitsLabelsStandClearOfTheBar`. Seen side by side and stacked on the Mac on 2026-12-23 and on Windows and Linux on 2026-12-24. |
| S-675 | In the Flatpak, Move to Trash puts the file in the app's own data folder, not the desktop's Trash | Fixed for 0.8.0 (linux X10). `FileTrashTest.TheFlatpakUsesTheDesktopsTrash`. Tried in the Flatpak on GNOME on 2026-12-24: the file is in the desktop's Trash, and is restored from it. |
| S-712 | Linux: an app installed from a page may have a launcher that does not work (the Flatpak; the AppImage to confirm) | Fixed for 0.8.0 (linux X16): a launcher made from the AppImage names the image's own path; one made earlier stays broken until the app is installed again. The Flatpak's launchers work. Both tried on 2026-12-24: after a quit, the launcher starts the app. |
| S-118 | Site controls, the captures | Built (patch 0096; site-controls Si12). The panel has Chromium's page-info colours, not the page's: seen light and dark on the Mac on 2026-12-14 and on Windows on 2026-12-24. |
| S-747 | Chromium's own tests of restoring closed tabs and windows fail on the series, two of them by ending the test program | No fault of the product: a second window's tabs are listed in the first (windows G28), and these tests count each window's own. They run with "Every window shows the same tabs" off (patch 0258) and all of `TabRestore*` passes on Windows (2026-12-24). Windows, splits and groups brought back with it on are held by our own tests (windows G59). |
| S-706 | A release cut by two machines: an upload that stopped half way cannot be run again, and nothing keeps the dnf index off main before its packages are up | Fixed for 0.7.12: `tooling/publish-release` run again adds only the files that are not up yet, and refuses another build of one that is; `tooling/check-repo` ("dnf") asks GitHub for the packages of an index `main` does not have yet. `tooling/tests/s706-*`. |
| S-759 | A release's files go up over one connection, and one file that fails takes the release back | Closed 2026-12-24. On a lossy line 0.7.12's ARM check files crawled over `gh`'s one connection and went up about ten times as fast side by side. `tooling/upload-assets` gives each file its own, tries it again and passes over what is up; `publish-release`, `publish-side` and `linux/publish.sh` use it, and the first two fill a draft and publish it last. `publish-side` takes no `.sha256` it is given for a file. |
| S-699 | Notifications a site sends through Web Push never reach a site in a Space with its own session, and the first message ends its subscription | Fixed for 0.8.0 (patch 0265; sessions S56): the number the push service knows a worker by names the session too. `PushSessionTest.*`. |
| S-746 | A tab group that an extension names and folds in one step keeps its rows for the keyboard and a screen reader | Fixed for 0.8.0 (sidebar Y66). Chromium lays the renamed header out before it lets the fold animate, and hides the rows when that animation ends, so it never did. `GroupStyleTest.AFoldThatNamesTheGroupHidesItsRows`. |
| S-659 | Tab group styles, and hiding the Space's header (GitHub issues 170 and 173) | Built for 0.8.0 (patch 0264; sidebar Y64 and Y65, settings T94 and T95): Line, the default, Tinted header, Filled block, whose tints come from Chromium's light palette in a light window; and "Show the Space's name and Clear". The filled block may still change with the owner's pick between two renders, and so may its strength in a dark window. |
| S-745 | The welcome's window has square corners | Fixed for 0.8.0 (welcome W1): its page fills the window and covered the frame's round corners; the page now has the same ones. `WelcomeFlowTest.ThePageHasTheWindowsRoundCorners`. |
| S-744 | In full screen and in a maximized window, and until the next layout after leaving either, the address row's last buttons sit 6 DIP too far from the window's edge | Fixed for 0.8.0 (toolbar T32): Chromium widens the menu button's press area to the window's edge there, and the step that keeps the row's last button inside it took that for the button running over. `AddressBandTest.TheRowsEndStaysInFullScreen`. |
| S-582 | In the rail the Archived icon floats far above History, or is not drawn; an empty, blurred address field shows a sliver of its placeholder; the address is not on the page's middle in a centred field | Fixed (patches 0037, 0104, 0120, 0160; sidebar Y44, toolbar T18, T48), shipped in 0.7.5. The rail and the welcome's steps were seen right on the Mac on 2026-12-23, light and dark. |
| S-590 | A grey band above the address row in Mac full screen | Built in patch 0120 (toolbar T32, sidebar Y23), shipped in 0.7.8. Seen in real full screen on 2026-12-23, light and dark: the row fills the title bar. |
| S-558 | On the Mac, a right-to-left window with the sidebar hidden and the address row hidden keeps a band of the window lights' height above the page | Fixed in patch 0120 (sidebar Y55, toolbar T64). Seen on the Mac on 2026-12-23 with a right-to-left window: no band. A right-to-left macOS was not tried. |
| S-593 | A double-click on an Essential sends it back to its pinned page (GitHub issue 154) | Built (pins H30, settings T80), with a setting; seen on Linux, Windows and, on 2026-12-23, the Mac. A `file://` essential has no pinned home, so it never goes back. |
| S-592 | A Save dialog for the sidebar's exports (GitHub issue 151) | Built (sidebar-file Sf70); seen with the real dialog on Linux, Windows and, on 2026-12-23, the Mac. |
| S-617 | Chromium's command-line switches set from Settings (GitHub issue 159) | Done for 0.8.0 (patch 0263; command-line Sw1 to Sw9, settings T93): a card keeps them for every start, for all profiles of the data folder. One that can make the browser less safe or less stable, lets another program drive the browser or is read before the settings is left out and named. After two starts that do not get as far as a window the next one leaves them all out and says so in the window; a computer that needs them to start is given them again. |
| S-238 | Google services that cannot work here are offered, and asked for nothing useful | Done for 0.8.0 (privacy Q22 to Q34 and Q37 to Q39; [ADR 0047](../decisions/0047-no-google-service-without-a-key.md)): the check of a download, the check of a sign-in, voice input, the enhanced spell check, descriptions of pictures and the location service are asked for nothing without a key, and Enhanced protection is removed. No report goes out with Reset settings, no page of Google's loads as one types, links are not fetched ahead through Google's proxy, and the Passwords page, Settings and the profile pictures ask for no icon or picture. Google Lens is not offered without a key (Q38), and AI Mode, which asked Google at each start, is off (Q39). Settings' Translate rows were done with Q19. |
| S-702 | macOS: a region screenshot in full screen seems to take the area above the box drawn | Measured for 0.8.0, no fault: with a real event stream the picture is what the drag went round, in a window and in full screen with the address row and without. `ScreenshotRegionMacTest.ThePictureIsWhatTheDragWentRound` is the drag's first test (screenshot C2). |
| S-731 | With ⌘ held (Ctrl elsewhere), the number of the row under the pointer is drawn over that row's ×, and neither reads | Fixed for 0.8.0 (tabs R2, R11): the number stands in the close button's place, which is not drawn meanwhile. `NumberBadgeTest.TheNumberTakesTheCloseButtonsPlace`. |
| S-729 | In a switch between Spaces, a tab list longer than the next one loses its last rows while it slides out | Fixed for 0.8.0 (spaces B32): the leaving rows hang above the strip, so its height no longer clips them. `SpaceSwitchTest.ALongerSpaceGoesOutWithAllItsRows`. |
| S-730 | Sync: a tab pinned right after it opens shows its address, not its name, on the other computer | Fixed for 0.8.0 (sidebar-file Sf12, Sf17): a pin with no name of its own travels with its page's title. `SidebarSyncTest.APinIsCalledByItsPagesTitleElsewhere`. |
| S-717 | macOS: Select Next Tab and Select Previous Tab in the Tab menu open Ctrl-Tab's strip and change no tab until the next click or key | Fixed for 0.8.0 (switcher X2, X3; commandbar K1): a step taken with the chord's keys up ends the run at once, and a strip or bar on its way out is passed over. Not tried with a real click in the Mac's menu. |
| S-718 | A full-page screenshot whose page is left before the picture comes leaves the tab changed until it is closed | Fixed for 0.8.0 (screenshot C8): the capture watches for the page being left and ends there. |
| S-722 | Policies on a managed computer that Stedding's own pages and Spaces do not follow | Fixed for 0.8.0 (sessions S24; welcome W1, W5; updates Up9, Up10). The search engine chooser on a managed computer was not tried. |
| S-728 | Two leftovers of the command bar over an empty Space's own page: "Sleep Other Tabs" is not offered there, though another Space or window may have tabs to put to sleep; and `CommandBarActionsTest.EveryRowRuns` fails, because it never leaves that page | Fixed for 0.8.0 (commandbar K34): the sleep rows are listed on an empty Space's own page too, and `CommandBarActionsTest.EveryRowRuns` opens a page where it needs one. |
| S-733 | `PageColourRowTest.AColourOfTheSameLevelsPaintsTheRowAlone` fails on a Mac: it sets its first colour before the page's first paint, which reads the page's white again | The test waits for the page's first paint before it sets its first colour (0.8.0). |
| S-743 | On a Mac with full keyboard access, a key given to the toolbar ran into a check of Chromium's | Fixed for 0.8.0 (sidebar Y49), before it could end the browser: `FocusSearch` checked that a pane is never searched while the window takes the keyboard everywhere, and from Chromium 163 a failed check of that kind is a crash. Found by `SidebarAddressTest.TheMenusKeyFindsTheLentButton` in the Windows build with checks. |
| S-742 | A page dragged into another window's list went back to the Space it came from, in 0.7.11 too | Fixed for 0.8.0 (windows G24, G28): the window it is dropped in lets go of its own row for the page first, and says where the page is. `SharedTabsTest.APageDroppedInAnotherWindowJoinsTheSpaceThere` and three more. |
| S-705 | Windows' updater: a copy with an update waiting hears of no later one; on a nearly full disk it downloads again and again | Fixed for 0.8.0 (updates Up14, Up17, Up24, Up25): checks go on while an update waits, and nothing is downloaded onto a nearly full disk. |
| S-716 | Closing and opening: three small faults | Fixed for 0.8.0 (windows G34; archive A13; routing D3). |
| S-494 | A Space made twice by sync on 0.3.0 beta 16 to 0.5.1 stays | Built for 0.8.0 (sidebar-file Sf10): Settings offers once to combine the two, after a backup. |
| S-125 | Three small conveniences | The last of the three, built for 0.8.0 (`PLAN.md` decision 54; toolbar T68): the viewer's copy of a PDF is deleted at quit unless an app has changed it. The rest had shipped before (patches 0228, 0230). |
| S-318 | A notification of a Space's own session, clicked after that session was turned off | Spec row and test added for 0.8.0 (sessions S30, `SpaceWorkerTest.AWorkerWhoseJarNoSpaceNamesOpensInTheSpaceOnScreen`); no code changed. While a Space still names the session, the window opens in that Space (S7, S30; S-338); once none does, in the Space on screen. |
| S-670 | Move to Trash refuses a page saved with Save Page As once the browser has restarted | Fixed for 0.8.0 (sidebar-panels Pn11): a saved page is known by its time alone. |
| S-672 | Chromium's Import command in a private window runs the import on the private profile: the cookies go to the private jar, and a later import makes a second folder | Fixed for 0.8.0 (import I45, I54): in a private window the flow opens over a normal window of the profile. |
| S-673 | The "Boosts now sync" and "Open tabs now sync" bars' Turn off does nothing once sync was left and joined again while the bar was up | Fixed for 0.8.0: the notices' answers outlive a stop of sync. |
| S-674 | A live folder's row removed in the turn a refresh lands comes back at the next refresh | Fixed for 0.8.0 (live-folders Lf5): a change heard while the list is published is looked at once it is done. |
| S-676 | A download folder that is a link to another volume gets a `.Trash-<uid>` inside the folder, which no file manager reads | Fixed for 0.8.0 (linux X10): the linked folder is resolved before its volume is looked for. |
| S-677 | On Windows, an administrator account with no split token gets its update downloads in SystemTemp, which a launch never clears | Fixed for 0.8.0 (updates Up17, Up30): a launch clears both temporary folders. |
| S-678 | The Linux packages register Chromium's `chromium:` link scheme for Stedding, and `stedding:` links do nothing on Linux | Fixed for 0.8.0 (linux X2): the packages and the Flatpak register `stedding:`, and packaging stops on an entry that names `chromium`. |
| S-680 | With "Tidy the names of downloaded files" on, Retry in the Downloads panel or page saves the file as `Downloads.<ext>` | Fixed for 0.8.0 (sidebar-panels Pn17): only a web page's title names a file. |
| S-683 | `tabs.remove` and `tabs.ungroup` with the tab id of a peek's page refuse it with an empty error message | Fixed for 0.8.0 (peek P24): both calls answer "No tab with id: N.". |
| S-686 | A pinned folder taken out of another folder in one window seems to stay inside it in the others, and its pins stop following there | Fixed for 0.8.0 (windows G13). `PinsEveryWindowTest.AFolderMovedOutOfAFolderDoesSoInEveryWindow`. |
| S-690 | Small faults left in Spaces and the tab list: a deleted Space remembered in a Blank Window; the shared essentials when a Space is added in another window; the second of two pages that both stay; the stand-in taken for its page | Fixed for 0.8.0 (spaces B6; archive A15; windows G36). The first of the four and the restored stand-in have no test. |
| S-695 | With the same tabs in every window, a click on a split's row of stand-ins shows the pane made last, not the pane used last | Fixed for 0.8.0 (windows G39; splits J2). |
| S-697 | Extensions with a peek open: a call that names no tab takes the pinned page under it | Fixed for 0.8.0 (peek P26). |
| S-709 | Edit Space and the menus that name Spaces: six small faults | Fixed for 0.8.0 (spaces B16, B41 to B43; settings T84). The system's emoji panel and the Mac's native menu were not tried. |
| S-710 | The sidebar's rows: click spots on the wrong side in a right-to-left language; a tab dropped on a Space chip can go into a folder scrolled out of sight | Fixed for 0.8.0 (tabs R14, R60; pins H5; folders F4, F7). |
| S-713 | Translate fails on a page with an element named "google", and misses text added after a page replaces its body | Fixed for 0.8.0 (translate Tr1, Tr4). |
| S-715 | Two keys: a second press is taken from a page that has the keyboard in full screen; Settings has a Ctrl+Tab switch that does nothing | Fixed for 0.8.0 (shortcuts Z31; Chromium's own Ctrl+Tab switch is off). |
| S-719 | A popped-out video stays popped out when its tab joins the split on screen without becoming the active pane | Fixed for 0.8.0 (player Mp4). |
| S-720 | The archive, live folders and Spaces' names: five small faults | Fixed for 0.8.0 (archive A2, A9; live-folders Lf5, Lf6; spaces B16). |
| S-723 | macOS: deleting a profile leaves its web apps' Dock tiles behind | Fixed for 0.8.0 (web-apps Wa18). Not tried with a real deletion and the real Dock. |
| S-724 | Site names outside the Latin alphabet read as "xn--…" in a peek's bar, a pin's hover card, a copied Markdown link and Archived | Fixed for 0.8.0 (peek P20; archive A9; pins H8; copy-link L3). |
| S-620 | Text on Windows drawn without DirectWrite (GitHub issue 161) | Not built, decided on 2026-12-22 (`PLAN.md` decision 56). Text drawn the old way goes through Windows' GDI, which needs the win32k calls that Chromium locks page processes out of, so the switch would take that protection away. The issue was closed as not planned. |
| S-661 | Fourteen browser tests fail alone in 0.7.10's DCHECK and ASan sweeps on Windows: thirteen from the display's 150%, one a split restored off screen under ASan | Shipped in 0.7.11 (patches 0071 and 0254): the thirteen pass at the display's own 150% on `win-release` and `win-checks`, the fourteenth three times of three on `win-asan`; what G60 leaves out is S-458's |
| S-646 | Two browser tests time out on Windows' ASan build only | Shipped in 0.7.11 (patches 0060 and 0160): the two tests pass in the `win-asan` sweep of 2026-12-22 and three times of three there alone |
| S-616 | Keep a tab awake for a while (GitHub issue 158) | Released in 0.7.10: patch 0229 adds Keep Awake to a tab's menu (tabs R70, archive A18, commandbar K50). The hover card's note has a line of its own (pins H25). |
| S-622 | The row beside the camera in Mac full screen stays on the window's colour | Closed 2026-12-14: patches 0160 and 0192 give the row beside the camera the page's colour, behind the housing too. Seen in real full screen on the Mac, light and dark. |
| S-640 | Browser tests read the machine's memory pressure | Closed with the release: `stedding_browser_tests` holds the machine's memory pressure at none, the memory tests opting out (commit 95948fe, in the S-624 patch). `MemorySignalCalmTest.TheComputersPressurePutsNoTabToSleep` failed without the hold. |
| S-656 | A folder is lost when its tab is chosen in another window | Fixed 2026-12-17 in patch 0254: a page that changes windows takes its row's place inside the folder, and the row it leaves takes the page's. Its tests pass in 0.7.11's gates on Windows and Linux. |
| S-657 | Tabs change places at a relaunch with two windows | Fixed 2026-12-17 in patch 0254: at a relaunch each page held by the second window gives its place to a stand-in, with its folder and split. Seen right on the real Mac build; its tests pass in 0.7.11's gates on Windows and Linux. |
| S-658 | Show Here does nothing from the keyboard | Fixed 2026-12-17 in patch 0254: Show Here takes the keyboard focus (on the Mac it is pressed with Space). Seen right on the real Mac build; its tests pass in 0.7.11's gates on Windows and Linux. |
| S-648 | Boosts travel with sync, as a box of their own | Built 2026-12-15 in patch 0238: Boosts travel with sync in a box of their own (sidebar-file Sf58, Sf59, Sf74 to Sf77, boosts Bo9). Tried on a real build with two synced profiles. |
| S-156 | Screenshot, what patch 0094 left | Closed 2026-12-13: patch 0094 cuts a page past the budget to it, saves and does not copy it (C3), shows the toast in a little window's capture (C12), and moves DevTools' screenshot crop and PNG encode off the UI thread (C9); the new tests were seen red and pass on the Mac, and `ScreenshotCaptureTest.ALongPageHoldsTheUIThreadNoTaskPast100Ms` failed at 0.41 s before the fix and passes 3 of 3 on win-release. |
| S-614 | `chrome.tabs.remove` on a pin asleep at its home may never answer | Closed 2026-12-13: patches 0161 and 0176 (pins H31) make the call answer once the pin is home; `PinsEveryWindowB10Test.AnExtensionsRemoveOfAPinAnswersOnceItIsHome` failed three of its four steps without it and passes on Windows, Linux and the Mac. Whether H31 should ask "Leave site?" as ⌘W does is the owner's, listed in BACKLOG.md. |
| S-615 | A tab dragged out of a Blank Window makes an ordinary window | Closed 2026-12-13: patch 0070 opens a window Blank when its initial Space (G6) is a Blank Window's, for a drag, Move Tab, `chrome.windows.create({tabId})` and `DetachToNewWindow`; `SpaceJarTest.ATabLeavingABlankWindowOpensABlankWindow` failed without it and passes on Windows, Linux and the Mac. |
| S-618 | Edit Space's Colour page scrolls by a few pixels (GitHub issue 160) | Closed 2026-12-13: patch 0179 makes the Edit Space window as tall as its pages, up to its screen less 160 DIP (`EditSpaceView::AddedToWidget`); `EditSpaceTest.NeitherPageScrolls` failed on both pages without it and passes on Windows, Linux and the Mac. |
| S-623 | After a restart the owner's Stedding ran a renderer for nearly every pin | Closed 2026-12-13: patch 0101 makes the pins, essentials and imported or synced tabs with no renderer, as Chromium's restore does; `ManyPinsCrashTest.OnlyTheTabOnScreenRunsAfterACrashAndReopen` counted 49 renderers without it and `PinsEveryWindowTest.ANewWindowsPinsHaveNoRenderer` failed, and with it they pass on Windows, Linux and the Mac; the 400-record stress run is `FourHundredPinsCrashTest`, with --run-manual. |
| S-399 | The review of 2026-11-02: what waits for after beta 7 | Closed 2026-12-13: `PeekOverPageTest.TheEdgeFollowsTheSetting` drives the setting through the pref and waits for the real redraw (patch 0151, passing on Windows), and `SidebarFormsTest.TheSlidOutSidebarsEssentialsTakeTheirPress` lost its guard because no card sits in the band on the Mac either (the band ends 72 DIP down, the first card at 114; on Windows 66 and 74), so it checks every card's press. |
| S-632 | A split of three or four panes, as Arc's | Closed 2026-12-13: a split holds up to four panes (splits J20–J30, patch 0237); its tests passed on Windows and the Mac, and `SplitPanesTest.APaneMovedOutOfThreeLeavesASplitOfTwo` was seen red and checked on the Mac's real build. Whether a pane moved to another window should leave the rest a split too (J25's intent) is the owner's, listed in BACKLOG.md. |
| S-631 | On the Mac the sidebar's edge is hard to catch to resize it | Closed 2026-12-10: the sidebar's edge shows the resize cursor where a press resizes (Y18). Last case: with a split and the sidebar on the right, the edge's bottom ~30 DIP showed the arrow after the pointer left the page, because the Mac page view set the arrow on exit; it no longer does unless it owns the cursor (patch 0240; `SidebarRightTest.TheEdgesCursorOutlastsThePagesExit`, Mac only, seen red); the five pointer paths that gave the arrow give the resize cursor on the real build. |
| S-605 | The sidebar's gaps toward the page are wider than toward the window's edge | Closed 2026-12-10: the sidebar keeps the same gaps on both sides. With the sidebar on the right, its bottom lines sat 29.5 DIP from the page and 16.5 from the window's edge; they now mirror the left's 23.5 and 22.0, measured on the Mac's real build in light and dark (patch 0221; `SidebarRailTest.TheBottomLinesKeepTheirGapsOnTheRight`, seen red). Shared code, so Windows and Linux get it too. |
| S-153 | The address row's own rules | Closed 2026-12-10: ⇧⌘D is enabled only in a window that has the address row (toolbar T10; `AddressBandTest.OnlyAWindowWithTheRowCanToggleIt`); the rest of WIN-6 was already in: the row in private and Guest windows (private V9, V10), the density at startup (`SidebarMetricsPrivateW2B20Test`), a little window being a popup. WIN-L67 has no path that closes every tab and leaves the window open, so nothing to fix. |
| S-636 | A private launch could crash when its window closed before the default browser check answered | Closed 2026-12-10: Chromium's default browser prompt bound the private profile into its answer's callback, and a private window closed before the answer left it freed (seen as a dangling-pointer FATAL in a four-at-a-time Windows sweep, `StartupKeepsTheSidebarTest.APrivateLaunchOpensAPrivateWindow`, 1 in 16). The callback now holds the profile by a weak pointer and shows nothing once it is gone (patch 0114; windows G10); `TheDefaultBrowserCheckOutlivesAPrivateProfile` crashed 2 of 2 before and passes 10 of 10 after, and the private-launch test 48 of 48 four at a time. |
| S-395 | A jar's deletion timed out once in a Windows unit test | Closed 2026-12-10: the test already waits on the deletion's own callback; the time goes on the storage clears, which run on other threads and wait on disk, and the run loop's 10 s default limit was what failed. Under full load (60 runs beside two busy unit legs, every core at 100%) the deletion took 91 ms to 1.16 s and all passed; the test now waits up to `action_max_timeout()` and says on failure whether the wipe began (patch 0112). A real Space's delete does not stall: the Space and its tabs go at once and only the wipe can lag, finished at the next start if the browser quits first. |
| S-635 | The sync rows' counts and the move row's words | Closed 2026-12-10: the rows that wait for the user count in the singular and the plural (ICU plural strings: "1 page", "no pages", "1 synced pin is"), a batch names only what it removed or added, and Sf25's move row names the session, not a Space (patches 0101 and 0179; sidebar-file Sf20, Sf22, Sf24, Sf25; sessions S51); `SidebarSyncAsksTest.TheRowsCountInTheSingularAndThePlural`, seen red on win-release. |
| S-433 | A folder cannot move to another Space | Closed 2026-12-10: patch 0154's Move to Space and header drop, checked with the real pointer; between two computers on real builds through WebDAV, Linux to Linux both ways, Windows to Linux, and Linux to Windows (a folder moved to Space 2 on the Linux VM's copy left Space 1 and reached Space 2 on the Windows copy within seconds). |
| S-171 | Migration follow-ups | Closed 2026-12-10: Windows reads every policy from `Policies\Stedding` with no fallback to Chromium's key, the installer's crash reporter included (patch 0041; ADR 0018; windows N3); after the profile leaves Chromium's folder each profile rebuilds its web-app shims once and records it (patch 0050, seen red on the Mac); ADR 0039 records that every Linux release used Stedding's own folder and keyring entry, so nothing moves; the signer comment is corrected (patch 0051). Not yet: the Windows policy test seen red, and a real beta 8 install's shims rebuilt. |
| S-166 | macOS password-manager hosts | Closed 2026-12-10: on the Mac and Linux, native messaging reads Stedding's own host folder, then Chromium's and Chrome's per-user folders (only where the NativeMessagingUserLevelHosts policy allows), then their system folders, as Brave and Helium do; Bitwarden and KeePassXC install into Chrome's and Chromium's (patch 0242; windows N16; FAQ). Seen red on the Mac with the lookup broken. Not tried with a real password manager, or on Linux. |
| S-335 | `gn check` after the move to Chromium 157 | Closed 2026-12-10: patch 0241 adds the missing dependencies (about 37 BUILD.gn files) and splits the shared code that would have cycled into small targets of its own (the session rebuild, the split rules, a folder's path and session keys, a Space's id, the Space model's header, the two tab strip region views' headers); the series passes `gn check` with the Mac, Windows and Linux arguments, and `tooling/dev check` runs `tooling/check-gn` over the whole tree (about 6 s warm on the Mac). |
| S-306 | Shorter test runs, the Windows times | Closed 2026-12-10: on the PC the parallel leg's 1223 tests took 560 and 568 s four at a time and 805 s two at a time, so Windows release builds run four at a time (checks and ASan builds stay at two, not timed at four; `STEDDING_BROWSER_JOBS` overrides); patch 0108's folded groups take 118 s one at a time on Windows (their time before folding was never measurable there; at most about 34 s more, estimated). Every leg of `tooling/dev` now prints its wall time, so each release gate times every leg on every machine. |
| S-393 | A folder's icon in the sidebar file and sync | Closed 2026-12-10: on real builds syncing through WebDAV a folder's icon arrived Linux to Linux and Linux to Windows (folders F42, patch of 2026-11-03, with its unit tests). |
| S-297 | `ArchiveUnreadSessionTest.AQuitsWindowAnUnreadSessionLeftIsArchived` times out on the PC | Closed 2026-12-10 (patch 0072): when no window has shown 20 s after the launch, the test logs every window with its type, whether it is shown, its tab count and its bounds, so the next timeout says why; it passed on Windows with the change. `tooling/dev` keeps running `ArchiveUnreadSessionTest.*` one at a time there. |
| S-164 | Spaces, the leftovers | Closed 2026-12-10. Its done parts are listed in its last text (isolation mark, Ctrl-Tab run, Blank Window menu and Settings, the "@Space" filter). The three open parts: Clear Session Data reloads only the awake pages of the cleared jar, never a shared essential, another jar's tabs or an asleep tab (sessions S13, `SessionWipeB16Test.ClearSessionDataReloadsOnlyAwakePagesOfTheJar`); the number badges follow "Animate the sidebar and overlays" (`ShouldAnimate(prefs)` in `vertical_tab_strip_region_view.cc`), while the hover card follows the system only, as motion O1 and O2 say; the English literals moved to S-634, with the rest of Stedding's text outside the string table. |
| S-155 | Copy, and the tracking table | Closed 2026-12-10. The tracking table was done 2026-11-05 (patch 0129, copy-link L2). The two leftovers were settled by later work: Copy Link on a selection takes the rows as drawn, and a collapsed folder's rows leave the selection (tabs R21, `SidebarSelectionTest.ACollapsedFolderTakesItsRowsOutOfTheSelection`); a split alone copies the pane in focus and a split among other selected rows copies both its pages, as copy-link L1 says (`SidebarSelectionTest.CopyLinkOnASplitTakesThePaneInFocus`); the Markdown label is the page's own title from its committed entry, else the host (L3, `CopyLinkTest.UntitledPageUsesTheHost`). All green in 0.7.9 beta 1's suites on Windows and the Mac. |
| S-303 | `Drive-Shot` takes more than the window | Closed 2026-12-10: `Drive-Shot` draws the browser's own windows by handle (`PrintWindow`, full content), the window under test and its menus, bubbles and dialogs within 24 px (120 with `-Wide`), never a copy of the screen; tried on the PC with the welcome over a window and a context menu open. |
| S-91 | Shortcuts the user can change, the ADR | Closed 2026-12-10: ADR 0043 records why the chords live in Local State under stable names (built in patch 0100, 0.3.0 beta 16; travel by kind of keyboard, Z27). |
| S-598 | An extension's tab group shows in every Space it worked in, and no tab group can move to another Space | Shipped in 0.7.6 (patch 0216, spaces B51, B52, menus M15); its owed test closed 2026-12-09: `GroupRestoreTest.AGroupInTwoSpacesComesBackAsSaved` restores a group a session left in two Spaces as saved, then moves it whole from its header, passing on Windows three times. |
| S-315 | Two browser tests that only read constants | Closed 2026-12-09 (patches 0071 and 0077): `MotionTest.SidebarMotionsEaseOut` and `ProductNameTest.EveryLanguageNamesStedding` are unit tests, both passing on Windows, and the browser tests are gone (motion O6, windows N4). |
| S-608 | Linux 0.7.5 and 0.7.6 crash at every start on GNOME, XFCE and the other GTK desktops (GitHub issue 156) | Shipped in 0.7.7, closed 2026-12-09 (patch 0210, linux X18; `SidebarAddressTest.TheGtkFrameLaysOutWithTheRow`): the window lays out with GTK's frame; the Linux VM's checks (`tooling/linux/vm-states.sh`, `vm-buttons.sh`) name the desktop since 2026-12-09, and 0.7.8 started there with GNOME named. |
| S-587 | Essentials up to 5 and up to 6 on a row | Shipped in 0.7.6, closed 2026-12-09 (patch 0119; sidebar Y33, settings T39): checked on all three platforms before that release. |
| S-588 | Hide the sidebar's playing card without stopping what plays | Shipped in 0.7.6, closed 2026-12-09 (patch 0182; player Mp11): checked on all three platforms before that release. |
| S-591 | The row beside the camera sits under an ordinary title bar | Shipped in 0.7.8, closed 2026-12-09 (patch 0120; toolbar T55, T56, T59): the 11 `CameraRowTest` tests pass on the Mac in a real full screen, a test copy showed the row in the top line and ⇧⌘W closing the window; a page's own full screen is covered by its test. |
| S-583 | With a peek over a page, Cmd-T (Ctrl+T) and the New Tab row did nothing (GitHub issue 153) | Shipped in 0.7.5, closed 2026-12-09 (patch 0119; peek P20): `PeekOverPageTest.TheCommandBarClosesThePeekAndShows`. |
| S-604 | ARM64 builds that update themselves (GitHub issue 69) | Shipped in 0.7.8, closed 2026-12-07 (ADR 0041; updates Up29, patch 0224): the ARM64 Windows installer in its feed, the arm64 and aarch64 packages in the apt and dnf repositories, the AppImage, the tarball and the Flatpak for both architectures, checked on GitHub's ARM runners before release, and offered in the site's download section. |
| S-596 | A pinned tab dragged onto another pinned tab made no split (GitHub issue 155) | Shipped in 0.7.8, closed 2026-12-07 (splits J5, patch 0226): a pin dropped on a pin makes a pinned split in the target's place, and Separate gives both pins back. |
| S-610 | A release for one platform | Shipped in 0.7.7, closed 2026-12-06 (ADR 0042 point 1): `tooling/publish-release --linux-only` released 0.7.7 for Linux alone, its notes naming the platform, the README naming each platform's newest version, and the site offering Linux's 0.7.7 beside the Mac's and Windows' 0.7.6. |
| S-589 | With "Show the address row only on hover" on and the sidebar closed, the Mac's traffic lights stay over the page | Closed 2026-12-03, not a Stedding fault: `UpdateWindowLights` and AppKit hide the lights, as window-id stills (`tooling/capture-windows`) show, but macOS 27's ScreenCaptureKit recordings draw them, and no stream setting leaves them out; macOS 27 also draws a purple pill in place of a recorded window's lights (docs/PROJECT-LOG.md, 2026-12-03). The tour's corner comes from a still (the marketing repository's `video/scripts/patch-lights.py`); `WindowButtonsTest.TheLightsLeaveThePageWithTheRowOnHover` (patch 0120) stays. |
| S-584 | Translate, Show original, then Translate again sometimes never ended in a Windows browser test | Closed 2026-12-02, no hang: the test's window sat behind another, so its page's timers ran seldom and nothing asked for a translation within the test's 30 s. `OnDeviceTranslateTest` brings its pages to the front now (patch 0207); 32 runs of 32 passed (docs/PROJECT-LOG.md, 2026-12-02). |
| S-573 | The first Alt-click (Option-click) on a page's link neither downloaded nor, with `stedding.split.option_click` on, split | Shipped in 0.7.4, closed 2026-12-01 (splits J19, patch 0203). |
| S-578 | A Mac Space swipe showed the list's scrollbar, and an own-session Space's name came in over the other's essentials | Shipped in 0.7.4, closed 2026-12-01 (spaces B32, B35, patch 0197). |
| S-559 | A pin's drift mark counted only the site and the path (GitHub issue 147) | Shipped in 0.7.3, closed 2026-11-29 (pins H4, patch 0161): the query and fragment count too. |
| S-560 | The mouse's back and forward buttons over the sidebar switch Spaces (GitHub issue 139) | Shipped in 0.7.3, closed 2026-11-29 (spaces B49; settings T79, on by default; tried through `tooling/win/drive.ps1`). |
| S-561 | The wheel over the Space chips switches Spaces (discussion 128) | Shipped in 0.7.3, closed 2026-11-29 (spaces B50). |
| S-562 | Collapse and Expand All Folders in a folder's own menu (discussion 128) | Shipped in 0.7.3, closed 2026-11-29 (folders F30). |
| S-563 | Option-click (Alt-click) a link opens it in split view (discussion 125) | Shipped in 0.7.3, closed 2026-11-29 (splits J19; settings T77, off by default). Real Alt-clicks found S-573. |
| S-564 | Right arrow at the end of the command bar's text edits the chosen row's address (GitHub issue 135) | Shipped in 0.7.3, closed 2026-11-29 (command bar K47). |
| S-565 | Hold Esc to close a peek (GitHub issue 132) | Shipped in 0.7.3, closed 2026-11-29 (peek P28; settings T78, off by default): Esc held for a second closes it. |
| S-566 | A tab dropped on the middle of another tab makes a split (GitHub issue 131) | Shipped in 0.7.3, closed 2026-11-29 (splits J17). |
| S-567 | A drag to the hidden sidebar's edge reveals it (GitHub issue 138) | Shipped in 0.7.3, closed 2026-11-29 (sidebar Y59 to Y61): for a link, text, a file or a tab. |
| S-568 | A setting to allow new extensions in private windows (GitHub issue 143) | Shipped in 0.7.3, closed 2026-11-29 (private V11; settings T76, off by default): only for extensions the person newly installs. |
| S-569 | Translate's settings showed in a build with no key (GitHub issue 133) | Shipped in 0.7.3, closed 2026-11-29 (privacy Q19). |
| S-570 | Shortcuts on function keys were missing from Settings › Shortcuts on Windows (GitHub issue 140) | Shipped in 0.7.3, closed 2026-11-29 (shortcuts Z26). |
| S-571 | The empty Space's page showed to extensions as a tab (discussion 136) | Shipped in 0.7.3, closed 2026-11-29 (tabs R68). Spaces in the tabs API, the rest of the discussion, is not planned. |
| S-574 | Chromium's default-browser window showed Google Chrome and promised sync Stedding lacks | Shipped in 0.7.3, closed 2026-11-29 (welcome W5, patch 0015; TST-6): `kDefaultBrowserPromptSurfaces` is off. |
| S-550 | M158's launches that reach Chrome only by field trial | Shipped in 0.7.2, closed 2026-11-24: the launches in the Stable seeds of 2026-11-19 are in patch 0074, each marked with this id and checked by `DefaultsTest`; read again at 158.0.8127.89, every feature at 100% was among them but NtpMostVisitedHighDpiFavicons, taken in patch 0198. |
| S-552 | ⌃⇥ listed asleep essentials and pins, and stopping on one woke it (GitHub issue 126) | Shipped in 0.7.1, closed 2026-11-23 (switcher X1; tabs R33). |
| S-556 | Settings' Languages and the live-caption menu asked Google for Translate's language list | Shipped in 0.7.1, closed 2026-11-23 (a patch of its own; `docs/PRIVACY.md`; `TranslateLanguageListTest.NoFetchWithoutAnApiKey`): never asked for without an API key. |
| S-557 | Collapse All Folders and Expand All Folders in a folder's own menu (discussion 128) | Shipped in 0.7.1, closed 2026-11-23 (folders F30; menus M7): named for what ⇧⌘E (Ctrl+Shift+E) would do. |
| S-555 | The other Spaces' icons were too faint | Shipped in 0.7.1, closed 2026-11-23 (spaces B11): they grey at 50%, option A of four renders. |
| S-553 | Switching Spaces did not keep each Space's list scroll | Shipped in 0.7.1, closed 2026-11-23 (spaces B48). |
| S-554 | A Space switch read as one Space taken away and another popping up | Shipped in 0.7.1, closed 2026-11-23 (spaces B32, B35, B37): the new list pushes the old out in 260 ms, the title row with it (decided 2026-11-22, and approved from its frames). |
| S-551 | On the Mac, ⌃ shortcuts did nothing under a non-Latin keyboard layout | Shipped in 0.7.1, closed 2026-11-23 (shortcuts; tabs R29; `GlobalKeyboardShortcuts.AControlChordUnderANonLatinLayoutMatchesByItsKey`): such a chord matches by the key's place. |
| S-548 | The Spaces you are not in stand back further in the switcher (GitHub issue 122) | Shipped in 0.7.0, closed 2026-11-20 (patch 0194; spaces B11, B38): the other Spaces' icons grey at 35%, the look picked from four renders. |
| S-547 | ⌃⇥ changes the tab only when ⌃ is let go (GitHub issue 123) | Shipped in 0.7.0, closed 2026-11-20 (patch 0193; switcher X2, X3; TST-9). |
| S-358 | Sparkle 2.10.1 | Shipped in 0.7.0, closed 2026-11-20: pinned by its archive's digest in `tooling/fetch-sparkle`; the update from 0.6.1 (Sparkle 2.10.0) passed. |
| S-549 | A download started just before leaving a full-screen window flew and rang on the next Space | Shipped in 0.6.1, closed 2026-11-19 (patch 0123). |
| S-546 | A new window of a profile with hundreds of pins opens slowly | Shipped in 0.6.1, closed 2026-11-19 (patch 0190): other Spaces load one at a time (`PinsEveryWindowTest.ANewWindowWithManyPinsOpensSoon`, at 443 records). |
| S-545 | With many Spaces the Space chips sit nearer the "+" than the downloads button | Shipped in 0.6.1, closed 2026-11-19 (patch 0104): the chips centre within 1 DIP. |
| S-496 | A tab of a pin made asleep in another window, and a live folder's row, drew the generic globe | Shipped in 0.6.1, closed 2026-11-19 (patch 0190): history's icon shows until it loads. |
| S-422 | Where someone from Arc looks | Built 2026-11-05 (patches 0135–0139), closed 2026-11-18: one routes list in Settings, "Route sites here…" on the Space menu, Arc's words as search terms, an after-import page, Arc's routes imported. |
| S-126 | Routing's second pass | Built with S-422 (patch 0136), closed 2026-11-18: "Route sites here…" and "Sort open tabs by these rules now"; routing D5 is closed by D12–D16. |
| S-477 | How a Space's session shows (GitHub issue 99) | Shipped in 0.5.0, closed 2026-11-18 (patch 0182): a line and disc in the session's colour, and new words in menus, Settings and the command bar. |
| S-464 | Mac browser tests leave windows in WindowServer until the person logs out | Done 2026-11-11, closed 2026-11-18 (trap 147): `tooling/dev` refuses a Mac browser leg over 12,000 windows and names the largest owners when a run leaves over 500; a full `mac-checks` leg left 3, under the row's 100. |
| S-278 | The pin moves to Chrome 157 | Released 2026-10-28 in 0.4.0 beta 1 on M157's stable cut (trap 134), then to 157.0.8103.79; closed 2026-11-18. The next move is S-335. |
| S-543 | The address row's menu button sat 1 DIP past the row, under the corner buttons | Fixed 2026-11-17 for 0.6.0 (patch 0113, its test in 0193). |
| S-534 | Two browser tests crashed at shutdown on the DCHECK build: "StoragePartitionMap is not shut down properly" | Fixed 2026-11-16 for 0.6.0 (patch 0182). |
| S-542 | Compact mode hides the title bar too (GitHub issue 120) | Built 2026-11-16 for 0.6.0 (PLAN.md decision 24; patch 0193; toolbar T64, settings T75, sidebar Y54): an optional setting. Unbuilt on the Mac. |
| S-540 | The window's corner buttons showed over the page's corner (GitHub issues 118, 119) | Built 2026-11-16 for 0.6.0 (PLAN.md decision 24; patch 0126, its test in 0157; sidebar Y54): on Windows they show only from a strip along the top edge. |
| S-541 | Closing a Space's last tab woke an unopened essential (GitHub issue 121) | Built 2026-11-16 for 0.6.0, option B (PLAN.md decision 24; patch 0124; tabs R37, R34, R5, R66, spaces B3, B4): only an awake pin or essential shows, else the Space's page. |
| S-533 | An unzipped Safari export's bookmarks page could be read past its 32 MB limit | Fixed 2026-11-16 for 0.6.0 (patch 0097; import I35). |
| S-532 | Undo on a routed tab's notice could file here a tab an extension had moved away | Fixed 2026-11-16 for 0.6.0 (patch 0182; routing D4), as S-338 for a drop. |
| S-531 | A host-suffix route with an international domain or an unbracketed IPv6 address never matched | Fixed 2026-11-16 for 0.6.0 (patch 0066, its test in 0135; routing D8). |
| S-530 | After a fast clock was corrected, the blocker's lists waited for the fetch date it had set | Fixed 2026-11-16 for 0.6.0 (patch 0098; blocker Bk2): a next fetch past the list's expiry is brought back to it. |
| S-529 | Export Space failed for a Space with a long name | Fixed 2026-11-16 for 0.6.0 (patch 0101, its test in 0179; import I20): the name in the file's name, too long past about 220 characters, is cut to 100 bytes. |
| S-528 | A screenshot of a site with a very long host name was never saved | Fixed 2026-11-16 for 0.6.0 (patch 0057, its test in 0064; screenshot C1): the host in the file's name is cut to 100 bytes. |
| S-527 | In a narrow window with the sidebar open, the ⌃⇥ strip ran past the window's edge | Fixed 2026-11-16 for 0.6.0 (patch 0023, its test in 0127; switcher X7): never wider than the page less 16 DIP each side, as the command bar (K20). |
| S-526 | Two computers' folder moves could nest folders past five levels, breaking sync | Fixed 2026-11-16 for 0.6.0 (patch 0191; sidebar-file Sf15, Sf33): such a folder goes to the end of its Space's pinned run. |
| S-525 | A computer's name cut inside a character broke sync on every other computer | Fixed 2026-11-16 for 0.6.0 (patch 0191; sidebar-file Sf33): name fields take at most 85 characters. |
| S-524 | A sidebar past a sync file's caps was written anyway, refused everywhere, and rewritten every few seconds | Fixed 2026-11-16 for 0.6.0 (patch 0191; sidebar-file Sf31): it is not written, and Settings says the sidebar is too large. What to drop is the owner's call. |
| S-523 | With tidy names on, a download from a typed address, bookmark or dropped link took the tab's old page title | Fixed 2026-11-16 for 0.6.0 (patch 0121; sidebar-panels Pn17). |
| S-522 | Move to Trash on an old download could trash a newer download's file of the same name | Fixed 2026-11-16 for 0.6.0 (patch 0189; sidebar-panels Pn11, Pn19). |
| S-521 | ⇧⌘O in a small-window peek whose pinned tab had gone split the page with an unrelated tab | Fixed 2026-11-16 for 0.6.0 (patch 0126, its test in 0141; peek P9). |
| S-520 | A new-tab link waiting behind a small-window peek's "Leave site?" showed a blank peek after Leave | Fixed 2026-11-16 for 0.6.0 (patch 0141; peek P13); a gone page is never handed back (S-504). |
| S-519 | A link from another app arriving while a peek asked "Leave site?" opened twice | Fixed 2026-11-16 for 0.6.0 (patches 0126 and 0119; little E11, peek P13): the link waits for the answer. |
| S-518 | Turn Bookmarks into Pinned Tabs was offered for bookmarks in a folder the person had removed | Fixed 2026-11-16 for 0.6.0 (patches 0169 and 0145; import I16, I12); whether to remake such a folder is the owner's question. |
| S-517 | A computer that stopped syncing through WebDAV or S3 stayed listed, its extensions still offered | Fixed 2026-11-16 for 0.6.0 (patch 0164; sidebar-file Sf52, Sf64). |
| S-516 | Arc lists or bookmark folders nested over five deep came in as loose tabs | Fixed 2026-11-16 for 0.6.0 (patch 0145; import I3): they go into the fifth folder, in Arc's order. |
| S-515 | A notification from a shared-session site opened in the on-screen Space's session | Fixed 2026-11-16 for 0.6.0 (patches 0067 and 0072; sessions S30; Wa14). |
| S-514 | After a Space's session changed with unsaved changes, Back could show an old-session page | Fixed 2026-11-16 for 0.6.0 (patch 0182; sessions S21), as S-502 for Clear Session Data. |
| S-513 | In an own-session Space, address-bar prerenders carried the shared session's cookies | Fixed 2026-11-16 for 0.6.0 (patch 0083, its test in 0182; sessions S20, S21). |
| S-512 | Turn Bookmarks into Pinned Tabs left a folder's bookmarks as plain tabs under the Clear line | Fixed 2026-11-16 for 0.6.0 (patch 0145; import I13): a folder becomes a pinned folder. |
| S-511 | Reloading or leaving one Settings page cancelled another's sync setup | Fixed 2026-11-16 for 0.6.0 (patch 0191; sidebar-file Sf49). |
| S-510 | Back or Forward between web and browser pages did nothing in an own-session Space | Fixed 2026-11-16 for 0.6.0 (patch 0182; sessions S20). |
| S-509 | The page's top corners were square under a row with no page colour (GitHub issue 118) | Fixed 2026-11-16 for 0.6.0 (patch 0120; toolbar T16, T19, T61, splits J7). |
| S-508 | An Arc import overwrote a newer saved password and counted blocked sites as passwords | Fixed 2026-11-16 for 0.6.0 (patch 0097; import I23): through the Safari and Chromium-family imports' writer (I39). |
| S-507 | A new sync backup was deleted as it was written when five others carried a later time | Fixed 2026-11-16 for 0.6.0 (patch 0191; sidebar-file Sf35). |
| S-506 | Two computers' folder moves could make a folder its own ancestor, breaking sync | Fixed 2026-11-16 for 0.6.0 (patch 0191; sidebar-file Sf15, Sf33); nesting past five went to S-526. |
| S-505 | A message with no argument from `chrome://stedding-space` stopped the browser | Fixed 2026-11-16 for 0.6.0 (patch 0156; tabs R66): `getSpace` drops a malformed message, S-188's rule. |
| S-504 | A peek over the page closed as it first showed could crash the browser | Fixed 2026-11-16 for 0.6.0 (patch 0141; tabs R67). |
| S-503 | Turning Windows automatic updates off during a scheduled check still downloaded the installer | Fixed 2026-11-16 for 0.6.0 (patch 0078; updates Up20). |
| S-502 | Clear Session Data left the pages kept for Back signed in, live | Fixed 2026-11-16 for 0.6.0 (patch 0182; sessions S13). |
| S-501 | ⌘L sent the page's address for suggestions before a key was pressed | Fixed 2026-11-16 for 0.6.0 (patch 0115; commandbar K12). |
| S-500 | A script address pasted or dropped into ⌘L's bar ran in the page | Fixed 2026-11-16 for 0.6.0 (patch 0115; commandbar K46). |
| S-499 | A tab let go by pins in every window, then pinned again, stopped this computer's sync | Fixed 2026-11-16 for 0.6.0 (patches 0090, 0101, 0190, 0192; windows G15, G19, live-folders Lf8): every tab token, a lower-case UUID, comes from `stedding::NewTabToken`. |
| S-498 | Joining sync from Settings did nothing | Fixed 2026-11-16 for 0.6.0 (patch 0191; sidebar-file Sf9, Sf58): the handler takes three or six arguments. |
| S-495 | A third review of 0.6.0's fixes found eight faults | Fixed 2026-11-16 for 0.6.0 (patches 0179, 0190–0192; windows G13, sidebar-file Sf35, Sf60, Sf69, live-folders Lf8). |
| S-493 | Sync made a second Space when a join combined two Spaces under the other computer's id | Fixed 2026-11-16 for 0.6.0 (patches 0101, 0106, 0179; sidebar-file Sf10, Sf35). Released from 0.3.0 beta 16 to 0.5.1; its leftovers are S-494. |
| S-492 | `CommandBarKeysTest` crashed in its own wait under a parallel run | Fixed 2026-11-16 for 0.6.0, in the tests. |
| S-489 | The download toast's menu: Move to Trash and Remove from List (GitHub discussion 116) | Built 2026-11-14, released in 0.5.1 (patch 0189; sidebar-panels Pn19); Move to Recycle Bin on Windows. The patch also fixed a crash at the bubble's Move to Trash. |
| S-488 | Shift-click on any link opens a peek (GitHub discussion 115) | Built 2026-11-14, released in 0.5.1 (patch 0188; peek P27, settings T63): `target=_blank` links too; "Shift-click a link to peek at it" is on by default. |
| S-487 | The address row kept a page's declared colour that the page never showed | Fixed 2026-11-14, released in 0.5.1 (patch 0160; toolbar T63): a declared colour is taken only where a third of the page's top edge shows it. |
| S-486 | On the Mac, a right-click on a link or tab ended 0.5.0 when another Space had its own session | Fixed 2026-11-14, released in 0.5.1 (patch 0182; sessions S32, menus M1, M14): S-477's session disc is an `NSImage` now. |
| S-480 | On Windows the sidebar list sometimes never scrolled to a row made active | Fixed 2026-11-14 for 0.5.0 (sidebar Y58; the sidebar-on-the-right patch). |
| S-484 | The sidebar expanded on hover or slid in ignored its set width (GitHub discussion 117) | Fixed 2026-11-14 for 0.5.0 (sidebar Y57; the patch that hides the sidebar completely): it takes the open sidebar's width, not Chromium's 352 DIP. |
| S-483 | Past four Spaces the rail's Space dots took a column, 18 DIP a dot | Built 2026-11-13 for 0.5.0 (patch 0187; sidebar Y56), as chosen from renders. |
| S-481 | The WebDAV sync restart tests shared one port and failed together on Windows | Fixed 2026-11-13 (the WebDAV and S3 patch): each test's port comes from its name, the same across its PRE_ steps, between 40001 and 49000, below Windows' dynamic ports. |
| S-482 | A renamed pin lost its name through a sidebar file Stedding wrote (GitHub issue 114) | Fixed 2026-11-13 (import I3, I18): the name is the item's `title`, as in Arc's file, beside `savedTitle`. Older exports hold it as the page's title. |
| S-159 | Archive clock, scope and page | Closed 2026-11-13 (patch 0184; archive A1, A9, A17): the audit's list was done or decided, Clear archive emptying the whole list by design. |
| S-471 | In macOS full screen the address row started 8 DIP left of the page under it | Fixed 2026-11-13 (patch 0120; toolbar T32): the overlay's bar (S-454's code) starts at the page card, not `MultiContentsView`'s edge. |
| S-476 | Under a peek, an extension's button showed the pinned tab's state (GitHub issue 102) | Fixed 2026-11-13, as decided (patch 0176; peek P26). |
| S-475 | No keyboard way to bookmark, and a welcome that needed the pointer (GitHub issue 112) | Built 2026-11-13 (patches 0057, 0087; commandbar K44, shortcuts Z25, welcome W21). |
| S-473 | In a peek, an extension's popup-less click and keys still named the pinned tab | Fixed 2026-11-13 (patch 0176; peek P26), left from S-469: `action.onClicked`, `commands.onCommand` and their activeTab grant act on the peek; the button's state is S-476. |
| S-474 | On Windows a rename ended by a key sometimes left the keys on a sidebar row | Fixed 2026-11-13 (patch 0103; tabs R14). |
| S-472 | On Windows a passkey check pending at shutdown crashed the quitting browser | Fixed 2026-11-12 (patch 0180): Chromium's `CredentialPresenceCacher` observes the profile now. Chromium 158 has the same code. |
| S-469 | Password managers acted on the pinned tab, not its peek (GitHub issue 102) | Fixed 2026-11-12, as decided (patch 0176; peek P24–P26): an open peek is the active tab to extensions (`scripting.executeScript` included). Toolbar clicks: S-473. |
| S-470 | Copy Link on a split's empty "Choose a tab" pane copied an internal address | Fixed 2026-11-12 (patches 0057, 0123; copy-link L9). |
| S-468 | The address row turned grey when a page dimmed itself under a dialog (GitHub issue 101) | Fixed 2026-11-11, released in 0.4.0 beta 18 (patch 0160; toolbar T62): as decided, an evenly darker reading is not taken. |
| S-467 | The close toast's Undo read as a group, not a button, on the Mac | Fixed 2026-11-11, released in 0.4.0 beta 18 (patch 0124; tabs R25). |
| S-341 | Two first launches can delete a moved profile | Fixed in the series (`chrome/common/chrome_paths_mac.mm`), checked 2026-11-11 with S-272: a lock is held from the first look to the rename. |
| S-340 | A pin's Leave-site question can wedge closing and quitting | Fixed in the series (pins H3, H4), checked 2026-11-11 with S-272. |
| S-272 | Spaces that share one session (GitHub issues 8 and 99) | Done 2026-11-11 (patches 0177–0179; ADR 0034; sessions S37–S52): a session is wiped only when no Space names it. |
| S-466 | `ScreenshotCaptureTest.AFailedCaptureSaysSo` timed out once in a Windows sweep | Not reproduced 2026-11-11 (screenshot C10); found 2026-11-24 in 0.7.2's Windows ASan runs: the test now waits for the reloaded tab's first frame. |
| S-461 | A dragged row's copy went while the button was held, on Windows | Fixed 2026-11-11 (pins H27), in the tests: two drag tests run in the serial leg (trap 88). |
| S-92 | Child tabs, the rest | Closed 2026-11-10 (tabs R57, R60; patch 0173), built 2026-11-07. |
| S-157 | Little windows, the rest | Closed 2026-11-10 (little E13, shortcuts Z24; patch 0170), built 2026-11-07: ⌘D bookmarks in a private window. |
| S-93 | Peek, the leftovers | Closed 2026-11-10 (peek P22, P23). |
| S-463 | A Space switch's slide failed alone on the PC | Fixed 2026-11-10 (patch 0158; spaces B32), in the test. |
| S-462 | The bookmarks bar kept the window's colour under a row in the page's (GitHub issue 98) | Fixed 2026-11-10, released in 0.4.0 beta 17 (patch 0120; toolbar T61). |
| S-456 | Two Windows browser tests failed on the PC, with or without the change in hand | Fixed 2026-11-09 (little E12, archive A1): a restored little window keeps its bounds; the other was the tests' timing. |
| S-457 | History offered Google sync and a sign-in for other devices' tabs | Fixed 2026-11-09 (privacy Q16, Q18): hidden without browser sign-in; `chrome://history/syncedTabs` opens history. |
| S-459 | `TabDropTest.RailDropsJoinTheFolderAndMoveToTheChip` failed on the PC's DCHECK and ASan builds at 150% | Fixed 2026-11-10 (spaces B12), in the test. |
| S-460 | On the Mac's DCHECK build a page's full screen stopped at a check | Fixed 2026-11-10 (sidebar Y17), after S-454. |
| S-452 | The first computer got copies of every pin and essential once the second was used (GitHub issue 89) | Fixed 2026-11-09 (sidebar-file Sf2). |
| S-454 | In macOS full screen the traffic lights had a strip of their own above the row | Fixed 2026-11-09, as decided (sidebar Y17): with the row always shown, the overlay is the title bar's row. |
| S-453 | On the Mac the traffic lights drew over the page with sidebar and row hidden (GitHub issue 93) | Fixed 2026-11-09, as decided (sidebar Y55): they hide until the pointer rests at the top. |
| S-449 | Sync between two computers showed every pin twice (GitHub issue 89) | Fixed 2026-11-08 (sidebar-file Sf10, Sf23): a join pairs never-named Spaces by name. Earlier copies stay until the extra Space is deleted by hand. |
| S-451 | The peek's card had no motion (GitHub issue 91) | Done 2026-11-08 (motion O10, peek P20): a 160 ms fade under "Animate the sidebar and overlays", with no setting of its own, as decided. |
| S-446 | A pin closed came back after the next close (GitHub issue 85) | Fixed 2026-11-07 (tabs R33). |
| S-447 | Copy Link over a peek copied the pinned tab (GitHub issue 86) | Fixed 2026-11-07 (copy-link L8, peek P20). |
| S-448 | ⌘Q could quit at once only from a menu people did not find (GitHub issue 88) | Done 2026-11-07 (settings T60): "Hold ⌘Q to quit", the same switch as Warn Before Quitting. |
| S-127 | The command bar's two partial rows | Done 2026-11-07 (commandbar K12, tabs R22): a click on the address edits in place, K12's decision unless the owner wants Arc's way. |
| S-251 | Tabs given on the command line sometimes never load | Fixed in patches 0077 (http) and 0148 (https) (tabs R46): certificates are not verified twice, and a network time within 45 seconds of the clock is not passed on. |
| S-443 | `accounts.google.com/ListAccounts` seen once in a browser test | A fault of the test (privacy Q12): `DrmNoticeTest` runs with sign-in off now. |
| S-435 | A quit during a pin's Leave-site question was lost on the Mac | Not a fault of Stedding, 2026-11-06 (pins H3): no Mac app quits while a dialog is up. |
| S-438 | Smaller things seen on the real builds of 0.4.0 beta 11 | Settled (tabs R14, peek P20): rename keys fixed in patch 0161; the quit is S-435; the rest was load or the system. |
| S-434 | An address typed on a Space's own page got no row | Fixed in patch 0156 (tabs R66). |
| S-437 | The DRM notice was cut short in a narrow window and held back by another bar | Fixed in patch 0162, closed 2026-11-06 (drm-notice Dn1): "Stedding can't play this site's DRM video yet.", and it takes priority. |
| S-423 | The lit circle behind the shield and the moon was too big and too bright | Fixed in patches 0132 and 0160, closed 2026-11-06 (toolbar): 21 DIP in the 32 DIP row, from 26, and dimmer. |
| S-440 | Raising a Space's name during a layout stopped the browser | Fixed in patch 0158, closed 2026-11-06 (spaces): the name is raised a turn later. |
| S-424 | A selected folder touched the selected tab under it | Built 2026-11-05 in patch 0133 (folders): 2 DIP between a folder's rows. |
| S-425 | A folder's − button (GitHub issue 78) | Built 2026-11-05 in patch 0134 (folders F43–F46), as approved. |
| S-429 | A crash when a tab with a dialog came to the front (GitHub issue 82) | Fixed in patch 0141 (tabs R67). What closed the dialog, likely the peek, is unknown. |
| S-430 | Space ended a rename of a pin that was not on screen (GitHub issue 81) | Fixed in patch 0142 (tabs R14). |
| S-326 | A little window came back as a plain popup | Closed on 0.4.0 beta 11 (little E1, E8). |
| S-336 | A double-click starting off the sidebar's edge might reset the width | Done 2026-11-05 in patch 0130 (sidebar Y22). No reset was ever reported. |
| S-162 | The routes editor | Done 2026-11-05 in patch 0129 (routing D5): a deleted Space's rules go with it. The second pass is S-126. |
| S-376 | Permission prompts in a peek over the page | Built in patch 0151 (peek P20). A `<permission>` element in a peek still gets no prompt. |
| S-402 | A site's device picker never opened (GitHub issue 73) | Done 2026-11-04 (spaces B47): it failed only in an own-session Space, whose jar now counts as the profile's default storage partition. Confirmed by the reporter. |
| S-420 | A stalled update download ended in an error with no way to try again | Fixed for the release after 0.4.0 beta 10 (updates Up5, Up25): three tries in all. |
| S-416 | On Windows a second window's corner buttons never showed (GitHub issue 45, a comment on beta 8) | Done 2026-11-04 (sidebar Y54). |
| S-417 | Links from other apps as a peek (GitHub issue 74) | Done 2026-11-04 (little E11, settings T54), as decided: "Open links from other apps as a peek", off by default. |
| S-418 | Which pins a collapsed folder keeps out (GitHub issue 78) | Done 2026-11-04 (folders F3, settings T55), as decided: only the selected pins stay out, or with a setting, off by default, every awake pin. |
| S-414 | Back, Forward and Reload in the site panel when the sidebar's top line drops them (GitHub issue 45, a comment on beta 8) | Done 2026-11-04 (sidebar Y51, site-controls Si15). |
| S-415 | Sidebar icons a pixel off their hover circles on Windows (GitHub issue 45, a comment on beta 8) | Done 2026-11-04 (sidebar Y51). 18 DIP icons still land half a pixel off at 125% and 175%. |
| S-419 | A new window on Windows opened too close to the one it came from | Done 2026-11-04 (windows G11): a new window steps 22 DIP clear, where Chromium stepped 10. |
| S-408 | An empty Space showed a New Tab row, and an extension's tab group a chip on the New Tab page | Shipped in 0.4.0 beta 9 (patches 0124, 0125; tabs R66, new-tab N9): "Show tab groups" on the bookmarks bar starts off. |
| S-409 | A pinned folder could not be collapsed (GitHub issue 76) | Shipped in 0.4.0 beta 9 (patches 0124, 0125; folders F3). |
| S-410 | The peek settings seemed not to apply (GitHub issue 74) | Shipped in 0.4.0 beta 9 (patches 0124, 0125; settings T3, T46): it was a little window, which they never change; the settings say so now. |
| S-411 | Open Link in Space (GitHub issue 75) | Shipped in 0.4.0 beta 9 (patches 0124, 0125; menus M14, spaces B46). |
| S-412 | Pinned extensions never showed in the sidebar's address field (GitHub issue 45, a comment on beta 8) | Shipped in 0.4.0 beta 9 (patches 0124, 0125; sidebar Y49, Y51). The comment's other points are S-414 and S-415. |
| S-413 | Chromium's Install chip in the toolbar's address field | Shipped in 0.4.0 beta 9 (patches 0124, 0125; site-controls Si14): the chip is gone; Install as an app is in the site panel (S-403). |
| S-407 | The little window is too small | Closed 2026-11-04, 0.4.0 beta 8 (patch 0122; little E1): four fifths of the window under it. |
| S-406 | An important update is shown as one | Closed 2026-11-04, 0.4.0 beta 8 (patch 0121; updates Up23, Up24): never forced. No release had been marked important. |
| S-405 | Main and side releases | Closed 2026-11-04, 0.4.0 beta 8 (ADR 0031; `tooling/publish-side`). No side release had been published then. |
| S-403 | Issue 45 after beta 7: the sidebar's top line | Closed 2026-11-04, 0.4.0 beta 8 (patch 0119; sidebar Y48–Y54, site-controls Si14). |
| S-401 | Launching with `--incognito` crashes at startup | Closed 2026-11-04, 0.4.0 beta 8 (patch 0119; windows G10). |
| S-400 | The download's animation is easy to miss | Closed 2026-11-04, 0.4.0 beta 8 (patch 0123; sidebar-panels Pn18): a 48 DIP chip, chosen by the maintainers, as asked. |
| S-398 | Tidy names for pinned tabs and downloads, as local rules | Closed 2026-11-04, 0.4.0 beta 8 (patch 0121; tabs R65, sidebar-panels Pn17, settings T52, T53). |
| S-396 | A Space with no row awake shows no page (GitHub issue 72) | Closed 2026-11-04, 0.4.0 beta 8 (patch 0123; tabs R66): `chrome://stedding-space`, version A of the mockups. |
| S-392 | The top row beside the camera housing | Closed 2026-11-04, 0.4.0 beta 8 (patch 0120; toolbar T55–T59, settings T51), off by default. |
| S-397 | A tab opened in the background is the next one ⌃⇥ reaches (GitHub issue 71) | Closed 2026-11-03, 0.4.0 beta 7 (patch 0119; switcher X6, settings T50), on by default. |
| S-390 | The sidebar's width across a real update (GitHub issue 65) | Closed 2026-11-03, 0.4.0 beta 7: a 300 DIP sidebar kept its width from beta 6 to beta 7 on Windows. |
| S-377 | An edge round the peek over the page | Closed 2026-11-02, after 0.4.0 beta 6 (peek P21, settings T47): the frosted rim was chosen from four styles; a soft glow or none is a setting. |
| S-378 | The address in the sidebar in macOS full screen | Closed 2026-11-02, after 0.4.0 beta 6 (toolbar T8, T10, T32). |
| S-379 | "Address field" defaults to wide and centred | Closed 2026-11-02, after 0.4.0 beta 6 (toolbar T48, PLAN.md decision 19). |
| S-380 | Chips in the address row sit off centre | Closed 2026-11-02, after 0.4.0 beta 6 (toolbar T52). |
| S-381 | Pinned tabs whose title starts with "/" | Closed 2026-11-02, after 0.4.0 beta 6 (pins H28): the slash follows the drift setting, off by default. |
| S-382 | "Mark pinned tabs that left their page" | Closed 2026-11-02, after 0.4.0 beta 6 (pins H12, settings): now "Show when a pinned tab leaves its page". |
| S-383 | The Undo after closing tabs | Closed 2026-11-02, after 0.4.0 beta 6 (toolbar T53). |
| S-384 | Spaces in settings | Closed 2026-11-02, after 0.4.0 beta 6 (settings T48). |
| S-385 | A full collapse slides the sidebar out | Closed 2026-11-02, after 0.4.0 beta 6 (sidebar Y50). |
| S-386 | The wheel in a sidebar shown at the edge | Closed 2026-11-02, not reproduced; a toggle laid out on the traffic lights' row was fixed (sidebar Y52). |
| S-387 | Privacy choices in the welcome flow | Closed 2026-11-02, after 0.4.0 beta 6 (welcome W19, PLAN.md decision 20): link cleaning is off by default. |
| S-388 | "Ad topics, site-suggested ads and ad measurement" | Closed 2026-11-02, after 0.4.0 beta 6 (settings T49). |
| S-389 | Folder icons and even gaps (GitHub issue 68) | Closed 2026-11-02, after 0.4.0 beta 6 (folders F41, F42). The icon in the sidebar file and sync is S-393. |
| S-391 | The address in the sidebar, version B (GitHub issue 45) | Closed 2026-11-02, after 0.4.0 beta 6 (sidebar Y51, Y53, site-controls Si13): the reporter's version B. |
| S-360 | Peek attached to its tab, as Arc's (GitHub issue 62) | Closed 2026-11-02, 0.4.0 beta 6 (patch 0119; peek P20, settings T46): "Over the page", the default, or "In a small window". Prompts in it are S-376. |
| S-359 | Three sidebar ideas from GitHub issue 45 | Closed 2026-11-01, 0.4.0 beta 5 (patches 0116 to 0118), as decided: Show a hidden sidebar, Sidebar animation and hover delays (settings T11, T37, T38); the address in the sidebar and Essentials per row (sidebar Y33, Y46); an Appearance card (settings T41–T43). |
| S-327 | Copy Link's check mark lasts about a tenth of a second | Closed 2026-11-01, not a fault (copy-link L7; `docs/HANDOFF.md` trap 142): it lasts 1.5 seconds; the stills were taken late. |
| S-370 | In a narrow Windows window a split's address field ran across both panes | Closed 2026-11-01, kept as the better look (toolbar T49): it spans both panes at about 1040 pixels wide, and sits over the active one from about 1300. |
| S-361 | Favicons in the command bar's rows (GitHub issue 58) | Closed 2026-11-01, 0.4.0 beta 5 (patch 0115; commandbar K38). |
| S-357 | In a centred address field the buttons at its end did not respond on Windows (GitHub issue 14) | Closed 2026-10-31, 0.4.0 beta 3 (patch 0113). |
| S-364 | In a side-by-side split the address field spanned both panes (GitHub issue 14) | Closed 2026-10-31, 0.4.0 beta 3 (patch 0113). A window about 1040 pixels wide is S-370. |
| S-334 | `AddressBandTest.TheAddressKeepsItsPlaceWhenEdited` and three more timed out on Windows beside other tests | Closed 2026-10-31: the four run in the Windows serial leg (`tooling/dev`). |
| S-365 | `CertificateReportsTest.NoCertificateIsReported` failed once in the Mac sweep | Closed 2026-10-31, the test's own race (patch 0074): it waits for a late `/favicon.ico` report. No report went out before the switch. |
| S-366 | `MotionFramesTest.HiddenOmniboxPopupsFollowTheSidebarOnceAMotion` is flaky on the Mac | Closed 2026-10-31, the test's own count (patch 0077). |
| S-367 | `WelcomeFirstRunTest.TheFlowOpensOnceAndNotAfterFinish` failed once on Windows | Closed 2026-10-31, the test's own choice of window (patch 0104): it reads the first tabbed window, not `browser()`. |
| S-369 | Windows browser tests that fail four at a time and pass alone | Closed 2026-10-31 (`tooling/dev`): six moved to the Windows serial leg, which runs two at a time. |
| S-355 | ⇧⌘T does not reopen a closed little window | Closed 2026-10-30, declined: a little window is meant to be thrown away, and Chromium records no closed popup (S-354). |
| S-362 | Manifest V2 extensions (GitHub issue 59) | Closed 2026-10-30, declined for now: Chromium 157 still has the code, but turning it back on would be a patch every Chromium update could break, kept for one kind of extension. `docs/FAQ.md` points to uBlock Origin Lite and the built-in blocker. |
| S-363 | Duplicate in the short tab menu (GitHub issue 63) | Closed 2026-10-30, after 0.4.0 beta 2 (patch 0110; tabs R64, menus M1): a copy of an essential or Space pin is a plain tab (as decided). |
| S-356 | A slept pin stayed listed in a collapsed folder (GitHub issue 35) | Closed 2026-10-29, after 0.4.0 beta 2 (patch 0112; folders F3). |
| S-329 | Peek from any tab, and a link straight into a split | Asked 2026-10-27 (merged 2026-12-04). Built since: Shift-click on any link peeks from any tab (peek P27) and Option-click opens a link in split view (splits J19, settings T77). |
| S-330 | Translation on this computer | Asked 2026-10-27 (merged 2026-12-04). Done as S-577: Chromium's Translate over its on-device translator, nothing sent to Google (0.7.4 onward; ADR 0038). |
| S-352 | An extension's keyword in the command bar is not handed to the extension | Closed 2026-10-29 (patch 0109; commandbar K18): through `chrome.omnibox.onInputEntered`. |
| S-354 | A little window brought back with ⇧⌘T comes back as a plain popup | Not reproduced 2026-10-29: a popup leaves no entry for ⇧⌘T. Whether it should is S-355, for the owner. |
| S-309 | Docs brought up to date and trimmed | Done 2026-10-28 (`docs/PROJECT-LOG.md`, 2026-10-28). |
| S-304 | A pinned tab in a folder stays listed while it is open (issue 35) | Built 2026-10-28 as decided (folders F3, patch 0112). |
| S-332 | A pinned tab's x removes it, after asking (issue 50) | Released 2026-10-28 in 0.3.0 beta 22. Patch 0110 (pins H29) then put a minus on every awake pin, an x once asleep. |
| S-316 | Sidebar row text shifted when a page's colour arrived | Fixed in patch 0105 (`SteddingColorMixerTest.APagesColourLeavesTheRowsTextAlone`); closed 2026-10-28. |
| S-313 | Settings › Stedding reorganised | Built in patch 0109 (settings T13): a card for each group; closed 2026-10-28. |
| S-312 | Sync through a folder says what to pick (issue 38's follow-up) | Built in patch 0106 (sidebar-file Sf42), released in 0.3.0 beta 18. |
| S-311 | The command bar's rows show the pointer | Built in patch 0105 (commandbar K37); closed 2026-10-28. |
| S-310 | A neutral palette, no amber | Built in patch 0105: the Space colour on the sidebar's ground, a slate scale elsewhere; closed 2026-10-28. |
| S-308 | Peek, explained | Built in patch 0106 (peek P19), released in 0.3.0 beta 18. |
| S-307 | A read-only review of all code and tests (2026-10-26) | Done 2026-10-26; its open findings are S-314 and S-315, the rest landed in patches 0105, 0106, 0108 and 0109. |
| S-256 | The pin moves to Chrome 156's stable release | Done 2026-10-21 (156.0.8078.48, first shipped in 0.3.0 beta 1); later 157.0.8103.31 (S-278). |
| S-106 | An ASan run of patches 0058 to 0063 | Covered by the later clean `win-asan` run on patch 0071; closed 2026-10-28. |
| S-99 | Space colours and icons, freely chosen | Built: spaces B41 to B44; closed 2026-10-28. |
| S-89 | Clean links on every page opened | Built in patch 0089 (clean-links Cl1 to Cl14), released in 0.3.0 beta 16. |
| S-321 | Numbered Space keys on ⌘ (issue 13) | Released 2026-10-28 in 0.3.0 beta 22 (shortcuts Z23, patch 0100). |
| S-325 | Copy Link in the little window (issue 48) | Released 2026-10-28 in 0.3.0 beta 22 (copy-link L7, little E8, patch 0083). |
| S-324 | ⌘T on a folder’s last tab joined the folder | Fixed 2026-10-27 in patch 0057 (folders F25). |
| S-322 | Crash after ⌘Y, then ⌘S (issue 44) | Fixed 2026-10-27 (sidebar-panels Pn4). |
| S-319 | Two Peek findings from the fifth review | Closed 2026-10-26: a key ends a held press (peek P18, patch 0102); Open as Tab follows P7. |
| S-305 | Hide a drifted pin’s dot and reset (issue 36) | Built 2026-10-26, off by default (pins H28, settings T36). The menu’s Reset stays. |
| S-317 | Which row a pin’s ⌘W and Sleep Tab show | Decided 2026-10-26: the row a close would (pins H3, tabs R5). |
| S-301 | A close skipped the essential (issue 30) | Changed 2026-10-24 (tabs R33): the essential used last can come back. |
| S-298 | A link from an essential shoved the pins (issue 29) | Fixed 2026-10-24 in patch 0070 (pins H14). |
| S-299 | No drop on the first row under Clear (issue 26) | Fixed 2026-10-24 in patch 0083 (tabs R63). |
| S-300 | No drop between a folder’s rows (issue 27) | Fixed 2026-10-24 in patch 0083 (folders F40). |
| S-81 | Import from Arc on Windows | Shipped in 0.3.0 beta 13 (import I27); seen on Arc for Windows, 2026-10-24. |
| S-296 | Google Pay used the shared session (issue 25) | Fixed 2026-10-24 in patch 0067 (sessions S36): an own session is offered no payment app. |
| S-289 | Animated drag into the essentials (issue 16) | Built 2026-10-24 in patch 0086 (pins H27). |
| S-292 | The restore bar’s close did nothing (issue 24) | Fixed 2026-10-24 (sidebar Y29). |
| S-293 | The address field changed width (issue 14) | Fixed 2026-10-24 (toolbar T34). |
| S-294 | The site chip looked hovered at rest | Fixed 2026-10-24 (toolbar T44). |
| S-295 | The “Not Secure” icon sat low | Fixed 2026-10-24 (toolbar T44). |
| S-290 | A tab drag moved the address row with it | Fixed 2026-10-24 (tabs R61). |
| S-287 | The top essentials row moved the window (issue 23) | Fixed 2026-10-23 in patch 0077 (sidebar Y29), released in 0.3.0 beta 11. |
| S-275 | The address jumped left on focus (issue 14) | Fixed 2026-10-23 in patch 0078 (toolbar T18), released in 0.3.0 beta 11. |
| S-285 | A press to drag opened the tab first | Fixed 2026-10-23 (tabs R61, splits J10), released in 0.3.0 beta 11. |
| S-288 | New tabs at the top of the list (issue 22) | Built 2026-10-23 in patch 0087, off by default (tabs R62, settings T30), released in 0.3.0 beta 11. |
| S-281 | A pinned-run drag test tore the tab off | Fixed 2026-10-23 in the tests (patch 0077). |
| S-280 | A chip test timed out under AddressSanitizer | Fixed 2026-10-23 in the test (patch 0079), in 0.3.0 beta 10. |
| S-277 | Drag a tab into the essentials and out (issue 16) | Built 2026-10-22 in patch 0086 (pins H27). |
| S-276 | Essentials shrink as more are added (issue 15) | Built 2026-10-22 in patch 0085 (sidebar Y33): up to four, then two rows. |
| S-274 | Every new Space can have its own session (issue 8) | Built 2026-10-22 in patch 0084, off by default (sessions S35, settings T29). |
| S-273 | Copy Link kept its hover after a click (issue 11) | Fixed 2026-10-22 in patch 0083 (copy-link L7). |
| S-271 | A drop among pins unpinned the last pin | Fixed 2026-10-22 in patch 0083 (pins H14). |
| S-269 | A tab group crashed with animations off | Fixed 2026-10-22 in patch 0071 (spaces B33). |
| S-268 | A hover state on the New Tab row (issue 12) | Built 2026-10-22 in patch 0083 (sidebar Y32). |
| S-259 | A Copy Link button in the address field (issue 11) | Built 2026-10-22 in patch 0083 (copy-link L7, settings T28), on by default. |
| S-260 | A held drag onto a Space chip switches | Built 2026-10-22 in patch 0083 (spaces B12): after half a second. |
| S-261 | A folder dragged into another folder | Built 2026-10-22 in patch 0083 (folders F38, F39). |
| S-262 | The tab list ended against the sidebar’s edge | Built 2026-10-22 in patch 0083 (sidebar Y30): it scrolls half its height past the end. |
| S-263 | A pin sent home kept the last page’s title | Fixed 2026-10-22 in patch 0083 (pins H1, H3). |
| S-264 | A link’s tab sat a level to the right | Changed 2026-10-22 in patch 0083 (settings T26, tabs R57): nesting is off by default. |
| S-265 | Every folder looked grey | Fixed 2026-10-22 in patch 0083 (tabs R7, folders F12). |
| S-266 | A link from a nested pinned folder unpinned it | Fixed 2026-10-22 in patch 0083 (folders F38). |
| S-267 | Memory, CPU and network in the hover card | Built 2026-10-22 in patch 0083 (pins H25): after 2 seconds. |
| S-230 | The command bar listed an open tab as archived | Done 2026-10-20 in patch 0072 (archive A13), in 0.3.0 beta 2. |
| S-220 | A test left a profile in the real data folder | Fixed 2026-10-19 in patch 0072: tests use a temporary data folder, and tooling/dev warns. |
| S-254 | Essentials per Space (issue 8) | Built 2026-10-22 in patch 0083 (ADR 0028, spaces B6): an own session has its own essentials. |
| S-252 | A drag test read the machine’s real pointer | Closed 2026-10-22 in patch 0077. |
| S-253 | Turning vertical tabs on as a drag ended crashed | Fixed 2026-10-21 in patch 0077, in 0.3.0 beta 2. |
| S-104 | Hidden address-row controls in the command bar | Built 2026-10-20 in patch 0075 (toolbar T39, T40, commandbar K31–K33). |
| S-110 | At launch, only the selected tab loads | Built 2026-10-20 in patch 0075 (tabs R45–R48, settings T22). |
| S-111 | Tabs sleep on a timer and under memory pressure | Built 2026-10-20 in patch 0075 (tabs R39–R44, settings T21). |
| S-112 | Which tab is selected after a close | Settled 2026-10-22 (tabs R33): the row used last, while it is in view. |
| S-113 | Make a split by dropping a tab on the page | Built 2026-10-20 (splits J10–J15, issue 7). |
| S-115 | A picture of the page in the hover card | Built 2026-10-20 in patch 0075 (pins H19–H23): in memory only. |
| S-214 | A label painted on a layer that was not opaque | Fixed 2026-10-18 (folders F36, spaces B17), in 0.2.0 beta 20. |
| S-144 | Badges hide, and one list for ⌘1–9 | Fixed 2026-10-18 (tabs R10, R11); chord chips widened 2026-10-20 (patch 0072). |
| S-143 | A slept row lost its dim, and hover rebuilt it | Fixed 2026-10-18 (tabs R4, R7); a false hover 2026-10-20 (patch 0072). |
| S-222 | Deleting a Space another window showed stopped the browser | Fixed 2026-10-18 (spaces B5), in 0.2.0 beta 20. |
| S-139 | Move to Space on a tab inside a folder | Fixed 2026-10-18 (folders F37). |
| S-223 | A one-pixel line under the address row in full screen | Fixed 2026-10-18 (toolbar T32), in 0.2.0 beta 20. |
| S-224 | The Clear line sat under the traffic lights | Fixed 2026-10-18 (sidebar Y17). |
| S-229 | A restored tab’s row lost its title | Fixed 2026-10-19 in patch 0072 (tabs R31), in 0.2.0 beta 20. |
| S-232 | A rail drop on a folder glyph landed after it | Fixed 2026-10-19 in patch 0072, in 0.2.0 beta 20. |
| S-149 | Rename in the title row and on the rail | Done 2026-10-18 (spaces B16). |
| S-250 | Mac checks: a dangling tab pointer, two slow tests | Fixed 2026-10-20 in patch 0071. |
| S-236 | Chrome’s launched defaults that Stedding lacked | Done 2026-10-20 in patch 0074. TcpPortRandomizationMac left off; its fix was not in that pin. |
| S-237 | Certificate Transparency enforcement | Done 2026-10-20 in patch 0074 (docs/PRIVACY.md): enforced, audit reports off. |
| S-240 | Read Chrome’s field trials at every pin move | Done 2026-10-19: tooling/field-trials, a standing step (docs/AGENT-LOOP.md). |
| S-71 | Uninstall left the PDF handler’s ProgId | Fixed 2026-10-19 in patch 0073 (windows N6). |
| S-249 | Windows updater leftovers from the beta 19 review | Fixed 2026-10-19 in patch 0073 (updates Up14–Up22). |
| S-212 | A tab pinned while selected restored unselected | Fixed 2026-10-18 (pins H18), in 0.2.0 beta 20. |
| S-213 | The welcome test hook missed the Windows checks build | Closed 2026-10-19: 0.2.0 beta 20’s checks build passed WelcomeFlowTest. |
| S-66 | Crashes, triaged from macOS crash reports | Closed 2026-10-19: 0.2.0 beta 20 carried the last fix the reports tied to (S-134). |
| S-134 | Skipping the engine step opened Chromium’s chooser | Fixed 2026-10-18 (welcome W2): skip records DuckDuckGo. 0.2.0 beta 18 Windows, beta 20 Mac. |
| S-79 | Arc, while it runs, takes ⌥⌘N | Fixed 2026-10-18 (shortcuts Z3): on the Mac the split is ⌃⌘N, in 0.2.0 beta 20. |
| S-55 | Network service restarted at startup | Closed 2026-10-18: the line came from an old Windows build configuration, not the series. |
| S-138 | The Clear line when nothing is pinned | Fixed 2026-10-18 (spaces B17), in 0.2.0 beta 20. |
| S-219 | The sidebar slid out again after the toggle | Fixed 2026-10-18 (sidebar Y11), on the Mac in 0.2.0 beta 20. |
| S-221 | A right-hand sidebar test was flaky on Windows | Closed 2026-10-19 in patch 0072, in 0.2.0 beta 20. |
| S-226 | A private window’s row never took the page colour | Fixed 2026-10-18 (toolbar T21), in 0.2.0 beta 20. |
| S-227 | The infobar container kept its height | Fixed 2026-10-19 in patch 0072, in 0.2.0 beta 20. |
| S-225 | A replaced split came back apart after Restore | Fixed 2026-10-18 (splits J1, sessions S12), in 0.2.0 beta 20. |
| S-248 | Later Windows acceptance parts started behind other apps | Tooling, 2026-10-19: the fixture brings the window forward before it waits. |
| S-215 | The Windows updater | Built 2026-10-19 in patch 0073 (updates Up14–Up22, ADR 0023), first in 0.2.0 beta 19. |
| S-72 | A second Windows release on one pin installed as a repair | Fixed 2026-10-19 in patch 0073 (updates Up22): each build carries Stedding’s own version. |
| S-245 | Turning dark pages on stopped a checks build | Fixed 2026-10-19 in patch 0072. |
| S-246 | The horizontal strip’s spinner was coloured against black | Fixed 2026-10-19 in patch 0072 (tabs R23). |
| S-244 | A toast covered an infobar’s text | Fixed 2026-10-19 in patch 0072 (toolbar T38). |
| S-242 | This round’s features failed ten Windows browser tests | Fixed 2026-10-19 in patch 0072: the failures were in the tests (HANDOFF traps 113–115). |
| S-228 | Escape cannot cancel Ctrl+Tab on Windows | Decided 2026-10-19 (switcher X3): no system-wide hook; Ctrl+Esc keeps the Start menu. |
| S-231 | A hidden address row left a one-pixel line on Windows | Fixed 2026-10-19 in patch 0072. |
| S-233 | The Windows acceptance runner stalled at its pin step | Tooling, 2026-10-19: each DevTools call has a three-second limit. |
| S-243 | The essentials cards had a coloured edge | Fixed 2026-10-19 in patch 0072 (tabs R32). |
| S-154 | Full screen, two looks still missing | Fixed 2026-10-18 in patch 0071 (toolbar T32). |
| S-47 | An input-free settings probe | Tooling, 2026-10-18: tooling/capture-state opens chrome://settings/stedding with no pointer (settings T13). |
| S-218 | Ctrl+Alt+arrows from the address bar on Windows | Fixed 2026-10-18 in the driver (spaces B19, windows N7): the arrow is the extended key. |
| S-74 | Automatic updates, the Mac first | Built 2026-10-16 in patch 0068 (ADR 0022, updates.md). 0.2.0 beta 17 was the first offered. |
| S-217 | Take 156.0.8078.36 | Pinned 2026-10-16 (ADR 0007). Main moved to 157.0.8103.31 on 2026-10-28; that pin is not released. |
| S-211 | The default favicon was Chromium’s grey globe | Branding, 2026-10-15: Tabler’s world-www globe (branding/README.md). |
| S-179 | sessionStorage lost, and a crash restore dropped Spaces | Fixed 2026-10-15 in patch 0067 (sessions S28, S29). |
| S-180 | A Space’s workers acted in the wrong jar | Fixed 2026-10-15 in patch 0067 (sessions S30). |
| S-181 | A restored tab’s Space came back on a window move | Fixed 2026-10-15 in patch 0067 (spaces B2). |
| S-182 | A Space-pinned split sat under the Clear line | Fixed 2026-10-15 in patch 0067 (pins H14). |
| S-183 | The Arc import’s edge cases | Fixed 2026-10-15 in patch 0067 (import I3, I22, I23). |
| S-184 | The welcome behaviour step redrew over a click | Fixed 2026-10-15 in patch 0067 (welcome W12). |
| S-185 | Sleep and the archive could drop unseen edits | Fixed 2026-10-15 in patch 0067 (tabs R6, archive A12, sessions S21). |
| S-186 | The welcome bookmarks-file row did nothing | Fixed 2026-10-15 in patch 0067 (welcome W3). |
| S-187 | The archive page and the welcome swatch read the wrong things | Fixed 2026-10-15 in patch 0067 (archive A9, welcome W7). |
| S-188 | WebUI handlers trusted the page’s message shape | Fixed 2026-10-15 in patch 0067: a message of the wrong shape is dropped. |
| S-189 | Two Ctrl+Alt chords did nothing on an AltGr layout | Fixed 2026-10-15 in patch 0067 (windows N13, N14). |
| S-210 | An unnamed tab group showed a blank bar | Fixed 2026-10-15 in patch 0066 (folders F36). |
| S-201 | A typed address took another app’s open mark | Fixed 2026-10-15 in patch 0066 (routing D3). |
| S-202 | A Chrome shortcut file opened as a file URL | Fixed 2026-10-15 in patch 0066 (routing D3, little E1). |
| S-203 | A host route missed IPv6 and the default port | Fixed 2026-10-15 in patch 0066 (routing D1). |
| S-204 | The welcome flow dropped focus when a label changed | Fixed 2026-10-15 in patch 0066 (welcome W12). |
| S-205 | Clear was out of reach of Tab and VoiceOver | Fixed 2026-10-15 in patch 0066 (spaces B17). |
| S-206 | A deleted Space’s jar could stay after a quit | Fixed 2026-10-15 in patch 0066 (sessions S17). |
| S-207 | Undo of a folder’s last tab could enter a group | Fixed 2026-10-15 in patch 0066 (tabs R27). |
| S-208 | A failed profile move reused Chromium’s keychain key | Fixed 2026-10-15 in patch 0066 (windows N8). |
| S-209 | Tests that passed without what they check | Fixed 2026-10-15 in patch 0066: each step fails on its own. |
| S-190 | Closing one pane of a split crashed | Fixed 2026-10-15 in patch 0065 (splits J9). |
| S-191 | Grouping a tab inside a folder crashed | Fixed 2026-10-15 in patch 0065 (folders F35). |
| S-192 | The Arc import crashed on a blocked login | Fixed 2026-10-15 in patch 0065 (import I22, I23). |
| S-193 | Deleting a Space wiped its jar under open pages | Fixed 2026-10-15 in patch 0065 (sessions S17). |
| S-194 | Autofill asked Google about every form | Fixed 2026-10-15 in patch 0065 (privacy Q14): server communication is off. |
| S-195 | The command bar opened scopes it refuses | Fixed 2026-10-15 in patch 0065 (commandbar K7, K17, K18). |
| S-196 | Shift ignored by History’s Restore Folder | Fixed 2026-10-15 in patch 0065 (folders F19). |
| S-197 | A split switched to stacked kept side-by-side corners | Fixed 2026-10-15 in patch 0065 (splits J7). |
| S-198 | Export Space could write outside its folder | Fixed 2026-10-15 in patch 0065 (import I20). |
| S-199 | A slept tab lost its place in a folder close | Fixed 2026-10-15 in patch 0065 (folders F19). |
| S-200 | Tests read a freed command bar | Fixed 2026-10-15 in patch 0065, in the tests. |
| S-137 | A folder closed in part came back at its end | Fixed 2026-10-14 in patch 0063 (folders F19, F20). |
| S-135 | A restored folder came back in reverse order | Fixed 2026-10-14 in patch 0063 (folders F19, spaces B12). |
| S-136 | Splitting two tabs in a folder took them out | Fixed 2026-10-14 in patch 0063 (folders F34, splits J8). |
| S-69 | The restore bar and the gutter stayed in full screen | The gutter in patch 0059; the bar in patch 0063, 2026-10-14 (toolbar T33). |
| S-70 | A Space chip showed its name twice | Fixed 2026-10-14 in patch 0063 (sidebar Y14). |
| S-54 | Google’s push service at startup | Fixed 2026-10-12 in patch 0030 (privacy Q11): no token unless a policy can arrive. |
| S-67 | Google’s account list at startup | Fixed 2026-10-12 in patch 0030 (privacy Q12): no ListAccounts while sign-in is off. |
| S-105 | The macOS image of betas 13 and 14 | 0.2.0 beta 14’s Mac image, 2026-10-12 (sidebar Y19, Y20). 0.2.0 beta 13 has none. |
| S-109 | Site Search: Tab makes a site’s name a chip | Built in patch 0061, 0.2.0 beta 14 (commandbar K27). |
| S-114 | Collapse Pinned Tabs | Built in patch 0061, 0.2.0 beta 14 (pins H17). |
| S-116 | New Documents | Built in patch 0061, 0.2.0 beta 14 (commandbar K28): eleven services. |
| S-130 | Auto-archive is Never by default | Set in patch 0060, 0.2.0 beta 14 (archive A6, settings T8). |
| S-131 | A welcome step for how Stedding behaves | Built in patch 0060, 0.2.0 beta 14 (welcome W12). |
| S-132 | The address hover cut the first letter | Fixed in patch 0060, 0.2.0 beta 14 (toolbar T34). |
| S-133 | Toasts covered the address row | Fixed in patch 0060, 0.2.0 beta 14 (toolbar T35). |
| S-77 | Every search engine showed a globe in welcome | Fixed in patch 0060, 0.2.0 beta 14 (welcome W2). |
| S-124 | The page flush against the window | Built in patch 0060, 0.2.0 beta 14, off by default (sidebar Y23, settings T15). |
| S-123 | The sidebar edge shows where to drag | Built in patch 0060, 0.2.0 beta 14 (sidebar Y22). |
| S-122 | Mute and picture in picture by key | Built in patch 0060, 0.2.0 beta 14 (tabs R29, commandbar K25, player Mp5). |
| S-120 | Folder verbs: expand, collapse, sort, new tab | Built in patch 0060, 0.2.0 beta 14 (folders F30–F33, menus M7). |
| S-121 | Edit a pin’s home; a middle click sends it home | Built in patch 0060, 0.2.0 beta 14 (pins H15, H16). |
| S-119 | Clear the site’s cookies and reload | Built in patch 0060, 0.2.0 beta 14 (commandbar K24, sessions S27). |
| S-108 | Inline completion in the command bar | Built in patch 0060, 0.2.0 beta 14 (commandbar K23). |
| S-97 | Undo after closing tabs | Built in patch 0060, 0.2.0 beta 14 (tabs R25–R28): a toast for 8 seconds. |
| S-84 | New pins landed on top and unpinned under the line | Fixed 2026-10-10 in patch 0059 (pins H14). |
| S-85 | The sidebar resized only inside its edge | Fixed 2026-10-10 in patch 0059 (sidebar Y18). |
| S-86 | A third sidebar form: hidden | Built 2026-10-11 in patch 0059 (sidebar Y19, Y20). |
| S-87 | The toggle and the bar named Ctrl+Shift+L | Fixed 2026-10-10 in patch 0059 (windows N7): the chord is Ctrl+S. |
| S-73 | The default globe was nearly invisible in dark mode | Fixed 2026-10-11 in patch 0059 (sidebar Y21). |
| S-82 | The in-browser shortcut list was behind the product | Updated 2026-10-10 in patch 0059 (shortcuts Z1). Peek’s rows are listed (Z1, peek P7). |
| S-83 | The screenshot toast said “Show in Finder” on Windows | Fixed 2026-10-10 in patch 0059 (screenshot C5, windows N10). |
| S-17 | Signing and notarisation on the Mac | 0.2.0 beta 10’s Mac image, 2026-10-01, was the first signed and notarized (HANDOFF trap 49). |
| S-80 | Incoming rows opened from collapsed during a switch | Fixed 2026-10-02 in patch 0058 (spaces B37). |
| S-78 | ⌘T from an empty New Tab page left that page | Fixed 2026-10-02 in patch 0058 (commandbar K21). |
| S-76 | The welcome steps ran under the footer | Fixed 2026-10-02 in patch 0058 (welcome W11). |
| S-63 | The address row’s colour in full screen | Fixed in patch 0058 (toolbar T32, 2026-10-01). |
| S-68 | The command bar ran past a narrow window | Fixed 2026-09-30 in patch 0057 (commandbar K20). |
| S-64 | Take 155.0.8059.12 | Pinned 2026-09-24 (ADR 0007), from 153.0.8010.53. |
| S-62 | Take 153.0.8010.53 | Pinned 2026-09-18, 49 patches (ADR 0007). Mac image v0.2.0-beta.8. |
| S-52 | Take 153.0.8010.48 | Pinned with 46 patches. Mac image v0.2.0-beta.7 (2026-09-16). |
| S-60 | Independent Space sessions | Built 2026-09-16 in patch 0046 (sessions S1–S12, ADR 0019). Own essentials are spaces B6. |
| S-45 | Google’s new tab page when Google is the engine | Fixed 2026-09-10 in patch 0044 (new-tab N1). |
| S-53 | The rail’s tab pill | Second pass 2026-09-08 (patch 0039). The square now follows density (sidebar Y8). |
| S-46 | Round 7: the operator’s look at beta 3 | Closed 2026-09-05 in patches 0037 and 0038 (toolbar T15, sidebar Y6). Shipped in v0.2.0-beta.4. |
| S-42 | Space colour on the welcome flow | Built in patch 0018 (welcome W7). |
| S-41 | Download progress on the sidebar button | Built (toolbar T14). The test is in patches 0071 and 0099. |
| S-44 | Round 6: Zen mods and beyond | Landed 2026-09-05 as patches 0016–0036. |
| S-43 | About page version label | Built in patch 0018 (settings T10), verified 2026-09-05. |
| S-40 | Capture toast | Built in patch 0017 (screenshot C5), verified 2026-09-05. Off the Mac the button says “Show in folder” (S-83). |
| S-38 | Full-screen toolbar over the sidebar | Closed 2026-09-02 in patch 0002 (operator round 4): the toolbar is inset by the sidebar. |
| S-18 | Proprietary-codecs licensing decision | Decided 2026-08-31 (ADR 0008): ship H.264 and AAC. The licence is a 1.0 checklist item. |
| S-36 | Sidebar and Spaces settings rows | Built in patches 0010–0012 (settings T6–T9). |
| S-37 | Perf budgets on the first vanilla pair | Measured 2026-09-02, local list: cold +2.3%, warm −2.0%, memory +0.0% (docs/perf/README.md). No later measurement. |
| S-39 | Space tint on the sidebar, neutral new tab page | Built in patch 0007 (spaces B11): the sidebar ground only. |
| S-9 | Operator retest: full-screen URL width | Retested 2026-09-02. Since 0.2.0 beta 10 the field takes the row (toolbar T28–T30). |
| S-10 | Operator retest: pill site icon | Retested 2026-09-02: clean at 2×. |
| S-31 | Vanilla official build, measured with the same harness | Compared 2026-09-02 (docs/perf/README.md, tooling/args/vanilla.gn). No later measurement. |
| S-35 | Promote a peek into a split | Built in patch 0009 (peek P9). On with Peek since 2026-10-25 (PLAN.md decision 2). |
| S-8 | Popup windows have no Spaces | Covered by PopupSpaceTest (spaces B14). |
| S-34 | Peek for a new tab from a pinned tab | Built in patch 0009 (peek P8). On with Peek since 2026-10-25 (PLAN.md decision 2). |
| S-15 | Settings surface | Built in patch 0010: chrome://settings/stedding (docs/features/settings.md). |
| S-33 | A setting to hide the new-tab shortcut row | Built (new-tab N5, settings T5). |
| S-14 | Peek | Built in patch 0009. Withdrawn 2026-09-26; on by default since 2026-10-25 (PLAN.md decision 2). |
| S-28 | A Stedding new tab page | Built in patch 0003 (docs/features/new-tab.md): a local page, no Web Store tile. |
| S-32 | Branding leftovers in chrome://settings | “About Stedding”, and the Stedding mark in the chip, app menu and WebUI. |
| S-4 | Folder variant in the tab-strip mojom | Built in patch 0008, verified live. |
| S-29 | De-Google chrome://settings | Built in patch 0003: “You and Google” and “AI in Chrome” are hidden. |
| S-30 | Import entry in the app menu | Present (menus M3, import I14). |
| S-13 | Performance baselines from the official build | Recorded 2026-09-02: cold 0.63 s, warm 0.77 s, 5.7 GB, 107 processes (docs/perf/README.md). Not current. |
| S-20 | Folder drop highlight | Built (folders F7). |
| S-16 | Import from Chrome, Arc and Firefox | Closed 2026-09-01. On the Mac, Chromium’s importer brings in Safari and Firefox. Chrome, Brave and Edge stay undocumented until that importer exists (PLAN.md decision 8, S-101). Stedding’s own importer brings in Arc. |
| S-27 | Sidebar collapse button | Kept as the sidebar toggle. The tab-group and tab-search combo was removed (patch 0002). |
| S-7 | Command bar across Spaces | Covered by CommandBarViewTest (spaces B13). |
| S-26 | First-run search engine chooser | Chromium’s chooser shipped in patch 0003. Skipping the welcome step records DuckDuckGo (welcome W2, 2026-10-18). |
| S-12 | capture --assert | tooling/assert-capture and tooling/probes/window.json, 23 probes. |
| S-21 | De-Google the new tab page and omnibox | Built in patch 0003 (new-tab N1): DuckDuckGo is the default, and the new tab page is local. |
| S-22 | Essentials as a grid of cards | Built in patch 0002. Since 2026-10-22, up to four cards, then two rows (sidebar Y33). |
| S-23 | Sidebar top row | Built in patch 0002: the tab-group combo, its hairline and the profile avatar are gone. |
| S-24 | Default Space chip glyph | Built in patch 0004 (spaces B11, B42): a dot in the Space's colour. The Space menu does not list a fixed set of icons. |
| S-5 | New Tab row | Built in patch 0002: above the unpinned tabs, under Clear; it opens the command bar. |
| S-25 | The typed text as a command bar row | Built in patch 0005: an Open or Search row. |
| S-3 | Live restart check for Spaces and folders | tooling/drive quits and relaunches; the list stays (spaces B9). |
| S-6 | Session-compaction audit | The rebuild dropped Stedding’s extra data; a provider registry writes it back. |
| S-19 | Live drag, click and key harness | tooling/drive and tooling/drive-window.py. |
| S-11 | Squash the patch series into per-feature patches | Squashed 2026-09-01 from 45 patches to one per feature (patches/README.md). 111 patches on 2026-10-28. |
| S-2 | Drag a tab onto a folder header to move it in | Built in patch 0008 (folders F7–F9), verified with a synthetic drag. |
| S-1 | Spaces core semantics: membership on insert, active tab follows the switch, empty Space opens a tab, delete moves tabs | patch 0004, `space_model_window_unittest.cc` (spaces B1–B8) |
| S-152 | One sidebar width | Closed 2026-12-06 (`PLAN.md` decision 39): each window keeps its own sidebar width, as since 0.7.1; a window's drag or a reopened window's saved width moves only that window, and the Settings row moves them all (sidebar Y1). |
| S-344 | Full-page captures on long or slow pages | Closed 2026-12-14. A capture past 15 seconds stays attached until Chromium answers, so the page is put back (C8, `ScreenshotCaptureTest.AFullPageThatTimesOutStillPutsThePageBack`); a page past the budget is cut to it and says so (S-156). A full page also left the page without its scrollbars until a reload: Chromium turned the hidden-scrollbars setting off after the page was laid out without them, and that only repainted. The preferences now go back first and the page is laid out again with them (patch 0094, `ScreenshotCaptureTest.AFullPageGivesThePageItsScrollbarsBack`, seen red on win-release). |
| S-624 | Inactive tabs sleep under memory pressure, and the browser keeps its own total in bounds | Closed 2026-12-14. Patch 0234 sleeps the least recently used inactive tabs under the system's memory pressure and keeps the browser's own total under a limit (tabs R71-R74, settings T88; Automatic is a quarter of the memory, never under 4 GB); its tests passed on Windows three times and on the Mac on 2026-12-10. |
| S-625 | Memory per tab and per process, with Sleep from there | Closed 2026-12-14. Patch 0235 adds Sleep Tab to the Task Manager's selected rows and a Task Manager row and a memory limit row to the command bar (tabs R75, commandbar K51, K52); its tests passed on Windows and on the Mac on 2026-12-10. |
| S-626 | An agent extension's group made on a pin unpinned the pins under it | Closed 2026-12-14. Folded into patch 0220 (pins H32): before an extension groups a pin, the pin is made again in its own place and the extension's tab goes to the top of the rows under the line, a session saved by 0.7.8 is repaired on restore, and an essential an extension grouped is kept; `PinGroupTest.*` and `PinGroupFrom078Test.*` pass on Windows and the Mac. The report was never reproduced. |
| S-627 | An agent extension's side panel stayed on its spinner until the browser was restarted | Closed 2026-12-14. Patch 0236 (agents Ag32): the debugger's attach wakes an asleep tab in the background, so `chrome.debugger.sendCommand` no longer waits for a page that is not there; `AgentCallsAnswerTest` (four tests, one per kind of tab) failed on Windows without it and passes on Windows, Linux and the Mac. Whether to read `scripting.executeScript` and `tabs.sendMessage` on an asleep tab is listed in BACKLOG.md (S-641). |
| S-629 | The "started debugging this browser" banner shows every time an agent acts | Closed 2026-12-14. Patch 0236 (`PLAN.md` decision 46): the banner offers "Don't show for <extension>", Settings has the same switch per agent, and an agent marked so runs without the banner while its group header and the agents' tray show that it is driving; its tests, with five groups from one agent extension beside a second agent, pass on Windows and the Mac. |
| S-633 | Boosts, the basic part: zap an element and a site's own CSS | Closed 2026-12-14. Patch 0238 (`docs/features/boosts.md`, `PLAN.md` decision 47): Zap hides an element of a page for good on that site, and a site can have its own CSS, both kept on this computer and listed and removable in Settings, with no scripts; its tests pass on Windows and the Mac. |
| S-178 | The two Mac-only browser files | Closed 2026-12-14. `space_keys_browsertest.mm` (patch 0170) is two scenarios and `window_buttons_browsertest.mm` three; `SpaceKeysTest.*` (2 of 2) and `WindowButtonsTest.*` pass on the Mac's fresh build of the tip. |
| S-339 | Clear in a private window closes the tabs in folders | Closed 2026-12-14. B20 (Clear keeps folders and their tabs, in a private window too) passes on a real win-release build, with real input and a fresh profile. |
| S-609 | The Spaces cannot be seen or switched with the tabs along the top | Closed 2026-12-14. Patch 0222: the strip starts with a pill of the Space on screen, its list switching Spaces and making one (spaces B53); `StripSpacesTest.*` and `SpaceSwitchTest.*` pass on the Mac's fresh build of the tip, and on Linux and Windows since 0.7.8. |
| S-441 | The − buttons: the glyph off its circle's centre, and the circle too small | Closed 2026-12-14. Fixed in 0159: the glyph centred across too, and a 20 DIP circle on the rows' close column; seen on Windows, and at each of the three densities on the Mac in light and dark. |
| S-65 | Real clicks on rows, by hand | Closed 2026-12-14. Real clicks selected every row type, the sidebar open and as the rail: an essential, a Space pin, a plain row, a folder's tab and both rows of a split. |
| S-142 | The pin rule and the bookmark row, on a real build | Closed 2026-12-14. Seen on a real Windows build: H3 and H16 send a drifted pin home asleep by Ctrl+W and by a middle click; H9 off closes it; the asleep pin's x asks "Remove this pinned tab?" with Cancel the default; I16 asks before turning 55 bookmarks into pins; T27's row reads off after it and brings the bar back. |
| S-145 | A switch lands on the tab you left, by hand | Closed 2026-12-14. Seen on a real Windows build: activation from another app lands on the tab left, in two Spaces; a switch with a split on screen comes back with the split whole, by chip and by keys; a crash restore brings an unnamed Space and its tab back. |
| S-147 | A deleted Space's jar, seen gone on a real build | Closed 2026-12-14. Seen on a real Windows build: the deleted Space's jar folder was gone after the first relaunch. |
| S-150 | A real drag that leaves a Space empty | Closed 2026-12-14. Seen on a real Windows build: a Space's only tab dragged into a second window and back left no Space empty. A tear-off to the desktop was not driven. |
| S-314 | A Space pin's place when another Space's tab sits inside the pinned run | Closed 2026-12-14. Seen on a real Windows build: with another Space's pin inside the run, new pins join the run in the order pinned, and an unpinned one goes first under Clear. |
| S-436 | A little window comes back too big | Closed 2026-12-14. Seen on a real Windows build: a little window resized to 700 by 500 came back at that size and place after three real quits and launches. |
| S-442 | The folder's − scrolls a long list | Closed 2026-12-14. Seen on a real Windows build: in a folder of 45 pins, the − pressed at the top after waking a row far down leaves the header where it was. |
| S-491 | A row's title faded out far from the sidebar's edge | Closed 2026-12-14. Seen on a real Windows build, light and dark: at rest a title runs to the row's end with a faded tail; under the pointer it makes room for the x. |
| S-94 | A page open in another window | Closed 2026-12-14. Seen on a real Windows build with the real pointer and keyboard in two windows: a pin shows in both; a page in the other window asks Show Here, Go to Window or Cancel, each doing what it says. |
| S-102 | Split view's open rows | Closed 2026-12-14. Seen on a real Windows build: J2, J3, J5, Reverse, Stacked and Close Right View pressed for real (J3's check now turns the Undo toast on, which is off by default, tabs R30). |
| S-576 | A composing Escape on Windows' ASan build | Closed 2026-12-14. `SidebarPanelsW2B04Test.AComposingEscapeKeydownLeavesThePanelOpen` passed in the ASan sweeps of 0.7.6, 0.7.8 and 0.7.9, the condition its row set. |
| S-651 | Chromium 159.0.8154.108 in 0.7.10 (GitHub issue 169) | Closed 2026-12-18. 0.7.10 shipped on Chromium 159.0.8154.113, past .108 with 16 more security fixes; the full suites and the release images passed on macOS, Windows and Linux, and the acceptance runs on macOS and Windows (`docs/PROJECT-LOG.md`, 2026-12-18). |
| S-497 | Small things seen in the 0.6.0 captures: Linux not checked | Closed 2026-12-24. Fixed in patches 0189 and 0190 (sidebar-file Sf9, Sf62; live-folders Lf6); a fresh profile's first launch writes no backup from 0.8.0 (windows G19). Seen on Linux on 2026-12-24 with 0.8.0's build: no backup after two launches, one for a join, the settings box that asks first, and the live folder's tooltip in lines. |
| S-754 | A page's open find bar stays undimmed under a peek, half behind its card | Fixed for 0.8.0 (peek P20): the page's Find bar goes while a peek covers the page, and is back with its words and its match as the peek goes. Seen on Linux on 2026-12-24, light and dark. |
| S-684 | Checks owed from audit 3's other fixes | Closed 2026-12-24. The faults are fixed for 0.8.0 (boosts Bo2, Bo8; windows G29; import I51). Both checks made on Linux: with a second profile, 0.7.10 fetched Google's translate ranker model and 0.8.0 does not (privacy Q20); two computers in sync, one of them killed and restored from the crash bubble, kept every tab (sidebar-file Sf81). |
| S-751 | Left from the crash when a tab of a Space with its own session went to one of the browser's own pages | Found on Linux on 2026-12-24, in 0.7.11 too. Fixed in 0.7.12, tried by hand on the three systems. The rest is fixed for 0.8.0: a page's source and a file typed on a browser page (the file had closed the tab), the dimmed pin, the pane after a drag, the peek over a page whose session changes and the count of a Space's pages (sessions S9, S10, S20, S21; peek P20; pins H3). The first two tried by hand on Linux on 2026-12-24. |
| S-761 | A computer that joins sync has its pins in another order than the others | Fixed for 0.8.0 (patch 0227; sidebar-file Sf16, Sf17). Found on Linux on 2026-12-24. The pins came in by their ids, which are random, so a pin could stand before the folder it follows, and it stayed so. They now come in the order of the lists the computers share: the shared essentials, then each Space's own and its pins, a folder's pins in it. A sidebar that a join has already mixed up keeps its order. |
| S-650 | A page whose process cannot start was an empty tab | Closed 2026-12-25. A page whose process cannot start shows an error with Reload, and a link to another site that does nothing for the same reason says so (tabs R76), in every release from 0.7.10. `LaunchFailedTest.*` passes on the Mac and Windows (on Linux a page's process is a copy of one started with the browser, so it does not fail this way), `BrowserViewTest.CloseWidgetWithTabsNoCrash` on Windows (0.8.0's run, 2026-12-24). |
| S-374 | Snap layouts from the sidebar's window buttons | Closed 2026-12-25. In releases since 0.7.8 (sidebar Y48, Y54): the sidebar's and the corner's maximize buttons answer `HTMAXBUTTON`, so Windows 11 opens its snap layouts under them. Seen on Windows 11 on 2026-12-24; `SidebarAddressTest.TheSidebarsMaximizeOpensSnapLayouts`, its right-to-left twin and `SidebarAddressTest.TheCornersMaximizeOpensSnapLayouts` pass on Windows (0.8.0's run, 2026-12-24). |
