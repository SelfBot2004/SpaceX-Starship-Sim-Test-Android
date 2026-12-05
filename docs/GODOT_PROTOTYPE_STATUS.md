# Godot Prototype — Implementation Status

**Date:** 5 December 2026  
**Engine:** Godot 4.4.1 (pinned for reproducible headless CI)  
**Status:** Initial source prototype; Android integration and device verification pending.

## What exists

The Godot project lives under `godot/` and is intentionally separate from the current native Android title-screen app.

- `project.godot`: project configuration; Compatibility renderer is a provisional test setting, not a final renderer decision.
- `scenes/main.tscn` and `scripts/main.gd`: procedural sky, lighting, ground collision, pad, camera and HUD composition.
- `scenes/flight_vehicle.tscn` and `scripts/flight_vehicle.gd`: rigid-body test vehicle, placeholder geometry, engine nozzles and throttle-driven plume meshes.
- `config/prototype_ship.json`: explicit gameplay-tuned parameters and placeholder engine positions.
- `scripts/flight_model.gd`: isolated atmosphere, drag, thrust, vertical acceleration and attitude-hold calculations.
- `scripts/flight_hud.gd`: touchscreen throttle/attitude sliders, Manual/Assist/Autopilot selector, telemetry and master engine shutdown confirmation.
- `tests/test_flight_model.gd`: initial headless regression tests.
- `.github/workflows/godot-prototype.yml`: pinned Godot binary import/parse and test workflow.

## Current physics scope

The prototype currently uses Godot's rigid-body physics for gravity and integration. It adds an exponential atmospheric-density approximation, quadratic drag, summed fixed-per-engine thrust and simple torque-based attitude commands. Assist mode maps slider inputs to angular-rate targets; Autopilot demonstrates vertical attitude hold.

It is not yet a validated six-degree-of-freedom Starship model. It has no propellant depletion, variable mass/inertia, tank/feed model, engine ignition transients, detailed aerodynamic moments, gimbal actuator model, flap aerodynamics, thermal model, structural damage or orbital mechanics. The current thrust and mass values are gameplay tuning placeholders, not real Starship specifications.

## Important APK distinction

The Android beta APK remains the native Kotlin title-screen/diagnostics shell. This Godot project is not yet packaged into the Android application. The Godot CI workflow validates source parsing and the initial calculation tests; it does not export an Android APK or prove performance on the Galaxy A15 5G.

## Next gates

1. Verify the headless Godot workflow and repair any script/parser errors.
2. Extend tests around control saturation, engine-out behaviour and deterministic physics steps.
3. Implement mass flow and changing mass properties.
4. Move engine layouts and vehicle definitions onto the existing content-data contract.
5. Integrate the Godot Android runtime/export into the existing application.
6. Profile a real Galaxy A15 5G installation before selecting the final renderer and visual quality tiers.
