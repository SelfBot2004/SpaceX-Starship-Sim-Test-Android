# Starship Android handset validation

Status: NOT YET DEVICE TESTED

Target handset: Samsung Galaxy A15 5G (ARM64). This guide is for the Starship Godot flight-test APK, not the separate native Android shell APK.

## Candidate build

- Tested code commit: `0c4d4679e708898bb92b0840977e9af9247dba76`
- Package: `com.selfbot.starshipflightsimulator.flighttest`
- Version: `0.3.0-beta` (version code 3)
- Architecture: Android ARM64 / `arm64-v8a`
- APK size: 38,626,653 bytes (about 36.8 MiB)
- Signing: debug certificate; APK Signature Schemes v2 and v3 verified
- CI: Godot Prototype Validation passed; Starship-specific Gameplay QA passed. The wider Gameplay QA workflow has a separate Super Heavy persistence failure, not a Starship test failure.

The build is a test APK, not a store/release build.

## Install

1. Download `StarshipFlightTest.apk` to the phone's Downloads folder.
2. Open Samsung My Files, select the APK and follow Android's install prompt.
3. If Android blocks the install, allow the file-opening app to install unknown apps, then retry.
4. If an existing copy reports a signature mismatch, do not immediately uninstall it if it contains World saves. Export/record anything important first; uninstalling an app clears its local data.
5. Launch the app and confirm it reaches the flight deck without a crash.

## Test conditions

- Start with the phone cool, battery above 40%, and other heavy apps closed.
- Use the Balanced graphics profile and the normal 720p rendering target if exposed by the build.
- Keep the phone unplugged during the thermal run.
- Record the Android version, available storage and whether Battery Saver is enabled.
- Do not compare a cold-start run with a run after the phone has thermally throttled.

## Required test sequence

| Test | Procedure | Pass condition |
|---|---|---|
| Cold launch | Force-stop, then launch the app three times | No crash, black screen or missing vehicle |
| Idle stability | Leave the flight deck idle for five minutes | No crash, runaway memory growth or severe stutter |
| Engine response | Start Manual mode; ignite and throttle each engine individually | Correct engine responds; spool and shutdown are visibly progressive |
| Engine restart | Shut an engine down, immediately request restart, then retry after cooldown | Immediate restart is rejected; restart is accepted after cooldown |
| 6 km ascent | Run the standard automated 6 km flight | Engines spool, propellant falls, vehicle mass changes, cutoff occurs near target altitude |
| Engine-out ascent | Select the optional training engine-out challenge | One sea-level engine fails; the remaining two continue the ascent and the event appears in telemetry |
| Belly-flop / flip | Continue the automated recovery | Four flaps respond; Ship transitions through belly-flop and powered flip without losing control |
| Landing / catch | Complete the recovery with the tower ready | Both catch-pin contacts are required; capture does not visibly teleport the Ship |
| World persistence | Save, switch Worlds, return and restore | Vehicle, fuel, engine cooldowns, TPS and damage state restore without leaking into another World |
| Camera / touch | Orbit, zoom and use all flight controls for five minutes | No stuck gesture, unresponsive control or orientation issue |
| Thermal run | Repeat two complete flights back-to-back | No crash, extreme slowdown or thermal warning |

The orbital plan is still an experimental upper-level simulation path. Do not treat an orbital insertion or re-entry attempt as a validated full-stack launch/recovery demonstration.

## Record results

For each run, record:
- Average FPS and worst sustained FPS (not a single-frame dip)
- Any visible hitching during engine ignition, plume changes, flap movement or catch
- Approximate app memory from Android's app information / developer diagnostics, if available
- Phone temperature/thermal warning, battery drain and whether performance degrades on the second flight
- Touch-control misses, delayed inputs, camera jumps or UI clipping
- Crashes, freezes and the last visible flight event

Use the in-app diagnostics export after each failed run. Preserve the exported log and note the test name and approximate point of failure.

## Acceptance gate

The Android device gate remains open until all required tests above are run on the actual handset, the app completes repeated flights without crashing, the four Worlds restore correctly, and measured performance is acceptable for sustained play. The 60 FPS target is an objective to measure, not a result already demonstrated by CI.
