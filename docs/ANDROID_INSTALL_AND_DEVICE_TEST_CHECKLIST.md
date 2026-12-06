# Android test build — install and device-check runbook

**Target device:** Samsung Galaxy A15 5G  
**Build:** standalone Godot 4.4.1 ARM64 test app  
**Current project branch:** `phase/01-scale-and-asset-foundation`

This runbook is for installing the Godot flight-test APK directly on an Android phone. It does not require a Windows PC. The Kotlin V1 title-screen app and the Godot flight-test app are separate packages.

## 1. Current verified development-branch build

A successful ARM64 Godot APK build is available from [GitHub Actions run 47598524550](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/47598524550).

- Build commit: `f099b2b1178cb40f97f60961535836e64fe58fe4` (Godot/runtime source is unchanged by subsequent documentation-only commits).
- Artifact: `starship-flight-test-android-arm64-beta`.
- Artifact size: 37,891,387 bytes.
- GitHub artifact SHA-256 digest: `0793d9f3f62e683a717a4fa1947662aff2d372aa6627224e12d9661e67536799`.
- Expires: 20 December 2026.
- Result: project import, all four Godot test suites, ARM64 export, package/signature verification and artifact publication passed.

## 2. Build the APK from the development branch

The Godot Android workflow is `.github/workflows/godot-android-apk.yml`.

- The workflow has a manual `workflow_dispatch` trigger. In GitHub Actions, open **Godot Android Flight Test APK**, choose **Run workflow**, select `phase/01-scale-and-asset-foundation`, and run it.
- The workflow now runs automatically on pushes to `main` and `phase/**`, and on pull requests targeting either. The workflow runs the four headless Godot test suites before exporting the APK. This CI change is committed; the current development HEAD still needs a fresh successful run.
- Wait for the workflow to finish successfully. Open the run and download the artifact named `starship-flight-test-android-arm64-beta`.
- The artifact is a ZIP containing the APK. Actions artifacts currently have a 14-day retention period.
- Do not use an APK from an older commit without checking its commit SHA and build notes.

## 3. Install directly on the Galaxy A15

1. Open the successful GitHub Actions run in the phone browser and download the artifact ZIP.
2. Open the phone's Downloads folder and extract the ZIP.
3. Tap the extracted `StarshipFlightTest.apk`.
4. If Android blocks the install, open the Android prompt/settings for that source and allow the browser or file manager to install unknown apps. Return to the APK and retry.
5. Confirm the app name and install. Launch **Starship Flight Simulator Test**.
6. Keep the build SHA/run URL with any bug report so the exact tested build can be identified.

The app is landscape-only and ARM64. A successful install is not yet evidence that the flight, controls, saves or performance work correctly on the handset.

## 4. Package and update identity

The standalone Godot test APK currently uses:

- Package ID: `com.selfbot.starshipflightsimulator.flighttest`
- Version name: `0.3.0-beta`
- Version code: `3`
- ABI: `arm64-v8a` only

The separate Kotlin V1 title-screen application uses package ID `com.selfbot.starshipflightsimulator`. Do not confuse the two APKs.

The current GitHub Actions Godot APK workflow generates a fresh debug keystore for each run. Android may reject an in-place update if the signing certificate differs from the installed build. If Android reports a signature/package conflict, stop rather than repeatedly retrying. Uninstalling and reinstalling may resolve the conflict but deletes app-private World saves. Back up anything important before uninstalling. A stable development signing identity must be configured securely before promising reliable in-place updates; never commit a keystore or password.

## 5. First device smoke test

Record each result as PASS, FAIL or NOT TESTED. Include the exact build SHA, workflow run, Android version and any diagnostic log.

- [ ] App installs and cold-launches.
- [ ] Landscape layout fits the display and system safe areas.
- [ ] Four World slots appear; create/load/reset actions behave as expected.
- [ ] Flight deck opens and telemetry updates.
- [ ] Manual throttle and attitude controls respond.
- [ ] Autopilot begins the selected flight plan and reports phase changes.
- [ ] Camera orbit, zoom, recenter and camera presets work without stealing vehicle input.
- [ ] Pause, resume, exit-to-menu and app background/resume preserve the active World.
- [ ] Atmosphere/wind settings change the displayed/simulated values.
- [ ] Debug log export creates a readable file and Android opens the expected folder.
- [ ] A repeatable flight completes without crash, runaway memory use or severe thermal throttling.
- [ ] Record observed frame rate, memory, device temperature and any crashes.

**Important simulation limitation:** the current tower catch is not yet a verified physics-contact catch. It uses calculated pin/pad coordinate envelopes and then snaps/freezes the vehicle. Treat the current APK as a flight-control/visual prototype, not a validated recovery simulator. The complete two-stage Ship/Super Heavy loop is not implemented.

## 6. Reporting a fault

Include:
- APK version and commit SHA.
- Galaxy A15 model variant and Android version.
- World slot and flight plan.
- Steps immediately before the problem.
- Expected versus actual result.
- Whether it happened once or repeatedly.
- Exported debug log, after checking that it contains no personal information.

Do not include passwords, signing keys, account tokens or private credentials in logs or issue reports.
