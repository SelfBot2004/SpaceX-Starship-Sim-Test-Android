# Simulation domain

The new simulation implementation belongs here, separate from Godot presentation nodes. Keep units in SI, use a fixed simulation timestep, version the physics model and make scenario runs reproducible. No flight simulation is implemented in this initial scaffold.


## Current execution test
Run headless checks with:
`godot --headless --path . --script res://qa/test_flight_execution.gd`

This validates lift-off, propellant depletion, telemetry capture, autopilot engagement/manual override and flight-plan editing/JSON round-trip. It does not yet validate a complete mission or real Starship performance.


## Vehicle stack and staging foundation
- `vehicle_stage.gd`: independent stage configuration, engine state, propellant and mass.
- `vehicle_stack.gd`: ordered booster/ship stack, active-stage tracking, pre-ignition and explicit hot-stage separation events.
- `qa/test_vehicle_staging.gd`: mass accounting, engine ignition, hot-staging and configuration round-trip checks.

The initial stage masses/thrust values are game-prototype placeholders, not validated current Starship specifications. The model is data-driven so evidence-tagged variant profiles can replace them without changing the stack logic.
