# Android V1 — Title Screen

**Version:** 0.1.0-beta (versionCode 2)  
**Status:** First public-facing beta preview; interactive title/menu shell only.  
**Package ID:** `com.selfbot.starshipflightsimulator`

## Included in V1

- Native Android title screen using the plain Starship Flight Simulator title and an original staggered hexagonal heat-shield tile motif; no SpaceX logo or corporate mark.
- App name, launcher icon and adaptive icon branding.
- Interactive Start Beta, Worlds, Settings, Credits & Licences, and Diagnostics & Logs menu actions. Start/Worlds/Settings accurately explain which systems are not yet implemented.
- In-app diagnostics menu with combined sharing and individual text-file export.
- Three bounded UTF-8 logs: session.txt, events.txt and errors.txt; session IDs correlate records across launches and error records include a ChatGPT handoff instruction.
- Landscape layout with Android 15+ edge-to-edge system-bar safe-area handling and scroll fallback for short displays.
- Stable application ID and version metadata for future in-place updates.
- APK inspection, signature verification, checksum verification and ADB install/update tooling.
- GitHub Actions workflow that builds a debug APK, verifies it and publishes it as a workflow artifact.

## Not included

No 3D scene, vehicle, flight controls, physics, worlds, save system, launch site or simulation systems are implemented in this V1. The Start Beta, Worlds and Settings actions are informational entry points; they do not imply that flight simulation, saves or settings systems are implemented.

## Installer identity

Android owns the system Package Installer UI. The project provides the application label, launcher/adaptive icon, package ID and version metadata that Android uses when presenting the app for installation. It does not replace or skin Android's installer.

## Stable update identity

Do not change the application ID after users install V1. Keep the same signing certificate for all builds intended to update the same installation, and increment versionCode for every update. Debug and release signing identities are separate; a debug APK cannot update an app installed with a different release certificate.

The repository deliberately contains no signing keystore or credentials. The CI workflow creates a debug-signed APK for development testing. A production release workflow should use a private signing key stored in GitHub Actions secrets, after the owner has created and securely backed up that key.

**CI debug-build limitation:** GitHub-hosted runners are disposable, so the default Android debug keystore can differ between workflow runs. Unless a stable debug signing key is configured securely for CI, a later APK may not update an earlier installation in place. Uninstalling first will remove app-private data. The current V1 has no World saves yet, but this must be resolved before users rely on persistent save data or frequent in-place updates. Android app backup is currently disabled so diagnostic logs are not included in automatic backup; add explicit backup rules for World saves while continuing to exclude diagnostics when persistence is implemented.

## Build

The GitHub Actions workflow at `.github/workflows/android-apk.yml` builds the debug APK and uploads it as `starship-flight-simulator-beta-debug-apk`.

For a local build with Android SDK and Gradle 8.9 installed:

```sh
gradle --no-daemon :app:assembleDebug
python tools/apk_manager.py verify app/build/outputs/apk/debug/app-debug.apk
```

See [APK handler and verifier documentation](../tools/README_APK.md).

See [AI-readable diagnostics format](AI_READABLE_DIAGNOSTICS.md) for file schemas, retention, privacy and troubleshooting instructions.
