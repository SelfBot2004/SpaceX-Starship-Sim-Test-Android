# Asterion Development Log

Chronological project record. **Append new entries; do not erase or rewrite historical outcomes.** Correct factual mistakes with a dated correction entry and retain the original context.

## 2026-12-08 — Handover refresh and CI evidence inspection

- Refreshed GitHub branch `development`: HEAD before this log refresh was `902036af64f9140c3c52d9283be3323b9e2ae726`.
- The commits after source HEAD `20c2bdfe9e399505b5d92a74621b9d4e69c6dde8` were documentation-only handover/logging commits. No gameplay, simulation or vehicle implementation commits were found after that source commit.
- Latest workflow observed before this documentation refresh: #1052, ID `48184064070`, on documentation commit `902036af64f9140c3c52d9283be3323b9e2ae726`; status was **in progress** at observation. Runs #1046–#1051 were cancelled during successive documentation pushes.
- Inspected complete job step summaries and relevant raw logs for workflow #1045. Steps 1–24 passed; step 25, end-to-end mission, failed on assertion `Default mission completes ship return and safe touchdown`. The telemetry and APK-export skip are recorded in `docs/QA_TEST_REGISTER.md`.
- No source-code fix or vehicle implementation was performed in this refresh. No passing end-to-end mission or successful APK artifact has been established.
- Updated the AI handover, QA register and vehicle matrix to reflect the real branch/CI checkpoint and exact outstanding work.
- User requirements remain: coordinated tiered Starship/Super Heavy + Saturn V development; Saturn V is the first historic test vehicle before Neutron; recovery must be modular and vehicle-accurate, including parachutes only on vehicles that actually use them.
- Next exact task: reproduce and diagnose the failing default Starship mission end-to-end test; fix the Ship return/touchdown and booster catch integration, preserve assertions, then rerun focused and full CI. Continue Saturn V validation in the same planned development waves.

## 2026-12-08 — AI handover and persistent project memory baseline

- Branch checked: `development`.
- HEAD checked: `20c2bdfe9e399505b5d92a74621b9d4e69c6dde8`.
- Added a mandatory AI handover/instructions/logging system: `AGENTS.md`, `docs/AI_INSTRUCTIONS.md`, `docs/AI_HANDOVER.md`, `docs/DEVELOPMENT_LOG.md`, `docs/QA_TEST_REGISTER.md`, and `docs/VEHICLE_COMPLETION_MATRIX.md`.
- Latest observed CI at checkpoint: workflow run #1045, ID `48178459007`, conclusion **failure** on the checked HEAD. Run #1044 was cancelled.
- Existing project documentation describes Saturn V/Apollo 16 runtime assembly and Starship/Super Heavy foundations. This entry does not independently certify those systems as passing.
- User requirement recorded: Starship/Super Heavy and Saturn V must progress in coordinated development waves; Saturn V is the first historic test vehicle before Neutron.
- User requirement recorded: recovery architecture must support vehicle-accurate parachutes for applicable capsules/vehicles as well as non-parachute recovery modes.
- No gameplay/source-code implementation or test fix was performed as part of this documentation baseline. This entry records documentation work only.

## 2026-12-08 — User-approved scope reconciliation from cross-chat audit

- Starting branch: development; starting HEAD: 188b3ca898c078fb831debf6ddff537d6bfc5a78.
- User explicitly resolved four scope conflicts: retain four persistent Earth-based Worlds; keep the full researched launch-location catalogue and release sites in phases; retain strict 2D camera/rendering and a separate 2D orbital map; require advanced dynamic weather in V1.
- Four Worlds are independent persistent Earth-based sandbox saves, not career/replay modes or four different planets.
- Starbase is the initial playable launch location; the full catalogue remains in project data for phased releases.
- Strict 2D supersedes the earlier 360-degree free orbital camera idea. Advanced dynamic weather is promoted into V1; full CFD, real-time fluid oceans and volumetric 3D clouds remain out of scope.
- Added Android portrait-only 720×1280 / ARM64 requirement while preserving the 30 FPS acceptance floor and 60 FPS optimisation target.
- Added vehicle technical dossier/provenance requirements, historical telemetry digitisation, variant/profile count audit, shared live/planner physics, vehicle-appropriate mission coverage, four-World persistence, menu/Hangar/Launch Sites/Flight Plans/Settings tracking, Asterion colour identity, three-minute regression sweep and five-minute performance soak.
- Ten vehicle families are a priority research set, not a cap on the catalogue. Historical figures of 41 variants and 67 profiles are audit targets, not verified counts.
- Updated AGENTS.md, DEVELOPMENT_PLAN.md, AI_HANDOVER.md, AI_INSTRUCTIONS.md, QA_TEST_REGISTER.md and VEHICLE_COMPLETION_MATRIX.md in one documentation-only commit.
- Latest pre-update CI run #1058 (ID 48184394359) on starting HEAD 188b3ca898c078fb831debf6ddff537d6bfc5a78 FAILED again on Default mission completes ship return and safe touchdown; telemetry matches #1045. Android APK export produced no artifact. This update does not change gameplay code.
- Tests run as part of this documentation update: none. CI #1058 is evidence from the starting HEAD, not a test of this documentation commit. Refresh the next workflow run separately.
- Next action: diagnose the repeated end-to-end mission failure without weakening the assertion; then implement the new V1 requirements in small tested slices, maintaining coordinated Starship/Super Heavy and Saturn V progress.

## Entry template

### YYYY-MM-DD — Short task title
- Branch / starting commit:
- Commit(s):
- Objective:
- Changes made:
- Tests actually run:
- Successful results:
- Failed results / logs:
- Not run / unverified:
- Decisions and rationale:
- Remaining work / next exact action:

## 2026-12-08 — Clarification: 2D camera with existing 2.5D sprite presentation

- Starting branch/HEAD: development / 75baadebbc382d5d3fcd0005dbac315538f2b381.
- During final consistency review, identified that the user's selected decision was to retain a strict 2D camera and orbital map, not to remove the already approved sprite-based 2.5D visual depth cues.
- Corrected AGENTS.md, DEVELOPMENT_PLAN.md, AI_HANDOVER.md, AI_INSTRUCTIONS.md and VEHICLE_COMPLETION_MATRIX.md to preserve layered/directional sprite depth cues and axial-roll sheets while prohibiting 3D scenes, meshes, cameras, physics and a 360-degree free camera.
- Also reconciled the older V1 scope bullets in DEVELOPMENT_PLAN.md: four persistent Earth-based Worlds and V1 dynamic weather are no longer listed as excluded; Starbase is the first playable location and the full location catalogue releases in phases.
- CI #1059 (ID 48186346329) on the preceding documentation commit 75baadebbc382d5d3fcd0005dbac315538f2b381 was IN PROGRESS at the time of this correction. Run #1058 remains a confirmed failure. No tests were executed by this documentation correction.
- This is a documentation clarification only; no gameplay implementation or QA status is promoted.
## 2026-12-08 — CI checkpoint refresh after scope reconciliation

- Starting branch/HEAD: development / 649cbc5f422790d9cb7ed16492ccda3bd5dbde5d.
- Run #1059 (ID 48186346329) completed FAILED on the same end-to-end Ship safe-touchdown assertion as #1045 and #1058. Telemetry was identical: Ship not landed, booster catch not seen, mission plan still running at 156326.953125 m and 7580.74267578125 m/s. No APK/checksum artifact was produced.
- Run #1060 (ID 48186688078) was QUEUED on commit 649cbc5f422790d9cb7ed16492ccda3bd5dbde5d at the time of observation.
- Updated AI_HANDOVER.md and QA_TEST_REGISTER.md with the observed run outcomes. No source code or tests changed and no tests were executed in this documentation-only checkpoint.
- Next action remains root-cause diagnosis of the repeated end-to-end mission failure, then implement approved V1 scope in tested slices.

## 2026-12-08 — Ten-minute work cadence and practical shift handover

- Starting branch/HEAD: development / e3f9288ce08e4e45f0f914a280e98c13e206081a.
- User explicitly requested check-ins at least every 10 minutes during active development, with each interval ending in a coherent code submission/commit and a refreshed handover explaining the exact point reached and next action.
- Added the cadence to AGENTS.md and docs/AI_INSTRUCTIONS.md. Expanded docs/AI_HANDOVER.md with a practical job sheet, exact current blocker, source/test/CI links and repository map.
- Handover points directly to the failing end-to-end test, simulator, flight plan, Ship entry/landing, booster recovery/catch systems, focused regression tests and project docs.
- Documented that autonomous background wake-ups/check-ins cannot be guaranteed after a chat/session closes. The 10-minute cadence applies during active work; the committed handover bridges sessions.
- Documentation-only update. No simulation source/tests changed. No tests/builds run. Latest observed CI before this commit: #1061 (48186845597) in progress on starting HEAD e3f9288ce08e4e45f0f914a280e98c13e206081a.
- Next task remains diagnosis of integrated Starship/Super Heavy mission failure. Do not weaken acceptance assertion.

## 2026-12-08 — Integrated Starship mission diagnostics and Ship return fixes

- Working branch: `development`; source HEAD before this documentation checkpoint: `35da28d98380f391122a07cca122cb011de4db91`.
- Added end-to-end telemetry in commits `6906861`, `98b3cc0`, `d64e125` and `2cdde3c`: propellant at flight-plan transitions, Ship/booster state, guidance phase/attitude, periapsis and periodic return traces.
- Root cause of the original Ship failure: deorbit guidance re-armed repeatedly when orbital speed oscillated around the deorbit threshold. The first burn had already produced a predicted periapsis below Earth's surface, but subsequent re-arming consumed propellant and disturbed the return trajectory.
- Implemented a one-way deorbit completion latch in `simulation/entry_guidance.gd`; added tests for no re-arm after target speed and reset for a new flight. Persisted this state through simulator `to_dict/from_dict` and added save/load regression coverage.
- The next CI run, #1067 (ID `48189877727`), still failed touchdown because the landing controller shut down at ground contact with horizontal speed ~3.67 m/s.
- Implemented a landing shutdown condition requiring both vertical and horizontal touchdown speeds to be within 2 m/s. Added regression tests proving thrust remains active at ground contact when horizontal speed is unsafe, and cuts only when both components are safe.
- CI #1068 (ID `48190276732`) passed the end-to-end Ship touchdown test. Report: landed=true, altitude=0 m, speed=1.999948 m/s, remaining propellant=0 kg. This is a Ship-only acceptance pass with no landing reserve; improve reserve margin later.
- **Important limitation:** #1068 reported `booster_catch_seen=false`, `booster_caught=false`, booster downrange ~329,610 m and zero propellant. The current default flight plan ends at `CUTOFF` and does not wait for catch; the current test therefore does not prove full stack recovery.
- Workflow #1068 overall FAILED at Android export because Godot 4.4.1 Android export templates were missing from the CI container. No APK artifact was produced.
- No physical Galaxy A15 test was run.
- Next action: diagnose booster propellant/thrust-vector/trajectory, make the default mission wait for a real tower catch, assert `booster_caught` in the end-to-end test, then repair CI export-template installation. Continue Saturn V in a balanced wave after this recovery gate.



## 2026-12-09 — End-to-end test parser fix and Saturn V Apollo 16 plan QA

- Starting HEAD: `c2d8cd1f76dde5d5ab99889e39453882d4538ffc`.
- Code commits: [`faf3dc2`](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/faf3dc2cd787f615a2deb0d01cdaac49b0f22474) explicitly types the booster aerodynamic-deceleration telemetry value; [`10b85d8`](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/10b85d8a23abf31de93491cec244471b71f95d1b) adds Saturn V Apollo 16 mission-plan QA assertions; [`f76f077`](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/f76f07724c90e56d4cecb59922a094e0eaeb5028) adds the missing FlightPlan preload and clarifies the coast assertion.
- CI #1083 (run `48197270768`) failed before the end-to-end mission executed: Godot could not infer the type of `booster_max_aero_deceleration` at line 65 of `qa/test_mission_end_to_end.gd`. Earlier steps 4–24 passed, including the booster guidance, tower registry, catalogue and aerodynamic tests.
- CI #1084 (run `48198522494`) was cancelled. CI #1085 (run `48198627923`) was queued on intermediate commit `10b85d8`, before the preload correction; it is not validation of current HEAD `f76f077`.
- Tests executed for commits `faf3dc2`, `10b85d8` and `f76f077`: none confirmed yet. The new Saturn V assertions are implemented but not yet automated-tested.
- Scope: no simulation physics or mission acceptance criteria were changed; no APK or device test was produced.
- Next: validate the latest commit in CI, then continue the Saturn V mission/assembly wave independently of the Starship booster recovery diagnosis.


## 2026-12-09 — Mandatory handover gate and GitHub issue lifecycle

User requirement: every new AI session/context reset must read the live handover, and no unresolved issue or fix may be lost. Added repeated session-entry rules to AGENTS.md, docs/AI_INSTRUCTIONS.md and docs/AI_HANDOVER.md. Added a CI gate requiring docs/AI_HANDOVER.md to change in every pushed commit/PR and a PR attestation checklist. Opened issues #27 (integrated Super Heavy recovery/catch), #28 (Saturn V S-IC thrust discrepancy) and #29 (Saturn V Apollo 16 executable mission). All remain OPEN until measurable acceptance criteria are verified. Historical parser failures and fix commits are preserved; no gameplay test was executed by this policy/documentation change.


## 2026-12-09 — End-to-end mission now executes; booster recovery acceptance fails

- CI #1088 / run 48198887650 on commit 6e849f3 compiled and executed qa/test_mission_end_to_end.gd, then failed the acceptance assertion that the default mission waits for both Ship touchdown and Super Heavy catch.
- Actual report: Ship landed; mission_complete=false; plan_running=true at step 7 BOOSTER_RECOVERY. Booster final position approximately [39,759 m, 0 m], propellant 0 kg, velocity approximately [0.99 m/s, 0 m/s], recovery phase TERMINAL, active engine count 13 despite empty tanks. Run URL: https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48198887650.
- Updated issue #27 with exact evidence. Root-cause hypothesis is booster downrange targeting/boostback and fuel budget; this is not yet established. Next action is bounded inspection of report generation and booster guidance inputs/trajectory before changing physics.
- Current CI #1089 / run 48200318550 on d58c838 is in progress and contains the handover gate; no result claimed.


## 2026-12-09 — Handover CI gate environment fix

- CI #1089 / 48200318550 on d58c838 failed before tests in scripts/verify_ai_handover_gate.sh. Exact error: `fatal: detected dubious ownership in repository` (exit 128) because Godot CI executes inside a container under a different UID than checkout owner.
- Root cause is Git safe.directory configuration, not the handover gate logic. Added `git config --global --add safe.directory "$PWD"` to the gate script, scoped to the Actions workspace.
- CI #1090 / 48200505714 on 761b1b8 was queued before this correction. The correction is awaiting a new CI run; no gate pass claimed.


## 2026-12-09 — Handover gate safe-directory fix committed

- Commit [d722b45](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/d722b450aa2e982fda93fd41f012c64941cf432b) adds the Actions checkout workspace to Git safe.directory before the gate inspects commit changes.
- CI #1091 / 48200631164 is pending on this exact commit. CI #1090 / 48200505714 is an older commit and does not validate the correction.
- Issue #27 remains an actual end-to-end failure with the booster out of catch range and out of propellant; #28 and #29 remain open.


## 2026-12-09 — CI #1092 recovery trace diagnosis and first dynamic-braking correction

- Starting HEAD: `5095bab5f93496be9436c0bf728619b351fd5d2c`, branch `development`.
- CI [#1092 / 48200707406](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48200707406) passed the mandatory handover gate and all focused tests through entry guidance, then failed the end-to-end Super Heavy catch/mission-completion assertions. Android export was skipped.
- Full report trace shows separation at t=132.3 s, x=37,546.9 m, y=68,191 m, speed=1,720.17 m/s and 400,550 kg propellant. At t=200.1 s booster propellant was 112,333.7 kg; at t=300.1 s 109,697.2 kg; at t=400.1 s altitude was 78,330.9 m, velocity [-227.0, -1,250.9] m/s and propellant 103,709.5 kg. At t=500.1 s the booster was at ground level near x=-1,389.6 m, horizontal velocity +94.1 m/s and 6,964.6 kg propellant. By t=600.1 s propellant was zero. The old ground clamp then allowed the un-caught booster to slide downrange, producing the misleading final x≈39.8 km.
- Root cause in the current implementation: recovery entered zero-thrust ENTRY throughout 5–50 km and only armed the landing cluster at a fixed 5 km, without accounting for descent stopping distance or attitude reorientation time. Horizontal target speed also lacked a stopping-distance cap. Ground contact was not made a terminal failed-recovery state, and engine count could remain 13 after fuel depletion.
- First correction in this checkpoint: compute a dynamic powered-braking window from vertical/horizontal stopping distance and attitude turn time; command attitude alignment before relighting; bound horizontal approach speed by time-to-ground and stopping distance; provide available 13-engine thrust to the guidance calculation while keeping engines off during ENTRY; report zero active engines when propellant is empty; stop and record un-caught ground contact instead of allowing post-impact sliding.
- Added focused guidance regression cases and improved end-to-end trace sampling/ground-contact assertions. These are implementation changes only until CI executes them.
- No runtime fuel quantity, engine thrust figure, catch radius, catch speed or acceptance tolerance was changed. No APK/device result is claimed.


## 2026-12-09 — CI #1093 regression-fixture correction

- Run [#1093 / 48204356187](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48204356187) on commit `2605817875400309ef1f514b998ab5d8fd2e3566` passed the handover gate and all earlier checks through orbital guidance. The new booster guidance test failed one assertion; all later test jobs were skipped.
- The fixture supplied 28 km altitude while its own controller output calculated a landing start altitude near 25.6 km. It incorrectly expected LANDING while the test state was still above the computed threshold.
- Corrected the fixture to 24 km. No recovery controller, vehicle parameter, fuel quantity, or acceptance threshold was changed in this correction. Full mission validation remains pending.


## 2026-12-09 — Saturn V F-1 reference-condition reconciliation and executable Apollo 16 QA

- NASA Apollo 16 Press Kit page 139 reports S-IC stage liftoff thrust 34,356,850 N. NASA SP-4545 Appendix C reports F-1 engine ratings of 1,522,000 lbf sea level / 1,748,200 lbf vacuum and 265.4 s sea-level / 304.1 s vacuum Isp.
- The vehicle-family catalogue already stores separate S-IC stage values: 34.360 MN sea-level (rounded from the press-kit liftoff value) and 38.881905 MN vacuum (five F-1 vacuum ratings). The 38.881905 MN value was not a sea-level value. The Apollo16 reference dossier incorrectly compared it with the press-kit liftoff value and also mislabeled 304.1 s as sea-level Isp.
- Corrected the Saturn catalog-only manifest to expose explicit sea-level/vacuum thrust and Isp fields; corrected the reference dossier and added the NASA F-1 source. Runtime physics values in the vehicle-family catalogue were not changed.
- Added assertions against the actual configured VehicleStage for separate S-IC thrust/Isp conditions.
- Added a full executable Apollo 16 mission test: three stage separations, parking-orbit insertion, 9,217 s coast, one S-IVB restart, TLI, spacecraft payload separation and final cutoff. CI will produce a `SATURN_V_APOLLO16_MISSION_REPORT` with step transitions if it fails.
- #28 and #29 remain OPEN pending CI validation; no mission completion or device result is claimed.


## 2026-12-09 — CI #1094 test-harness parse correction

- CI [#1094 / 48204682634](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48204682634) passed the handover gate and all focused tests, including the new booster recovery regression. It failed before executing the end-to-end mission because GDScript could not infer the type of `early_recovery_sample` in `qa/test_mission_end_to_end.gd`.
- Added an explicit `bool` type annotation. This run provides no new booster trajectory evidence.
- Parent commit a3cfd94 also adds S-IC reference-condition tests and a full Apollo 16 mission execution test; both await the next CI run.


## 2026-12-09 — CI #1096 parser fix and Apollo 16 stage-specific S-IC thrust range

- CI [#1096 / 48205084605](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48205084605) passed the handover gate and all focused checks through entry guidance, including booster recovery guidance. The modular content-registry test failed to parse because GDScript could not infer `saturn_payload_active` and `saturn_mission_complete`; no Apollo mission or Starship end-to-end flight ran. Both declarations now have explicit bool types.
- Additional Apollo 16 Press Kit review found the SA-511 S-IC thrust range: 34,356,850 N at lift-off and 40,576,160 N at center engine cutoff. NASA F-1 engine characteristics give a generic per-engine vacuum rating of 1,748,200 lbf (five-engine total 38.881905 MN). This generic engine rating is not the mission-specific S-IC CCO value.
- Updated the runtime S-IC stage component to use the Apollo 16 stage-level liftoff and CCO endpoints; retained the generic F-1 nominal vacuum rating in the engine component/reference dossier only. Corrected dossier notes and added a FlightBody density-interpolation regression probe. No F-1 specific impulse values changed.
- The Apollo 16 full-mission test and #27 integrated recovery test remain unexecuted until the current parse fix passes CI.


## 2026-12-09 — CI #1097 Apollo 16 first-flight diagnosis and plan correction

- CI [#1097 / 48205461634](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48205461634) passed the handover gate and focused tests through entry guidance. The content-registry test verified the S-IC runtime thrust/Isp and atmosphere-interpolation assertions, then failed the executable Apollo 16 mission. The Starship end-to-end test was skipped.
- Mission report at failure: S-II separation occurred at t=279.6 s and altitude 185,021.9 m, but horizontal speed was only 1,676.5 m/s and vertical speed 799.4 m/s. The S-IVB entered parking-orbit insertion with its full 106,821 kg propellant load and could not make up the missing orbital energy. At t=759 s the vehicle was at ground level, still on step 8; no orbital insertion, coast, restart, TLI or payload separation completed.
- Root cause: S-II plan step used altitude-only `AUTOPILOT_TARGET_ALTITUDE`; it staged at 185 km without checking horizontal orbital velocity. Added `prograde_transfer` mode selection to OrbitalGuidance and a partial orbital-insertion mode that controls altitude/vertical speed while targeting 6,500 m/s horizontal speed. S-II now reaches this intermediate target before separation; S-IVB completes circularisation; TLI remains prograde-only.
- The same run exposed the recovery ground-contact detector classifying the expendable S-IC as Super Heavy. Ground-contact failure recording now runs only while booster recovery is active.
- Added partial-insertion unit tests, flight-plan validation for partial speed targets, expendable-stage event assertion, and expanded booster trace telemetry. CI pending.


## 2026-12-09 — CI #1098 telemetry scope correction

- CI [#1098 / 48206207106](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48206207106) failed at startup smoke test because sample export referenced the substep-local `booster_throttle` outside its scope. The in-loop sample already records commanded throttle; removed the invalid duplicate assignment.
- No project QA or mission simulation ran in #1098. The S-II partial orbital insertion and expendable-stage ground-contact fixes in parent abd5f2c remain unverified pending a clean CI run.


## 2026-12-09 — Apollo 16 NASA event timeline correction

- NASA's Apollo 16 Timeline and Launch Vehicle Propellant Usage tables were added to the SA-511 reference dossier. The prior 9,217 s value was incorrectly treated as coast duration; it is the mission elapsed time of TLI ignition. Parking-orbit insertion is at 716.21 s and TLI ignition at 9,216.50 s, so the coast is 8,500.29 s.
- Apollo 16 plan now uses published S-IC separation altitude/velocity/time constraints, S-II partial insertion target 6,980 m/s at 174,161 m, parking orbit insertion at 172,914 m, TLI target 10,840 m/s, and post-TLI coast 4,796.68 s to CSM/LM ejection at 14,355.1 s.
- Velocity targets convert NASA Earth-fixed values to the simulator's inertial horizontal frame by adding approximately 409 m/s for Earth rotation at Kennedy Space Center latitude. Event points are discrete references, not a continuous telemetry reconstruction.
- Added flight-plan validation for minimum step duration, combined altitude/speed/duration completion checks, and regression assertions for the published event targets. Centre-engine cutoff schedule (S-IC 137.85 s; S-II 461.77 s) remains a documented next fidelity task, not yet implemented.


## 2026-12-09 — CI #1100 stale Apollo TLI assertion

- CI [#1100 / 48207580904](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48207580904) passed the handover gate, JSON configuration validation and project import. Flight-execution test then failed one stale assertion expecting 10,850 m/s for Apollo TLI. The NASA-aligned plan now targets 10,840 m/s.
- Updated the regression assertion to check 10,840 m/s and prograde mode; added explicit 8,500.29 s parking-orbit coast and 4,796.68 s post-TLI ejection-coast checks. Content-registry, Apollo full mission and Starship E2E tests did not run in #1100.


## 2026-12-09 — CI #1101 Apollo staging assertions

- CI [#1101 / 48208043881](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48208043881) passed handover gate, JSON validation, project import and Flight Execution. Vehicle Staging failed three stale expectations: 16 steps, 9,217 s parking coast and 10,850 m/s TLI.
- Updated the expected sequence to 17 steps, 8,500.29 s coast and 10,840 m/s TLI; added a regression assertion for the 4,796.68 s post-TLI coast to CSM/LM ejection. Later suites did not run in #1101.


## 2026-12-09 — Sequenced development-only backlog

- Added `docs/DEVELOPMENT_BACKLOG.md` with an ordered implementation queue covering the two active vehicle programmes, shared propulsion/planning/telemetry systems, four Worlds, dynamic weather, launch sites, vehicle Hangar, mission selection, 2D HUD/presentation, family catalogue and Android preparation.
- The backlog explicitly separates coding from deferred validation batches. It does not waive required tests, permit weakened assertions or allow implementation to be described as verified. GitHub Actions still runs automatically when triggered by pushes.
- Current blocking evidence from CI #1102: Apollo 16 S-IC propellant reached zero at t=157.2 s, altitude 80,379.7 m, velocity 1,812.8 m/s horizontal / 1,252.7 m/s vertical; plan remains at step 2 with no S-IC separation. Next code task is S-IC engine/cutoff sequencing and transition diagnosis, not adding fuel.
- This was a documentation-only task; no gameplay source, data or tests changed and no tests were run in this update.


## 2026-12-09 — Apollo 16 timed engine-group cutoff implementation (development-only checkpoint)

- Starting branch: `development`; starting HEAD: `426d3be7da7c99e06de48cb7a989eea977c16f76`.
- Implementation commit: [df8a71f](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/df8a71ff61139467ae5935f5f33a25e0d235a8dd).
- Implemented a separate planned engine-cutoff state in `VehicleStage`, distinct from engine failures. Cutoff indices persist through stage serialization and reduce active engine count/thrust/propellant flow.
- Added atomic engine-group cutoff journalling to `VehicleStack`; validated per-plan timed cutoff events; simulator scheduling, processed-event persistence and telemetry fields.
- Added NASA-timeline event schedules to the Apollo 16 ascent plan: S-IC centre cutoff 137.85 s, S-IC outboards 161.78 s, S-II centre cutoff 461.77 s and S-II outboards 559.54 s. Stage separations remain separate plan actions.
- Added static regression assertions for cutoff semantics, invalid/duplicate index rejection, save/restore and schedule values.
- Starship/Super Heavy source and recovery logic were not changed in this slice; OPEN #27 remains unproven. Next implementation slice returns to booster recovery to keep both active vehicle programmes balanced.
- Tests/build/APK/device checks: NOT RUN by user request. No runtime correctness is claimed. Latest pre-change CI #1103 failed in modular content registry tests; it is not evidence about this commit.


## 2026-12-09 — Super Heavy recovery fuel-budget diagnostic implementation

- Starting branch: `development`; starting HEAD: `18014fa4fa5364a34cb62f6dd0a388b2c234ed25`.
- Implementation commit: [46cef23](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/46cef236b4bed40d743274c7aaca537ad5f72d3a).
- Added `simulation/recovery_fuel_budget.gd`, a pure ideal rocket-equation diagnostic using dry mass, remaining propellant and specific impulse.
- Integrated the diagnostic into booster recovery guidance and FlightSimulator telemetry. The current metric covers the current commanded velocity correction only; it is not a trajectory-wide return budget or a guarantee of catch feasibility.
- Added advisory budget assertions to `qa/test_booster_recovery_guidance.gd`. No controller gating, fuel increase, catch-tolerance change or abort decision was added.
- Tests/build/APK/device checks: NOT RUN by user request. CI #1106 / 48211386780 was observed IN PROGRESS on this code commit; no result is claimed. Earlier CI #1104 and #1105 were cancelled as later pushes superseded them.
- Issue #27 remains OPEN / NOT FIXED; issue thread updated with the implementation boundary and next work.
- Saturn V timed engine cutoffs from [df8a71f](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/df8a71ff61139467ae5935f5f33a25e0d235a8dd) remain IMPLEMENTED — NOT AUTOMATED TESTED. Both vehicle programmes remain active and are not ready for joint QA.


## 2026-12-09 — Super Heavy ballistic terminal-state budget

- Starting branch: `development`; starting HEAD: `100b69d2a2ef5df62603d692f18d8d2bdf0c06c4`.
- Implementation commit: [7c4ab9b](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/7c4ab9b977cec9a566ddafe5d05d7422b8562a47).
- Added a bounded 2D ballistic no-thrust descent forecast using existing atmosphere density, drag, Earth gravity and local-curvature terms. It reports predicted catch-altitude position/velocity and separate drag/gravity delta-v contributions.
- Added an advisory ideal-rocket-equation lower-bound estimate for terminal-velocity correction, with actual dry mass/propellant/Isp and recovery cluster thrust/count; includes predicted downrange error and estimated burn duration.
- Scope is explicitly diagnostic: no lift/grid-fin forces, wind, attitude-dependent aerodynamics, powered trajectory optimisation, positional steering or validated landing reserve. No automatic control change or abort.
- Added forecast and terminal-budget assertions in `qa/test_booster_recovery_guidance.gd`. Tests/build/APK/device checks NOT RUN by user request.
- CI #1110 / 48212101426 was observed IN PROGRESS on code commit 7c4ab9b; #1107–#1109 were cancelled as later pushes superseded them. No test result is claimed.
- Issue #27 remains OPEN / NOT FIXED; issue thread updated with the model boundary. Saturn V issue #29 remains OPEN / not mission-validated.


## 2026-12-09 — Apollo 16 engine cutoff schedule placement correction

- Starting HEAD: `3ca0c76ce3e684e48309a4f78459db46e07bafbe`.
- Static review found the prior duplicate-anchor edit had placed the NASA Apollo 16 engine cutoff schedules in the separate Saturn V Earth-orbit test plan. Corrected in [c43aa80](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/c43aa808096b9721e3e10cd07e482bfc72be9839): removed Apollo-specific schedules from the Earth-orbit test plan and placed them in the Apollo 16 lunar mission plan.
- Existing `qa/test_vehicle_staging.gd` assertions inspect the Apollo 16 plan's S-IC/S-II ascent steps, so the correction restores alignment between implementation and regression fixtures.
- No tests/build/APK/device validation run. CI #1112 / 48212488279 observed IN PROGRESS on this correction commit; no result claimed.


## 2026-12-09 — AFK implementation wave checkpoint

- Working branch: `development`; code checkpoint [837ff0b](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/837ff0bd186bc74eca9f7fa74af9ab6799a58494).
- Saturn V: separate planned engine cutoffs from failures; schedule NASA Apollo 16 S-IC/S-II centre and outboard cutoffs; correct schedule placement to Apollo lunar plan; add mission elapsed interlocks for stage separation, ignition, S-IVB first cutoff/restart/TLI cutoff and spacecraft ejection; hold manual throttle at zero during delayed ignition; preserve 200 coast substeps while reducing final substep dt.
- Starship/Super Heavy: add ideal rocket-equation budget from detached booster mass/propellant/Isp; include actual recovery-cluster thrust/count and estimated burn duration; add bounded 2D ballistic no-thrust forecast using atmosphere drag, gravity and curvature; add terminal-velocity lower-bound propellant estimate and burn-window margin. Diagnostic only, not a catch proof or abort controller.
- Static review corrections: Apollo cutoff schedules were moved out of the Earth-orbit test plan into the Apollo 16 lunar plan; timed ignition interlock no longer assigns an out-of-scope function parameter.
- Automatic CI evidence: #1113 failed at modular content registry tests (undiganosed); #1114/#1117 failed integrated flight execution on the 200-substep coast assertion (corrected in 761eee2); #1118 failed to compile because `manual_throttle` was not in scope (corrected in 837ff0b); #1120 / 48214018283 was IN PROGRESS on 837ff0b when this log was updated.
- No manual tests, Godot runs, APK export, install or device QA performed in this session. User requested implementation-only work. Do not claim the code passes until the later paired QA batch.


## 2026-12-09 — accelerated coast regression expectation correction

- Automatic CI #1120 on 837ff0b reached integrated flight execution; the sole reported failure was the old coast test expecting a 5-second mission coast with 200x scaling to advance 20 seconds.
- The new simulator contract intentionally ends the coast at the configured event boundary while retaining 200 substeps and shortening the final substep dt. Updated `qa/test_flight_execution.gd` to assert 5.0 s completion without overshoot in [2b3fdb5](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/2b3fdb53a663cc4ce21a32815e401a2034f90e2e).
- No manual test run. CI #1121 / 48214200701 was IN PROGRESS on the preceding docs checkpoint when this entry was written; the test-fixture commit awaits its own automatic CI.


## 2026-12-09 — Super Heavy attitude-slew burn-window refinement

- Starting HEAD: `9d3d6c613f3557f9b103c2565fe768310d836e4e`.
- Implementation commit: [404e942](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/404e942cf16af0ba831a8dd10fc0b74ee362382f).
- Recovery lower-bound budget now subtracts controller-estimated attitude turn time from the no-thrust ballistic descent window. Boostback uses the horizontal attitude target, entry uses flight-path alignment, and landing uses the powered braking vector.
- Remaining model limitations: constant rate-limit turn estimate only; no attitude acceleration/transient, powered trajectory integration, grid-fin lift/wind, tower-relative positional steering or validated landing reserve. Advisory only, no controller/abort changes.
- Added regression assertion in `qa/test_booster_recovery_guidance.gd`; NOT RUN. CI #1124 / 48214574155 was PENDING on 404e942 at log update.


## 2026-12-09 — Orbital ascent radial-thrust feasibility correction

- Source commit: [4f338cd](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/4f338cd1ea619e1079ae5c52717e05b071dfc2e4); regression commit: [c475b4e](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/c475b4e6663b14752bc9b1b5e79e4dbb5536c6ad).
- In non-prograde orbital insertion, the controller now retains the raw radial acceleration request but clamps the applied radial thrust to zero when negative. Pitch and throttle are computed from the feasible tangential/radial command; negative radial demand therefore cannot command the powered vehicle below the local horizon. TLI prograde logic remains unchanged.
- Added regression assertions for positive-radial orbit raising, upper-hemisphere pitch, high-vertical-speed S-II radial saturation, and separation of requested versus applied radial acceleration.
- No mission schedule, historical event time, mission acceptance threshold, vehicle mass/fuel or catch tolerance was changed.
- No manual tests, Godot import, build, APK export/install or device QA were run. CI #1133 / 48218460614 on the intermediate source commit was CANCELLED; CI #1134 / 48218495723 on the test commit was IN PROGRESS when checked. Automated validation remains pending.
- Apollo 16 issue #29 remains OPEN / NOT VALIDATED; Super Heavy issue #27 remains OPEN / NOT FIXED. The controller correction is implemented but not yet proven to restore the historical S-II cutoff state.


## 2026-12-09 — Apollo 16 orbital guidance thrust allocation correction

- Starting branch/HEAD: development / ce67fe2028b5148a44863f18b6b17c50b37c8223.
- CI evidence inspected: Android and QA Foundation #1135 (run 48218574266) failed in the Apollo 16 integration assertions. The actual mission report reached S-II separation at t=559.6 s with altitude 82,246.8 m, horizontal velocity 6,166.1 m/s and vertical velocity -110.9 m/s. S-IVB then remained in orbital insertion, exhausted its 106,821 kg propellant and the mission stopped at t=1,043 s near ground level. This is an observed integrated trajectory failure.
- Also corrected stale content-registry test expectations: the active Apollo plan has 17 steps, the researched parking-orbit coast is 8,500.29 s, and the TLI target is 10,840 m/s. Removed synthetic altitude jumps that bypassed mission-time-gated engine cutoffs and staging; the real integrated mission remains the stage-event acceptance path.
- Guidance change: non-prograde orbital insertion now allocates available thrust to the requested radial component first, capped by actual thrust/mass acceleration, and uses only remaining vector capacity for prograde acceleration. Raw requested horizontal/radial acceleration remain available; applied components and tangential saturation are exposed for diagnosis. This addresses the observed S-IVB case where horizontal speed demand could consume the thrust vector while the vehicle was below target altitude and descending.
- Regression coverage added for radial-priority recovery at the observed S-IVB state, bounded acceleration, and no tangential thrust when radial demand saturates the engine.
- No local Godot tests, builds, APK export, or device tests were run in this session. CI on the resulting commit is the next automated validation; no pass is claimed.
- Starship/Super Heavy issue #27 remains OPEN / NOT FIXED. Saturn V issue #29 remains OPEN / FAILED INTEGRATED MISSION pending new CI evidence. NASA event times, stage propellant, thrust references, acceptance thresholds and catch tolerances were not changed.
- Next exact task: inspect CI for this commit; if focused orbital guidance passes, use the next Apollo mission report to verify S-II cutoff state and whether S-IVB recovers to the 172,914 m parking orbit. Continue diagnosing any new physical trajectory failure from telemetry, then resume Super Heavy powered-return/catch work in the same tiered wave.


## 2026-12-09 — Apollo 16 orbit-coast failure and gravity-turn/timeline correction

- Starting HEAD: 2eac3c76e6962ac30f702e198d69d4dd322e2a8e. CI #1138 / run 48417926116 passed the radial-priority orbital-guidance regression but FAILED the integrated Apollo mission.
- Trace: S-II separation t=559.6 s, altitude169,230.9 m, horizontal speed6,031.2 m/s, vertical speed+2.84 m/s. S-IVB insertion completed t=899.4 s at altitude169,676.5 m, horizontal speed7,783.2 m/s, vertical speed+1.63 m/s, with40,485.7 kg propellant. The 8,500.29 s coast decayed to ground; S-IVB restarted at t=9,216.5 s but no TLI/payload separation occurred.
- The osculating two-body state at coast start has periapsis below Earth's surface. The previous 25 m/s insertion tolerance accepted an orbit that could not survive the coast.
- NASA dossier records S-IVB first-burn cutoff706.21 s and Earth-orbit insertion716.21 s; the previous plan incorrectly used716.21 s as the cutoff and omitted the ten-second interval. S-II was ~949 m/s below its 6,980 m/s inertial target; S-IC separation was ~970 m/s below its 2,784 m/s target.
- Current implementation: Apollo S-IC gravity-turn progression changed to square-root altitude shaping (0.5 exponent); autopilot reports desired pitch for regression visibility; parking-orbit tolerances tightened to2 m/s horizontal and vertical; S-IVB first-burn cutoff706.21 s, ten-second coast and TLI cutoff9558.42 s represented as explicit engine events. Mission QA now requires all three orbital insertion phases.
- No NASA event time, source thrust/mass/propellant value, acceptance threshold or catch tolerance was weakened. New changes are NOT AUTOMATED TESTED until CI completes. Issue #29 remains OPEN; #27 remains OPEN / NOT FIXED.


## 2026-12-09 — CI #1139 test-fixture correction

- Commit a7670f985e59e951c4f7151f4fe874434c82ddda was compiled and imported successfully. New gravity-turn shaping assertions passed.
- CI #1139 / run48419252060 failed one legacy flight-execution assertion because it still required a standalone `SHUTDOWN_ACTIVE_STAGE` action. The Apollo plan now represents first-burn and TLI cutoff as timed engine-group events on their insertion steps. Updated the assertion to check those explicit event records.
- Static review also found the spacecraft ejection assertion still indexed the old 17-step plan; it now checks step14 in the 16-step plan.
- No Apollo integrated mission test ran in #1139 because the earlier flight-execution test stopped the workflow. The new physics/timeline changes remain NOT AUTOMATED TESTED. Next CI must reach staging and modular content registry.


## 2026-12-09 — CI #1140 vehicle-staging index correction

- Commit6eeaff69b974f14ec220bfb4e31c3546540d3d3d passed project import and the integrated flight-execution suite, including the new gravity-turn progression assertion.
- CI #1140 / run48419633713 then failed one vehicle-staging assertion because the post-TLI coast duration was still read from step14; in the corrected 16-step Apollo plan it is step13, while spacecraft ejection is step14. Updated the assertion to the correct step.
- The modular content registry/Apollo integrated mission did not run in #1140. New S-IC and S-IVB physics/timeline changes remain NOT AUTOMATED TESTED.


## 2026-12-09 — S-IVB relight engine-state defect identified

- CI #1141 / run48419955984 executed the Apollo mission test for the first time after the fixture corrections. It failed with two linked physical/state issues.
- S-IC with exponent0.5 reached separation t=161.8 s at altitude63,471.4 m, horizontal speed2,320.3 m/s and vertical speed732.4 m/s. S-II separation t=559.6 s was altitude108,332.9 m, horizontal speed6,333.3 m/s and vertical speed33.5 m/s. The S-II insertion target was not achieved.
- S-IVB first-burn cutoff correctly occurred at706.3 s with altitude112,803.9 m, horizontal speed7,038.2 m/s, vertical speed30.4 m/s and75,022.3 kg propellant. Coast start at716.3 s was not a viable parking orbit; the 8,500.29 s coast decayed to ground.
- At TLI restart, 75,022.3 kg remained, but the scheduled TLI cutoff failed: planned engine cutoffs are stored persistently in `cutoff_engine_indices`, and `VehicleStack.restart_active_stage()` did not clear them. The restart event was recorded, but active thrust remained0 N. This is a confirmed engine lifecycle defect.
- Fix in this checkpoint: restart clears planned cutoff state, preserves failed-engine state, and journals the reactivated engine indices/active count. Added a regression using a planned engine-group cutoff followed by restart and verifies available thrust is restored.
- S-IC/S-II trajectory still needs tuning against NASA event endpoints. No stage mass, thrust, propellant, event time or acceptance criterion is changed. New restart fix is NOT AUTOMATED TESTED until CI.


## 2026-12-09 — Manual restart path centralised on stage lifecycle

- While CI #1142 was running, code review found the manual-throttle relight path in `FlightSimulator._sync_active_stage_controls()` still duplicated restart logic and bypassed `VehicleStack.restart_active_stage()`. A planned cutoff therefore remained latched during a manual relight, despite the stack-level fix.
- Manual ignition/restart now calls the shared simulator lifecycle methods. Restart eligibility is checked independently of current available thrust so a restartable engine can relight after its planned cutoff; propellant and genuine engine failures remain hard constraints. The stack also rejects a restart when every engine has genuinely failed.
- The vehicle-staging regression exercises the manual-throttle relight after a planned engine-group cutoff and verifies active engine count/thrust restoration. This is a separate path from Apollo's explicit `RESTART_ACTIVE_STAGE` plan action.
- CI #1142 was still in the vehicle-staging step when this review found the bypass. Its outcome is recorded separately; this new correction is NOT AUTOMATED TESTED until the next CI.


## 2026-12-09 — CI #1143 GDScript type-annotation correction

- CI #1143 / run48421285926 failed at startup smoke-test import. GDScript could not infer four booleans in the refactored manual restart path because the active-stage object is dynamically typed. Added explicit `: bool` annotations for `has_propellant`, `restart_available`, `can_request_thrust` and `can_thrust`.
- No physics test ran in #1143. The restart lifecycle correction remains NOT AUTOMATED TESTED.


## 2026-12-09 — CI #1144 vehicle-staging execution isolation

- CI #1144 / run48421624430 passed import, startup smoke, flight execution and family-bound profile tests, then remained in `Run vehicle staging tests` for more than six minutes without a completed step or retrievable job log.
- The new regression's only full simulator physics tick was immediately after manual relight. To isolate the lifecycle state transition from unrelated physics/telemetry integration, the test now ignites the stage directly, performs a planned cutoff and shutdown, then calls the exact manual-throttle synchronizer used by `step()`. It still asserts restart count, active engine count, available thrust, commanded throttle and cleared cutoff state.
- This is a test-fixture isolation, not a relaxation of engine lifecycle behavior. CI #1144 is superseded by the follow-up push; no pass is claimed.


## 2026-12-09 — CI #1145 vehicle-staging hang instrumentation

- CI #1145 / run48422343383 reached `Run vehicle staging tests` after import, sprite manifest, startup, flight execution and profile checks passed. The vehicle-staging step remained active without a log artifact.
- Added a 60-second per-step timeout (matching other long-running QA scripts) and three progress markers around the manual restart regression so the next run identifies whether the control synchronizer is the blocking call. This is CI observability and test isolation only; no simulation physics or acceptance changes.
- CI #1145 is superseded by the timeout/instrumentation commit; no pass claimed.


## 2026-12-09 — CI #1146 typed engine-index fixture correction

- CI #1146 / run48422803648 reached the instrumented vehicle-staging test. Import, startup, flight execution and profile tests passed.
- The timeout log identified the actual blocker before the manual restart synchronizer: passing the single-element literal `[0]` to `cutoff_active_stage_engines(Array[int], ...)` produced a GDScript typed-array argument error at `qa/test_vehicle_staging.gd:119`; the script then remained alive until the60-second timeout.
- Replaced the untyped single-element literal with an explicitly typed `Array[int]`. The progress marker confirms the manual control synchronizer had not yet been reached in #1146. Restart path remains NOT VERIFIED until the next CI.


## 2026-12-09 — CI #1145 vehicle-staging hang instrumentation

- CI #1145 / run48422343383 passed import, sprite validation, startup smoke, flight execution and family-bound profile tests, then remained in `Run vehicle staging tests` without a retrievable log artifact.
- Added a 60-second per-step timeout and three progress markers around the manual restart regression so the next run identifies whether the control synchronizer is the blocking call. This is CI observability and test isolation only; no simulation physics or acceptance changes.
- CI #1145 is superseded by the timeout/instrumentation commit; no pass claimed.


## 2026-12-09 — Earth-rotation launch-frame correction and typed QA fixtures

- Apollo reference dossier explicitly states NASA timeline velocities are Earth-fixed and simulator horizontal velocities are inertial, requiring approximately409 m/s at Kennedy. Runtime previously spawned with zero horizontal inertial velocity, making ascent targets/frame comparisons inconsistent.
- Added Earth rotation rate and launch-site eastward velocity initialisation when a launchpad declares latitude. Added Kennedy LC-39A latitude28.6084° and Starbase Pad1/2 latitude25.9973°. The correction does not change engine thrust, propellant, mass or NASA event times.
- Added a deterministic Kennedy rotation-speed test and a simulator launch-state test. Existing tests without latitude retain legacy zero initial velocity until their launchpad metadata is specified.
- CI #1146 exposed an untyped Array literal passed to `Array[int]` engine cutoff; converted the outboard cutoff fixture to an explicitly typed array. Added additional restart-test progress markers to isolate the prior timeout.
- These are implementation changes awaiting CI; they do not establish that Apollo orbital insertion now passes. The previously captured mission ended at112.8km /7.038km/s (before adding the missing rotation), below NASA's172.908km /7.400km/s Earth-fixed first-burn cutoff endpoint.


## 2026-12-09 — S-II ascent radial-velocity profile correction

- Mission trace showed S-II reaching only108.33km at cutoff versus the NASA Apollo16 endpoint174.161km. Root cause identified in guidance configuration: altitude error was converted to a desired radial speed with gain0.0005, yielding only ~55m/s desired climb rate at the beginning of S-II despite a high initial vertical velocity and a fixed NASA cutoff event. The controller then prioritised near-zero vertical speed too early, leaving the stage short of the sourced altitude.
- Increased only the S-II mission's altitude-error gain to0.0025 and expanded the validated controller range to0.005. Desired radial speed remains capped at250m/s; engine thrust, masses, propellant, event times, and acceptance tolerances are unchanged. This is a trajectory-profile correction to be verified, not a claimed result.
- Added profile regression assertion. Full mission CI must confirm S-II cutoff and S-IVB insertion endpoints before accepting the change.


## 2026-12-09 — CI #1149 launch-frame compile correction

- CI #1149 / run48424553569 failed startup smoke because the new launch-state initialisation referenced `FlightModelRef` without declaring the preload in `flight_simulator.gd`. The missing constant has now been added. No simulation tests ran in #1149.
- The earlier FlightModel helper methods are preserved; the launch-site helper is additive. CI #1152 was superseded by this correction before completion.


## 2026-12-09 — CI #1153 launch-rotation fixture correction

- CI #1153 / run48425131425 compiled and passed simulation contracts, then integrated flight execution failed one new assertion: the synthetic Saturn test pad omitted `latitude_deg`, so it correctly retained legacy zero horizontal spawn velocity. Updated the fixture to specify Kennedy latitude28.6084°, matching the test's expectation. No Apollo mission run was reached in #1153.


## 2026-12-09 — co-rotating atmosphere frame and CI handover-gate failure

- Source commit [9235c07](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/9235c07eefc4c6a2cafe4ff122bd140027b9efce) implements a consistent inertial/atmosphere frame: launch-site latitude and rotation-enabled state persist in simulator snapshots; launch state receives eastward inertial velocity; active vehicle, detached stages and booster receive local co-rotating atmosphere wind evaluated at each body's altitude.
- Root cause for CI #1154: the inertial launch velocity (~408.7m/s at Kennedy) was added without co-rotating atmospheric wind, creating a false crosswind at the pad and failing the powered-liftoff assertion. Added max-Q<100Pa and save/load metadata regressions.
- CI #1155 / run48426033892 FAILED before project tests because the commit did not update docs/AI_HANDOVER.md; exact gate message: HANDOVER GATE FAILED: this commit/PR does not update docs/AI_HANDOVER.md. No test result for source commit9235c07. This checkpoint updates the required handover and records the gate failure.
- No local tests, APK export or device tests were run.


## 2026-12-09 — CI #1156 Apollo profile wiring diagnosis

- CI #1156 / run48426720280 passed the mandatory handover gate and all focused suites through catch-tower registry, including flight execution with co-rotating launch atmosphere and vehicle staging/restart tests. It failed the Apollo16 mission assertions in modular content registry.
- Mission report: S-II cutoff110491.73m /6757.74m/s horizontal /31.72m/s vertical; S-IVB first cutoff114875.76m /7524.30m/s horizontal /29.31m/s vertical; 8,500.29s coast decayed to ground; TLI began from ground. S-IVB restart event occurred, but final mission/payload separation did not.
- Root cause for the apparently ineffective S-II altitude-gain change: the prior patch changed the S-II step in configure_saturn_v_earth_orbit_test(), not configure_saturn_v_apollo16_lunar_mission(). The Apollo16 builder still had0.0005. The separate Earth-orbit test profile is restored to0.0005; Apollo16 mission profile now receives0.0025. No propulsion values or event times changed.
- The launch-frame/co-rotating atmosphere correction passed the focused flight-execution test in #1156. Apollo trajectory remains NOT VERIFIED.


## 2026-12-09 — CI #1157 plan validator rejected Apollo radial gain

- CI #1157 / run48427239089 passed the handover gate and early focused tests, then integrated flight execution failed save/restore assertions for launch-frame metadata and Saturn V's three-stage snapshot.
- Root cause: Apollo16 builder uses altitude_gain0.0025, but FlightPlanModel validation still capped the value at0.001. The validator rejected the plan during from_dict, causing simulator snapshot restoration to fail. Updated allowed range to0.005, matching OrbitalGuidance's configured maximum. Split snapshot/metadata regression assertion for clearer diagnosis.
- Apollo16 S-II profile gain0.0025 remains a trajectory hypothesis pending integrated mission CI.


## 2026-12-09 — CI #1158 S-II altitude result and radial gain retune

- CI #1158 / run48427671332 passed the handover gate and focused flight execution/save-load tests, then failed Apollo16 integration. Trace: S-II cutoff141353.61m /6736.63m/s horizontal /84.50m/s vertical; S-IVB cutoff151317.28m /7506.53m/s horizontal /55.90m/s vertical. The 8,500.29s coast decayed to ground and TLI began from ground.
- The correct Apollo16 profile gain0.0025 was now applied and accepted by the plan validator; it improved S-II cutoff altitude from110.49km to141.35km. At cutoff, vertical speed84.5m/s matches gain×remaining altitude error (~82m/s), showing the radial controller is following the proportional target but still climbing too slowly.
- Increase only the Apollo16 S-II altitude_gain to0.02; expand controller and plan validation maximum to0.02. Desired radial speed remains capped250m/s. This is game-tuned guidance, pending CI; propulsion and NASA event times unchanged.


## 2026-12-09 — Apollo S-II gain0.02 committed

- Commit [b41c1d8](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/b41c1d8216f3ae3e1d8ad81cb6a059d4ee2ee8db) raises only Apollo16 S-II altitude_gain to0.02; Earth-orbit test remains0.0005. Orbital guidance and flight-plan validation maximums now both0.02. Desired radial-speed command remains capped250m/s. Test assertion updated.
- CI #1158 showed gain0.0025 reached141.35km at S-II cutoff, still below174.161km. New gain is game-tuned and awaits CI; no propulsion values or event times changed.
- CI #1159 /48428172689 was in progress at Initialize containers when this documentation checkpoint began; it may be superseded by the handover update. No result claimed.


## 2026-12-09 — CI #1159 snapshot restore failure; diagnostic instrumentation

- CI #1159 / run48428172689 passed handover gate and early focused tests but failed integrated flight execution on Apollo plan/vehicle snapshot, launch-frame metadata, Saturn V three-stage snapshot and detached-stage persistence assertions.
- The ordinary FlightPlan JSON round-trip tests passed, and Apollo S-II gain0.02 is within both controller and plan-validator max0.02. Therefore the prior assumption that the validator bound alone caused the simulator restore failure is not established.
- Added last_restore_error to FlightSimulator.from_dict with component-specific failure reasons and a direct FlightPlan.from_dict test. Next CI will identify the exact rejecting component. No flight physics changes in this diagnostic patch.


## 2026-12-10 — Apollo 16 snapshot validation isolation

- Reviewed current branch head `61a75319ca7f5986b9e8c10e248e27ad1b719675` and CI #1161 / [48428884134](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48428884134).
- CI passed import, startup, sprite validation, simulation contracts and flight-model unit tests, then failed integrated flight execution. `FlightPlanModel.from_dict()` rejects the Apollo 16 plan; simulator restore reports `Flight plan snapshot failed validation`. Four related simulator snapshot assertions fail. Later suites and Android export were skipped.
- Added isolated single-step probes to `qa/test_flight_execution.gd` so the next CI log identifies the exact rejected Apollo plan step and its serialized fields. Diagnostic-only change; no physics, guidance, vehicle data or acceptance limits changed. Await CI; no test pass claimed.


## 2026-12-11 — Civilian roster preview checkpoint

- [Development branch](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/tree/development); source parent [af1c3a25](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/af1c3a25ef6fac0673e6edab023e91d85a8ee4ff). This checkpoint adds the requested civilian roster to the Android flight planner as a read-only preview. It never selects, registers, or starts a flight.
- 28 phase-labelled listings, including Starship/Super Heavy and Saturn V as in-development prototypes; all other roster items are planned. Gemini is a capsule mission paired with the civilian Titan II GLV, and the larger Rocket Lab launcher maps to one Neutron row. Existing research assets, runtime choices, physics, guidance, and vehicle parameters are unchanged.
- [Roster metadata](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/blob/development/data/vehicle_catalog/civilian_roster.json), [loader](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/blob/development/app/civilian_roster.gd), [planner](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/blob/development/app/bootstrap.gd), [headless regression](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/blob/development/qa/run_headless_smoke.gd).
- Executed locally using Godot 4.7.2: editor import (no parse/compile error), `godot --headless --path . --script res://qa/run_headless_smoke.gd` PASS, and `godot --headless --path . --export-pack Android roster.pck` wrote a PCK containing the roster. Baseline startup smoke also passed locally. A PCK is not an APK. No install, mission flight, Galaxy A15 measurement, or hardware result is claimed.
- Prior [CI run 48597443666](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48597443666) on af1c3a25 failed before project tests because its commit did not change the mandatory handover. [Current branch Actions](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/workflows/android-ci.yml) must be refreshed on this checkpoint; known mission blockers #27 and #29 are unchanged.
- Exact next action: verify the new pushed checkpoint passes the handover gate and CI startup smoke, then verify planner roster readability on the Galaxy A15 when a validated Android APK exists. Do not mark the planned rows flyable on the strength of this roster test.


## 2026-12-11 — Portrait HUD/roster QA and fix

- Parent [f172a94](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/f172a94c11cbbaaaf7972ca0d0a34f2600196a0a), branch [development](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/tree/development). No physics, guidance, vehicle setup, or Android export settings changed.
- A real SubViewport startup/resize test reproduced the 720 × 1280 HUD retaining a 2,217-pixel temporary wrap height, and the 360 × 780 control panel expanding to 447 pixels. Both exceeded the viewport; the first also covered the flight view. The compact dimensions are synthetic, not a device measurement.
- [Bootstrap](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/blob/development/app/bootstrap.gd) now shrinks the telemetry panel after wrapped text reflows and lets long option labels clip with an ellipsis instead of forcing the planner wide; full labels remain in the dropdown menus. [Smoke test](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/blob/development/qa/run_headless_smoke.gd) exercises both portrait sizes, HUD/control containment and separation, and visible roster selection after a resize.
- Godot 4.7.2 local headless smoke failed on the old UI, then passed with the fix. The standalone Android-target PCK smoke passed from an empty directory too. Post-fix HUD height 101 px at 720 × 1280, controls width 340 px at 360 × 780. These are measured headless UI bounds only. No APK or physical device claim.
- [CI 48846541676](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48846541676) on the parent passed the mandatory handover gate, Godot 4.4.1 import and roster startup smoke; failed existing integrated Apollo snapshot validation and skipped APK export. No artifact. This QA change does not bypass or resolve that unrelated failure. Exact next task: check this checkpoint’s Godot 4.4.1 startup/portrait regression, then retain the existing mission gate and separately address the unresolved civilian-game snapshot validator.


## 2026-12-11 — Game save snapshot serialization fix

- [Development](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/tree/development), parent [6abd3d2](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/6abd3d22353d5745760d7fa957908f7a4cf6f02d); portrait and civilian roster unchanged. [Roster CI 48846541676](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48846541676) passed the mandatory handover and startup smoke, then rejected Apollo's existing step index 5 during restore; Android export did not run.
- Reproduced independently: the stated inclusive scalar endpoint 0.02 became 0.019999999552965164 inside a single-precision Vector2 while the saved scalar remained 0.02. Replaced range storage with scalar pairs retaining the same intended numeric endpoints. Actual Godot JSON parsing also returned integral event indices as floats; the importer canonicalizes only finite exactly integral nonnegative representations inside JSON safe-integer range before the same strict validator. Fractional and above-bound examples remain rejected, and rejected inputs do not mutate an existing plan.
- Changed [flight plan save/load](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/blob/development/simulation/flight_plan.gd) and [integrated execution regressions](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/blob/development/qa/test_flight_execution.gd); no authored plan step, vehicle parameter, guidance/controller logic, gameplay threshold or acceptance assertion changed.
- Local Godot 4.7.2 observed both in-memory and real file JSON load fail before fix, pass after it. `qa/test_flight_execution.gd`, `qa/test_simulation_contracts.gd`, `qa/test_flight_profile_catalog.gd`, and `qa/run_headless_smoke.gd` all exited 0 after the patch. Exact checkout CI, mission completion, APK and device testing remain unverified. #29 and #27 remain open; this is save format work only.
- Next: verify this exact commit in [Android CI](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/workflows/android-ci.yml), observe the next actual gate, and do not infer APK or end-to-end mission success from passing serialization.

- Refresh before push: [portrait CI 48847023918](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48847023918) passed Godot 4.4.1 startup/portrait smoke and again failed only later at the integrated flight execution gate. APK export skipped.
