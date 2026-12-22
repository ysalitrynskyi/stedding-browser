# 0044 — The configuration that ships, and an image tied to its build

Status: Accepted (2026-12-10). Records the configurations every release so far was built with (BACKLOG S-168); `official` stays the performance baseline of `docs/ARCHITECTURE.md`.
Date: 2026-12-10

## Context

No document said which build configuration a release is built with. `tooling/package-dmg` and `tooling/sign-release` defaulted to `official`, while the release procedure in `docs/HANDOFF.md` built, signed and packaged `release`, and every Mac image published so far is `release`; Windows has always shipped `win-release`, and Linux `linux-release`. `docs/ARCHITECTURE.md` called the question open.

Nothing tied a published image to the build that made it either. `package-dmg` named the image from `VERSION`, whatever version the build inside was made for, and `tooling/publish-release` took the image named for the version or, failing that, any single image in `dist/`: an earlier build, another configuration, or an app signed for development would have been published under the new number without a word. The audit of 2026-09-26 found both (PLT-9, PLT-T10, PLT-T11).

## Decision

1. **The shipping configurations** are, per platform, those of `tooling/shipping-config`, the one place they are named:

   | Platform | Configuration |
   |---|---|
   | macOS, Apple silicon | `release` |
   | Windows x64 | `win-release` |
   | Windows ARM64 | `win-arm64-release` |
   | Linux x64 | `linux-release` |
   | Linux ARM64 | `linux-arm64-release` |

   Each is an optimised, symbol-free, non-component build without DCHECKs, with the proprietary codecs (ADR 0008). `official` (PGO and ThinLTO) is the Mac's performance baseline and is not shipped: moving the Mac to it is a change to this ADR, made with a measured comparison (`docs/perf/`) and a release-sized build that fits the Mac's build time.

2. **An image carries the record of its build.** The packager writes `<image>.build` beside the image and its `.sha256`: the version the build was configured for (`stedding_version` in `out/<config>/args.gn`), the platform, the configuration, the commit and the series (the tree of `patches/`) it was packaged at, and how the app is signed. `tooling/package-dmg` refuses a build configured for another version than `VERSION`, as `tooling/win/package-installer.ps1` already did from the installer's version resource. Since 2026-12-22 the record also names the tree the build was made from: the build scripts keep it beside each target (`out/<config>/.stedding-built-<target>`), and both packagers refuse a build whose tree is not `patches/series.tree`'s, because a fix round changes the patches and not the version. A build made with uncommitted changes in the checkout is refused too.

3. **`tooling/publish-release` publishes only such an image.** It takes the image named for this version and platform and no other, and refuses it when its record is missing, names another version, a configuration other than the platform's shipping one, another series than the commit being tagged, or a tree that series does not make, or says the app is signed for development or ad hoc. The record stays local: it is not uploaded, so the release pages are unchanged.

## Consequences

- `package-dmg` and `sign-release` default to the Mac's shipping configuration; the release procedure, `docs/ARCHITECTURE.md`'s table and this ADR name the same one.
- Bumping `VERSION` without rebuilding makes `package-dmg` refuse. An image packaged before this ADR has no record and is refused by `publish-release`: package it again.
- A hand-built or renamed image can no longer be published; a test build goes out as a side release (ADR 0031), which `tooling/publish-side` publishes without this check.
- `tooling/linux/package.sh` builds the Linux packages from the shipping outputs by name, and `tooling/linux/publish.sh` uploads them; a record for the Linux packages is not written yet. `package.sh` refuses a checkout that is not the commit's series (2026-12-22).
