# Feature: Page translation, on this computer

Status: **being built for 0.7.4**: Tr1-Tr3, Tr5, Tr6, Tr16 built; Tr4, Tr7, Tr8, Tr12 partial
(patch 0207); the rest planned (the owner, 2026-11-29: "Yes, plan it"; `PLAN.md` decision 30,
ADR 0038, BACKLOG S-577, GitHub issue 133).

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
- Read in the code, not measured: Chromium also answers "downloadable" for a pair that is on the
  computer when the site has not used that pair before and either language is neither English
  nor one of the person's languages (`TranslationManagerImpl` masks it; the pairs a site has
  used are kept in the profile's INITIALIZED_TRANSLATIONS setting). Translate's script, in the
  page's frame, is asked the same way; when the person asks Translate, the browser allows that
  pair for that page only, in memory, and writes nothing to that setting (Tr7).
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
| Tr1 | Chromium's Translate works with no Google API key. `TranslateScript` loads Stedding's script from the resource bundle instead of fetching `translate_a/element.js`, and Translate's `HasAPIKeyConfigured()` gates become "on-device translation can run here" (`translate::stedding::TranslateRunsHere`), except Translate selection's, which keeps the key (Tr16). No request goes to `translate.googleapis.com` or `translate-pa.googleapis.com`, before, during or after a translation. | browser: `OnDeviceTranslateTest.APageTranslatesOnTheComputer` (no request to Google's Translate servers), `OnDeviceTranslateTest.TheCountSeesTranslatesOwnFetches` (the count sees Translate's own fetches of its script and language list); components: `TranslateScriptTest.SteddingOnDeviceScriptFetchesNothing` | built · patch 0207 (translating a language not yet on the computer is Tr9) |
| Tr2 | The script provides `google.translate.TranslateService`, the interface Chromium's own `translate.js` calls: `isAvailable()`, `translatePage(source, target, onProgress)`, `restore()` and `getDetectedLanguage()`, on top of `Translator`. Chromium's `translate.js`, `TranslateAgent` and its isolated world stay as they are. | browser: `OnDeviceTranslateTest.APageTranslatesOnTheComputer` | built · patch 0207 |
| Tr3 | One request per run of text in a block element: the block's text between its line breaks and the blocks inside it, with each inline element that holds some of it as a numbered tag (`<a i=0>`…`</a>`), and anything else inside the run (code, an image, a word marked notranslate, an inline-block) as an empty numbered tag, so links, emphasis, what is left alone and their order survive and no words are glued. Leading and trailing white space of each piece is kept. Paragraphs, and the lines on either side of a line break, are never joined into one request. Words the engine puts outside a tag where the page has no text, such as before a link that starts a run, are kept in a text node of their own beside the tag; when the run starts or ends after or before a line break inside that tag, they stay on the run's line inside it. When the tags do not come back as they went, each text node is translated on its own, from its own text. | browser: `OnDeviceTranslateTest.APageTranslatesOnTheComputer` (one request per block, the link's text back in the link), `OnDeviceTranslateTest.InlineElementsKeepTheirPlaces`, `OnDeviceTranslateTest.AMovedTagIsTranslatedOnce`, `OnDeviceTranslateTest.WordsOutsideATagAtARunsEdgeStay` | built · patch 0207 |
| Tr4 | What is on screen goes first, then the rest of the page. Text added later (infinite scroll, a reply opening), also while the page is still being translated, is translated as it appears, until Show original. The engine is held only while there is text to translate, so a translated page left open keeps no translation service running (Chromium runs only a limited number at once, one for each site). How long the first screen may take: TBD, set from a measurement on the real build. | browser: `OnDeviceTranslateTest.APageTranslatesOnTheComputer` (text added later), `OnDeviceTranslateTest.TextAddedWhileTranslatingIsTranslated`, `OnDeviceTranslateTest.ATranslatedPageKeepsNoEngine` | partial · on-screen blocks go first, later text is translated, also during the first pass, and no engine is kept; the first screen's time is TBD, from a measurement on the real build |
| Tr5 | `title`, `alt`, `placeholder` and `aria-label` are translated. A form field's value, editable text, `<code>`, `<pre>`, `translate="no"` and the class `notranslate` are left alone. A form field's placeholder, title and aria-label are left alone too when the field, or what is around it, is marked. | browser: `OnDeviceTranslateTest.APageTranslatesOnTheComputer` (title, alt, aria-label, placeholder; `<code>`, `<pre>`, translate="no", notranslate, editable text, fields marked or inside a marked region) | built · patch 0207 |
| Tr6 | Show original puts every piece of text and every attribute back as it was and takes away every text node it added, so the page has exactly the nodes it had, and a second Translate works again. Choosing another language, or another source language, on a translated page translates the page's own text again, never the earlier translation. | browser: `OnDeviceTranslateTest.APageTranslatesOnTheComputer`, `OnDeviceTranslateTest.WordsOutsideATagAtARunsEdgeStay`, `OnDeviceTranslateTest.AnotherLanguageTranslatesThePageAgain` | built · patch 0207 |
| Tr7 | Offered by an icon only (the owner, 2026-11-29: "Icon only"). When the page's language is not one the person reads and it can be translated here, a translate icon shows at the right end of the address field, and in the sidebar's address when "Show the address in the sidebar" is on (sidebar Y46). A click translates into the person's language and opens Translate's bubble: progress, Show original, the target language, Always translate *language*, Never translate *language*, Never translate this site. No bubble opens by itself. A page is translated only when the person asks: a click, a language they chose to Always translate, or a link followed from a page they translated. A link from Google Search that carries hrefTranslate translates nothing by itself; the page is offered as any other. A pair on the computer translates on any site, the first time too, also when the page's language is not one of the person's: the person's Translate allows the pair for that page only, in memory; the page is given no user activation, and nothing is kept for the site (Chromium's per-site record of the pairs a site has used is not written, and the site's next page is told what it was told before). The icon is Chromium's neutral translate glyph (`omnibox::kTranslateIcon`), in the address field, the bubble, the page menu's row, the right-click row, Translate's toast and a Translate button pinned to the WebUI toolbar (chrome://flags#webui-toolbar), never Google Translate's G or logo (the owner, 2026-11-29, option B of rendered options). | browser: `OnDeviceTranslateTest.NoBubbleOpensByItself`, `OnDeviceTranslateTest.TheIconIsTheNeutralGlyph`, `OnDeviceTranslateTest.TheBubbleMenuAndToastShowTheNeutralGlyph`, `OnDeviceTranslateTest.TheRightClickRowTranslatesWithTheNeutralGlyph`, `OnDeviceTranslateTest.APinnedTranslateHasAWebUIToolbarButton`, `TranslateToolbarIconTest.TheWebUIToolbarDrawsTheNeutralGlyph`, `OnDeviceTranslateTest.TheIconTranslatesAndOpensTheBubble`, `OnDeviceTranslateTest.ALinkFromGoogleTranslatesNothingByItself`, `OnDeviceTranslateTest.APairOnTheComputerTranslatesOnASiteNewToIt`; unit: `TranslateManagerTest.SteddingHrefTranslateTranslatesNothingByItself` | partial · the icon, its look (address field, bubble, page menu, right-click row, toast, WebUI toolbar) and its click are built (patch 0207); the click translates a pair already on the computer, on any site; a language not yet on the computer waits for Tr9; the icon in the sidebar's address (Y46) is owed |
| Tr8 | With the address row hidden: the page menu's "Translate page…", the right-click "Translate to *language*" and the command bar's "Translate Page" and "Show Original" rows do the same. A translation started for a page whose language is not known ends in Translate's could-not-detect error (UNKNOWN_LANGUAGE) with the page unchanged; the engine is never asked for "auto". Translate into the page's own language ends at once in Translate's identical-languages error (IDENTICAL_LANGUAGES), shown in the bubble, with nothing run in the page. While the page's language is Unknown, the bubble starts no translation: its Translate (the target tab, Enter, Try again, the target view's Translate) opens the page-language view, whose Translate stays disabled until a language is chosen. Detecting the language on the computer is a later row. | browser: `OnDeviceTranslateTest.TheIconTranslatesAndOpensTheBubble` (the page menu's Translate is the same command), `OnDeviceTranslateTest.TheRightClickRowTranslatesWithTheNeutralGlyph`, `OnDeviceTranslateTest.AnUnknownLanguageIsSaidToBeUnknown`, `OnDeviceTranslateTest.TheSameLanguageIsSaidAtOnce`; unit: `TranslateBubbleViewTest.SteddingUnknownSourceAsksForTheLanguage` | partial · the page menu's Translate and the right-click "Translate to *language*" row translate at once, and an unknown or identical language is said (patch 0207); the command bar's rows are owed |
| Tr9 | The first translation into a new language (the owner, 2026-11-29: "Say the size, then go"): the click starts the download at once, and while the page's languages are shown the bubble says "Downloading German for translation on this computer (78 MB)" with a progress bar and Cancel, then translates (the owner, 2026-11-30: "Build it, standard look"). The size is the component updater's own (`total_bytes` of each missing component, summed once each has reported one), never a number written in the code; until then the line names the language without a size. Two languages read "German and French". The browser asks the installer and the component updater for the engine and the packs, as `Translator.create` does (`on_device_translation::TranslationDownload`), so the page's script needs no user gesture and the page is untouched while it waits. A failed download says "Could not download German for translation" with Try again (Translate's `NETWORK` error). Cancel, and Show original while waiting, leave the page as it was and stop waiting; the component updater cannot stop one download, so it finishes in the background and the language stays on the computer. A new page or another translation drops the wait. The page's script asks the engine only for a pair Chromium reports available here. | browser: `OnDeviceTranslateDownloadTest.TheFirstTranslationSaysTheSizeAndDownloads`, `OnDeviceTranslateDownloadTest.AFailedDownloadOffersTryAgain`, `OnDeviceTranslateDownloadTest.CancelLeavesThePageAsItWas`, `OnDeviceTranslateTest.ALanguageNotOnTheComputerIsNotAskedOfTheEngine`; unit: `TranslateBubbleViewTest.SteddingTheDownloadLineSaysTheSizeOnceKnown`, `TranslateBubbleViewTest.SteddingNoDownloadLineWithoutADownload` | built · BACKLOG S-577: the download with a real update server is not checked yet; Cancel does not stop the download itself |
| Tr10 | Settings › Languages shows Translate's rows again when translation can run here (S-569 hid them only for a build with no key): offer to translate, translate into, the Always and Never lists. Below them, "Downloaded for translation" lists each language with its size and Remove; the engine goes with the last language. | browser: `SettingsLanguagesTest.TranslateRowsShowWithOnDeviceTranslation`, `SettingsLanguagesTest.ADownloadedLanguageCanBeRemoved` (not written yet) | planned · BACKLOG S-577 |
| Tr11 | Only the languages TranslateKit has are offered (40 on 2026-11-29, by Chrome's documentation). A page in any other language shows no icon, and the page menu's row says that this language cannot be translated on this computer. | unit: `SteddingTranslateLanguagesTest.OnlyTranslateKitLanguagesAreOffered` (not written yet) | planned · BACKLOG S-577 |
| Tr12 | A page that is not a secure context (plain http) is not offered: no icon and no right-click row, and the page menu's row says translation needs a secure (https) page. The page's language is still detected and reported there, and an extension's `chrome.tabs.detectLanguage` answers, as in Chrome: the rule is Translate's own (`ChromeTranslateClient::IsTranslatableURL`). Translating such pages through the browser process instead is a later row. | browser: `OnDeviceTranslateTest.APlainHttpPageIsNotOffered`, `OnDeviceTranslateTest.APlainHttpPagesLanguageIsStillKnown`; unit: `TranslateServiceTest.CheckTranslatableURL` (the helper extensions use still takes http) | partial · no icon and no right-click row, and the language still known (patch 0207); the page menu's row saying why waits for Tr8 |
| Tr13 | Once a language is downloaded, translation works with no network. | browser: `OnDeviceTranslateTest.ADownloadedLanguageWorksOffline` (not written yet) | planned · BACKLOG S-577 |
| Tr14 | Private windows translate too, and keep nothing: no Always or Never choice made there is saved. A downloaded language is the computer's, shared with normal windows. | browser: `OnDeviceTranslateTest.APrivateWindowSavesNoChoice` (not written yet) | planned · BACKLOG S-577 |
| Tr15 | The page's language comes from Chromium's detector in the renderer (CLD3, which is built in, or the TFLite model where Chromium turns it on). Which one Stedding runs, and whether it downloads anything, is checked before the feature ships and written in `PRIVACY.md`. | unit: `SteddingTranslateLanguagesTest.DetectionNeedsNoKey` (not written yet) | planned · BACKLOG S-577 |
| Tr16 | The main frame is translated; frames inside it are left as Chromium's Translate leaves them. Translating a selection ("Translate selection to…") sends the selected text to Google's server (`translate-pa.googleapis.com`), so with no Google API key it is never offered and never started, whatever asks for it, even with Google as the search engine; the right-click menu offers the page's own Translate instead. | browser: `OnDeviceTranslateTest.FramesAndSelectionsAreLeftAlone`, `OnDeviceTranslateTest.ASelectionIsNeverSentWithoutAKey`; unit: `TranslateManagerTest.SteddingNoSelectionTranslateWithoutAKey`, `TranslateBubbleControllerTest.SteddingNoPartialTranslateWithoutAKey` | built · patch 0207 |
| Tr17 | A shortcut for Translate page and Show original, its chord chosen with the owner when the icon and the bubble are shown as rendered options; `docs/SHORTCUTS.md` lists it. | browser: `OnDeviceTranslateTest.TheShortcutTranslatesAndShowsTheOriginal` (not written yet) | planned · BACKLOG S-577 |

## What it costs, and what it sends

- Page text goes only to the engine on the computer. No page text or address is sent anywhere,
  and no language choice, except that downloading a language names it (below).
- The engine (21 MB, once) and each language (78 MB for English–German) come from Google's
  component updater the first time a person translates into that language (Tr9; until then
  Translate uses only a language already on the computer), and never before. `PRIVACY.md`
  lists them ("On-device translation"): each component's id and version, and a language's id
  names it. Once on the computer, each is checked for updates with the other components.
- Translating a page keeps nothing about the site: the language pair is allowed for that page
  only, in memory, and Chromium's record of the pairs a site has used with the Translator API
  is not written. While that page is open, its own scripts are told the pair is on the
  computer too.
- Translate selection, which would send the selected text to Google's server, is not offered
  without a key (Tr16).
- Websites can already ask for the same engine through the Translator API, with a click on
  their page (measured above). That is Chromium's web platform, kept as Chrome has it; the
  `PRIVACY.md` row says so too.

## Before it ships

- The seam is proved in browser tests (patch 0207): Stedding's script under Chromium's
  `translate.js`, on https pages, through the icon's command, with Chromium's test
  TranslateKit. Still owed: the real engine through the script on real pages, on the real
  build, on both platforms.
- Check what Google says about using TranslateKit in a browser other than Chrome (ADR 0038,
  "Open").
- Show the bubble with its download line (Tr9) and the Settings rows (Tr10) as rendered
  options, light and dark, on both platforms, for the owner to pick. The icon was picked on
  2026-11-29 (option B, `PLAN.md` decision 30).
