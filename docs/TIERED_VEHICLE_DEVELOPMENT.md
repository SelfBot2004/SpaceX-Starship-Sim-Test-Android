# Tiered Vehicle Development Programme — Saturn V and Starship

**Branch:** `development-saturn-starship-wave-01`  
**Status:** Active development plan  
**Primary acceptance objective:** Saturn V and Starship reach their first complete, independently testable vehicle milestones together.

## Controlling decisions

- Saturn V is the first new historical launch vehicle used to validate the reusable vehicle-data, staging, propulsion, mission-profile and QA architecture. Neutron is not the test vehicle.
- Starship development continues in parallel. Saturn V is not a reason to pause, replace or downgrade Starship work.
- Work is organised into small, dependency-aware waves. Each wave has a shared foundation task and vehicle-specific implementation tasks.
- Shared geometry, tanks, engines, actuators, stage interfaces, telemetry and guidance components are reused only when their physical design and behaviour are genuinely compatible. Similar-looking components are not assumed interchangeable.
- Vehicle variants inherit from a family baseline and apply explicit, auditable configuration patches. Historical configurations remain immutable.
- No branch is merged into the default branch without explicit user approval.

## Wave sequence

### Wave 0 — Repository and baseline audit
- Confirm the active Godot project, data contracts, existing CI workflows and current test coverage.
- Record current behaviour before changing it.
- Keep the native Android shell and standalone Godot flight-test APK distinction explicit.

### Wave 1 — Shared vehicle architecture
- Establish a data-driven vehicle/stage manifest that can describe both a multi-stage expendable launcher and a two-stage reusable launch system.
- Define stable IDs, SI units, evidence classes, stage order, engine clusters, propellant loads, dry masses, separation events and mission-profile bindings.
- Add schema validation and regression tests before runtime integration.
- Avoid hard-coding Saturn V assumptions into Starship systems or vice versa.

### Wave 2 — Saturn V and Starship vehicle foundations (parallel)
**Saturn V**
- Build the Apollo-era three-stage stack: S-IC, S-II and S-IVB, plus Instrument Unit and spacecraft/payload interface.
- Model the five-engine F-1 first stage, five-engine J-2 second stage and single-engine J-2 third stage.
- Establish Apollo 11 as the initial reference mission, with source-backed stage sequence and clearly labelled approximate or undigitised event times.
- Implement sequential staging, engine cutoff/ignition, stage separation and S-IVB restart/mission sequence where supported by the chosen mission profile.

**Starship**
- Continue Ship and Super Heavy as separate but coordinated vehicle bodies.
- Preserve hot staging, independent booster return, Ship entry/bellyflop/flip/landing and Mechazilla catch work.
- Retain per-variant geometry, propulsion generation, flap/grid-fin and catch-interface differences.
- Keep autopilot fully optional: manual flight remains available at every relevant phase.

### Wave 3 — Guidance and flight-plan integration (parallel)
- Bind each vehicle family and variant to its own mission profiles and phase-specific guidance.
- Saturn V guidance covers launch, pitch programme, staging, orbital insertion and Apollo mission hand-off.
- Starship guidance covers ascent, hot staging, booster boostback/entry/catch and Ship entry/landing/catch.
- Guidance must use the active vehicle's mass, thrust, aerodynamic and control configuration; do not reuse another vehicle's tuning constants as factual performance.

### Wave 4 — Visual and physical completion
- Complete vehicle geometry and stage separation visuals without sacrificing the mobile performance budget.
- Animate engine ignition, shutdown, plume response, moving control surfaces and separation events from simulation state.
- Keep physical contact, landing/catch constraints and vehicle attitude authoritative; visuals must not fake a successful capture.

### Wave 5 — Joint QA gate
Both vehicles must be present before the paired QA campaign begins.
- Automated data/schema and scene-load tests.
- Deterministic launch, ascent, staging and mission-profile tests for Saturn V.
- Deterministic ascent, hot-staging, booster recovery, Ship entry/flip and catch tests for Starship.
- Manual/assist/autopilot mode-switch tests.
- Failure injection, save/load and state-restoration tests.
- Android ARM64 build and install verification.
- Galaxy A15 5G touch, frame-time, memory, thermal and stability checks.
- Report pass/fail per scenario; never describe unrun tests as passed.

## Acceptance rules

A vehicle is not marked complete merely because a model or scripted demo exists. Completion requires:
1. Correct configuration and geometry data with source/evidence labels.
2. Functional propulsion and mass flow with stage-specific fuel depletion.
3. Working control and guidance in manual and optional autopilot modes.
4. Correct mission sequence and staging/separation behaviour.
5. Stable visual state transitions and telemetry.
6. Automated regression tests passing.
7. Android build and target-device verification recorded separately.

## Evidence and licensing

Use primary NASA mission documents and technical histories for Saturn V. Record source IDs in the data contract. Treat source values as source-specific configurations: Apollo 11 press-kit values must not silently become universal Saturn V constants. Preserve unit conversions and evidence classes. NASA model downloads, images and other assets still require item-level rights checks before redistribution.

## Current first implementation slice

1. Add the Apollo 11 Saturn V configuration and its F-1/J-2 engine-family references to the machine-readable catalog.
2. Add a source-backed Apollo 11 flight-sequence record.
3. Extend the validator/tests to catch missing stage/engine references and invalid stage order.
4. Keep Starship catalogue and prototype regression tests green while this is added.
5. Then integrate the common stage/engine model into the Godot runtime, with Saturn V and Starship adapters kept distinct.
