# 0009 — macOS bundle identifier and product strings

Status: Accepted. The three upstream sites that hard-coded `org.chromium.Chromium` follow the bundle id since 2026-12-10 (patch 0244).
Date: 2026-08-30

## Context

`MAC_BUNDLE_ID` in `chrome/app/theme/chromium/BRANDING` sets `CFBundleIdentifier`, and through it the helper bundles, keychain access groups, Mach service names, LaunchServices registration and the profile directory under `~/Library/Application Support`. macOS keys the profile, saved passwords and the default-browser registration to that identifier, so changing it after release makes an installed copy look like a different app. It is chosen once, before anything ships.

Chromium's default is `org.chromium.Chromium`. The domain we own is stedding.dev ([ADR 0004](0004-domain-stedding-dev.md)). Apple's convention is reverse-DNS of a domain the developer controls.

## Decision

- Bundle identifier: `dev.stedding.Stedding`, the `MAC_BUNDLE_ID` in [`branding/BRANDING`](../../branding/BRANDING). Pre-release builds use the same identifier; there is no second id for betas.
- `PRODUCT_FULLNAME` and `PRODUCT_SHORTNAME`: `Stedding`. The Mac app is `Stedding.app`.
- `COMPANY_FULLNAME` and `COMPANY_SHORTNAME`: `The Stedding Authors`. There is no company.
- If the domain in ADR 0004 changes, this identifier stays. Moving it would orphan every installed copy.
- `org.chromium.extension`, `org.chromium.shortcut` and the clipboard pasteboard types stay: they are shared with other Chromium browsers ([ARCHITECTURE.md](../ARCHITECTURE.md#branding)).

## Consequences

The profile is `~/Library/Application Support/Stedding`. Saved passwords use the keychain item "Stedding Safe Storage" ([INSTALL.md](../INSTALL.md)). A profile an earlier beta left in `~/Library/Application Support/Chromium` is copied across when Stedding's folder holds no user data yet and Stedding created that profile (`com.stedding.` in its preferences, or a `stedding` dictionary); Chromium's folder is left in place. Passwords those builds saved used the keychain item "Chromium Safe Storage". If another browser is using the old folder, Stedding asks first (patch 0057, [windows.md](../features/windows.md) N8).

The signed Mac app uses this bundle id. The Mac image has been signed and notarized since 0.2.0 beta 10 ([ROADMAP.md](../ROADMAP.md) M7).

Three upstream files embedded `org.chromium.Chromium`. Since 2026-12-10 patch 0244 derives them from `MAC_BUNDLE_ID` ([windows.md](../features/windows.md) N17; [ARCHITECTURE.md](../ARCHITECTURE.md#branding)): the direct-launch URL scheme, `stedding:`, in `build/apple/tweak_info_plist.py` and `chrome/browser/shell_integration_mac.mm`; the keychain group in `net/device_bound_sessions/unexportable_key_service_factory.cc`, from the BRANDING file through `net/BUILD.gn`, since net cannot depend on `//chrome`; and the browsers `content/browser/media/capture/desktop_capture_util_mac.mm` recognises for system audio capture, which now include the running browser's own bundle id ([web-apps.md](../features/web-apps.md)). Patch 0068 also changes `tweak_info_plist.py`, so that `CFBundleVersion` carries Stedding's version.
