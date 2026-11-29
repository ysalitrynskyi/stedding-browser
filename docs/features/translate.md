# Feature: Page translation, on this computer

Status: **being built for 0.7.4**: Tr1-Tr3, Tr5, Tr6 built, Tr4, Tr7, Tr12 partial (patch 0207); the rest planned. (the owner, 2026-11-29: "Yes, plan it"; `PLAN.md` decision 30,
ADR 0038, BACKLOG S-577, GitHub issue 133). Nothing here is built yet.

Chromium's Translate needs a Google API key that Stedding's builds cannot carry, so 0.7.3 hides
its settings and no page is translated (privacy Q19, S-569). This feature keeps Chromium's
Translate UI and replaces the one part that needs the key, the script Chromium fetches from
`translate.googleapis.com`, with a script of Stedding's own that runs on Chromium's on-device
translator (TranslateKit, the engine behind the web's Translator API). Page text never leaves
the computer.

## What was measured (2026-11-29)

On the 0.7.3 release build on the Mac, headless, with a fresh profile, through DevTools, in an
isolated world like Translate's own:

- With no key, `Translator` is there on an https page. Spanish to English: the engine and the
  language downloaded in 5 s and the sentence came back right. Chinese to English: 22 s, right.
- `Translator.create` is refused without a user gesture while the language is still
  downloadable ("NotAllowedError"), and needs none once the language is on the computer.
- On a page that is not a secure context, `Translator` is not exposed (its interface is
  `SecureContext`).
- The engine is 21 MB and English–German is 78 MB, each downloaded once, from Google's
  component updater (`update.googleapis.com`), which Stedding already uses (`PRIVACY.md`).
- Translating a Wikipedia article text node by text node (1,451 nodes, 24,891 characters, all
  at once) took 14.1 s, and the first 40 nodes 0.29 s. It glued words at link boundaries
  ("abgekürzt alsBrowser, ist einAnwendung") and broke word order across them.
- Inline markup survives: "often shortened to `<a i=0>browser</a>`, is an
  `<a i=1>application</a>`" came back as "häufig auf `<a i=0>browser</a>` gekürzt ist, ist eine
  `<a i=1>Anwendung</a>`". Two paragraphs sent as one text came back as one line.
- For websites, `Translator` and `LanguageDetector` already report "downloadable" in 0.7.3;
  `Summarizer` and `LanguageModel` report "unavailable"; `Writer`, `Rewriter` and
  `Proofreader` are not exposed.

## Behaviours

| Id | Behaviour | Test | State |
|---|---|---|---|
| Tr1 | Chromium's Translate works with no Google API key. `TranslateScript` loads Stedding's script from the resource bundle instead of fetching `translate_a/element.js`, and Translate's `HasAPIKeyConfigured()` gates become "on-device translation can run here". No request goes to `translate.googleapis.com` or `translate-pa.googleapis.com`, before, during or after a translation. | browser: `OnDeviceTranslateTest.APageTranslatesOnTheComputer` (no request to Google's Translate servers) | built · patch 0207 |
| Tr2 | The script provides `google.translate.TranslateService`, the interface Chromium's own `translate.js` calls: `isAvailable()`, `translatePage(source, target, onProgress)`, `restore()` and `getDetectedLanguage()`, on top of `Translator`. Chromium's `translate.js`, `TranslateAgent` and its isolated world stay as they are. | browser: `OnDeviceTranslateTest.APageTranslatesOnTheComputer` | built · patch 0207 |
| Tr3 | One request per block element: its text, with each inline element as a numbered tag (`<a i=0>`…`</a>`), is translated as one, and the tags in the result put each piece back into its own element, so links, emphasis and their order survive. Leading and trailing white space of each piece is kept. Paragraphs are never joined into one request. | browser: `OnDeviceTranslateTest.APageTranslatesOnTheComputer` (one request per block, the link's text back in the link) | built · patch 0207 |
| Tr4 | What is on screen goes first, then the rest of the page. Text added later (infinite scroll, a reply opening) is translated as it appears, until Show original. How long the first screen may take: TBD, set from a measurement on the real build. | browser: `OnDeviceTranslateTest.APageTranslatesOnTheComputer` (text added later) | partial · on-screen blocks go first and later text is translated; the first screen's time is TBD, from a measurement on the real build |
| Tr5 | `title`, `alt`, `placeholder` and `aria-label` are translated. A form field's value, editable text, `<code>`, `<pre>`, `translate="no"` and the class `notranslate` are left alone. | browser: `OnDeviceTranslateTest.APageTranslatesOnTheComputer` | built · patch 0207 |
| Tr6 | Show original puts every piece of text and every attribute back as it was, and a second Translate works again. | browser: `OnDeviceTranslateTest.APageTranslatesOnTheComputer` | built · patch 0207 |
| Tr7 | Offered by an icon only (the owner, 2026-11-29: "Icon only"). When the page's language is not one the person reads and it can be translated here, a translate icon shows at the right end of the address field, and in the sidebar's address when "Show the address in the sidebar" is on (sidebar Y46). A click translates into the person's language and opens Translate's bubble: progress, Show original, the target language, Always translate *language*, Never translate *language*, Never translate this site. No bubble opens by itself. The icon is Chromium's neutral translate glyph (`omnibox::kTranslateIcon`), in the address field, the bubble, the page menu's row and Translate's toast, never Google Translate's G or logo (the owner, 2026-11-29, option B of rendered options). | browser: `OnDeviceTranslateTest.NoBubbleOpensByItself`, `OnDeviceTranslateTest.TheIconIsTheNeutralGlyph`, `OnDeviceTranslateTest.TheIconTranslatesAndOpensTheBubble` | partial · the icon, its look and its click are built (patch 0207); the icon in the sidebar's address (Y46) is owed |
| Tr8 | With the address row hidden: the page menu's "Translate page…", the right-click "Translate to *language*" and the command bar's "Translate Page" and "Show Original" rows do the same. | browser: `OnDeviceTranslateTest.TheIconTranslatesAndOpensTheBubble` (the page menu's Translate is the same command) | partial · the page menu's Translate translates at once (patch 0207); the right-click row and the command bar's rows are owed |
| Tr9 | The first translation into a new language (the owner, 2026-11-29: "Say the size, then go"): the click starts the download at once and the bubble says "Downloading German for translation on this computer (78 MB)" with its progress, then translates. The size is the component's own, never a number written in the code. The browser downloads the language through the component updater, so the page's script needs no user gesture. Cancel stops the download and leaves the page as it was. A failed download says so in the bubble, with Try again. | browser: `OnDeviceTranslateTest.TheFirstTranslationSaysTheSizeAndDownloads`, `OnDeviceTranslateTest.AFailedDownloadOffersTryAgain` (not written yet) | planned · BACKLOG S-577 |
| Tr10 | Settings › Languages shows Translate's rows again when translation can run here (S-569 hid them only for a build with no key): offer to translate, translate into, the Always and Never lists. Below them, "Downloaded for translation" lists each language with its size and Remove; the engine goes with the last language. | browser: `SettingsLanguagesTest.TranslateRowsShowWithOnDeviceTranslation`, `SettingsLanguagesTest.ADownloadedLanguageCanBeRemoved` (not written yet) | planned · BACKLOG S-577 |
| Tr11 | Only the languages TranslateKit has are offered (40 on 2026-11-29, by Chrome's documentation). A page in any other language shows no icon, and the page menu's row says that this language cannot be translated on this computer. | unit: `SteddingTranslateLanguagesTest.OnlyTranslateKitLanguagesAreOffered` (not written yet) | planned · BACKLOG S-577 |
| Tr12 | A page that is not a secure context (plain http) is not offered: no icon, and the page menu's row says translation needs a secure (https) page. Translating such pages through the browser process instead is a later row. | browser: `OnDeviceTranslateTest.APlainHttpPageIsNotOffered`; unit: `TranslateServiceTest.CheckTranslatableURL` | partial · no icon (patch 0207); the page menu's row saying why waits for Tr8 |
| Tr13 | Once a language is downloaded, translation works with no network. | browser: `OnDeviceTranslateTest.ADownloadedLanguageWorksOffline` (not written yet) | planned · BACKLOG S-577 |
| Tr14 | Private windows translate too, and keep nothing: no Always or Never choice made there is saved. A downloaded language is the computer's, shared with normal windows. | browser: `OnDeviceTranslateTest.APrivateWindowSavesNoChoice` (not written yet) | planned · BACKLOG S-577 |
| Tr15 | The page's language comes from Chromium's detector in the renderer (CLD3, which is built in, or the TFLite model where Chromium turns it on). Which one Stedding runs, and whether it downloads anything, is checked before building and written in `PRIVACY.md`. | unit: `SteddingTranslateLanguagesTest.DetectionNeedsNoKey` (not written yet) | planned · BACKLOG S-577 |
| Tr16 | The main frame is translated; frames inside it are left as Chromium's Translate leaves them. Translating a selection ("Translate selection to…") needs Google's server and stays hidden. | browser: `OnDeviceTranslateTest.FramesAndSelectionsAreLeftAlone` (not written yet) | planned · BACKLOG S-577 |
| Tr17 | A shortcut for Translate page and Show original, its chord chosen with the owner when the icon and the bubble are shown as rendered options; `docs/SHORTCUTS.md` lists it. | browser: `OnDeviceTranslateTest.TheShortcutTranslatesAndShowsTheOriginal` (not written yet) | planned · BACKLOG S-577 |

## What it costs, and what it sends

- Page text goes only to the engine on the computer. No page text, address or language choice
  is sent anywhere.
- The engine (21 MB, once) and each language (78 MB for English–German) come from Google's
  component updater the first time a person translates into that language, and never before.
  `PRIVACY.md` gains a row for them when this is built.
- Websites can already ask for the same engine through the Translator API, with a click on
  their page (measured above). That is Chromium's web platform, kept as Chrome has it; the
  `PRIVACY.md` row says so too.

## Before building

- Prove the seam on a build: Stedding's script under Chromium's `translate.js`, one https page,
  one language, through the real icon.
- Check what Google says about using TranslateKit in a browser other than Chrome (ADR 0038,
  "Open").
- Show the icon, the bubble with its download line, and the Settings rows as rendered options,
  light and dark, on both platforms, for the owner to pick.
