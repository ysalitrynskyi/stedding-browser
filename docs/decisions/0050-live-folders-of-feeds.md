# 0050 — A live folder can follow an RSS or Atom feed

Status: Accepted (`PLAN.md` decision 71; BACKLOG S-793)
Date: 2026-12-30

## Context

ADR 0036 gave live folders one source, GitHub, and left every other source to a decision of its own. A feed is the plainest of them: a public file at an address the person knows, read with no account and no key. Unlike `api.github.com` it can be on any site, so a request for it goes to somewhere Stedding does not know, on a timer, with no page open.

## Decision

1. **Only an address the person typed is asked for.** Stedding names no feeds, looks for none in the pages visited, and offers none.
2. **The request carries nothing of the person's:** no cookies, no sign-in, no referrer. The tag and the date the site itself gave with its last answer go back to it, so that an unchanged feed is not sent twice; they are kept in memory only.
3. **Every 30 minutes while a window is open,** and on Refresh. A window coming to the front asks only when a feed is due. A feed is a person's site more often than a service built to be asked.
4. **The XML is read in a process of its own** (`data_decoder`), as Chromium reads any it does not trust, and what comes out is a title and a web address for each post. The posts' own text is never shown or kept.
5. **A public site cannot send the request on to `localhost` or to an address in numbers of this computer or its network.** A name is not looked up for this. A feed the person keeps on their own network may be followed.
6. **A feed's folder is a live folder in every other way:** the same rows, the same rules for what the person removes, renames or moves, and it stays on its computer.

## Consequences

- At most ten feeds in a profile and thirty posts in a folder.
- A site's own address is not enough: the feed's is needed. Finding the feed from the page would mean reading the page.
- A feed behind a sign-in cannot be followed.
- `docs/PRIVACY.md` lists the request; the behaviour and its tests are live-folders Lf14 to Lf20.
