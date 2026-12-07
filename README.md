# BloatGuard

**Take back your Android. Safely strip out Google, OEM, and forgotten app bloat — without root, without guesswork, and with built-in FOSS alternatives.**

One clean app for **Android (Shizuku)** and **Desktop (Linux, Windows, macOS via ADB)**.

---

## Why BloatGuard?
- **5,400+ Package Database:** Powered by Universal Android Debloater (UAD-ng) and enriched with curated **FOSS / F-Droid / ShizuStore** replacement recommendations (Fossify, HeliBoard, Organic Maps, Aves Libre, Grayjay, BHIM, and more).
- **Clear Safety Flags:** Know what you are touching before you tap — every package is flagged `Recommended`, `Safe to Remove`, `Caution`, or `Not Safe to Remove` (protected).
- **Reversible by Default:** Disables system bloat (`pm disable-user --user 0`) instead of permanently breaking things, with optional `pm uninstall -k --user 0` and a dedicated **Recover** tab.
- **Full Visibility:** Inspect cataloged bloat, forgotten user-installed apps (with last-used info), and optionally unlisted system packages.
- **Shizuku & Shizuku-Next Ready:** Runs directly on-device via `Shizuku.bindUserService` with support for custom-named Shizuku forks.
- **Theme Studio:** 26 curated themes plus a 5-colour custom theme editor, stored locally with `flutter_secure_storage` (Android Keystore).

---

## Quick Start

### On Android (No Root Required)
1. Install and start **Shizuku** (or a compatible fork such as Shizuku-Next) via Wireless Debugging or root.
2. Open **BloatGuard** and grant Shizuku permission when prompted (or from **Settings -> Shizuku**).

### On Desktop (Linux / Windows / macOS)
1. Enable **USB Debugging** on your phone and connect via USB.
2. Make sure `adb` (Android Platform Tools) is in your `PATH`.
3. Launch **BloatGuard**. *(Installing the BloatGuard APK on your phone also lets Desktop ADB stream real app icons.)*

---

## Permissions (Android)
- `moe.shizuku.manager.permission.API_V23`: Runs `pm` and `dumpsys` commands through Shizuku without root.
- `android.permission.QUERY_ALL_PACKAGES`: Lists installed/disabled apps and loads app names and icons.
- `android.permission.DUMP` (provider-level): Restricts `IconProvider` (`io.github.revdfdev.bloatguard.icons`) to ADB shell (`uid 2000`) and system.

## Privacy & Trackers
Zero network requests. Zero analytics. Zero ads or crash-reporting SDKs. All preferences stay encrypted on-device.

## Building from Source
- Flutter stable SDK + Android SDK
- Run tests: `flutter test`
- Build release APK: `flutter build apk --release`
- Build and sign release APK: `python3 release.py` (see [RELEASING.md](RELEASING.md))

## License
Licensed under **GPL-3.0-or-later**. See [LICENSE](LICENSE).
