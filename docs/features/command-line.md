# Feature: Command-line switches, kept in Settings

Status: **Sw1–Sw8 built.**
Owner docs: `PLAN.md` decision 54; GitHub issue 159; BACKLOG S-617. Patch: 0263.

Chromium takes switches after its name on a command line (`--disable-smooth-scrolling`, `--enable-features=...`). `chrome://flags` sets the features Chromium lists there; anything else had to be typed at every start, or put in a shortcut that an update or the Dock does not use. The Command-line switches card of `chrome://settings/stedding` keeps them.

## Behaviours

| Id | Behaviour | Test | State |
|---|---|---|---|
| Sw1 | The switches kept in `stedding.command_line.switches` are on the browser's command line at each start, for every profile on the computer: where Chromium adds those of `chrome://flags`, before any feature is read, and only once this process is the profile's one browser. They are this computer's, and no sync carries them. | unit: `SavedSwitchesTest.AStartHasTheKeptSwitches`; browser: `SavedSwitchesBrowserTest.TheNextStartHasThem` | built |
| Sw2 | The text is read as a terminal reads it: switches stand on lines of their own or beside each other, and a value with spaces is in double or single quotes. A line that starts with `#` is a note. | unit: `SavedSwitchesTest.TheTextIsReadAsATerminalReadsIt` | built |
| Sw3 | A switch typed at a launch wins over the kept one. The features of `--enable-features` and `--disable-features` join those named already. | unit: `SavedSwitchesTest.AStartHasTheKeptSwitches`, `SavedSwitchesTest.FeaturesJoinTheOthers` | built |
| Sw4 | What is not a switch (no two dashes, no name) is left out, and the card names it. So is a switch that says which program, profile or window starts, or lets another program drive the browser: `--user-data-dir`, `--headless`, `--app`, `--remote-debugging-port`, `--load-extension` and their like. | unit: `SavedSwitchesTest.WhatCannotBeKeptIsNamed` | built |
| Sw5 | A switch that turns off a protection is left out: every one Chromium warns about when it starts with it (`--no-sandbox`, `--disable-web-security`, `--ignore-certificate-errors`). Kept in a file, it would hold on every start with nobody asking for it again. A terminal still gives it to one run. | unit: `SavedSwitchesTest.WhatCannotBeKeptIsNamed`; browser: `SavedSwitchesBrowserTest.EverySwitchChromiumWarnsAboutIsLeftOut` | built |
| Sw6 | A relaunch, which carries the running browser's command line over, keeps none that Settings no longer has. The browser notes what it added in `--stedding-saved-switches`, which `chrome://version` shows. | unit: `SavedSwitchesTest.ARelaunchKeepsNoneOfTheOldOnes` | built |
| Sw7 | Switches that stop the browser from starting do not lock anyone out. When two starts in a row end within ten seconds of the first window and not in order, the next one leaves them out, and the card says so; a changed list is tried again. `--stedding-ignore-saved-switches` leaves them out of one run. | unit: `SavedSwitchesTest.TwoFailedStartsLeaveThemOut`, `SavedSwitchesTest.AStartThatGotThereIsNotCounted`, `SavedSwitchesTest.ALaunchCanLeaveThemOut`; browser: `SavedSwitchesBrowserTest.TheNextStartHasThem` | built |
| Sw8 | The card has one text box, kept when it is left, a line for each thing left out with the reason, and Relaunch when the running browser differs from the list. A text over 8,192 bytes is not kept, and the card says so. | browser: `SavedSwitchesBrowserTest.TheCardKeepsWhatIsTyped` | built |

## Notes

- A switch Chromium does not know does nothing, there as in a terminal, and nothing says so: Chromium keeps no list of its switches to check against.
- Linux: a process started before Local State is read (the zygote) does not get them, as with `chrome://flags`.

```bash
tooling/dev test command-line
```
