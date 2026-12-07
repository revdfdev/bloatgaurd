# BloatGuard

**Take back your Android. Safely strip out Google, OEM, and forgotten app bloat — without root, without guesswork, and with built-in FOSS alternatives.**

One clean app for **Android (Shizuku)** and **Desktop (Linux, Windows, macOS via ADB)**.

## Install
- **[GitHub Releases](https://github.com/revdfdev/bloatgaurd/releases/latest)**: signed Android APK and desktop builds
- **ShizuStore**: search for BloatGuard
- **F-Droid / IzzyOnDroid**: metadata included in `release/`

Signing certificate SHA-256, to verify the APK you install:
`39:D5:33:D4:93:1A:0E:B4:34:4E:DE:B5:F9:08:82:B4:A0:9E:93:3F:E9:74:A3:60:D4:AC:AC:D8:FB:C5:09:86`

## Screenshots
<p>
  <img src="fastlane/metadata/android/en-US/images/phoneScreenshots/1-apps.png" width="180" alt="Apps list" />
  <img src="fastlane/metadata/android/en-US/images/phoneScreenshots/2-details.png" width="180" alt="Package details and FOSS alternative" />
  <img src="fastlane/metadata/android/en-US/images/phoneScreenshots/3-recover.png" width="180" alt="Recover disabled apps" />
  <img src="fastlane/metadata/android/en-US/images/phoneScreenshots/4-settings.png" width="180" alt="Settings" />
  <img src="fastlane/metadata/android/en-US/images/phoneScreenshots/5-themes.png" width="180" alt="Theme Studio" />
</p>

## Changelog
See [CHANGELOG.md](CHANGELOG.md).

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
- Flutter `3.50.1` (stable) + Android SDK
- Run tests: `flutter test`
- Build release APK: `flutter build apk --release` (`dependenciesInfo` disabled for F-Droid/IzzyOnDroid verification)
- Build and sign release APK: `python3 release.py` (see [RELEASING.md](RELEASING.md))

## License
Licensed under **GPL-3.0-or-later**. See [LICENSE](LICENSE).
