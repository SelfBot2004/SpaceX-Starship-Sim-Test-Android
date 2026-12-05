# APK handler and verifier

The repository includes `tools/apk_manager.py`, a Python 3 command-line utility for inspecting, verifying and installing the Android package.

## Requirements

- Python 3.10+
- Android SDK Build Tools (`apksigner`) and Android SDK Command-line Tools (`apkanalyzer`)
- Android Platform Tools (`adb`) for device operations
- An authorised Android device with USB debugging enabled for install/update commands

Add the SDK tool directories to PATH, or set `ANDROID_HOME` / `ANDROID_SDK_ROOT`.

## Commands

```sh
python tools/apk_manager.py inspect path/to/app-debug.apk
python tools/apk_manager.py verify path/to/app-debug.apk
python tools/apk_manager.py verify path/to/app-release.apk --cert-sha256 YOUR_CERT_SHA256
python tools/apk_manager.py verify path/to/app-release.apk --sha256 EXPECTED_FILE_SHA256
python tools/apk_manager.py install path/to/app-debug.apk
python tools/apk_manager.py device-check
```

- `inspect` reports package ID, version, file size and SHA-256.
- `verify` checks APK structure, package identity, versionCode, Android APK signature and optional checksum/certificate pin.
- `install` verifies first, checks the currently installed versionCode when present, blocks accidental downgrades, then uses `adb install -r` to install/update in place. It does not uninstall first. Android itself enforces signing-certificate continuity.
- `device-check` checks ADB and the installed package path.

The verifier uses Android's official SDK tooling rather than trusting the APK filename. A valid signature proves the APK is signed and intact; use `--cert-sha256` to enforce a known signer identity. Keep release signing keys private. Never commit keystores, passwords or private signing material.

## Update compatibility

Every update must keep application ID `com.selfbot.starshipflightsimulator`, use the same signing certificate as the installed build, and increase `versionCode`. Android preserves app-private data during a successful in-place update. A debug build signed with the debug key cannot update an APK signed with a different release key.

## Safety notes

This tool does not bypass Android's package installer, signature checks, downgrade protection or user confirmation. It does not download APKs from untrusted sources. Inspect and verify the exact file you intend to install.
