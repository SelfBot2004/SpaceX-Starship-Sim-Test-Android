# Starship flight systems implementation

Status: IN DEVELOPMENT — branch `feature/starship-flight-systems-completion`

This milestone is limited to the standalone Starship flight vehicle. It does not implement Super Heavy, two-stage integration, launch facilities, Mechazilla, or world expansion.

## Implemented in this milestone

### Propulsion response
- Each of the six Ship engines now has independent commanded state, ignition elapsed time, actual throttle, gimbal response and health fraction.
- Engine ignition includes a configurable delay and small per-engine stagger. These timings are game-design tuning, not a claim about SpaceX's proprietary ignition sequence.
- Throttle ramps up and down at bounded rates instead of following the pilot/autopilot command instantaneously.
- Gimbal actuators follow commanded pitch/yaw at a bounded angular rate.
- All four aerodynamic flap surfaces follow commanded deflection through a bounded actuator rate; the same actual deflection drives both rendered hinge pose and aerodynamic force calculation.
- Actual flap deflections are saved and restored with the vehicle state.
- Actual engine output, rather than commanded throttle, drives thrust and propellant mass flow.
- Failed/degraded engine health scales available thrust; a fully failed engine is interlocked against restart.
- Ground propellant servicing is inhibited whenever the vehicle has a nonzero throttle command or is still producing thrust, preventing simultaneous fueling and engine operation.
- Engine transients, gimbal state and health are included in persistent vehicle state and telemetry.

### Variable mass and mass properties
- Vehicle mass is recalculated from dry mass plus remaining propellant every physics step.
- A deterministic two-centroid dry-vehicle/propellant approximation updates local centre of mass as propellant is depleted.
- A solid-cylinder approximation plus the parallel-axis theorem updates principal inertia.
- Engine thrust moment arms are measured from the current centre of mass rather than the vehicle origin.
- The Godot rigid body receives the updated mass, custom centre of mass and inertia.

### Aerodynamics and thermal response
- Body drag and lift now apply at offset centres of pressure, producing aerodynamic moments rather than acting as torque-free central forces.
- Flap forces continue to apply at their hinge-relative pressure points.
- Convective heating includes a bounded windward-exposure factor based on vehicle alignment to the air-relative flow.
- TPS damage accumulation uses a deterministic thresholded helper and remains bounded from 0 to 1.
- A first-order structural envelope monitors dynamic pressure, axial specific-force g-load and lateral g-load. Overload damage accumulates above configured limits, persists with the vehicle and triggers a structural-failure flight state with engine shutdown and autopilot disengagement.

## Model assumptions and limitations

This remains a game simulation, not an engineering-grade digital twin or validated flight-control model.

- Ignition delay, stagger, spool rates and gimbal rate are explicit game-tuning values; measured per-engine Raptor transient maps are not public.
- Engine health is a simulation state/interlock. It is not a thermodynamic engine model.
- Oxidizer and methane are tracked as separate gameplay tank inventories using a configurable mass split. Tank liquid centroids move with fill level; a bounded first-order lateral slosh offset perturbs the combined centre of mass. This is not a free-surface CFD or baffled-tank model.
- Tank pressure uses a first-order regulator/recovery and drawdown proxy, with feed-pressure derating below a configurable minimum. Tank pressure, individual propellant masses and slosh state persist across World saves. The pressure setpoint, minimum, recovery and drawdown rates are game-tuning values; public evidence does not establish the real operating limits or pressurisation plumbing.
- Inertia uses solid-cylinder approximations. It is not a validated CAD-derived inertia tensor and does not include flap/engine articulation inertia.
- The aerodynamic centre-of-pressure offsets and windward thermal factor are first-order gameplay approximations. No CFD or TPS certification is claimed.
- Existing exponential atmosphere, headline-thrust pressure interpolation, simplified body lift, flap coefficients and guidance remain approximations.
- No measured Raptor thrust curves, chamber pressure, mixture-ratio control, restart envelope or engine-specific thermal limits are claimed.

## Verification

Latest branch verification (Godot 4.4.1 CI):
- Godot Prototype Validation: PASS, including project import, flight-model regression, integrated Starship systems, main-scene powered-vehicle smoke test, autopilot/landing/atmosphere and four-World persistence tests.
- The Starship-specific test sequence passed in the latest Gameplay QA run, including the 6 km ascent/belly-flop/flip/catch phase test. The broader workflow later fails in the separate Super Heavy persistence test (`Restored booster must retain remaining propellant`), outside this Starship-only milestone.
- The wider Gameplay QA workflow continues beyond Starship and currently stops later in the separate Super Heavy propulsion/persistence suite (`Restored booster must retain remaining propellant`). That is outside this Starship-only milestone and has not been changed here.

The CI gameplay QA workflow now runs:
- Existing flight-model regression tests, extended for rate limiting, engine spool response, combined mass properties and bounded TPS damage.
- A new integrated Starship flight-systems suite checking six independent engine states, ignition delay, progressive throttle, gimbal rate limits, engine failure interlocks, changing rigid-body mass/centre-of-mass/inertia, separate oxidizer/fuel inventories, tank pressure derating, liquid-centroid movement, slosh bounds and persistent-state coverage.

Passing automated tests does not establish a complete end-to-end flight or Android device verification. The Galaxy A15 5G still requires a real device test after the branch builds successfully.

## Completion gates still outstanding within Starship flight systems

- Replace the current two-inventory pressure proxy with a research-calibrated pressurant-gas/ullage model when defensible public data is available; current implementation is a deterministic gameplay approximation.
- Validated 6-DOF inertia and changing tank/vehicle mass distribution.
- Engine-specific start, shutdown, throttle and restart envelopes.
- Calibrated Mach/angle-of-attack aerodynamic coefficient tables.
- Research-validated structural load envelopes, fatigue curves and component-specific failure propagation.
- More complete flap hinge/actuator dynamics, actuator torque limits and aeroelastic limits.
- Multi-zone TPS thermal state and component-level heat damage.
- Deterministic failure propagation from component health into flight-control authority.
- Closed-loop full 6 km flight validation, including wind/density/engine-out perturbations.
- Orbital ascent and re-entry end-to-end validation.
- Android performance and control verification on the target handset.
