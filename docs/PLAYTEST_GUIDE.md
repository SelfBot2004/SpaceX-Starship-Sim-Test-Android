# Playtest Guide — Starship Flight Sandbox

## Current build scope

This branch contains an interactive 2D flight sandbox prototype. It is not a 3D Starship recreation and its flight/aerodynamic model is not yet validated against flight data. The orbital frame uses a curved-Earth local tangent/radial approximation. Mechazilla contact and a physical booster catch are not implemented.

## Starting a flight

1. Launch the app and confirm the vehicle is on the pad.
2. Use **FLIGHT PLAN** for the automated full mission, or **IGNITE** followed by manual throttle and pitch.
3. The default plan commands vertical ascent, gravity turn, upper-stage pre-ignition, stage separation, concurrent booster-return guidance, orbital insertion, ship deorbit/entry, landing and engine cutoff.
4. Use **TIME 1X** to cycle through 1x, 2x, 5x and 10x simulation speed.

## Manual controls

- **Throttle:** 0–100% engine command.
- **Pitch:** attitude target relative to local vertical; positive pitches downrange.
- **Gimbal:** stage thrust-vector command, limited by the stage's configured gimbal range.
- Moving throttle or pitch during automated guidance engages manual override.
- **ENGINE OUT** injects a failure into the next healthy engine on the active stage.

## Staging and recovery

- **HOT STAGE** pre-ignites the upper-stage engines.
- **SEPARATE** detaches the active booster and hands control to the upper stage.
- **BOOSTER RETURN** engages the prototype booster boostback/entry/terminal controller. The catch envelope is a guidance condition only, not physical tower contact.
- **SHIP ENTRY** engages the ship's retrograde deorbit burn, entry attitude sequence, flip and powered landing controller.

## Flight plans and persistence

- Edit a plan step number and target altitude, then choose **APPLY STEP**.
- **SAVE PLAN / LOAD PLAN** use user://flight_plan.json.
- **SAVE FLIGHT / LOAD FLIGHT** save and restore vehicle, stage stack, detached booster, guidance state and recent telemetry using user://flight_snapshot.json.

## Known limitations

- 2D local tangent/radial dynamics; not a full 6-DOF inertial solver.
- Aerodynamic, lift, thermal and structural models are simplified.
- Engine cluster thrust derating is modelled, but individual engine locations, ignition transients and asymmetric engine-out torque are not.
- Booster recovery does not include validated grid-fin aerodynamics, engine relight transients or physical catch contact.
- The visualisation is a schematic 2D view, not the final Starbase/vehicle art.
- Automated mission acceptance, Android APK export and physical-device tests must pass before this can be called a stable playable release.
