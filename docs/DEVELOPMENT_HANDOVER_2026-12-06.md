# Starship Simulator development handover — 2026-12-06

Repository: `SelfBot2004/SpaceX-Starship-Sim-Test-Android`

Working branch: `feature/cinematic-camera-gameplay-qa-demo`

Existing pull request: #7 (open, draft). This work is intentionally unmerged.

## Implemented in this session

- Added `godot/scripts/launch_facility_registry.gd` with nine selectable profiles:
  - Original Starbase pad
  - Four additional OLM-equipped Starbase complexes
  - One legacy no-OLM launch/test stand
  - Two no-OLM catch-only towers
  - Kennedy Space Center / LC-39
- Added all nine profiles to the flight-plan launch-facility selector.
- Selecting a facility moves the launch origin, recreates the shared Mechazilla operations controller with that profile's dimensions and capability flags, and persists the facility ID in the selected World.
- When a Starbase prototype is active, its repeated static tower meshes are hidden and its coarse collision envelope is disabled to avoid duplicate geometry/collision. The active controller now has four physical tower-leg collision bodies.
- Scaled controller lattice bracing and service decks to each facility's tower height.
- Catch-only facilities reject servicing, countdown, flight-plan launch and direct launch. Legacy test stand remains launch-only.
- Added a hard 95% propellant interlock before countdown. Existing fuel servicing rate is 8,000 kg/s.
- Added live fuel telemetry for reserve margin, reserve-floor status and estimated time-to-empty at current thrust. The HUD warns when the reserve floor is breached.
- Added a dedicated Starship simulator SVG application icon and configured it in `project.godot`, resolving the Android export's missing-project-icon warning.
- Expanded flight-model regression coverage for atmosphere density/pressure/temperature through 80 km, custom density and scale-height inputs, pressure consistency, and convective-heating sensitivity to speed, density and nose radius.
- Kept Princess House separate from launch facilities and landing-only. Its Mechazilla arms use a -90 degree sweep yaw toward the simulator's +X town-centre-facing side. Princess House and both neighbouring tower blocks retain collision bodies.
- Fixed stale HUD updates to removed attitude sliders, off-tree 3D orientation calls, duplicate static tower visibility handling and countdown warning string formatting.

## Automated validation

Latest confirmed gameplay QA run on the Princess House implementation passed:
- Facility registry and interlock test
- Ten gameplay scenarios: 10 passed, 0 failed
- Flight-model regression suite
- Autopilot regression suite
- Main-scene smoke test

Earlier scene-smoke coverage also passed for all nine facility selections, facility dimensions and origins, active static-prototype collision handoff, and per-World persistence of a secondary OLM selection. Recovery-only launch rejection and Princess House arm orientation/building collision checks are included in the latest smoke test.

The latest Android ARM64 export completed successfully and the APK signature verified with APK Signature Scheme v2 and v3. The latest ten-scenario gameplay QA run passed 10/10, with the facility/interlock, flight-model, autopilot and scene-smoke suites also passing. A non-fatal `texture_2d_get` null-texture warning still appears during headless GLB import and should be investigated separately; the missing-project-icon warning has been fixed.

## Known limitations — do not overstate completion

- The nine facilities share one configurable procedural Mechazilla controller. They are not nine independently engineered/mechanised systems.
- Detailed actuator geometry, facility-specific arm rigs, fine collision beyond the four tower legs, deluge systems, hold-down/release hardware, load transfer and pad-specific full-flight trajectory validation remain outstanding.
- The full uninterrupted 6 km flight/landing/catch sequence still needs dedicated validation at each relevant facility.
- Fuel reserve telemetry and the 95% countdown gate are implemented, but the requested 2–3% terminal propellant target has not been calibrated or proven. Current guidance still uses the conservative 18% target and 15% floor; do not lower these without flight-model regression and full landing tests.
- Galaxy A15 physical-device performance and controls testing remains outstanding.

## Next development priorities

1. Confirm the latest Android ARM64 export and inspect the APK artifact/signature.
2. Run complete ascent, belly-flop, flip, relight, hover and catch trajectories at each OLM profile and Princess House.
3. Add pad-specific collision and mechanical detail without compromising mobile performance.
4. Calibrate a fuel-efficient landing profile toward 2–3% terminal propellant while preserving recovery reserves.
5. Test the exported build on a physical Galaxy A15.
6. Keep PR #7 draft and unmerged until explicitly instructed otherwise.


## Latest verified branch state — 7 December 2026

- Audited branch HEAD before this documentation update: `02f200807ab47ab13e0d4eb6682072f179188d20`.
- PR #7 remains open, draft and unmerged, targeting `phase/01-scale-and-asset-foundation`. The working branch is intentionally kept separate.
- Gameplay QA run [47719330584](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/47719330584) completed successfully on that exact HEAD. Its complete job passed facility/interlock tests, all ten gameplay scenarios, flight-model regression, autopilot regression and scene smoke tests.
- Android ARM64 build run [47719330600](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/47719330600) completed successfully on the same HEAD. All 18 build steps passed, including Godot import, flight-model tests, main-scene/powered-vehicle smoke, ascent/landing/atmosphere tests, four-World persistence, APK export, signature/package verification and artifact publication.
- Published artifact: `starship-flight-test-android-arm64-beta`, 38,087,916 bytes, artifact SHA-256 `03293683111f4c0445c833a910f48d8df239baece6f972b8b3908756ff84190b`. It was created 6 December 2026 and expires 20 December 2026. This digest is for the GitHub Actions artifact archive, not the APK file itself.
- The build proves a successful CI export and signature check; it does not prove installation, touch usability, sustained frame rate, thermal behaviour or visual quality on a physical Galaxy A15.
- The content package remains registered and validated by `tools/validate_game_data.py`, but the Godot runtime does not yet load the repository's `data/` catalogues. The Kotlin title-screen app and Godot flight-test APK remain separate applications. These are integration gaps, not completed features.
- No merge, release signing change, package-ID change or device-side test is implied by these results.
