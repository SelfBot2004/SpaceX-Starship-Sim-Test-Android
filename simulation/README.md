# Simulation domain

The simulation domain is implemented in GDScript and kept separate from Godot presentation nodes. Keep units in SI, use a fixed simulation timestep, version the physics model and make scenario runs reproducible. The current branch contains a 2D flight body, staged vehicle model, fixed-step simulator, autopilot, flight plans, environment sampling, telemetry recording, orbital/entry/landing guidance and independent booster recovery. These are prototype systems: automated CI and physical-device evidence are still required before calling the overall game validated or release-ready.

