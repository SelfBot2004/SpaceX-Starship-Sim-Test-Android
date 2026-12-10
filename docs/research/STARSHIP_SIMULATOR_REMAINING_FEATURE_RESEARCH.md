# Starship Flight Simulator — Remaining Feature Research

**Research snapshot:** 7 December 2026  
**Scope authority:** `docs/MASTER_FEATURE_REGISTER.md` (approved product scope)  
**Purpose:** research the complete set of desired simulator features beyond the already documented heat-shield/TPS work. This is an engineering research pack, not a claim that the features are implemented.

## 1. Executive result

The approved scope is broad but coherent when organised around one authoritative simulation and a persistent four-World sandbox. The simulator should not be built as a collection of unrelated scenes or cinematic sequences. Every visible event—engine ignition, staging, catch, payload release, damage, repair, weather warning and orbital manoeuvre—must be a consequence of the same underlying state.

The Earth simulator is the product's first complete milestone. Its defining loop is:

1. Select a data-driven vehicle and inspect its complete configuration.
2. Plan a compatible launch, destination and recovery.
3. Prepare and launch through functional ground interfaces.
4. Fly Ship and Super Heavy with separate physical state and independent guidance.
5. Complete payload/orbital objectives where configured.
6. Recover the stages using real contact, relative motion and load constraints.
7. Inspect, repair, service, refuel and restack.
8. Save the resulting state in the selected World and continue.

The eight named integrated workflows are not separate game modes: Digital Twin, Trajectory Planning Workstation, Thermal Inspection, Maintenance Workshop, Orbital Traffic Control, Infrastructure Construction, Engineering Investigation and Live Mission Director should all read and operate on the same World-owned records.

## 2. Evidence and status discipline

Use four evidence classes in research and data:

- **PUBLISHED:** directly supported by a public primary source or a clearly attributed technical document.
- **RECONSTRUCTED:** measured or inferred from public images, telemetry or geometry; include method and uncertainty.
- **ESTIMATED:** defensible engineering estimate where public exact data is absent.
- **GAME_DESIGNED:** an explicit simulator rule, tuning parameter or invented scenario element.

Never imply the simulator has SpaceX internal design data. Do not turn a public vehicle photograph into an exact mass, aerodynamic coefficient, material property, tolerance or flight-software law.

Implementation status uses the repository lifecycle vocabulary: PLANNED → IN DEVELOPMENT → IMPLEMENTED → AUTOMATED TESTED → DEVICE TESTED → RELEASED. Research coverage is separate. A detailed research document, schema, placeholder mesh or passing isolated unit test does not prove a complete gameplay feature.

### 2.1 Current implementation audit boundary

This audit is based on the approved feature register, work order, roadmap and descriptions of open PRs #4–#23. It is not a fresh line-by-line audit of every source file or an exact-head CI rerun.

Reported foundations in the open PR descriptions include:
- Four-World versioned persistence and runtime entity records (PR #10).
- Starship per-engine transients, propellant/tank state, mass properties, aerodynamic/flap/TPS/structural state and telemetry (PR #21).
- Super Heavy engine/tank/grid-fin state and initial boostback/entry/landing guidance, plus V1/V2/V3 hot-stage-ring models (PR #22).
- Coupled stack wrench conservation and a broad automated scenario suite (PR #23).
- Physical Mechazilla contact/latch/load work spread across PRs #15–#18.
- Cinematic camera and gameplay QA foundations (PR #7).
- Cloudflare Flight Test Farm ingestion foundation (PR #6), not a deployed end-to-end farm.

The PRs remain open and unmerged. Their descriptions are implementation claims, not independent proof of current-head acceptance. PR #23 reports a gameplay QA pass on a specific commit, but its Android APK export and physical handset validation were still outstanding. The 15-specialist tester council was reported NOT_APPROVED, with 14 partial reviews and one physical-device block.

Major remaining work includes integrated two-stage missions and repeatable recoveries; physical catch acceptance on actual gameplay paths; complete catalog-to-runtime wiring; payload deployment; persistent orbital operations; operational facilities and servicing; weather/terrain; mission planner and flight-deck integration; damage/repair loops; app-shell integration; Flight Test Farm execution; and Galaxy A15 validation.

## 3. Simulation architecture: one truth, many views

### 3.1 Authoritative state graph

Use a World-owned object graph. The simulation is authoritative; UI, cameras, sound and visual effects are observers or command interfaces, never parallel sources of truth.

Recommended top-level domains:
- World: unique ID, schema version, simulation clock, random seed, environment, settings and event journal.
- Vehicles: Ship, booster, complete stack identity, vehicle configuration, rigid-body state, mass properties, propulsion, tanks, actuators, guidance, thermal and structural state.
- Facilities: sites, pads, towers, tanks, service systems, roads, landing surfaces and construction objects.
- Operations: mission plan, launch sequence, ground-service state, countdown, recovery plan and work orders.
- Payload/orbit: manifests, adapters, satellites, stations, depots, orbit state, docking interfaces and traffic alerts.
- Maintenance: component identity, condition, inspection, work performed, consumables and return-to-service checks.
- Evidence: configuration source, source revision, confidence, units, assumptions and validation cases.
- Telemetry: sampled state, events, control inputs, build/physics version and scenario seed.

Persistent objects need stable IDs independent of scene node paths. Scene transitions should unload presentation nodes and reconstruct them from World records. Never persist a NodePath as the identity of a vehicle, pad or satellite.

### 3.2 Time, frames and numerical integration

Maintain separate clocks:
- Wall clock: Android lifecycle and timestamps.
- Simulation clock: World-local date/time.
- Mission elapsed time: mission-relative time.
- Physics time: fixed-step integrator time.
- Presentation time: interpolation and animation.

Use a fixed simulation step and explicit bounded sub-stepping for stiff events. Time warp must advance the simulation integrator, not merely skip rendered frames. During time warp, reduce presentation work but preserve event detection and mission-critical propagation. Never fast-forward through a catch, collision, ignition transition or payload separation without resolving its event boundary.

Define named frames: Earth-centred inertial (ECI), Earth-fixed (ECEF), local launch-site ENU/NED, vehicle body, local orbital/LVLH, and facility-local. Store frame identifiers with state vectors. Convert explicitly; do not compare vectors expressed in different frames.

For the Galaxy A15, prefer regional scene origins and floating-origin shifts over enabling double-precision large-world coordinates by default. Godot documentation warns that large-world coordinates carry performance/memory penalties and may be unsuitable for lower-end mobile devices. Keep authoritative orbital state in double precision or scaled logical coordinates outside the local physics scene; only nearby objects enter the local float physics world. Rebase vehicles, contacts, cameras, terrain chunks and facility colliders atomically.

### 3.3 Data contracts and event provenance

Every catalogue entry must validate units, schema version, evidence class, compatible interfaces and required resources. Keep static configuration separate from mutable runtime state. A V3 vehicle profile must not mutate when a user changes engine health or payload mass.

Use an ordered event journal for ignition, engine-out, MECO, staging, payload separation, contact, damage, maintenance and save operations. Each event should include World ID, simulation time, entity IDs, source subsystem, severity, relevant state snapshot and a stable event code. Event ordering must be deterministic for the same build, configuration and seed.

### 3.4 Error handling and diagnostics

Adopt structured errors, not free-text-only logs:
- category: data, physics, guidance, persistence, asset, Android lifecycle, UI or network;
- severity: info, warning, recoverable error, blocking error, critical;
- subsystem and entity IDs;
- event/build/physics version;
- expected versus actual values;
- reproducible scenario and seed;
- suggested diagnostic action.

A failed save must not silently report success. A missing texture must not crash the mission. An invalid vehicle/site combination should be rejected before spawn with a reason. Cloud telemetry failure must not interrupt local simulation.

## 4. Vehicle catalogue, configuration and variants

The catalogue is a typed registry, not a set of hard-coded scene branches. Each entry should describe family, role, revision, dimensions, mass model, tank layout, engine roster, control surfaces, collision geometry, camera bounds, recovery interfaces, launch compatibility, asset licences and evidence confidence.

Vehicle selection flow is mandatory: **Vehicle Select → Full Vehicle Preview → Route Planner → Mission Confirmation → Spawn**. The preview must include the whole vehicle and appendages. Use imported model bounds plus profile-defined appendage extents; recalculate camera framing after every variant change.

Support separate records for Ship, Super Heavy, full stack, HLS and historical articles. Do not treat HLS as an Earth-return Starship. Historical prototypes and concept vehicles must carry date and evidence labels. A fictional Scunthorpe/Princess House demonstration asset must be marked as a landing-only simulator location.

Catalogue validation must reject missing engine definitions, unsupported stage pairings, incompatible catch pins, payload envelope conflicts and absent licensed resources. A visual-only placeholder may appear in a preview but must be labelled non-playable until its physical profile exists.

## 5. Flight physics and propulsion

### 5.1 Rigid-body and mass properties

Use SI units and one metre per Godot unit in local physical scenes. Ship and Super Heavy are separate rigid bodies after staging and a coupled assembly before separation. Maintain mass, centre of mass and inertia as propellant is consumed. A simple point-mass tank approximation may be used initially, but document the tank-centroid model and test its effect on control response.

Propellant state should be split by tank and fluid. Track usable mass, trapped/unusable reserve, temperature/conditioning abstraction, feed availability and pressure state. Slosh may be represented by a bounded pendulum/lag model or a low-order lateral force/moment model; it must be deterministic and must not create energy.

### 5.2 Engine model

Each engine needs its own state: off, chill/conditioning, ignition command, ignition transient, running, throttle transition, shutdown transient, cooldown, restart-ready, degraded or failed. Track commanded throttle separately from delivered thrust. Apply gimbal slew limits and per-engine health. Flow derives from thrust and Isp under a documented unit convention. Separate sea-level and vacuum engine configurations.

Failure cases should include delayed ignition, partial thrust, failed ignition, shutdown, restart lockout and gimbal fault. Do not roll random catastrophic failures by default. Failure injection is a scenario option and normal stochastic variation must have a documented distribution/seed.

### 5.3 Aerodynamics and atmosphere

Use air-relative velocity, not inertial speed, for aerodynamic forces. Calculate dynamic pressure and apply configuration-dependent drag/lift coefficients. At minimum distinguish axial ascent, broadside/belly-flop, transonic and hypersonic regimes. Interpolate coefficient tables smoothly; avoid discontinuities at Mach or attitude boundaries. Treat public vehicle-specific coefficient data as unavailable unless an explicit source provides it; begin with estimated tables and sensitivity tests.

Flap forces apply at their hinge offsets and produce moments. Aerodynamic authority should depend on dynamic pressure, flap angle, local flow and damage. The flight controller must not use unlimited direct torque to overpower the aerodynamic model.

### 5.4 Guidance and control

Separate guidance (desired trajectory/state), navigation (estimated state), and control (actuator commands). A control loop should:
1. Read the navigation estimate and uncertainty.
2. Compare current state to desired attitude/trajectory.
3. Compute bounded actuator/throttle commands.
4. Apply actuator rate/position limits and engine constraints.
5. Monitor tracking error, saturation and fault state.
6. Replan or enter a defined contingency when limits are exceeded.

Provide manual, assisted and autonomous modes. Handoff uses current state and actuator positions; manual override is immediate and visible. Independent Ship and booster autopilots continue when the player switches focus. Do not use fixed-altitude magic triggers when predicted state, vertical speed, thrust margin and control authority can drive the transition.

### 5.5 Thermal and structural model

The existing TPS study covers the tile stack and visual/material evidence. Extend the thermal model to hot structures, flap hinges, engine bay, interstage/hot-stage ring and exposed tank dome. Thermal response should be driven by integrated heat flux and local exposure, not a single global temperature. Damage should depend on temperature/time/load thresholds with evidence confidence. Structural damage should arise from calculated pressure, aerodynamic, vibration, impact and catch loads. Structural flexibility is a later stage; do not simulate fake deformation with arbitrary vertex wobble.

## 6. Two-stage stack and hot staging

Treat the stack as two independently configured vehicles joined by a defined interstage/connection model. While attached, use a combined mass-property solution. Engine resultant forces and torques must be applied consistently to the coupled system; PR #23 describes this as a current integration issue and test focus.

A hot-staging sequence should be an explicit state machine:
- verify selected stack and ring configuration;
- verify Ship ignition permission and booster shutdown/transition state;
- command Ship ignition under the selected configuration;
- account for plume interaction/impingement and ring thermal/pressure response;
- confirm separation conditions and clearance;
- apply a documented separation impulse/model;
- detach physical constraints and preserve momentum accounting;
- jettison ring/debris only if the selected variant uses a detachable ring;
- record both vehicle states and continue independent guidance.

V1/V2 vented rings and V3 integrated truss are distinct configurations, not interchangeable skins. Do not assume exact confidential plume loads or truss material properties. Use estimated thermal/structural parameters with ranges and explicit tuning provenance.

Acceptance: repeatable integrated ascent; engine-out during stack flight; ignition abort; delayed separation; collision/clearance checks; mass/inertia changes; independent Ship/booster telemetry; no hidden velocity reset; momentum/impulse residuals within declared numerical tolerance.

## 7. Mechazilla, booster recovery and landing assets

A successful catch is a physical event. Model arm and carriage rigid bodies, actuator travel/speed/acceleration, collision geometry, swept volumes, joint constraints, contact compliance and structural load paths. Contact must be measured by the physics solver. The acceptance envelope includes both contact points, relative velocity, angular velocity, vehicle attitude, arm state, contact timing and load distribution.

Do not convert a near miss into a catch by snapping the vehicle, zeroing velocity, freezing it or teleporting it. A missed catch is a valid outcome. Model one-pin contact, pin strike, arm collision, bounce, excessive load, actuator fault, tower overload and divert/soft-landing alternatives. Contact geometry and catch-point placement are vehicle-variant data.

Booster recovery needs a separate boostback/entry/landing guidance state machine, grid-fin actuator limits, engine roster, landing fuel reserve, divert logic and tower/barge compatibility. The player must be able to switch focus between vehicles while both continue to simulate.

For barges, include a simplified 6-DOF platform state (heave, pitch, roll, surge, sway, yaw) and relative wind/wave conditions. Keep the barge collision/landing surface moving with the vessel. Do not use a stationary deck with decorative waves if the mission relies on offshore recovery.

## 8. Orbital mechanics, payloads and in-space operations

The staged research and implementation details are in [Orbital, Payload and Space Operations Research](STARSHIP_ORBITAL_PAYLOAD_OPERATIONS_RESEARCH.md). Core decisions:
- start with two-body Earth propagation and consistent ECI/ECEF transforms;
- model ascent insertion, coast, circularisation, deorbit and entry before rendezvous;
- add relative navigation and collision avoidance before docking;
- use a real interface/contact model for docking and refuelling;
- persist satellites, stations, depots and payloads in the active World;
- keep n-body dynamics and deep-space expansions out of the Earth baseline.

## 9. Earth facilities and ground operations

See [Earth Facilities and Ground Operations Research](STARSHIP_EARTH_FACILITIES_GROUND_OPERATIONS_RESEARCH.md). Starbase, Kennedy, launch/catch towers, tank farms, service equipment, barges and Princess House are distinct facility profiles. Each needs physical compatibility, persistent state and a performance budget.

Ground operations should be functional but skippable/accelerated. A launch checklist may be simplified, but the simulation must still enforce real interlocks represented by the model: vehicle/stack readiness, tank state, umbilical state, launch mount/hold-down state, weather envelope, tower clearances and abort/hold conditions. Do not build a population or money-management simulation.

## 10. Environment, weather, terrain and rendering

See [Environment, Terrain and Mobile Rendering Research](STARSHIP_ENVIRONMENT_TERRAIN_MOBILE_RESEARCH.md). Separate physical environment state from visual fidelity. Wind and density influence flight even when cloud rendering is set low. Weather should be deterministic by seed and persisted per World. Terrain chunks must not unload active vehicles or collision-critical facilities.

The Galaxy A15 target is 720p/60 where sustainable, with a stable fallback. Benchmark Godot Mobile/Vulkan against Compatibility/OpenGL ES on the actual device. Use LOD, culling, instancing, texture atlases, bounded particles, limited dynamic shadows and scene streaming. Measure frame time, RAM, GPU/CPU load, device temperature and sustained thermal throttling.

## 11. Damage, inspection, maintenance and reuse

See [Damage, Maintenance and Engineering Workflows Research](STARSHIP_DAMAGE_MAINTENANCE_ENGINEERING_RESEARCH.md). Component damage must be caused by modeled loads and persist per World. A recovered vehicle transitions through inspection, repair/replacement, service and return-to-flight checks. Repairs consume a defined operation/time and must not magically reset condition. Keep maintenance as a simulation loop, not an economy/tycoon system.

## 12. Mission planning, historical research and digital twin

Mission planning must validate vehicle/site/payload/recovery compatibility, show trajectory and fuel/reserve estimates with uncertainty, and support in-flight replanning. Scenario definitions should be local data files with deterministic seeds and shareable without an account.

The research browser should keep public facts, reconstructed values, estimates and game-designed settings visibly separate. Historical flight timelines may seed scenarios, but broadcast-derived data is not equivalent to internal telemetry. Digital Twin mode compares a public event/trajectory to a simulation and reports mismatches; it must not silently tune physics to force a match.

## 13. Flight recorder, QA and Flight Test Farm

See [QA, Flight Recorder and Flight Test Farm Research](STARSHIP_QA_FLIGHT_TEST_FARM_RESEARCH.md). Every complete run needs build SHA, physics version, scenario ID, seed, vehicle config, weather, mission objective, outcome and raw telemetry. The 40–80 flight campaign must contain complete runs, not isolated unit tests. The 15-persona specialist council is a separate qualitative review layer; it cannot replace deterministic tests or the physical Galaxy A15 gate.

Cloudflare Worker/D1/R2 is optional. Local logs and CI artifacts remain the source of truth. Network failure must not stop a flight or lose local test results.

## 14. Mission control, controls, cameras, audio and presentation

The UI research is in [Mission Control, Controls, Cameras and Audio Research](STARSHIP_MISSION_CONTROL_AND_PRESENTATION_RESEARCH.md). All UI values derive from authoritative simulation state. A button must perform a real action or be clearly disabled. Warnings must explain the condition and its operational consequence. Cameras are independent from vehicle focus; cinematic automation must be interruptible. Audio and effects are event-driven, optional and scalable.

## 15. Lunar, Mars and deep-space roadmap

The beyond-Earth roadmap is included in [Orbital, Payload and Space Operations Research](STARSHIP_ORBITAL_PAYLOAD_OPERATIONS_RESEARCH.md). It is deliberately staged after Earth. Lunar and Mars environments require separate gravity, atmosphere, terrain, navigation and landing models. Moon has no atmosphere; Mars has a thin CO2 atmosphere with meaningful entry heating and substantial atmospheric uncertainty. Do not reuse Earth's atmosphere or Earth recovery assumptions.

## 16. Required research and implementation order

1. **Baseline and device gate:** verify current APK/branch and collect Galaxy A15 frame-time, memory, temperature, lifecycle and touch data.
2. **Ship flight completion:** integrate propulsion, mass, aero, guidance, TPS, fuel prediction, aborts and full flight tests.
3. **True Ship catch:** physics contacts, moving arms, measured loads, misses and aborts.
4. **Two-stage integration:** coupled stack, hot stage, independent guidance and two recovery trajectories.
5. **Runtime catalogue and route planner:** data loaders, vehicle preview, site compatibility and mission validation.
6. **Earth facilities and ground operations:** Starbase/Kennedy, launch systems, tank farm, service workflows and mobile assets.
7. **World object graph:** all persistent vehicles, facilities, payloads, orbital objects, maintenance, environment and missions.
8. **Payload/orbital baseline:** deployment, two-body propagation, tracking, rendezvous and docking.
9. **Damage and refurbishment:** inspection, repair, component swaps and return-to-service.
10. **Integrated application:** Kotlin/Godot architecture decision, mission-control UI, audio, accessibility, settings and credits.
11. **QA campaign:** 40–80 full flights, 15-specialist council, focused 10-test device suite and Galaxy A15 acceptance.
12. **Beyond Earth:** Moon/HLS, Mars, deep space after Earth gates.

## 17. Open technical decisions

- Final Godot renderer based on physical-device measurements.
- Final Kotlin-shell versus Godot-host integration architecture.
- Whether any real-time deformable structural model is justified after rigid-body validation.
- Which payload-bay/door configurations are supported by public evidence for each Ship generation.
- Exact orbital time-warp policy and numerical propagation method.
- How to represent vehicle write-off/replacement without a progression economy.
- Which real-world weather data source and licence will be used for optional historical weather scenarios.
- Whether additional devices are supported after the Galaxy A15 baseline.
- How user-created mods are sandboxed and validated without executing untrusted scripts.

## 18. Primary research references

- SpaceX, [Introducing Starship V3](https://www.spacex.com/updates/) — public V3/booster configuration changes, including three larger grid fins and integrated hot-stage architecture.
- NASA JSC, [Guidance, Navigation & Control](https://www.nasa.gov/reference/jsc-guidance-navigation-control-subsystems/) — mission trajectories, flight envelopes, ascent, orbital targeting, entry and navigation.
- NASA JSC, [Spaceflight Operations](https://www.nasa.gov/reference/jsc-spaceflight-operations/) — rendezvous, proximity operations, manual procedures and collision avoidance.
- NASA JSC, [Rendezvous, Proximity Operations & Docking](https://www.nasa.gov/reference/jsc-rendezvous-prox-ops-docking-subsystems/) — contact dynamics, mating interfaces, 6-DOF tests and human-in-the-loop simulation.
- NASA, [2026 ISAM State of Play](https://assets.science.nasa.gov/content/dam/science/missions/isam/ISAM_State_of_Play_2026.pdf) — distinctions among RPO, capture, docking, mating, servicing and refuelling.
- NASA SmallSat Institute, [Integration, Launch and Deployment](https://www.nasa.gov/smallsat-institute/sst-soa/integration-launch-and-deployment/) — payload integration and separation systems.
- NASA, [Architecture Standards](https://www.nasa.gov/architecture-standards/) — rendezvous and docking interface standard context.
- NASA JSC, [Thermal Protection Systems](https://www.nasa.gov/reference/jsc-thermal-protection-systems/) — TPS material testing, gaps, seals, attachments and thermal testing.
- NASA JSC, [Vibration & Shock](https://www.nasa.gov/reference/jsc-vibration-shock/) — structural load, fatigue, strain and vibration testing.
- NASA, [Conjunction Assessment Best Practices Handbook](https://www.nasa.gov/wp-content/uploads/2026/08/ca-handbook-volume1-nasa-sp-20205011318-rev2-vol1.pdf) — orbital collision avoidance.
- NASA, [Mars EDL atmospheric perspective](https://academic.oup.com/edited-volume/62111/chapter-abstract/549097909) — thin atmosphere and uncertainty in Mars entry.
- NASA, [2024 ACR white papers](https://www.nasa.gov/wp-content/uploads/2024/12/acr24-compiled-white-papers.pdf) — Moon/Mars EDL differences.
- Godot, [Large World Coordinates](https://docs.godotengine.org/en/stable/tutorials/physics/large_world_coordinates.html) — precision options and mobile performance caveat.
- Godot, [CPU Optimisation](https://docs.godotengine.org/en/stable/tutorials/performance/cpu_optimization.html) — physics-object budgets, simplified colliders and interpolation.
- Godot, [3D Performance Optimisation](https://docs.godotengine.org/en/stable/tutorials/performance/optimizing_3d_performance.html) — streaming, LOD and large-world strategies.

## 19. Research conclusion

The remaining features are researchable and architecturally compatible with the approved project. The largest risk is not missing ideas; it is attempting to build visual content and peripheral systems before the full physical loop, authoritative World state and Galaxy A15 performance envelope are stable. Work should follow the dependency order above, and every system must have a measurable acceptance gate.
