# Feature: Share coat

Status: **Sc1–Sc3 built** (Sc2: BACKLOG S-61). Owner: spaces. Patches: 0048; Sc2, 0250.

Hide Other Spaces stops painting the other Spaces. The user turns it on and off from the command bar. Sharing a window or a whole screen from a tab of the window also turns it on, until the sharing stops (Sc2), unless Settings says not to.

## Behaviours

| Id | Behaviour | Test | State |
|---|---|---|---|
| Sc1 | With the coat on, the switcher draws only the active chip. No "+" and no inactive names. The command bar's **Hide Other Spaces** / **Show Other Spaces** row puts it on and takes it off. | browser: `SpaceSwitchTest.FocusAndTheCoatLeaveTheActiveChipAlone`; live: the bar's row | built |
| Sc2 | While a tab of the window shares a window or a whole screen (the page's share picker, `getDisplayMedia`), the window's coat is on; when the last such share in the window ends, a coat the share put on comes off. A tab sharing a tab, itself included (`preferCurrentTab`), puts nothing on: a tab share shows that tab alone. The coat is the window's own, as the command bar's row makes it: a share in another window leaves it alone, and a sharing tab that leaves the window or closes counts no more. A coat the user had on stays when the share ends, and so does one the user takes off and puts on again during the share; one the user takes off stays off. "Hide other Spaces while sharing a window or screen" (`stedding.spaces.hide_others_while_sharing`, profile, on by default; settings T91) decides: off, a share puts nothing on, and turning it off takes off the coat a share put on; turned on during a share, the coat goes on. | unit: `ShareCoatControllerTest.CaptureArmsAndDisarms`, `ShareCoatControllerTest.ATabShareArmsNothing`, `ShareCoatControllerTest.TheUsersCoatStaysWhenTheShareEnds`, `ShareCoatControllerTest.TheSettingDecides`, `ShareCoatControllerTest.AShareInAnotherWindowArmsOnlyThatWindow` | built · BACKLOG S-61 |
| Sc3 | With the coat on, the command bar lists tabs and archived rows from the active Space only. | `CommandBarViewTest.ShareCoatFiltersToTheActiveSpace`; browser: `CommandBarTest.HidingOtherSpacesHidesThemFromTheBar` | built |
