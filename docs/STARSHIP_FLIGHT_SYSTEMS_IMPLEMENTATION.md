# Starship flight systems implementation

Status: IN DEVELOPMENT — branch `feature/starship-flight-systems-completion`

This milestone is limited to the standalone Starship flight vehicle. It does not implement Super Heavy, two-stage integration, launch facilities, Mechazilla, or world expansion.

## Implemented in this milestone

### Propulsion response
- Each of the six Ship engines now has independent commanded state, ignition elapsed time, actual throttle, gimbal response and health fraction.
- Engine ignition includes a configurable delay and small per-engine stagger. These timings are game-design tuning, not a claim about SpaceX's proprietary ignition sequence.
- Engine shutdown arms an individual restart cooldown; a manual restart is rejected until the cooldown expires. Failed engine-out units remain latched off for the flight.
- Throttle ramps up and down at bounded rates instead of following the pilot/autopilot command instantaneously.
- Gimbal actuators follow commanded pitch/yaw at a bounded angular rate.
- All four aerodynamic flap surfaces follow commanded deflection through a bounded actuator rate; the same actual deflection drives both rendered hinge pose and aerodynamic force calculation.
- Actual flap deflections are saved and restored with the vehicle state.
- Actual engine output, rather than commanded throttle, drives thrust and propellant mass flow.
- Sea-level and vacuum engine classes use separate configured Isp inputs and their individual mass-flow contributions are summed. The vacuum Isp value is explicitly labelled gameplay tuning, not a measured Raptor 3 value.
- Failed/degraded engine health scales available thrust; a fully failed engine is interlocked against restart.
- Ground propellant servicing is inhibited whenever the vehicle has a nonzero throttle command or is still producing thrust, preventing simultaneous fueling and engine operation.
- Engine transients, gimbal state, health and per-engine restart cooldowns are included in persistent vehicle state and telemetry.

### Variable mass and mass properties
- Vehicle mass is recalculated from dry mass plus remaining propellant every physics step.
- Oxidizer and methane inventories are tracked separately with a configurable mixture split; each tank has a fill-dependent liquid centroid, and the combined propellant centre of mass migrates as the tanks deplete.
- A bounded first-order lateral slosh offset perturbs the propellant centre of mass in vehicle-local axes.
- Separate dry-vehicle, oxidizer-tank and methane-tank mass elements use fill-dependent centroids and individual cylinder approximations with the parallel-axis theorem to update the principal inertia tensor. Lateral slosh also shifts the combined centre of mass and inertia.
- Engine thrust moment arms are measured from the current centre of mass rather than the vehicle origin.
- The Godot rigid body receives the updated mass, custom centre of mass and inertia.

### Aerodynamics and thermal response
- Body drag and lift now apply at offset centres of pressure, producing aerodynamic moments rather than acting as torque-free central forces.
- Flap forces continue to apply at their hinge-relative pressure points.
- Aerodynamic drag uses provisional Mach-indexed coefficients with a transonic drag rise; body lift uses an angle-of-attack coefficient table. These curves are game-tuning tables, not measured Starship data.
- Convective heating includes a bounded windward-exposure factor based on vehicle alignment to the air-relative flow.
- TPS uses separate nose, windward-hull, leeward-hull and flap thermal states, each with its own heat capacity and damage threshold. Zone temperatures and damage persist with the World.
- TPS flap-zone damage and structural hinge damage reduce flap actuator and aerodynamic authority; structural damage also reduces engine gimbal authority.
- A first-order structural envelope monitors dynamic pressure, axial specific-force g-load and lateral g-load. Separate pressure-vessel, engine-frame, flap-hinge and catch-pin damage states accumulate above component load envelopes, persist with the vehicle and derate relevant systems. Total structural failure shuts down engines and disengages autopilot.

## Model assumptions and limitations

This remains a game simulation, not an engineering-grade digital twin or validated flight-control model.

- Ignition delay, stagger, spool rates and gimbal rate are explicit game-tuning values; measured per-engine Raptor transient maps are not public.
- Engine health is a simulation state/interlock. It is not a thermodynamic engine model.
- Oxidizer and methane are tracked as separate gameplay tank inventories using a configurable mass split. Tank liquid centroids move with fill level; a bounded first-order lateral slosh offset perturbs the combined centre of mass. This is not a free-surface CFD or baffled-tank model.
- Tank pressure uses a first-order regulator/recovery and drawdown proxy, with feed-pressure derating below a configurable minimum. Tank pressure, individual propellant masses and slosh state persist across World saves. The pressure setpoint, minimum, recovery and drawdown rates are game-tuning values; public evidence does not establish the real operating limits or pressurisation plumbing.
- Inertia uses separate solid-cylinder tank approximations and the parallel-axis theorem. It is not a validated CAD-derived inertia tensor and does not include free-surface coupling, baffling, flap/engine articulation inertia or measured vehicle mass distribution.
- The aerodynamic centre-of-pressure offsets, Mach/AoA coefficient tables and windward thermal factors are first-order gameplay approximations. No CFD or TPS certification is claimed.
- Existing exponential atmosphere, headline-thrust pressure interpolation, simplified body/flap coefficients and guidance remain approximations.
- No measured Raptor thrust curves, chamber pressure, mixture-ratio control, restart envelope or engine-specific thermal limits are claimed.

## Verification

Latest branch verification (Godot 4.4.1 CI):
- Godot Prototype Validation: PASS, including project import, flight-model regression, integrated Starship systems, main-scene powered-vehicle smoke test, autopilot/landing/atmosphere and four-World persistence tests.
- Godot Prototype Validation: PASS on commit `0c4d4679e708898bb92b0840977e9af9247dba76`, including project import/parse, flight-model regression, integrated Starship systems, main-scene powered-vehicle smoke test, autopilot/landing/atmosphere and four-World persistence.
- Gameplay QA: all Starship-specific tests passed on the same commit, including integrated nominal and two-engine engine-out 6 km ascents using actual engine spool, per-engine thrust/Isp, separate tank flow and live mass-property updates. The wider workflow then failed in the separate Super Heavy persistence test (`Restored booster must retain remaining propellant`), outside this Starship-only milestone.
- Godot Android ARM64 Debug APK: PASS, exported and signature-verified on commit `368e9bd01fa70ceb06828564b20b30f7c267d4a0` by workflow run [47824207284](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/47824207284). Package `com.selfbot.starshipflightsimulator.flighttest`, version `0.3.0-beta` (version code 3), 38.3 MB; APK Signature Scheme v2 and v3 verified. The build is debug-signed and is not a release build.
- The APK has not been installed or performance-tested on a physical Galaxy A15 5G. Device frame rate, thermal behaviour, touch ergonomics and full recovery presentation remain unverified.

The CI gameplay QA workflow now runs:
- Existing flight-model regression tests, extended for rate limiting, engine spool response, combined mass properties and bounded TPS damage.
- A new integrated Starship flight-systems suite checking six independent engine states, ignition delay, progressive throttle, gimbal rate limits, engine failure interlocks, changing rigid-body mass/centre-of-mass/inertia, separate oxidizer/fuel inventories, tank pressure derating, liquid-centroid movement, slosh bounds, multi-zone TPS heating/damage, structural component propagation and persistent-state coverage.

Passing automated tests does not establish a complete end-to-end flight or Android device verification. The Galaxy A15 5G still requires a real device test after the branch builds successfully. The step-by-step handset test sequence and pass criteria are recorded in [STARSHIP_ANDROID_DEVICE_VALIDATION.md](STARSHIP_ANDROID_DEVICE_VALIDATION.md).

## Completion gates still outstanding within Starship flight systems

- Replace the current two-inventory pressure proxy with a research-calibrated pressurant-gas/ullage model when defensible public data is available; current implementation is a deterministic gameplay approximation.
- Validated 6-DOF inertia and changing tank/vehicle mass distribution.
- Research-calibrated engine-specific start, shutdown, throttle and restart envelopes; current restart cooldowns are explicit gameplay tuning.
- Research-calibrated Mach/angle-of-attack aerodynamic coefficient tables; the current tables are provisional gameplay curves.
- Research-validated structural load envelopes, fatigue curves and component-specific failure propagation.
- More complete flap hinge/actuator dynamics, actuator torque limits and aeroelastic limits.
- Multi-zone TPS thermal state and component-level heat damage.
- Deterministic failure propagation from component health into flight-control authority.
- Full 6 km ascent/belly-flop/flip/landing/catch dynamic validation under wind, density and engine-out perturbations; the current 6 km closed-loop ascent and the recovery-phase/catch tests pass separately.
- Orbital ascent and re-entry end-to-end validation.
- Android performance and control verification on the target handset.
