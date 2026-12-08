# Starship Atmospheric Return, Landing Flip and Mechazilla Catch

**Status:** Implementation specification — 8 December 2026  
**Architecture:** 2D simulation with layered 2.5D vehicle, flap, plume and tower presentation  
**Scope:** Starship ship-stage return and tower capture. Super Heavy booster recovery is a separate controller and mission entity.

## 1. Required flight sequence

The Starship return controller must execute a complete, event-driven sequence. It must not use one altitude threshold to trigger the entire landing:

1. **Return preparation / deorbit:** confirm return target, trajectory corridor, propellant reserves, engine availability and selected recovery facility.
2. **Entry orientation:** reorient to a belly-first attitude before meaningful atmospheric loads build. Guidance uses air-relative velocity, attitude, dynamic pressure and the predicted landing footprint.
3. **Atmospheric belly-flop:** maintain a controlled broadside descent. The four aerodynamic flaps are independently commanded (forward-left, forward-right, aft-left, aft-right). Their combined effect controls pitch and lift/drag; they must not be treated as decorative fins.
4. **Landing-site targeting:** continuously predict downrange error and time-to-go. Adjust the flap schedule and attitude to arrive inside the recovery corridor while respecting angle-of-attack, dynamic-pressure, heating and structural limits.
5. **Catch / landing commit checks:** verify tower availability, chopstick state, wind limits, vehicle health, propellant reserve, engine start capability, approach corridor and capture geometry. If any hard constraint fails, do not pretend a catch is safe; execute the configured divert or abort outcome.
6. **Engine relight:** perform the planned engine start sequence with ignition confirmation, thrust build-up and engine-out handling. The landing flip must not begin solely because a timer elapsed.
7. **Landing flip:** rotate smoothly from belly-flop to vertical using a bounded attitude trajectory. Use engine thrust and control authority to manage angular rate; avoid an instantaneous sprite rotation or teleport.
8. **Powered landing burn:** close the vertical and lateral velocity errors using the available engine set. The engine sequence is data-driven and may reduce the number of engines as required by the selected vehicle configuration.
9. **Tower alignment:** align the vehicle's catch hardpoints with the chopstick capture envelope. Control lateral drift, vertical rate, attitude and angular rate independently.
10. **Capture confirmation:** the tower may close/engage only when all capture interlocks are satisfied. A successful landing burn is not automatically a successful catch.
11. **Post-catch safing:** confirm mechanical support, engine shutdown, stable vehicle state and tower hold before marking the mission complete.

## 2. Guidance architecture

Create a dedicated StarshipReturnAutopilot, separate from the generic vertical test controller. It consumes authoritative simulation state, vehicle configuration, atmosphere, target-site state and tower/catch state. It emits bounded guidance commands and a named mission phase.

Required state inputs:
- Position, velocity, acceleration, attitude, angular rate and air-relative velocity.
- Atmospheric density, pressure, temperature, Mach estimate and dynamic pressure.
- Vehicle mass, centre-of-mass estimate, inertia proxy, propellant/header reserve and engine availability.
- Four independent flap positions and rate/deflection limits.
- Landing-site coordinates, recovery corridor and tower capture geometry.
- Engine start status, thrust availability and ignition delay.
- Tower/chopstick operational state and clearance.

Required controller outputs:
- Four flap target deflections and rate-limited actuator commands.
- Attitude target, angular-rate target and bounded attitude-control command.
- Engine start/stop requests, engine selection and throttle command.
- Target trajectory corridor, predicted landing point and time-to-go.
- Phase, readiness/interlock status, warnings, abort/divert recommendation and reason codes.

Guidance must be prediction-based and continuously receding-horizon: recompute the landing footprint and control targets from the live state at fixed simulation steps. Do not hard-code a single real-flight timeline as the controller. Flight 15 timings are reference material, not universal trigger values.

## 3. Four-flap control and animation

The four flaps are distinct surfaces with separate command, actual position, actuator rate, travel limit and health state. Pair symmetry is not assumed; differential commands must be possible. A side-on 2D physics model may use a documented resultant aerodynamic force and pitching moment, while 2.5D rendering displays all four surfaces on separate near/far layers.

Animation requirements:
- Smoothly interpolate actual flap position from actuator state; do not snap to target.
- Show slight but readable near/far parallax and correct hinge rotation.
- Respect actuator lag and rate limits; the rendered surface follows actual position, not requested position.
- Provide independent damage/jam state later, so one flap can fail without silently moving its counterpart.
- Keep all animation out of the authoritative force integration except through the actual flap state passed to the aerodynamic model.

The current demo now has four independently addressable flap visuals with rate-smoothed motion. It is presentation-only at this milestone; aerodynamic force and autopilot control are not yet connected.

## 4. Aerodynamic and propulsion model requirements

The current generic exponential atmosphere and simplified lift approximation are insufficient for a credible orbital-return simulation. Before the Starship return controller is treated as flight-capable, add:
- Versioned, sourced or explicitly estimated aerodynamic coefficient tables over Mach and angle of attack.
- Dynamic-pressure and atmospheric heating proxies with documented validity limits.
- Separate forward/aft flap effectiveness and a bounded aerodynamic pitching-moment model.
- Mass, centre-of-mass and inertia changes as propellant is consumed.
- Engine ignition delay, start failure, thrust ramp, throttle limits, engine selection and gimbal authority.
- Reserve-propellant logic and a landing-burn feasibility check.
- Wind and atmosphere variation as reproducible, seeded test conditions.

Do not claim CFD fidelity or real Starship flight accuracy. The game model is a documented approximation calibrated against public flight data and tested for stable behaviour.

## 5. Tower capture model

The tower is a simulation entity, not just background art. It owns:
- Tower identity and assigned landing vehicle.
- Chopstick position, opening, closing, travel limits and operational state.
- Catch-hardpoint coordinates relative to the vehicle.
- Capture tolerance for position, velocity, attitude and angular rate.
- Clearance checks against tower structure and nearby equipment.
- Catch permission/interlock state and post-capture support state.

The catch is accepted only when the vehicle is inside the geometric envelope, moving within configured limits, correctly oriented, the chopsticks are ready, and the tower has granted capture permission. Missed alignment, excessive drift, unavailable arms or unsafe vehicle state must produce a failed-catch/divert outcome rather than automatic snapping.

## 6. Visual presentation

- Four articulated flap surfaces, each driven by its own actual actuator state.
- Smooth landing-flip rotation with the pivot/centre-of-mass presentation chosen to avoid a visibly artificial orbit around the sprite origin.
- Engine plume with layered core and outer glow, bounded deterministic flicker, throttle-dependent length/width and clean cutoff. Flicker is visual only and must never perturb thrust.
- Heat glow, plasma, cloud wake, condensation, steam and dust are separate bounded presentation effects; do not use expensive particle counts on the Galaxy A15.
- Catch arms animate toward the hardpoints only after capture permission. Show contact/hold confirmation separately from the engine flame cutoff.

## 7. Verification gates

- Phase-transition tests for nominal return, late engine start, engine-out, low propellant, flap jam, excessive dynamic pressure, crosswind and missed landing corridor.
- Closed-loop Monte Carlo batches across seeded atmosphere, mass, engine and actuator variations.
- Assert no landing flip before confirmed engine thrust, no catch without all interlocks, no automatic catch after a missed corridor, and no teleporting position correction.
- Check flap actuator rate limits, smooth convergence and independent failure behaviour.
- Verify plume flicker does not change thrust, fuel consumption or deterministic simulation state.
- Verify camera movement, sprite animation and visual axial roll do not alter flight physics.
- Run the same mission with multiple render frame rates and compare authoritative state.
- Keep the Starship return/catch tests separate from the generic vertical test autopilot tests.

## 8. Public reference basis

- SpaceX, [Starship Flight 15](https://www.spacex.com/launches/starship-flight-15): latest published flight reference for a ship return, landing flip, landing burn and tower catch.
- SpaceX, [Starship Flight 13](https://www.spacex.com/launches/starship-flight-13): four-flap aerodynamic guidance, engine relight, landing flip and landing burn.
- SpaceX, [Starship Flight 5](https://www.spacex.com/launches/starship-flight-5/): first successful Super Heavy booster catch; tower capture criteria are distinct from the ship's water landing in that test.
- SpaceX, [Starship Mars 2025 update](https://www.spacex.com/updates/starship-mars-2025): description of independent forward and aft flap actuation and belly-first descent.

Public flight timelines are observations, not complete control laws. Internal SpaceX guidance gains, actuator maps, aerodynamic tables and capture tolerances are not publicly established by these references and must not be invented as fact.
