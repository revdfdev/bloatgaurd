# Releasing BloatGuard

## 1. Build & Sign the Release APK

```sh
python3 release.py
```

By default this uses `~/keys/release.jks` and writes `dist/bloatguard-<version>-release.apk`.
You can override the path or alias with `BG_KEY`, `BG_ALIAS`, and `BG_KEY_PASSWORD`.

Keep your keystore and password backed up outside the repository.

## 2. Tag & Publish on GitHub

```sh
git tag v1.0.0
git push origin v1.0.0
```

Create a GitHub Release on `https://github.com/revdfdev/bloatgaurd/releases` for tag `v1.0.0` and attach `dist/bloatguard-1.0.0-release.apk`.

## 3. Submit to ShizuStore

Follow [release/shizustore/submission.md](release/shizustore/submission.md) to open a PR on `timschneeb/awesome-shizuku` once the `v1.0.0` GitHub Release is live.

## 4. Submit to F-Droid

1. Fork `https://gitlab.com/fdroid/fdroiddata`.
2. Copy [release/fdroid/io.github.revdfdev.bloatguard.yml](release/fdroid/io.github.revdfdev.bloatguard.yml) into `metadata/io.github.revdfdev.bloatguard.yml`.
3. Open a merge request against `fdroiddata`.
