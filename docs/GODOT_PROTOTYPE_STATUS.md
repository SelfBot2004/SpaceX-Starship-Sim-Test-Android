# Asterion Godot Prototype — Implementation Status

## Current Asterion architecture and planar implementation — 8 December 2026

**Product direction: 2D / 2.5D.** The 3D rigid-body scene below is retained as an experimental reference only. It is not the intended final runtime and must not be used to override the architecture decision in [ASTERION_2D_25D_ARCHITECTURE.md](ASTERION_2D_25D_ARCHITECTURE.md).

The project now boots into a native 2D Asterion application shell. The legacy 3D prototype remains available as a separately testable reference scene. The first planar implementation includes:

- `godot/scripts/planar_flight_state.gd`: authoritative planar position, velocity, attitude, mass and propellant state.
- `godot/scripts/planar_flight_model.gd`: headless fixed-step force and mass-flow integrator, independent of Node2D/Node3D transforms.
- `godot/scripts/planar_vertical_autopilot.gd`: deterministic vertical ascent, altitude hold and powered-descent controller with bounded throttle commands and manual override.
- `godot/scripts/starship_return_autopilot.gd`: first-pass Starship-specific return phase controller covering entry attitude, belly-flop, engine-start interlock, landing flip, powered landing, tower alignment and capture gating. This is currently a guidance state-machine prototype, not yet connected to the live flight integrator or a validated Starship aerodynamic model.
- `godot/scripts/flight_plan_model.gd`: propagates the selected vertical mission through the same planar physics and autopilot code, returns trajectory waypoints and predicted touchdown/performance data, and blocks launch if the profile cannot complete with the selected propellant.
- `godot/scripts/planar_flight_demo.gd` and `godot/scenes/planar_flight_demo.tscn`: side-on 2D flight view with a basic rocket silhouette, ground/pad, trajectory trace, two-axis presentation-only altitude/downrange tracking, throttle and pitch sliders, ignition/cutoff, reset and telemetry. Four independent flap visuals now move smoothly toward commanded deflections; the engine plume has a layered core/outer shape with bounded deterministic flicker. Both effects are visual-only until linked to Starship guidance and engine state.
- `godot/scripts/asterion_2d_main.gd` and `godot/scenes/asterion_2d_main.tscn`: native Node2D application entry point using the existing Asterion navigation shell, with no 3D world nodes.
- `godot/project.godot` now launches `asterion_2d_main.tscn` by default. The older `godot/scenes/main.tscn` and `godot/scripts/main.gd` remain as the legacy 3D flight-test scene and are still covered by their own smoke test.
- The native 2D main scene exposes the tested vertical autopilot and manual flight paths. The Flight Planner numerically propagates the selected vertical profile through the same planar model/controller used by the live demo. Vehicle mass, propellant, engine count, thrust, Isp and basic aerodynamic settings are passed from the selected configuration into the planar simulation.
- `godot/tests/test_planar_flight_model.gd`: planar force, thrust, drag, fuel cutoff, attitude bound, repeatability and visual axial-roll isolation tests.
- `godot/tests/test_planar_vertical_autopilot.gd`: closed-loop 180 m ascent/hold/descent test, touchdown-speed envelope, remaining propellant and repeatability checks.
- `godot/tests/test_starship_return_autopilot.gd`: first-pass phase sequencing, engine-relight gating, flap-command output and tower-readiness interlock tests.
- `godot/tests/test_planar_flight_scene.gd`: side-on scene, camera/presentation isolation, powered ascent, manual pitch response, four-flap animation convergence, bounded plume flicker and reset checks.
- `godot/tests/test_asterion_2d_main.gd`: verifies the native 2D entry scene, planner navigation, no 3D world nodes and Hangar-to-flight-to-Hangar handoff.

The planar model uses a local tangent-plane convention with +X downrange and +Y altitude. The view maps altitude-up simulation coordinates to screen-down coordinates. Visual camera offset and axial-roll state are not part of the physics inputs.

**Model limitations:** this is an early 2D demonstrator, not a validated launch vehicle simulator. The current demo uses a single generic test vehicle, constant gravity, exponential-density atmosphere, simplified drag/lift, fixed nominal thrust and Isp, and a basic attitude-rate limiter. It does not yet implement sourced vehicle data, thrust curves, variable gravity, robust contact/landing dynamics, horizontal guidance, structural loads, engine transients, orbital mechanics, staging or recovery. The vertical controller is a gameplay test controller, not flight-proven guidance. The simplified lift calculation requires further review before being used for flight-critical guidance.

**Verification:** the planar model, autopilot, native 2D main, scene handoff, legacy prototype and numerically propagated Flight Planner tests are in the Godot headless CI workflow. Latest verified validation: [run #831](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/47991812204). CI passing establishes parser and automated test results only; it does not establish physical fidelity, visual quality, Android performance or Galaxy A15 compatibility. The new 2D main scene is now the configured app entry point. The legacy 3D scene is retained separately and is not loaded by the default 2D application.


**Date:** 5 December 2026  
**Engine:** Godot 4.4.1  
**Status:** Standalone Godot ARM64 Android beta APK successfully exported, signature-verified and published. Not yet integrated into the original Kotlin title-screen app or device-tested.



## Starship return / landing presentation milestone — 8 December 2026

Added the first dedicated Starship return guidance state machine and a separate design specification in [STARSHIP_ENTRY_FLIP_AND_TOWER_CATCH.md](STARSHIP_ENTRY_FLIP_AND_TOWER_CATCH.md).

The controller's initial event phases are entry attitude, belly-flop, engine start, landing flip, powered landing, tower alignment, capture pending, captured, aborted and missed. It requires engine-start confirmation before the flip and tower/chopstick readiness before committing to the catch approach. It emits four flap commands and capture-permission state.

**Important implementation boundary:** this first controller is not yet integrated with the live planar flight loop, and its flap commands do not yet generate aerodynamic forces. The current 2D physics still lacks a validated Starship entry aerodynamic model, thermal model, variable mass/inertia, engine ignition/transient model and actual tower collision/capture geometry. Do not describe this milestone as an accurate or playable Starship belly-flop-and-catch autopilot yet.

The flight scene now has four independently addressable flap visuals with rate-smoothed motion and a deterministic, bounded plume-flicker effect. These are presentation-only. The scene regression test covers flap convergence and plume bounds. The first headless run [#838](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/47992511738) passed all 15 validation suites, including the initial return-phase/interlock test. Additional capture-envelope and excessive-dynamic-pressure assertions were committed after that run and have not yet been re-run in CI.

## Experimental legacy 3D test scene — not the target architecture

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


## Latest Android build with native 2D entry point and propagated Flight Planner

A fresh standalone ARM64 debug APK was exported from feature-branch commit `5bf40f906b38c15a30c5942a7b861b179fcb859f`. This source includes the native 2D main scene, side-on planar flight demo, manual controls, vertical autopilot, shared stage/phase mission-plan data and numerically propagated vertical trajectory preview.

- Workflow: [Godot Android Flight Test APK — run #558](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/47991812387)
- Artifact: [starship-flight-test-android-arm64-beta](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/47991812387/artifacts/16138045471)
- Package: `com.selfbot.starshipflightsimulator.flighttest`
- Version: `0.2.0-beta`, versionCode 2, target SDK 34
- Uploaded artifact ZIP size: 26,836,312 bytes
- Artifact ZIP SHA-256: `a34ca9e52b2d3328f1085957311db0e65a9322d31b845a5c9270db732b6e6e5f`
- APK signature verification: passed (v1, v2 and v3 schemes)
- Artifact expiry: 22 December 2026

The build is CI-exported and signature-verified. It has not yet been installed or manually tested on the Galaxy A15. The default startup is the native 2D application shell; the legacy 3D prototype remains separate and is not loaded by the default scene.

## Next engineering gates

1. Complete and verify the standalone Godot Android ARM64 debug APK export.
2. Install and manually test on the Samsung Galaxy A15 5G.
3. Fix any touch layout, orientation, crash, thermal or rendering issues found on-device.
4. Improve attitude/vertical control using repeatable test cases before adding horizontal guidance.
5. Add data-driven engine/vehicle configurations and component condition.
6. Replace placeholder plumes with a scalable visual/audio system after device profiling.
7. Integrate Godot into the main Android app only after the standalone test build is stable.
