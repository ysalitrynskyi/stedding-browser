# Installing Stedding

Stedding has not reached 1.0 yet. Download it from the
[Releases page](https://github.com/ysalitrynskyi/stedding-browser/releases). Each
release carries a file for each platform it was built for, and its notes give a SHA-256
checksum for each file. Not every release has every platform: take the newest one with
a file for yours.

The app in the Mac download is signed with the project's Developer ID and notarized by
Apple, so it opens like any other app. The Windows installer is not code-signed yet, so
SmartScreen warns (`S-56` in [BACKLOG.md](../BACKLOG.md)).

Stedding is offered as is under its [BSD-3-Clause licence](../LICENSE). Keep a copy of
anything important before it becomes your everyday browser.

## macOS (Apple silicon)

A Mac with an M-series chip (M1 or later) and macOS 13 or later. There is no Intel
build.

1. Download `Stedding-<version>-arm64.dmg` from the latest release and check
   its checksum ([below](#verifying-the-mac-download)).
2. Open the disk image and drag **Stedding** into **Applications**.
3. Open Stedding.

Or with Homebrew, from the project's tap
([homebrew-stedding](https://github.com/ysalitrynskyi/homebrew-stedding)), which
follows each release:

```bash
brew install --cask ysalitrynskyi/stedding/stedding
```

Stedding then updates itself ([below](#updating)); a new version does not need
`brew upgrade`.

### Verifying the Mac download

The release notes list a SHA-256 for each file. In Terminal:

```bash
shasum -a 256 ~/Downloads/Stedding-<version>-arm64.dmg
```

The number must match the one in the notes.

### Where your data is

Your profile (tabs, Spaces, history, passwords, extensions) is in
`~/Library/Application Support/Stedding`. Saved passwords are encrypted with a key in
the macOS keychain, under the name "Stedding Safe Storage".

**Export Space…** writes the active Space to a file, and **Export all Spaces…** writes
every Space. Both are in Settings › Stedding › Sync and import. The file can be kept or
moved to another computer.

An early Mac build kept the profile in `~/Library/Application Support/Chromium` and the
key in "Chromium Safe Storage". The first launch that finds no Stedding profile copies
that profile across, when it is Stedding's, and leaves the old folder as it was. If
another browser is using the old folder, Stedding asks you to **Quit** and close it, or
to **Start a New Profile**. It copies the key once; macOS may ask for access to the
Chromium item, and asks again on the next launch if you refuse. Keep the old folder
until you have checked that your tabs and Spaces came across.

### Uninstalling

Move Stedding from Applications to the Trash. To remove your data as well, delete
`~/Library/Application Support/Stedding` and the "Stedding Safe Storage" item in
Keychain Access.

## Windows (x64 and ARM64)

Windows 10 or 11, 64-bit. From 0.7.8 a computer with an ARM processor (a Snapdragon
laptop, for one) has an installer of its own, `Stedding-<version>-win-arm64.exe`; it
installs and updates the same way, from the same feed.

1. Download `Stedding-<version>-win-x64.exe` (or `-win-arm64.exe` on ARM) from the latest
   release and check its checksum ([below](#verifying-the-windows-download)).
2. Run it. If SmartScreen shows "Windows protected your PC", click **More
   info**, then **Run anyway**.
3. Stedding installs for the current user, into
   `%LOCALAPPDATA%\Stedding\Application`, with no administrator prompt.

A machine-wide install (the installer run with `--system-level` by an administrator)
replaces a per-user one: your own copy uninstalls itself the next time it starts, moves
your shortcuts and taskbar pin to the machine-wide copy, and opens it on the same profile.

A sideways scroll on a touchpad moves one Space; the list does not follow your fingers
as it does on the Mac. Ctrl with the wheel over the sidebar moves one Space too
(`TAB-31` in [history/plan-2026-09-26.md](history/plan-2026-09-26.md)).

### Verifying the Windows download

```
certutil -hashfile Stedding-<version>-win-x64.exe SHA256
```

The number must match the one in the release notes.

### Where your data is

The profile is `%LOCALAPPDATA%\Stedding\User Data`. **Export Space…** and **Export all
Spaces…** are in Settings › Stedding › Sync and import, as on the Mac.

### Uninstalling

Close Stedding, then uninstall it from **Settings › Apps**. Stedding asks first. Left
unticked, its box **Also delete your browsing data?** keeps the profile and removes only
the program; ticked, it deletes the profile too. To remove your data later, delete
`%LOCALAPPDATA%\Stedding\User Data`.

## Updating

On Linux the system's package updates bring each new version (see Linux, below).

From 0.2.0 beta 16 on the Mac, and from 0.2.0 beta 19 on Windows, Stedding updates
itself. It looks for a new version on GitHub when you open it, if the last check was
more than an hour ago, and every six hours while it runs. A new version downloads in
the background, and **New Stedding Version Available** shows at the foot of the
sidebar, above the Spaces. Click it to restart into the new version. If you quit
instead, the Mac installs the new version as it quits, and on Windows the next start is
the new version. On Windows, Stedding checks that installer against the signed update
feed before running it. From 0.7.9 a machine-wide copy on Windows updates itself too, but
never as it quits: when you click **New Stedding Version Available**, Windows asks for an
administrator's permission, then Stedding closes, the new version installs, and Stedding
opens again with its tabs.

On the Mac, **Stedding › Check for Updates…** looks at once; on the Mac and Windows,
so does **Check for Updates** in the command bar. **Update Stedding automatically**, in
Settings › Stedding › Updates, turns the scheduled checks off, and Stedding then makes
no update request until you ask. On the Mac, a version already downloaded still
installs when you quit.

After you finish or skip the welcome flow, Stedding opens one thank-you page on
stedding.dev, and the first window of a later version opens another. **Show a
thank-you page after an update**, in the same settings, turns that second page off
([features/updates.md](features/updates.md), [PRIVACY.md](PRIVACY.md)).

A copy from before those versions has no updater: install the latest by hand once.

By hand on the Mac, download the new disk image and drag Stedding onto the copy in
Applications; the profile stays. On Windows, run the new installer. A newer version can
install while Stedding is open. The installer of the version already installed is a
repair, and Stedding has to be closed first.

## First start

The first window opens a welcome screen, with **Get started** and **Skip setup**, then
eight steps, nine on the Mac, each of which can be skipped. The names along the top are
Search, Import, Layout, Full screen (on the Mac), Appearance, Behaviour, Privacy, Default
browser and Keys. Clicking only Next changes nothing.

1. Choose a search engine. If you skip that step, or finish without picking
   one, a fresh profile keeps DuckDuckGo and records it as the choice.
2. Import. From Arc, on the Mac or on Windows: its sidebar, history and
   passwords; on the Mac, macOS asks once whether Stedding may read Arc's
   keychain item. From Chrome, Edge, Brave, Vivaldi, Opera and Dia, each when
   it is installed: bookmarks, history and passwords, with the profile to take
   them from (on Windows, passwords Chrome seals with its own key are counted
   and left out). From a file Safari exported, on either platform: bookmarks and
   history, and passwords only if you tick them, because the file holds them as
   plain text. Through Chromium's importer: Firefox's bookmarks and history on
   the Mac; Firefox with passwords, Internet Explorer or the old Edge on
   Windows, each with only what it can bring; and a bookmarks HTML file on
   either platform. Settings → Stedding → Sync and import → **Import from
   another browser** opens this step again.
3. Layout, each choice beside a picture of the window it makes: the tabs in a
   sidebar on the left (the default) or the right, or along the top; the
   address over the page (the default), in the sidebar, or only when you point
   at the window's top while the sidebar is closed; the closed sidebar shrunk
   to icons (the default) or hidden; and the rows' height.
4. On the Mac, full screen: macOS's own (the default), or the address row
   beside the camera on a screen with a camera housing. The step says what the
   second costs: the address is not centred, and the window covers the screen
   on its desktop rather than getting a desktop of its own.
5. The colour scheme (system, light or dark), a Space colour, and the sidebar
   text size. A fresh profile uses 14 until you pick another.
6. How Stedding behaves. Idle tabs stay until you choose a time to archive
   them. A Space stays awake after you leave it until you choose a time. A
   link from a pinned tab to another site opens in a peek on a click until you
   choose otherwise.
7. Privacy. What Stedding already does (third-party cookies blocked, Chromium's
   own advertising features off), and three switches: asking sites not to sell
   or share your data (on), blocking ads and trackers (off) and removing
   tracking from links you open (off).
8. Set Stedding as the default browser, if you want.
9. The keys worth knowing.

Off the Mac there is no full-screen step, so the steps from Appearance on are one
number lower.

Each choice can be changed later in Settings.

## Linux (x86_64 and ARM64)

Each release has five ways to install Stedding on a 64-bit Intel or AMD computer: a
`.deb` and an `.rpm` that the system then updates (from 0.7.5), and a tarball, an
AppImage and a Flatpak (from 0.7.6). The files' checksums are in
`stedding-linux-SHA256SUMS`. From 0.7.8 the same set comes for 64-bit ARM, updated the
same way ([below](#arm64)).

**0.7.5 and 0.7.6 do not start on GNOME, XFCE, COSMIC and the other desktops that use
GTK's theme** ([issue 156](https://github.com/ysalitrynskyi/stedding-browser/issues/156)):
it closes at once, before its window shows. 0.7.7 fixed it: the system's updates and
`flatpak update` bring the fix, and for the tarball or the AppImage, download 0.7.7 or
later. A copy still on 0.7.5 or 0.7.6 starts from a terminal with the desktop's name
hidden from it, each time:

```bash
XDG_CURRENT_DESKTOP=X-Generic stedding
```

For the Flatpak, `flatpak run --env=XDG_CURRENT_DESKTOP=X-Generic dev.stedding.Stedding`.

### Which one for your distribution

Download the file from [stedding.dev](https://stedding.dev/#download) or the
[Releases page](https://github.com/ysalitrynskyi/stedding-browser/releases), then run its
commands where you saved it:

| Distribution | Use | Updates |
|---|---|---|
| Ubuntu 22.04 and later, Debian 12 and later, and the distributions built on them (Linux Mint, Pop!_OS, elementary OS, Zorin OS) | the `.deb` | the system's updates |
| Fedora 41 and later, RHEL 9 and its rebuilds (Rocky Linux, AlmaLinux) | the `.rpm`, with `dnf` | the system's updates |
| openSUSE Tumbleweed, openSUSE Leap 15.6 | the `.rpm`, with `zypper`, after importing the key | the system's updates |
| Arch Linux, Manjaro, EndeavourOS | the Flatpak, or the tarball | `flatpak update`; the tarball by hand |
| Fedora Silverblue and Kinoite, Bazzite, and other systems whose root cannot be changed | the Flatpak | `flatpak update` |
| Any other | the Flatpak, or the tarball (it needs glibc, so not Alpine or another musl system) | `flatpak update`; the tarball by hand |

**Ubuntu, Debian, Linux Mint and the like.** `apt` installs the `.deb` with what it needs
and adds Stedding's repository:

```bash
sudo apt install ./stedding-stable_*_amd64.deb
```

**Fedora, RHEL 9, Rocky Linux, AlmaLinux:**

```bash
sudo dnf install ./stedding-stable-*.x86_64.rpm
```

**openSUSE.** `zypper` checks the signature of a file it is given and stops at "public key
is not available" unless the key is imported first:

```bash
sudo rpm --import https://raw.githubusercontent.com/ysalitrynskyi/stedding-browser/main/updates/linux/stedding.asc
sudo zypper install ./stedding-stable-*.x86_64.rpm
```

**Arch Linux, Manjaro, EndeavourOS.** The Flatpak updates itself through `flatpak update`
([The Flatpak](#the-flatpak); `sudo pacman -S flatpak` first if you have no Flatpak). The
tarball runs once the libraries a desktop usually has are there:

```bash
sudo pacman -S --needed nss gtk3 alsa-lib libcups mesa
```

An AUR package is planned.

**Flatpak, anywhere.** Install Flatpak from your distribution if it is not there
(`sudo apt install flatpak` on Ubuntu, Debian and Linux Mint; Fedora has it), then
follow [The Flatpak](#the-flatpak). Flatpak offers to add Flathub for the runtime the
app is built on, if Flathub is not set up yet.

The `.deb` and the `.rpm` were tried with 0.7.6 in a clean container of each
distribution named in the first three rows, and the tarball on Arch Linux: installed,
`stedding --version` run, and the repository read back. The Flatpak was tried on
Ubuntu.

### What a package does

Stedding then appears in the applications menu, and `stedding` starts it from a
terminal. Its profile is `~/.config/stedding`, apart from any Chromium on the same
computer.

Installing the package also adds Stedding's signing key and its repository, so the
system's updates bring each new version, as they do for Chrome. The key's fingerprint
is `9172 30E3 52DF 025D 0556 2A2E 8DBF 07FB 3183 4BCF`
([updates/linux/stedding.asc](../updates/linux/stedding.asc)). Stedding itself
downloads nothing on Linux and has no update switch. To stop the updates, remove the
repository's file: `/etc/apt/sources.list.d/stedding.sources` with the `.deb`,
`/etc/yum.repos.d/stedding.repo` on Fedora, RHEL and its rebuilds, and
`/etc/zypp/repos.d/stedding.repo` on openSUSE. With the `.rpm`, also run this, or the
package's daily job can write the file again:

```bash
echo 'repo_add_once="false"' | sudo tee /etc/default/stedding
```

Removing the package removes Stedding.

On GNOME, the desktop keeps a few Ctrl+Alt shortcuts for itself
([SHORTCUTS.md](SHORTCUTS.md), Notes).

Stedding keeps its saved passwords' key in the desktop's keyring, as Chrome does. On a
computer that signs in without a password the keyring is still locked, so the first
start asks for a keyring password, and pages wait until that is answered. Chrome asks
the same.

### The tarball

From 0.7.6, each release also has `stedding-<version>-linux-x86_64.tar.xz`, for a
system with neither apt nor dnf, or a copy kept in your home folder. Its signature is
`stedding-<version>-linux-x86_64.tar.xz.asc`, by the same key. Check it, unpack it
anywhere and start it:

```bash
curl -fsSLO https://raw.githubusercontent.com/ysalitrynskyi/stedding-browser/main/updates/linux/stedding.asc
gpg --import stedding.asc
gpg --verify stedding-*-linux-x86_64.tar.xz.asc
tar -xJf stedding-*-linux-x86_64.tar.xz
./stedding-*-linux-x86_64/stedding
```

On Ubuntu 23.10 and later, AppArmor keeps the sandbox from starting a program no
package installed, and Stedding stops at once with "The SUID sandbox helper binary was
found, but is not configured correctly". Make the helper setuid root in the unpacked
folder, once for each version you unpack:

```bash
sudo chown root:root chrome-sandbox && sudo chmod 4755 chrome-sandbox
```

The tarball adds no repository, makes no menu entry and does not update itself: for a
new version, unpack the next release's tarball and start that one (on Ubuntu 23.10 and
later, after the same step in its folder). Its profile is `~/.config/stedding`, the
packages' own, so nothing is lost moving between the tarball and a package.

### The AppImage

From 0.7.6, each release also has `stedding-<version>-x86_64.AppImage`, one file that
runs where it is, with its signature `stedding-<version>-x86_64.AppImage.asc` by the
same key:

```bash
gpg --verify stedding-*-x86_64.AppImage.asc
chmod +x stedding-*-x86_64.AppImage
./stedding-*-x86_64.AppImage
```

Inside an AppImage, Chromium's sandbox is built on user namespaces, so the system must
let an ordinary program use them. Ubuntu 23.10 and later do not (their AppArmor allows
them only to installed programs); there the AppImage says so and does not start, so use
the `.deb`. It never runs without the sandbox. AppImage's own updaters (AppImageUpdate,
for one) find the next version on GitHub through the file's update information;
Stedding does not update it itself. Its profile is `~/.config/stedding`, the packages'
own.

### The Flatpak

From 0.7.6, Stedding is also a Flatpak, `dev.stedding.Stedding`, from Stedding's own
repository at `flatpak.stedding.dev` (not Flathub). One command adds the repository, its
signing key and the app; Flatpak fetches the runtime from Flathub:

```bash
flatpak install --user https://flatpak.stedding.dev/stedding.flatpakref
flatpak run dev.stedding.Stedding
```

`flatpak update` brings each new version. Chromium's sandbox runs through Flatpak's own
(zypak), so it works on Ubuntu 23.10 and later without the setuid step. The repository is
signed with the packages' key (fingerprint above). The Flatpak keeps its profile in
`~/.var/app/dev.stedding.Stedding`, apart from the packages' `~/.config/stedding`: to move,
export the sidebar or use sync. Password managers' desktop apps and other native helpers
outside the Flatpak are not reached from it.

### ARM64

From 0.7.8, each release carries the same files for a 64-bit ARM computer, beside the
x86_64 ones and signed by the same key, and they update the same way
([ADR 0041](decisions/0041-arm64-joins-the-main-line.md)): the `.deb` from the same apt
repository, the `.rpm` from the same dnf repository, the AppImage through its own update
file, and the Flatpak from the same Flatpak repository, which gives each computer its own
architecture's build. The tarball, as on x86_64, does not update itself. The commands
above work with `arm64` in the names of the `.deb` and the tarball, and `aarch64` in the
names of the `.rpm` and the AppImage:

```bash
sudo apt install ./stedding-stable_*_arm64.deb
sudo dnf install ./stedding-stable-*.aarch64.rpm
gpg --verify stedding-*-linux-arm64.tar.xz.asc && tar -xJf stedding-*-linux-arm64.tar.xz
gpg --verify stedding-*-aarch64.AppImage.asc && chmod +x stedding-*-aarch64.AppImage
```

The Flatpak's command is the same on both. Before 0.7.8 was published, an earlier ARM64
build was installed on ARM machines (Ubuntu 24.04 and Windows 11) and updated itself to it,
from a copy of the apt repository and of the Windows feed.

Before 0.7.8, the releases page has only a test tarball for ARM64,
`Stedding-side-linux-arm64-<version>.tar.xz`, under a tag of its own
(`side-linux-arm64-<version>`). It has not been tried on an ARM computer, does not update
itself, and is never offered as an update. Unpack it and start `./stedding` in its folder;
on Ubuntu 23.10 and later, make its `chrome-sandbox` setuid root first, as for the tarball
above. To move to the main line, install the `.deb`, the `.rpm` or the Flatpak once; the
profile, `~/.config/stedding`, stays (the Flatpak keeps its own).
