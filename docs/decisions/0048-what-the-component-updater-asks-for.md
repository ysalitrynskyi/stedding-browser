# 0048 — What the component updater asks for

Status: Accepted on 2026-12-25 (`PLAN.md` decision 60; BACKLOG S-241)
Date: 2026-12-24

## Context

Chromium's component updater fetches small packages of data from Google outside the browser's own updates. On 2026-12-24 a network log of a fresh profile (Linux, `linux-release`) showed 18 downloads, 21 MB: certificate revocation and other security data, and also an address bar model, a speech engine, lists for Google Pay, Lens and Gemini, and a manifest of Chrome's on-device AI models. After each download the browser reported its address, size, time and result. With each later check it sent a random token kept for each component and the day of the last check, which let Google count the copy. The updater of extensions uses the same client. `docs/PRIVACY.md`, principle 1, allows neither.

ADR 0047 is about services that refuse a build without Google's key. These answer any build, so what to ask them for is a decision of its own.

## Decision

1. **Nothing is reported, and nothing is kept or sent that counts a copy or tells it from another:** no report of a download, an install or a removal; no token, install id, cohort or date; no memory size; on Linux no kernel version. This holds for components and extensions, on every platform.
2. **A component is registered only if it protects people or something they can use in this browser needs it.** The list is in `ComponentUpdatesTest.TheseComponentsAndNoOthers` and `docs/PRIVACY.md`. A component a new Chromium adds is looked at before it goes on the list.
3. **What one feature needs comes when that feature is first used.** Reading mode's speech engine and voices now come with the first Play, or with a language turned on in its voice menu, as translation and Live Caption come with their first use.

## Consequences

- A first start downloads about half as much as before: on Linux ten components, 11.1 MB, where it was eighteen, 21.2 MB (network logs of 2026-12-24).
- Google still sees the address a check comes from, what is installed, the language and the kind of system. For extensions the list itself can be rare. Only a mirror of our own changes that (BACKLOG S-241).
- The server chooses a rollout group at each check anew, so a version given to a part of the people first, an extension's too, may reach a copy earlier than its maker meant. By reading the protocol; not measured.
- History's "By group" and the offer of a saved IBAN used lists of sites to leave out that came with Optimization Hints. They leave out no site now.
- The first Play in Reading mode, or a language turned on in its voice menu, downloads the engine that reads aloud (4.6 MB) and the voices of the language (27 MB for English). The reader of text in pictures (65 MB) comes only when the page in front, a PDF or a screen reader needs it (privacy Q40).
- Several of Chromium's own tests of the update client's requests do not hold in this series. No suite of Stedding's runs them.
