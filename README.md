<picture>
  <source media="(prefers-color-scheme: dark)" srcset="branding/public/svg/logo-horizontal-dark.svg">
  <img src="branding/public/svg/logo-horizontal-light.svg" alt="Stedding" width="200">
</picture>

# Stedding Browser

**Arc's way of browsing, open source, on Chromium.** Tabs in a sidebar, Spaces, pinned tabs
and folders, and one command bar for everything. macOS (Apple silicon), Windows and Linux. No
account, no telemetry, BSD-3-Clause.

[![Latest release](https://img.shields.io/github/v/release/ysalitrynskyi/stedding-browser?label=download&color=2F4858)](https://github.com/ysalitrynskyi/stedding-browser/releases)
[![License: BSD-3-Clause](https://img.shields.io/badge/license-BSD--3--Clause-E8B04B)](LICENSE)
![Platforms: macOS, Windows and Linux](https://img.shields.io/badge/platforms-macOS%20%7C%20Windows%20%7C%20Linux-1C2B33)
![Chromium 159](https://img.shields.io/badge/Chromium-159%20stable-2F4858)

[stedding.dev](https://stedding.dev) · [Download](#download) · [Shortcuts](docs/SHORTCUTS.md) ·
[FAQ](docs/FAQ.md) · [Privacy](docs/PRIVACY.md) · [Build](#building-from-source)

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/images/readme/demo-dark.webp">
  <img src="docs/images/readme/demo.webp" alt="A tour of Stedding in about a minute, each shot named above the window: vertical tabs; Spaces, each with its own tabs and colour, one sliding in as the other leaves; tabs dragged into a folder; the command bar (Cmd-T); split view with up to four pages; one site signed in to two accounts, one in each Space; dark pages; the tracking tail cut off a link; the other Spaces hidden while the screen is shared; a page translated on the computer itself; the address bar beside the camera in full screen on a MacBook; sync between two computers through your own folder; a part of a page zapped away; a page made into an app; a named separator between tabs; what is playing, in the sidebar; a tab kept awake; a peek closed by holding Esc; signing out of one site; Spaces, pinned tabs, folders, open tabs, history and passwords moved from Arc in one click, on a Mac or a Windows PC; then macOS, Windows and Linux, free, open source, no account, no telemetry, Chrome extensions, and stedding.dev">
</picture>

**[Download for macOS](https://github.com/ysalitrynskyi/stedding-browser/releases/latest)** ·
Apple silicon, macOS 13 or later, signed with the project's Developer ID and notarized by Apple<br>
**[Download for Windows](https://github.com/ysalitrynskyi/stedding-browser/releases/latest)** ·
Windows 10 and 11, x64 or ARM64, installs for you alone<br>
**[Download for Linux](https://github.com/ysalitrynskyi/stedding-browser/releases/latest)** ·
x86_64 or ARM64, a `.deb` or an `.rpm` updated by the system's package updates, or an AppImage, a
Flatpak or a tarball<br>
Homebrew: `brew install --cask ysalitrynskyi/stedding/stedding` · [Install guide](docs/INSTALL.md)

## What Arc never had

| Feature | What it does |
|---|---|
| **Open source, no account** | BSD-licensed: download it and use it. Arc needs an account, and its code is closed |
| **[Two sign-ins, one profile](docs/features/sessions.md)** | A Space can keep its own cookies, so a site can be signed in as work here and as you there. Extensions, history and passwords stay shared |
| **[Dark pages](docs/features/dark-pages.md)** | One switch draws every website dark from its first frame: the moon by the address row, or ⌥⇧⌘D (Ctrl+Alt+Shift+D) |
| **[Apps from any page](docs/features/web-apps.md)** | A page gets a window and an icon of its own, and stays signed in as its Space is |
| **[Your sidebar on every computer](docs/features/sidebar-file.md)** | Through a folder you already sync, or WebDAV or S3 storage you have. There is no Stedding server |
| **[Site cleanup](docs/features/commandbar.md)** | ⌥⇧⌘R (Ctrl+Alt+Shift+R) signs you out of the site in front of you and nothing else. Close Duplicate Tabs is one command away |
| **[Clean links](docs/features/clean-links.md) and [blocking](docs/features/blocker.md)** | Built in and offered on the first launch's Privacy step: `utm_` and the like come off the links you open, and ads and trackers are blocked. Both stay off until you choose them, since either can cost you something on a site |

<table>
  <tr>
    <td width="50%" valign="top"><img src="docs/images/readme/sign-in-work.webp" alt="Stedding on a mail site in the Studio Space, signed in as a team: Studio North, Team inbox"><br><b>Two sign-ins.</b> A mail site in the Studio Space, signed in as the team</td>
    <td width="50%" valign="top"><img src="docs/images/readme/sign-in-own.webp" alt="The same mail site in the Weekend Space, signed in as one person: Maya Chen, Just you"><br>The same site in the Weekend Space, signed in as yourself</td>
  </tr>
  <tr>
    <td valign="top"><img src="docs/images/readme/dark-before-after.webp" alt="One Wikipedia article in Stedding, cut in two: white on the left, dark on the right, the moon button by the address lit"><br><b>Dark pages.</b> Left, the page as it comes; right, the same page drawn dark</td>
    <td valign="top"><img src="docs/images/readme/page-as-app.webp" alt="A radio site in a window of its own, with its own icon and name, over a Stedding window"><br><b>Apps from any page.</b> A radio site in a window of its own, over the browser</td>
  </tr>
</table>

## Moving from Arc

By The Browser Company's notice, Arc stopped working on December 22, 2026. Its files stay on your
computer, and while they are there the first start offers **Move everything from Arc**: Spaces,
essentials, pinned tabs, folders, open tabs, history and passwords, on the Mac and on Windows. It
reads those files without opening Arc, sends nothing anywhere, and duplicates nothing when run
again. Keep Arc installed until you have moved: on Windows, uninstalling it deletes them.

Everything is where you expect it, sometimes under another name:

| In Arc | In Stedding | Where |
|---|---|---|
| Favorites | Essentials | Cards at the top of the sidebar |
| Pinned tabs and folders | The same | Folders nest, among the pins too |
| Spaces | Spaces | ⌃1–⌃9 (Alt+1–Alt+9), a two-finger swipe, or the chips |
| Command bar | Command bar | ⌘T (Ctrl+T). ⇧⌘P (Ctrl+Shift+P) lists every command |
| Split view | Split view | Drag a tab onto the page |
| Peek | Peek | A pinned tab's link to another site opens over the page |
| Little Arc | Little windows | Links from other apps. ⌘O keeps one as a tab |
| Air Traffic Control | Routes | Settings → Stedding → Sites routed to Spaces, or **Route sites here…** on a Space's menu |
| A profile for a Space | Independent session | Right-click a Space. Its sign-ins stay apart, in one profile |
| Auto-archive | The archive | Off until you turn it on |
| Hidden sidebar | Folding sidebar | ⌘S (Ctrl+S) |
| Sync | Sidebar sync | Settings → Stedding → Sync and import |
| Live Folders | Live Folders, for GitHub pull requests | The sidebar's menu → **New Live Folder** |

<details open>
<summary><b>Questions people ask when they move</b></summary>

**Can several Spaces use the same profile?** Yes, that is how it starts: every Space shares one
profile until you give it an Independent session. Several Spaces can also share one separate
session, chosen under Edit Space or in Settings' row for the Space.

**Can one Space hold tabs from different profiles?** No, and it is not planned. A Space has one
session. Arc did not do this either.

**Why does Netflix not play, and is there a Safari mode?** Netflix, Disney+, Prime Video and
Spotify's web player need Widevine, which takes a licence from Google (`S-270`). Until then these
sites show a notice with a button that opens the page in Safari or Edge. There is no Safari mode:
Stedding is Chromium changed directly, not a wrapper around another engine.

More in [the FAQ](docs/FAQ.md).

</details>

<details>
<summary><b>Everything else you know from Arc</b></summary>

- **The sidebar**: ⌘W (Ctrl+W) on a pinned tab sends it back to its page, asleep, in its place.
  Pinned tabs, folders and essentials are in every window. The sidebar folds to a rail of
  icons, sits on the left or the right, and holds History and Downloads.
- **Spaces**: a colour and an icon each, or one colour for light and another for dark. The
  mouse's sideways scroll over the sidebar switches them too.
- **The address** on top, or in the sidebar with Back, Forward and Reload. With the sidebar
  closed, the address row can hide too and come in when the pointer rests at the window's top.
  The button at the field's start opens the site panel.
- **Peek** on a click or only on a held press, on a card or in a small window.
- **Sleeping tabs**, **shortcuts you can change**, and **updates** in the sidebar, checked
  against a signature; a switch turns them off.
- **Local development tabs** wear a yellow and black dashed outline.
- **Copy the link** clean of trackers (⇧⌘C, Ctrl+Shift+C) or as Markdown; **screenshots**,
  mute and picture in picture by key.

Each feature's specification names the test behind every behaviour:
[docs/features/](docs/features/).

</details>

<details>
<summary><b>Moving from another browser</b></summary>

The same welcome step brings bookmarks, history and passwords from Chrome, Edge, Brave, Vivaldi,
Opera and Dia (on a Mac, each browser's passwords need one keychain prompt; on Windows, passwords
that Chrome seals with its own key cannot be read and are counted), and from the file Safari
exports. Settings → Stedding → Sync and import → **Import from another browser** opens that step
again any time. Passwords in Safari's file are plain text, so they stay unticked until you ask
for them. Stedding never reads Safari's own files on the Mac; the export file is the way in.
Chromium's own importer also lists Firefox when it finds it.

</details>

## What Arc has that Stedding does not

| In Arc | Here |
|---|---|
| Easels, and the rest of [Boosts](docs/features/boosts.md) | Deferred ([ADR 0012](docs/decisions/0012-defer-boosts-and-easels.md)). **Zap an Element** and CSS of your own for a site are in |
| The Library panel | Later (`S-61`) |
| Shared Spaces and share links | No account or server, by design. Send a Space as a file |
| AI (Arc Max) | Never, by choice ([ADR 0020](docs/decisions/0020-no-bundled-model.md)) |
| Phones (Arc Search) | Desktop only |

## Download

From [stedding.dev](https://stedding.dev/#download) or the
[Releases page](https://github.com/ysalitrynskyi/stedding-browser/releases). The newest release
is **0.8.0**, for macOS, Windows and Linux, on Chromium 159.0.8154.113. It is paused: with some AI
extensions a restart loads every tab at once. Take
[0.7.12](https://github.com/ysalitrynskyi/stedding-browser/releases/tag/v0.7.12), which the site offers,
until 0.8.1 is out.

| Platform | File | |
|---|---|---|
| macOS 13 or later, Apple silicon | `Stedding-<version>-arm64.dmg` | Signed with the project's Developer ID and notarized by Apple. Drag it to Applications and open it |
| Windows 10 / 11, x64 or ARM64 | `Stedding-<version>-win-x64.exe`, or `-win-arm64.exe` for ARM64 | Installs for you alone, with no administrator prompt. Not signed yet: SmartScreen → **More info** → **Run anyway**, once |
| Linux, x86_64 or ARM64 | a `.deb`, an `.rpm`, a tarball, an AppImage and a Flatpak | Which one, by distribution, is below. The `.deb` and the `.rpm` add Stedding's signed repository, so the system's updates bring each new version |

On Linux, by distribution (each run where the file was saved;
[docs/INSTALL.md](docs/INSTALL.md#which-one-for-your-distribution) has the details):

| Distribution | Install |
|---|---|
| Ubuntu 22.04+, Debian 12+, Linux Mint, Pop!_OS, elementary OS, Zorin OS | `sudo apt install ./stedding-stable_*_amd64.deb` |
| Fedora 41+, RHEL 9, Rocky Linux, AlmaLinux | `sudo dnf install ./stedding-stable-*.x86_64.rpm` |
| openSUSE Tumbleweed, Leap 15.6 | `sudo rpm --import https://raw.githubusercontent.com/ysalitrynskyi/stedding-browser/main/updates/linux/stedding.asc`, then `sudo zypper install ./stedding-stable-*.x86_64.rpm` |
| Arch Linux, Manjaro, EndeavourOS | the Flatpak, or the tarball after `sudo pacman -S --needed nss gtk3 alsa-lib libcups mesa` |
| Fedora Silverblue, Bazzite and other systems whose root cannot be changed, or any other | `flatpak install --user https://flatpak.stedding.dev/stedding.flatpakref` |

On a Mac, Homebrew installs it too:

```bash
brew install --cask ysalitrynskyi/stedding/stedding
```

After that the Mac and Windows copies update themselves (the Mac from 0.2.0 beta 16, Windows
from 0.2.0 beta 19; an older Windows copy needs one install by hand); on Linux the system's
package updates bring each new version to the `.deb` and the `.rpm`, `flatpak update` to the
Flatpak and AppImage's own updaters to the AppImage, while the tarball does not update
itself. Checksums are in each release's notes;
[docs/INSTALL.md](docs/INSTALL.md) covers verifying, updating and uninstalling. Intel Macs are
not supported.

## Keyboard shortcuts

The ones you will use most, as shipped. Settings → Stedding → Shortcuts changes them, and
**Number keys for the rows and the Spaces** can put Spaces on ⌘1–⌘9 (Ctrl+1–Ctrl+9) or on
⌃⌘1–⌃⌘9 (Alt+Shift+1–Alt+Shift+9). The full list: [docs/SHORTCUTS.md](docs/SHORTCUTS.md).

| Action | macOS | Windows and Linux |
|---|---|---|
| Command bar: search, a URL, any tab | ⌘T | Ctrl+T |
| Every command, with its key | ⇧⌘P | Ctrl+Shift+P |
| Fold or show the sidebar | ⌘S | Ctrl+S |
| Pin the tab in its Space | ⌘D | Ctrl+D |
| Space 1–9 / next / previous | ⌃1–⌃9 / ⌥⌘→ / ⌥⌘← | Alt+1–Alt+9 / Ctrl+Alt+→ / Ctrl+Alt+← |
| Most recent tab in this Space | ⌃⇥ | Ctrl+Tab |
| Clear the Space's loose tabs | ⇧⌘K | Ctrl+Shift+K |
| Split the tab with a new one | ⌃⌘N | Alt+Shift+N |
| Dark pages on or off | ⌥⇧⌘D | Ctrl+Alt+Shift+D |
| Copy the link, clean | ⇧⌘C | Ctrl+Shift+C |

## Privacy

- **No telemetry, no experiments, no account.** No usage metrics and no crash reports. The new
  tab page makes no requests.
- **Protective defaults**: third-party cookies blocked, HTTPS-First, Global Privacy Control,
  quiet prompts for notifications and location, search suggestions off, DuckDuckGo until you
  choose an engine.
- **No Google sign-in, and no AI sections in Settings.**
- **Safe Browsing is not active yet.** Its lists need a Google API key the builds do not
  carry (`S-75`). The local warnings for dangerous file types still work.

[docs/PRIVACY.md](docs/PRIVACY.md) lists the connections the browser makes. Any other connection
is a bug.

## It is Chromium

Chromium stable with a documented patch series, so sites, extensions and DevTools behave as
in Chrome.

<details>
<summary><b>What is in, and what is not yet</b></summary>

| Part | In Stedding | |
|---|---|---|
| Engine | Chromium 159, stable channel | ✓ |
| Chrome extensions | From the Chrome Web Store, as in Chrome | ✓ |
| H.264 and AAC | The video and audio codecs plain Chromium leaves out | ✓ |
| DevTools | Chromium's own | ✓ |
| Google services | No sign-in, sync, telemetry or experiments. Chromium's component updates and network time stay ([PRIVACY.md](docs/PRIVACY.md)) | ✓ |
| Ad and tracker blocking | Built in, from EasyList and EasyPrivacy; off until you turn it on | ✓ |
| Sync | Your sidebar, through a folder your own sync app keeps, or WebDAV or S3 storage you set up; no account | Your folder or storage |
| Import | Arc (Mac and Windows), Chrome, Edge, Brave, Vivaldi, Opera, Dia, Safari's export file, Firefox | Most |
| Updates | Checked against a signature, in the background, with a switch to turn them off | ✓ |
| Safe Browsing | Waits on a Google API key (`S-75`) | Not yet |
| Netflix, Disney+, Prime Video, Spotify | Need Widevine, which needs a licence from Google first (`S-270`) | Not yet |
| Windows code signing | SmartScreen asks once (`S-56`) | Not yet |
| Intel Macs | Apple silicon only | Not supported |
| Linux | x86_64 and ARM64: a `.deb`, an `.rpm`, a tarball, an AppImage and a Flatpak | ✓ |

</details>

To hear when a release is out, use **Watch → Custom → Releases** at the top of this page.

## Status

Before 1.0. On a Mac with a second desktop, Mission Control takes ⌃1–⌃9 before Stedding does;
the Spaces menu still has them, and Settings → Stedding → Shortcuts can move the Space keys to
⌘1–⌘9 or ⌃⌘1–⌃⌘9. While Arc runs it takes ⌥⌘N from every app; split with ⌃⌘N (`S-79`;
[the FAQ](docs/FAQ.md) has the way round). Open work is in [BACKLOG.md](BACKLOG.md), the
milestones in [docs/ROADMAP.md](docs/ROADMAP.md), and every release's notes on the
[Releases page](https://github.com/ysalitrynskyi/stedding-browser/releases).

## Building from source

Stedding is a documented patch series on Chromium stable. `tooling/sync-chromium` will not
start below 150 GB free. The first build takes a few hours. The whole procedure, on macOS,
Windows and Linux: [docs/dev/BUILD.md](docs/dev/BUILD.md).

<details>
<summary><b>The commands</b></summary>

On a Mac (Apple silicon):

```bash
tooling/bootstrap-depot-tools     # once per machine
tooling/sync-chromium             # once per pin change; tens of GB
tooling/apply-patches             # the Stedding patch series
tooling/apply-branding            # the name and the icon
tooling/build-chromium release --budget 0
tooling/package-dmg release       # unsigned, unless you sign it
```

On Windows the checkout uses the same `tooling/sync-chromium`, `tooling/apply-patches` and
`tooling/apply-branding` (Git for Windows for those shell scripts). Then:

```powershell
tooling\win\build.ps1 -BudgetMinutes 0
tooling\win\package-installer.ps1
```

`build.ps1` stops after 15 minutes if you leave the budget unset. Prerequisites:
[docs/dev/BUILD.md](docs/dev/BUILD.md).

</details>

## Contributing

The most useful thing now is a report from real use: install the latest release, use it for a
day, and open an issue for each thing that is worse than what you use today
([CONTRIBUTING.md](CONTRIBUTING.md)). Security issues go through private reporting
([SECURITY.md](SECURITY.md)). A pull request made with an AI tool's help says so, and each of
its commits carries an `Assisted-by:` trailer
([CONTRIBUTING.md, "AI tools"](CONTRIBUTING.md#ai-tools)). New contributors start at
[AGENTS.md](AGENTS.md); every document is indexed in [docs/README.md](docs/README.md).

## License

[BSD-3-Clause](LICENSE). Chromium is © The Chromium Authors, BSD-3-Clause.

Stedding is offered as is, without warranty; its authors and contributors are not liable for
what comes of using it. The [licence](LICENSE) has the exact words.
