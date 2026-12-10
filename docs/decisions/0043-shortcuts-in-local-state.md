# 0043 — The shortcuts a person changes live in Local State

Status: Accepted. Recorded on 2026-12-10 for the choice made with patch 0100 (BACKLOG S-91), released in 0.3.0 beta 16; Z27 (patch 0215, 0.7.6) added how the chords travel.
Date: 2026-12-10

## Context

The Settings page's Shortcuts block (`docs/features/shortcuts.md`, Z5 and Z10 to Z22) lets a person add a chord to a command, take one off, turn a command's keys off, or put its defaults back. The chords had to be stored somewhere, and two places were possible: the profile's preferences, which Chromium keeps one per profile, or Local State, which Chromium keeps one per installation and which every profile of that installation reads.

What the chords drive is per application, not per profile. On the Mac the menu bar is one for the app, whichever profile's window is in front, and its rows show the chords. On every platform the accelerator tables are built once per window from the same source. A chord set per profile would change the menu bar's chords as the person moved between two profiles' windows, and two windows open side by side would answer the same keys differently.

A chord also means something only on one kind of keyboard: ⌘ has no key on a PC, and a Windows chord names Ctrl and Alt where a Mac's names ⌘ and ⌥.

## Decision

1. **The chords a person changes live in Local State, under `stedding.shortcuts.user`**, as one JSON value, `{"v": 1, "commands": {...}}`. Every profile of the installation, and every window, uses the same set. Two people who share an installation share its shortcuts.
2. **A row is keyed by a stable name from `shortcut_catalog.cc`, never by a command number.** A shipped name is never renamed or reused; rows are added. Command numbers change between Chromium versions, so a stored number would bind a chord to another command after an update. `ShortcutCatalogTest.NamesAreStable` keeps the names.
3. **Only the changes are stored**, one entry per changed row. A default a later release ships applies by itself, unless the person's chord holds that key, which then wins (Z20).
4. **The value carries a format version, `v`**, written with the first change (`shortcut_editor.cc`). Nothing reads it yet; a later format that changes the meaning of an entry bumps it, and its reader keeps entries of the older format.
5. **The chords travel only as a whole set for one kind of keyboard** (Z27, from 0.7.6): with Settings on in folder sync, a Mac's set goes to other Macs, and a set for Windows serves Windows and Linux, whose key map is the same. Each computer applies its own kind's set and keeps the others as they came.

## Consequences

- Every profile of an installation uses the same chords; a per-profile set is not offered.
- Local State is not in Chromium's sync: the chords travel only through Stedding's folder sync, and only by kind of keyboard (point 5).
- A renamed or reused row name would silently move a person's chord to another command; `ShortcutCatalogTest.NamesAreStable` fails such a change.
