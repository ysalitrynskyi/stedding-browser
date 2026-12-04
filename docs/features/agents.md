# Feature: A place for AI agents' tab groups

Status: **Ag1–Ag19 built** (BACKLOG S-600, patch 0220) for 0.7.6. **Ag20 planned for 0.7.7**
(BACKLOG S-601). The owner picked the layout from real-build renders on 2026-12-04: a tray at the
sidebar's foot (concept B) whose click opens the agents' own view (concept A), with the Agents chip
last among the Spaces; and asked that the place be reached the way a Space is, that tabs and folders
can be dragged into a chosen agent's group and back out, and that agents can be given a session of
their own without stopping them.

An agent that drives the browser (Claude in Chrome's Claude Code connection, ChatGPT's agent,
Nanobrowser, Manus and the like) opens tabs in the background and groups them, one group per task
(spaces B51). Without a place of their own those groups land in whatever Space was on screen and
crowd it. This feature takes them out of the Spaces into one place per window, keeps them running,
and shows at a glance which agent works, waits for you, or is done.

## Words

- **An agent's tab**: a tab an extension opened itself (`chrome.tabs.create`, `chrome.windows.create`)
  and put in a new tab group it made (`chrome.tabs.group` with no `groupId`), and any tab that later
  joins that group (Ag1). The mark is kept on the tab, with the extension's id.
- **An agents' group**: a tab group whose tabs are agents' tabs. Every tab of a group has the same
  mark: a tab joining a group takes the group's.
- **The place**: the window's agents' tabs, shown in no Space; the tray and the agents' view show
  them. A tab keeps the Space it was opened in, which only decides its session (sessions S9).

## Behaviours

| Id | Behaviour | Test | State |
|---|---|---|---|
| Ag1 | A tab group an extension makes from tabs that it opened itself, all of them, is an agents' group, and its tabs are agents' tabs. A group made of any tab the extension did not open (the tab the user had on screen when a side panel grouped it, as Claude in Chrome does) is the user's and stays in its Space (B51). A tab that joins an agents' group, from the extension, from a page's `window.open`, from a link opened from one of its tabs or from a drag (Ag9), becomes an agents' tab; an agents' tab the extension puts in a user's group becomes the user's. Tabs an extension opens and never groups stay in their Space. | `AgentPlaceTest.OnlyAGroupOfTheExtensionsOwnTabsIsAnAgentsGroup`, `AgentPlaceTest.ATabJoiningAGroupTakesItsMark`, `AgentPlaceTest.ARoutedLinkFromAnAgentsTabStaysInItsGroup`; browser: `AgentGroupsTest.AnExtensionsOwnGroupGoesToThePlace`, `AgentGroupsTest.TheUsersTabGroupedFromASidePanelStays` | built |
| Ag2 | Agents' tabs show in no Space: not in the rows, the essentials, ⌘1–⌘9, ⌃Tab, the switcher's Space counts, or Clear (B17). The agents' view shows all of the window's agents' tabs, by group, in the strip's order. A tab keeps the Space it opened in, which decides its session; a Space's sleep, Clear and the count in Delete Space's question (B5) leave them out, and a deleted Space's agents' tabs move with its other tabs and stay in the place. | `AgentPlaceTest.AgentsTabsShowInNoSpace`, `AgentPlaceTest.SpaceOperationsLeaveAgentsTabsAlone` | built |
| Ag3 | The tray is one line at the sidebar's foot, above the playing card and the archive line, while the window has agents' tabs; none, none shown. It stays one line however many agents run (the owner's pick): the agents' glyph, "Agents", and what they do, most urgent first ("Waiting for you", "Research is done", "2 working"), with the most urgent state's mark (Ag8). In the rail it is one icon above History, with that mark. A click opens the agents' view on the most urgent group's tab the agent acted on last. It is a button that keyboard focus reaches, named with every group's state ("Agents: Research flights, needs you, kayak.com; Docs, working"). | `AgentTrayViewTest.RowsFollowTheGroups`, `AgentTrayViewTest.ARowOpensItsGroup` | built |
| Ag4 | The Agents chip is the last of the window's chips, after the last Space's, while the window has agents' tabs. It is lit while the view shows; a click opens the view, or goes back (Ag7). It has no menu, and it is never a Space: ⌃1–⌃9, Settings' list of Spaces, sync, exports and Move to Space's lists do not name it. | `SpaceSwitcherViewTest.TheAgentsChipComesLastWhileThereAreAgentsTabs` | built |
| Ag5 | Stepping through Spaces reaches the place as a stop after the last Space, while the window has agents' tabs: the next and previous keys (B19), the sideways wheel and the side buttons over the sidebar (B39, B49). The swipe (B15) passes it by in 0.7.6. Looping (B45) goes from the place to the first Space, and back from the first to the place; with looping off the place is the end. Moving a tab to the next or previous Space (B22) skips it. | `AgentPlaceTest.TheNeighbourStepsReachThePlace` | built |
| Ag6 | ⌃⌘A on the Mac, Ctrl+Alt+Shift+A on Windows and Linux, opens the agents' view, or goes back from it; the key is in Settings' shortcut list, where it can be changed (shortcuts Z1, Z29), and on the Mac's Spaces menu as "Go to Agents" (menus M16). Alt+Shift+A is Chromium's key for an inactive popup's focus and stays so. The command bar has "Go to Agents" while the window has agents' tabs, and "Back to <Space>" in the view (commandbar K48); its tab search finds agents' tabs, marked "Agents" where a Space's name would be, and choosing one opens the view on it. | `ShortcutCatalogTest.NamesAreStable`, `ShortcutTableTest.NoChordBindsTwoCommands`; browser: `AgentCommandsTest.TheKeyAndTheBarOpenAndClose` | built |
| Ag7 | The view shows while the content pane shows an agents' tab, and only then: one made active from anywhere (the tray, the chip, the key, the bar, a notification, the extension's `chrome.tabs.update`) opens it, as another Space's tab brings its Space (focus Fc2), and any other tab closes it. Its title row reads "Agents" with a pill, "‹ <glyph> <Space>", that goes back to the Space's tab last on screen, or its page when it has none. A new tab (⌘T, + New Tab) opens in that Space. When the tab on screen closes, the next is another agents' tab, else the Space's tab last on screen. | `AgentPlaceTest.TheViewFollowsTheTabOnScreen`, `AgentPlaceTest.BackGoesToTheSpacesLastTab`; browser: `AgentGroupsTest.AnExtensionActivatingItsTabOpensTheView`, `AgentCommandsTest.TheWayBackFitsBesideTheTitle` | built |
| Ag8 | A group's state, most urgent first: **Needs you** while a tab of it shows a page's dialog or a permission prompt, or its title starts with 🔔 or "!" (as agents mark it); **Working** while a debugger is attached to a tab of it or a tab of it loads, or its title starts with ⌛ or ●, and for 10 seconds after; **Done** once it worked since one of its tabs was last on screen; **Idle** otherwise. The titles are never rewritten. | `AgentPlaceTest.TheMostUrgentStateWins`, `AgentTrayViewTest.RowsFollowTheGroups` | built |
| Ag9 | A tab dragged onto the tray or the Agents chip joins the group the tray leads with, at its end; resting half a second there opens the view with the tab in that group, and the drag goes on, so it can be dropped among another group's rows instead, which it then joins. As a rest on a Space's chip (B12), the move stands if the drag is cancelled. In the view, a tab dropped among a group's rows joins that group. The tab keeps its contents, id and session, as the extension then sees it in its group (`tabs.onUpdated`), which is how agents ask for a tab. Several selected tabs go together, and a split's two tabs together. Essentials and pinned tabs take no drop. | `AgentPlaceTest.ATabDroppedOnAGroupJoinsItWithItsContents`, `AgentDragTest.ATabDroppedOnARowJoinsThatGroup`; browser: `AgentGroupsTest.ATabDraggedInKeepsItsIdAndJoinsTheGroup` | built |
| Ag10 | A folder's header dragged onto the tray or the Agents chip (Ag9) gives the group the tray leads with copies of the folder's tabs, nested folders' too, in row order, each loaded in the background with its history; the folder stays whole in its Space. A folder cannot go into a group (ADR 0013), and taking its tabs out would empty and remove it (folders F26). | `AgentDragTest.AFolderGivesItsTabsAsCopies` | built |
| Ag11 | A tab taken out of the place is the user's from then on, and never goes back on its own: dragged onto a Space's chip (resting there switches to the Space, and the drag can drop it anywhere in its rows, a folder included), sent with Move to Space, made an essential, pinned in its Space, or put in a folder (Move Tab to New Folder). A group's header dragged onto a chip, or Move to Space on its menu, moves the group whole (B52) and it is the user's. A Space on another session loads the tab again there (sessions S9). | `AgentPlaceTest.ATabTakenOutIsTheUsers`, `AgentPlaceTest.MoveToSpaceGivesTheGroupToTheUser`, `AgentPlaceTest.PinningOrFilingATabMakesItTheUsers`; browser: `AgentGroupsTest.ATabDraggedOutToAChipStaysInThatSpace` | built |
| Ag12 | What an extension does to its own tabs keeps them in the place: tabs it ungroups, and tabs the user takes out of their group with Remove from Group, stay there, under "Other tabs" at the view's foot, until the user moves them to a Space or closes them; a group it moves to another window, or a tab it moves, takes its mark there; an agents' group the user drags to another window stays an agents' group in that window's place. | `AgentPlaceTest.UngroupedAgentsTabsStayInThePlace`; browser: `AgentGroupsTest.AGroupMovedToAnotherWindowStaysAnAgentsGroup` | built |
| Ag13 | No automatic sleep, discard or archive takes an agents' tab while its group is Working or Needs you (Ag8): the idle and Space sleeps (tabs R5, R6), urgent discards (R42), the archive (archive A1), and any extension's `chrome.tabs.discard` of one, which is refused. Sleep Tab chosen by the user leaves them awake too while the group works; a sleep keeps the tab's id (R69). An idle or done group's tabs follow the usual rules. | `AgentPlaceTest.AWorkingGroupNeverSleeps`; browser: `AgentGroupsTest.ADiscardIsRefusedWhileTheGroupWorks` | built |
| Ag14 | The marks come back with the window after a restart, a crash or a reopened window: the restored tabs, under their restored group, are in the place again, Idle. | `AgentPlaceTest.TheMarksComeBackWithTheSession`; browser: `AgentGroupsTest.PRE_TheGroupComesBackInThePlace`, `AgentGroupsTest.TheGroupComesBackInThePlace` | built |
| Ag15 | "Keep AI agents' tab groups in their own place" writes `stedding.spaces.agents_place`, in the Spaces card after the side buttons (settings T81); profile, on by default, carried by sync with the other Spaces settings. Off, agents' tabs show in the Spaces they opened in (B51), the tray and the chip go, and the view closes onto its Space's tab; on again, the marked tabs go back to the place. | `AgentPlaceTest.TheSettingPutsTabsBackInTheirSpaces`; browser: `SettingsSpacesTest.ThePageBindsEveryControl` | built |
| Ag16 | Every window has its own place, of its own agents' tabs. A private window's place works the same for an extension allowed there. | browser: `AgentGroupsTest.AGroupMovedToAnotherWindowStaysAnAgentsGroup` | built |
| Ag17 | The place changes nothing an agent relies on: no tab of it is ungrouped, regrouped, renamed, moved to another window, reloaded or given new contents by Stedding; the window stays a normal window; tabs opened in the background load and paint as in any Space; the debugger's bar stays. | browser: `AgentGroupsTest.ThePlaceChangesNothingTheExtensionSees` | built |
| Ag18 | Light and dark, the rail and the open sidebar, right to left, and reduced motion (no slide when the view opens) are drawn as the renders the owner picked. | browser: `AgentsCaptureTest.DISABLED_Capture` (renders, by hand) | built |
| Ag19 | `docs/SHORTCUTS.md`, `docs/FAQ.md` ("Where did my agent's tabs go?") and the release notes say where agents' tabs are and how to take one back. | by hand | built |
| Ag20 | A session of their own for agents (BACKLOG S-601, 0.7.7): a choice, for all agents and for each agent, of the session its new tabs open in (Shared, a Space's session, or a new one); and, on a group's menu, Move to Session, which waits for the group's next quiet moment (no debugger attached, nothing loading, nothing done for 10 seconds) and then loads each tab once in the new session, keeping its id (tabs R69), so no task is cut off mid-step. The tabs stay in the place. | -- | planned |

## What can go wrong, and the rule that answers it

Read from the extensions' own code and help pages (Claude in Chrome, ChatGPT's agent, Comet,
Nanobrowser, Manus) on 2026-12-04, and from Stedding's own sleeps, sessions and drags.

| Risk | Rule |
|---|---|
| An agent treats its group as its task's scope: a tab dragged in is shared with it, a tab dragged out is released, and Claude ends the task when the first tab of its group leaves it | Stedding never moves a tab in or out of a group on its own (Ag17); only the user's drags and menus do (Ag9, Ag11) |
| A page swapped for new contents changes the tab's id, ends the debugger's session and broke Bitwarden (S-599) | No contents swap for the place (Ag17); sleep keeps the id (R69); a session move waits for a quiet moment (Ag20) |
| An agent's group grabs the user's own tab (Claude's side panel groups the tab on screen) | Only a group of the extension's own tabs goes (Ag1) |
| Sleeping, discarding or archiving a tab the agent is driving stops the task | Ag13, including extensions' discards, urgent ones and the user's Sleep Tab while the group works |
| The agent's tab is hidden, so it would not load or paint | The place only filters the sidebar; the tab strip, loading and painting are as in any Space (Ag17) |
| An agent activates its tab, and the sidebar would hide what the page pane shows | The view opens on it (Ag7), as Fc2 does for Spaces |
| The user opens a tab from the view and it vanishes from the sidebar | New tabs open in the Space, and the view closes (Ag7) |
| A folder cannot be in a group, and emptying it deletes it | Copies (Ag10) |
| A tab dragged in from a Space on its own session would have to load again in the shared one | It keeps its session; a group may hold tabs of two sessions, as B51 allows |
| Space operations (Clear, sleep, delete) reach tabs the user does not see there | Ag2 |
| A Space's site routes would send an agent's tab, or a page it opens, into a Space | Routes leave agents' tabs where they are; a tab that joins an agents' group stays in it, and so in the place, even when a route chose its Space; a user's group lets such a tab go (spaces B51) (Ag1, Ag2) |
| Groups pile up in Chromium's saved tab groups | Every group is saved locally today, agents' included; not changed here (TBD whether the saved list shows them anywhere in Stedding) |
| An agent's tabs come back after a restart with no agent behind them | They come back Idle, in the place (Ag14); idle tabs sleep and archive as usual (Ag13) |
| Two agents, or two windows | Each group is its own row; each window its own place (Ag16) |
| Native messaging hosts (Claude Code, ChatGPT's desktop app) are found in Chromium's and Chrome's folders | Already so on every platform (BACKLOG S-166) |
| An agent's title carries its status (⌛, 🔔, ✅) | Read for the state, never rewritten (Ag8) |

## Running the tests

`tooling/dev test agents` runs the unit filter (`AgentPlaceTest.*`, `AgentDragTest.*`,
`AgentTrayViewTest.*`, `SpaceSwitcherViewTest.TheAgentsChip*`). The browser tests
(`AgentGroupsTest.*`, `AgentCommandsTest.*`) are in `stedding_browser_tests`.
