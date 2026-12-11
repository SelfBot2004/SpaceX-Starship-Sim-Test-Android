# Vehicle Completion Matrix

This matrix separates catalogue/research scaffolding from implemented simulation and verified behaviour. Update it whenever a vehicle or shared system changes. Do not mark a row complete from documentation or code presence alone.

## Status legend

- NOT STARTED
- RESEARCH / DATA
- IN PROGRESS
- IMPLEMENTED
- AUTOMATED TESTED
- DEVICE TESTED
- RELEASED
- BLOCKED
- REFERENCE ONLY

A vehicle may have different statuses for assembly, propulsion, staging, guidance, flight profile, visuals and recovery. Use evidence links and explicit notes.

## Priority vehicle programmes

| Vehicle / family | Current documented position | Next major acceptance gate | Notes |
|---|---|---|---|
| Starship / Super Heavy V1 | CI #1068 passes Ship touchdown at 1.999948 m/s, but with 0 kg fuel remaining; booster catch **NOT OBSERVED** and full stack recovery is not proven | Fix booster recovery/propellant trajectory, require tower catch in the default plan and end-to-end test, then improve Ship landing reserve | Powered landing and tower catch; no generic parachutes |
| Starship / Super Heavy V2 | Generation-specific definitions and mixed V2 Ship + V1 Booster pairing documented; runtime/mission verification remains incomplete | Validate variant-specific performance, interfaces, full mission and recovery | Keep mixed-generation pairing explicit |
| Starship / Super Heavy V3 | Generation-specific definitions and V3 pairing documented; some masses are model-derived estimates | Validate source evidence, mass assumptions, propulsion and recovery | Preserve estimated vs manufacturer-published data distinction |
| Saturn V / Apollo 16 | Three-stage assembly and timed engine cutoffs are implemented; CI #1135 executes the mission but fails: S-II separates at 82.25 km / 6.17 km/s horizontal / -111 m/s vertical, then S-IVB exhausts propellant before parking orbit | Validate radial-priority orbital guidance, then demonstrate S-II/S-IVB trajectory, parking orbit, restart/TLI and payload separation in a new integrated CI run | NASA event times and source-backed stage propellant remain unchanged; no complete mission claim |
| Saturn I / Saturn IB | Catalogue/scaffold and assembly research documented | Variant-specific geometry, mass, propulsion, staging and tests | Do not borrow Saturn V geometry indiscriminately |
| Neutron | Family/variant scaffolds and reference-only flight-profile binding documented | Remains behind Saturn V; research and implementation only after Saturn V validation priority is met | Do not promote to completed runtime vehicle prematurely |

## Additional family catalogue

The repository documents catalogue/research scaffolds for Falcon, Soyuz/R-7, Titan/Gemini, New Glenn, Electron, HASTE, N1, Atlas, Delta, Ariane, Proton, Energia, Long March, Kosmos, Vostok, Vulcan, Firefly Alpha, Terran, SLS, Thor and Redstone. These are not all completed or selectable runtime vehicles. Check `docs/VEHICLE_ASSEMBLY_IMPLEMENTATION_STATUS.md`, family data and runtime registry before changing any status.

## Shared subsystem matrix

| Subsystem | Status at latest evidence checkpoint | Outstanding verification |
|---|---|---|
| Modular content registry | AUTOMATED TESTED in CI #1045 | External pack discovery and Android isolation tests |
| Family-bound flight profiles | AUTOMATED TESTED in CI #1045 for suite assertions | Exact researched profiles and runtime vehicle coverage |
| Starship/Super Heavy staging and propulsion | AUTOMATED TESTED for focused assertions; Ship-only end-to-end touchdown passes CI #1068; booster catch still fails/unverified | Full stack end-to-end regression including actual booster tower catch and propellant reserve |
| Saturn V staged propulsion and payload | FAILED / IN PROGRESS: CI #1135 observed S-II below target state and S-IVB propellant exhaustion before parking orbit; guidance correction committed but unverified | Run focused orbital guidance and Apollo integrated mission on the new commit; inspect actual S-II cutoff and S-IVB orbit state |
| Autopilot/manual input mixing | Foundation documented; current end-to-end mission still fails | Full CI and physical-device validation |
| Tower catch | Focused dual-catch-tower and booster-recovery guidance tests passed in CI #1045; actual booster catch not observed in CI #1068 (booster ended ~329.6 km downrange, 0 kg propellant) | Fix booster recovery trajectory and prove catch through integrated end-to-end acceptance |
| Parachute recovery framework | NOT STARTED / REQUIRED | Design shared contract, research each supported vehicle, implement staged deployment and tests |
| Other recovery modes | IN PROGRESS | Per-vehicle configuration and full mission validation |
| Android export/device acceptance | BLOCKED: CI #1068 Ship test passed but export failed because Godot 4.4.1 Android export templates were missing; no APK artifact | Install matching templates in CI, export/checksum APK, then install and run ten Galaxy A15 tests |

## Vehicle recovery configuration rule

For every vehicle variant, explicitly identify one or more real recovery modes:
- expendable / no recovery;
- parachute (vehicle-specific staged system);
- tower catch;
- powered landing;
- runway landing;
- airbag;
- water splashdown;
- other source-supported method.

Record the source, evidence class, canopy/landing geometry and operating envelope for every configured method. A recovery mode that is not used by a vehicle must not be added merely for gameplay convenience. For parachutes, include canopy count/type/diameter or area, pilot/drogue/main sequence, reefing, deployment altitude/velocity limits, opening loads, failure cases, wind drift and landing/splashdown behaviour. Numerical values remain unset until sourced.

## Update rule

Every AI changing vehicle data or shared vehicle systems must update this matrix, cite the relevant source/test evidence and leave unsupported entries explicitly unknown or reference-only.

## Product scope and subsystem acceptance matrix — approved 2026-12-08

These are requirements, not implementation claims. Keep status PLANNED/NOT STARTED until inspected code and executed acceptance evidence justify promotion.

| System / requirement | Approved scope | Current evidence status | Acceptance gate |
|---|---|---|---|
| Four persistent Worlds | Four independent persistent Earth-based sandbox saves; no career/replay mode implied | PLANNED / not verified by this scope update | Create, save, close, reload and independently verify all four World states without cross-contamination |
| Launch-location catalogue | Retain full researched catalogue; phased playable releases; Starbase first | Catalogue/selection foundations documented; completeness and phased availability not verified | Audit each location against source data, location infrastructure and runtime availability |
| 2D camera/map and sprite presentation | Strict 2D simulation/camera and separate 2D orbital/trajectory map; preserve approved sprite-based 2.5D depth cues | 2D foundations documented; full presentation acceptance not established | Verify no 3D scenes/meshes/cameras/physics or 360-degree free camera; test 2D pan/zoom/follow/cinematic modes, sprite layers and map |
| Advanced dynamic weather | V1 requirement; changing 2D wind/gusts, atmosphere/visibility, moving cloud/weather layers, launch/recovery constraints | NOT VERIFIED / implementation status to inspect | Deterministic weather profiles affect aerodynamics, trajectory, launch constraints and recovery; measure mobile performance |
| Vehicle technical dossiers | Dimensions, mass, propellant, engine, thrust/ISP, staging, performance, mission/recovery and historical/failure data per variant | Research archive exists; completeness/provenance coverage not verified | Schema/source audit with evidence class and no unsupported numerical values |
| Historical telemetry | Digitise reliable source time-series; preserve units, timestamps and transformations | NOT VERIFIED | Traceable source, reproducible conversion and explicit gaps/uncertainty |
| Variant/profile counts | Audit prior claims of 41 variants and 67 profiles against data and runtime registry | UNVERIFIED; figures are not accepted as current counts | Automated inventory reconciles source records, valid schemas and selectable runtime entries |
| Mission planner/live model | Same physics/guidance assumptions, stage compatibility and propellant feasibility | NOT VERIFIED | Profile-specific regression compares planned and executed trajectories/constraints |
| Engine/failure systems | Ignition/shutdown/throttle/gimbal/restart/engine-out/fuel/reliability as distinct states | Partial foundations documented; full coverage unverified | Per-family engine-state and failure-injection tests |
| Four-World persistence | Persist World state, vehicle designs, scenarios and flight telemetry/history independently | NOT VERIFIED | Save/load, migration, corruption recovery and isolation tests for each World |
| UI flow | Loading/main menu, Vehicle Hangar, Launch Sites, Flight Plans, Settings | NOT VERIFIED | Navigation, persistence, portrait layout, accessibility and low-memory tests |
| Android target | Portrait-only 720×1280, ARM64, Galaxy A15; 30 FPS floor / 60 FPS optimisation goal | Android shell/export config documented; APK/device validation not established | Export, checksum, install, ten physical-device tests and sustained performance measurements |
| Regression QA | Supplementary three-minute core regression sweep | NOT VERIFIED | Repeatable named tests covering launch, staging, guidance, orbit, entry, recovery, save/load and UI |
| Performance QA | Supplementary five-minute performance soak | NOT VERIFIED | Record throughput, frame/physics p95/p99, memory growth, telemetry bounds and repeated loads |
| Full-flight campaign | 40–80 complete automated flights with telemetry | NOT ESTABLISHED | Distinct complete mission runs with per-flight records; unit/integration tests excluded |

## Research priority set

The ten priority deep-research families are Saturn V, Falcon 9, Falcon Heavy, Titan II GLV, Soyuz, N1, New Glenn, New Shepard, Neutron and Electron. This is not the full catalogue. Keep the broader family catalogue intact. Audit claimed totals against actual data and runtime registration before publishing counts.

## Development ordering reminder

Starship/Super Heavy and Saturn V progress in coordinated tiered waves and must reach joint QA readiness. Saturn V remains the first historic test vehicle ahead of Neutron. The current end-to-end Starship mission failure remains a blocker; do not mark Ship touchdown or booster catch complete until the integrated acceptance test passes.

## Issue-linked unresolved acceptance gaps — 2026-12-09

- Starship/Super Heavy integrated return/catch: OPEN #27. Guidance unit tests are not proof of a successful physical tower catch.
- Saturn V SA-511 S-IC thrust reconciliation: OPEN #28. Existing runtime value is not silently altered pending source-condition review.
- Saturn V Apollo 16 stage assembly and executable mission: OPEN #29. Plan assertions and reference dossier exist but are not yet CI-validated or a complete mission.


## 2026-12-09 — Updated integrated recovery evidence

- Super Heavy recovery remains FAILED / IN PROGRESS: CI #1088 executed the end-to-end mission; Ship landed, but booster ended at approximately 39,759 m downrange at ground level with zero propellant and no tower catch. Mission remained at BOOSTER_RECOVERY. See issue #27. This is stronger evidence than prior parser-only failure; it does not identify root cause yet.


## 2026-12-09 — Super Heavy recovery diagnostic update

- CI #1092 confirms the integrated recovery still FAILED before the new correction: booster reached ground near x=-1.39 km with approximately 94 m/s horizontal speed and residual propellant, then slid after contact. The old 39.8 km final position was post-impact drift.
- Recovery controller's fixed 5 km relight and missing attitude/stopping-distance planning are now identified as the primary control defects. Dynamic braking and explicit ground-contact handling have been implemented but await CI.
- Super Heavy return/catch remains FAILED / NOT AUTOMATED TESTED. Tower catch envelope is unchanged. Do not promote recovery status until the integrated test passes.


## 2026-12-09 — Saturn V validation scope update

- S-IC thrust reference conditions have been reconciled: 34.360 MN sea-level stage thrust and 38.881905 MN five-engine vacuum thrust are separate runtime fields. F-1 Isp is 265.4 s sea level / 304.1 s vacuum. Runtime assertions added; CI pending.
- Apollo 16 full executable mission test added for parking orbit, coast, S-IVB restart, TLI and spacecraft separation. Saturn V remains IN DEVELOPMENT / NOT DEVICE TESTED until the complete test passes.


## 2026-12-09 — CI #1094 harness status

- All focused Starship/Super Heavy tests, including the new booster guidance regression, passed. The integrated test did not execute because its trace-sampling boolean lacked an explicit GDScript type. This is a harness failure, not a vehicle pass/fail result.
- Explicit bool annotation committed; end-to-end validation pending. Saturn V reference-condition assertions and full Apollo 16 mission execution test are also pending CI.


## 2026-12-09 — Apollo 16 S-IC performance reference correction

- S-IC stage thrust now uses Apollo 16 SA-511 stage-specific endpoints: 34.356850 MN at liftoff and 40.576160 MN at center engine cutoff. Generic five-engine F-1 vacuum rating 38.881905 MN remains engine-level reference only. Sea-level/vacuum Isp 265.4/304.1 s.
- Runtime atmosphere-interpolation and full Apollo 16 mission tests are added but remain unverified. Saturn V status remains IN DEVELOPMENT / NOT DEVICE TESTED.


## 2026-12-09 — Saturn V Apollo 16 orbital insertion correction

- #28 S-IC thrust conditions are CLOSED after CI #1097 verified stage-level lift-off/CCO endpoints and atmosphere interpolation.
- #29 remains IN DEVELOPMENT: S-II previously staged at 185 km with only 1.68 km/s horizontal velocity. S-II now targets a partial 6.5 km/s orbital insertion before separation; S-IVB must circularise and then perform the coast/restart/TLI sequence. Full mission CI pending.
- Starship/Super Heavy focused recovery tests passed in CI #1097, but integrated mission was skipped. Recovery remains NOT VERIFIED.


## 2026-12-09 — CI #1098 telemetry compile failure

- CI #1098 did not pass startup smoke because booster throttle telemetry referenced a loop-local variable outside scope. Removed the invalid duplicate assignment. No vehicle tests ran; #27 and #29 remain unverified.


## 2026-12-09 — Apollo 16 reference timeline corrected

- Saturn V Apollo 16 plan now aligns to NASA-published event points: S-IC/S-II separation at 163.5 s; S-II/S-IVB separation around 560.5 s; parking orbit insertion at 716.21 s; TLI ignition at 9,216.50 s; CSM/LM ejection at 14,355.1 s.
- Corrected the parking-orbit coast from the erroneous 9,217 s to 8,500.29 s. S-II partial insertion target is 6,980 m/s at 174,161 m; parking orbit altitude 172,914 m; TLI target 10,840 m/s.
- Mission automation remains NOT VERIFIED pending CI. Planned centre-engine cutoff scheduling is still outstanding.


## 2026-12-09 — CI #1100 test expectation correction

- CI #1100 passed the handover gate, JSON configuration validation and project import. One flight-execution assertion still expected the old 10,850 m/s TLI target; updated to NASA-aligned 10,840 m/s and added coast-duration checks. Full Apollo mission and Starship recovery remain NOT VERIFIED.


## 2026-12-09 — CI #1101 staging test correction

- Flight Execution passed in CI #1101. Vehicle Staging exposed three stale Apollo assertions; updated to 17 steps, 8,500.29 s coast and 10,840 m/s TLI, and added the post-TLI coast assertion. Apollo mission and Starship recovery remain NOT VERIFIED.


## 2026-12-09 — CI #1102 Apollo 16 first-stage failure

- Apollo 16 full mission remains FAILED / IN PROGRESS: at t=157.2 s S-IC propellant was 0 kg, altitude 80.38 km, velocity 1.813 km/s horizontal / 1.253 km/s vertical, still on plan step 2 with no stage separation. See CI #1102 and issue #29. S-IC cutoff/engine sequencing and gravity-turn feasibility require diagnosis.
- Starship/Super Heavy integrated catch remains OPEN / NOT VERIFIED; CI #1102 failed before the Starship end-to-end job.
- A sequenced development-only implementation backlog was added in `docs/DEVELOPMENT_BACKLOG.md`. Validation remains required in deferred batches; no vehicle status is promoted by the backlog.


## 2026-12-09 — Apollo 16 engine-group sequencing implementation

- Saturn V / Apollo 16 engine sequencing: **IMPLEMENTED — NOT AUTOMATED TESTED** in [df8a71f](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/df8a71ff61139467ae5935f5f33a25e0d235a8dd). Stage data distinguishes planned engine cutoffs from failures; cutoff state persists; timed events apply NASA-published S-IC/S-II centre and outboard cutoffs and journal each event. Stage separation remains independent. No full mission, orbit, TLI or spacecraft-separation acceptance is claimed.
- Starship / Super Heavy: unchanged in this slice; integrated booster tower catch remains OPEN #27 and NOT PROVEN. Next implementation wave returns to recovery energy/fuel budget and terminal return logic.


## 2026-12-09 — Super Heavy recovery budget implementation

- Starship / Super Heavy recovery: **PARTIAL — IMPLEMENTED, NOT AUTOMATED TESTED**. Added ideal rocket-equation diagnostics for current correction delta-v and estimated propellant, using detached booster mass/propellant/Isp; surfaced in telemetry. It is advisory only and is not a whole-flight reserve model, catch feasibility result or recovery fix. Issue #27 remains OPEN / NOT FIXED.
- Saturn V / Apollo 16 engine sequencing: remains **IMPLEMENTED — NOT AUTOMATED TESTED** from commit df8a71f. Timed engine cutoffs are distinct from stage separation.
- Neither vehicle is ready for joint QA; paired acceptance remains deferred.


## 2026-12-09 — Super Heavy terminal-state recovery diagnostics

- Starship / Super Heavy: **PARTIAL — IMPLEMENTED, NOT AUTOMATED TESTED**. Added bounded ballistic no-thrust forecast and advisory terminal-velocity propellant lower bound. Reports predicted downrange miss but explicitly does not claim positional control, powered trajectory feasibility or landing reserve. Issue #27 remains OPEN / NOT FIXED.
- Saturn V / Apollo 16: timed S-IC/S-II centre and outboard cutoffs remain IMPLEMENTED — NOT AUTOMATED TESTED. Issue #29 remains OPEN.
- Neither vehicle is ready for joint QA.


## 2026-12-09 — Apollo 16 schedule placement correction

- Apollo 16 timed engine cutoffs are now attached to the lunar mission plan rather than the separate Earth-orbit test plan in [c43aa80](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/c43aa808096b9721e3e10cd07e482bfc72be9839). Status remains IMPLEMENTED — NOT AUTOMATED TESTED.


## 2026-12-09 — AFK implementation wave

- Saturn V Apollo 16: timed S-IC/S-II engine cutoffs, mission-time stage separation/ignition/S-IVB cutoff/restart/spacecraft separation and coast final-substep timing implemented; **NOT AUTOMATED TESTED**.
- Starship/Super Heavy: current-correction fuel estimate, ballistic no-thrust descent forecast, terminal-velocity propellant lower bound and burn-window margin implemented; **PARTIAL / NOT AUTOMATED TESTED**. Attitude turn time and powered positional correction remain unmodelled; no catch proof or divert controller.
- CI #1113 unresolved modular registry failure; #1114/#1117 coast-substep failures addressed; #1118 compile error addressed; #1120 in progress. No manual QA.


## 2026-12-09 — coast event-boundary regression update

- Accelerated coast now intentionally stops at its configured event time while preserving 200 stable substeps. Updated the old 20-second overshoot expectation to the exact 5-second event boundary in [2b3fdb5](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/2b3fdb53a663cc4ce21a32815e401a2034f90e2e). NOT RUN; no QA pass claimed.


## 2026-12-09 — Super Heavy attitude-slew budget refinement

- Recovery advisory lower bound now includes controller-estimated attitude turn time in its burn window for boostback, entry and landing. Powered positional correction and attitude transients remain unmodelled; no catch proof. **PARTIAL / NOT AUTOMATED TESTED**.


## 2026-12-09 — Apollo 16 integrated trajectory failure and guidance correction

- CI #1135 confirms the Apollo 16 test executes but fails before parking orbit. S-II cutoff state was 82,246.8 m / 6,166.1 m/s horizontal / -110.9 m/s vertical. S-IVB exhausted its full propellant load before insertion completion.
- A radial-priority thrust allocator and focused regression were added. Status: IMPLEMENTED — NOT AUTOMATED TESTED. No NASA schedule, stage propellant or acceptance threshold changed.
- Starship/Super Heavy remains OPEN #27; its integrated catch is still not proven. Both programmes remain out of joint QA.


## 2026-12-09 — CI #1138 Apollo coast-decay diagnosis

- S-IVB insertion passed the prior broad tolerance but the osculating periapsis was below Earth's surface; the long coast therefore decayed to ground.
- S-II horizontal speed remained below its source-backed target and S-IC separation was also short of its documented inertial horizontal-speed target. Next wave changes the Apollo S-IC gravity-turn progression and tightens orbit-state acceptance.
- NASA timeline corrections: S-IVB first-burn cutoff706.21 s, Earth-orbit insertion716.21 s, TLI cutoff9558.42 s. No vehicle completion status is promoted.


## 2026-12-09 — CI #1139 fixture correction

- CI #1139 did not reach Apollo integration; one old flight-execution assertion still expected a standalone S-IVB shutdown action. The timed-cutoff plan representation is now reflected in the test. The mission remains IN PROGRESS / NOT VERIFIED.


## 2026-12-09 — CI #1140 fixture correction

- CI #1140 passed import and integrated flight execution but failed one stale post-TLI coast-step index in Vehicle Staging. Updated the test to the current 16-step plan. No Apollo integrated mission result is available yet.


## 2026-12-09 — CI #1141 Apollo trajectory and relight diagnosis

- CI #1141 reached the Apollo mission. S-IC/S-II ascent remained below the source-backed endpoint state; S-IVB cutoff occurred at112.8 km /7.04 km/s, below parking orbit. The coast decayed to ground.
- The TLI restart event was logged but active thrust was0 N because planned cutoff engine indices were not cleared on restart. A focused fix and regression now clear planned cutoffs while preserving engine failures. NOT VERIFIED.


## 2026-12-09 — unified stage restart lifecycle

- Stack-level restart clears planned cutoff indices while preserving failed-engine state. Manual throttle restart now calls the same lifecycle path; restart eligibility is not blocked solely because planned cutoff has reduced available thrust to zero. Genuine all-engine failure remains non-restartable.
- Regression added; implementation NOT VERIFIED pending CI. Apollo ascent/parking orbit remains FAILED.


## 2026-12-09 — CI #1143 restart-path compile correction

- CI #1143 failed at startup smoke due to untyped boolean locals in the manual restart refactor. Explicit GDScript types added; no simulation tests ran. Restart lifecycle remains NOT VERIFIED.


## 2026-12-09 — CI #1144 test-fixture isolation

- CI #1144 passed startup and flight-execution checks but the vehicle-staging test remained in progress >6 minutes. The manual restart regression is now isolated from a full physics tick while still exercising the control synchronizer used by `step()`. Follow-up CI pending.


## 2026-12-09 — CI #1146 typed-array fixture correction

- Vehicle staging test failed before the manual restart synchronizer because `[0]` was not a typed `Array[int]` argument. The test now uses an explicitly typed array. Restart lifecycle remains NOT VERIFIED pending CI.


## 2026-12-09 — launch frame and CI fixture corrections

- Launchpad latitude now seeds eastward inertial velocity from Earth's rotation for Kennedy and Starbase. Deterministic tests assert the Kennedy contribution. Apollo trajectory is NOT VERIFIED until full mission CI demonstrates the sourced parking-orbit endpoint and stable coast.
- CI #1146 exposed untyped cutoff index arrays; test fixtures now use `Array[int]`. Additional restart progress markers isolate the timeout.


## 2026-12-09 — S-II ascent profile adjustment

- S-II altitude gain raised to0.0025 (validated max0.005; radial speed still capped250m/s) to address the observed 108.33km cutoff versus174.161km NASA endpoint. NOT VERIFIED pending full mission CI.


## 2026-12-09 — launch inertial/atmosphere frame correction (implemented; pending CI)

- Source commit9235c07 adds launch-site rotation persistence and altitude-specific co-rotating atmosphere velocity for the active vehicle, detached stages and booster. This corrects the false launch crosswind identified by CI #1154. Regression assertions cover pad max-Q and save/load.
- CI #1155 failed at the mandatory handover gate before any product tests; therefore the co-rotating frame fix is IMPLEMENTED / NOT AUTOMATED TESTED. Apollo S-II profile gain0.0025 is also awaiting integrated mission evidence.
- Next gate: new CI must pass handover, import, focused flight execution, staging and content-registry/Apollo tests. No vehicle is promoted to AUTOMATED TESTED from code presence.


## 2026-12-09 — Apollo16 S-II gain applied to correct mission profile (pending CI)

- CI #1156 confirms the launch-frame/co-rotating atmosphere changes passed focused flight-execution tests, but Apollo16 trajectory still failed. Inspection found the prior S-II altitude-gain patch modified the Saturn V Earth-orbit test builder instead of the Apollo16 lunar-mission builder.
- Apollo16 S-II now receives altitude_gain0.0025; the unrelated Earth-orbit test returns to0.0005. Source engine data, NASA event times and acceptance criteria are unchanged. NOT VERIFIED pending CI.


## 2026-12-09 — flight-plan validation bound corrected (pending CI)

- Apollo16 S-II altitude_gain0.0025 was rejected by the flight-plan validator's stale0.001 maximum, causing simulator snapshot restore failures in CI #1157. Validator maximum raised to0.005 to match orbital guidance. Snapshot test split. NOT VERIFIED pending CI.


## 2026-12-09 — Apollo S-II radial guidance retune (pending CI)

- CI #1158 confirms corrected Apollo16 S-II profile gain0.0025 is loaded and accepted; S-II cutoff altitude improved to141.35km but remained33km below target, with84.5m/s vertical speed. Increased Apollo16-only altitude_gain to0.02; expanded guidance/plan validation max0.02; radial speed command remains capped250m/s. NOT VERIFIED.


## 2026-12-09 — Apollo S-II radial ascent retune committed (pending CI)

- Apollo16-only altitude_gain0.02 is committed in b41c1d8; Earth-orbit test remains0.0005. Controller and plan validation maximums are aligned at0.02; radial command cap remains250m/s. No source vehicle data changed. NOT VERIFIED pending newest CI.


## 2026-12-09 — snapshot restore diagnosis pending

- CI #1159 failed simulator save/restore assertions although flight-plan JSON round-trip tests passed. Added last_restore_error diagnostics in FlightSimulator.from_dict to identify the component rejecting snapshot data, plus direct Apollo plan restore regression. NOT VERIFIED pending CI.


## 2026-12-10 — Apollo 16 validation status reaffirmed

- Saturn V / Apollo 16 remains IN PROGRESS and NOT AUTOMATED TESTED for full mission acceptance. CI #1161 fails before the Apollo mission execution stage because the mission plan cannot restore independently. The snapshot validation defect is being isolated; no stage/orbit/TLI/payload completion is claimed.
- Starship/Super Heavy integrated recovery remains OPEN #27 and NOT PROVEN. No status promotion from this checkpoint.


## 2026-12-11 — Civilian planning roster

[The civilian planner roster](../data/vehicle_catalog/civilian_roster.json) now exposes 28 phase-labelled non-activating previews. Local Godot smoke verified the roster view only. Phase 1 lists Starship/Super Heavy and Saturn V as prototypes. Phases 2–3 list planned vehicles; a preview does not establish runtime, mission, or physical-device acceptance. Existing programme and recovery gates are unchanged.


## 2026-12-11 — Shared portrait planner

Local headless smoke and Android-target PCK smoke verified HUD and roster presentation at two synthetic portrait viewport sizes. This changes no individual vehicle readiness or physical acceptance gate.

## 2026-12-11 — Shared game save validation

Local save/load and exact endpoint tests now pass for the Apollo flight-plan fixture. No propulsion, guidance or mission acceptance thresholds moved; this does not make the mission complete.
