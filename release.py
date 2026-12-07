#!/usr/bin/env python3
"""Build and sign the BloatGuard release APK for GitHub & ShizuStore.

Usage:
  python3 release.py

Environment overrides:
  BG_KEY           Path to keystore (default: ~/keys/release.jks)
  BG_ALIAS         Optional key alias (auto-detected if omitted)
  BG_KEY_PASSWORD  Keystore & key password (prompts interactively if omitted)
"""

import os
import re
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent


def find_sdk() -> Path:
    local_props = ROOT / "android" / "local.properties"
    if local_props.exists():
        for line in local_props.read_text(encoding="utf-8").splitlines():
            if line.startswith("sdk.dir="):
                return Path(line.split("=", 1)[1].strip())
    return Path(os.environ.get("ANDROID_HOME") or Path.home() / "Android" / "Sdk")


def run(cmd: list[str]) -> None:
    if subprocess.run(cmd, cwd=ROOT).returncode != 0:
        raise SystemExit(f"Command failed: {' '.join(cmd)}")


def read_version() -> str:
    pubspec = (ROOT / "pubspec.yaml").read_text(encoding="utf-8")
    match = re.search(r"^version:\s*([^\s+]+)", pubspec, re.MULTILINE)
    if not match:
        raise SystemExit("Could not read version from pubspec.yaml")
    return match.group(1)


def main() -> None:
    if len(sys.argv) > 1:
        print(__doc__)
        return

    version = read_version()
    alias = os.environ.get("BG_ALIAS")
    keystore = Path(
        os.environ.get("BG_KEY") or Path.home() / "keys" / "release.jks"
    )
    has_env_pass = "BG_KEY_PASSWORD" in os.environ

    if not keystore.exists():
        print(f"Creating keystore at {keystore}")
        keystore.parent.mkdir(parents=True, exist_ok=True)
        pass_args = ["-storepass:env", "BG_KEY_PASSWORD"] if has_env_pass else []
        run([
            "keytool",
            "-genkeypair",
            "-keystore",
            str(keystore),
            "-alias",
            alias or "bloatguard",
            "-keyalg",
            "RSA",
            "-keysize",
            "4096",
            "-validity",
            "10000",
            "-dname",
            "CN=BloatGuard",
            *pass_args,
        ])

    run(["flutter", "test"])
    run(["flutter", "build", "apk", "--release"])

    build_tools = sorted(
        (find_sdk() / "build-tools").iterdir(),
        key=lambda p: [int(n) for n in re.findall(r"\d+", p.name)],
    )
    if not build_tools:
        raise SystemExit("Android build-tools not found in SDK directory.")

    apksigner = build_tools[-1] / ("apksigner.bat" if os.name == "nt" else "apksigner")
    built_apk = ROOT / "build" / "app" / "outputs" / "flutter-apk" / "app-release.apk"
    out_apk = ROOT / "dist" / f"bloatguard-{version}-release.apk"
    out_apk.parent.mkdir(exist_ok=True)

    pass_args = ["--ks-pass", "env:BG_KEY_PASSWORD"] if has_env_pass else []
    alias_args = ["--ks-key-alias", alias] if alias else []
    run([
        str(apksigner),
        "sign",
        "--ks",
        str(keystore),
        *alias_args,
        *pass_args,
        "--out",
        str(out_apk),
        str(built_apk),
    ])
    run([str(apksigner), "verify", "--print-certs", str(out_apk)])
    Path(f"{out_apk}.idsig").unlink(missing_ok=True)

    print(f"\nSigned APK ready: {out_apk}")
    print(f"Attach this file to GitHub Release tag v{version}.")


if __name__ == "__main__":
    main()
