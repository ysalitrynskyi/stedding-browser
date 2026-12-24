# 0047 — No Google service without its key

Status: Accepted (`PLAN.md` decision 54), amended 2026-12-24 (below)
Date: 2026-12-23

## Context

Several services Chromium offers are Google's and answer only a build that carries Google's API key. Stedding's builds carry Chromium's placeholder, so each request is refused, after what it holds has been sent. On 2026-12-23 a network log of a fresh profile of 0.8.0's code (Linux, `linux-release`), with local pages only, showed:

- a downloaded program: `POST https://sb-ssl.google.com/safebrowsing/clientreport/download`;
- a sign-in, whether or not the password is saved: `POST https://passwordsleakcheck-pa.googleapis.com/v1/leaks:lookupSingle`;
- a page's voice input: the microphone opened, and its sound sent to `https://www.google.com/speech-api/full-duplex/v1/up`, before the page was told of a network error.

By reading the code, four more go the same way: the enhanced spell check, which sends what is typed; the check made when a password saved for one site is typed on another, which sends that page's address and the way to it (`sb-ssl.google.com/safebrowsing/clientreport/login`); the descriptions of pictures a person with a screen reader can switch on, which send the pictures; and a page's location where the system gives none, which sends the Wi-Fi networks around (always on Linux; on the Mac with Wi-Fi off). Enhanced protection sends the addresses of pages, and some of their content, as they are opened.

## Decision

1. **A service of Google's that refuses a build without its key is asked for nothing by such a build.** The check is Chromium's `google_apis::HasAPIKeyConfigured()`, as on-device translation already uses it ([ADR 0038](0038-on-device-translation.md)). It covers the check of a download, the two checks of passwords, voice input, the enhanced spell check, the descriptions of pictures and the location service.
2. **What is not asked is not offered:** Settings has no switch for the check of sign-ins, and the right-click menu no "Use enhanced spell check"; neither has "Get image descriptions from Google". A page that asks for voice input or a location gets the web's own error for a service that is not there, at once, and voice input asks for no microphone.
3. **Enhanced protection is removed,** with a key or without: it is not in Settings nor offered on a warning page, and a profile or a policy that chose it has standard protection. `docs/PRIVACY.md` never had it on by default.
4. **A person's own key brings Chromium's behaviour back,** through the `GOOGLE_API_KEY` environment variable Chromium reads, for all but Enhanced protection.

Standard Safe Browsing's list requests stay as they are until BACKLOG S-75 settles where the lists come from.

## Consequences

- Nothing that worked stops working: each request was refused before.
- Two of the changes are in `content/` and `services/device`, a condition each (`speech_recognition_manager_impl.cc`, `location_provider_manager.cc`).
- Chromium's own tests of Enhanced protection and of the descriptions of pictures, and those of the location service that give an empty key, do not hold in this series. No suite of Stedding's runs them.
- On Linux a page's location request fails at once. A source of location of the system's own, GeoClue, would be a feature of its own.

## Amendment, 2026-12-24

A second look at what these builds ask Google for added the following.

- **Decision 1 also covers** the proxy through which a page can ask the browser to fetch links ahead, the larger copies of the profile pictures, and Google Lens, which sends a picture of the page (privacy Q38). The profile pictures need no key; they are held to the same check so that one rule says what a build without a key asks for.
- **Decision 2:** Settings has no Privacy Guide. Its steps were Enhanced protection, which is not offered, hints about pages, which only a build with Google's own keys gets, and third-party cookies, which has its own page. A yes to "Make searches and browsing better" that an earlier version took there, or that a policy gives, counts nowhere. "Extended preloading", which goes through Google's proxy, is not offered.
- **No report of settings and no feedback goes to Google, with a key or without** (decision 5). Google takes the report of Reset settings without a key (seen on 2026-12-24), so the check would not have stopped it, and nobody at Google works on this browser. Its box is gone and nothing is sent. Chromium's feedback page does not open.
- **Nothing asks Google who may have a feature.** AI Mode is off for everybody ([ADR 0020](0020-no-bundled-model.md), privacy Q39), so its question at each start is gone; this does not depend on a key. The other services that would ask need an account in the browser or Google's own keys, and no build has either.
- **Consequences:** a profile picture is a little less sharp where it is drawn large on a dense screen. Whether the proxy refused these builds before was not measured. The question Chromium asks the Web Store every day about the installed extensions needs Google's own keys, so it was never asked. AI Mode's question was found by reading after a measurement had missed it: that profile searched with DuckDuckGo. A measurement of a start is made with Google as the search engine too.
