# Godot Prototype — Implementation Status

**Date:** 5 December 2026  
**Engine:** Godot 4.4.1  
**Status:** Standalone Godot ARM64 Android beta APK successfully exported, signature-verified and published. Not yet integrated into the original Kotlin title-screen app or device-tested.

## Current 3D test scene

The Godot project is in `godot/`. It contains a procedural launch/test environment, camera, flight HUD and a low-poly Starship-inspired test vehicle. The vehicle has a metallic cylindrical hull, nose cone, lower dark heat-shield band, four simplified flaps, circumferential tank seams, six generic engine nozzles and throttle-driven placeholder plume meshes.

The model is deliberately a test article, not a historically accurate SN, V1, V2, V3 or V4. Engine positions and vehicle proportions are simplified.

## Flight controls

- Manual mode: throttle, pitch, yaw and roll sliders command the vehicle.
- Assist mode: attitude sliders act as angular-rate nudges with damping.
- Autopilot mode: the attitude controller attempts to keep the vehicle upright.
- Individual engine buttons toggle each configured test engine; the master cutoff requires confirmation.
- Reset restores the test vehicle, engines and propellant.

The automated test-flight button runs a vertical profile: powered ascent toward a 180 m target, a short altitude hold, then a controlled powered descent and touchdown. Auto Land can be requested independently while airborne. The controller is a simple vertical velocity/acceleration loop, not a landing system with horizontal navigation, terrain-relative guidance, engine gimbal modelling or full Starship flight software.

## Atmosphere and environment

The live atmosphere panel exposes:
- Sea-level air density: 0.2–2.0 kg/m³
- Exponential scale height: 3,000–16,000 m
- Gravity: 1–15 m/s²
- Wind speed: 0–40 m/s
- Wind direction: 0–359°

Density and scale height affect the simplified atmospheric density and drag calculation. Wind changes air-relative velocity for drag. Gravity changes the rigid body's gravity scale. A basic visual fog response follows the density setting. These are sandbox controls, not a full meteorological model or a geographically accurate atmosphere.

## Simulation scope

Implemented:
- Godot rigid-body 3D vehicle with collision shape.
- Gravity, exponential atmospheric density, quadratic drag and configurable wind.
- Per-engine thrust contributions and engine state.
- Simple propellant mass flow and changing vehicle mass.
- Manual, assist and vertical autopilot attitude control.
- Automated ascent, altitude hold, landing and touchdown state transitions.
- Touch HUD, engine controls, live telemetry, atmosphere settings and reset.
- Adaptive follow camera.
- Procedural ground/pad/sky lighting and low-cost placeholder plumes.

Still absent:
- Full six-degree-of-freedom Starship aerodynamic model and validated inertia tensor.
- Engine ignition/shutdown transients, throttling envelopes, gimbal actuators and engine-specific thermal/pressure states.
- Tank pressurisation, propellant slosh, feed-system dynamics and detailed cryogenic thermodynamics.
- Variable mass distribution and centre-of-mass/inertia updates as propellant is consumed.
- Aerodynamic flap deflection, lift/moment coefficients, hypersonic heating, TPS tile damage and structural failure.
- Horizontal landing guidance, landing-site selection, terrain avoidance and precision pad targeting.
- Orbital mechanics, staging, Super Heavy, Mechazilla and recovery operations.
- Final Raptor audio/visual treatment; current plume is a placeholder.
- Persistent save integration with the four-World store.

All test vehicle parameters (700 t dry mass, 500 t propellant, six 2.25 MN generic engines and 330 s Isp) are gameplay placeholders, not real Starship specifications.

## Verification

The Godot CI workflow has successfully imported/parsed the project and run:
- Flight-model calculation tests.
- Main-scene and vehicle smoke test, including a 3D rigid-body powered lift-off check.
- Automated ascent/hold/landing controller tests, including a deterministic closed-loop vertical profile.
- Four-World persistence and isolation tests.

These tests do not replace a visual/manual flight test on the Galaxy A15 5G. No target-device FPS, thermal or touch-usability claim is made.

## Android packaging

A standalone ARM64 Android debug APK has now been built and published by GitHub Actions. The workflow installs the Godot 4.4.1 Android templates, Android SDK/NDK and Java 17, exports the project, verifies the APK signature and checks the package metadata. The first export issues were corrected: the workflow now uses setup-android v4, installs the complete matching template set, and enables the ETC2/ASTC texture-import setting required by Godot's Android exporter.

- Build: [Godot Android Flight Test APK workflow](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/47514416403)
- Artifact: `starship-flight-test-android-arm64-beta` (retained for 14 days from 5 December 2026)
- Package: `com.selfbot.starshipflightsimulator.flighttest`
- Version: `0.2.0-beta` (versionCode 2), target SDK 34
- APK size: 27,014,729 bytes
- APK SHA-256: `e95a65accbeec9cdc03a2dc5864d64f5bfc5d9da5101070007bd252ceae6bf31`

The original Kotlin beta APK remains a separate title-screen/diagnostics build. The Godot test APK uses a distinct Android package ID and can be installed alongside it. This is not yet a merged Godot runtime inside the original Kotlin app.

## Next engineering gates

1. Complete and verify the standalone Godot Android ARM64 debug APK export.
2. Install and manually test on the Samsung Galaxy A15 5G.
3. Fix any touch layout, orientation, crash, thermal or rendering issues found on-device.
4. Improve attitude/vertical control using repeatable test cases before adding horizontal guidance.
5. Add data-driven engine/vehicle configurations and component condition.
6. Replace placeholder plumes with a scalable visual/audio system after device profiling.
7. Integrate Godot into the main Android app only after the standalone test build is stable.
