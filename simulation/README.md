# Simulation domain

The simulation domain is implemented in GDScript and kept separate from Godot presentation nodes. Keep units in SI, use a fixed simulation timestep, version the physics model and make scenario runs reproducible. The current branch contains a 2D flight body, staged vehicle model, fixed-step simulator, autopilot, flight plans, environment sampling, telemetry recording, orbital/entry/landing guidance and independent booster recovery. These are prototype systems: automated CI and physical-device evidence are still required before calling the overall game validated or release-ready.

## Current execution test

Run headless checks with:
`godot --headless --path . --script res://qa/test_flight_execution.gd`

This validates lift-off, propellant depletion, telemetry capture, autopilot engagement/manual override and flight-plan editing/JSON round-trip. It does not validate real Starship performance.

## Vehicle stack and staging foundation

- `vehicle_stage.gd`: independent stage configuration, engine state, propellant and mass.
- `vehicle_stack.gd`: ordered booster/ship stack, active-stage tracking, pre-ignition and explicit hot-stage separation events.
- `qa/test_vehicle_staging.gd`: mass accounting, engine ignition, hot-staging and configuration round-trip checks.

The initial stage masses/thrust values are game-prototype placeholders, not validated current Starship specifications. The model is data-driven so evidence-tagged variant profiles can replace them without changing the stack logic.

## Orbital mechanics foundation

- `orbit_model.gd`: planar two-body specific energy, angular momentum, eccentricity, semi-major axis, apoapsis/periapsis altitude, circular velocity and vis-viva speed.
- `qa/test_orbit_model.gd`: circular low-Earth-orbit, prograde apoapsis increase and invalid-input checks.

This is an analytical orbit utility layer, not a full high-fidelity orbital propagator. It assumes a spherical Earth and two-body gravity; the integrated flight state uses a simplified curved-Earth local tangent/radial approximation.

## Active stage and recovery foundations

- The simulator derives vehicle mass and engine thrust from the attached stage stack.
- Engine propellant feed is limited to the active stage tank, so the booster cannot consume the ship's propellant.
- Stage separation creates a detached booster flight body with its own mass, propellant, position and velocity; the ship continues as the active body.
- The detached booster has prototype boostback/entry/landing guidance. A dual-tower catch registry checks the selected tower's alignment, catch height, relative speed, attitude and availability; this is a simplified envelope check, not full contact or structural-load simulation.
- A prototype vertical powered-descent controller with bounded throttle and touchdown cutoff is integrated as the `LANDING_BURN` flight-plan action.
- Stage masses and thrust values remain placeholder game parameters pending research-backed vehicle profiles.

## Orbital insertion guidance

- A planar local-tangent insertion controller targets circular velocity at a selected altitude.
- Flight plans can use the `ORBITAL_INSERTION` action; it remains active until altitude, vertical speed and horizontal circular-speed tolerances are met.
- This is not a complete inertial orbital propagator. The analytical two-body utilities and integrated local-plane state are approximations.

## Booster recovery guidance

- A phased prototype controller covers boostback, entry, landing and terminal approach.
- The detached booster receives independent recovery guidance through the simulator.
- Telemetry records recovery phase and whether the tower catch envelope is met.
- Flight plans support the `BOOSTER_RECOVERY` action and can wait for the catch envelope before advancing.
- Both Pad 1/Tower 1 and Pad 2/Tower 2 can be selected for either Ship or Super Heavy. Grid-fin aerodynamics, engine relight constraints, full 6-DOF dynamics, moving carriage kinematics, physical contact proxies and structural-load limits remain open.

## Entry and aerodynamic response

- Flight state calculates angle of attack from body attitude and relative flight-path direction, applies a bounded lift coefficient and lift force alongside drag, and reports AoA/Cl in telemetry.
- An entry sequencer covers entry, belly-flop, flip, landing-burn and touchdown phases and can run as an `ENTRY_SEQUENCE` flight-plan action.
- Attitude slew rate is increased during the flip and reset after guidance ends. This remains a simplified 2D aerodynamic/control model; flap-specific force tables, heating, structural loads, 6-DOF attitude dynamics and a validated entry corridor remain open.

## Dual tower catch registry

- `catch_tower_registry.gd` defines two independently available installations: `tower_1_pad_1` and `tower_2_pad_2`.
- Both towers advertise Ship and Super Heavy catch capability; selection is per vehicle stage.
- Catch checks validate horizontal alignment, catch height, relative speed and attitude.
- `FlightSimulator` exposes `set_ship_catch_tower`, `set_booster_catch_tower`, `attempt_ship_tower_catch` and `attempt_booster_tower_catch`.
- A successful booster catch freezes the detached booster and records `SUPER_HEAVY_TOWER_CAUGHT`; a successful ship catch records `SHIP_TOWER_CAUGHT`.
- Run `godot --headless --path . --script res://qa/test_catch_tower_registry.gd` for both-tower/both-stage envelope tests.

## Mobile integration and known limits

The mobile console uses the simulator's existing command/state interface; it does not own the simulation model. The UI regression suite covers core control hand-offs, but the game has not yet passed a completed CI run or physical Galaxy A15 acceptance. Entry/deorbit/landing and booster-return controllers remain simplified prototypes, not operational flight software or physically validated vehicle models.
