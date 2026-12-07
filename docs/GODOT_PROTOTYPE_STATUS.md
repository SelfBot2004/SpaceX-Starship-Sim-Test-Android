# Godot Prototype — Implementation Status

**Date:** 6 December 2026  
**Engine:** Godot 4.4.1  
**Status:** Standalone Godot ARM64 Android beta APK successfully exported, signature-verified and published. Not yet integrated into the original Kotlin title-screen app or device-tested.

## Current 3D test scene

The Godot project is in `godot/`. It contains a launch/test environment, Mechazilla catch prototype, ship-relative/cinematic camera system, flight HUD and a licensed Starship Block 3 exterior GLB fetched and optimised during CI. A procedural body remains as a fallback when the external asset is unavailable. The vehicle exterior is now being rebuilt against a **Starship V3 / Block 3 public-reference snapshot**, using Ship 42 (Flight 15 catch) and Ship 40 (Flight 13 barge recovery) as separate recent vehicle references. The model uses an approximately 52.1 m overall ship height and 9 m diameter, a multi-station ogive nose, a stainless-steel barrel, circumferential ring joints, a curved windward ceramic-tile sector, four independently animated flaps in the correct two-forward/two-aft arrangement, and a six-engine layout visually separating three sea-level bells from three larger vacuum bells.

The forward flap pair is placed high on the ogive, with its root profile following the nose taper and its panels swept toward shorter outboard tips; the aft pair is lower, opposite each other and tapers from root to tip. The forward hinge height, aft hinge band, tip reach and panel thickness are photo-derived estimates, not dimensioned SpaceX drawings. V3 aft-hinge RCS outlet/manifold and plume proxies are visible, with a simplified low-dynamic-pressure attitude-control handover; exact RCS positions and specifications are not public. The Ship collision capsule now matches the 52.1 m by 9 m public envelope, with two additional physical catch-pin collision shapes.

## Flight controls

The flight deck exposes exactly two control modes:
- **Manual:** throttle, pitch, yaw and roll are direct pilot commands.
- **Autopilot:** guidance controls flight phases and attitude, while pitch, yaw and roll remain additive pilot inputs. Throttle can be overridden manually without disengaging autopilot, and a hand-back control restores automatic throttle.

The app opens on exactly four World slots. Each World has independent checksummed persistence for vehicle state, propellant, engine states, flight plan, launch site, atmosphere and camera settings. The flight planner can select Starbase or Kennedy/Cape Canaveral; the latter shows a low-poly VAB landmark and static Artemis/SLS stack separate from the Starship pad/tower. The primary launch action starts the vehicle upright on a ground pad offset 120 m from the tower and runs a selected-altitude suborbital ascent, engine cutoff, target-directed bellyflop, powered flip, landing burn and fixed-height chopstick catch sequence. The flight planner also exposes an experimental Earth-centred orbital ascent/insertion/coast/re-entry profile. Selecting Autopilot from standby starts this same sequence rather than leaving the vehicle in an idle autopilot state. The vacuum engines remain visible but are excluded from the atmospheric test profile. Around 4.8 km, one sea-level Raptor is deliberately cut only when two-engine T/W is at least 1.12 and the landing fuel budget remains protected; the reduced-thrust vehicle continues toward 6 km. If the engine-out gate is not satisfied, no forced cutoff occurs. The ascent controller reserves an 18% landing target plus a 23-second two-engine landing-burn estimate; 15% is tracked as a lower reserve floor. Actual end-of-flight reserve is not yet validated. Guidance is still a simplified experimental game controller, not flight-qualified guidance or Starship flight software.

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
- Landscape-only Android layout; ship-relative 360-degree Orbital camera with pinch zoom, double-tap recenter and full-envelope minimum zoom; Cinematic, Flap Cam, Engine Cam and Tower Cam presets.
- Compact telemetry and hidden-by-default Ship Settings panel, preserving the main ship/plume view.
- Suborbital and experimental orbital flight-plan selection with target altitude and heading/inclination input.
- Experimental Earth-centred orbital gravity, radial ascent, gravity-turn attitude, tangential insertion, circular-orbit speed target, one-period coast event and manual re-entry request.
- KSP-style 1×/2×/5×/10× time scale and event fast-forward to MECO, orbital insertion, full orbit, re-entry, flip, landing or catch; event warp returns to 1× at the selected phase.
- Pilot throttle override remains active while autopilot controls flight phase and attitude; a hand-back button restores guidance throttle.
- Licensed Starship Block 3 exterior GLB fetched and optimised during CI; procedural body remains a fallback. Credits/asset licence panel included in pause menu.
- Main menu with exactly four World slots; create/load/reset, independent checksummed saves, per-World vehicle/atmosphere/camera state, 30-second simulation-time autosave and save-on-event/pause/menu/background.
- Pause menu with Resume Game, Exit to Menu, Settings, Credits / Asset Licences and Open Debug Log Folder; exit to menu preserves the active World rather than resetting the vehicle.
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
- Validated orbital insertion and orbital re-entry. The new orbital mode is experimental Earth-centred point-mass gravity and a simplified tangential insertion controller; it has not yet passed a complete flight, fuel-margin or re-entry test. Booster staging, hot staging and a physically coupled Super Heavy vehicle are still absent; the current recovery is a solo-Ship demonstration.
- Final Raptor audio, detailed engineering-grade Raptor meshes and calibrated plume/combustion effects; current engine models and plumes are procedural visual approximations.
- Real cryogenic thermodynamics, boil-off, frost growth and vent flow; current frost and vent clouds are visual effects only.
- Engineering-grade Mechazilla geometry, catch-pin load transfer, carriage/arm actuator dynamics, contact stress and validated catch-control tolerances. Current pin/pad collision is a game-scale contact proxy, not a structural simulation.
- Full persistence of the expanded sandbox object graph is still absent. The four-slot store is integrated for one Starship test vehicle plus atmosphere/camera/site/flight state; facilities, multiple vehicles, damage/repair, orbital depots, payload logistics, weather progression and complete mission objects remain schema-ready rather than fully interactive.

The suborbital configuration retains gameplay placeholders for dry mass (120 t), propellant (450 t), per-engine thrust (2.25 MN), Isp (330 s), aerodynamic coefficients and control gains. The experimental orbital plan loads 1,200 t propellant as a public-capacity assumption and uses the same simplified dry mass/thrust model; it is not a validated mass breakdown or full-stack ascent performance model. The visual engine class arrangement (three sea-level plus three vacuum) follows the public V3 architecture, but nozzle dimensions and mount coordinates are approximate.

## Verification

The project now includes a dedicated SVG application icon configured in `project.godot`. The latest Android ARM64 workflow exported and signature-verified the APK (v2 and v3 schemes). Headless GLB import still emits a non-fatal null-texture warning that remains under investigation.

The Godot CI workflow has successfully imported/parsed the project and run:
- Flight-model calculation tests.
- Main-scene and vehicle smoke test, including a 3D rigid-body powered lift-off check.
- Automated ascent/hold/landing controller tests, including a deterministic closed-loop vertical profile.
- Four-World persistence and isolation tests.

The current test suite also checks the two-mode HUD, pilot attitude input while autopilot remains active, conditional engine-out logic, failed-engine persistence through landing, 6 km atmospheric density, upward bellyflop drag, and dynamic flap force. The Android public-folder debug export and Samsung folder-opening behaviour require device-side validation. The in-app debug log now appends across sessions; a pause-menu action exports a timestamped public copy. These tests do not replace a visual/manual flight test on the Galaxy A15 5G. No target-device FPS, thermal or touch-usability claim is made.

## Flight deck and save systems

The Godot app is landscape-only. Orbital camera framing follows the Ship's body basis, including bellyflop and flip attitude; double-tapping the main view resets the camera and pinch zoom has an 80 m minimum distance intended to retain the full vehicle and plume. Cinematic, Flap Cam, Engine Cam and Tower Cam presets are available. Ship controls are tucked into a right-side settings drawer. A time-warp popup provides 1×/2×/5×/10× and event fast-forward for MECO, orbital insertion, full orbit, re-entry, flip, landing and catch. The pause menu provides Resume, Exit to Menu, Settings, Credits / Asset Licences and Open Debug Log Folder.

The app-private debug log records lifecycle, one-second telemetry, camera gestures, flight controls, engine changes, settings, Worlds and time-warp events. Public export targets Android's primary external Documents collection and verifies the saved row/byte count before success is reported. Samsung file-manager behaviour still requires physical-device validation.

## Android packaging

A standalone ARM64 Android debug APK has now been built and published by GitHub Actions. The workflow installs the Godot 4.4.1 Android templates, Android SDK/NDK and Java 17, exports the project, verifies the APK signature and checks the package metadata. The first export issues were corrected: the workflow now uses setup-android v4, installs the complete matching template set, and enables the ETC2/ASTC texture-import setting required by Godot's Android exporter.

- Build: [Godot Android Flight Test APK workflow](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/47514416403)
- Artifact: `starship-flight-test-android-arm64-beta` (retained for 14 days from 5 December 2026)
- Package: `com.selfbot.starshipflightsimulator.flighttest`
- Version: `0.3.0-beta` (versionCode 3), target SDK 34, ARM64-only Android export for the Galaxy A15 target
- APK size: 27,014,729 bytes
- APK SHA-256: `e95a65accbeec9cdc03a2dc5864d64f5bfc5d9da5101070007bd252ceae6bf31`

The original Kotlin beta APK remains a separate title-screen/diagnostics build. The Godot test APK uses a distinct Android package ID and can be installed alongside it. This is not yet a merged Godot runtime inside the original Kotlin app.

## Next engineering gates

1. Get the current external-model build, orbital/World tests and Android export green.
2. Install and manually test on the Samsung Galaxy A15 5G, including World switching, double-tap camera reset, pinch zoom, throttle override, time warp and the debug-folder button.
3. Profile the imported Starship Block 3 GLB on the Galaxy A15 and tune simplification, materials, reflections, plume and atmospheric effects to the mobile frame budget.
4. Replace approximated Raptor geometry and procedural plume/cryogenic effects with photo-calibrated assets where licences permit.
5. Calibrate per-flap aerodynamics, inertia, gimbal response and atmospheric flight independently of the visual model.
6. Replace the procedural tower approximation with measured Mechazilla geometry, carriage movement, animated latches and contact/clearance telemetry.
7. Implement a separate Super Heavy vehicle, hot staging, booster return and independent tower catch.
8. Expand launch-site selection beyond the current Starbase/Kennedy scenery prototype, with measured facility layouts and site-specific operational assets.
9. Implement facility editing, historical vehicle configurations, component damage/repair, barges, propellant logistics, orbital depots, payloads and mission planning.
10. Integrate Godot into the main Android app only after the standalone test build is stable.


## Mechazilla operations and residential landing destination — 6 December 2026

A shared `MechazillaOperations` controller is now integrated into the Godot flight-test scene. Starbase and Kennedy use the full-height tower configuration; the controller provides a site identifier, moving carriage, independently animated chopsticks with pad collision proxies, retractable launch quick-disconnect/service boom, servicing-ready state, operator commands, a 10-second countdown interlock, launch release response, recovery positioning, catch-lock state and facility telemetry. The flight HUD now has a Mechazilla Operations panel for prepare/service, countdown, abort, landing-only arm opening and facility reset. Countdown is interlocked to launch-mount states and cannot be initiated while the vehicle is in flight or already caught at the tower.

The previous mock catch transform snap has been removed. The vehicle must now satisfy the two-pin/two-pad contact envelope before entering CAUGHT; the accepted transform is preserved rather than moved to a nominal position. The latch then damps residual motion and freezes the rigid body as a game-scale tower-supported state. This is a better contact gate, but it is **not yet a validated structural load-transfer or actuator simulation**: arm loads, carriage drive forces, joint stress, pin deformation and actuator pressure are not modelled. The current contact proxies and final lock remain simplified game mechanics.

The flight planner now offers **Princess House / Scunthorpe — landing only** as a destination, separate from the Starbase/Kennedy launch-site selector. The scene adds a procedural three-block residential district, with the central block represented at approximately 56.4 m and 20 storeys (ground plus 19 upper storeys), plus a shorter residential Mechazilla configuration with a 47 m catch plane and town-centre-facing arm sweep. The landing profile moves the flip initiation gate to at least 220 m and uses an offset approach waypoint to keep the flip away from the building cluster. The surrounding blocks have static collision volumes.

The Princess House geometry is a low-poly, game-scale reconstruction from public building descriptions and general exterior references; it is not a surveyed BIM model, exact georeferenced replica, or representation of any individual flat or window. Its district coordinates, tower spacing, Mechazilla placement and town-centre direction are approximations for gameplay. The residential destination is not a launch site: the planner never offers it in the launch-site selector.

Automated verification passed after integration: Gameplay QA run 47673809406 passed 10/10 scenarios plus flight-model, autopilot and scene-smoke suites; Godot Prototype Validation run 47673809354 passed import/parse, regression, scene-smoke, automated ascent/landing/atmosphere and four-World persistence tests. Manual Android inspection remains required for all facility configurations, countdown abort/restart, launch release, both-pin contact, failed catches, carriage travel, collision clearances and Princess House approach trajectories. No claim is made that all operational subsystems are engineering-grade or that a successful catch is structurally realistic.


## Latest CI verification — 7 December 2026

The exact feature-branch commit `02f200807ab47ab13e0d4eb6682072f179188d20` passed both current workflows:

- Gameplay QA run [47719330584](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/47719330584): facility/interlock, ten gameplay scenarios, flight-model regression, autopilot regression and scene smoke all passed.
- Android ARM64 build run [47719330600](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/47719330600): all 18 steps passed, including Godot import, flight-model tests, main-scene/powered-vehicle smoke, ascent/landing/atmosphere tests, four-World persistence, APK export, signature/package verification and artifact upload.
- Artifact: `starship-flight-test-android-arm64-beta`, 38,087,916 bytes; GitHub artifact archive SHA-256 `03293683111f4c0445c833a910f48d8df239baece6f972b8b3908756ff84190b`; expiry 20 December 2026.

This is a successful CI build, not a device test. The Kotlin V1 shell and Godot flight-test APK remain separate applications. The `data/` catalogues remain unconsumed by the Godot runtime, and the full World object graph, separate Super Heavy simulation, and true actuator/load-based catch remain incomplete. Galaxy A15 installation, touch, visual, frame-rate and thermal checks remain outstanding.
