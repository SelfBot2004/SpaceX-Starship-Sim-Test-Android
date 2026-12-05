# Godot Flight Test — Quick Start

**Build target:** Standalone Android ARM64 debug APK  
**Current build:** 0.2.0-beta, versionCode 2  
**Workflow:** [Download the published flight-test artifact](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/47514416403) (artifact retention is 14 days).

## Install the beta

Download `StarshipFlightTest.apk` from the ChatGPT attachment or open the workflow link above, scroll to **Artifacts**, and download `starship-flight-test-android-arm64-beta`. Extract the ZIP and install the APK on the Android device. Android may ask you to allow installation from the browser or file manager used to open it. This is a debug-signed test build, not a Play Store release. Its package ID is `com.selfbot.starshipflightsimulator.flighttest`, so it installs separately from the original Kotlin menu app.

## First flight

1. Open the Godot flight-test app.
2. Leave the vehicle at the pad and tap **AUTO TEST FLIGHT**.
3. The autopilot commands ascent toward approximately 180 m, holds briefly, then transitions into a powered descent and touchdown.
4. Watch altitude, vertical speed, throttle, thrust, propellant, engine count, air density and gravity in the telemetry panel.
5. Use **RESET TEST VEHICLE** to restore the initial test configuration.

## Manual flight

- Set **MANUAL** to use the throttle, pitch, yaw and roll sliders directly.
- Set **ASSIST** to use the attitude sliders as angular-rate nudges.
- **AUTOPILOT** stabilises the vehicle vertically. The dedicated AUTO TEST FLIGHT button starts the complete ascent/hold/landing sequence.
- **AUTO LAND** requests a powered landing from the current airborne state.
- Individual E1–E6 buttons request a guarded engine restart/shutdown. **SHUT DOWN ALL ENGINES** is a confirmed master cutoff.

## Atmosphere

Open **ATMOSPHERE / ENVIRONMENT SETTINGS** to adjust sea-level air density, atmospheric scale height, gravity, wind speed and wind direction. Changes apply live. Start with default values for the baseline test.

## Important limitations

This is a vertical flight-control demonstrator, not a complete Starship simulator. The test vehicle's mass, propellant, engine count/thrust, specific impulse, engine positions and control gains are explicitly gameplay placeholders. The autopilot does not perform horizontal navigation, terrain-relative guidance, engine-out landing planning or full vehicle flight software. The 3D engine plume is a low-cost placeholder. A successful CI build does not establish performance or stability on the Galaxy A15; manual device testing is required.
