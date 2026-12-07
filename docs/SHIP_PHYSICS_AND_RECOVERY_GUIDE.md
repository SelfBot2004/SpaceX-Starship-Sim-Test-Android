# Ship Flight Physics and Recovery Implementation Guide

**Baseline status:** simplified Ship prototype exists; the current catch is coordinate-envelope based, not physics-contact based. Read with `STARSHIP_VEHICLE_DEVELOPMENT_AND_VARIANT_ANALYSIS.md`, `STARSHIP_FLIGHT_HISTORY_AND_FAILURE_ANALYSIS.md`, `STARSHIP_FLIGHT_TELEMETRY_DATABASE.md` and `INTEGRATED_SYSTEMS_ENGINEERING_DEEP_DIVE.md`.

## 1. Objective

Turn the current single-Ship flight prototype into a deterministic, testable, physically coherent game simulation. The target is believable and explainable behaviour, not a claim to reproduce proprietary flight software or confidential engineering data.

Keep the current 52.1 m × 9 m V3-inspired test envelope as the prototype baseline until the vehicle catalogue and evidence review establish the next supported configurations. Preserve the existing playable test path while refactoring.

## 2. Component architecture

Separate the simulation into components with explicit inputs/outputs:
- **VehicleBody:** rigid-body integration, collision geometry, mass, centre of mass and inertia.
- **MassProperties:** dry mass, propellant mass by tank, consumables, payload, CoM and inertia tensor.
- **PropulsionSystem:** engine roster, ignition, shutdown, throttle response, thrust vectoring, failures and fuel flow.
- **AtmosphereModel:** density, pressure, temperature, wind and reference-frame velocity.
- **AerodynamicsModel:** axial/broadside drag, lift, flap forces, moments and coefficient tables.
- **ThermalModel:** heating proxy, skin temperature, tile condition, heat soak and cooling.
- **ControlSystem:** pilot inputs, RCS, flap actuation, engine gimbal and control authority.
- **GuidanceSystem:** phase state machine, target selection, trajectory prediction and abort logic.
- **RecoverySystem:** approach corridor, contact detection, landing/catch outcomes and load limits.
- **TelemetryRecorder:** timestamped state, events, diagnostics and test output.

Keep physics code independent of UI widgets. UI sends commands and displays telemetry; it must not become the source of physical truth.

## 3. SI units and state

Use metres, seconds, kilograms, newtons, pascals, kelvin or Celsius with explicit conversions, radians internally and degrees only for UI. Document the chosen Earth reference frame and sign convention. One local physical-scene unit equals one metre.

Each vehicle state must expose at least:
- position and orientation;
- linear and angular velocity;
- mass, propellant by tank and centre of mass;
- inertia tensor or a documented approximation;
- engine state, throttle, thrust and gimbal;
- control-surface positions and rates;
- dynamic pressure, density, air-relative velocity and Mach estimate;
- thermal state and component condition;
- flight phase, guidance mode, target and abort status.

Avoid hidden constants in scripts. Put tunable values in typed configuration resources/catalogues and include provenance/confidence fields.

## 4. Mass, tanks and propulsion

Start with a simple variable-mass model that conserves bookkeeping: propellant decreases from explicit tanks according to engine mass flow; vehicle mass and CoM update every physics step or at a stable controlled interval. Add tank-specific propellant distribution before a full fluid slosh model. A first slosh approximation may use bounded pendulum/lag states, but label it as an approximation and test its effect on CoM and attitude.

Engine configuration must include:
- engine family and variant;
- vacuum/sea-level thrust curves or fixed thrust with an explicit approximation label;
- specific impulse / mass-flow relation;
- throttle range and response lag;
- gimbal range/rate;
- ignition/restart limits where known;
- health, temperature and failure modes.

Do not assume all engines are interchangeable. The existing six visible Raptor assemblies and current 2.25 MN / 330 s test values are prototype values, not universal truths for every variant. Preserve source and date for every value.

Test engine start, shutdown, throttle slew, asymmetric thrust, engine-out, failed ignition, propellant starvation and mass-flow accounting.

## 5. Flight dynamics

Build up in controlled stages:
1. Gravity and rigid-body free flight.
2. Propulsion and variable mass.
3. Air-relative drag with density profile and wind.
4. Attitude control and gimbal moments.
5. Flap forces applied at actual hinge offsets.
6. Heating/damage response.
7. Guidance and complete mission profiles.

Aerodynamic forces must act at documented application points so they create the correct moments. Avoid using visual orientation alone to infer lift. Use coefficient tables by Mach/angle-of-attack regime where data exists; otherwise use clearly labelled simplified coefficients and sensitivity ranges. Never call the model CFD.

The current exponential atmosphere, broadside-vs-axial projected area, flap force proxy and simple body lift are acceptable prototype scaffolding only. Add bounds and tests so a wind or density change cannot inject energy or produce non-finite forces.

## 6. Guidance and 6 km test flight

Retain separate Manual and Autopilot modes. Pilot attitude inputs may be additive to autopilot if clearly indicated. Throttle override must latch and return explicitly to automatic authority. Handoffs must preserve state and never reset the vehicle.

For the 6 km suborbital test, implement and log:
- pad/launch checks and countdown;
- ignition and liftoff;
- ascent guidance and max-Q monitoring;
- engine cutoff and any engine-out experiment only when safe gates are satisfied;
- attitude transition and bellyflop;
- target acquisition and descent;
- flip initiation and completion;
- landing burn ignition and throttling;
- landing/catch decision;
- post-flight reserve and damage assessment.

Use a landing predictor that simulates or estimates time-to-contact, required impulse, engine availability, mass and uncertainty. The current 18% target and 15% reserve floor are prototype configuration values; do not silently change them or claim a validated 2–3% final reserve. A low-reserve landing must be an explicit risk result, not a hidden success.

## 7. Thermal protection and damage

Start with a transparent heat-load proxy based on atmospheric density, speed, angle of attack and exposed area. Track temperatures and accumulated heat by component/zone. Add tile condition, missing tile, impact damage and structural health only after the thermal model has deterministic tests.

A component can fail due to explicit threshold logic, not random arbitrary damage. Use seeded randomness only for uncertain scenario variation and record the seed. Keep failures inspectable and attributable to a cause.

## 8. Physics-contact Mechazilla catch

This is a priority correction. Existing code calculates pin/pad coordinate envelopes and then snaps the Ship to a fixed pose, zeroes velocity and freezes it. Remove that success path.

Implement:
1. Physical collision bodies for both Ship catch pins and both chopstick contact pads.
2. Moving carriage and arm rigid bodies or constrained bodies with actuator targets, speed, acceleration, travel and hard stops.
3. Contact manifold detection from the physics engine, including which pin touched which pad and contact normal/point.
4. Relative translational and angular velocity at contact.
5. Valid approach corridor, attitude, lateral/vertical alignment and timing windows.
6. Load/impulse measurement and structural limits for pins, arms, carriage, tower and vehicle.
7. Compliant capture constraints that transfer the Ship's momentum into the tower without deleting it.
8. A secure state only after the vehicle is physically supported and settled within tolerances.

Failure outcomes: miss, one-pin contact, pin strike, bounce, arm collision, excessive lateral velocity, excessive angular velocity, overload, actuator fault, abort and divert to a landing target. A failed catch should not magically recover.

Use a staged approach: first deterministic contact tests at low speed; then compliant capture; then actuator dynamics; then variable mass/wind/approach tests. Measure energy and momentum changes. Document where damping/constraints add energy dissipation.

## 9. Verification

Automated tests:
- mass/propellant conservation;
- thrust and mass-flow;
- CoM/inertia update;
- atmosphere and drag monotonicity;
- flap moment direction;
- control authority and saturation;
- max-Q and heating trend sanity;
- complete nominal 6 km flight;
- engine-out and wind/density perturbations;
- fuel reserve prediction error;
- true catch requires both valid physical contacts;
- catch overload/miss/one-pin/arm collision failures;
- save/load mid-flight and after recovery.

A test that manually sets the phase variable is a state-machine unit test, not an end-to-end flight. Label it correctly.

## 10. Completion gate

Do not mark Ship flight/recovery complete until a repeatable full trajectory has passed automated tests, the catch is contact-driven without snapping/freezing, telemetry is retained, known approximations are documented and the Galaxy A15 has completed a device test.
