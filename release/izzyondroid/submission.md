# IzzyOnDroid Inclusion Request

Open a new issue at <https://codeberg.org/IzzyOnDroid/repo/issues> after publishing the `v1.0.0` GitHub Release with `bloatguard-1.0.0-release.apk` attached:

- **App Name:** BloatGuard
- **Package ID:** `io.github.revdfdev.bloatguard`
- **Source Code:** <https://github.com/revdfdev/bloatguard>
- **License:** `GPL-3.0-or-later`
- **Release APK:** <https://github.com/revdfdev/bloatguard/releases> (`bloatguard-1.0.0-release.apk`)
- **Fastlane Metadata:** `fastlane/metadata/android/en-US/` (includes `title.txt`, `short_description.txt`, `full_description.txt`, `changelogs/1.txt`, `images/icon.png`, `images/phoneScreenshots/`)
- **Reproducible Builds:** `dependenciesInfo` (`includeInApk = false`, `includeInBundle = false`) disabled in `android/app/build.gradle.kts`
- **Trackers / Anti-Features:** None (no network calls, ads, or analytics; uses Shizuku on-device)
