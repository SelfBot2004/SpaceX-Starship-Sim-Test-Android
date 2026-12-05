# Godot Prototype — Implementation Status

**Date:** 5 December 2026  
**Engine:** Godot 4.4.1  
**Status:** Standalone Godot ARM64 Android beta APK successfully exported, signature-verified and published. Not yet integrated into the original Kotlin title-screen app or device-tested.

## Current 3D test scene

The Godot project is in `godot/`. It contains a procedural launch/test environment, mock Mechazilla catch tower, camera, flight HUD and a procedural Starship V3-inspired upper-stage test vehicle. The vehicle exterior is now being rebuilt against a **Starship V3 / Block 3 public-reference snapshot**, using Ship 42 (Flight 15 catch) and Ship 40 (Flight 13 barge recovery) as separate recent vehicle references. The model uses an approximately 52.1 m overall ship height and 9 m diameter, a multi-station ogive nose, a stainless-steel barrel, circumferential ring joints, a curved windward ceramic-tile sector, four independently animated flaps in the correct two-forward/two-aft arrangement, and a six-engine layout visually separating three sea-level bells from three larger vacuum bells.

The forward flap pair is placed high on the ogive, with its root profile following the nose taper and its panels swept toward shorter outboard tips; the aft pair is lower, opposite each other and tapers from root to tip. The forward hinge height, aft hinge band, tip reach and panel thickness are photo-derived estimates, not dimensioned SpaceX drawings. V3 aft-hinge RCS outlet/manifold and plume proxies are visible, with a simplified low-dynamic-pressure attitude-control handover; exact RCS positions and specifications are not public. The Ship collision capsule now matches the 52.1 m by 9 m public envelope, with two additional physical catch-pin collision shapes.

## Flight controls

The HUD now exposes exactly two modes:
- **Manual:** throttle, pitch, yaw and roll are direct pilot commands.
- **Autopilot:** guidance controls the flight phases and throttle, while pitch, yaw and roll remain available as additive pilot torque inputs. Moving an attitude slider does not disengage autopilot. Throttle remains guidance-managed in this mode.

The primary launch action starts the vehicle upright on a ground pad offset 120 m from the tower and runs a single 6 km ascent, engine cutoff, target-directed bellyflop, powered flip, landing burn and fixed-height chopstick catch sequence. Selecting Autopilot from standby starts this same sequence rather than leaving the vehicle in an idle autopilot state. The vacuum engines remain visible but are excluded from the atmospheric test profile. Around 4.8 km, one sea-level Raptor is deliberately cut only when two-engine T/W is at least 1.12 and the landing fuel budget remains protected; the reduced-thrust vehicle continues toward 6 km. If the engine-out gate is not satisfied, no forced cutoff occurs. The ascent controller reserves an 18% landing target plus a 23-second two-engine landing-burn estimate; 15% is tracked as a lower reserve floor. Actual end-of-flight reserve is not yet validated. Guidance is still a simplified experimental game controller, not flight-qualified guidance or Starship flight software.

## Atmosphere and environment

The live atmosphere panel exposes:
- Sea-level air density: 0.2–2.0 kg/m³
- Exponential scale height: 3,000–16,000 m
- Gravity: 1–15 m/s²
- Wind speed: 0–40 m/s
- Wind direction: 0–359°

Density and scale height affect exponential atmospheric density, dynamic pressure, broadside/tail-first drag and flap force. Wind changes air-relative velocity for drag and control surfaces. Gravity changes the rigid body's gravity scale. A basic visual fog response follows the density setting. The bellyflop uses a high broadside projected area and aerodynamic drag to oppose descent; per-flap forces are applied at the four flap hinge locations. This is still a simplified coefficient model, not CFD or validated Starship aerodynamics. These are sandbox controls, not a full meteorological model or a geographically accurate atmosphere.

## Simulation scope

Implemented:
- Godot rigid-body 3D vehicle with collision shape.
- Gravity, exponential atmospheric density, quadratic air-relative drag, dynamic pressure, broadside-vs-axial projected area, simple body lift and configurable wind.
- Four individual aerodynamic flap forces applied at their hinge offsets, with dynamic-pressure-dependent authority and live flap-angle telemetry.
- Conditional one-engine sea-level cutoff near 4.8 km when two-engine thrust-to-weight and protected fuel budget permit; reduced-thrust climb continues toward 6 km.
- 18% target landing reserve, 15% reserve floor telemetry and a conservative landing-burn budget in the ascent cutoff gate.
- Flight debug export writes a timestamped UTF-8 text file into public `Documents/Starship Flight Simulator/` and requests the Android file manager to open that folder.
- Per-engine thrust contributions and engine state.
- Simple propellant mass flow and changing vehicle mass.
- Two-mode Manual/Autopilot control; pilot attitude inputs remain available while autopilot guidance stays engaged.
- Automated 6 km ascent, belly-flop, flip, powered descent and mock tower-catch state transitions.
- Touch HUD, engine controls, live telemetry, atmosphere settings and reset.
- Adaptive follow camera with Orbital, Cinematic, Flap Cam, Engine Cam and Tower Cam presets.
- Pause menu with Resume Game, Exit to Menu, Settings and Open Debug Log Folder; an in-app flight test menu is available after exiting to menu.
- Append-only session debug logging with app lifecycle, telemetry, camera gestures, pilot inputs, settings, engine controls and menu actions.
- Procedural ground/pad/sky lighting and a textured target bullseye.
- Procedural stainless-steel hull texture, staggered hexagonal TPS texture on the windward hull and all four flaps, and patchy frost/condensation overlays.
- Cryogenic vent particle clouds from tank/service areas.
- Six individual Raptor 3-inspired visual assemblies with chamber/injector detail, contoured sea-level/vacuum nozzle bells, gimbal rings/actuators, feed lines, per-engine animated plumes and dynamic light.
- Four-legged approximately 146 m Mechazilla-style open lattice tower with repeated X-bracing, elevated carriage and long parallel chopsticks that close horizontally at fixed height.
- Two protruding Ship catch-pin collision proxies and two physical chopstick contact-pad colliders. Capture requires both pin proxies to be in their corresponding closed-pad envelopes, low approach speed and near-upright alignment. Arm/pin structural loads and real actuator dynamics remain unmodelled.

Still absent:
- Full six-degree-of-freedom Starship aerodynamic model and validated inertia tensor.
- Engine ignition/shutdown transients, throttling envelopes, gimbal actuators and engine-specific thermal/pressure states.
- Tank pressurisation, propellant slosh, feed-system dynamics and detailed cryogenic thermodynamics.
- Variable mass distribution and centre-of-mass/inertia updates as propellant is consumed.
- Validated per-flap aerodynamic lift/moment coefficients, hypersonic heating, TPS tile damage and structural failure. Flaps now produce physical force at their hinges, but coefficients and control laws remain simplified and unvalidated.
- Horizontal landing guidance, landing-site selection, terrain avoidance and precision pad targeting.
- Orbital mechanics, staging and Super Heavy; the current mock Mechazilla catch is a local solo-ship recovery demonstration only.
- Final Raptor audio, detailed engineering-grade Raptor meshes and calibrated plume/combustion effects; current engine models and plumes are procedural visual approximations.
- Real cryogenic thermodynamics, boil-off, frost growth and vent flow; current frost and vent clouds are visual effects only.
- Engineering-grade Mechazilla geometry, catch-pin load transfer, carriage/arm actuator dynamics, contact stress and validated catch-control tolerances. Current pin/pad collision is a game-scale contact proxy, not a structural simulation.
- Persistent save integration with the four-World store.

The current configuration retains gameplay placeholders for dry mass (120 t), propellant (450 t), per-engine thrust (2.25 MN), Isp (330 s), aerodynamic coefficients and control gains. These are not real Starship specifications. The visual engine class arrangement (three sea-level plus three vacuum) follows the public V3 architecture, but nozzle dimensions and mount coordinates are approximate.

## Verification

The Godot CI workflow has successfully imported/parsed the project and run:
- Flight-model calculation tests.
- Main-scene and vehicle smoke test, including a 3D rigid-body powered lift-off check.
- Automated ascent/hold/landing controller tests, including a deterministic closed-loop vertical profile.
- Four-World persistence and isolation tests.

The current test suite also checks the two-mode HUD, pilot attitude input while autopilot remains active, conditional engine-out logic, failed-engine persistence through landing, 6 km atmospheric density, upward bellyflop drag, and dynamic flap force. The Android public-folder debug export and Samsung folder-opening behaviour require device-side validation. The in-app debug log now appends across sessions; a pause-menu action exports a timestamped public copy. These tests do not replace a visual/manual flight test on the Galaxy A15 5G. No target-device FPS, thermal or touch-usability claim is made.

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
4. Validate the Ship 42 / V3 silhouette, engine-bay geometry, tile boundaries and flap profiles from multiple camera angles.
5. Replace approximated Raptor geometry and procedural textures with photo-calibrated meshes/materials where public references permit.
6. Calibrate per-flap aerodynamics, inertia, gimbal response, plume and cryogenic effects independently of the visual model.
7. Replace the mock tower with measured catch-arm geometry, animated latches and contact/clearance telemetry.
8. Integrate Godot into the main Android app only after the standalone test build is stable.
