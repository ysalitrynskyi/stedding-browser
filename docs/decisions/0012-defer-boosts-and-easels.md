# 0012 — Boosts and Easels are deferred, not dropped

Status: Accepted; amended 2026-12-09 (`PLAN.md` decision 47): zap and a site's own CSS are built ([features/boosts.md](../features/boosts.md)); Boosts' scripts and presets, and Easels, stay deferred.
Date: 2026-08-31

## Context

[ADR 0011](0011-full-arc-parity.md) set full functional parity with Arc as the target. Two of Arc's features are large, and neither is browsing itself.

- **Boosts** restyle a site: colour and type, custom CSS and JavaScript, and **Zap**, which hides a clicked element on that site.
- **Easels** are whiteboards of drawings, text and captures, kept as pinned tabs.

Boosts is a script host: user JavaScript per site needs a threat model before any code. Chrome extension compatibility is a hard requirement ([AGENTS.md](../../AGENTS.md)), and Stylus covers per-site CSS, Violentmonkey per-site JavaScript, and uBlock Origin's element picker Zap.

## Decision

Boosts and Easels are deferred past the first releases. They stay in [PRODUCT.md](../PRODUCT.md), marked deferred, with this ADR as the reason. They are not cancelled.

The rest of the parity inventory stands, including Spaces, Peek, the command bar, Air Traffic Control, split view, the archive, and the sidebar and tab model.

They return when either of these is true:

1. The features people stay in Arc for meet the quality bar, and there is capacity to spend. Spaces, the command bar and Peek have since shipped ([ROADMAP.md](../ROADMAP.md); Peek in 0.3.0 beta 16, [BACKLOG.md](../../BACKLOG.md) S-93). This condition is the quality bar and the capacity.
2. Users show that the extension answer is not enough.

For Boosts, the threat model comes before any implementation. When they return, the editor is a live preview while typing and a switch per site in the page menu ([ADR 0021](0021-ideas-from-nook-and-aura.md)).

## Consequences

Until this is revisited, parity with Arc is parity minus Boosts and Easels; per-site styling and scripting are extensions. Page capture is its own feature, not part of this deferral ([ROADMAP.md](../ROADMAP.md#deferred-with-the-intent-to-return)).

## Amendment, 2026-12-09

Decided on 2026-12-09 (PLAN.md decision 47): build zap and site CSS, the basic part of Boosts, and only that part; the deferral ends for it alone (BACKLOG S-633, [features/boosts.md](../features/boosts.md)). The prompt was byearc.com's comparison, which counts the Arc features each browser has.

- **Built:** Zap, which hides an element of a site's pages for good, picked with the pointer from the command bar or the page menu and undone from a toast or Settings; and a site's own CSS, typed in Settings. Both are kept in the profile on this computer, listed and removable in Settings › Stedding, with a switch for each site and one for every site, and carried by neither sync nor the sidebar file until that is decided.
- **Still deferred:** per-site JavaScript, Arc's colour, font and contrast presets, sharing a Boost, and Easels. The condition above still holds for scripts: a threat model before any code.

How the rules reach a page. Each frame gets two style sheets of the user's own (CSS's user origin), the zapped elements' and the site's CSS, inserted by a small renderer component of Stedding's when the frame's document starts, before its first paint and its first script. The browser hands the frame the sheets for the document it is about to commit at `ReadyToCommitNavigation`, on the frame's channel-associated interface, so they arrive before the commit, the way Chromium's subresource filter hands over its activation; a change reaches open frames in place. That was chosen over:

- an extension's `insertCSS` or a built-in extension's content scripts: they need an extension host and its permissions, and an extension's CSS is an author sheet, which a page's own `!important` can override;
- a `<style>` element or a script run at load: the page could read it, and it would come after the first paint;
- every renderer holding every site's rules: a compromised renderer could read rules for sites it never showed.

User origin means a zap's `display: none !important` beats anything the page declares, and neither sheet is in the page's DOM or `document.styleSheets`: a page can learn only that an element is hidden. A frame takes its own site's rules, so a frame of another site is styled by that site's.

The picker is a script in Chromium's internal isolated world, run by the same renderer component only while the picker is up: an overlay in a closed shadow root that outlines the element under the pointer, reports the picked element's path, and removes itself. While it is up the browser holds the pointer's presses and Esc back from the page and hands the click to the picker, so the page sees no press, click or key of the picking. The browser makes the selector from that path, as the page's word: every id and class is escaped, so a page cannot make a rule that leaves its braces. A stored rule that could is not applied.

Private windows apply the profile's rules and keep a zap made there in that private session's memory only, so no file names a site visited privately.

Consequences: parity with Arc is now parity minus Boosts' scripts and presets and minus Easels. Stylus, Violentmonkey and uBlock Origin's element picker stay the answer for more than this.
