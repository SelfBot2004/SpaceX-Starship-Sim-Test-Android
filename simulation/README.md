# Simulation domain

The new simulation implementation belongs here, separate from Godot presentation nodes. Keep units in SI, use a fixed simulation timestep, version the physics model and make scenario runs reproducible. No flight simulation is implemented in this initial scaffold.


## Current execution test
Run headless checks with:
`godot --headless --path . --script res://qa/test_flight_execution.gd`

This validates lift-off, propellant depletion, telemetry capture, autopilot engagement/manual override and flight-plan editing/JSON round-trip. It does not yet validate a complete mission or real Starship performance.
