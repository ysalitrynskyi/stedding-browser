# Privacy principles and defaults

Privacy in Stedding is a set of shipped defaults. This page states the principles, then
what the browser does: what is on, what is a choice, and what is still Chromium's. It is
the product contract work must satisfy. How Google services in the Chromium base are
removed or replaced is in [ARCHITECTURE.md](ARCHITECTURE.md#de-googling-stance).

A network connection the shipping browser makes that is not listed here is a bug and a
release blocker ([ROADMAP.md](ROADMAP.md#the-quality-bar), "Network conduct"). Report it
through [SECURITY.md](../SECURITY.md).

This is how the browser is built to behave, as a best effort; a build can have bugs.
Stedding comes as is, without warranty, under its BSD-3-Clause licence
([LICENSE](../LICENSE)). Sites you visit, extensions you install, the search engine you
pick, and services such as GitHub, Google's update servers, or a sync tool or storage you
choose are run by others, under their own terms. Using them is your choice.

**This page is written for 0.8.0 and later.** 0.7.12 and earlier send more than
it says: [What 0.7.12 and earlier also send](#what-0712-and-earlier-also-send).

## Principles

1. **No telemetry by default.** The browser sends no usage metrics, analytics, experiment
   data or unique identifier for that purpose. No "anonymized" or "aggregated" exception.
2. **Every network connection is listed.** The tables below name each host the browser
   talks to on its own, and why. The aim is a short list: update checks and the user's own
   browsing. Rows that are still Google's say so.
3. **Defaults are the product.** Protections that cost nothing ship on. Two that can cost
   something are yours to choose, and the welcome flow's Privacy step asks on the first
   launch: blocking ads and trackers can break a site, and removing tracking from links can
   strip the code a site credits a referral by (`PLAN.md` decision 20). Conveniences that
   cost privacy ship off.
4. **Honesty over purity.** Where a real trade-off exists (Safe Browsing, the extension
   store, the update check), it is written here, and the default is the defensible one.
5. **Verifiable.** The browser, UI included, is open source (BSD-3-Clause). Claims here can
   be checked against the code and on the wire.

## Network connections the browser makes

### By default

| Connection | To | Contains | Why |
|---|---|---|---|
| Browser update check (Mac, Windows) | GitHub: the feed on `raw.githubusercontent.com`; a new version's image from `github.com`, which redirects to `release-assets.githubusercontent.com`. Shortly after a launch when the last check is over an hour old, then every six hours while the browser runs. Off in Settings › Stedding › Updates. | A plain HTTPS GET with no cookies, no install id and no machine id. When, the user agent and the rest: "The update check". | Security updates for a Chromium fork. |
| Linux package updates | Not the browser: when the system checks for updates, its package manager (apt, dnf or zypper) reads Stedding's repository on GitHub (the `linux-apt` release's assets on `github.com`, `updates/rpm` on `raw.githubusercontent.com`) and downloads a new package from `github.com` (ADR 0039). Removing `/etc/apt/sources.list.d/stedding.sources` or `/etc/yum.repos.d/stedding.repo` stops it. | What the package manager sends to any repository: its own user agent, no browser data. | Security updates on Linux. |
| Thank-you pages | stedding.dev: `/thanks/` once per installation, when the welcome flow ends, with no switch; `/thanks/updated/#v`*version* on the first launch of each later version, turned off with "Show a thank-you page after an update". | A plain page request. The version is in the fragment, which the browser does not send. The pages are not on the update path, so an update installs if the site is down, and they load nothing from another host ([ADR 0022](decisions/0022-sparkle-updates-the-mac.md)). | The project's thanks, and a link to sponsor it. |
| Component updates | Google's component updater, `update.googleapis.com`, a minute after each start and every five hours, with downloads from `edgedl.me.gvt1.com` over plain HTTP (each file is signed, and checked before it is used). A new profile downloads ten files, about 11 MB, 8.5 MB of it the list of revoked certificates; on the Mac nine, about 10 MB. After that, only what changed. | What is installed: each component's id, version and file checksum. For what: the browser's version and language, the system and its version (on Linux its name only), the kind of processor, and on the Mac and Windows whether an organization manages the computer. Numbers made for that one check. No id or token that stays, no date of the last check or of the install, and no report of what was downloaded (`features/privacy.md` Q35). | What protects you: revoked certificates, certificate authorities and logs, what is behind a certificate error, dangerous file types, look-alike addresses, words for judging weak passwords, and a list of sites that abuse prompts, which has no effect until Safe Browsing works (`BACKLOG.md` S-75). What pages need: hyphenation (not on the Mac), sites that may start with sound, keys for Private State Tokens, withdrawn web trials. Chromium's other components come with the feature that needs them, or not at all (`features/privacy.md` Q36, `features/blocker.md` Bk4, [ADR 0048](decisions/0048-what-the-component-updater-asks-for.md)). A mirror of our own is `BACKLOG.md` S-241. |
| On-device translation | Google's component updater, `update.googleapis.com`, with downloads from `edgedl.me.gvt1.com`, only for a language not yet on the computer: when a secure (https) site the user has clicked or typed in asks the web's Translator API for it, as in Chrome, or the first time Stedding's own Translate translates a page into or from it, after saying its size (`features/translate.md` Tr9). Once installed, the engine and each language are checked for updates with the other components. | The same as "Component updates". The engine is one component and each language pack another, so a pack's id names its languages. No page text. | The engine (21 MB, once) and each language (78 MB for English–German) that translate on the computer ([ADR 0038](decisions/0038-on-device-translation.md), `features/translate.md`). |
| Safe Browsing list updates | `safebrowsing.googleapis.com`. The request is made and refused: these builds carry no API key, so no page is checked ("Safe Browsing"). | The list-update request. It carries your IP, not your browsing history. | The setting is on. The lists stay empty. |
| Network time | `clients2.google.com` | A request for the current time. | Chromium judges certificate dates with it. Turning it off is still to do (below). |
| The user's own browsing | Sites the user visits, with the DNS, TLS (OCSP and certificate transparency) and favicon traffic browsing implies. | Whatever the user does. | This is a web browser. |
| Extension install and update | The Chrome Web Store (Google) for an install; Google's `update.googleapis.com` for update checks, at each start and about every five hours while an extension from the store is installed, and when you press Update. An extension that names an update address of its own is asked about there, not at Google. | An install is ordinary store traffic. A check carries each such extension's id and version, whether it is on and how it was installed, and the same about the browser and the system as "Component updates". Nothing in it counts or marks your copy, but the list itself can be rare enough to tell you apart. | Security updates for extensions. The answer also says when the store took one down for malware ("Extensions"). |

### Only after the user turns it on

| Connection | To | Contains | Why |
|---|---|---|---|
| Spell check dictionaries (Linux; Windows for some languages) | `redirector.gvt1.com` (Google), which sends the request on to a `*.gvt1.com` host near the user, when you ask for it: you turn a language on (then the lists of all your languages come), choose **Download word list from Google** in a text field's Spell check menu, or press Download in Settings › Languages; after that, a new version of a list you have. On Windows only for a language Windows' own spell checker does not have. On the Mac spell check uses the system's checker and downloads nothing. | A request for the dictionary file, whose name gives the language and the dictionary's version (`/edgedl/chrome/dict/<language>-<version>.bdic`), with no cookies. | Chromium's spell check dictionaries. Until you ask, Linux checks no spelling. |
| Ad and tracker lists | `easylist.to` (`/easylist/easylist.txt` and `/easylist/easyprivacy.txt`), only while Settings › Stedding › Privacy › **Block ads and trackers** is on (off by default). Each list is fetched again when its own expiry says (clamped to between one and fourteen days), and at once on **Update lists now**. | A conditional GET (If-None-Match, If-Modified-Since): no cookies, no cache, no query string, Chromium's own user agent. Nothing about the machine or the pages visited. | The filter lists. Nothing from them is built into the browser ([ADR 0030](decisions/0030-ad-and-tracker-blocking.md)). |
| Live folder of GitHub pull requests | `api.github.com` (`/search/issues`), only once the user makes a live folder with a token they made on github.com (Settings › Stedding › Sync and import), and nowhere else. It asks when the folder is made, every 10 minutes while a normal window of the profile is open, when such a window comes to the front, and on Refresh, never more than once a minute. Deleting the folder stops it and forgets the token. | Four HTTPS GETs, one per search (pull requests the user opened, is assigned, is asked to review or is mentioned in), with the token in the Authorization header, through the browser's own network context: no cookies, no cache shared with pages, nothing extensions see, nothing about the pages visited. The token is sealed by the system's key store and never synced. | The folder's list ([ADR 0036](decisions/0036-live-folders-for-github.md), `features/live-folders.md`). |
| Live folder of an RSS or Atom feed | The feed's address, as the user typed it, and where that site sends the request on to; only once the user makes a live folder of it (Settings › Stedding › Sync and import). It asks when the folder is made, every 30 minutes while a normal window of the profile is open, when such a window comes to the front and the feed was not read in the last 30 minutes, and on Refresh. Deleting the folder stops it. | One GET through the browser's own network context: no cookies, no referrer, no cache shared with pages, nothing extensions see, nothing about the pages visited. The tag and date the site gave with its last answer go back to it. The list of feeds is never synced. | The folder's posts ([ADR 0050](decisions/0050-live-folders-of-feeds.md), `features/live-folders.md` Lf14 to Lf20). |
| Sidebar sync through WebDAV or S3 | The address the user typed, and nowhere else, only while sync is set up there. Off by default. | The sync files, as plain text, with no cookies and no referrer ("Sync"). | The user's own storage carries the sidebar between computers ([ADR 0032](decisions/0032-sidebar-sync-through-webdav-or-s3.md)). |
| Live Caption and Live Translate | Live Caption, turned on in Settings' Accessibility section, downloads its speech engine and each language from Google's component updater (`update.googleapis.com`). Live Translate, under it, translates captions on the computer, for every pair of languages, and shows a caption it cannot translate untranslated. Chromium sends captions to `translation.googleapis.com` for a pair with no English or with Chinese (Taiwan) in it, and when the computer fails; Stedding does that only in a build with a Google API key, which it does not ship. | For the downloads, the same as "Component updates". Without a key, Live Translate sends nothing. A page cannot bring the engine or a language: its request to install them is refused, and it can use only what Live Caption has brought (`features/privacy.md` Q37). | Chromium's Live Caption; Live Translate with its Google path gated on a key (`features/privacy.md` Q19). |
| Web Push | Google's push service: `android.clients.google.com` to check in and register, then a standing connection to `mtalk.google.com`, from the first time a site you allow, or an extension, subscribes to push messages, and at each start while one is subscribed. | The id Google gives the profile's push service when it checks in, and each subscription's own. Google carries the messages; a site's are encrypted for that site. | Chromium's Web Push has no other service. |
| Search suggestions | The search engine you chose, only while **Send what you type to the search engine for suggestions** is on. A connection to it is kept ready. On Windows, a sign-in the engine's site has tied to this computer is also renewed ahead of your next visit. | What you type in the address field. With Google, also a random number that ties the letters of one entry together and is new after a minute without typing. Not the address of the page in front, unless it is the engine's own page of results. | Suggestions as you type. In a Space with its own session the request carries no cookies. The engine can mark one of them; its page is still not loaded before you press Enter (`features/privacy.md` Q33). |
| A passkey on a phone | `cable.ua5v.com` (Google) or `cable.auth.com` (Apple), whichever the phone names, when you choose to sign in with a phone. | An encrypted tunnel between the phone and this computer. | Chromium's way to reach a passkey on a phone. |
| A Google sign-in tied to this computer (Windows) | `accounts.google.com`, after you sign in on a Google page that asks for it, at each start and shortly before its cookies expire. | The cookies of that sign-in and a proof made with a key that stays on this computer. | Google's protection against a copied sign-in: its cookies are short-lived and only this computer can renew them. |
| Reading mode's voices | Google: `update.googleapis.com` and `edgedl.me.gvt1.com` for the engine that speaks (4.6 MB), the first time you press Play in Reading mode, or turn a language on in its voice menu, then with the other components while you have used Play in the last 90 days; `redirector.gvt1.com`, which sends the request on to a `*.gvt1.com` host near you, for the voices of the language it reads, as soon as the engine is there (two files, 27 MB, for English). | For the engine, the same as "Component updates". For a voice, a request for its file, whose name gives the language. Not the page. | Reading mode reads aloud on this computer. |
| Text in pictures | `update.googleapis.com` and `edgedl.me.gvt1.com` (Google), when something first needs it (65 MB on Linux). At once, when you have Reading mode open on a page and it finds no article there, or no text in a PDF, or you open it on a file from your computer. With the next check for components, when you open a PDF with a page that is a picture, or a screen reader needs the text of a picture. Deleted after 30 days without use. | The same as "Component updates". Not the picture, nor the document. | Chromium's reader of text in pictures, which runs on this computer (`features/privacy.md` Q40). |
| Google Lens | `lensfrontend-pa.googleapis.com` (Google), when you choose Google Lens. It is offered only with a Google API key of your own and Google as the search engine (`features/privacy.md` Q38). | A picture of the page on screen, and what you select in it. Not the page's address (`features/privacy.md` Q30). | The search you asked for. |
| Search image with Google | `lens.google.com` (Google), when you choose it in the full page menu, with Google as the search engine. Nothing is sent when the menu opens. Another engine that searches by picture gets the same, under its own name. | A copy of the picture, its address and its size. | The search you asked for (`features/privacy.md` Q38). |
| Address forms | `chromium-i18n.appspot.com` (Google), when Autofill fills an address you saved into a form with a list of states or provinces, or a payment sheet shows one. | The country's code. Not the address. | The names and codes of that country's regions. |
| Sign-in pages of public Wi-Fi | `www.gstatic.com` or `connectivitycheck.gstatic.com` (Google), only while **Show Stedding's own error pages** is off, when a page fails to load or is slow to. | A plain request, with no cookies. | Chromium's way to find the network's sign-in page. |

### Never

- No telemetry or metrics endpoint.
- No first-run ping with an installation or user id.
- No field-trial or experiment ("Finch") download. The field-trial testing config is off in
  every build (`features/privacy.md` Q10).
- No new-tab-page network request. The new tab page is local (`features/new-tab.md` N1): no
  sponsored tiles, no news feed, no background promotion.
- No search or address-bar keystrokes sent anywhere until the user submits. Search
  suggestions are off by default.
- No Autofill server query or vote. Chromium would ask `content-autofill.googleapis.com`
  about forms and report what was submitted; that is off (`features/privacy.md` Q14,
  `PrivacyDefaultsTest.AutofillAsksNoServer`). Autofill fills from its own heuristics.
- No certificate report. Once it enforces certificate transparency, Chrome can send Google
  a sample of certificates
  (`safebrowsing.google.com/safebrowsing/clientreport/chrome-sct-auditing`) after a lookup
  at `sctauditing-pa.googleapis.com`. Stedding enforces certificate transparency and
  reports nothing, whatever the Safe Browsing setting (`S-237`,
  `CertificateReportsTest.NoCertificateIsReported`).
- No check-in with Google's push service (`android.clients.google.com`) at start while no
  site or extension is subscribed to push messages, and no `accounts.google.com/ListAccounts`,
  not even from a fresh profile (`features/privacy.md` Q11, Q12;
  `QuietStartTest.AFreshProfileCallsNoGoogleService`). Web Push still works when a site the
  user allows subscribes to it (the table above).
- No report when you reset settings. Chromium offers, ticked, to send Google the start pages,
  the search engine and the names of the extensions a reset changed; Stedding has no such box
  and sends nothing (`features/privacy.md` Q29).
- No search page or results page loaded before you press Enter because of what you type. Chromium's hidden page of
  Google's search, loaded at the first letter, is off, and a results page is not loaded
  because the engine marked a suggestion (`features/privacy.md` Q33).
- No page's address sent to Google because of a yes to "Make searches and browsing better". An
  earlier version's Privacy Guide could take one; it counts nowhere, not with suggestions,
  Google Lens, Safe Browsing or a permission prompt (`features/privacy.md` Q30).
- No question to Google whether you may have AI Mode, and no AI Mode in the address row
  (`features/privacy.md` Q39).
- No request for an icon by the Passwords page to the sites it lists, nor by Settings to a
  search engine. An icon there is the one kept from a visit (`features/privacy.md` Q32). A
  profile's picture is the one built into the browser (Q31).
- Nothing from Translate to Google's Translate servers (`translate.googleapis.com`,
  `translate-pa.googleapis.com`). Pages are translated on the computer, by a script from
  the browser's own resources (`features/translate.md` Tr1). Translating a page keeps
  nothing for its site: the language pair is allowed for that page only, in memory (Tr7).
  Without a Google API key, which Stedding's builds do not carry, Translate does not ask
  for its language list and translates on the computer with the list it was built with
  (GitHub issue 133), and Translate selection, which sends the selected text to Google, is
  not offered (Tr16). A build with a key, built in or from the `GOOGLE_API_KEY`
  environment variable, asks for the list and offers Translate selection, as Chromium
  does. Settings › Languages shows Translate's settings worded for translation on the
  computer, with the languages downloaded for it and a way to remove each
  (`features/translate.md` Tr10, `features/privacy.md` Q19). Nor does Translate fetch the
  model of Chromium's Translate ranker from `www.gstatic.com`, which Chromium asks for at a
  fresh profile's first tab to decide when to hold back the offer to translate: the ranker
  is off, and Translate is offered by its own rules (`features/privacy.md` Q20).
- Nothing downloaded to tell a page's language. Chromium's TFLite language model comes from
  Google's optimization guide server (`optimizationguide-pa.googleapis.com`), only with a
  Google API key. Stedding does not use it, and detects a page's language on the computer
  with the built-in CLD3 (`features/translate.md` Tr15). The web's LanguageDetector, which
  needs that model, is unavailable.

An idle capture on a real login keychain is still owed (`BACKLOG.md` S-50).

## Crash reports

Stedding uploads no crash reports. Chromium's upload to Google is absent from these
unbranded builds, and Stedding runs no crash service of its own. A dump may remain on disk,
in the `Crashpad` folder of Stedding's data folder. An opt-in reporter would first need its
own ADR and an entry on this page.

## Certificates

A public authority's certificate must carry proof that it was written to the public
certificate-transparency logs, and Google's own sites accept only the keys Google pinned
for them (`S-236`, `S-237`). Both lists come with the certificate component update that
already brings the root store: nothing extra is fetched, and nothing is reported. A pin
list over ten weeks old turns pinning off; a transparency list over seventy days old turns
that check off. As in Chromium, an old list never makes the browser refuse every site. A
certificate from a root the user added needs neither check.

## Search

The welcome flow's first step lists search engines in a random order (`features/welcome.md`
W2). No engine has paid for a place; if that ever changes, this page and the release notes
will say so before it ships. Until a choice is recorded, a search goes to DuckDuckGo, in
every region. Skipping the step, or finishing the welcome flow without a pick, records
DuckDuckGo, so Chromium's own chooser does not open. Settings changes the engine any time.

Search suggestions are off. Settings › Stedding › Privacy › **Send what you type to the
search engine for suggestions** turns them on.

## Safe Browsing

Safe Browsing protects against phishing and malware. The standard (v4) implementation
downloads hashed prefix lists and contacts the server only for a hash-prefix match. Google
does not receive browsing history from that; it does receive occasional partial-hash
queries, and the client's IP.

In these builds the setting is on, but with no Google API key the list update is refused,
the local lists stay empty, and no page is checked, whichever mode is chosen. Settings ›
Privacy and security › Security says so, above the modes (`features/privacy.md` Q13,
`SettingsSecurityTest.ThePageSaysSafeBrowsingDoesNotWork`). The list requests still reach
Google. The chosen route, lists through stedding.dev with the key on the server
(`BACKLOG.md` S-75), is set aside for now.

The stance, once it is settled:

- **By default:** standard hash-prefix Safe Browsing that is shown to work. Shipping with
  phishing protection off is not a defensible default.
- **By choice:** turning it off, one switch, clearly explained.
- **Never:** the "Enhanced" mode, which sends full URLs and page content in real time. It is
  not offered, and a profile that had chosen it has standard protection
  ([ADR 0047](decisions/0047-no-google-service-without-a-key.md)).

## Google services that need a key

Some of Chromium's services are Google's and refuse a build without Google's API key.
Stedding's builds carry none, so they ask these for nothing and do not offer them
([ADR 0047](decisions/0047-no-google-service-without-a-key.md), `features/privacy.md` Q22
to Q28, Q34 and Q38):

- **the check of a downloaded file:** its address and hash are not sent;
- **the check of a sign-in against leaked passwords:** no name or password is sent, in any form;
- **the check of a page where you type a password saved for another site:** the page's address
  is not sent;
- **a page's voice input** (the Web Speech API): the page is told that there is no such
  service, and the microphone is not opened;
- **the enhanced spell check:** nothing typed is sent;
- **descriptions of pictures for a screen reader:** no picture is sent;
- **a page's location where the system gives none** (always on Linux; on the Mac with Wi-Fi
  off): the Wi-Fi networks around are not sent, and the page is told that no position is
  known. On the Mac and Windows a location you allow comes from the system's own service;
- **pages fetched ahead through Google's proxy,** which a page can ask for: there is no proxy,
  so the link loads when you open it, Google is not asked whether your network lets the proxy
  through, and Settings does not offer "Extended preloading";
- **Google Lens:** no picture of a page is sent.

Someone who gives the browser a key of their own, in the `GOOGLE_API_KEY` environment
variable, gets these services as Chromium has them.

## What 0.7.12 and earlier also send

The rest of this page is true of 0.8.0 and later. Up to 0.7.12 Stedding is as Chromium is in these
places, and each request goes to Google unless its line says otherwise.

Sent, and then refused because Stedding has no key:

- for a program you download, its address and hash;
- at every sign-in, whether or not you save the password, a short hash of the name and an
  encrypted copy of the name and password;
- when you type a password saved for one site on another, that page's address and the way to it;
- for a page's voice input, the sound: the microphone opens before the page is told that the
  service failed;
- once you have switched them on, what you type for the enhanced spell check, and a page's
  pictures for the image descriptions;
- for a location you allow where the system gives none (always on Linux; on the Mac with Wi-Fi
  off), the Wi-Fi networks around;
- when you choose Google Lens, which is offered with Google as the search engine, a picture of
  the page.

Sent, and whether Google refuses it was not measured:

- once you have chosen Enhanced protection, which Settings and the warning pages still offer,
  the addresses of the pages you open and some of their content;
- where a page asks for a link to be fetched ahead through Google's proxy, that request, and
  a question whether your network lets the proxy through.

Sent and answered:

- at each start with Google as the search engine, a question whether you may have AI Mode, with
  Google's cookies. Where Google says yes, an AI Mode button stands in the address field (seen
  in 0.7.11 on Linux);
- at the first letter you type with Google as the search engine, a request for Google's empty
  search page;
- a report of each component's and extension's download, a random number kept for each
  component, and the day of the last check. A new profile on Linux downloads 18 components, 21
  MB, not ten;
- on a Mac that has Google Chrome, that Chrome's brand code, four letters that say how it came
  to the computer, with each check for an update of a component; and, with **Reset settings**, a
  request by that code for the start settings Google keeps for it;
- with **Reset settings**, unless you untick its box, the start pages, the search engine and
  the names of the extensions it changed;
- with **Send feedback**, what its dialog lists: your words, the page's address, a picture and
  the system's logs;
- a yes to **Make searches and browsing better** in Settings' Privacy Guide, which lets the
  addresses of pages go with some of these requests;
- a request for a sharper picture, when you choose a picture for a profile;
- while spell check is on, as it is by default, the word list of each of your spell check
  languages that is not on the computer yet, without being asked (on Linux; on Windows for a
  language Windows cannot check);
- each time you open Reading mode, a request for the fonts in its menu, and, the first time,
  for the voices of the language it reads, before you press Play;
- with search suggestions on, what you type in a Space with its own session goes to the search
  engine you chose, Google or not, with the Shared session's cookies;
- the first time you open Reading mode, a request for its reader of text in pictures (65 MB);
  and, where a page asks for speech recognition on the computer and you click, one for that
  engine (about 210 MB for English).

To others than Google: the Passwords page asks each site it lists for its icon, and Settings
asks each search engine.

There is no **Report a Problem** up to 0.7.12. On Windows too, the copy of a PDF opened in the
system viewer stays until the system clears its temporary folder.

## Snapshots an early build left on disk

Early builds wrote an hourly snapshot of the sidebar into a `Sidebar Backups` folder in the
profile: every tab's address and title, in plain JSON. Current builds do not write it
(`SidebarNoBackupTest.AnHourOfAWindowWritesNoBackup`). Clear browsing data does not remove
a folder already there. Delete it by hand, or import one of its files with **Import
sidebar…** in Settings › Stedding › Sync and import.

## A Space's own cookies

A Space with a session of its own keeps its cookies, cache and site data in its own jar on
this disk (`features/sessions.md`). Several Spaces can share one session, and so one jar.
**Delete browsing data**, `chrome.browsingData` and deleting one site's data reach every
Space's jar, with the same time range and sites (sessions S24). **Clear Session Data…**
empties that jar for every Space that shares it: cookies and site data, the cache and
compiled scripts, and what sites leave beside them (compression dictionaries, private state
tokens, reporting and network-error-logging policies, which hosts asked for HTTPS only, and
the answers to cross-origin checks). The zoom you chose for a site in that session goes with it
(sessions S13). A jar stays while any Space names it, and also after its last Space has
moved to another session: Settings → Stedding → Spaces lists such a session with **Delete
Session…**, and **Delete browsing data** reaches it (sessions S43–S45). Deleting the Space
deletes the jar.

A Space's own session keeps sign-ins apart, not permissions. A site's permissions are the
profile's, in every Space: camera, location, notifications, and the devices and files a
site was allowed to use (a serial port, a USB or HID device, a Bluetooth device, a folder).
A device a site may use in one Space it may use in the others (`features/spaces.md` B47).

**Clear Site Cookies and Reload** (⌥⇧⌘R, Ctrl+Alt+Shift+R, or the command bar) deletes the
cookies of the page's site from the jar that tab uses, and from no other, then reloads the
tab. Site storage, cache, history and passwords stay (`features/commandbar.md` K24).

## Press again for Stedding

The first time a site or an installed app keeps one of Stedding's own keys, a message says
to press it again (`features/shortcuts.md` Z31). So that each shows it once, the profile's
`Preferences` file holds the sites and apps that have shown it, the newest 200 at most.
Nothing sends the list. **Delete browsing data** with "Browsing history" ticked clears all of
it, for any time range. A site from a private window is kept in memory for that session only.

## Dark pages

**Dark pages** (`features/dark-pages.md`) makes no network request and sends nothing. The
profile's `Preferences` file holds the switch, whether the address-row button is shown,
whether only a dark window darkens pages, the mode and the two site lists (Chromium's content setting `AUTO_DARK_WEB_CONTENT`, which
Stedding registers on desktop). The lists name sites the user chose, as bookmarks do.
Delete browsing data with "Site settings" ticked, and Reset settings, clear them (read in
the code, not yet run). A site chosen from a private window is kept in memory for that
session only. A page can learn that the reader prefers dark, the same signal a dark window
already gives, and, through a trick Chrome documents, that automatic darkening is on. It
cannot read the lists.

## Boosts

**Boosts** (`features/boosts.md`) makes no network request of its own and
sends nothing. A zapped element's rule (a CSS selector) and a site's own CSS are kept in the
profile's `Preferences` file on this computer, by site, as bookmarks name sites. With sync on,
its Boosts box, ticked by default, carries each site's rules and switch, and Boosts' own switch,
in this computer's sync file to the folder or storage the person chose, and applies the other
computers' (`features/sidebar-file.md` Sf74–Sf77); unticked, they stay here. A computer that
already synced gets the box ticked at the update, with a one-time notice and a button to turn
it off. The sidebar file an export writes does not carry them, and nothing else sends them
anywhere. Delete browsing data
does not clear them; Settings › Stedding › Boosts lists them and removes them. A page cannot
read them: they reach it as style sheets of the user's own, which are not in its DOM or its
list of style sheets; it can see only that an element is hidden or restyled. A zap made in a
private window is kept in memory for that session and never written. Boosts runs no script of
the user's on a page; the picker's own script runs out of the page's reach, in an isolated
world, only while the picker is up, and sends the browser only the picked element's tag, id,
classes and place among its siblings. A site's CSS may name images or fonts by address,
which are then fetched as the page's own requests would be.

## History and Downloads in the sidebar

The History and Downloads panels (`features/sidebar-panels.md`) make no network request;
the page is built into the browser. Site icons come from the profile's favicon cache, never
from a favicon server; a site with no icon there shows the default globe. File icons come
from the system. The History panel reads local history through Chromium's own handler,
which could read Google's web history only for a profile signed in with history sync, and
Stedding does not offer that ("Sync"). A page read in a peek is in History, as one in a
tab is; up to 0.7.12 it was not. Copy File puts a downloaded file on the clipboard
only when the user chooses it. Move to Trash moves a file to the system's Trash or Recycle
Bin rather than deleting it outright.

**Show recent screenshots in the Downloads panel** (off by default; `features/sidebar-panels.md`
Pn21) reads the folder the system saves screenshots to, and only while the panel is open.
It looks at the names, dates and, on the Mac, the system's own mark of the pictures there,
and shows the newest six of the last week. Nothing is copied, kept or sent. macOS may ask
first whether Stedding can read that folder.

## Pictures of pages in hover cards

Hovering a tab that is not on screen shows a small picture of its page (`features/pins.md`
H19–H23). Chromium's tab-preview images are on in Windows builds, as in Chrome there, and
Stedding turns them on for the Mac as well. The picture is taken when the tab leaves the
screen, and refreshed while the card of an awake tab is open. It is a JPEG in the browser's
memory: never written to disk, never put in the saved session, never sent. It goes when the
tab closes or the browser quits, so none comes back after a restart. A sleeping tab keeps a
picture it already had; a tab not shown in this run has none. Private windows work the
same way. Settings › Appearance › **Show tab preview images** turns the pictures off.
With **Show an essential's page live when you point at it** on (off by default; H35), the
picture of an awake essential is taken again about twice a second while its card is up, and
is held in memory in the same way.

## Report a Problem

Choosing **Report a Problem** (the app menu, and the Mac's and a Linux desktop's Help menu)
opens GitHub's new-issue form in a tab, with Stedding's and Chromium's versions, the
system's name and version and the processor in the address and, if you keep command-line
switches in Settings, the fact that you do but not which, so GitHub receives them before you
submit anything. The issue itself is sent only when you submit it, and needs a GitHub
account. Every "Send feedback" goes there too, not to Google, except where a policy turns
feedback off, and Chromium's own feedback page, `chrome://feedback`, does not open
(`features/menus.md` M20, M21).

## PDFs opened in the system viewer

**Open in the system viewer**, in the PDF viewer's More actions menu
(`features/toolbar.md` T65–T70), makes no network request. A local `.pdf` file opens as
itself. Any other PDF is copied from the bytes the viewer already holds into a new folder
of its own in the system's temporary folder, marked as from the web as a download is. On the
Mac and Linux the copy stays until the system clears its temporary folder. On Windows it is
deleted when the browser quits, unless another app has saved into it, has it open or put a
file beside it; then, or after a crash, it stays until the system clears that folder.
Chromium's "Open with system viewer" for a download leaves its file in
Downloads. A private or Guest window never writes a copy: there the item opens only a
local `.pdf` file.

## Apps made from pages

Making an app of a page (**Add to Dock…** on the Mac, **Install page as app…** on Windows;
`features/web-apps.md`) fetches only what the page names, in the page's own session: its
manifest (which may sit on another host), the icons the manifest lists, its favicons, and
the manifest's screenshots for the larger dialog. A later page of the app can cause the
manifest to be read again. No Google service is on the path: no install model, no web-app
sync, no preinstalled Google apps. The launcher, its signature, its icon and the Windows
shortcuts are made on this machine. The profile's `Preferences` file holds the cookie jar
of the Space the app was made in (`stedding.apps.jars`) and, on the Mac, the launcher its
Dock tile points at (`stedding.apps.dock_tiles`). Both go when the app is removed.

## How passwords and cookies are kept

Saved passwords and cookies are encrypted on the disk, with a key the system keeps: in the
login keychain on the Mac, in the desktop's keyring on Linux, and under the Windows account on
Windows. On Windows, tying that key to the browser itself (App-Bound Encryption) needs a copy
installed for every user, as in Chrome; in a copy installed for one user, any program that user
runs can ask Windows for it.

## A locked Space

Locking a Space (ADR 0049) hides its tabs in Stedding's interface until the system has asked who
is there. It encrypts nothing: history, downloads, the saved session, a backup and an extension
allowed to see your tabs have the Space's pages as before. Stedding asks the system and hears yes
or no; it never sees a fingerprint, a face or the password. That a Space was opened is not written
down, and the lock does not travel in sync.

## Imports from Dia and from Safari's export file

The welcome flow's first screen looks only at which browsers are on this computer: whether
Arc's files are there, and each other browser's folder, its list of profiles and whether it is
running. What they hold is read when you reach the Import step, before you press anything, to
say what an import would bring: Arc's sidebar, link rules and archive; from the others the
number of bookmarks, of cookies and, except on Linux, of saved logins, and whether there is
history. Logins and cookies are counted from temporary copies that are deleted at once. No
password or cookie is unsealed and no key is asked for until you press the button. Opening
Settings › Stedding reads the same files of Arc's, when they are there, for its import row.
On the Mac, Stedding never looks at Safari's data, which macOS keeps for Safari alone:
Chromium's own Safari importer is taken out (patch 0057), and Safari's export file is the way
in (`features/import.md` I46, I34).

Importing from Dia (welcome step 2) reads Dia's files on this computer: its bookmarks, and
copies of its history, logins and cookies made in a temporary folder that is deleted when the
read ends. Chrome and the browsers related to it go the same way. Passwords are unsealed only
when Passwords is left ticked and the button is pressed. On the Mac, macOS asks before it
hands over Dia's key; on Windows, the key is the one in Dia's Local State. The summary before
that reads no key.

Safari's export file is read where you chose it; Stedding neither copies nor deletes it.
Its passwords are plain text, so Passwords starts unticked. Ticked, they are held in memory
until saved in the profile's password store, and a saved password is never replaced.
Payment cards are never imported: the file is read only far enough to see that it holds
them. The bookmarks page is parsed in a utility process, and the passwords file by the
sandboxed CSV parser. Nothing an import reads is sent (`features/import.md` I28–I42).

## Sync

Stedding does not offer to sign the browser in to Google, even on a computer where
`GOOGLE_DEFAULT_CLIENT_ID` and `GOOGLE_DEFAULT_CLIENT_SECRET` are set
(`features/privacy.md` Q16, `BrowserSigninTest.NoOAuthClientTurnsSignInOn`). Signing in to
Google websites works as in any browser. Nothing offers tabs from other devices, which only
Google sync brings: neither the History page nor the History menu has "Tabs from other
devices" (`features/privacy.md` Q18). There is no Stedding account or server. A sync
service of our own is out of scope on the way to 1.0
([ROADMAP.md](ROADMAP.md#out-of-scope-for-this-ladder)).

**A file.** **Export Space…** writes one Space and **Export all Spaces…** every Space, to
Downloads; **Import sidebar…** reads either (`features/sidebar-file.md`). The file holds
each Space's name, icon, colours, whether it has its own session (and, for a named session,
its name and random id), and the addresses and titles of its pins, folders, essentials and
open tabs. It never holds history, cookies, passwords, extensions or anything in a Space's
own session. Stedding sends the file nowhere.

**Sync through a folder** is off by default, and it is not a sync service. Each computer
writes a file into a folder the user picks and reads the other computers' files from it;
the user's own sync tool or shared drive carries them. Stedding makes no network request
for it. The file holds Spaces (name, icon, colours, order, whether the Space has its own
session, and a named session's name and random id), pins (home address and the user's own
name; a pin with no name of its own is stored with its page's title, whether or not Open
tabs is on), pinned folders, essentials, a random install id (16 hex characters) and the
computer's name ("Mac" or "Windows PC" plus four characters of that id, or a name the user
typed). It never holds history, cookies, passwords, jars or the host name (Sf36). With
their boxes on, it also holds the settings and the extension list below, Boosts, and each
Space's open tabs. Each
computer's profile also keeps a record of the merged sidebar, the last ten batches for
Undo, and five backups (Sf7–Sf41,
[ADR 0029](decisions/0029-sidebar-sync-through-a-folder.md)). **Stop syncing** leaves the
sidebar as it is, keeps the five backups in the profile, and removes this computer's file
from the folder only if that box is ticked.

**Settings and Extensions** each have a box, ticked on the join sheet for a new join and
off for a computer that synced before them (Sf58–Sf69,
[ADR 0037](decisions/0037-settings-and-extensions-in-sync.md)). Settings adds Stedding's
own settings (those in Settings › Stedding), the sites routed to Spaces, and the keyboard
shortcuts, one set for Macs and one for Windows and Linux. Sync's own name, place and
sign-in, sizes measured against the screen, and what only a Mac or only Windows has stay on
each computer; Chromium's own settings never travel. Extensions adds the list of extensions
installed from the Chrome Web Store, each by its id and name, written to the person's own
sync place like the rest of the file, with no network request of its own. Only when the
person clicks **Install…** on an offer does Chromium's own Web Store installer ask the
Chrome Web Store (Google) for that extension's details and icon, to show its confirmation;
the extension is downloaded only after the person confirms there. No extension's data,
settings, logins, cookies, passwords or tokens travel, and nothing is removed because of
another computer.

**Open tabs** have a box of their own, ticked by default, for a new join and, with a
one-time notice, for a computer that synced before them; the welcome flow offers the same
choice (Sf78–Sf84, `PLAN.md` decision 51). With it ticked, each Space's open tabs, by
address and title, go into this computer's file and arrive asleep on the other computers.
A tab of a private window or a Blank Window never does, and nothing a page keeps (cookies,
form text, history) travels.

**Sync through WebDAV or S3.** In place of a folder, a profile can sync through a WebDAV
folder or an S3 bucket the user sets up, also off by default (Sf43–Sf57,
[ADR 0032](decisions/0032-sidebar-sync-through-webdav-or-s3.md)). Nothing for it ships
with the browser: no provider, address, key or sign-in client. Only then does Stedding make
network requests for sync, to the address the user typed and nowhere else: when a window
comes to the front, at most every 30 seconds; every 60 seconds while one is in front; on
**Sync now**; and when the synced sidebar changes. Never in the background. With sync off,
or through a folder, it makes none. The requests go from the browser process with no
cookies and no referrer, and no page, extension or DevTools sees them. They carry the same
files as a folder, as plain text: the join sheet says so, and the user's storage holds them
under its own terms. An address must be `https`; `http` is taken only for a loopback or
private-network address, and Stedding then says the password and the sidebar travel
unencrypted. A place anyone can read with no sign-in is refused. The password or keys stay
in the profile, encrypted with the system's key store, and are never in a sync file, a
backup, an export or a log. **Stop syncing** forgets them, and a copy of the profile on
another computer cannot read them.

## WebRTC

Chromium's default mDNS obfuscation of local IP addresses is kept: sites using WebRTC see
mDNS hostnames rather than LAN addresses, and calls still work. There is no setting for the
stricter policies VPN users want ("public interface only", "disable non-proxied UDP"); an
extension that sets Chromium's WebRTC IP-handling policy can apply them.

## Global Privacy Control

Stedding sends the GPC signal (`Sec-GPC: 1` and `navigator.globalPrivacyControl`) by
default, a legally meaningful opt-out in several jurisdictions. Settings › Stedding ›
Privacy › **Send Global Privacy Control** turns it off. The setting is for every profile,
and a change takes effect after a restart. A value you set for Chromium's
`GlobalPrivacyControlForce` flag in chrome://flags or on the command line stays in force
(`features/privacy.md` Q4).

## Links you open

Off until you turn it on, in Settings or the welcome flow's privacy step: some sites
credit a referral by these parameters, so removing them is your choice, not a default
(decided 2026-11-02). When it is on, a page you open from a link, a new tab, the address
field, a bookmark or another app loads without the tracking parameters a copied link loses
(`utm_*`, `fbclid`, `gclid` and the rest of one table, `features/copy-link.md` L2), and
History keeps the clean address. A link through a redirect page that carries its target in
its own address (Google's `/url`, Facebook's and Messenger's `l.php`, Instagram's `l.`,
Reddit's `out.`, YouTube's `/redirect`) goes straight to the target; the redirect page is
never requested. Both tables are compiled in; nothing is fetched. A shortener such as
`t.co` is never asked for its target, and is followed as any link is. Only a top-level
page's first address is rewritten: a page's own requests, frames, forms, reloads, back and
forward, and a server's redirects are left alone, so a page that needs a parameter can
still ask for it. The tab's navigation entry keeps the address the navigation started
with, which session restore writes to disk; History does not.
Settings › Stedding › Privacy › **Remove tracking from links you open** turns it on or off,
and **Sites that keep their links** exempts a site (`features/clean-links.md`;
`features/privacy.md` Q15).

## Ad and tracker blocking

**Block ads and trackers** (Settings › Stedding › Privacy; `features/blocker.md`,
[ADR 0030](decisions/0030-ad-and-tracker-blocking.md)) is off until the user turns it on,
there or in the welcome flow's Privacy step. Then Stedding fetches EasyList and EasyPrivacy
(the row above says what the request carries) and converts them on this computer into
rules Chromium's subresource filter blocks by. The lists, the rules made from them and a
LICENSE file naming each list stay in the `Stedding Blocker` folder of the data folder;
fetch times are in local state. Blocking keeps no per-site record of pages visited: the
"ads blocked" icon is not shown, and Chromium's per-site ads data is not written. The only
thing stored for a site is an exception the user made (the ADS content setting, in the
profile's `Preferences` file); one made in a private window stays in that window's memory.
Delete browsing data with "Site settings" ticked clears the exceptions. Turning blocking
off stops the fetches; the downloaded lists stay on disk.

## Extensions

Full Chrome extension compatibility is a core feature, with privacy consequences:

- Installing an extension talks to the Chrome Web Store. While one from the store is
  installed, the browser asks Google at each start and about every five hours whether it has
  an update, naming it by its id. No other question about your extensions is asked.
- Stedding does not read Chrome's external-extensions list (on Windows,
  `Software\Google\Chrome\Extensions`; on the Mac, Chrome's External Extensions folder), so
  it does not fetch an extension a Chrome installer registered there (`features/privacy.md`
  Q9). Stedding's own per-user External Extensions folder, policy-forced extensions and
  extensions the user installs are unaffected.
- An extension is third-party code running with the permissions you grant, and can read
  and transmit anything they allow. Stedding does not audit extensions beyond what Chromium
  does. Review permissions before installing.
- An extension runs in private windows only when you allow it, by Chromium's Allow in
  Incognito switch at chrome://extensions, off at install. Settings › Stedding › Privacy ›
  "Allow new extensions in private windows", off by default, turns that switch on for each
  extension installed from then on, from the Web Store, a .crx file or Load Unpacked; there
  it can see the pages a private window opens. Extensions you already have, updates,
  extensions installed by policy or by another program, and extensions that say they may
  not run in private windows keep their own switch (`features/private.md` V11).

## Defaults at a glance

| Behaviour | By default | By choice |
|---|---|---|
| Telemetry / metrics | None | — |
| Crash reports | None uploaded | — |
| Update checks | On, on the Mac and Windows ("The update check") | Settings › Stedding › Updates |
| Search engine | DuckDuckGo until the user chooses, at the welcome step or in Settings | Change any time |
| Cookies per Space | Every Space shares the profile's jar | A Space's own session keeps its own cookies, cache and site data on this disk ("A Space's own cookies", `features/sessions.md`) |
| Search suggestions | Off | Opt in |
| Show Stedding's own error pages | On: a failed navigation does not ask a web service what to show | Turn off |
| Third-party cookies | Blocked in normal windows | Allow per site, from the eye icon in the address row |
| Try HTTPS first | On (balanced mode) | Turn off |
| Quiet notification and location prompts | On | Turn off |
| Ad topics, site-suggested ads and ad measurement | Off, with no switch to turn them on | — |
| Safe Browsing | The setting is on (hash-prefix only), but page checks are not active: list updates are refused without an API key | Turn off |
| Google sync | Not available | — |
| Sidebar sync (a folder, or WebDAV or S3 storage) | Off. "Sync" says what the files hold | Settings › Stedding › Sync and import |
| WebRTC local IPs | Hidden (mDNS) | Stricter policies through an extension |
| Global Privacy Control | On, in every profile | Turn off. Takes effect after a restart |
| Tracking parameters on links you open | Left as written. Nothing fetched | Turn on, in Settings or the welcome flow: they are removed and known redirect pages skipped. Keep a site's links in Settings |
| Ad and tracker blocking | Off. Nothing fetched | Turn on (lists from easylist.to). Then off or on for any site |
| Boosts (zapped elements, a site's own CSS) | None. Nothing fetched or sent | Zap an element or type a site's CSS; kept on this computer, and with sync on carried in its own sync file under the Boosts box (ticked by default). Off for a site or everywhere in Settings; the box in Settings › Stedding › Sync |
| New-tab sponsored content | None. The new tab page makes no request | — |
| Extensions | None installed | The user installs them. Store traffic follows |
| Extensions in private windows | Not allowed | Each extension's switch at chrome://extensions, or Settings › Stedding › Privacy for the ones installed after it is on |

Settings › Stedding › Privacy holds the rows Stedding changes from Chromium, one control
each (`features/privacy.md`). Changing a default in this table needs an ADR in
[decisions/](decisions/) and a release-notes entry.

## Still to do

An unbranded build with no Google API key already leaves out metrics, crash upload to
Google, RLZ, the variations seed, Google sign-in and Sync, and Google's own updater.
Stedding's update check is separate ("The update check", below). No patch has changed
these yet:

| Still to do | Today |
|---|---|
| Network time queries off | On by default on desktop, and not gated on branding |
| No navigation prediction or preconnect | `net.network_prediction_options` defaults to standard preloading. A page you open often can be loaded ahead from your history while you type its address. Google's search page is not (`features/privacy.md` Q33), and Google's prefetch proxy is not used (Q34) |
| Component updates from our infrastructure | The component updater talks to Google, which sees the address each check comes from. It needs an endpoint swap (`BACKLOG.md` S-241) |
| No placeholder API keys in request URLs | The placeholder key is still appended to some Google requests |

## The update check

On the Mac, Stedding updates itself with Sparkle 2 from a signed feed in this repository
([ADR 0022](decisions/0022-sparkle-updates-the-mac.md), which partly supersedes
[ADR 0014](decisions/0014-github-releases-as-update-channel.md); `features/updates.md`).
It is the one endpoint this project deliberately adds, so it is described exactly. On
Windows the browser reads a feed of its own and runs the installer it downloads
([ADR 0023](decisions/0023-updates-on-windows-and-linux.md),
[ADR 0026](decisions/0026-a-windows-update-key.md)). The rows say where the two differ.

| | |
|---|---|
| Feed | Mac: `https://raw.githubusercontent.com/ysalitrynskyi/stedding-browser/main/updates/appcast.xml`, written by `tooling/publish-appcast` after a release. Windows: `updates/appcast-windows.xml` on the same host, written by `tooling/win/publish-appcast.ps1`. |
| Download | The release's own image, `https://github.com/ysalitrynskyi/stedding-browser/releases/download/v`*version*`/Stedding-`*version*`-arm64.dmg` (Mac) or `Stedding-`*version*`-win-x64.exe` (Windows), only when the feed lists a later version. On both platforms `github.com` redirects to `release-assets.githubusercontent.com`, which serves the file. |
| Sends | A plain HTTPS GET. On the Mac it carries Sparkle's user agent, which names the browser and its version. On Windows it goes through the browser's own network stack, with the cache disabled and Chromium's reduced user agent, which names Chrome's major version and the Windows platform. No cookies, no account, no install id, no machine id, no system profile (`SUEnableSystemProfiling` is off and the browser adds no parameters), nothing in the query. |
| Receives | The feed: each release's version, minimum system, size, and signature. |
| Frequency | Ten seconds after a launch when the last check is over an hour old, or there has been none, then every six hours while the browser runs. However often it is launched, a check the server answered is not repeated within the hour. On Windows a check that could not reach the feed does not count: the next comes within the hour, and a later launch checks at once. An update download that fails, or gets no byte for a minute, starts over ten seconds later, three tries in all; on the Mac each try reads the feed again. A check the user asks for (Stedding › Check for Updates… on the Mac, or Check for Updates in the command bar) runs when asked. Opening the About page checks only while automatic updates are on. |
| Default | On, with "Update Stedding automatically" in Settings › Stedding › Updates. |
| Verified | On the Mac, the image against the project's EdDSA public key before it is unpacked, and the feed's own signature; Sparkle then checks the new app's code signature. Only a bundle signed by a team starts the updater; a build signed ad hoc never runs it. On Windows, the feed and the installer are checked against the Ed25519 update key the build carries before either is used, and only a copy the installer put in place runs the updater. |

**What GitHub can see.** An IP address, a user agent (on the Mac, naming Stedding's
version; on Windows, Chrome's major version and the platform), and a timing pattern. Over
time that is enough to infer roughly where an installation is, which version it runs, and
that it is still running. That cost is written here: calling the check "no telemetry"
would be misleading.

**What it is not.** Not a check-in, a licence check or an analytics event. Nothing
identifies the installation, and the response is the same for everybody.

**Why GitHub.** The release files already live on GitHub, so the download is the release's
own image. An update service of our own would be infrastructure that sees who is asking.
If GitHub ever becomes unacceptable, the feed is one URL to move.

**Turning it off.** With "Update Stedding automatically" off, the Mac does not start
Sparkle at all: no request to GitHub until the user chooses Check for Updates. A version
downloaded before the switch went off still installs when the browser quits. On Windows the
same setting stops the scheduled checks, and a check already under way. A check the user
asks for still runs.
