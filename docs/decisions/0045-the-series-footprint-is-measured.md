# 0045 — The series' footprint is measured, not claimed

Status: Accepted (2026-12-10). Supersedes the size claims of ADR 0003 ("minimal", "patches stay small"), ADR 0007 ("Rebases stay small") and ADR 0010 (the rebase cost is two files); their decisions stand. No budget is set (BACKLOG S-177).
Date: 2026-12-10

## Context

ADR 0003 chose a minimal patch-set fork whose patches stay small, ADR 0007 said rebases stay small, and ADR 0010 put the sidebar's rebase cost in `VerticalTabStripRegionView` and `browser_view.cc`. The audit of 2026-09-26 measured the series against those words and found them untrue (`docs/history/plan-2026-09-26.md` DOC-I4, REPO-16), and the series has grown since. Nothing printed its size, so the words stayed.

On 2026-12-10, at pin 159.0.8154.59 with 240 patches, `tooling/status` printed:

- 738 upstream files edited or deleted, +40117 and −2028 lines; of them 7 in `content/`, 6 in Blink, 3 in `net/` and none in V8.
- 920 files added, +324455 lines: Stedding's own code and its tests.

The largest upstream edits, from `git diff --numstat` against the pin, were `vertical_tab_strip_region_view.cc` (+4683 −229), `tab_strip_model.cc` (+1178 −35), `tab_view.cc` (+1115 −20) and `browser_view.cc` (+709 −14).

## Decision

1. **The series is a patch series on Chromium stable,** as ADR 0003 decided, and is not called minimal or small. Its size is the `series:` line of `tooling/status`, measured from the checkout against the pin: the upstream files edited or deleted, with their lines and how many are in the engine, and the files added. A document that needs the size cites that command, or a dated reading of it.
2. **ADR 0003's rules stand,** and they are what keeps a rebase cheap: UI work as high in the stack as it goes, product logic in Stedding's own files, and an engine patch only with an ADR ([ADR 0027](0027-changes-to-the-network-stack.md) for the network stack). An added file conflicts with no upstream change; an edited upstream file can, so the edited lines are the number to watch.
3. **No budget is set.** A limit on upstream files or lines that a patch may not take the series past is the owner's to set; until then the footprint is reported and not enforced.

## Consequences

- ADR 0003, ADR 0007 and ADR 0010 name this ADR in their Status. `AGENTS.md`, `docs/ARCHITECTURE.md` and `docs/VISION.md` no longer call the series minimal.
- Moving Stedding's logic out of upstream files into its own (BACKLOG S-175) is how the edited-lines number goes down, and `tooling/status` shows it.
- The cost of a pin move is in the edited upstream files, not in the number of patches.
