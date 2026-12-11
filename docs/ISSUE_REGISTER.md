# Asterion GitHub Issue Register

Durable issue index. GitHub issue threads contain full diagnosis, evidence, fix history and acceptance checklist. Search GitHub before creating a new issue. Never remove historical rows; mark RESOLVED with verified fix commit and CI run.

Updated: 2026-12-09 (CI #1088 evidence appended)

| Issue | Status | Area | Current state / next action |
|---|---|---|---|
| [#27](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/issues/27) | OPEN — BLOCKED | Starship/Super Heavy recovery | Parser defect fixed in faf3dc2; CI #1088 now executes the mission but records booster at [39,759 m, 0 m], 0 kg propellant and no catch; root cause investigation is next. |
| [#28](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/issues/28) | CLOSED — VERIFIED | Saturn V SA-511 S-IC thrust | CI #1097 verified the reconciled 34.356850 MN lift-off and 40.576160 MN centre-cutoff stage endpoints plus Isp interpolation. |
| [#29](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/issues/29) | OPEN — IN PROGRESS | Saturn V Apollo 16 mission | Launch-frame rotation and S-II radial-profile changes are implemented but not validated; pass CI, verify S-II/S-IVB event states and stable parking orbit, then TLI/payload separation. |

## Fixed historical defects (kept for audit)

| Defect | Root cause | Fix | Verification state |
|---|---|---|---|
| FlightSimulator script load failure | Mis-indented booster telemetry assignment in simulation/flight_simulator.gd | [c2d8cd1](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/c2d8cd1f76dde5d5ab99889e39453882d4538ffc) | Subsequent CI passed earlier script-loading and focused tests; integrated acceptance remains unresolved. |
| End-to-end test parser failure | Godot could not infer booster_max_aero_deceleration in qa/test_mission_end_to_end.gd | [faf3dc2](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/faf3dc2cd787f615a2deb0d01cdaac49b0f22474) | Fix committed; successful current-head end-to-end run not yet observed. |

## Lifecycle

1. Create/reuse GitHub issue for every material unresolved item; add evidence and acceptance criteria.
2. Comment on the issue when new evidence or a fix appears; update this register and handover.
3. On fix commit, record root cause, commit URL, files and regression test. Mark FIXED — AWAITING VERIFICATION, not closed.
4. After acceptance passes, record exact CI run/commit/result, update QA and vehicle matrix, and close only when all criteria are met.
5. On regression, reopen or create a linked issue and preserve prior fix/pass history.


## Latest evidence update — 2026-12-09

- #27: CI #1088 is a reproduced gameplay failure. Ship touchdown true; booster at approx 39,759 m downrange at ground level, propellant 0 kg, no tower catch; mission remains waiting at BOOSTER_RECOVERY. Issue body contains full observed values and run link. NOT FIXED.
- #28 and #29 remain open without new verification evidence.
- Handover gate implementation commit: d58c838. CI #1089 is the first run exercising it and was still in progress at this checkpoint.


| CI tooling failure | Root cause | Fix | Verification state |
|---|---|---|---|
| Handover gate failed before tests in CI #1089 | Git safe.directory rejected the checkout due to container UID mismatch | Gate script adds current workspace path as safe before git diff | Fix committed in next checkpoint; awaiting CI validation |


## Latest handover gate status — 2026-12-09

- Git safe.directory issue seen in CI #1089 was corrected in [d722b45](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/d722b450aa2e982fda93fd41f012c64941cf432b). CI #1091 is pending on that exact commit; not yet verified.


## CI #1092 — #27 root-cause evidence and pending correction

- [CI #1092 / 48200707406](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48200707406) passed the handover gate and focused tests but failed the integrated booster catch. Trace shows first ground contact near x=-1.39 km at about 94 m/s horizontal speed with ~6.96 t propellant; subsequent 39.8 km position was ground sliding.
- Root cause: fixed 5 km landing burn activation ignored actual braking distance/attitude turn time; horizontal target speed lacked a stopping-distance limit; ground contact was not terminally recorded.
- Dynamic braking, attitude pre-alignment, horizontal stopping-speed cap and ground-contact failure telemetry are now implemented in the current code checkpoint; CI verification pending. Issue #27 remains OPEN.
- CI #1092 also confirms the handover gate safe-directory correction: the gate passed on HEAD 5095bab.


## CI #1093 — #27 controller regression fixture

- CI #1093 failed one newly added focused guidance assertion because the test input was 28 km while the calculated braking threshold was ~25.6 km. The controller correctly remained in ENTRY for that state; the test fixture was corrected to 24 km.
- No end-to-end test ran in #1093. Issue #27 remains OPEN and NOT FIXED.


## #28 — F-1 reference conditions reconciled in source data; CI pending

- NASA Apollo 16 Press Kit reports S-IC stage thrust 34,356,850 N at lift-off. NASA SP-4545 Appendix C reports per-engine F-1 sea-level/vacuum thrust 1,522,000 / 1,748,200 lbf and sea-level/vacuum Isp 265.4 / 304.1 s.
- Vehicle-family catalogue runtime already uses separate fields: 34.360 MN sea-level (rounded stage value) and 38.881905 MN vacuum (five-engine vacuum rating). The 38.881905 MN value is not the liftoff value. The dossier's comparison was invalid and its sea-level Isp label was wrong.
- Dossier and catalog-only manifest corrected; runtime regression assertions added. No vehicle-family runtime thrust values changed. Issue remains OPEN pending CI.

## #29 — Apollo 16 full mission execution test added; CI pending

- Added a real simulator execution test for all 16 plan steps and required events: S-IC/S-II/S-IVB separation, parking orbit, 9,217 s coast, S-IVB restart, TLI, payload separation and final cutoff.
- Test emits `SATURN_V_APOLLO16_MISSION_REPORT` with step transitions and final vehicle state. Issue remains OPEN until this test passes.


## CI #1094 — end-to-end harness parse issue

- CI #1094 passed all focused tests, including booster recovery guidance, but the end-to-end script failed to parse because `early_recovery_sample` lacked an explicit type. No integrated flight ran.
- Explicit bool type added in the current checkpoint. #27 remains OPEN / NOT FIXED pending an actual end-to-end run.
- The Saturn V thrust reconciliation and full Apollo 16 mission test added in parent a3cfd94 also await CI.


## #28 — SA-511 stage-specific thrust range corrected; CI pending

- Apollo 16 Press Kit gives S-IC stage thrust range 34,356,850 N at lift-off to 40,576,160 N at center engine cutoff. NASA F-1 characteristics give generic nominal vacuum thrust 1,748,200 lbf per engine (38.881905 MN for five); this is an engine-rating reference, not the SA-511 stage-specific CCO endpoint.
- Runtime S-IC stage endpoints now use the Apollo 16 Press Kit values; engine-level nominal F-1 rating remains separately recorded. Isp remains 265.4 s sea level / 304.1 s vacuum. Added runtime and atmosphere-interpolation regression tests. Issue remains OPEN pending CI.

## CI #1096 — #29 test parser correction

- CI #1096 failed before the Apollo mission test ran because two boolean expressions in the expanded content-registry test lacked explicit GDScript types. Added explicit bool annotations. No Apollo mission execution result exists yet.


## #28 — CLOSED: Apollo 16 SA-511 S-IC thrust conditions verified

- CI #1097 passed live VehicleStage assertions and FlightBody atmosphere-interpolation probe. Runtime stage uses 34,356,850 N lift-off and 40,576,160 N centre-engine-cutoff high-altitude endpoint; generic F-1 cluster vacuum rating 38.881905 MN remains engine-level reference. Sea-level/vacuum Isp 265.4/304.1 s. Source dossier and catalog are reconciled.

## #29 — S-II orbital velocity target corrected; full mission retest pending

- CI #1097 showed S-II separated at 185,022 m with only 1,676.5 m/s horizontal speed and 799.4 m/s vertical speed. The altitude-only S-II plan step caused premature staging; S-IVB could not make up the deficit.
- S-II now uses partial orbital-insertion guidance with a 6,500 m/s horizontal-speed target while maintaining altitude/vertical control. S-IVB completes circularisation; TLI remains prograde. Added unit and mission assertions; issue remains OPEN pending full Apollo 16 mission pass.

## #27 — ground-contact classification and telemetry refinement

- CI #1097 focused booster guidance tests passed, but Starship end-to-end did not run because the Apollo mission test failed first. Ground-contact detection now requires active recovery, preventing expendable Saturn stages from being labelled Super Heavy. Booster telemetry now includes throttle and dynamic braking-window fields. Issue remains OPEN.


## CI #1098 — telemetry scope compile failure

- Startup smoke test failed because the new outer sample assignment referenced local `booster_throttle` outside the substep loop. Removed the duplicate; the in-loop sample assignment already exports throttle.
- No vehicle QA ran. #27 and #29 remain OPEN and unverified after this compile fix.


## #29 — Apollo 16 published timeline correction (CI pending)

- NASA Apollo 16 timeline confirms orbit insertion at 716.21 s and S-IVB second ignition at 9,216.50 s. The earlier 9,217 s value was absolute mission elapsed time, not coast duration; corrected parking-orbit coast is 8,500.29 s.
- S-IC/S-II separation target now uses 69,094 m and 2,784 m/s inertial horizontal speed with a minimum 129.5 s gravity-turn step. S-II partial insertion targets 6,980 m/s at 174,161 m. S-IVB circularisation targets 172,914 m; TLI target 10,840 m/s; post-TLI coast 4,796.68 s to CSM/LM ejection at 14,355.1 s.
- The NASA event points are discrete published references; continuous trajectory data is not claimed. S-IC and S-II centre-engine cutoff scheduling remains a future fidelity task.
- Issue remains OPEN until the complete executable mission passes CI.


## #29 — CI #1100 stale TLI target assertion

- The NASA-aligned plan changed TLI target from 10,850 to 10,840 m/s. CI #1100 failed only because the existing flight-execution test still expected the old value; handover gate, JSON validation and project import passed. Updated the assertion and added explicit coast-duration checks. Full mission retest pending; issue remains OPEN.


## #29 — CI #1101 staging assertions updated

- CI #1101 passed through Flight Execution and failed three stale vehicle-staging expectations for the old 16-step / 9,217 s / 10,850 m/s profile. Updated to the NASA-aligned 17-step sequence, 8,500.29 s coast and 10,840 m/s TLI, plus post-TLI ejection-coast verification. Full mission remains unverified.


## #29 — CI #1102 Apollo 16 S-IC first-stage failure

- CI [#1102 / 48208335689](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48208335689) reached the Apollo mission execution report but failed before stage separation. At t=157.2 s, active S-IC propellant was 0 kg, altitude 80,379.7 m, velocity 1,812.8 m/s horizontal / 1,252.7 m/s vertical, current plan step 2; event list contains only ENGINE_IGNITION.
- Next: inspect S-IC engine-group control, centre-engine cutoff scheduling, gravity-turn step and fuel accounting. Implement source-backed cutoff/engine sequence without increasing propellant or forcing staging. #29 remains OPEN.


## #29 — Apollo 16 timed engine-group cutoff implementation (not yet verified)

- Implemented plan-scheduled S-IC and S-II centre/outboard engine cutoffs from the NASA Apollo 16 timeline: 137.85 s, 161.78 s, 461.77 s and 559.54 s.
- Cutoff state is separate from engine failure, persisted in stage snapshots and recorded as `ENGINE_GROUP_CUTOFF` events. Stage separation remains an independent plan event.
- Regression assertions were added but not executed in this session. Issue #29 remains OPEN until CI proves the implementation and the full Apollo 16 mission executes through spacecraft separation.


## #27 — Super Heavy recovery fuel-budget diagnostic implementation (NOT FIXED)

- [46cef23](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/46cef236b4bed40d743274c7aaca537ad5f72d3a) adds an ideal rocket-equation diagnostic using actual detached-booster dry mass, propellant and Isp. The current guidance correction's delta-v and estimated propellant are exposed in telemetry.
- This is advisory and current-correction-only; it does not yet account for the full return trajectory, coast gravity losses, drag assistance, engine transients or a landing reserve. It does not change recovery controls or prove a catch.
- Regression assertions were added but NOT RUN. #27 remains OPEN / NOT FIXED. Next: implement a trajectory-wide feasibility estimate with explicit drag, attitude slew, engine availability and landing reserve, then develop abort/divert decisions.


## #27 — Ballistic terminal-state recovery budget refinement (NOT FIXED)

- [7c4ab9b](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/7c4ab9b977cec9a566ddafe5d05d7422b8562a47) adds a bounded 2D no-thrust descent forecast using atmosphere drag, gravity and local curvature, plus a terminal-velocity propellant lower bound using actual mass/propellant/Isp and available recovery-cluster thrust/count.
- Reports predicted downrange miss and does not claim positional control. Excludes grid-fin lift, wind, attitude-dependent aerodynamics, powered trajectory optimisation and validated landing reserve.
- Assertions added but NOT RUN. #27 remains OPEN / NOT FIXED. Continue towards trajectory-wide reserve and evidence-based ocean-divert feasibility; do not auto-abort until validated.


## #29 — Apollo cutoff schedule placement correction

- Static review identified and corrected a duplicate-anchor placement error in [c43aa80](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/c43aa808096b9721e3e10cd07e482bfc72be9839): the four Apollo 16 cutoff events now reside in the Apollo 16 lunar plan, not the separate Saturn V Earth-orbit test plan.
- No test result exists. #29 remains OPEN pending focused staging and full mission execution.


## 2026-12-09 — CI and source-correction register

- #27 remains OPEN / NOT FIXED. Added advisory terminal-state recovery budget and burn-window margin; no powered catch proof, attitude-turn budget or ocean-divert path yet.
- #29 remains OPEN. Apollo 16 timed cutoff and mission event schedule implemented in lunar plan; automatic CI #1114/#1117 exposed coast substep regression, corrected in 761eee2; CI #1118 exposed timed-ignition compile error, corrected in 837ff0b. CI #1113 modular registry failure remains undiagnosed. No manual test run.


## CI #1120 — coast test expectation updated

- CI #1120 failed only because the old accelerated-coast test expected the 5.0 s mission coast to advance 20.0 s. The new exact-event boundary intentionally stops at 5.0 s while preserving 200 substeps.
- Regression expectation updated in [2b3fdb5](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/2b3fdb53a663cc4ce21a32815e401a2034f90e2e). No test has been run manually; await CI.


## #27 — Attitude-slew burn-window refinement

- [404e942](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/404e942cf16af0ba831a8dd10fc0b74ee362382f) subtracts controller-estimated attitude turn time from the no-thrust descent window, using phase-specific boostback, entry and landing attitude targets.
- Does not model attitude acceleration/transients, powered trajectory, grid-fin lift/wind or tower-relative positional stopping. Advisory only. Regression assertion added but NOT RUN. #27 remains OPEN / NOT FIXED.


## CI #1135 — Apollo 16 trajectory failure and corrective implementation

- [CI #1135 / 48218574266](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48218574266) executed the Apollo 16 mission test. S-II separated at t=559.6 s with altitude 82,246.8 m, horizontal speed 6,166.1 m/s and vertical speed -110.9 m/s. S-IVB exhausted propellant before completing parking orbit insertion; restart/TLI/payload separation were not reached.
- The same test contained stale plan expectations (16 vs 17 steps, 9,217 vs 8,500.29 s coast, 10,850 vs 10,840 m/s TLI) and synthetic altitude jumps that bypassed timed events. Those fixture defects are corrected in the current checkpoint.
- Guidance implementation now prioritises radial acceleration under finite thrust and allocates only remaining acceleration to prograde velocity. Regression coverage uses the observed S-IVB state. This is IMPLEMENTED — NOT VERIFIED; issue #29 stays OPEN.


## CI #1138 — Apollo 16 coast-decay diagnosis

- [CI #1138 / 48417926116](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48417926116) passed focused radial guidance but failed the integrated mission. S-II separation was169,230.9 m /6,031.2 m/s horizontal /+2.84 m/s vertical. S-IVB insertion completed at169,676.5 m /7,783.2 m/s horizontal /+1.63 m/s vertical with40,485.7 kg propellant; the osculating periapsis was below Earth and coast decayed to ground.
- Dossier review confirms first-burn cutoff706.21 s, Earth-orbit insertion716.21 s and TLI cutoff9558.42 s. The previous plan placed cutoff at716.21 s and omitted the ten-second interval.
- Next checkpoint advances Apollo S-IC gravity-turn shaping, tightens parking-orbit acceptance and makes the source-backed S-IVB events explicit. Issue #29 remains OPEN.


## CI #1139 — test fixture mismatch

- [CI #1139 / 48419252060](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48419252060) imported the project and passed the new gravity-turn progression assertions, then failed a stale flight-execution assertion that expected `SHUTDOWN_ACTIVE_STAGE`. The Apollo plan now uses explicit timed engine-cutoff events. The test also referenced the old ejection-step index.
- Updated regression assertions now check the timed S-IVB first-burn/TLI cutoffs and the new spacecraft-ejection index. No integrated Apollo mission ran in #1139. Issue #29 remains OPEN.


## CI #1140 — vehicle-staging fixture mismatch

- [CI #1140 / 48419633713](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48419633713) passed import and integrated flight-execution tests, then failed one vehicle-staging assertion because the post-TLI coast duration was still checked at step14 instead of step13 in the 16-step Apollo plan. The spacecraft ejection event is step14.
- Updated the coast-duration assertion. The modular content registry/Apollo mission did not run in #1140. Issue #29 remains OPEN.


## CI #1141 — S-IVB relight engine-state defect

- [CI #1141 / 48419955984](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48419955984) reached the Apollo mission. At S-IVB TLI restart,75,022.3 kg propellant remained but available thrust was0 N; the TLI cutoff event was rejected. Code inspection confirmed planned cutoff indices persisted across `restart_active_stage()`. New fix clears those indices on restart while retaining failed-engine indices, with a regression.
- Independent ascent issue remains: S-IC separation63.47 km /2.32 km/s; S-II separation108.33 km /6.33 km/s; S-IVB first cutoff112.80 km /7.04 km/s. The parking orbit was not achieved and the coast decayed to ground. Issue #29 remains OPEN.


## CI #1142 — manual relight path also bypassed the restart fix

- [CI #1142 / 48420585931](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48420585931) was still running Vehicle Staging when review found `FlightSimulator._sync_active_stage_controls()` duplicated the manual restart logic rather than calling `VehicleStack.restart_active_stage()`. Thus manual relights could still leave planned cutoff indices latched. The run was superseded by a follow-up commit; no pass is claimed.
- Unified manual/plan restart path and regression now added. Issue #29 remains OPEN.


## CI #1143 — manual restart refactor compile error

- [CI #1143 / 48421285926](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48421285926) failed at startup smoke test because GDScript could not infer four boolean locals in the new manual restart path. Explicit boolean annotations added. No runtime tests ran. Issue #29 remains OPEN.


## CI #1144 — vehicle-staging step stalled

- [CI #1144 / 48421624430](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48421624430) passed import, startup smoke and flight execution, then remained in Vehicle Staging for over six minutes without completing. Follow-up isolates the manual restart regression from the full physics tick while retaining engine lifecycle assertions. No pass claimed.


## CI #1145 — vehicle-staging step stalled without logs

- [CI #1145 / 48422343383](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48422343383) passed import, sprite manifest, startup smoke, flight execution and profile tests, then remained in Vehicle Staging without a completed step/log artifact.
- Added a60-second timeout and progress markers around the manual restart regression to bound the next run and identify the last completed operation. No pass claimed. Issue #29 remains OPEN.


## CI #1146 — typed-array test argument failure

- [CI #1146 / 48422803648](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48422803648) passed import, startup, flight execution and profile tests. Vehicle staging failed at line119 because a single-element `[0]` literal was passed where `Array[int]` was required; the script then timed out at60s. The manual restart synchronizer was not reached.
- Test now uses an explicitly typed `Array[int]`. Issue #29 remains OPEN.


## CI #1146/#1147 — typed engine cutoff fixture and Apollo ascent trajectory

- #1146 /48422803648: Vehicle Staging exceeded60s. Job log showed typed Array mismatch for the cutoff argument. Both cutoff fixtures now use explicit `Array[int]`; additional markers isolate the manual restart test.
- #1147 /48423334377: Apollo 16 end-to-end mission failed. S-II cutoff was108.33km /6333m/s horizontal versus sourced174.161km /6571m/s Earth-fixed; S-IVB cutoff112.80km /7038m/s versus sourced172.908km /7400m/s Earth-fixed. Coast decayed to ground. Earth-rotation initial velocity is now implemented; remaining gravity-turn/S-II trajectory discrepancy is open.
- Do not close #29 or #27 until tests pass.


## Apollo S-II trajectory shortfall — radial guidance profile

- S-II altitude gain0.0005 yielded desired climb rate too low and cutoff at108.33km versus174.161km NASA event endpoint. Profile now uses0.0025 (validated max0.005; radial speed capped250m/s) with a regression assertion. Pending full CI verification; no pass claimed.


## CI #1149 — missing FlightModel preload

- Startup smoke failed because `flight_simulator.gd` referenced `FlightModelRef` without a preload declaration. Added `const FlightModelRef = preload("res://simulation/flight_model.gd")`. No simulation tests ran. Awaiting CI.


## CI #1153 — launch rotation fixture omission

- Integrated flight execution failed because synthetic `saturn_test_pad` had no latitude but the new test expected Kennedy's ~409m/s inertial rotation. Fixture now declares latitude28.6084°. Runtime behavior intentionally leaves unspecified launchpad latitude at zero for compatibility.


## CI #1153–#1155 — launch frame and handover gate

- #1153 /48425131425: import and simulation contracts passed; integrated flight execution failed because synthetic saturn_test_pad omitted latitude while the assertion expected Kennedy rotation. Fixture updated to28.6084°.
- #1154 /48425447320: import and earlier focused suites passed; integrated flight execution failed powered liftoff. Root cause: inertial launch velocity was seeded but atmosphere remained stationary, creating a false ~409m/s crosswind at Kennedy.
- Source fix9235c07 adds co-rotating atmospheric wind for active vehicle, detached stages and booster, plus launch-frame save/load. Regression checks initial max-Q<100Pa.
- #1155 /48426033892 failed before project tests because the commit omitted docs/AI_HANDOVER.md. This checkpoint updates handover and all applicable registers. Await next CI; do not claim the source fix tested.


## CI #1156 — Apollo16 profile wiring root cause and correction

- [CI #1156 /48426720280](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48426720280) passed the handover gate and focused suites through catch-tower registry, including launch-frame/co-rotating-atmosphere flight-execution checks and vehicle staging.
- Apollo report: S-II cutoff110.492km /6757.74m/s horizontal /31.72m/s vertical; S-IVB cutoff114.876km /7524.30m/s; parking coast decayed to ground; TLI began from ground. Mission incomplete.
- Root cause: previous altitude_gain0.0025 edit targeted configure_saturn_v_earth_orbit_test(), not configure_saturn_v_apollo16_lunar_mission(). The Apollo16 plan still used0.0005. Corrected Apollo16 builder to0.0025 and restored Earth-orbit test builder to0.0005. Await CI.


## CI #1157 — Apollo profile deserialization rejected higher radial gain

- #1157 /48427239089 passed handover gate and focused suites, then failed integrated flight execution snapshot tests. Apollo16 mission step uses altitude_gain0.0025 but FlightPlanModel validator allowed only up to0.001; from_dict rejected the saved plan and simulator snapshot.
- Validator now accepts up to0.005, matching OrbitalGuidance. Regression split into plan/snapshot restoration and launch-frame metadata checks. Await CI; #29 remains OPEN.


## CI #1158 — Apollo16 S-II gain result and next tuning

- #1158 /48427671332 passed focused flight execution and snapshot tests but failed Apollo16 mission. S-II cutoff141.354km /6736.63m/s horizontal /84.50m/s vertical; S-IVB cutoff151.317km /7506.53m/s; long coast decayed to ground.
- Gain0.0025 was now actually applied to the Apollo16 mission and improved altitude by~31km, but proportional radial target remained too low. Apollo16-only altitude_gain raised to0.02; guidance and flight-plan validator maximums raised to0.02; desired radial speed still capped250m/s. Await CI.


## Apollo16 S-II gain0.02 follow-up

- Commit [b41c1d8](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/b41c1d8216f3ae3e1d8ad81cb6a059d4ee2ee8db) raises Apollo16 S-II altitude_gain to0.02 and aligns OrbitalGuidance/FlightPlanModel max to0.02; radial speed remains capped250m/s. Earth-orbit test stays0.0005.
- Prior CI #1158 with0.0025 reached141.35km, still below174.161km. New gain is a tuning hypothesis; await current CI. Keep #29 OPEN.


## CI #1159 — simulator snapshot restore remains unresolved

- #1159 /48428172689 passed standard flight-plan JSON round-trip checks but failed Apollo plan/vehicle, launch metadata, Saturn V stack and detached-stage restore assertions. The previous validator-only explanation is not confirmed.
- Added component-specific restore diagnostics and independent FlightPlan.from_dict test. Next CI should identify whether stack, active body, plan, catch towers, booster or detached stage is rejecting the snapshot. #29 remains OPEN.


## #29 — 2026-12-10 Apollo plan snapshot validator isolation

- CI #1161 / [48428884134](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48428884134) confirms the independent Apollo16 `FlightPlanModel.from_dict()` check fails. Simulator restore reason is `Flight plan snapshot failed validation`; four simulator snapshot assertions are downstream failures. This is now narrowed to plan-step validation, but the exact step/field is not yet known.
- Added per-step diagnostic probes to the flight-execution QA test in the next checkpoint. Do not alter guidance gains, source mission event times, vehicle performance data or validator bounds until the diagnostic identifies the invalid value. Issue remains OPEN.


## 2026-12-11 — Roster scope and CI checkpoint

[Run 48597443666](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48597443666) on `af1c3a25` stopped before tests at the existing mandatory handover gate because the source checkpoint omitted a handover change. The current roster checkpoint updates it without changing the gate. Issues #27 and #29 remain open; the read-only roster work does not change their acceptance status.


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
