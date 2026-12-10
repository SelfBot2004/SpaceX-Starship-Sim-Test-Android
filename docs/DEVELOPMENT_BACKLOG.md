# Development Backlog — implementation queue

**Branch:** `development`  
**Purpose:** A sequenced implementation queue for active coding sessions. This backlog deliberately separates writing code/content from the later validation campaign. Items may be implemented and committed in coherent slices without waiting for every automated suite to finish. This does **not** waive the repository's evidence rules: no item is called working, complete or tested until its relevant checks pass.

## Working rules

1. Work in the order below unless a dependency or a newly observed blocker changes the order.
2. Keep Starship/Super Heavy and Saturn V moving in coordinated waves. Saturn V is the first historic vehicle and stays ahead of Neutron.
3. Implement one coherent vertical slice at a time. Do not scatter empty scaffolding across many systems.
4. Tests may be deferred to planned validation batches; do not delete, weaken or silently skip required tests. GitHub Actions may still run automatically on each push. Continue independent implementation while a run is pending or blocked, but record its exact result.
5. Preserve the distinction between IMPLEMENTED, AUTOMATED TESTED, DEVICE TESTED and RELEASED.
6. Every code/data commit still updates the handover, development log, QA register and affected completion matrix. A test not run must be recorded as NOT RUN, not assumed passed.
7. Keep the active queue and exact next task in `docs/AI_HANDOVER.md`.

## Wave 1 — finish the two active vehicle programmes

### 1. Saturn V Apollo 16 mission execution
**Priority:** P0 · **Status:** IN PROGRESS · **Issue:** [#29](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/issues/29)

- [ ] Correct S-IC powered ascent and stage transition. Current CI #1102 reached t=157.2 s with S-IC propellant at zero, altitude 80,379.7 m and velocity 1,812.8 m/s horizontal / 1,252.7 m/s vertical, still at plan step 2. No S-IC separation event occurred.
- [x] Implement source-backed S-IC centre-engine and outboard-engine cutoff scheduling (137.85 s / 161.78 s) separately from stage separation — IMPLEMENTED, NOT AUTOMATED TESTED.
- [x] Implement source-backed S-II centre-engine and outboard-engine cutoff scheduling (461.77 s / 559.54 s) and engine-group sequencing — IMPLEMENTED, NOT AUTOMATED TESTED.
- [ ] Complete S-II insertion and S-IVB circularisation without staging on altitude alone.
- [ ] Implement the S-IVB parking-orbit coast, restart, TLI burn, post-TLI coast and CSM/LM payload separation.
- [ ] Preserve mission event timestamps and telemetry as discrete sourced reference points; do not fabricate continuous historical telemetry.
- [ ] Add mission event/vehicle state data needed by the planner and flight recorder.
- [ ] After implementation wave, run the Apollo mission and staging suite as one validation batch.

**Development notes:** diagnose S-IC fuel use, thrust schedule, gravity-turn timing and target feasibility before changing propellant or performance values. Keep source-confirmed values separate from inferred or game-tuned values.

### 2. Starship / Super Heavy full recovery loop
**Priority:** P0 · **Status:** IN PROGRESS · **Issue:** [#27](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/issues/27)

- [ ] Finish the booster return phase state machine: boostback, coast, entry, terminal braking, tower-relative alignment, capture/abort and ocean divert.
- [ ] Add a recovery energy/fuel budget model that accounts for mass, remaining propellant, engine configuration, atmosphere, drag, attitude slew and tower-relative stopping distance.
- [ ] Separate guidance command, engine ignition, throttle spool and delivered thrust in booster recovery.
- [ ] Implement explicit recovery go/no-go decisions and safe abort paths; never force a catch outside the tower's physical envelope.
- [ ] Complete Mechazilla physical catch contact/joint lifecycle, load telemetry, release and World-save restoration.
- [ ] Complete Ship entry/belly-flop/flip/landing and post-landing safing as separate mission states.
- [ ] Add the default full mission profile requiring both Ship landing and booster catch.
- [ ] Batch-run the integrated end-to-end mission after the Saturn blocker no longer prevents the suite reaching it.

**Development notes:** focused recovery guidance tests have passed in earlier CI, but integrated booster catch remains unproven. Do not change catch tolerances or invent additional fuel to make the mission pass.

## Wave 2 — shared flight systems

### 3. Engine and propulsion controls
**Priority:** P1 · **Status:** PARTIAL

- [ ] Standardise engine lifecycle states: OFF, STARTING, RUNNING, SHUTTING_DOWN, FAILED and RESTART_LOCKOUT where appropriate.
- [ ] Model throttle command versus actual throttle response/spool.
- [ ] Add per-engine gimbal limits, slew rate, actuator state and engine-out handling.
- [ ] Add family-specific ignition, shutdown, restart and relight constraints.
- [ ] Make engine clusters data-driven, with reusable identical engine components and explicit variant patches.
- [ ] Add optional engine reliability/failure profiles without random nondeterminism in regression scenarios.
- [ ] Expose engine status and failures in telemetry/HUD.

### 4. Flight planner and mission profiles
**Priority:** P1 · **Status:** PARTIAL

- [ ] Expand family-bound mission profiles for Starship/Super Heavy and Saturn V.
- [ ] Make planner feasibility use the same mass, thrust, engine state, guidance and atmosphere contracts as live simulation.
- [ ] Add reusable phase templates: launch, gravity turn, staging, orbit insertion, coast, restart, transfer, entry, landing and recovery.
- [ ] Add clear plan-step prerequisites, timeouts, abort conditions and event IDs.
- [ ] Keep historical mission timelines separate from gameplay-tuned convenience profiles.

### 5. Flight recorder and local diagnostics
**Priority:** P1 · **Status:** PARTIAL

- [ ] Standardise event journal and telemetry schemas across every active stage.
- [ ] Record stage identity, engine state, mass/propellant, thrust, throttle, gimbal, attitude, position, velocity, aero loads and mission event.
- [ ] Add bounded local flight history and JSON/JSONL export that works offline.
- [ ] Add flight summary with success/failure reason and stage-by-stage timeline.
- [ ] Preserve deterministic seed, app version, content-pack versions and source profile in each run record.

## Wave 3 — sandbox foundations

### 6. Four persistent Worlds
**Priority:** P1 · **Status:** PLANNED / foundations to inspect

- [ ] Implement four independent Earth-based World slots with separate save identity and version.
- [ ] Persist vehicle designs, selected launch site, scenarios, mission state, facilities, weather seed and flight history per World.
- [ ] Add safe save/load, schema migration, backup and corruption recovery.
- [ ] Ensure a flight in one World cannot mutate another World.
- [ ] Add create, rename, duplicate, reset and delete flows with confirmation for destructive actions.

### 7. Dynamic 2D weather and atmosphere
**Priority:** P1 · **Status:** NOT VERIFIED

- [ ] Implement deterministic time-varying 2D wind and gust fields.
- [ ] Add bounded atmospheric density/temperature/visibility profiles with altitude and weather dependence.
- [ ] Add moving 2D cloud layers and visual weather states, decoupled from physics rendering.
- [ ] Apply crosswind/gusts to trajectory, attitude control, entry, landing and booster recovery.
- [ ] Add launch/recovery weather constraints and player-facing weather warnings.
- [ ] Provide clear presets (calm, breezy, gusty, storm-limited) with documented evidence/game-tuning.
- [ ] Keep computation bounded for Galaxy A15-class hardware.

### 8. Launch-site catalogue and facilities
**Priority:** P1 · **Status:** PARTIAL / completeness not verified

- [ ] Audit the full researched Earth launch-site catalogue and assign stable IDs, coordinates, local frame, pad types and availability phase.
- [ ] Keep Starbase as the initial playable location; mark later locations as locked/reference-only until their facility data exists.
- [ ] Add per-site gravity/rotation, atmosphere, terrain, water, weather and launch azimuth data.
- [ ] Add facility configuration for pads, towers, integration buildings and recovery zones.
- [ ] Keep site visuals and physics/location data separate.
- [ ] Add phased unlock/availability metadata without introducing a career system.

## Wave 4 — player-facing gameplay and content

### 9. Vehicle Hangar and compact builder
**Priority:** P2 · **Status:** NOT VERIFIED

- [ ] Create a portrait-first Hangar screen for selecting a researched vehicle family and variant.
- [ ] Assemble vehicles from reusable sprite-atlas parts and data-defined components.
- [ ] Expose bounded configuration controls for engine count, tank/propellant option, payload and supported variant patches.
- [ ] Show mass, propellant, thrust, TWR and compatibility before launch.
- [ ] Save/load named designs inside the active World.
- [ ] Prevent unsupported arbitrary part combinations; enforce family/variant compatibility.

### 10. Flight Plans and scenario selection
**Priority:** P2 · **Status:** PARTIAL

- [ ] Add a Flight Plans screen for family-bound mission profiles and scenario presets.
- [ ] Show objectives, stage sequence, required events, target orbit/landing and recovery mode.
- [ ] Show estimated feasibility and warnings from the shared simulation model.
- [ ] Support manual, assisted and autopilot modes as explicit player choices.
- [ ] Add a compact mission briefing and pre-launch checklist.

### 11. 2D flight presentation and HUD
**Priority:** P2 · **Status:** PARTIAL

- [ ] Complete strict 2D follow/chase, side-on, close-up and cinematic camera modes plus a separate 2D orbital/trajectory map.
- [ ] Complete touch-safe portrait HUD for altitude, velocity, apoapsis/periapsis, dynamic pressure, acceleration, fuel, engine state and warnings.
- [ ] Add optional non-intrusive audio callouts and event subtitles.
- [ ] Improve stage-specific sprite atlas composition, surface detail, axial-roll sheets, exhaust, smoke, heating and debris effects.
- [ ] Add low-cost day/night, cloud and launch-site parallax layers; visual effects never feed back into physics.

### 12. Vehicle family and variant catalogue
**Priority:** P2 · **Status:** RESEARCH / DATA

- [ ] Audit current family/variant/profile totals from actual valid data and runtime registration.
- [ ] Prioritise complete sourced dossiers for Falcon 9, Falcon Heavy, Titan II GLV, Soyuz, N1, New Glenn, New Shepard and Electron after Saturn V.
- [ ] Keep unsupported families reference-only until runtime assembly and vehicle-specific physics exist.
- [ ] Use shared components for identical geometry/role; record all variant differences as explicit patches.
- [ ] Add vehicle-specific mission and recovery modes; do not give every rocket the Starship recovery model.

## Wave 5 — Android polish and later validation preparation

### 13. Android-first navigation and settings
**Priority:** P2 · **Status:** NOT VERIFIED

- [ ] Complete loading, World selection, Hangar, Launch Sites, Flight Plans, flight screen and Settings navigation.
- [ ] Add touch target sizing, safe areas, readable telemetry and accessible contrast.
- [ ] Add settings for control layout, camera, telemetry density, audio, simulation speed and graphics quality.
- [ ] Keep portrait 720×1280 baseline and ARM64 build target.

### 14. QA campaign preparation (implementation only)
**Priority:** P3 · **Status:** PLANNED

- [ ] Finalise the 40–80 full-flight campaign manifest and scenario coverage.
- [ ] Add the three-minute core regression sweep and five-minute performance soak definitions.
- [ ] Finalise the ten physical Galaxy A15 acceptance scripts and result template.
- [ ] Add test-run artifact naming and local diagnostic export.
- [ ] Do not count unit tests as complete flights or emulator results as device tests.

## Deferred validation batches

These are deliberately separate from implementation work. They must eventually run before relevant features can be promoted:

- **Batch A — Saturn V:** content/schema, vehicle staging, Apollo 16 full mission, restart/TLI, payload separation.
- **Batch B — Starship/Super Heavy:** engine/transient, aero, entry/landing, booster guidance, tower catch and full integrated mission.
- **Batch C — sandbox:** four-World isolation/save-load, weather physics, launch-site data and scenario persistence.
- **Batch D — UI/content:** portrait navigation, vehicle assembly, sprite assets, touch controls and low-memory behaviour.
- **Batch E — delivery:** headless import, Android APK export, Galaxy A15 install, ten device tests, three-minute regression and five-minute soak, then 40–80 full flights.

## Current immediate next coding task

Start with **Wave 1 / Task 1: Apollo 16 S-IC powered ascent and centre-engine cutoff**. The latest CI report shows S-IC propellant exhausted before the current gravity-turn step completed; the mission is blocked before S-IC/S-II separation. Inspect the current engine-group and plan-step code, implement the published cutoff/engine sequence as an explicit mission event, and retain the physical fuel/mass model. Do not simply increase propellant, force stage separation or change acceptance values.


### 2026-12-09 implementation checkpoint — Apollo engine-group cutoff scheduling
- Implemented distinct planned engine cutoffs (not engine failures), persisted cutoff-engine indices, stack event journalling, telemetry exposure and mission-plan scheduling for SA-511.
- NASA Apollo 16 event points: S-IC centre cutoff 137.85 s, S-IC outboard cutoff 161.78 s; S-II centre cutoff 461.77 s, S-II outboard cutoff 559.54 s. Stage separation remains separately sequenced at 163.5 s and 560.5 s.
- Regression assertions were added for cutoff semantics, persistence and schedule values. They have NOT been executed in this development-only session.
- Next: continue Saturn V S-IC/S-II trajectory and engine sequencing work, then return to balanced Starship recovery implementation; run paired vehicle QA only after this implementation wave.


### 2026-12-09 implementation checkpoint — Super Heavy recovery fuel-budget diagnostics
- Added an ideal rocket-equation budget helper using actual detached-booster dry mass, remaining propellant and specific impulse.
- Recovery guidance now reports available delta-v, requested delta-v for the current guidance correction, estimated propellant for that correction and propellant margin. The simulator records this in booster telemetry.
- Diagnostic scope is deliberately limited to the current correction. It is not a trajectory-wide reserve or catch-feasibility proof; it excludes full-coast gravity losses, aerodynamic assistance and engine transients. No control gating, extra fuel or catch-tolerance change was introduced.
- Regression assertions were added but NOT RUN. Next: extend the advisory budget to trajectory-wide return feasibility, then design explicit evidence-based abort/divert decisions.


### 2026-12-09 implementation checkpoint — ballistic terminal-state budget
- Added a bounded 2D no-thrust descent forecast using the existing atmosphere, drag, Earth gravity and local-curvature model; reports predicted catch-altitude position/velocity and drag/gravity delta-v contributions.
- Added an advisory lower-bound propellant estimate to correct forecast terminal velocity, using actual dry mass, remaining propellant, Isp and available recovery-cluster thrust/count. Reports predicted downrange error and explicitly does not claim position is controlled.
- Model omits lift/grid-fin control, wind, attitude-dependent drag, powered trajectory optimisation and a validated landing reserve. It is diagnostic only; no automatic abort/throttle/catch-tolerance change.
- Regression assertions added but NOT RUN. Continue trajectory budget refinement and Saturn V implementation in parallel.


### 2026-12-09 static-review correction — Apollo event schedule placement
- Corrected the duplicate-anchor placement error: NASA Apollo 16 S-IC/S-II engine cutoff events now belong to `configure_saturn_v_apollo16_lunar_mission()`, not the separate Saturn V Earth-orbit test plan.
- Existing staging regression assertions already target the Apollo 16 plan's steps 2 and 5. This correction aligns plan data with those assertions.
- No tests or runtime checks were run; correction is NOT AUTOMATED TESTED.


### 2026-12-09 — AFK implementation wave status
- Apollo 16 engine cutoff scheduling is implemented and attached to the Apollo 16 lunar plan only. Source-backed not-before mission events now cover S-IC/S-II separation, S-II/S-IVB ignition, S-IVB parking-orbit cutoff, TLI restart/cutoff and spacecraft ejection. Coast acceleration preserves 200 substeps while shortening the final per-substep dt. Status: IMPLEMENTED — NOT AUTOMATED TESTED.
- Starship/Super Heavy recovery budget is partially implemented: actual dry mass/propellant/Isp, available 13-engine recovery thrust/count, ideal rocket-equation propellant, estimated burn duration, bounded ballistic no-thrust forecast with atmosphere drag/gravity, terminal-velocity lower bound and burn-window margin. Still excludes attitude turn time and powered positional correction; it does not prove catch feasibility or provide a safe divert. Keep the full backlog item unchecked.
- Automatic CI #1113 modular content registry failure remains undiagnosed. CI #1114/#1117 coast-substep assertion failure was addressed by preserving 200 substeps and reducing final dt. CI #1118 compile error from assigning the step-function parameter `manual_throttle` inside `_apply_current_step` was addressed in [837ff0b](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/837ff0bd186bc74eca9f7fa74af9ab6799a58494). CI #1120 is in progress on 837ff0b. No manual tests run.


### 2026-12-09 — coast exact-event boundary correction
- Updated the high-speed coast regression expectation: a 5.0 s coast at 200x now completes at the configured 5.0 s boundary, retaining 200 stable substeps with a shorter final per-substep dt. The prior test expected a 20 s overshoot and no longer represented the intended mission-time event contract.
- Test fixture updated in [2b3fdb5](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/2b3fdb53a663cc4ce21a32815e401a2034f90e2e); NOT RUN manually.


### 2026-12-09 — Super Heavy attitude-slew budget partial
- Recovery terminal-state lower-bound budget now subtracts controller-estimated attitude turn time from the ballistic descent window. Boostback, entry and landing each use their commanded attitude target.
- The full recovery-budget backlog item remains OPEN: attitude slew is included at constant rate-limit only; powered trajectory, attitude transients, tower-relative positional stopping and validated landing reserve remain outstanding.
- Assertion added, NOT RUN. No recovery go/no-go or abort behaviour enabled.
