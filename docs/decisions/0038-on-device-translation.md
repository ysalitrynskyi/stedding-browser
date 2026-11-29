# 0038 — Pages are translated on the computer

Status: Accepted, option A (the owner, 2026-11-29: "Yes, plan it"). Planned for 0.7.4
(`docs/features/translate.md`, BACKLOG S-577, GitHub issue 133).
Date: 2026-11-29

## Context

Chromium's Translate fetches its script from `translate.googleapis.com` and translates through
Google's servers with an API key. Google's keys for Chromium are not for builds that others
download, so Stedding carries none, and since 0.7.3 Translate's settings are hidden and no page
is translated (privacy Q19, S-569). Issue 133 asked for translation.

Chromium also carries an on-device translator: TranslateKit, which Chromium downloads through
its component updater for the web's Translator API. It is in Stedding's builds already, and it
works there with no key (measured 2026-11-29; `docs/features/translate.md`).

ADR 0020 says that a feature that gives page content to a model, even a local one, needs an ADR
of its own, and is opt-in and clearly labelled. This is that ADR.

## Decision

**A**, the owner's choice on 2026-11-29. Options considered:

- **A. Chromium's on-device translator.** Chromium's Translate UI stays. A script of Stedding's
  own stands in for the one Chromium fetches, and translates through TranslateKit on the
  computer. No cost, no server, no page text leaving the machine, 40 languages. The engine
  (21 MB) and each language (78 MB for English–German) come from Google's component updater the
  first time they are needed. TranslateKit is Google's closed binary.
- **B. Google's paid translation service through stedding.dev,** with the key on the server
  (as planned for Safe Browsing, S-75). The best quality and Chromium's script as it is, but
  every translated page's text goes to Google through Stedding's server, at $20 per million
  characters past the first 500,000 a month.
- **C. A hosted engine,** as Brave and Vivaldi run Lingvanex on their own servers. Page text
  goes to a server Stedding pays for, under a paid licence.
- **D. Mozilla's open engine and models** (Bergamot, MPL-2.0), as Firefox translates. On the
  computer and free of Google, but Stedding would build, ship and update the engine and host the
  models itself.

Why A: it is the only option where nothing is sent and nothing is paid, and the engine is
already in the build. It is opt-in in ADR 0020's sense: nothing is translated, and no language
is downloaded, until the person clicks Translate, and the bubble says the work is done on this
computer.

## Consequences

- One patch changes Chromium's Translate where it needs the key: `translate_script.cc` (the
  script from the resource bundle), `translate_manager.cc` and `translate_language_list.cc`
  (the key gates and the language list), and Settings › Languages (S-569's rows come back).
- Plain http pages cannot be translated this way, because the Translator interface exists only
  in secure contexts (translate Tr12).
- `PRIVACY.md` gains rows for the downloads, and for the Translator API that websites can
  already use.
- If Google stops serving TranslateKit to browsers other than Chrome, or says it may not be used
  in them, D is the way on. Chromium's Translate UI and Stedding's script stay, and only the
  engine under the script changes.

## Open

TranslateKit's component comes with no licence file, and Google's documentation for the
Translator API names no terms for it. Chromium's own code registers the component and Google's
servers send it to Stedding. What Google says about other browsers using it is checked before
the feature ships.

Found on 2026-11-29: Google's update server answers a request that names the updater as
Chromium with the same TranslateKit package as one that names Chrome, and Chromium's issue
tracker took a Chromium (Debian) user's TranslateKit bug without objection: a Google engineer
confirmed which builds exist and took the issue (Chromium issue 570740222, October 2026). It
also shows that no Windows-on-ARM TranslateKit is built. No licence text or terms were found;
that is still open.
