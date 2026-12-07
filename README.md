# BloatGuard

Cross-platform Android debloater and package recovery tool for **Android (Shizuku)**, **Linux**, **Windows**, and **macOS (ADB)**.

## Features
- **5,400+ Package Database:** Combines Universal Android Debloater (UAD-ng) with curated **FOSS / F-Droid / ShizuStore** alternative recommendations.
- **Safety Flags:** Labels packages as `Recommended`, `Safe to Remove`, `Caution`, or `Not Safe to Remove` (protected).
- **Reversible by Default:** Uses `pm disable-user --user 0` by default, with an optional `pm uninstall -k --user 0` mode and a dedicated **Recover** tab (`pm enable` / `cmd package install-existing`).
- **Unlisted & User Apps:** Optional toggle in Settings to inspect unlisted system packages, plus last-used timestamps for user-installed apps.
- **Theme Studio:** 26 built-in themes and a 5-colour custom theme editor persisted with `flutter_secure_storage` (Android Keystore).

## Shizuku Setup (Android, No Root Required)
1. Install and start **Shizuku** (or a compatible fork such as Shizuku-Next) using Wireless Debugging or root.
2. Open **BloatGuard** and grant Shizuku permission when prompted (or from **Settings -> Shizuku**).

## Desktop Setup (Linux / Windows / macOS)
1. Enable **USB Debugging** on your Android device.
2. Ensure `adb` (Android Platform Tools) is in `PATH`.
3. Launch BloatGuard. Installing the BloatGuard APK on the device also allows Desktop ADB to stream app icons.

## Permissions (Android)
- `moe.shizuku.manager.permission.API_V23`: Communicate with Shizuku to run `pm` and `dumpsys` commands without root.
- `android.permission.QUERY_ALL_PACKAGES`: List installed/disabled apps and load app names and icons.
- `android.permission.DUMP` (provider-level): Restricts `IconProvider` (`io.github.revdfdev.bloatguard.icons`) to ADB shell (`uid 2000`) and system.

## Building from Source
- Flutter stable SDK + Android SDK
- Run tests: `flutter test`
- Build release APK: `flutter build apk --release`
- Build and sign release APK: `python3 release.py` (see [RELEASING.md](RELEASING.md))

## Privacy & Trackers
BloatGuard makes no network requests, contains no analytics or crash-reporting SDKs, and stores preferences locally via platform secure storage.

## License
Licensed under **GPL-3.0-or-later**. See [LICENSE](LICENSE).
