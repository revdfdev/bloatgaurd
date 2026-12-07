# Changelog

## v1.0.0 - 2026-12-07

- Initial cross-platform release for **Android (Shizuku)** and **Desktop (Linux, Windows, macOS via ADB)**.
- Added 5,411-package catalog merging Universal Android Debloater (UAD-ng) with curated **FOSS / F-Droid / ShizuStore** alternative recommendations.
- Added safety flags (`Recommended`, `Safe to Remove`, `Caution`, `Not Safe to Remove`) with protection for critical system packages.
- Added unified **Apps** tab (`All Apps`, `System & OEM`, `User`) and **Recover** tab (`pm enable` / `cmd package install-existing`).
- Added multi-action selection bar (`Disable`, `Uninstall`, `Recover`), tap-for-details sheet/pane, and real Android app icons on both mobile and desktop ADB.
- Added `Shizuku.bindUserService` (`IShellService.aidl`) with support for custom-named Shizuku forks (`Shizuku-Next`).
- Added **Theme Studio** (26 curated themes + 5-colour custom theme editor) and encrypted persistence via `flutter_secure_storage`.
