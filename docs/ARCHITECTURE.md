# Architecture

Engineering strategy for Stedding Browser. What the product does is
[PRODUCT.md](PRODUCT.md); privacy defaults are [PRIVACY.md](PRIVACY.md); milestones and
the quality bar are [ROADMAP.md](ROADMAP.md). Anything hard to reverse is an ADR in
[decisions/](decisions/).

## Fork strategy: a patch series on Chromium stable

An ordered, documented patch series on a pinned Chromium stable, the Brave/Helium model
([ADR 0003](decisions/0003-chromium-minimal-patch-fork.md)), kept as high in the stack as
it goes so a new stable is a cheap rebase. Its footprint is the `series:` line of
`tooling/status`: the upstream files it edits, with their lines and the engine's share, and
the files it adds ([ADR 0045](decisions/0045-the-series-footprint-is-measured.md)). The pin is only in [`tooling/chromium-version`](../tooling/chromium-version)
([ADR 0007](decisions/0007-chromium-version-pin.md)), printed with the patch count by
`tooling/dev status`; it can differ from the latest release's Chromium
(`gh release list`). A build's product version is the `VERSION` file.

### Repository layout

```
tooling/     Scripts: sync, build, test, the patch series, checks, releases
docs/        These documents, the feature specs and the ADRs
patches/     Ordered series: NNNN-short-slug.patch
branding/    Icons, names, strings and installer assets that replace Chromium's
updates/     The update feeds the installed browsers read
```

The Chromium tree is never committed here. `tooling/apply-patches` puts the series on the
checkout's branch `stedding-work`, and `tooling/apply-branding` copies `branding/` over it
before `gn gen` ([patches/README.md](../patches/README.md)).

### Patch discipline

- **One logical change per patch,** except a feedback round whose parts would conflict with
  later patches if split; its message says what it covers
  ([patches/README.md](../patches/README.md)).
- **A header on every patch:** `Subject:`, `Why:`, `Removable when:`.
  `tooling/update-patches` refuses to export without the last two, and `tooling/check-repo
  patches` checks them. The diffstat is the file list; it is not copied into the header.
- **Scripts apply and export the series:** `tooling/apply-patches` onto a clean checkout at
  the pin, refusing commits the series does not account for; `tooling/update-patches`
  regenerates it from `stedding-work`.
  Applying a patch by hand is a tooling bug.
- **Numbered from 0001, no gaps,** applied in order on the pin. Renumbering is allowed;
  silent reordering is not.

### Where patches are allowed to live

Preferred layers, in order:

1. **New files,** for new code wherever it can go in one; they do not conflict on rebase.
2. **`chrome/browser/ui` and top chrome** (Views, the frame, the tab strip): the sidebar,
   split view and command bar.
3. **WebUI** for settings and internal pages.
4. **Feature flags and gn args,** before patching code behind an existing switch.
5. **`chrome/browser` service wiring,** to disable or reroute a Google service.

Avoid `content/`, `third_party/blink/`, `net/`, `v8/` and the rest of the engine: they are
security-critical and churn. Redesign first; a real need is an ADR. The series touches the
engine here:

- **The network stack** (`net/`, `services/`), in
  [ADR 0027](decisions/0027-changes-to-the-network-stack.md), whose rule for the next
  change is a fault a user can see or a promise in [PRIVACY.md](PRIVACY.md), a test that
  fails without it, and a line in that ADR.
  1. **Patch 0073, S-72:** Stedding's version in `chrome/VERSION` on Windows, so releases on
     one pin install in order; `version_info::GetChromiumVersionNumber()` stays Chromium's
     for the user agent, client hints, Google's services and the root store. On the Mac the
     two versions are the same.
  2. **Patch 0074, S-236, S-237:** Chrome's field-trial launches for every Stable user,
     Google's static key pins and Certificate Transparency, without certificate audit
     reports. With no trials received, `tooling/field-trials` compares Chrome Stable's seed
     with the pin's defaults at every pin move (S-240).
  3. **Patches 0077 and 0148, S-251:** the certificate verifier (`services/cert_verifier/`)
     stops reporting setup changes that change no answer, which dropped connections opened
     ahead at launch.
- **`content/`.** Patch 0058 (import I26) sends a negative document sequence number as 0,
  so an unloaded imported tab does not restore as a crashed page. Patch 0067 keeps `sessionStorage`
  and notifications of a Space with its own cookies in its partition (sessions S28, S30).
- **Blink.** Patch 0089 (clean-links Cl12) adds
  `URLLoaderThrottle::WillRestartWithURLReset`, so a URL a throttle rewrote in
  `WillStartRequest` survives a loader restart.

No patch in the series touches `v8/`.

## Build system

`depot_tools` (`gclient`, `gn`, `autoninja`, a pinned Python), always local: every file in
`tooling/args/` sets `use_remoteexec = false`. The scripts in `tooling/` are the procedure;
there is no second, hand-run list. How to build on each platform, with the layout, the
prerequisites, the disk floors, the configurations and the known failure modes:
[dev/BUILD.md](dev/BUILD.md). Each platform ships the configuration
`tooling/shipping-config` names ([ADR 0044](decisions/0044-the-configuration-that-ships.md));
`official` is the Mac's performance baseline.

### Codecs

Every file in `tooling/args/` sets `proprietary_codecs = true` and
`ffmpeg_branding = "Chrome"` ([ADR 0008](decisions/0008-proprietary-codecs.md)); upstream's
`ffmpeg_branding = "Chromium"` lacks H.264 and AAC, which `tooling/verify-build` requires.
Their patent obligations are administered by Via LA; terms and cost are TBD, recorded
before 1.0 (ADR 0008, [ROADMAP.md](ROADMAP.md#release-checklist)).

## De-Googling stance

The policy and every request: [PRIVACY.md](PRIVACY.md). Ungoogled-Chromium removes more and
accepts breakage; Stedding's bar is a polished browser whose network behaviour is that list.

- **No Google API keys,** so no Google sign-in or Chrome Sync; sidebar sync is Stedding's
  own (patch 0101, [ADR 0029](decisions/0029-sidebar-sync-through-a-folder.md)).
- **Telemetry, crash reports to Google, field trials (Finch), RLZ and promo pings are
  off;** crash dumps stay local.
- **Certificate Transparency and Google's static key pins are on,** as in Chrome
  (patch 0074, above).
- **Safe Browsing does not update:** its lists need a Google API key, so they stay empty
  ([docs/history/plan-2026-09-26.md](history/plan-2026-09-26.md) WEB-5); local warnings for
  dangerous file types remain. With a working list source, the intent is hash-prefix Safe
  Browsing on by default (`BACKLOG.md` S-75).
- **The component updater stays,** fetching from Google what protects people and what pages
  need, and reporting nothing
  ([ADR 0048](decisions/0048-what-the-component-updater-asks-for.md)); a mirror is
  `BACKLOG.md` S-241.
- **Widevine is not built** (no `enable_widevine` in `tooling/args/`), so Netflix, Disney+,
  Prime Video and Spotify's web player do not play (`BACKLOG.md` S-270); it needs a licence
  from Google.

## Branding

Chromium branding (`is_chrome_branded` off) with Stedding's assets on top: first
`tooling/apply-branding` before `gn gen`, then gn args where upstream has a knob, last a
patch for a name baked into code. The bar is the user-visible surfaces (app name, menus,
About, installer, settings), not every internal "Chromium". The user agent stays a
Chrome-compatible `Chrome/<version>` token: a product token of our own would be a patch and
a site-compatibility regression. On Windows that version is Chromium's, not Stedding's
(patch 0073).

### Surfaces

Paths are relative to the Chromium source root.

| Surface | Where | How |
|---|---|---|
| Product name, company, bundle id, copyright | `chrome/app/theme/chromium/BRANDING` | asset replacement |
| macOS app icon | `chrome/app/theme/chromium/mac/` (`app.icns`, `AppIcon.icon`, `Assets.car`) | asset replacement |
| Product name in UI strings | `IDS_PRODUCT_NAME` in `chrome/app/chromium_strings.grd`, its siblings, the unbranded tables whose messages name the browser (a private window's new tab page, the crashed page), and each locale's `.xtb` | `tooling/brand/product_name.py`, from `tooling/apply-branding` |
| Windows app, document and PDF icons, and the tiles | `chrome/app/theme/chromium/win/` | asset replacement |
| Windows install mode: paths, app id, ProgIDs, GUIDs, sandbox prefix | `chrome/install_static/chromium_install_modes.h` | patch 0041 ([ADR 0018](decisions/0018-windows-installer.md)) |
| Version | `chrome/VERSION` | The pin, on the Mac. On Windows `tooling/win/build.ps1` writes Stedding's version and keeps Chromium's on `CHROMIUM_VERSION` (patch 0073, S-72). Never by hand. |
| About | The About menu opens `chrome://settings/help` | grd and icon replacement |
| User agent | — | Left as Chromium emits it |

`BRANDING` sets `PRODUCT_FULLNAME` and `PRODUCT_SHORTNAME` to `Stedding`, `MAC_BUNDLE_ID` to
`dev.stedding.Stedding`, `COMPANY_FULLNAME` to `The Stedding Authors`
([ADR 0009](decisions/0009-macos-bundle-identifier.md)), driving most of the macOS bundle
with no patch.

**There is no third brand directory:** `is_chrome_branded` picks
`chrome/app/theme/chromium/` or `chrome/app/theme/google_chrome/`, and grit hard-codes
`chromium/`, so Stedding's assets overwrite `chromium/` before `gn gen`. **Icons are
copied, not compiled:** the prebuilt `app.icns` and `Assets.car`, and the `.icon` sources,
are overwritten, which is asset replacement, not a patch.

### Three identifiers that follow `MAC_BUNDLE_ID` through a patch

The app, helper, framework, PWA and app-shim ids, Mach and Mojo rendezvous names, the
keychain groups under `chrome/` and the Crashpad filename derive from `MAC_BUNDLE_ID`.
Three files hard-coded `org.chromium.Chromium`; patch 0244 makes them follow it too
(ADR 0009; [features/windows.md](features/windows.md) N17).

| Where | What |
|---|---|
| `build/apple/tweak_info_plist.py`, `chrome/browser/shell_integration_mac.mm` | The direct-launch URL scheme is the bundle id's last part in lower case, `stedding`, in `Info.plist` and in the browser alike (patch 0068 also sets `CFBundleVersion` in the script). |
| `net/device_bound_sessions/unexportable_key_service_factory.cc` | The keychain group of the network service's keys comes from the BRANDING file through `net/BUILD.gn` (`unexportable_keys_buildflags.h`), since net cannot depend on `//chrome`. |
| `content/browser/media/capture/desktop_capture_util_mac.mm` | The running browser's own bundle id counts as a browser's, beside the listed Chrome, Chromium, Edge and Opera, so Stedding's helpers and page apps are captured as Stedding ([features/web-apps.md](features/web-apps.md)). |

Some `org.chromium.*` strings stay on purpose: the `org.chromium.extension` and
`org.chromium.shortcut` UTIs and the clipboard pasteboard types, which other Chromium
browsers share (ADR 0009).

## Updates and distribution

### Signing

Mac releases are signed with a Developer ID, notarized and stapled (the app since 0.2.0
beta 10, the image since 0.3.0 beta 16): `tooling/sign-release` runs Chromium's signer
(`chrome/installer/mac/signing`), `tooling/package-dmg` signs the image, and the script
fails unless, after stapling, `spctl` answers `accepted, source=Notarized Developer ID`.
`STEDDING_SIGN_IDENTITY`, `STEDDING_NOTARY_ARGS` and `STEDDING_PROVISION_PROFILE` come from
the signer's environment, never this repository. The provisioning profile enables Touch ID
passkeys ([ADR 0033](decisions/0033-passkeys-and-the-signing-team.md)) and names the
certificate, so a new certificate needs a new profile.

Patch 0051 lets that signer use a Developer ID on current macOS: upstream ran Gatekeeper
before notarizing, which rejects any unnotarized Developer ID app, and dropped the
per-distribution notarization level ([HANDOFF.md](HANDOFF.md) trap 49). The signer waits
two hours at most for Apple; a timed-out run loses its signed copy, so a rerun signs again.

Windows code signing is still open (`BACKLOG.md` S-56).

### Update checks

**Update checks go to GitHub;** there is no update server of ours
([ADR 0014](decisions/0014-github-releases-as-update-channel.md), partly superseded by
[ADR 0022](decisions/0022-sparkle-updates-the-mac.md) and
[ADR 0023](decisions/0023-updates-on-windows-and-linux.md)). The feeds,
`updates/appcast.xml` (Mac) and `updates/appcast-windows.xml` (Windows), are served from
`raw.githubusercontent.com` ([PRIVACY.md](PRIVACY.md), "The update check"). Only a commit to
a feed offers a release, and only a main one, never a side or test build
([ADR 0031](decisions/0031-main-and-side-releases.md)).

- **The Mac:** Sparkle 2 checks the image's EdDSA signature and the app's Developer ID, and
  installs at quit or from the sidebar's pill ([features/updates.md](features/updates.md)).
  An unsigned local build does not start Sparkle.
- **Windows:** Stedding's own updater (patch 0073, ADR 0023;
  [ADR 0026](decisions/0026-a-windows-update-key.md), its key) checks the feed's Ed25519
  signature against the key each build carries, and the installer's length and signature,
  and installs with the browser open; the pill offers the restart.
- **Linux:** the package system (ADR 0023, ADR 0039), from the repository the `.deb` or
  `.rpm` adds: apt's flat repository on the `linux-apt` release, dnf's `updates/rpm` on
  `main`, signed with Linux's own key (`tooling/linux/signing-key.sh`). The browser
  downloads nothing there.

Updates are full-size; a delta format waits on that path being correct, and on the
signature check.

**stedding.dev is a website** (`ysalitrynskyi/stedding.dev`: Astro, static, Cloudflare
Pages), off the update path (ADR 0014).

## Upstream tracking

The pin follows the newest Chromium stable once it is on more than 1% of a platform's
stable users (ADR 0007), not extended stable. A security point release ships within 7 days
for an in-the-wild fix, 14 days otherwise ([ROADMAP.md](ROADMAP.md#the-quality-bar)), clocked by
`tooling/check-pin` and the `upstream` workflow. A routine point release that conflicts
means a patch is in the wrong layer. A new milestone is scheduled work on a branch, merged
when the series applies and the release checklist passes; a stable cut merged early makes
`tooling/check-pin` report the pin ahead (ADR 0007).

## CI reality

A GitHub-hosted runner lacks the disk and hours to build Chromium. A self-hosted or cloud
builder (macOS and Windows) is `BACKLOG.md` S-49: it costs money, so it is the owner's
decision, and no ADR records one yet. Until then builds, tests and releases are made on a
Mac and a Windows PC, and no workflow builds or tests the browser. Hosted CI
(`.github/workflows/`):

- **`checks`**, on push and pull request: `tooling/check-shell` (shellcheck at
  `tooling/shellcheck-version`, bash syntax), `tooling/check-repo` (with every Python and
  PowerShell file parsed, and again on Windows with PowerShell 5.1),
  `tooling/check-pin --self-test`, `tooling/check-disclosure --self-test`, and
  `tooling/tests/run`, the release and checkout scripts run on scratch repositories.
- **`disclosure`**, on a pull request: `tooling/check-disclosure`
  ([CONTRIBUTING.md](../CONTRIBUTING.md)).
- **`series`**: `tooling/apply-patches --check` against the pinned tree at depth 1, cached
  under the pin; no build ([HANDOFF.md](HANDOFF.md#what-needs-which-machine)).
- **`upstream`**: a daily `tooling/check-pin`, keeping one tracking issue open while the pin
  is not current.

## Rejected alternatives

Recorded in [ADR 0003](decisions/0003-chromium-minimal-patch-fork.md).

**Electron or CEF:** no full Chrome extension compatibility, a hard requirement (those APIs
live in Chrome's browser layer), and an extra runtime's memory and process cost.

**Firefox:** WebExtensions have gaps, our users live in the Chrome extension ecosystem, and
Zen already does an Arc-style Firefox. Stedding's lane is Chromium without Chrome's
services.

**A hard fork of Chromium:** carrying Chromium's security response with a very small team,
and falling behind its fixes. The series leaves engine work upstream.
