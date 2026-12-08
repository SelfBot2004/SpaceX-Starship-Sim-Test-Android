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
