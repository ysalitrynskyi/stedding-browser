# 0049 — A lock hides a Space, it does not encrypt it

Status: Accepted (`PLAN.md` decision 69; BACKLOG S-805)
Date: 2026-12-28

## Context

A Space can hold what its owner would not show to someone looking over a shoulder or borrowing the computer for a minute. Asking who is there before its tabs show answers that. Protecting the Space's data from a person or a program with access to the account is another thing: it would need the history, the cookies, the cache and the open pages of the Space encrypted with a key the system gives only after the question, and Chromium keeps most of these for the profile as a whole.

## Decision

1. **A lock hides the Space's tabs in Stedding's own interface, and says no more than that.** Its page says the tabs are hidden. No text calls the Space protected, secure or encrypted.
2. **The system asks,** through Chromium's own code for the password manager: Touch ID or the account's password on the Mac, Windows Hello on Windows. Stedding has no password of its own: one more to forget, and one Stedding would have to keep.
3. **Not offered where the system cannot ask:** Linux, for which Chromium has no such code, and an account with neither a password nor a PIN. A lock on a computer that can no longer ask opens without a question, because nobody could open it otherwise; taking the account's password away needs that password.
4. **The lock closes** with the computer's own lock, with its sleep and when Stedding quits. That a Space was opened is never written down.
5. **The lock stays on its computer.** In sync it could reach one that cannot ask.

## Consequences

- History, downloads, the session's files, a backup and an extension allowed to see tabs still have the Space's pages. `docs/PRIVACY.md` and the FAQ say so.
- The tabs stay loaded, so sound, calls and notifications go on.
- A list added later that names tabs of every Space has to ask `SpaceModel::IsTabLockedAway`.
