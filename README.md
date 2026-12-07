# BloatGuard

Cross-platform Android debloater and package recovery tool for **Android (Shizuku)**, **Linux**, **Windows**, and **macOS (ADB)**.

## Features
- **5,400+ Package Catalog:** Powered by Universal Android Debloater (UAD-ng) merged with curated **FOSS / F-Droid / ShizuStore** alternative recommendations.
- **Clear Safety Flags:** Every package is labeled `Recommended`, `Safe to Remove`, `Caution`, or `Not Safe to Remove` (protected).
- **Reversible by Default:** Disables system packages (`pm disable-user --user 0`) with an optional `pm uninstall -k --user 0` mode and a dedicated **Recover** tab.
- **Unlisted System & User Apps:** Optional toggle in Settings to inspect unlisted system packages, plus last-used info for user-installed apps.
- **ShizuStore Ready (No Root):** Uses `Shizuku.bindUserService` (`IShellService.aidl`) and supports custom-packaged Shizuku managers (including `Shizuku-Next`).
- **Theme Studio:** 26 curated themes + custom 5-colour theme editor persisted via `flutter_secure_storage`.

## Shizuku Setup (Android)
1. Install and start **Shizuku** (or a compatible fork such as Shizuku-Next) using Wireless Debugging or root.
2. Open **BloatGuard** and grant Shizuku permission when prompted (or via **Settings -> Shizuku**).

## Desktop Setup (Linux / Windows / macOS)
1. Enable **USB Debugging** on your Android device.
2. Ensure `adb` (Android Platform Tools) is available in `PATH`.
3. Launch BloatGuard. *(Tip: installing the BloatGuard APK on the phone enables real app-icon streaming over ADB.)*

## License
`GPL-3.0-or-later`
