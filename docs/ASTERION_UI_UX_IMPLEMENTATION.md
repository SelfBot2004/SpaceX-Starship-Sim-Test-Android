# Asterion UI/UX Implementation — First Flight HUD Upgrade

**Branch:** `feature/asterion-ui-ux-overhaul`  
**Reference research:** [Asterion UI/UX executive summary](https://github.com/SelfBot2004/Rocket-launch-game-research-data/blob/main/ui/00-asterion-ui-ux-executive-summary.md)  
**Engine:** Godot 4.4.1  
**Scope:** Existing 3D Godot flight-test prototype only. This is not a claim that the full Android game is integrated or release-ready.

## Why this is the first upgrade

The previous flight HUD used a large telemetry card and a permanently visible, vertically scrolling controls panel. That layout competed with the 3D vehicle view and exposed test/developer actions at the same visual priority as the controls needed during flight.

The first implementation applies the research's essential/contextual/advanced information hierarchy to the existing prototype without changing flight physics or signal contracts.

## Implemented in this branch

- Replaced the large always-visible control stack with a compact bottom flight-control dock.
- Kept the 3D vehicle view as the dominant area of the screen.
- Added compact live telemetry for altitude, speed, vertical speed, fuel fraction, throttle and active engine count.
- Added a distinct flight-status line that identifies Manual, Stability Assist or the active Autopilot phase.
- Kept throttle and attitude controls immediately accessible.
- Kept Manual, Assist and Autopilot selection visible in the primary dock.
- Moved automated test flight, automated landing, atmosphere settings, individual engine controls, engine shutdown and test reset into a contextual Advanced Systems panel.
- Preserved the existing HUD signals so the current main scene and vehicle controller remain connected.
- Applied the established graphite/titanium/industrial-grey Asterion palette; removed the old orange HUD accent.
- Set primary flight controls and attitude sliders to a minimum 48 logical UI-unit touch-target height.
- Added a headless HUD regression test and included it in the Godot prototype validation workflow.

## Deliberately not changed

- No flight model, engine, aerodynamic or autopilot physics were changed.
- No mission, vehicle-construction or four-World persistence behaviour was changed.
- No new telemetry is fabricated. The HUD displays values already supplied by `FlightVehicle.telemetry()`.
- The full Hangar, Build, Mission, Map and Review screen architecture is not implemented by this first slice.
- No claim is made about visual validation on the physical Galaxy A15 until an APK is built and tested on-device.

## Acceptance checks

The new automated HUD test checks:

1. Required HUD elements are created.
2. Advanced controls are hidden until requested.
3. Throttle changes emit the existing signal.
4. Control-mode selection emits the existing mode signal.
5. Telemetry values update from the supplied simulation state.
6. Autopilot mode disables direct throttle and attitude sliders.
7. Engine button labels reflect the supplied engine states.
8. Flight status identifies the active autopilot phase.
9. The Advanced Systems panel opens and closes.
10. Atmosphere settings update their controls.
11. Primary throttle, attitude and mode controls meet the 48 logical UI-unit geometry baseline. Effective Android dp sizing still requires physical-device validation.

The existing flight-model, scene-smoke, autopilot and World-store tests remain required. The Android build and a physical-device usability/performance pass are still required before calling this upgrade complete.

## Next sensible work packages

1. Run the complete Godot validation suite and fix any regressions.
2. Build an Android debug APK and inspect the HUD on the Galaxy A15 in the intended landscape gameplay layout.
3. Add phase-specific telemetry selection only when the simulation exposes authoritative phase/state information.
4. Introduce shared screen/theme components before implementing Hangar, Build and Mission screens.
5. Add navigation and screen-transition tests before adding more screens.


## Full application navigation and screen foundation

The next implementation slice adds a reusable Asterion theme and a live application shell around the existing 3D prototype.

### Implemented

- Added `godot/scripts/asterion_theme.gd` as a shared source for graphite, titanium, industrial-grey, semantic status colours, panel surfaces and button states.
- Added `godot/scripts/asterion_navigation.gd` with the Hangar, Build, Mission, Map and Review destinations plus a focused Flight hand-off.
- Connected the shell to the live vehicle and flight HUD in `main.gd`; entering Flight hides the application shell, while a persistent return control restores navigation.
- Hangar displays the current vehicle identity and its available prototype capabilities.
- Build reads the actual vehicle configuration and performs basic structural validation; it does not pretend that a component-placement editor exists.
- Mission exposes the currently supported vertical test objective and distinguishes automated test flight from manual flight.
- Map reports live local test-range state. Orbital maps, target orbits and trajectory planning are explicitly marked unavailable.
- Review records the latest available vehicle telemetry and mission state when a flight is left or the prototype autopilot detects touchdown.
- Added automated navigation regression coverage and included it in the Godot CI workflow.

- Added a primary Pause/Resume control to the flight dock; the simulation time scale is stopped and restored explicitly, and leaving Flight always restores normal time.
- Map-to-Flight return now resumes the existing vehicle state instead of restarting the flight session.

### Current prototype boundaries

The screen architecture is now present and connected, but several underlying game systems do not yet exist. There is one selectable test vehicle, not a complete vehicle catalogue or saved-craft browser. Build is a configuration inspector and validator, not a modular construction editor. Mission setup is limited to the vertical test profile and manual flight. Map is a local state view, not an orbital/world map. Review stores a concise latest-flight snapshot, not a replay, event timeline or engineering reconstruction.

These are deliberate truthful states rather than decorative controls that imply unsupported behaviour. The full research specification remains the target for subsequent gameplay-system implementation.

### Validation and device gate

The navigation test checks initial Hangar state, all five destinations, configuration validation, automated-flight hand-off, flight return, map content and Review state. CI must pass the existing physics, scene, autopilot, World-store and HUD tests alongside this new test.

This code has not yet been visually or tactually validated on the physical Galaxy A15. The prototype viewport is currently landscape (1280×720); the research summary also calls for portrait-oriented Android evaluation. Orientation and responsive layout must be resolved with an on-device usability pass before release rather than assuming that desktop logical units equal Android dp.


## Flight Planner and predictable configuration foundation

- Added a Flight Planner route between mission setup and launch.
- Added menu-based Build settings for three/six engines and 50/75/100% propellant. No drag-and-drop construction UI is used.
- Added selectable target altitude, local test-pad launch site and local vertical test destination. Only supported options are exposed.
- Added flight sequence, stage count, launch mass, thrust-to-weight and ideal delta-v estimate, plus launch readiness checks.
- Planned autopilot launches use the selected altitude; manual launches pass through the same readiness gate.
- Set the project physics tick to 60 Hz and bounded catch-up steps. This improves repeatability for identical inputs on the same engine/platform; it does not promise bit-identical rigid-body results across devices.
- Default wind remains zero; environmental variation is explicit, not hidden random noise.
- Added calculation and readiness regression coverage to CI.

### Current limits
The trajectory is a commanded vertical test profile, not an orbital or physics-propagated prediction. Delta-v is an idealised estimate using gameplay placeholder data. The current rocket is one integrated stage; orbital destinations, staging, payload delivery, launch complexes and tower assignments remain future systems.
