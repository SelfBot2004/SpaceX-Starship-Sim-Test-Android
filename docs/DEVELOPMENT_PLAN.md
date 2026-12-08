# Development Plan — Starship Flight Sandbox

**Revision:** 1.0  
**Date:** 7 December 2026  
**Status:** New direction / planning baseline  
**Engine:** Godot 4.x (retain current engine family; no migration approved)  
**Target:** Android first  
**Working branch:** `development`

## 1. Product definition

Build a focused, approachable spaceflight sandbox inspired by the development philosophy and gameplay loop of Spaceflight Simulator: modular vehicle construction, clear physics, rapid experimentation, staged flight and recoverable failures.

This is not a general-purpose Kerbal-style solar-system game. Its identity is Starship and Super Heavy: assembling the two-stage vehicle, launching it, hot-staging, flying the ship, performing atmospheric entry and landing, and recovering the booster.

**Presentation direction:** keep both simulation and rendering 2D. Use side-on sprite artwork, sprite sheets for axial roll and moving surface details, layered 2D backgrounds, parallax, particles, exhaust animation and camera pan/zoom. A separate 2D orbital/trajectory map displays the path. Do not introduce 3D models, 3D scenes or 3D physics.

## 2. V1 player loop

1. Select a Starship/Super Heavy configuration or open the compact vehicle builder.
2. Inspect stage, engine, propellant and payload settings.
3. Launch from the Starbase pad.
4. Control the vehicle manually, with stability assist or autopilot.
5. Execute hot staging and separate the two stages.
6. Fly the ship toward orbit or a mission target.
7. Perform deorbit/entry, belly-flop, flip and landing.
8. Fly the booster through boostback and return, then attempt a tower catch or divert to an ocean landing.
9. Review telemetry, vehicle condition and mission outcome; retry or modify the design.

The first playable milestone may use fixed, known-good vehicle presets before the complete builder is finished. Do not block a playable flight on a sophisticated editor.

## 3. V1 scope

### Core gameplay — keep
- Four independently persistent Earth-based Worlds, each with its own saved sandbox state. Starbase is the initial playable V1 location; maintain the full researched launch-location catalogue and release additional locations in phases.
- Starship and Super Heavy as separate, independently controlled stages.
- Compact modular vehicle configuration: tanks, engine clusters, nose/ship body, flaps/grid fins, interstage/hot-stage interface and payload.
- Per-stage dry mass, propellant mass, thrust, specific impulse, engine count and basic engine state.
- Dynamic total mass and centre of mass as fuel burns or hardware separates.
- Fixed-step 2D flight simulation with gravity, thrust, drag, lift, planar pitch torque, gimbal and atmospheric density.
- Independent axial-roll control represented by sprite-sheet animation; roll must not alter the planar trajectory or aerodynamic force model.
- Engine start, shutdown, throttle, gimbal and individual engine-out states at a gameplay-appropriate level.
- Staging, hot-staging event sequence and separation impulse.
- Manual control, stability assist and a small number of phase-specific autopilot modes.
- Basic two-body orbital prediction and a simple orbit/map view; no full 3D inclination simulation in V1.
- Starship entry, belly-flop, flap control, flip manoeuvre, landing burn and landing contact.
- Super Heavy boostback, entry, landing guidance and a meaningful tower-catch attempt; safe abort/divert must remain possible.
- Basic damage/failure events, inspection summary, flight recorder and scenario restart.
- Touch-first controls, readable telemetry, warnings and camera options.
- Save/load for vehicle designs and a small set of scenarios.

### Presentation — keep
- Detailed Starship/Super Heavy silhouettes and visible variant differences.
- 2D sprite shading, layered exhaust/smoke sprites, animated heating effects, parallax and camera shake used sparingly.
- Strictly 2D side-on, follow/chase and close-up/cinematic camera modes, plus a separate 2D orbital/trajectory map. Retain sprite-based 2.5D visual depth cues; do not add a 3D/free-orbit camera.
- Sprite-sheet vehicle rendering with frame-based cylindrical surface highlights to communicate axial roll while retaining a true 2D flight plane.
- Sprite-only visual asset policy for rockets, modular vehicle hardware, launch infrastructure, ground, ocean, sky, clouds, exhaust, smoke, heating, debris and motion effects. Reuse shared atlases rather than constructing scene objects from procedural geometry.
- Atlas-based vehicle assembly: nose, tank sections, engine bells, flaps, grid fins, landing hardware and payload details are independent sprite regions that can be layered and reused.
- Keep atlas dimensions bounded, reuse textures across instances, avoid per-frame texture creation, pool transient effects and use low-cost frame animation. Prefer a small number of shared atlases to many individual texture resources.
- Starbase launch-site set dressing sufficient to sell scale and the launch/recovery loop.
- Clear mission-control HUD with optional audio callouts.

### Explicitly out of V1
- Full 3D rigid-body flight and free camera orbital exploration.
- Full KSC/VAB recreation, Moon/Mars locations and interplanetary campaigns. Four persistent Earth-based Worlds are included in V1; non-Earth worlds remain later scope.
- Full unrestricted rocket construction with hundreds of parts.
- CFD, FEA, N-body gravity, full cryogenic feed-system dynamics, full thermodynamics, detailed slosh, real-time structural simulation or full fluid/ocean simulation.
- Volumetric 3D cloud simulation, complete ground logistics and full Mechazilla hydraulic modelling. Advanced dynamic weather is required in V1 as a bounded 2D weather/atmosphere system.
- Multiplayer, replay editor, mod marketplace, voice acting and large career progression.
- A bespoke physics engine or a replacement game engine.

## 4. Engineering strategy: code reuse first

Do not start by recreating every system. Audit existing open-source implementations, then selectively port small, proven subsystems into Godot/GDScript.

Priority order:
1. Vehicle configuration and staged mass accounting.
2. 2D rigid-body equations and fixed-step integration.
3. Atmospheric model and aerodynamic forces.
4. Orbital state and orbit prediction.
5. Guidance/autopilot state machine.
6. Telemetry/event recording.
7. Vehicle builder interaction and save format.
8. Re-entry/landing control and contact handling.

Use a clean implementation boundary: upstream code is a reference or a small licensed port, not a dependency on another game's runtime or a large foreign engine framework. Every reuse decision must pass the code-reuse gate in `docs/CODE_REUSE_AUDIT.md`.

## 5. Technical architecture

### Simulation
- One authoritative simulation state in SI units.
- Fixed timestep independent of render frame rate.
- 2D position, velocity, planar attitude and angular velocity for each active stage.
- A separate axial-roll visual state and rate, animated through discrete sprite-sheet frames; this is a presentation/control channel only and does not imply a third spatial physics axis.
- Forces applied at defined locations so thrust vectoring and aerodynamic torque can affect attitude.
- Mass properties recomputed from remaining propellant and attached components.
- A stage graph defines attachment, staging order, separation impulse and which stage owns each engine/tank.
- Physics calculations are isolated from Godot nodes and rendering.
- Use a stable, testable integrator; compare symplectic/semi-implicit Euler and RK4 on representative flight cases before selecting. Do not assume a more complex integrator is automatically better.

### Vehicle and content data
- JSON or Godot Resources for vehicle configurations, engine profiles, scenarios and tuning.
- Stable IDs, schema versions, SI units and evidence/provenance fields.
- Distinguish source-confirmed values, observed values, engineering estimates and game-tuned values.
- The preserved `data/` archive is input/reference material; validate and adapt it rather than blindly treating old runtime contracts as final.

### Rendering and UI
- Keep the simulation plane and 2D sprite renderer on the same explicit coordinate convention; visual effects must not feed back into physics.
- Render vehicle pose from simulation state; visuals must not drive flight physics.
- Use LOD, pooled particles and bounded effects.
- Touch controls are large, configurable and safe-area aware.
- HUD displays flight phase, altitude, velocity, dynamic pressure, acceleration, propellant, engine state, orbit data and warnings as relevant.

### Reliability
- Unit tests for mass, thrust, gravity, drag, orbit and staging.
- Deterministic scenario regression tests for ascent, staging, orbit, entry, landing and booster return.
- Failure cases must include engine-out, insufficient propellant, excessive attitude, bad staging and catch abort.
- Automated Godot headless checks before Android export.
- Physical-device acceptance on the Galaxy A15 class of device before release claims.

## 6. Delivery phases and exit gates

### Phase 0 — repository and reuse foundation
- Preserve the research archive.
- Replace old project documentation with this plan and the code-reuse register.
- Inspect upstream candidates and record exact commits, licences, reusable files and limitations.
- Create a minimal Godot project skeleton only after the architecture is agreed.
**Exit:** clean branch, preserved research, reproducible source/licence register, no legacy runtime dependency.

### Phase 1 — first playable flight body
- Minimal title/scenario entry.
- One Starship body, one engine group, gravity, thrust, drag, attitude and touch input.
- Fixed timestep, telemetry strip and restart.
**Exit:** launch, throttle, pitch and controlled powered flight in a repeatable test scenario.

### Phase 2 — modular vehicle and staging
- Vehicle configuration data, stage graph, mass/CoM accounting, engine groups and separation.
- Compact builder or configuration screen.
- Hot-staging sequence.
**Exit:** assembled two-stage stack launches and separates without state discontinuity or mass-accounting errors.

### Phase 3 — orbit and mission control
- Orbit prediction, apoapsis/periapsis display, orbital map and basic insertion/deorbit guidance.
- Flight recorder and scenario save/restart.
**Exit:** repeatable ascent to a stable, game-scale orbit and a controlled deorbit setup.

### Phase 4 — Starship entry and landing
- Atmospheric density, drag/lift, flap control, belly-flop attitude, flip and landing-burn logic.
- Landing gear/contact proxy and post-landing state.
**Exit:** at least one repeatable controlled landing profile with telemetry and failure diagnostics.

### Phase 5 — Super Heavy return and catch
- Booster-specific control profile, boostback, entry, landing guidance and tower-relative approach.
- Contact geometry, relative-speed limits, catch go/no-go, abort and ocean divert.
**Exit:** repeatable booster return with a valid catch attempt and a safe abort path.

### Phase 6 — Starbase, presentation and content
- An optimised initial Starbase scene, tower/pad/coastline, day/night, plume/smoke and 2D cinematic cameras; support four persistent Worlds, V1 dynamic weather and the phased launch-location catalogue.
- More vehicle variants, scenarios, engine failures and inspection content.
**Exit:** cohesive playable sandbox with all core loops accessible.

### Phase 7 — Android stabilisation and release
- Profile memory, thermal behaviour, frame time, loading and input on target hardware.
- 720p baseline, stable 30 FPS floor, 60 FPS optimisation target.
- Automated regression, Android export, install and real-device smoke test.
**Exit:** release candidate with documented test results, known limitations and attribution notices.

## 7. Acceptance principles

- A complete, small flight loop beats a large collection of disconnected systems.
- A catch may be aborted; player-visible safety logic must not force a bad recovery.
- Fuel burn changes mass and centre of mass.
- Engine command, ignition and stable thrust are distinct states.
- Staging is a physical event, not a visual animation alone.
- Landing and post-landing safing are separate outcomes.
- Every telemetry value is either calculated from simulation state or explicitly labelled as illustrative.
- Performance claims require device measurements.

## 8. Immediate next tasks

1. Complete the code-reuse audit of the MIT 2D rocket simulator, Godot 4.7 Astrarium, SFSim, Human Space Program and relevant SFS mods.
2. Choose the minimum set of algorithms to port; do not import a whole game.
3. Define the new simulation-state schema and 2D coordinate conventions.
4. Build the Phase 1 vertical slice before expanding the builder or world.
5. Run a short, deterministic flight regression suite after each physics change.

## 9. Scope decision log

This plan supersedes the old 3D simulator roadmap on this branch. The previous implementation and planning history remain on legacy branches and in Git history for recovery. The research archive is intentionally retained for future projects and for validating Starship-specific behaviour.


## 10. Confirmed code-reuse starting candidates

The initial source audit identifies two especially useful MIT projects for the first vertical slice:

- `stevederico/starship-sim`: best fit for a simple Starship-specific 2D phase loop. Its pure TypeScript modules separate ascent, orbit and booster catch from rendering and include deterministic tests. Port selected structures/equations to GDScript; replace its simplified atmosphere, vehicle constants and recovery assumptions with our researched configuration.
- `donutTheJedi/Rocket-Launch-Simulation`: useful for the configurable vehicle schema, orbital calculations and atmosphere model. Port only tested functions and builder-data patterns.

Two further MIT projects are reference sources rather than first-pass dependencies:
- `wjacobs20301/Starship-Simulator`: detailed Starship-specific 6-DOF engine, vehicle, sequencing, return and re-entry systems. Use it to validate later design decisions, not as the V1 architecture.
- `DionisMuzenitov/starship-catch-sim`: robust catch outcome classification, tower collision concepts, cascaded PID and test methodology. Keep its 6-DOF/MPC/RL complexity out of V1.

The audit is recorded in `docs/CODE_REUSE_AUDIT.md`. No upstream source has been integrated yet. Every port must preserve its upstream licence notice and be independently tested. The initial target is a minimal GDScript vertical slice, not a TypeScript/React port of an entire browser game.

## 11. Implementation bias

If an upstream implementation is already close to the required behaviour and has a compatible permissive licence, port it instead of rewriting it. If its framework, complexity or licence creates more work than it saves, study the algorithm and implement a smaller independent version. Do not add 6-DOF, MPC, machine learning, large world streaming or high-end rendering simply because a reference project contains them.


## 12. Android application and QA foundation

The repository now has a minimal Godot 4.4.1 application shell and Android arm64 debug export preset. The application ID is `com.selfbot2004.starshipflightsandbox`, display name is `Starship Flight Sandbox`, and the initial version is `0.1.0 (1)`. The shell includes a startup scene, bootstrap script and local JSONL diagnostics. The application shell is now connected to an interactive 2D flight console and a modular GDScript simulation layer covering powered flight, staged vehicle state, autopilot, editable flight plans, orbital guidance, entry/landing guidance and booster return guidance. These systems are implementation claims only until the automated suite executes successfully; no Android device validation is claimed.

A GitHub Actions workflow validates project/QA files, imports the Godot project, runs a headless startup smoke test and attempts an Android debug APK export. The workflow has not yet been run on GitHub, so export success is not claimed.

The QA foundation carries forward the prior system:
- 15 specialist AI review personas with evidence-linked findings, confidence, reproduction steps and severity-ranked recommendations. They are not represented as 15 human testers.
- 40–80 complete deterministic/seeded flight campaigns across vehicle, propulsion, aero/control, environment, guidance, mission and persistence dimensions. Unit tests do not count as flights.
- Local-first structured logs and run reports with build SHA, app/model version, scenario, seed, vehicle configuration, telemetry and event journal.
- The 10-test physical Galaxy A15 acceptance suite, recorded separately from CI and emulator checks.
- Optional Cloudflare reporting to the existing D1 `debugtest` database and R2 `appdebugtest` bucket. Cloud ingestion is not configured or claimed live in this scaffold; local evidence remains authoritative.

Current QA status: bootstrap smoke test is implemented but not yet executed; complete-flight campaign is BLOCKED until the new simulation runner exists; all physical-device tests are NOT RUN. See `qa/README.md` and `qa/DEVICE_ACCEPTANCE.md`.


## 13. Execution game plan — implementation order

This is the active task order. Work top-to-bottom; each milestone must leave the project runnable and add automated evidence.

### Gate A — make the scaffold genuinely buildable
1. Run GitHub Actions and fix project/config/import/export issues until a debug APK artifact is produced.
2. Validate the main scene and diagnostics autoload in headless Godot.
3. Confirm export template, Android SDK/JDK setup and package identity. Keep signing credentials out of Git.
4. Record actual workflow URL, commit SHA and artifact SHA.
Exit: CI green, headless smoke green, debug APK exported. This does not mean the APK has been installed on a phone.

### Gate B — define the simulation contract
1. Define versioned SimulationState, VehicleDefinition, StageDefinition, EngineDefinition, ScenarioDefinition and FlightEvent contracts.
2. Fix coordinate convention, SI units, gravity direction, attitude sign, timestep, integration order and deterministic seed handling.
3. Add schema validation and a sample Starship/Super Heavy preset using evidence-tagged preserved data.
4. Build a pure simulation runner that advances without rendering/UI and emits telemetry/events.
Exit: schema tests pass; deterministic replay matches within declared tolerances.

### Gate C — first playable Starship flight
1. Adapt the simplest relevant ascent model from stevederico/starship-sim into GDScript, preserving MIT attribution and documenting changed assumptions.
2. Implement mass, gravity, thrust, throttle, fuel consumption, atmospheric density, drag and pitch control in SI units.
3. Add fixed-step runner, scenario seed, telemetry/event recorder and restart.
4. Add manual touch input and basic stability assist; use a temporary 2D sprite placeholder vehicle if necessary.
5. Add regression scenarios for pad ignition, liftoff, throttle, pitch, fuel depletion, engine-out and deterministic repeat.
Exit: repeatable player-controlled powered ascent; critical values logged; physics runner independent of UI.

### Gate D — two-stage vehicle and hot staging
1. Add stage graph and component mass accounting; fuel burn updates total mass and centre of mass.
2. Add separate engine groups and stage-specific control authority.
3. Implement hot-staging sequence, ignition/command/thrust states and separation impulse.
4. Test premature separation, failed ignition, asymmetric thrust and insufficient propellant.
5. Add preset selector first; only then build a compact editable vehicle configuration screen.
Exit: repeatable full-stack launch and staging with mass/momentum continuity within declared model tolerances.

### Gate E — orbital gameplay
1. Add two-body orbital state, apoapsis/periapsis and stable-orbit classification.
2. Add insertion/deorbit target guidance and a simple orbital map.
3. Validate against independent reference cases and preserved research; label approximations.
Exit: repeatable insertion into a target orbit and controlled deorbit setup.

### Gate F — Starship return and landing
1. Add entry interface, atmospheric drag/lift and dynamic-pressure telemetry.
2. Add belly-flop attitude, flap authority, stability assist and energy management.
3. Add flip trigger, landing burn, throttle envelope and touchdown/contact criteria.
4. Test nominal, crosswind, low-propellant, engine-out and unstable-entry cases.
Exit: repeatable successful landing and diagnostically useful failure cases.

### Gate G — Super Heavy recovery and tower catch
1. Add booster return state machine: boostback, entry, landing guidance and terminal approach.
2. Add tower-relative geometry/velocity, catch go/no-go envelope and contact outcome classification.
3. Add abort/divert and ocean landing; unsafe catch conditions must not be forced into success.
4. Use catch-sim as a reference for outcome classification and controller tests, not as a wholesale 6-DOF dependency.
Exit: reproducible booster recovery with successful catch, safe abort and divert outcomes.

### Gate H — Starbase, content and presentation
1. Build one optimised Starbase environment and simplified launch/catch tower.
2. Add vehicle inspection, scenario selection, telemetry panels, event log, warnings and camera options.
3. Add selected vehicle variants and mission presets after core loops are stable.
4. Add art, particles, audio and polish only after performance budgets are measured.
Exit: cohesive sandbox with launch, ship-return and booster-recovery loops accessible.

### Gate I — QA campaign and release candidate
1. Implement a campaign runner executing real scenarios headlessly, recording seeds/build/model versions, telemetry, events, outcomes and evidence.
2. Run an initial 10-flight smoke campaign, fix defects, then scale to 40–80 complete flights using regression and randomized seeds.
3. Have all 15 specialist review personas inspect the same candidate build/evidence; consolidate duplicates and block release on unresolved critical/high issues.
4. Run the 10 physical-device acceptance tests on the Galaxy A15; capture APK SHA, install result, frame-time, memory, temperature and logs.
5. Validate offline persistence and diagnostic export. Add optional Cloudflare upload only after local reporting is proven; test auth, D1/R2 reads/writes, retries and conflicts.
6. Produce release notes, known limitations, attribution inventory and signed release APK through secure signing.
Exit: documented green regression campaign, required device tests passed or explicitly waived, no critical/high blockers, verified release artifact and licence notices.

### Work discipline
- One small, reviewable change set per task; stay on development until explicit merge approval.
- Never delete the preserved research archive or import entire upstream game frameworks.
- Do not build the full UI before the state contract exists; temporary debug controls are acceptable.
- Every new physics behaviour gets at least one nominal and one failure regression case.
- Record upstream repository, commit SHA, file path, licence, copyright notice and modifications for every code port.
- QA findings create proposals and regression cases; they do not silently auto-edit or merge code.
- If a gate fails, fix it before expanding scope. Never report a feature/build/flight/upload/device test complete without evidence.

### Current execution position
- Repository cleanup and research retention: completed.
- Android application and QA scaffold: committed; CI result still requires verification.
- Initial code-reuse candidate audit: completed; exact source commits and file-level records must be pinned before copying code.
- Simulation state contract: not started.
- Flight physics and playable gameplay: not started.
- Automated flight campaign: blocked until simulation scenarios exist.
- Physical-device acceptance: not run until a suitable APK and playable systems exist.

**Immediate next task: Gate A.** Verify the scaffold can export a CI APK. Then proceed to Gate B and Gate C without building the full editor or environment prematurely.


## 13. Live implementation ledger — 7 December 2026

This ledger records code that has been added to the rewrite branch; it does not mark a gate passed until CI and scenario evidence support it.

| Work item | Repository state | Gate |
|---|---|---|
| Godot Android shell, startup scene and diagnostics | Implemented | Phase 0 / CI pending |
| Deterministic SI flight helper functions | Implemented | Phase 1 / CI pending |
| 2D flight body with thrust, gravity, drag, propellant burn and telemetry | Implemented | Phase 1 / CI pending |
| Interactive prototype console with throttle, pitch, reset and telemetry | Implemented | Phase 1 / device validation pending |
| Gravity-turn autopilot and manual override | Implemented | Phase 1 / CI pending |
| Editable versioned flight-plan sequence with JSON save/load | Implemented | Phase 1 / CI pending |
| Integrated plan execution and bounded telemetry history | Implemented | Phase 1 / CI pending |
| Data-driven booster/ship stage definitions and stack mass accounting | Implemented | Phase 2 / CI pending |
| Upper-stage pre-ignition and hot-stage separation event | Implemented | Phase 2 / CI pending |
| Automated execution and staging test suites | Added to CI workflow | Awaiting GitHub Actions execution |

### Known limitations of this first implementation pass

- The atmosphere is a simple exponential approximation and aerodynamic lift, torque, gimbal dynamics and wind-field modelling are not yet implemented.
- The console is a functional engineering prototype, not the final visual flight interface.
- Stage configuration defaults are explicitly prototype placeholders; use the preserved research/configuration archive for evidence-tagged values before realism claims.
- Stage separation now creates a separate ballistic booster body and continues the ship as the active body; booster guidance and recovery are still pending.
- Flight plans execute ascent, staging events, orbital insertion guidance and landing-burn actions. Full inertial orbital propagation, atmospheric entry/flip control and booster recovery remain to be implemented.
- No complete flight campaign, successful APK export or physical-device acceptance is claimed until the relevant CI/device evidence exists.


### Additional implementation pass — orbital mechanics

- Added a planar two-body orbital utility module with energy, angular momentum, eccentricity, semi-major axis, apsides, circular velocity and vis-viva calculations.
- Added a dedicated orbital regression suite and wired it into GitHub Actions.
- Corrected the final-propellant-timestep thrust calculation so the simulation does not apply a full timestep of thrust after propellant runs out.
- These additions advance the analytical part of Phase 3, but do not yet constitute an integrated orbital flight mode or complete orbit insertion guidance.


### Additional implementation pass — integrated vehicle and recovery controllers

- Coupled the active flight body to the stage stack so attached dry mass and propellant mass are included in vehicle mass.
- Limited propellant feed to the active stage tank; upper-stage propellant remains isolated during booster burn.
- Stage separation now creates an independently simulated ballistic booster body while the ship continues as the active flight body.
- Added a powered-descent controller and integrated `LANDING_BURN` / `LANDING_GUIDANCE_OFF` flight-plan actions.
- Added planar circular-orbit insertion guidance and the `ORBITAL_INSERTION` flight-plan action. This remains a local tangent-plane approximation, not full inertial orbital propagation.
- Added phased booster boostback/entry/landing/terminal guidance, catch-envelope telemetry and a `BOOSTER_RECOVERY` flight-plan action. Tower contact physics, grid-fin aerodynamics and engine relight constraints remain outstanding.
- Added dedicated landing, orbital guidance and booster recovery regression scripts to CI. All suites remain pending actual runner execution.


### Current phase status — 7 December 2026

- **Foundation:** Android project scaffold, diagnostics, export configuration and QA workflow are present. Export is still unverified because GitHub Actions jobs remain queued.
- **Playable flight slice:** 2D ascent physics, manual throttle/pitch, gravity-turn autopilot, telemetry and a temporary on-screen flight console are implemented.
- **Flight plans:** versioned plan data, JSON save/load, first-step altitude editing in the app and sequential execution are implemented.
- **Vehicle stack:** booster/ship stage graph, active-stage propellant isolation, hot-staging event and detached ballistic booster body are implemented.
- **Orbital:** analytical two-body utilities and a local-tangent circular insertion controller are implemented; full inertial orbit propagation remains open.
- **Ship landing:** prototype vertical powered-descent controller is implemented; aerodynamic entry, belly-flop, flip and landing site contact are open.
- **Booster recovery:** simplified boostback/entry/landing guidance and catch-envelope detection are implemented; grid-fin forces, engine relight, tower geometry and physical catch contact are open.
- **QA:** startup, physics, execution, staging, orbit, landing, orbital guidance and booster guidance suites are configured in CI. None are marked passed until Actions executes them.


### Additional implementation pass — atmospheric entry

- Added angle-of-attack calculation, bounded lift coefficient and aerodynamic lift force to the flight body, in addition to drag.
- Added entry/belly-flop/flip/landing-burn/touchdown sequencing and a configurable faster attitude slew during the flip.
- Added dedicated aerodynamic and entry-guidance regression scripts to CI.
- This is still a 2D prototype: no grid-fin/flap force maps, thermal protection model, structural loads, 6-DOF attitude dynamics or validated entry corridor are claimed.


### Flight console and default mission update

- The default saved-plan template now runs vertical ascent, gravity turn, local-tangent orbital insertion to a configurable target altitude, then engine cutoff.
- The Android console now exposes a selectable plan-step index, target-altitude editing, JSON save/load and run controls.
- Live telemetry now includes active stage and angle of attack in addition to time, altitude, speed, fuel, and dynamic pressure.
- Added an execution regression case for a plan advancing from a triggered ascent step into terminal cutoff.

### Additional implementation pass — engine-out and thrust-vector control

- Added per-engine failure state to each vehicle stage, including validation of engine indices, recovery/reset support and JSON persistence.
- Stage thrust now derates according to the surviving engine fraction rather than continuing to use the nominal cluster rating after an engine failure.
- Added a configurable stage gimbal travel limit and a clamped gimbal command. The flight body now applies thrust along the attitude-plus-gimbal direction.
- Integrated available engine thrust and gimbal command into the active-stage simulation and exposed active engine count, failure count and gimbal position in telemetry.
- Added dedicated regression coverage for engine failure, thrust derating, serialization, gimbal limits and lateral thrust response. CI is configured to run it; execution remains pending.
- This is a first-order cluster model: engine locations, individual ignition sequencing, asymmetric thrust torque, actuator dynamics and per-engine throttle are not yet modelled.

### Additional implementation pass — campaign telemetry contract

- Extended each flight sample with JSON-safe position, velocity and acceleration vectors, attitude in degrees, angular rate in degrees per second, throttle and gimbal telemetry.
- Added active engine-state snapshots, commanded controls and per-sample event codes to simulator telemetry.
- Added an event cursor so the simulator emits newly recorded stack events once rather than repeating the entire event journal on every frame.
- Added regression assertions for the campaign telemetry fields and engine-failure event reporting.
- The schema is now better aligned with the flight campaign matrix, but a full scenario runner, complete mission event coverage and 40–80 end-to-end flights are still outstanding.

### Playable mission and flight visualisation pass

- Replaced the placeholder startup panel with a live 2D flight view and an interactive flight console.
- Added manual throttle, pitch and gimbal inputs; ignition, autopilot, hot-staging, separation, engine-out injection, ship entry and booster-return actions; selectable simulation time warp; and live flight telemetry.
- Restored editable flight-plan controls, plan save/load and full flight snapshot save/restore, including vehicle state, stage stack, detached booster, guidance phases and telemetry history.
- Added a curved-Earth local tangent/radial flight frame with centripetal acceleration. Circular velocity now balances radial gravity in the simulation model; orbital telemetry is converted into an inertial Earth-centred state and reports specific energy, angular momentum and apsides.
- Updated orbital insertion, booster recovery and powered descent guidance to account for curvature. Ship return now includes an automated retrograde deorbit burn, entry sequencing, lateral landing correction and a horizontal-speed touchdown gate.
- Expanded the default mission plan to include ascent, upper-stage pre-ignition, stage separation, orbital insertion, ship return and engine cutoff.
- Added regression tests for circular-orbit balance, orbital telemetry, deorbit commands, landing lateral braking, touchdown safety and save/restore. Added an end-to-end launch-to-landing acceptance test to CI.
- All new runtime and end-to-end tests remain unverified until a Godot CI runner executes them. The orbital and atmospheric models are still simplified 2D approximations; no physical Mechazilla contact/catch is implemented.

### Full-mission integration follow-up

- Added a non-blocking booster-return start step immediately after stage separation, allowing Super Heavy recovery guidance to run concurrently while Starship continues orbital insertion and return.
- Added mission event records for orbital guidance engagement/completion, booster recovery engagement/catch-envelope arrival, ship entry engagement, touchdown and engine cutoff.
- Improved booster terminal braking so its vertical-speed target approaches the catch envelope at low sink rate.
- Added selectable pause/resume and clarified the full mission controls in the playtest guide.
- The end-to-end acceptance test now tracks orbital insertion, entry guidance, booster recovery engagement and safe ship touchdown. CI is still queued, so these are implementation targets rather than passed results.


### Additional implementation pass — strict 2D sprite presentation and axial roll

- Locked the presentation direction to 2D rendering as well as 2D physics: no 3D vehicle models, 3D scenes or 3D physics are in scope.
- Added a 16-frame SVG sprite atlas for Starship and Super Heavy. Surface bands and heat-shield visibility shift between frames to suggest a cylindrical vehicle rotating around its long axis.
- Added independent axial-roll angle/rate state, rate-limited roll control, telemetry and save/restore support. Axial roll is explicitly visual-only and does not modify the planar trajectory or aerodynamic model.
- Added a manual touch slider for axial roll and a HUD readout of pitch and roll.
- Replaced polygon-only vehicle silhouettes with sprite-sheet rendering, added animated 2D exhaust layers, altitude-aware sprite scaling and a local 2D trajectory-history inset.
- Added regression checks for commanded roll, unchanged planar position/velocity and roll save/restore. These tests remain pending CI execution.


### Additional implementation pass — sprite-only world and vehicle assets

- Added a 1024×512 world/effects atlas for launch pad, tower sections, catch hardware, ground/ocean tiles, clouds, exhaust, smoke, heating flashes, stars, splash and debris silhouettes.
- Added a 512×256 modular vehicle-parts atlas for reusable rocket components and layered engine/flap/grid-fin details.
- Added a 512×512 sky background texture and integrated sprite-based sky, parallax clouds, terrain tiles, water, launch infrastructure and motion streaks in the 2D renderer.
- Replaced polygon exhaust with atlas-based flame sprites and layered modular vehicle hardware over the vehicle roll frames.
- Added headless sprite-import and atlas-dimension QA, wired into Android CI.
- Visuals remain 2D textures and sprite regions; no 3D meshes, 3D lighting or 3D scene nodes are required. The HUD remains native UI for legibility and touch input.


## 2.5D sprite visual production

The visual implementation is governed by [`SPRITE_2_5D_VISUAL_SYSTEM_SPEC.md`](SPRITE_2_5D_VISUAL_SYSTEM_SPEC.md). The target is sprite-only 2.5D: multiple directional vehicle views, layered articulated components, axial-roll sheets, material-specific albedo/normal/roughness/metallic channels, view-dependent highlights, contact shadows and camera-aware sprite selection. This is not a 3D renderer and must not introduce 3D nodes, meshes, cameras or physics.

All visual assets must be variant-specific and traceable to the preserved research archive. Record evidence class, source, capture date, dimensions/confidence and licence status. Do not redistribute reference-only photographs or derive shipped textures from them without verified rights. The current repository contains URL registers rather than a checked-in photographic image library; the existing generic SVG atlases are blockout art, not final accurate vehicle artwork.

Production gates: directional silhouette comparison; material-channel inspection under multiple lighting conditions; articulation/pivot validation; generation-leak tests; flight-stage screenshot review; automated asset import and runtime tests; and sustained Android device profiling. Device FPS and final visual accuracy remain unverified until those gates pass.


### Additional implementation pass — dual Starbase catch towers

- Added two visually distinct tower/pad sprite kits: historic Pad 1 / Tower 1 and updated Pad 2 / Tower 2. Both have visible paired chopstick catch arms, separate launch-mount sprites and separate tower silhouettes.
- Added the two-tower catch registry. Either tower can be selected for either Starship Ship or Super Heavy Booster; each has independent availability and its own target downrange coordinate.
- Added catch-envelope validation for horizontal alignment, vertical catch height, relative speed and vehicle attitude. A valid booster catch now freezes the detached booster and records a tower-specific event; the ship has an equivalent explicit catch-attempt entry point for its return guidance.
- Added QA covering both tower IDs, both vehicle types, successful and rejected catch envelopes, tower availability and simulator catch outcomes.
- Wired the dual-tower asset import and catch tests into Android CI.
- The current tower art is a distinct first-pass sprite kit, not final reference-calibrated geometry. The catch envelope is a simplified 2D model; detailed chopstick carriage motion, contact-pad compliance, load distribution, interlocks and pad-specific collision geometry remain open.

### Task ledger update — 7 December 2026

**Completed in code (CI execution still pending):**
- [x] Keep the game and physics strictly 2D while using sprite-based 2.5D depth cues.
- [x] Add a first-pass normal/specular material pipeline for vehicle sprites.
- [x] Keep axial-roll rendering separate from planar trajectory physics.
- [x] Add separate Pad 1/Tower 1 and Pad 2/Tower 2 sprite identities.
- [x] Show paired catch arms on both towers.
- [x] Define both towers as capable of catching either Starship Ship or Super Heavy Booster.
- [x] Add tower selection, availability and catch-envelope validation.
- [x] Add automated coverage for both towers and both vehicle stages.
- [x] Save and restore tower availability, selected return towers and caught-stage state in flight snapshots.
- [x] Add the dual-tower import and catch tests to CI.

**Still open (do not mark complete):**
- [ ] Calibrate both tower silhouettes, chopstick proportions and Pad 1/Pad 2 launch mounts against dated reference images.
- [ ] Animate tower carriage travel, arm deployment, closure, contact pads and post-catch lowering using a shared tower controller.
- [ ] Add pad-specific collision proxies and contact/load limits to the catch model.
- [ ] Add Starship return guidance that targets either tower and automatically attempts a ship catch.
- [ ] Complete generation-specific Starship/Super Heavy/Raptor sprite views and their material channels.
- [ ] Finish the Starbase environment kit and validate it at flight camera distances.
- [ ] Run Godot import, startup, full QA and Android debug export successfully.
- [ ] Install and profile on the Galaxy A15; verify frame pacing, memory and thermal performance.

- [x] Add separate player-facing selectors for the Ship and Booster return towers to the flight console.
- [x] Add a manual Ship tower-catch attempt action with visible acceptance/rejection status.


## Modular content and future expansion packs

The base game owns physics, guidance contracts, flight planning, rendering, UI, save/load and diagnostics. Vehicles, launch pads, mission profiles and supported feature definitions are versioned content packs. The first implementation is documented in [MODULAR_CONTENT_AND_MOD_API.md](MODULAR_CONTENT_AND_MOD_API.md).

- [x] Add a data-only content pack registry with pack/API/schema versions and namespaced IDs.
- [x] Load the built-in base catalogue as an independent pack.
- [x] Define the Starship + Super Heavy rocket and Pad 1/Pad 2 launch sites as data.
- [x] Validate rocket/pad compatibility and feature dependencies/conflicts.
- [x] Isolate malformed, duplicate, conflicting or unsupported packs instead of failing the base catalogue.
- [x] Reject executable scripts, autoloads, native libraries and scene overrides from data packs.
- [x] Add rocket, launch-pad and mission-feature-profile selection to the flight planner.
- [x] Apply selected stage definitions and launch-site settings to the simulator.
- [x] Persist selected content IDs and enabled feature IDs in flight snapshots.
- [x] Add registry/loadout QA to Android CI.
- [ ] Verify external user-pack discovery and failure isolation on Android.
- [ ] Add missing-pack save recovery and content migration UI.
- [ ] Add pack-owned sprite/material asset loading with resource and memory budgets.
- [ ] Define and test a restricted extension API before allowing new executable feature logic.
- [ ] Add a user-facing content manager/installer only after the pack contract stabilises.

**Scope guard:** no DLC or third-party mods are being authored now. This phase creates the base-game interfaces and data contracts only.


## Future rocket-family data scaffolds

- [x] Reserve separate vehicle-family directories for Saturn V, Falcon 9, Falcon Heavy, Titan II GLV (Gemini), Soyuz, N1, New Glenn, New Shepard, Neutron and Electron.
- [x] Add dedicated definition, variant, sprite, reference and flight-profile subfolders for each family.
- [x] Document family-specific data separation and evidence requirements.
- [x] Keep all new families out of the runtime content registry until their definitions and compatibility data are validated.
- [ ] Research and implement each vehicle as its own data-only content pack when scheduled.
- [ ] Add any related spacecraft, payloads and HASTE as separate content items rather than conflating them with launch vehicles.

These are empty development scaffolds only. No new rocket is currently selectable or simulated.


## Expanded rocket-family scaffold set — 7 December 2026

The vehicle archive now has family-level documentation scaffolds for the requested expansion set. Existing variant-specific scaffolds are preserved and referenced from the appropriate family index; no existing vehicle folders were overwritten or moved.

- [x] Add Atlas family scaffold (including Atlas V lineage).
- [x] Add Saturn family scaffold and link existing Saturn V scaffold.
- [x] Add Falcon family scaffold and link existing Falcon 9 and Falcon Heavy scaffolds.
- [x] Add Delta family scaffold.
- [x] Add Titan family scaffold and link existing Gemini Titan II GLV scaffold.
- [x] Add Ariane family scaffold.
- [x] Add R-7 family scaffold with lineage cross-references.
- [x] Add Proton family scaffold.
- [x] Add Energia family scaffold.
- [x] Add Long March / Chang Zheng family scaffold.
- [x] Add Kosmos family scaffold.
- [x] Add Vostok family scaffold.
- [x] Add Vulcan family scaffold.
- [x] Add Firefly Alpha family scaffold.
- [x] Add Terran family scaffold.
- [x] Add Starship family research scaffold without duplicating the base runtime pack.
- [x] Add Space Launch System family scaffold.
- [x] Add Thor family scaffold with Delta lineage cross-reference.
- [x] Add Redstone family scaffold.
- [x] Add standard definition, variants, sprites, references and flight-profile README placeholders to each family.
- [x] Update the vehicle-family index and preserved research-data index.
- [x] Keep all new family scaffolds outside the runtime content registry and flight planner.

**Boundary:** these are directory structures and documentation placeholders only. No vehicle physics, flight guidance, sprite artwork, runtime content definitions, selectable catalogue entries or validation claims have been added. Research, asset production, variant implementation and runtime registration remain future work.


## 14. Family-bound flight profile foundation — 8 December 2026

A first-pass FlightProfileCatalog now defines mission phase templates by vehicle family and requires an exact registered variant ID before resolving an executable plan. This prevents a plan designed for one family from being silently assigned to another.

- [x] Add family-owned plan IDs and mission phase sequences for Starship, Saturn, Falcon, Titan, Soyuz/R-7, N1, New Shepard, New Glenn, Electron, HASTE and Neutron.
- [x] Add exact family + variant binding to the resolver.
- [x] Reject unknown families, mismatched plan families and unregistered variants.
- [x] Mark unimplemented families as reference-only so their plans cannot be mistaken for working autopilots.
- [x] Add focused QA for cross-family rejection and Starship prototype resolution.
- [ ] Add the remaining researched families (Atlas, Delta, Ariane, Proton, Energia, Long March, Kosmos, Vostok, Vulcan, Firefly Alpha, Terran, SLS, Thor and Redstone).
- [ ] Connect the resolver to the vehicle selector and pre-launch flight planner.
- [ ] Replace generic family phase labels with variant-specific, evidence-linked sequences and verified target values.
- [ ] Implement and validate each family's distinct propulsion, staging, guidance and recovery model before changing its profile from reference-only.
- [ ] Add this test to the GitHub Actions test matrix and record a successful run.

**Important:** this catalogue is a planning/compatibility foundation, not proof that the listed vehicles are selectable or simulated. Only the existing Starship/Super Heavy content definition is registered in the current base pack. The other families remain reference-only until their variant data and dynamics are implemented and tested.


## 15. Autopilot / manual-control coordination — 8 December 2026

- [x] Keep the flight plan and active guidance engaged during ordinary manual slider input.
- [x] Mix manual throttle as a per-axis setpoint without disabling attitude guidance.
- [x] Apply manual pitch as additive trim on top of guidance output; preserve vehicle attitude-rate limits.
- [x] Keep axial roll and engine gimbal as independent manual channels.
- [x] Add an AUTO INPUTS action to release latched manual throttle and pitch trim.
- [x] Allow standalone autopilot operation without requiring a running flight plan.
- [x] Bind gravity-turn altitude, target pitch, throttle limit and turn-shape exponent to the active flight-plan step.
- [x] Persist autopilot target parameters in flight snapshots and validate plan input ranges.
- [x] Keep mission guidance alive through manual staging and reconcile already-completed staging steps.
- [x] Add regression coverage for manual/autopilot coexistence, data binding and standalone operation.
- [ ] Execute the expanded Godot QA suite in CI and confirm a green run.
- [ ] Perform device validation on the Galaxy A15 for manual input, release-to-guidance, stage separation and the full Starship flight sequence.

See `docs/AUTOPILOT_MANUAL_CONTROL_MIXING.md` for the control contract and channel precedence. CI/device validation remains outstanding; source changes are not evidence of a successful flight.

## 13. User-approved scope reconciliation — 8 December 2026

This section records explicit user decisions resolving conflicts found during a cross-chat audit. It is authoritative over contradictory earlier scope statements in this plan. Historical decisions remain visible for context; do not silently revert these resolutions.

### V1 product requirements

1. **Four persistent Worlds:** V1 must provide four independently persistent Earth-based sandbox Worlds/save states. Each retains its own state. This is not a career mode, replay system or a set of different planets.
2. **Launch locations:** retain the full researched launch-location catalogue in project data and UI models. Release locations in phases. Starbase is the initial playable site; do not delete other researched locations because they are not in the first release.
3. **Strict 2D presentation:** simulation, camera and orbital/trajectory map remain strictly 2D. Use sprite-based vehicles and 2D camera modes. Retain the already specified sprite-based 2.5D visual depth cues (layered sprites, directional views, axial-roll sheets and material shading); these are not 3D scenes, meshes, cameras or physics. No 360-degree free camera. The earlier 360-degree orbital-camera idea is superseded by this explicit 2D-camera decision.
4. **Advanced dynamic weather:** weather is required in V1, not deferred. Implement a mobile-bounded, time-varying 2D weather model with wind/gust fields, atmospheric and visibility conditions, moving cloud/weather layers and launch/recovery constraints. Weather must affect relevant flight, aerodynamic and recovery calculations, not be visual-only. Full CFD, real-time ocean fluid simulation and volumetric 3D cloud rendering remain out of scope unless separately approved.

### Vehicle research and data requirements

- Maintain a complete vehicle/family/variant catalogue. Ten priority research families are Saturn V, Falcon 9, Falcon Heavy, Titan II GLV, Soyuz, N1, New Glenn, New Shepard, Neutron and Electron. This is a priority research set, not a cap on the catalogue.
- For each variant, build a sourced technical dossier covering geometry/dimensions, dry and loaded mass, propellant, engine configuration, thrust, specific impulse, staging, performance, mission use, recovery and known failures/history where reliable public evidence exists.
- Every numeric datum must carry provenance and evidence classification: manufacturer/agency confirmed, independently documented, observed, derived estimate, game-tuned or unknown. Preserve raw research and cite source dates/URLs.
- Digitise historical flight telemetry time-series where reliable source material is available; preserve source units, timestamps, transformations and uncertainty. Do not fabricate missing samples.
- Previously mentioned totals such as 41 variants and 67 mission profiles are audit targets only until reconciled against repository data, schema validation and actual runtime registration. Do not report them as verified counts without that audit.

### Simulation, missions and controls

- Maintain fixed-step, deterministic 2D physics in SI units. Keep visual axial roll separate from planar trajectory and aerodynamics.
- Track engine ignition, shutdown, throttle, gimbal, restart limits, fuel consumption, engine-out behaviour and reliability as distinct systems.
- Variant-specific flight plans and autopilot modes must be bound to compatible vehicle/stage configurations. Flight planning and live execution must share physics/guidance assumptions and account for stage state and propellant feasibility.
- Manual flight must remain viable; autopilot and stability assistance must be fully toggleable, with live manual/automatic handoff.
- Mission coverage must be vehicle-appropriate: launch/ascent, staging, orbit insertion, restart, rendezvous where applicable, translunar injection, entry, landing and recovery. Saturn V and Apollo spacecraft are separate systems; Saturn V is expendable and Apollo Command Module parachute recovery belongs to the spacecraft.
- Model failures including engine-out/failed ignition, staging faults, guidance faults, propellant shortfall and recovery failures. Keep recovery modes vehicle-specific and parachute parameters sourced.

### Persistence, interface and Android

- Four World saves must persist independently. Save/load acceptance covers World state, vehicle configurations, mission/scenario state and flight telemetry/history.
- Track the loading screen and main menu, Vehicle Hangar, Launch Sites, Flight Plans and Settings as explicit UI deliverables.
- Android gameplay is portrait-only at 720×1280, ARM64. Retain the stable-30-FPS acceptance floor and 60-FPS optimisation goal on the Galaxy A15 class of device.
- Preserve the Asterion monochrome industrial identity: graphite #10151B, titanium #E7EBEF and industrial grey #65717D. No SpaceX or other company logos, trademarks or implied endorsement. Preserve asset attribution and AI-use disclosure.

### QA and release gates

- Maintain the target of 40–80 complete automated flights with telemetry; unit and integration tests do not count as flights.
- Maintain ten physical Galaxy A15 acceptance tests, separate from emulator/CI validation.
- Add a three-minute focused regression sweep for core launch/staging/guidance/orbit/entry/recovery/save/UI paths and a five-minute performance soak for simulation throughput, p95/p99 frame/physics timing, memory growth, telemetry bounds and repeated scene loading. These supplement, not replace, full CI and device acceptance.
- Release requires successful Android APK export, checksum, installation and physical-device acceptance. No test or release status may be inferred from code presence or documentation.

### Delivery ordering and interpretation

- Starship/Super Heavy and Saturn V remain coordinated, tiered development priorities and must reach joint QA readiness. Saturn V remains ahead of Neutron in historic-vehicle completion priority.
- Four Worlds, strict 2D camera/rendering, phased location catalogue and advanced dynamic weather are approved requirements, not evidence of implementation. Mark them PLANNED/IN PROGRESS until code and acceptance tests prove them.
- Keep non-V1 items from earlier scope exclusions (full 3D, non-Earth planets, full CFD/FEA, unrestricted hundreds-of-parts construction, multiplayer and career progression) out unless the user explicitly changes scope.