# Phase 2 — Super Heavy Booster and Hot-Staging Ring

**Status:** IN DEVELOPMENT — NOT RELEASE-READY  
**Branch:** `feature/super-heavy-booster-hot-staging-ring`  
**Base:** `feature/starship-flight-systems-completion`  
**Scope:** Super Heavy first-stage systems and the hot-staging ring only. No Ship Phase 1 implementation is intentionally changed.

## Evidence basis and variant distinction

The V3 booster profile uses SpaceX's public V3 description for 33 Raptor 3 engines, three larger/lower grid fins and the integrated hot stage. The 72.3 m model envelope is a more detailed image-derived estimate; SpaceX's public vehicle page rounds Super Heavy height to 72 m. SpaceX states that V3 has three larger grid fins, with new catch points, and replaces the previous single-use protective interstage with an integrated hot stage. The forward dome is exposed to Ship engine exhaust, with tank pressure and a non-structural steel layer providing protection; the interstage actuators retract after separation. SpaceX's public vehicle page lists a 3,650 t propellant capacity and 33 Raptor engines, with 13 maneuverable centre engines and 20 perimeter engines.

V1/V2-style hardware is represented separately as a detachable, vented ring. SpaceX's Flight 11 timeline records hot staging followed later by hot-stage jettison. NASA's hot-staging CFD research describes Ship engine exhaust flowing through the interstage vents and expanding around the booster at separation altitude.

Sources:
- SpaceX, Introducing Starship V3: https://new.spacex.com/updates
- SpaceX, Starship Flight 11: https://www.spacex.com/launches/starship-flight-11/
- NASA, Starship Hot Staging — From Concept to Flight: https://www.nas.nasa.gov/SC24/research/project24.php
- Sippel et al., Evaluating launcher options for Europe in a world of Starship, Acta Astronautica 241 (2026): https://elib.dlr.de/222347/1/Evaluating%20launcher%20options%20for%20Europe%20in%20a%20world%20of%20Starship.pdf

Public sources do not provide production CAD, exact V3 truss station/strut counts, ring material specifications, tank pressure limits, complete Raptor transient maps or full booster control laws. Those values remain explicitly game-tuned or analysis-derived.

## Implemented in this branch

### Booster vehicle foundation
- Separate Super Heavy rigid body, scene, phase state and persistence.
- Evidence-labelled V2 and V3 configurations: V2 uses the 71 m / 33 Raptor 2 / four-grid-fin / 3,250 t propellant-estimate baseline; V3 uses the 72.3 m / 33 Raptor 3 / three-grid-fin / 3,650 t propellant-estimate baseline.
- Engine roster distinguishes 3 centre gimballed, 10 inner gimballed and 20 fixed outer engines.
- Published SpaceX Raptor 3 sea-level headline thrust is used as the per-engine thrust input. The 329.6 s specific impulse input is from DLR technical analysis, not an official SpaceX performance guarantee.
- Per-engine ignition delay, spool-up/down, health, shutdown cooldown, failure latch, gimbal command and gimbal-rate state.
- Separate LOX and methane inventories, mixture-ratio split, tank feed-pressure response, mass migration and simplified tank-derived inertia.
- Existing grid-fin aerodynamic force/torque model retained and connected to entry guidance.
- Initial boostback, entry and landing guidance command generation is connected to the booster physics loop when an autopilot recovery target is configured. V2 boostback defaults to a 13-engine roster; V3's high-thrust boostback profile selects all 33. Landing engine roster transitions through 13, 5 and 3 engines for the V3 profile.
- Per-engine, tank, mass-property, guidance, ring state and catch outcome included in persistence and telemetry.
- Standalone two-contact Super Heavy catch controller with independent left/right Area3D sensors, position/velocity/attitude/load envelope checks, contact timeout, engine shutdown, caught/missed outcomes and no-teleport capture semantics.

### Hot-staging ring
- New independent `HotStagingRing` component, rather than a decorative cylinder.
- V1/V2-style vented ring: 32 separate vent panels, hoop rails, axial supports and louvres; detachable after the configured post-separation delay. Jettison creates an independent rigid-body debris object with a simplified collision envelope.
- V3 integrated hot-stage: an open truss with a top hoop, 20 lower bracket stations and 40 diagonal struts, plus four representative retractable actuator assemblies. There is no V2-style disposable ring or solid shield panel. The forward dome is modelled separately with a non-structural steel protection layer, tank-pressure-supported structural margin and its own thermal/damage state. The actuators animate to their retracted state after separation.
- Explicit lifecycle: READY → ARMED → EXPOSED → SEPARATED → JETTISONED (where configured), or FAILED.
- Ship ignition registration is required before a configured hot-stage stack may separate.
- Heat-flux, dynamic-pressure and axial-load inputs update thermal response, peak telemetry and provisional structural/thermal damage.
- V2 vent-panel damage and V3 truss/forward-dome thermal state persist with the booster.

### Automated tests added
- Full 33-engine V3 roster and 13/20 gimballed/fixed split.
- Twin-tank propellant depletion and mass/inertia updates.
- Engine spool, shutdown cooldown and restart.
- Boostback guidance, entry/grid-fin commands and 13→5→3 landing roster.
- Vented versus integrated ring geometry and lifecycle.
- Hot-stage ignition interlock, exposure and stage-separation event telemetry.
- Delayed jettison and structural overload failure.
- Booster and ring persistence.

## Remaining work — required before Phase 2 can be called complete

1. Run all new booster and ring tests on the latest branch head; fix every regression.
2. Implement and validate coupled two-body stack liftoff and shared ascent aerodynamics without double-counting thrust or gravity.
3. Connect booster guidance to a complete integrated trajectory rather than isolated command calculations.
4. Add deterministic boostback/flip, entry, landing burn and catch/divert trajectory scenarios with measured relative state.
5. Validate engine-out cases across ascent, boostback and landing; test start failures, relight failures and propellant-feed faults.
6. Add booster-specific structural, tank, engine-bay and grid-fin damage propagation and telemetry.
7. Validate actual ring exhaust exposure against NASA's qualitative CFD findings; do not present the simplified lumped thermal model as CFD.
8. Verify staging impulse, joint release, collision separation and no interpenetration at multiple stack attitudes and angular rates.
9. Complete both-stage independent World save/restore throughout flight and after recovery.
10. Install and test on the Galaxy A15 5G; desktop CI is not handset evidence.
11. Calibrate every available parameter against public flight evidence and retain evidence labels for unknowns.

## Explicit model limitations

- Booster dry mass, tank geometry, centre-of-mass/inertia distribution, tank pressures, feed-response coefficients, engine spool rates, restart cooldowns, gimbal limits, grid-fin coefficients, guidance gains, ring mass, vent area, heat capacity, emissivity, conductance and allowable loads are gameplay assumptions unless explicitly identified otherwise in the configuration.
- DLR Isp values are analytical estimates under stated assumptions; they are not manufacturer-guaranteed operating maps.
- The current hot-stage ring and forward-dome heat models are lumped thermal approximations. They do not resolve plume CFD, local shock interactions, radiative view factors, transient panel temperatures or actual material failure.
- The current booster guidance produces control commands; it is not yet an end-to-end validated flight-control system.
- No physical Android test or release build is claimed.

## Acceptance gate

Phase 2 may be marked IMPLEMENTED only after the booster and hot-stage ring are integrated into a repeatable two-stage flight with independently controlled and persisted stages. It may be marked AUTOMATED_TESTED only after all booster, stack, hot-stage, recovery and failure suites pass. It may be marked DEVICE_TESTED only after a physical Galaxy A15 test. Keep this branch unmerged until those gates are met.
