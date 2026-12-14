# Feature: Focus this Space

Status: **Fc1–Fc3 built** (Fc3: BACKLOG S-61).

One Space, started by the user. No model.

## Behaviours

| Id | Behaviour | Test | State |
|---|---|---|---|
| Fc1 | Focus hides every other Space chip and the "+" (the switcher rebuilds with the active chip alone, and a chip drag does nothing while it lasts). The Space number keys do nothing: ⌃1–9 on the Mac, Alt+1–9 on Windows (`SetActiveSpaceByIndex` returns at once). Essentials stay. The command bar’s **Focus This Space** / **Leave Focus** row is the only toggle, and it has no chord. | `SpaceModelTest.FocusNotifiesKeepsTheNumberKeysOffAndEndsOnASwitch`; browser: `SpaceSwitchTest.FocusAndTheCoatLeaveTheActiveChipAlone` | built |
| Fc2 | Any Space switch leaves Focus, including choosing a tab in another Space from ⌘T and a foreground route to another Space (not a background route); so does the bar’s row. A tab of another Space made active from outside the sidebar (an extension’s `chrome.tabs.update`, a page’s `window.focus()`, a notification’s click) brings its Space on screen (spaces B3) and leaves Focus. A window whose Space is deleted in another window leaves Focus too. Decided 2026-10-18: refusing the outside activation would leave a page on screen that the sidebar hides (BACKLOG S-145). | `SpaceModelTest.FocusNotifiesKeepsTheNumberKeysOffAndEndsOnASwitch`; `SpaceWindowTest.ASpaceDeletedElsewhereMovesThisWindowToItsNeighbour`; browser: `SpaceSwitchTest.AnOutsideActivationShowsTheTabsSpace` (the switch; Focus is not asserted there) | built |
| Fc3 | Focus is the window's session data: the window's Space record (`SpaceModel::Serialize`) carries it, written when it starts or ends and by the session's rebuild, so a window saved in Focus comes back in Focus on the same Space, whether the restore makes a window for it or joins one (`ShowSpaceFromSession`). It comes back only with the Space it was on. A new window never starts in it. Private and popup windows have no Space model and no Focus, and the command bar lists the row only in a normal window that has Spaces. | unit: `SessionRebuildTest.FocusSurvivesRebuild` | built · BACKLOG S-61 |
