# Frequently asked questions

Menu rows and commands are named here as the Mac writes them. Windows and Linux
write them in sentence case (“Pin to this Space”).

## About the project

**What is Stedding?**
An open-source desktop browser with Arc’s way of working: a sidebar of vertical tabs,
Spaces, pinned tabs and folders, and a command bar. It is Chromium plus a documented
series of patches ([README](../README.md)).

**What does it have that Arc did not, and the other way round?**
It is open source and needs no account. A Space can keep its own sign-ins inside one
profile, so one site can be signed in as work in one Space and as you in another. One
switch turns every website dark. A web page can become an app with a window of its own.
**Clear Site Cookies and Reload** clears the cookies of the site in front of you, in
that tab’s sign-in, and reloads it, leaving other sites alone. Arc still has Easels,
the Library panel, shared Spaces, AI, and the rest of Boosts: colour, font and contrast
presets, scripts, and sharing a Boost. Stedding has the basic part of Boosts: **Zap an
Element** hides a part of a site for good, and a site can have CSS of your own
(Settings → Stedding → Boosts). A video in picture in picture can play in a card at the
sidebar’s foot, with **Play picture in picture in the sidebar** in Settings → Stedding →
Pages and menus, off until you turn it on. Live Folders came in 0.6.0, for GitHub pull
requests; from 0.8.2 one can follow an RSS or Atom feed. Both lists are in the README:
[What Arc never had](../README.md#what-arc-never-had) and
[what Arc has that Stedding does not](../README.md#what-arc-has-that-stedding-does-not).

**Is it a fork of Arc?**
No. Arc is closed source, so nothing of it can be reused. Stedding is written on
Chromium’s open-source code.

**Why does it exist?**
By The Browser Company’s notice, Arc stopped working on 22 December 2026. From May 2025 it
had only security and Chromium updates, and in September 2025 Atlassian announced it was
acquiring Arc’s maker. Stedding’s core is BSD-licensed and forkable,
so no pivot or acquisition can take it away
([the comparison](VISION.md#competitors)).

**Does it have AI?**
No bundled model, and no chat in the command bar
([ADR 0020](decisions/0020-no-bundled-model.md)). An extension can add one.

**What does “Stedding” mean?**
A haven. It is shaped on “steading”, a farmstead, from “stead”, an old word for a place
([how it was chosen](VISION.md#the-name)).

**Who makes it?**
One maintainer, in the open. Bug reports go to GitHub: **Report a Problem**, in the app menu
(on the Mac also in Help), opens the form there with your version and system filled in.

**Is there a warranty?**
No. Stedding comes as is under its [BSD-3-Clause license](../LICENSE): its authors and
contributors are not liable for what comes of using it. Bug reports are welcome and are
fixed as time allows. Before 1.0, keep a copy of anything important.

## Installing and updating

**Is the build signed, and is it safe?**
Stedding is built in the open on Chromium stable, follows its security releases, and
is tested in daily use. The macOS image is signed with the project’s Developer ID and
notarized by Apple. The Windows installer is not signed yet, so SmartScreen asks once
([INSTALL.md](INSTALL.md)). Every release is built from this repository’s patch series,
with its SHA-256 checksum published beside the file. There is no warranty (above).

**Will it update itself?**
Yes. A Mac copy from 0.2.0 beta 16 on, and a Windows copy from 0.2.0 beta 19 on, looks
for a new version when you open it (unless it looked in the past hour) and every six
hours while it runs. It downloads in the background and shows **New Stedding Version
Available** above the Spaces; a click restarts into it. A download that stops starts
over by itself, three tries in all. If it still fails, the About page says so, and
reloading that page tries again. The download is checked against the project’s key
before it installs, and the check sends nothing that identifies you
([PRIVACY.md](PRIVACY.md)). Settings → Stedding → Updates → **Update Stedding
automatically** turns it off. A Windows copy older than 0.2.0 beta 19 needs one newer
release installed by hand.

**Intel Mac? Linux?**
Linux, yes, on 64-bit Intel and AMD computers. From 0.7.5 every release has a `.deb`
(Ubuntu, Debian, Linux Mint and their relatives) and an `.rpm` (Fedora, RHEL 9 and its
rebuilds, openSUSE), and the system's updates bring new versions. From 0.7.6 a signed
tarball, an AppImage and a Flatpak come with them, for Arch, systems whose root cannot be
changed, and any other distribution. Which one to use on yours, with its commands, is in
[INSTALL.md](INSTALL.md#which-one-for-your-distribution). The tarball does not update
itself; `flatpak update` updates the Flatpak, and AppImage's own updaters the AppImage
(not on Ubuntu 23.10 and later, where it cannot run sandboxed). An Arch package (AUR) is
planned. From 0.7.8 64-bit ARM computers get the same: on Linux the same packages for
ARM64, and on Windows an ARM64 installer, each updating itself. Intel Macs, no: the Mac
download is for Apple silicon.

**Can it be my default browser?**
Yes. The welcome flow asks, and so does Settings → Default browser.
On Linux this needs the `.deb`, the `.rpm` or the Flatpak; the AppImage and the tarball
cannot be the default browser.

## Using it

**How do I move from Arc?**
The welcome flow’s **Move everything from Arc** brings over Spaces, essentials, pinned
tabs, folders, tabs, history and passwords from Arc’s files on your disk. Passwords need
one keychain prompt on a Mac and none on Windows. Run it again from Settings → Stedding
→ Sync and import → **Import from Arc**; a second run adds only what Arc gained.

**Do I stay signed in to sites when I move from Chrome, Edge or Brave?**
Mostly. Their blocks on the welcome flow's import step bring the cookies with the
bookmarks, history and passwords, so the sites you are signed in to there stay signed in
here, and a site you already signed in to in Stedding keeps that sign-in. On a Mac this
takes the same one keychain prompt as the passwords. On Windows, Chrome, Edge and Brave
can seal their cookies so that only they can read them; the import step counts those and
says so, and you sign in again on those sites. Quit the browser first on Windows: while it
runs, its cookies file cannot be copied.

**Can the sidebar get out of the way completely?**
Yes. Settings → Stedding → Sidebar → **When the sidebar closes: Hide it completely**.
⌘S (Ctrl+S) then gives the page the whole window. Rest the pointer on the window’s edge
on the sidebar’s side and the sidebar slides back. The same section sets row height,
text size, width and **Page flush against the window**. **Sidebar on the right** moves
the sidebar, and that edge, to the right. To keep the pointer from bringing it back at all, set
**Show a hidden sidebar** to **Never**: the shortcut and the button still do.

**Can I lock a Space?**
On the Mac and on Windows, yes: right-click the Space and choose **Lock Space**. Its tabs leave
the sidebar, the command bar and the tab switcher until Touch ID, Windows Hello or your
account’s password opens it. It locks again when the computer locks or sleeps and when
Stedding quits. It hides the tabs from someone at your computer; it does not encrypt
anything, and your history still lists the pages.

**Can the address row hide with the sidebar too?**
Yes. Settings → Stedding → Sidebar → **Show the address row only on hover**. With the
sidebar closed (⌘S, Ctrl+S), the address row hides too, and on Windows the window’s
buttons with it, so the page has the window’s top. Rest the pointer on the window’s top
edge and the row slides in over the page; move off it and it goes. ⇧⌘D (Ctrl+Shift+D)
shows it in that window until the sidebar opens.

**Can the address row be thinner?**
Settings → Stedding → Sidebar → **Thin address row while the sidebar is hidden**. With the
sidebar hidden completely, the row becomes a thin strip in the Space’s colour with the
site’s name in the middle. Click the name to search or to change the address.

**Can the tabs along the top share a row with the address?**
Yes. With the tabs along the top, turn on Settings → Stedding → Sidebar → **Tabs and
address in one row**. The page gets one row more. In a narrow window, and in full screen
on a Mac, they stay two rows.

**How do I change how groups, folders and essentials look?**
Settings → Stedding → Sidebar → **Tab group style** gives a tab group one filled block, as it
is at first, a line, or a tint behind its name. **Folder Colour** on a folder’s menu gives the folder
a colour. The essential whose page is on screen has a ring in the Space’s colour. In the same
section, **Show the Space’s name** and **Show the line with Clear** each take away one row.

**Can the sidebar be see-through on Windows 11?**
Settings → Stedding → Appearance → **Window material** puts Windows’ own Mica or Acrylic
behind the sidebar. It needs Windows 11 22H2 or later, with Transparency effects on in
Windows.

**Can pages be dark only while the window is dark?**
Yes. With Dark pages on, turn on **Only while the window is dark** under it in Settings →
Stedding. Pages then turn with the window, without a reload.

**Does it follow high contrast?**
Yes. A contrast theme on Windows, and Increase contrast on the Mac, reach the sidebar,
the address row and the command bar.

**What does closing a pinned tab do?**
⌘W (Ctrl+W), a middle click on its sidebar row, or **Close** on its menu unloads it and
puts it back on the page you pinned, in its place, so it costs nothing until you open it
again. A page that asks “Leave site?” asks first. On a Space pin’s row the button is a
minus while the pin is awake (“Close, keep pinned”). Once the pin is asleep on its
pinned page the button is an ✕: it asks *Remove this pinned tab?*, Cancel is the
default, and **Remove** unpins and closes it. ⇧⌘T (Ctrl+Shift+T) brings it back.
**Unpin from This Space** or **Remove from Essentials** removes one too. An essentials
card has no close button; ⌘W and a middle click follow the same rule. Turn off **⌘W on
a pinned tab puts it to sleep** (**Ctrl+W on a pinned tab puts it to sleep** on Windows)
in Settings → Stedding → Tabs, and ⌘W, the close button and a middle click close the
pin without asking.

**Can I pin a tab by dragging it?**
Yes, as in Arc. Drag a tab up over the line and it is pinned where you drop it. Drag a
pinned tab down under the line and it is unpinned where you drop it.

**Can I make a tab an essential by dragging it?**
Yes, as in Arc. Drag a tab up over the essentials: it becomes a card under the pointer,
the cards part to make a place, and dropping it there makes it an essential. Drag an
essential down into the list and it stops being one: under the line it is a tab again,
above it a pinned tab of the Space. **Add to Essentials** and **Remove from
Essentials** on a tab’s menu do the same.

**Can a folder hold pinned tabs?**
Yes. Drag a folder over the line into the pinned tabs, or choose **Pin Folder** on its
menu. Every tab in it, including tabs in a folder inside it, becomes a pinned tab, and
the folder stays a folder. **Unpin Folder**, or a drag back under the line, unpins it.
Essentials take no folders.

**Can essentials belong to one Space?**
In a Space with a session of its own, yes. A tab you add to the essentials there is that
Space’s own, stays signed in with the Space, and shows in that Space alone, or in every
Space of its session when several share one. That Space shows its own essentials and not
the shared ones, unless every Space has its own session, in which case the shared
essentials show in each. In a Space that shares the session, essentials are shared, as
in Arc. A tab can also belong to one Space by being pinned there (⌘D, Ctrl+D): pinned
tabs are each Space’s own. Choosing **Shared** as the Space’s session makes its
essentials its pinned tabs.

**Where did the bookmark bar go?**
Pinned tabs play its part. Imported bookmarks stay bookmarks, and ⇧⌘B (Ctrl+Shift+B)
still shows the bar. The command bar’s **Turn Bookmarks into Pinned Tabs** makes them
pins and folders, then hides the bar and the star, since the sidebar holds them. Above
50 bookmarks it asks first. Settings → Stedding → Tabs → **Show the bookmark bar and the
star** brings both back.

**A link opened on a card over the page. What is that?**
A peek. A link from a pinned tab or an essential to another site opens on a card over
that tab's page, inside the window, so the pinned tab stays where it was. The tab waits,
dimmed, until the peek closes, and the peek goes and comes back with its tab. Escape,
⌘W, or a click beside the card closes the peek. **Open as Tab** (⌘O) keeps the page as
a tab. Settings → Stedding → Peek and little windows → **Show a peek** → In a small
window opens peeks in a little window of their own instead. **Open a peek with** can
require a press held for 0.3 or 0.5 seconds, so a plain click follows the link in the
tab. **Open links from pinned tabs in a peek**, a switch further up, stops links from
pinned tabs and essentials from peeking. Shift-click on a link opens a peek from any
tab; **Shift-click a link to peek at it** turns that off. While a peek is open, ⇧⌘C
(Ctrl+Shift+C) and the link button on its bar copy the peek's page, not the pinned
tab's. ⌘F (Ctrl+F) finds in it.

**Can ⌘Q quit at once?**
Yes. By default a tap of ⌘Q shows a reminder and holding the keys quits, as in Chrome.
Turn off **Hold ⌘Q to quit** in Settings → Stedding → Pages and menus, or uncheck
**Warn Before Quitting (⌘Q)** in the Stedding menu (the same switch), and ⌘Q quits at
once. This is on the Mac only; Windows has no such reminder.

**Can I divide the sidebar with lines?**
Yes. Right-click a tab, a pinned tab or a folder in a Space’s list and choose **Add
Separator Above**. A faint line goes above that row and stays after a restart.
**Name Separator…** on the same menu gives the line a label, shown at its start, and
**Remove Separator** takes it away. A folder’s rows take lines between them too.
Essentials, a split’s panes, a folder’s first row and a folder inside a folder have none.

**What happens to tabs I do not close?**
Nothing, until you choose a time in Settings → Stedding → Tabs → **Archive tabs
nobody has looked at for** (6 hours, 12 hours, 1 day, 3 days or 7 days; Never until
you choose). Idle tabs then leave the sidebar. **Archived**, on the line above the
Spaces, opens them grouped by day, and **Restore** on a row brings that tab back.
Pinned tabs and tabs in a folder never archive.

**Why do most tabs look dimmed after a restart?**
They are asleep. A launch loads only the tab you were on (both sides of a split), so a
long sidebar costs nothing until you open a tab. Settings → Stedding → Tabs → **On
startup, load** chooses between **The selected tab only**, **The selected tab and the
essentials**, and **The whole active Space**.

**Do my tabs come back if Stedding opens on the New Tab page?**
Your sidebar does. Whatever Settings → **On startup** says, a launch brings back the
essentials, each Space's pinned tabs, and your folders with their tabs. The choice
decides only the other tabs: **Continue where you left off** brings them back too,
**Open the New Tab page** leaves them closed and adds a New Tab page, and **Open a
specific page or set of pages** opens those pages. Tabs left closed are under
**Archived**.

**Can tabs I am not using free their memory?**
Yes. Settings → Stedding → Tabs → **Put tabs to sleep after** offers Never (the
default), 5 minutes, 30 minutes or 4 hours. A tab you have not looked at for that long
sleeps: its row stays, and it reloads when you open it. Essentials stay awake, and so
does a tab playing sound, on a call, showing picture in picture, or holding text you
typed. The command bar’s **Sleep Other Tabs** does it at once, in every Space and every
normal window, sparing each window’s tab on screen, every tab those rules keep awake,
and any tab otherwise in use. When memory runs short, the tab you saw longest ago sleeps
first, unless those rules keep it awake.

**I closed a tab by mistake.**
⇧⌘T (Ctrl+Shift+T) reopens closed tabs one at a time, each in its Space and folder.
For a toast with **Undo** after a close, which puts that whole close back at once,
turn on Settings → Stedding → Tabs → **Offer Undo after closing tabs** (off by
default).

**How do I leave full screen?**
⌃⌘F, the green button, or hold Esc; on Windows, F11 or hold Esc. Stedding shows
Chromium’s note about it only when Settings → Stedding → Pages and menus → **Show how
to leave full screen** is on. A page that fills the screen by itself, such as a video,
always shows its own note.

**Can full screen use the row beside the camera?**
On a Mac whose screen has a camera housing, yes: turn on Settings → Stedding → Pages and
menus → **Use the row beside the camera in full screen**. Full screen then puts the
address row beside the camera, and the page gets that row’s height. A window that is
in full screen when you turn it on changes over. The window stays on its desktop instead
of taking a Space of its own, so there is no swipe to it and no tiling; the menu bar and the Dock come in when the pointer reaches the screen’s edge.
⌃⌘F, the green button or View → Exit Full Screen leave it; holding Esc does not. A
video’s own full screen is still macOS’s. If nothing changes, look at System Settings →
Displays: a resolution that leaves out the strip beside the camera has no row to use.

**Can a tab sit indented under the page it came from?**
Yes. A link you open in a new tab (a middle click, or ⌘-click (Ctrl+click on Windows))
opens just below its page. Settings → Stedding → Tabs → **Show tabs under the tab that
opened them** draws it a level to the right, and a link opened from it a level further.
Close the page and its tabs move up a level. Essentials and pinned tabs take no
children, so their links stay at the left. The indent is off until you turn it on.

**Which tab do I see after I close one?**
The tab you used before it in the same Space, the one a quick ⌃⇥ (Ctrl+Tab) would show,
while its row is in view, so the list does not jump. If that row is scrolled out of
view, or you have not used another tab there since the browser started, you get the tab
below it, or the one above when nothing is below. Putting a tab to sleep, and ⌘W on a
pinned tab, land on that same tab. When a Space’s last tab closes, it shows the
essential you used there last, or the first essential if you have not used one; with no
essential, it opens a new tab.

**Where is Air Traffic Control?**
Stedding calls it routes. Settings → Stedding → **Sites routed to Spaces** lists every
site that opens in a Space, and **Route sites here…** on a Space's menu goes straight
to it. Typing "air traffic" in the command bar or in Settings' search finds it too.

**Can several Spaces use the same profile?**
Yes, that is how it starts: every Space shares one profile and one session until you
give it a session of its own. Several Spaces can also share one session, apart from the
others (**Can several Spaces share one sign-in?** below).

**Can one Space hold tabs from different profiles?**
No, and it is not planned. A Space has one session. Arc did not do this either.

**Can I be signed into the same site twice?**
Yes. Right-click a Space chip and choose **Session** → **New Session…**. That Space
keeps its own cookies and site data, so another Space can use a different account. The
essentials you add there are its own and use its session. Extensions, history and
passwords stay shared. **Clear Session Data…** on the same menu signs that Space out of
everything. Settings → Stedding → Spaces → **Give every new Space its own session** does
it for every Space you add, and asks whether to turn it on for the Spaces you already
have.

**Can several Spaces share one sign-in?**
Yes. Open a Space's **Edit Space…**, or its row in Settings → Stedding → Spaces, and
choose its **Session**: Shared, a session you already have, or **New session…**, which
asks for a name. The **Session** submenu on a Space's menu has the same choices. Three
Work Spaces can share a session called Work, and two Personal Spaces one called
Personal. Spaces in one session share sign-ins, site data and their own essentials.
Changing a Space's session moves its tabs and signs nothing out of the session it left;
those sign-ins stay until you clear them. **Clear Session Data…** signs every Space in
the session out, and says which they are. Deleting a Space erases its session only when
no other Space uses it, and asks first.

**Is there sync? Can I sync without an account?**
There is no account. Settings → Stedding → Sync and import → **Sync through a folder**
keeps your Spaces, pins, pinned folders and essentials the same on your computers,
through a folder you choose: one your own sync app keeps (iCloud, Dropbox, Syncthing and
the like) or a shared drive. Under **Also sync**, four boxes add your Stedding settings,
the list of your extensions, Boosts, and each Space's open tabs, by address and title,
which arrive asleep on your other computers. When you set sync up, all four start ticked
(Open tabs unless you turned it off earlier, as the welcome flow lets you), and any can
be unticked. A folder in your home that no known sync app keeps gets a note that nothing
seems to sync it; the file still works there, but your tool has to move it. Through a
folder, Stedding sends nothing, and there is no Stedding server. History, passwords and
sign-ins are not in the file. You can also export a Space (**Export Space…**) and import
that file on the other computer.

**Can I sync with no sync app?**
Yes, with WebDAV or S3 storage. **Sync through WebDAV** and **Sync through S3 storage**
sit under the folder row. You type where it is and your own sign-in, and Stedding tests
the place before anything starts. A profile uses one place at a time; **Stop syncing**
comes first if you want another. The same files are stored as plain text, so use
storage you trust. A place anyone can read with no sign-in is refused. Stedding reads it
when a window comes to the front, at most every 30 seconds, and every 60 seconds while
one is in front, never in the background.

For WebDAV, type the folder's address and your user name and password. Many services
want an app password made for this. Nextcloud's address looks like
`https://your.host/remote.php/dav/files/your-name/`. Stedding signs in with a user name
and password (Basic) over `https`; a server that only offers Digest is refused. On your
own network, `http` works for a private address, and Stedding says what then travels
unencrypted.

For S3, type the endpoint, the region, the bucket, your access key ID and secret access
key, and a path inside the bucket if you want one. Make the bucket first: Stedding never
creates one. Give the key the right to list the bucket, and to read, write and delete
under `Stedding Sidebar/`. Endpoints look like `https://s3.eu-west-1.amazonaws.com` on
AWS, with its region, or `https://<account>.r2.cloudflarestorage.com` on Cloudflare R2,
whose region is `auto`.

Google Drive has no WebDAV, and Stedding has no sign-in to Google Drive, Dropbox or
OneDrive. For those, use a folder their own app keeps.

**Do my extensions work?**
Yes. It is Chromium, and extensions install from the Chrome Web Store. ⌘E (Ctrl+Alt+E
on Windows) runs one from the keyboard: hold the keys and press E again to choose, then
let go to run it. The command bar’s actions mode lists them too, including when the
address row is hidden.

**Does my password manager’s desktop app connect to its extension?**
Turn the app’s browser integration on for Chrome or Chromium. Stedding reads the hosts
such apps install for those two browsers: on Windows from their registry
keys, on the Mac from `~/Library/Application Support/Google/Chrome/NativeMessagingHosts`
and `.../Chromium/NativeMessagingHosts` (and `/Library/Google/Chrome/NativeMessagingHosts`
for every user), on Linux from `~/.config/google-chrome/NativeMessagingHosts` and
`~/.config/chromium/NativeMessagingHosts` (and `/etc/opt/chrome/native-messaging-hosts`).
A host in Stedding’s own profile folder comes first.

**Where did my agent’s tabs go?**
When an extension opens tabs and puts them in a tab group of its own, as AI agents do,
Stedding keeps that group out of your Spaces. Its tabs are behind the **Agents** chip
and in the tray at the sidebar’s foot, which shows what the agents are doing. ⌃⌘A
(Ctrl+Alt+Shift+A on Windows and Linux) shows them and goes back to your Space; so does
**Go to Agents** in the command bar, and a search there finds them by title. To keep a
tab, drag it onto a Space’s chip or use **Move to Space**: it is yours from then on.
Settings › Stedding › Spaces › **Keep AI agents’ tab groups in their own place** turns
this off, and the tabs show in the Space they opened in.

**Does uBlock Origin work?**
uBlock Origin Lite does; it installs from the Chrome Web Store. The full uBlock Origin is
a Manifest V2 extension, and Chromium turns those off. Stedding leaves that as Chromium
has it: turning them back on would be one more patch that any Chromium update could
break. Stedding also has a blocker of its own, off until you turn it on in the first
launch's Privacy step or in Settings › Stedding › Privacy. It blocks the requests
EasyList and EasyPrivacy name.

**Does Netflix play?**
Not yet. Netflix, Disney+, Prime Video and Spotify’s web player need Widevine, and
Stedding does not have that licence yet (`S-270` in [BACKLOG.md](../BACKLOG.md)). On
these sites a bar says so and offers the page in Safari on the Mac or Edge on Windows.
"Don't show again" hides it for that site, and Settings › Stedding › Pages and menus
brings it back. Video that is not DRM-protected, such as YouTube, plays.

**Do passkeys work?**
On the Mac, a site can save a passkey on that Mac, guarded by Touch ID or your password.
It stays on that Mac and in that Stedding profile. A passkey in a password manager's
extension works as it does anywhere. Passkeys in Apple Passwords need Apple's
permission, which has been asked for.

**Is there a Safari mode for those sites?**
No. Stedding is Chromium changed directly, with no wrapper around another engine, so it
cannot show a page through Safari. The notice hands the page to that browser instead.

**Can I switch Spaces with the mouse?**
Yes. Over the sidebar or its icons, scroll sideways: a two-finger swipe on a touchpad, a
mouse’s tilting wheel, or Shift with the wheel. On Windows, Ctrl with the wheel over the
sidebar does it too. Scrolling up and down still scrolls the tabs, except over the Space
icons, where down is the next Space and up the one before. Over the sidebar, the mouse’s
back and forward buttons switch Spaces as well; over the page they still go back and
forward. Settings → Stedding → Spaces turns that off ([SHORTCUTS.md](SHORTCUTS.md)).

**Can I change a keyboard shortcut?**
Yes, in Settings → Stedding → Shortcuts. Press Add on a command’s row and press the
keys. If another command has them, the row says which, and Replace moves them. A switch
turns a command’s keys off, and Reset puts its own keys back. Your shortcuts apply to
every profile and window on the computer, private windows included. A page you
installed as an app on the Mac keeps the original keys. With Settings on in sync, they
reach your other computers of the same kind (Macs, or Windows and Linux), and Export
Space… and Export all Spaces… put them in the file too.

**Why does ⌃1 switch desktops instead of Spaces?**
With a second desktop, macOS Mission Control takes ⌃1–⌃9 before the browser sees them.
Settings → Stedding → Shortcuts → **Number keys for the rows and the Spaces** can put the
Spaces on ⌘1–⌘9 instead. The Spaces menu keeps every command reachable
([SHORTCUTS.md](SHORTCUTS.md)).

**How do I put two pages side by side?**
Drag a tab, from the sidebar or the tab strip, onto the page you are looking at. The
left or right half lights in the Space’s colour; let go, and the two pages share the
window, the one you dragged on that half. ⌃⌘N (Alt+Shift+N) splits the current tab with
a new one. A tab’s right-click menu has **New Split View with Current Tab**.

**A link from another app opened in a small window. How do I keep it?**
When Stedding is your default browser, a link from another app opens in a little
window, to read and close. It opens over your window, most of its size; resize one, and
the next opens at your size. **Open in Stedding**, ⌘O (Ctrl+O on Windows), or the
page’s right-click menu moves the page into a tab of your window without reloading it.
⇧⌘O (Ctrl+Shift+O) puts it in a split with the tab on screen, or in a tab of its own
when that tab is already split, an essential, or outside the active Space. Settings → Stedding
→ Peek and little windows turns little windows off. On Windows the little window keeps
Windows’ own title bar.

**How do I remove an app I made from a page?**
In the app’s own window, open the menu in its title bar and choose **Uninstall** with the
app’s name. Or choose **Manage Apps** in the command bar, right-click the app on the page
it opens, and choose **Uninstall**. Either way the app goes with its launcher: on the Mac
the one in `~/Applications/Stedding Apps` and the Dock tile Stedding added, on Windows
its Start menu entry and desktop shortcut. Deleting the launcher yourself, or moving it
to the Trash, does not remove the app: it stays on the Manage Apps page until you
uninstall it there.

**Why does ⌥⌘N open Arc?**
While Arc runs it takes ⌥⌘N from every app for Little Arc. ⌥⌘N still splits in
Stedding when Arc is not running. ⌃⌘N splits either way, and so does the tab menu’s
**New Split View with Current Tab**.

**How do I get Chromium’s full tab menu back?**
Settings → Stedding → Pages and menus → turn off **Short context menus**.

**Can I keep a Chromium command-line switch on?**
Yes, from 0.8.0.
Settings → Stedding → **Command-line switches**: one to a line, as you would type them in a
terminal (`--disable-smooth-scrolling`). They apply from the next start, and the card offers
the relaunch. A switch that can make Stedding less safe or less stable, such as
`--no-sandbox`, is not kept, and neither is one that lets another program drive the browser.
Nor is one that Stedding reads before its settings, such as `--ozone-platform` on Linux: the
card says so. `--enable-blink-features=MiddleClickAutoscroll` is not kept;
`--enable-features=MiddleClickAutoscroll` does the same and is.

If the switches stop Stedding from starting, the third start leaves them out, and a bar in the
window says so. If Stedding starts and cannot be used, quit it and start it once without them,
then change the list in Settings:

- Mac: `open -a Stedding --args --stedding-ignore-saved-switches`
- Windows, in the Run box (Win+R):
  `"%LOCALAPPDATA%\Stedding\Application\chrome.exe" --stedding-ignore-saved-switches`; installed
  for every user, `"%ProgramFiles%\Stedding\Application\chrome.exe"` with the same switch
- Linux, from a package: `stedding --stedding-ignore-saved-switches`; the Flatpak:
  `flatpak run dev.stedding.Stedding --stedding-ignore-saved-switches`; the AppImage: its file,
  with the switch after it

To start once with a switch that is not kept, give it after the same command in place of this
one.

## Privacy

**Does it send anything to Google, or to you?**
No telemetry, crash reports or experiments, and no Google sign-in.
Chromium itself still contacts Google for component updates, Safe Browsing lists and
network time. Up to 0.7.12 a component's update check carries a random number kept for that
component; from 0.8.0 nothing in it counts your copy. The Safe Browsing list requests carry no API key and are refused, so Safe
Browsing’s warning pages are not active yet (`S-75`). On Linux, and for some languages on
Windows, spell check’s dictionaries come from Google once you ask for them. Google’s
checks of downloads and sign-ins, voice input, enhanced spell check, image descriptions and
location service need a key Stedding does not carry. From 0.8.0 nothing
is sent to them; up to 0.7.12 they are asked, and refuse
([what else those versions send](PRIVACY.md#what-0712-and-earlier-also-send)).
Installing an extension talks to the Web Store, and while one is installed Google is asked
at each start and about every five hours whether it has an update. Reading mode gets the
voices it reads aloud with from Google the first time you press Play. As for
the project: the update check on the Mac and Windows reads its releases on GitHub, and
stedding.dev’s thank-you page opens once when the welcome flow ends and once after each
update, as a plain page request. Settings → Stedding → Updates → **Show a thank-you page
after an update** turns the second off.
[PRIVACY.md](PRIVACY.md) lists every connection; anything else is a bug.

**What is on by default?**
Third-party cookies blocked, HTTPS-First, Global Privacy Control, quiet permission
prompts, Chromium’s ad-measurement APIs off, search suggestions off, and DuckDuckGo
until you choose an engine. Most are switches in Settings → Stedding → Privacy.
Blocking ads and trackers and removing tracking from links are off until you choose
them, on the first launch's Privacy step or in Settings, because each can cost something
on a site (a page that breaks, a referral that is not credited).

**Where is my data?**
On your own computer: `~/Library/Application Support/Stedding` on macOS,
`%LOCALAPPDATA%\Stedding\User Data` on Windows and `~/.config/stedding` on Linux (the
Flatpak keeps its own, in `~/.var/app/dev.stedding.Stedding`). The project runs no
server that keeps a copy, so back it up as you would any other files.

**Why doesn't Stedding translate pages?**
It does, from 0.7.4, on your own computer and with no Google key
([features/translate.md](features/translate.md)). On a secure (https) page in another
language, the icon in the address field, or Translate in the page's menu, translates
the page with Chromium's on-device translator. The page's text stays on the computer.
The translator (21 MB) and each language (78 MB for English–German) come once from
Google's component updater, the first time they are needed ([PRIVACY.md](PRIVACY.md)).
Translate offers only the languages that translator has, and works with no network once
they are on the computer. Translate's list of languages is not asked for, and translating
a selection, which would send it to Google, is not offered. Settings → Languages has
Translate's settings, worded for translation on the computer, with the languages
downloaded for it, each with a **Remove** button. Started with your own Google API key
in the `GOOGLE_API_KEY` environment variable, Stedding asks for that list and offers
Translate selection, as Chromium does. A translation extension works as it does in
Chrome.

**Does the hover card keep pictures of my tabs?**
Only in memory. Hovering a tab that is not on screen shows a picture of its page as you
last saw it. The picture is not written to disk or sent, and it goes when the tab closes
or the browser quits. Settings → Appearance → **Show tab preview images** turns the
pictures off.

## Contributing

**How can I help?**
Use the latest release for a day and open an issue for each thing that is worse than
what you use now; **Report a Problem** in the app menu opens the form. See [CONTRIBUTING.md](../CONTRIBUTING.md).

**I found a security problem.**
Use private vulnerability reporting on the repository’s Security tab
([SECURITY.md](../SECURITY.md)), not a public issue. Reports are handled as a best
effort.

**Where does a new contributor start?**
[AGENTS.md](../AGENTS.md), then [HANDOFF.md](HANDOFF.md).
