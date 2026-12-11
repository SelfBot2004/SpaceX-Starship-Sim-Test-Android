
- Refresh before push: [portrait CI 48847023918](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48847023918) passed Godot 4.4.1 startup/portrait smoke and again failed only later at the integrated flight execution gate. APK export skipped.


## 2026-12-11 — Game save snapshot serialization fix

- [Development](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/tree/development), parent [6abd3d2](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/6abd3d22353d5745760d7fa957908f7a4cf6f02d); portrait and civilian roster unchanged. [Roster CI 48846541676](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48846541676) passed the mandatory handover and startup smoke, then rejected Apollo's existing step index 5 during restore; Android export did not run.
- Reproduced independently: the stated inclusive scalar endpoint 0.02 became 0.019999999552965164 inside a single-precision Vector2 while the saved scalar remained 0.02. Replaced range storage with scalar pairs retaining the same intended numeric endpoints. Actual Godot JSON parsing also returned integral event indices as floats; the importer canonicalizes only finite exactly integral nonnegative representations inside JSON safe-integer range before the same strict validator. Fractional and above-bound examples remain rejected, and rejected inputs do not mutate an existing plan.
- Changed [flight plan save/load](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/blob/development/simulation/flight_plan.gd) and [integrated execution regressions](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/blob/development/qa/test_flight_execution.gd); no authored plan step, vehicle parameter, guidance/controller logic, gameplay threshold or acceptance assertion changed.
- Local Godot 4.7.2 observed both in-memory and real file JSON load fail before fix, pass after it. `qa/test_flight_execution.gd`, `qa/test_simulation_contracts.gd`, `qa/test_flight_profile_catalog.gd`, and `qa/run_headless_smoke.gd` all exited 0 after the patch. Exact checkout CI, mission completion, APK and device testing remain unverified. #29 and #27 remain open; this is save format work only.
- Next: verify this exact commit in [Android CI](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/workflows/android-ci.yml), observe the next actual gate, and do not infer APK or end-to-end mission success from passing serialization.


## 2026-12-11 — Portrait HUD/roster QA and fix

- Parent [f172a94](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/f172a94c11cbbaaaf7972ca0d0a34f2600196a0a), branch [development](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/tree/development). No physics, guidance, vehicle setup, or Android export settings changed.
- A real SubViewport startup/resize test reproduced the 720 × 1280 HUD retaining a 2,217-pixel temporary wrap height, and the 360 × 780 control panel expanding to 447 pixels. Both exceeded the viewport; the first also covered the flight view. The compact dimensions are synthetic, not a device measurement.
- [Bootstrap](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/blob/development/app/bootstrap.gd) now shrinks the telemetry panel after wrapped text reflows and lets long option labels clip with an ellipsis instead of forcing the planner wide; full labels remain in the dropdown menus. [Smoke test](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/blob/development/qa/run_headless_smoke.gd) exercises both portrait sizes, HUD/control containment and separation, and visible roster selection after a resize.
- Godot 4.7.2 local headless smoke failed on the old UI, then passed with the fix. The standalone Android-target PCK smoke passed from an empty directory too. Post-fix HUD height 101 px at 720 × 1280, controls width 340 px at 360 × 780. These are measured headless UI bounds only. No APK or physical device claim.
- [CI 48846541676](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48846541676) on the parent passed the mandatory handover gate, Godot 4.4.1 import and roster startup smoke; failed existing integrated Apollo snapshot validation and skipped APK export. No artifact. This QA change does not bypass or resolve that unrelated failure. Exact next task: check this checkpoint’s Godot 4.4.1 startup/portrait regression, then retain the existing mission gate and separately address the unresolved civilian-game snapshot validator.


## 2026-12-11 — Civilian roster preview checkpoint

- [Development branch](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/tree/development); source parent [af1c3a25](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/af1c3a25ef6fac0673e6edab023e91d85a8ee4ff). This checkpoint adds the requested civilian roster to the Android flight planner as a read-only preview. It never selects, registers, or starts a flight.
- 28 phase-labelled listings, including Starship/Super Heavy and Saturn V as in-development prototypes; all other roster items are planned. Gemini is a capsule mission paired with the civilian Titan II GLV, and the larger Rocket Lab launcher maps to one Neutron row. Existing research assets, runtime choices, physics, guidance, and vehicle parameters are unchanged.
- [Roster metadata](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/blob/development/data/vehicle_catalog/civilian_roster.json), [loader](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/blob/development/app/civilian_roster.gd), [planner](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/blob/development/app/bootstrap.gd), [headless regression](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/blob/development/qa/run_headless_smoke.gd).
- Executed locally using Godot 4.7.2: editor import (no parse/compile error), `godot --headless --path . --script res://qa/run_headless_smoke.gd` PASS, and `godot --headless --path . --export-pack Android roster.pck` wrote a PCK containing the roster. Baseline startup smoke also passed locally. A PCK is not an APK. No install, mission flight, Galaxy A15 measurement, or hardware result is claimed.
- Prior [CI run 48597443666](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48597443666) on af1c3a25 failed before project tests because its commit did not change the mandatory handover. [Current branch Actions](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/workflows/android-ci.yml) must be refreshed on this checkpoint; known mission blockers #27 and #29 are unchanged.
- Exact next action: verify the new pushed checkpoint passes the handover gate and CI startup smoke, then verify planner roster readability on the Galaxy A15 when a validated Android APK exists. Do not mark the planned rows flyable on the strength of this roster test.

## LATEST HANDOVER — 2026-12-10, isolate Apollo 16 plan snapshot validation failure

- Repository: https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android; active branch `development`; starting HEAD `61a75319ca7f5986b9e8c10e248e27ad1b719675`.
- Read the repository's mandatory session instructions and refreshed branch, open PRs/issues and Actions. The current handover was stale: its top checkpoint still described CI #1159, while the actual branch head is `61a7531` and latest run is CI #1161 / [48428884134](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48428884134).
- CI #1161 passed the handover gate, project-file/JSON validation, Godot import, startup smoke, sprite import/manifest, simulation contracts and flight-model unit tests. Integrated flight execution FAILED with five assertions. The diagnostic explicitly reports `Flight plan snapshot failed validation`; independent `FlightPlanModel.from_dict()` also rejects the Apollo 16 plan. Four downstream simulator snapshot assertions fail as a consequence. Remaining suites and Android export were skipped; no APK artifact was produced.
- The current test did not identify which of the 16 Apollo mission steps violates `_valid_step`. This checkpoint adds a narrow diagnostic loop to `qa/test_flight_execution.gd`: on plan restore failure it probes each step independently and prints the exact rejected step JSON. No simulation or vehicle behaviour is changed.
- Current source: `simulation/flight_plan.gd` uses strict step validation, including cutoff-event structure, action whitelist, timing, throttle, speed and guidance ranges. Apollo16's S-II `altitude_gain` is 0.02 (upper validator bound 0.02); do not tune this value or weaken validation until the offending step and field are identified.
- Open blockers remain #29 (Apollo16 executable mission) and #27 (integrated Super Heavy return/catch). #28 remains closed. Open PR #24 targets main; PRs #25/#26 target development. Do not merge any PR or push to main without explicit user approval.
- No local Godot test, Android export, APK installation or physical Galaxy A15 test was performed. CI #1161 is the latest verified run and failed as described.
- Next action: run CI on this diagnostic-only checkpoint; inspect `APOLLO_INVALID_PLAN_STEP` in the integrated flight execution log; identify the precise rejected field/value; implement the smallest schema-correct fix and regression; then rerun the full CI chain. Keep Apollo mission and booster catch statuses unverified until their end-to-end acceptance tests pass.

## LATEST HANDOVER — 2026-12-09, snapshot restore diagnostics

- Repository https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android; branch development.
- Latest source checkpoint [b41c1d8](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/b41c1d8216f3ae3e1d8ad81cb6a059d4ee2ee8db).
- CI #1159 / [48428172689](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48428172689) failed integrated flight execution on four snapshot restore assertions (Apollo plan/vehicle, launch metadata, Saturn V stack and detached stages). The new0.02 profile gain and max validation passed ordinary flight-plan round-trip checks; the exact restore branch is not yet identified. Do not assume the validator-only diagnosis was sufficient.
- Added last_restore_error to FlightSimulator.from_dict with specific reasons for invalid stack, vehicle, plan, catch tower, booster and detached-stage snapshots. Added independent FlightPlan.from_dict regression and prints the simulator restore reason on failure. This is diagnostic instrumentation; no flight physics changed.
- S-II Apollo16 gain0.02 is implemented in the correct Apollo mission builder; Earth-orbit test stays0.0005; controller and plan validator max0.02; desired radial speed cap250m/s. NOT AUTOMATED TESTED.
- CI #1158 mission trace with gain0.0025: S-II cutoff141.354km /6736.63m/s horizontal /84.50m/s vertical; S-IVB cutoff151.317km /7506.53m/s horizontal /55.90m/s vertical; long coast decayed to ground. CI #1159 did not reach Apollo mission due snapshot restore failures.
- Launch-frame/co-rotating atmosphere and focused flight execution passed in #1158. Restart regression/focused staging passed. Apollo16 still open #29; Super Heavy catch #27 open; #28 closed.
- Next exact action: commit diagnostics + handover/log/register update; run CI and inspect APOLLO_SNAPSHOT_RESTORE_DIAGNOSTIC. If it says flight plan invalid, enumerate invalid plan step IDs and check the exact validator condition. If it identifies stack/body/tower, inspect that component's from_dict. Do not tune S-II gain again until snapshot restore passes and mission test runs.
- No local Godot/APK/device tests; CI only. No autonomous background execution.

## LATEST HANDOVER — 2026-12-09, Apollo S-II gain0.02 committed / CI pending

- Repository: https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android; branch development.
- Latest source commit: [b41c1d8](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/b41c1d8216f3ae3e1d8ad81cb6a059d4ee2ee8db).
- CI #1158 / [48427671332](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48427671332) passed handover gate, import, simulation contracts, flight model, integrated flight execution/save-load, vehicle staging, engine/gimbal, orbital mechanics/guidance, landing, booster recovery and catch-tower focused suites. It failed Apollo16 integration.
- CI #1158 mission trace: S-IC separation63.965km /2730.14m/s horizontal /741.16m/s vertical; S-II cutoff141.354km /6736.63m/s horizontal /84.50m/s vertical at559.6s; S-IVB first cutoff151.317km /7506.53m/s horizontal /55.90m/s vertical. The8,500.29s parking coast decayed to ground; TLI began from ground. S-IVB restart event occurred but no final stage/payload separation.
- Root causes already corrected: Earth rotation required both inertial launch velocity and co-rotating atmosphere; flight-plan validator needed max altitude_gain aligned to OrbitalGuidance; previous gain0.0025 applied to the wrong plan builder. CI #1156 confirmed launch frame; CI #1158 confirmed save/load and Apollo profile wiring.
- Current code commit b41c1d8 raises Apollo16 S-II altitude_gain to0.02 (Earth-orbit test remains0.0005), expands OrbitalGuidance and FlightPlanModel validation max to0.02, retains desired radial-speed cap250m/s, and updates profile regression assertion. This is a game-tuned guidance parameter, not a change to NASA data or propulsion. IMPLEMENTED / NOT AUTOMATED TESTED.
- CI #1159 / [48428172689](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48428172689) was IN PROGRESS at Initialize containers when this handover was refreshed. This docs-only checkpoint may supersede it; no result is claimed. Inspect the newest run after this commit, not #1159 if it was cancelled.
- Open issues: #27 Super Heavy integrated catch; #29 Apollo16 mission. #28 S-IC thrust is CLOSED / verified.
- Next exact task: inspect CI on the latest checkpoint. If focused flight execution/save-load passes, inspect Apollo16 report. Compare S-II cutoff with174.161km /6980m/s inertial target and S-IVB cutoff with172.908km /~7805m/s circular inertial speed. Compute apsides and require positive periapsis before the8,500.29s coast. If still short, use requested/applied radial and tangential acceleration plus available thrust telemetry; do not change NASA times, source thrust, stage masses, propellant or acceptance tolerances.
- Then continue Starship/Super Heavy tier: full default end-to-end now asserts actual Ship touchdown and accepted Super Heavy tower catch. Issue #27 remains open; no current-head integrated catch result has run after the Apollo registry gate blocked later tests.
- No local Godot/APK/device test; CI only. No autonomous background execution.

## LATEST HANDOVER — 2026-12-09, Apollo S-II radial climb-rate retune

- Repository https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android; branch development.
- Latest source checkpoint [a8e64df](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/a8e64dfc6b66b2df4827c91a1fbbe99da9376f7c).
- CI #1158 / [48427671332](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48427671332) passed handover gate, import, simulation contracts, flight model, integrated flight execution (including launch frame and save/load), vehicle staging, engine/gimbal, orbit, landing, booster recovery and catch tower suites. It failed Apollo16 mission in modular content registry.
- Apollo16 trace after profile wiring/validator fix: S-IC separation63.965km /2730.14m/s horizontal /741.16m/s vertical; S-II cutoff141.354km /6736.63m/s horizontal /84.50m/s vertical at559.6s, versus NASA174.161km /6571m/s Earth-fixed (inertial target6980). S-IVB first cutoff151.317km /7506.53m/s horizontal /55.90m/s vertical, versus NASA172.908km /7400m/s Earth-fixed. 8,500.29s coast decayed to ground; TLI started from ground. Restart event recorded; no final payload separation.
- CI #1157 root cause (FlightPlanModel validator max0.001 rejected Apollo S-II gain0.0025) fixed in [a8e64df](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/a8e64dfc6b66b2df4827c91a1fbbe99da9376f7c). CI #1158 confirms snapshot/save-load tests now pass.
- S-II gain0.0025 improved cutoff altitude by~31km but still misses target by~33km; observed vertical speed84.5m/s closely tracks gain×altitude-error. Current proposed tuning increases Apollo16 S-II altitude_gain to0.02 and expands both controller and flight-plan validator max to0.02; radial-speed command remains capped at250m/s. This is a game-tuned guidance parameter, not a source vehicle value. It is a hypothesis awaiting CI.
- Do not change engine thrust, stage mass, propellant, NASA event times or QA thresholds. Open #29 Apollo16; open #27 Super Heavy catch; #28 closed.
- Next: commit S-II gain0.02 plus profile assertion and all required docs; run CI. Inspect S-II endpoint, S-IVB first cutoff and computed orbital apsides. If parking orbit still suborbital, inspect radial/tangential acceleration and stage thrust budget before further tuning. Require positive periapsis before allowing long coast/TLI.
- No local Godot/APK/device test; CI only. No autonomous background execution.

## LATEST HANDOVER — 2026-12-09, orbital-gain validator mismatch correction

- Repository https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android; branch development.
- Latest source checkpoint: [3d7e7f0](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/3d7e7f052f5145811ad1c5258bd2868451753b2d).
- CI #1157 / [48427239089](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48427239089) passed the mandatory handover gate, import and focused simulation contracts, then failed integrated flight execution on save/restore assertions. Log: "Launch-site inertial frame metadata survives flight save/load", "Saturn V three-stage flight snapshot restores", and "Saturn V snapshot preserves the Apollo payload and all three detached stages".
- Root cause: Apollo16 mission S-II profile now uses altitude_gain0.0025 in configure_saturn_v_apollo16_lunar_mission(), but FlightPlanModel validation still capped altitude_gain at0.001 (line255). from_dict therefore rejected the Apollo16 flight plan and the simulator snapshot. Controller max had already been raised to0.005. Updated FlightPlanModel allowed range to0.005; split snapshot restoration assertion so future failures identify whether restore or metadata is at fault.
- CI #1156 previously confirmed launch-frame/co-rotating atmosphere tests and focused vehicle/recovery/orbit tests pass, but Apollo16 mission still ran with old0.0005 gain because the prior edit targeted the Earth-orbit test builder. Correct Apollo16 builder now uses0.0025, Earth-orbit test remains0.0005.
- Current fix is IMPLEMENTED / NOT AUTOMATED TESTED. No NASA event times, propulsion values, masses, propellant or QA tolerances changed.
- Open #27 Super Heavy integrated catch; open #29 Apollo16 mission. #28 closed/verified.
- Next exact action: commit validator + split regression + updated handover/log/registers. Run CI. Verify snapshot restore, then inspect Apollo16 S-II cutoff and S-IVB first-burn event endpoints. Only proceed to long coast/TLI once positive periapsis and stable parking orbit are demonstrated.
- No local Godot, APK export, install or physical Galaxy A15 test. CI only; no background execution.

## LATEST HANDOVER — 2026-12-09, Apollo S-II profile target applied to the correct mission

- Repository: https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android; branch development.
- Current source checkpoint before this commit: [9235c07](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/9235c07eefc4c6a2cafe4ff122bd140027b9efce); documentation gate correction [5beda2d](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/5beda2dd072b3dc75e3f12170da9718a1ffe74e5).
- CI #1156 / [48426720280](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48426720280) passed the handover gate, project import, simulation contracts, flight model, integrated flight execution (including launch rotation + co-rotating atmosphere and save/load tests), vehicle staging, engine/gimbal, orbital, landing, booster recovery and catch-tower focused suites. It failed in modular content registry's Apollo16 end-to-end mission assertions.
- Exact report: S-IC/S-II separation and S-IVB restart occurred. S-II cutoff at110.492km /6757.74m/s horizontal /31.72m/s vertical; NASA event point174.161km /6571m/s Earth-fixed (inertial target6980). S-IVB first cutoff at114.876km /7524.30m/s horizontal /29.31m/s vertical; NASA point172.908km /7400m/s Earth-fixed. After 8,500.29s coast, state decayed to ground. TLI started from ground, S-IVB propellant75,022kg, no final S-IVB separation/payload separation.
- Root cause of the ineffective S-II gain change: it was applied to the wrong FlightPlan builder. The first S-II step in flight_plan.gd belongs to the separate Saturn V Earth-orbit test profile; Apollo16 uses configure_saturn_v_apollo16_lunar_mission() later in the file, which still had altitude_gain0.0005. The Apollo16 plan is now set to0.0025, while the unrelated Earth-orbit test profile is restored to0.0005. This is a direct profile wiring fix, not a change to propulsion or cutoff timing.
- Launch frame source changes from9235c07 now passed the focused flight-execution and vehicle-staging portions of CI #1156. Co-rotating atmosphere prevented the false pad crosswind. S-II mission trajectory and full Apollo remain unverified.
- CI #1155 gate failure (missing handover) was corrected in [5beda2d](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/5beda2dd072b3dc75e3f12170da9718a1ffe74e5).
- Open issues: #27 Super Heavy integrated catch; #29 Apollo16 mission. #28 S-IC thrust is closed/verified.
- Next exact action: commit the correct Apollo16 profile change and updated handover/log/registers. Run CI. Inspect S-II event endpoint and S-IVB first-burn cutoff. If the trajectory still misses, inspect the controller's actual active parameters and radial/tangential acceleration trace before tuning again. Do not change NASA event times, source engine thrust, masses, propellant or acceptance tolerances.
- No local Godot/APK/device test. No physical Galaxy A15 validation. No autonomous background execution.

## LATEST HANDOVER — 2026-12-09, co-rotating atmosphere implementation / CI handover-gate correction required

- Repository: https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android
- Branch: development; never merge or push to main.
- Latest source commit: [9235c07](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/9235c07eefc4c6a2cafe4ff122bd140027b9efce).
- Session entry gate: read complete live AGENTS.md, full docs/AI_HANDOVER.md (all1511 lines), full docs/AI_INSTRUCTIONS.md, and relevant development plan/assembly/modular-content documents before continuing. Branch HEAD, Actions and issues refreshed.
- Active wave: Saturn V Apollo16 trajectory + shared launch-frame physics; Starship/Super Heavy remains the paired recovery programme.
- CI #1155 / [48426033892](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48426033892) FAILED before tests at scripts/verify_ai_handover_gate.sh: HANDOVER GATE FAILED: this commit/PR does not update docs/AI_HANDOVER.md. Root cause is procedural: source commit9235c07 changed simulator/test files but omitted the mandatory handover update. No project tests ran in #1155. This documentation checkpoint is specifically to satisfy the gate and record the failure.
- CI #1154 / [48425447320](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48425447320) passed import and earlier focused suites but failed integrated flight execution: Saturn V powered liftoff assertion. Root cause confirmed: seeding the correct Kennedy inertial eastward velocity (~408.7m/s) while continuing to model the atmosphere as stationary produced a false ~409m/s crosswind at the pad, creating aerodynamic lift/drag inconsistent with a parked vehicle.
- Source commit9235c07 implements the co-rotating atmospheric frame: launch latitude/rotation flag persists in save snapshots; launch inertial velocity is seeded from Earth rotation; active vehicle, detached stages and booster each receive atmosphere wind evaluated at their own altitude. Added regression assertions for initial launch max-Q below100Pa and launch-frame save/load. This is IMPLEMENTED / NOT AUTOMATED TESTED because #1155 stopped at the handover gate.
- Earlier current-wave changes still awaiting integrated mission evidence: FlightModel Earth rotation rate/helper; Kennedy LC-39A latitude28.6084°; Starbase Pads1/2 latitude25.9973°; Apollo S-II altitude-error gain0.0025 (validated controller maximum0.005, radial command capped250m/s). No NASA event time, engine thrust, stage mass, propellant or acceptance tolerance was changed.
- CI #1153 / [48425131425](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48425131425) failed integrated flight execution because the synthetic saturn_test_pad fixture omitted latitude while the test expected Kennedy rotation; fixed in the next fixture commit. CI #1149 had a missing FlightModelRef preload; fixed. CI #1146 had an untyped Array[int] fixture; fixed. Preserve all historical results.
- Open issues: [#27](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/issues/27) Super Heavy integrated return/catch remains unproven; [#29](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/issues/29) Apollo16 mission remains unvalidated. [#28](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/issues/28) is CLOSED / verified.
- Exact next action: commit this handover/log/register checkpoint, allow the new CI to reach import/flight execution/vehicle staging/content registry, then inspect the first failing test or the Apollo16 mission report. Verify the restart regression and parking-orbit insertion before attempting the 8,500.29s coast. Do not relax NASA event times, thrust/mass/propellant values or acceptance thresholds.
- Files in source commit9235c07: simulation/flight_simulator.gd (launch-site latitude/rotation persistence and co-rotating wind for active/detached bodies), qa/test_flight_execution.gd (launch frame save/load and max-Q assertions). The immediately preceding source wave also changed simulation/flight_model.gd, simulation/orbital_guidance.gd, simulation/flight_plan.gd, Saturn/base manifests and content-registry/flight-execution tests.
- No local Godot run, APK export, install or physical Galaxy A15 test was performed. CI is the only execution environment. No autonomous background work is guaranteed after the session closes.

## LATEST HANDOVER — 2026-12-09, launch rotation fixture correction

- Repository https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android; branch `development`; no merge to main.
- Earth rotation correction: FlightModel helper computes eastward inertial velocity from latitude; simulator applies it only when launchpad has `latitude_deg`. Kennedy LC-39A and Starbase Pads1/2 have latitudes. CI #1153 passed import and simulation contracts, then failed integrated flight execution because the synthetic `saturn_test_pad` fixture omitted latitude while asserting Kennedy velocity. Fixture now updated to latitude28.6084°. CI #1154 needed.
- Apollo S-II profile altitude gain0.0025 (max validated0.005; radial target still capped250m/s) committed with the frame correction; integrated Apollo mission not yet reached in CI due earlier flight-execution fixture failure.
- Pre-rotation Apollo trace: S-IC separation63.47km /2320m/s horizontal /732m/s vertical; S-II cutoff108.33km /6333m/s; S-IVB cutoff112.80km /7038m/s; parking coast decayed to ground. NASA endpoints S-II174.161km /6571m/s Earth-fixed, S-IVB cutoff172.908km /7400m/s Earth-fixed. New launch velocity ~408.7m/s at Kennedy should correct inertial-frame offset; S-II profile adjustment targets altitude shortfall.
- Earlier CI #1146 typed Array fixture error fixed; workflow staging timeout60s and progress markers. CI #1149 missing FlightModelRef preload fixed. Do not claim tests pass until latest CI.
- Next: run #1154, verify vehicle staging no hang, then integrated Apollo report. If S-II remains below target, tune gravity turn/radial profile based on trace; do not alter NASA event times or engine data. Require stable positive-periapsis parking orbit before coast, then TLI.
- Starship/Super Heavy V1 still has unverified booster tower catch and zero-fuel ship landing; keep paired tiered development queued until Saturn's trajectory is reliable, then move to shared recovery refinements. Issues #29/#27 remain open.
- No local Godot/APK/device test; CI only. No background wake-up.
## LATEST HANDOVER — 2026-12-09, launch frame + S-II profile corrections

- Repository https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android; branch `development`; do not merge to main.
- Current branch has Earth rotation constant/helper, launch-state velocity seeding from launchpad latitude, Kennedy LC-39A28.6084°, Starbase Pads1/2 25.9973°. Added `FlightModelRef` preload in simulator after CI #1149 found missing identifier. Earlier helper functions in FlightModel preserved.
- S-II profile altitude gain changed0.0005→0.0025 (max validated0.005; desired radial speed cap remains250m/s) to address S-II cutoff108.33km vs NASA174.161km. This is a hypothesis awaiting mission CI.
- CI #1146 failed Vehicle Staging due untyped Array literal; explicit Array[int] fixtures now used and 60s timeout/progress markers are present. CI #1147/#1148 failed Apollo mission: S-IC separation63.47km /2320m/s horizontal /732m/s vertical; S-II cutoff108.33km /6333m/s; S-IVB cutoff112.80km /7038m/s. Coast decayed to ground. S-IVB restart works. Source endpoints: S-II174.161km /6571m/s Earth-fixed; S-IVB first cutoff172.908km /7400m/s Earth-fixed.
- CI #1149 failed startup smoke because simulator lacked the FlightModelRef preload; fixed. CI #1152 was superseded by preload correction. Await next CI.
- Next: validate compile and all QA. If passes, inspect S-II/S-IVB trajectory report against NASA endpoints. Require parking orbit apsides stable before coast; only then TLI target319.199km /10433m/s Earth-fixed (~10840m/s inertial) and ejection14355.1s.
- Do not alter NASA event times, mass, thrust, propellant, or QA tolerances. Starship/Super Heavy paired wave remains queued until Saturn mission verified. Issues #29/#27 remain open.
- No local Godot/APK/device tests; CI only. No autonomous background execution.

## LATEST HANDOVER — 2026-12-09, S-II radial profile correction pending CI

- Repository https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android; branch `development`; do not merge into main.
- Current branch includes launch-site Earth rotation correction: FlightModel rate7.2921159e-5rad/s, latitude metadata Kennedy28.6084° and Starbase25.9973°, simulator initial eastward inertial velocity seeded only when latitude exists. Tests check Kennedy ~408.7m/s.
- CI #1146 typed-array issue fixed with explicit `Array[int]` fixtures; progress markers around cutoff/shutdown/manual relight. CI #1148 still fails Apollo trajectory because it was built from pre-rotation commit3a13349. Newer CI #1149 is testing commit2b100f5.
- Apollo pre-rotation trace: S-IC separation63.47km /2320m/s horizontal /732m/s vertical; S-II separation108.33km /6333m/s; S-IVB cutoff112.80km /7038m/s; coast to ground. NASA endpoint S-II cutoff174.161km /6571m/s Earth-fixed, S-IVB cutoff172.908km /7400m/s Earth-fixed. Launch rotation should add ~409m/s inertial at Kennedy, but doesn't fix altitude.
- Identified S-II guidance cause: altitude gain0.0005 set desired radial climb speed too low (~55m/s initially), while vehicle begins with ~700m/s vertical speed and gravity turn. Changed Apollo S-II profile altitude gain to0.0025; allowed guidance range max0.005, desired radial speed remains capped250m/s. No thrust/mass/propellant/time/acceptance changes. Regression assertion added.
- Next: commit S-II profile correction and check full mission CI. If S-II reaches174km, inspect S-IVB cutoff at172.9km and Earth-fixed7400m/s (inertial ~7809m/s). Confirm parking-orbit apsides stable before long coast. Then verify TLI to319.199km /10433m/s Earth-fixed (~10840m/s inertial) and spacecraft separation at14355.1s. Keep NASA event points fixed.
- Starship/Super Heavy paired development remains queued until Saturn mission passes. Issues #29/#27 remain open. No local Godot/APK/device tests; no autonomous background work.
## LATEST HANDOVER — 2026-12-09, launch-frame correction / Apollo trajectory blocker

- Repository https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android; branch `development`; do not merge into main.
- Latest development commit before this patch: `3a133492a9df1c0361449bb4c00660edc083c922`. CI #1146 run48422803648 failed Vehicle Staging after60s; log exposed a typed-array mismatch in an engine cutoff fixture. CI #1147 run48423334377 failed Apollo integrated content-registry mission.
- Apollo trace from #1147: S-IC separation63.47km, vx2320m/s, vy732m/s; S-II separation108.33km, vx6333m/s, vy33.5m/s; S-IVB first cutoff112.80km, vx7038m/s. Coast decayed to ground; TLI began at ground with no orbital insertion. S-IVB restart count1 worked. NASA dossier endpoint for S-IVB cutoff is172.908km /7400m/s Earth-fixed; orbit insertion172.914km /7402m/s Earth-fixed.
- Dossier notes NASA velocities are Earth-fixed but simulator vx is inertial, requiring ~409m/s rotational contribution at Kennedy. Added Earth rotation rate and launch-site eastward velocity initialisation when `latitude_deg` exists. Added latitude28.6084° to Kennedy LC-39A and25.9973° to Starbase Pads1/2. Tests verify ~408.7m/s at Kennedy and initial state seeding.
- CI #1146 type mismatch fixed by using explicit `Array[int]` for outboard engine cutoff fixture; restart test now prints markers before/after cutoff, shutdown and manual synchronizer. Workflow already has60s timeout.
- Next: commit this patch and inspect CI. Then investigate why S-II cutoff is66km below the NASA event endpoint despite correct nominal stage masses/thrust/propellant. Current S-IC separation has large vertical velocity; review gravity-turn schedule and use sourced event points without changing their times. S-IVB first burn is cutoff at NASA event with altitude/speed far below endpoint; do not extend burn or change propellant/thrust to fake result. Validate parking orbit with apsides/stability before allowing long coast. Only then work TLI and spacecraft ejection.
- Preserve exact NASA event times, source mass/thrust/propellant and QA tolerances. Keep Starship/Super Heavy paired work queued until Saturn mission can complete. Issue #29 and #27 remain open unless verified.
- No local Godot, APK or device test was run; CI is the only current execution environment. No autonomous background work is guaranteed.

## LATEST HANDOVER — 2026-12-09, vehicle-staging CI hang instrumentation

- Repository: https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android; branch `development`; do not merge/push to `main`.
- Starting HEAD: `335f80e30688434250f5a1c809efe70165b1a220`. CI #1145 / run `48422343383` passed import, sprite validation, startup smoke, flight execution and family-bound profile tests, then remained in `Run vehicle staging tests` without a retrievable log artifact.
- Added a60-second timeout to the vehicle-staging workflow step and print markers immediately before and after the manual restart control synchronizer. This will expose whether the synchronizer is hanging rather than leaving a45-minute job running indefinitely. No runtime pass claimed.
- Restart source changes: planned cutoff indices clear on restart, failed-engine indices persist, all-engine failure blocks restart, manual and mission-plan restart share the stack lifecycle. Vehicle staging regression performs planned cutoff/shutdown then invokes the manual control synchronizer and checks restored thrust/count/throttle.
- Apollo integrated mission #1141 remains failed: S-IC separation63.47 km /2.32 km/s /732 m/s; S-II separation108.33 km /6.33 km/s /33.5 m/s; S-IVB first cutoff706.3 s at112.80 km /7.04 km/s /30.4 m/s with75,022 kg remaining; coast decayed to ground. TLI relight had0 N due cutoff latch.
- Next exact task: use bounded CI #1146 and the last progress marker to isolate the restart test hang. Once vehicle staging passes, confirm Apollo restart thrust and then implement launch-site Earth-rotation frame conversion; S-II target endpoint remains174.161 km /6,571 m/s Earth-fixed. Review source velocity as scalar total speed before adjusting mission targets.
- Do not change NASA event times, source thrust/mass/propellant or acceptance thresholds. Issue #29 OPEN; #27 OPEN / NOT FIXED. Starship/Super Heavy paired development follows Saturn orbital insertion.
- No manual Godot/APK/device tests were run. No autonomous background work is guaranteed.

## LATEST HANDOVER — 2026-12-09, typed cutoff-index fixture correction

- Repository: https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android; branch `development`; do not merge/push to `main`.
- Starting HEAD: `e04bca7f2be578c91b3849d5fd661d97922bd061`. CI #1146 / run `48422803648` passed import, startup smoke, sprite validation, simulation contracts, flight model, flight execution and flight-profile tests. Vehicle staging failed because a single-element literal `[0]` was passed to a function requiring typed `Array[int]` at `qa/test_vehicle_staging.gd:119`; the process was stopped by the new60-second timeout.
- Important: the progress log confirms the manual restart control synchronizer was NOT reached in #1146. Do not diagnose a hang in the restart implementation from this run. The test now uses an explicitly typed `Array[int]` variable.
- Restart source implementation remains: planned cutoff indices clear on restart, failed-engine indices persist, all-engine failure blocks restart, and manual/mission-plan relights share the same lifecycle. Validation pending.
- Apollo mission CI #1141 still failed ascent/orbit: S-IC separation63.47 km /2.32 km/s /732 m/s; S-II separation108.33 km /6.33 km/s /33.5 m/s; S-IVB first cutoff706.3 s at112.80 km /7.04 km/s /30.4 m/s with75,022 kg remaining; coast decayed to ground. TLI relight had0 N due cutoff latch.
- Next exact task: validate the typed-array correction and reach the manual restart synchronizer. Once staging passes, verify Apollo relight thrust, then implement launch-site Earth-rotation frame conversion and retune S-II ascent against174.161 km /6,571 m/s Earth-fixed endpoint. Treat NASA Press Kit velocity entries as scalar speed magnitudes; do not overfit a horizontal target at S-IC separation.
- Do not change NASA event times, source thrust/mass/propellant or acceptance thresholds. Issue #29 OPEN; #27 OPEN / NOT FIXED. Starship/Super Heavy paired development follows Saturn orbital insertion.
- No manual Godot/APK/device tests were run. No autonomous background work is guaranteed.

## LATEST HANDOVER — 2026-12-09, vehicle-staging CI hang instrumentation

- Repository: https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android; branch `development`; do not merge/push to `main`.
- Starting HEAD: `335f80e30688434250f5a1c809efe70165b1a220`. CI #1145 / run `48422343383` passed import, sprite validation, startup smoke, flight execution and family-bound profile tests, then remained in `Run vehicle staging tests` without a retrievable log artifact.
- Added a60-second timeout to the vehicle-staging workflow step and print markers immediately before and after the manual restart control synchronizer. This will expose whether the synchronizer is hanging rather than leaving a45-minute job running indefinitely. No runtime pass claimed.
- Restart source changes: planned cutoff indices clear on restart, failed-engine indices persist, all-engine failure blocks restart, manual and mission-plan restart share the stack lifecycle. Vehicle staging regression currently performs planned cutoff/shutdown then invokes the manual control synchronizer and checks restored thrust/count/throttle.
- Apollo integrated mission #1141 remains failed: S-IC separation63.47 km /2.32 km/s /732 m/s; S-II separation108.33 km /6.33 km/s /33.5 m/s; S-IVB first cutoff706.3 s at112.80 km /7.04 km/s /30.4 m/s with75,022 kg remaining; coast decayed to ground. TLI relight had0 N due cutoff latch.
- Next exact task: use bounded CI #1146 and the last progress marker to isolate the restart test hang. Once vehicle staging passes, confirm Apollo restart thrust and then implement launch-site Earth-rotation frame conversion; S-II target endpoint remains174.161 km /6,571 m/s Earth-fixed. Review source velocity as scalar total speed before adjusting mission targets.
- Do not change NASA event times, source thrust/mass/propellant or acceptance thresholds. Issue #29 OPEN; #27 OPEN / NOT FIXED. Starship/Super Heavy paired development follows Saturn orbital insertion.
- No manual Godot/APK/device tests were run. No autonomous background work is guaranteed.

## LATEST HANDOVER — 2026-12-09, restart regression isolation

- Repository: https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android; branch `development`; do not merge/push to `main`.
- Starting HEAD: `9aafc9cdd57207cab784370309bbf701f1615fa4`. CI #1144 / run `48421624430` passed import, startup smoke, integrated flight execution and family-bound profile tests, but `Run vehicle staging tests` remained in progress for >6 minutes with no retrievable logs. A follow-up push supersedes this run; no pass is claimed.
- The test's manual restart regression was coupled to a full physics tick after relight. It now calls `ignite_active_stage()`, performs planned engine cutoff + shutdown, then directly invokes `_sync_active_stage_controls(0.5)` (the exact control synchronizer called by `step()`). Assertions still require restart count1, active engine count1, thrust100 kN, throttle0.5 and an empty planned-cutoff list.
- Source restart fix remains: planned cutoff indices clear on restart, failed-engine indices persist, and restart is rejected if every engine failed. The same lifecycle method is used by manual and plan-driven restart.
- Apollo mission CI #1141 still fails ascent/orbit: S-IC separation63.47 km /2.32 km/s /732 m/s; S-II separation108.33 km /6.33 km/s /33.5 m/s; S-IVB first cutoff706.3 s at112.80 km /7.04 km/s /30.4 m/s with75,022 kg remaining. Coast decayed to ground; TLI restart had0 N due cutoff latch.
- Next exact task: validate the isolated restart regression and ensure TLI restart has nonzero thrust. Then implement launch-site Earth-rotation frame conversion (the current flight model's local horizontal speed omits the launch site's rotational contribution while orbital targets are inertial) and retune S-II vertical profile against the sourced174.161 km /6,571 m/s Earth-fixed endpoint. Do not change NASA times, masses, thrust or tolerances.
- Issue #29 OPEN; #27 OPEN / NOT FIXED. Keep Starship/Super Heavy paired wave queued after Saturn orbital insertion. No local Godot/APK/device tests; no autonomous background wake-ups.

## LATEST HANDOVER — 2026-12-09, restart-path GDScript typing correction

- Repository: https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android; branch `development`; do not merge/push to `main`.
- Starting HEAD: `4fe87c622e5e1e70ea2958511097851023e00670`. CI #1143 / run `48421285926` failed at startup smoke-test compile: GDScript could not infer four boolean locals in `FlightSimulator._sync_active_stage_controls()` because the active stage is dynamically typed. The follow-up adds explicit boolean annotations; no runtime tests ran in #1143.
- Engine restart changes: `VehicleStack.restart_active_stage()` clears planned cutoff indices, preserves failed-engine indices, and records reactivated indices; manual throttle relight now calls the same lifecycle path as mission-plan relight. Restart is rejected if all engines genuinely failed. Vehicle-staging test covers planned cutoff followed by manual relight and restored thrust.
- Apollo CI #1141 reached mission but ascent remained below parking orbit; S-IVB TLI restart logged but thrust0 because planned cutoff persisted. S-IC separation63.47 km /2.32 km/s /732 m/s; S-II separation108.33 km /6.33 km/s /33.5 m/s; S-IVB first cutoff706.3 s at112.80 km /7.04 km/s /30.4 m/s with75,022 kg remaining.
- Next exact task: validate type correction in CI; confirm planned-cutoff restart restores active thrust in vehicle-staging and Apollo tests. Then correct the launch-frame/orbital velocity handling and S-II ascent trajectory. Review NASA Press Kit's velocity column as scalar total speed and the missing launch-site Earth-rotation contribution before changing the flight profile.
- Do not change NASA event times, source thrust/mass/propellant or acceptance thresholds. Issue #29 OPEN; #27 OPEN / NOT FIXED. Keep Starship/Super Heavy paired development queued after Saturn trajectory.
- No manual Godot/APK/device tests were run. No autonomous background work is guaranteed.

## LATEST HANDOVER — 2026-12-09, unified engine restart lifecycle

- Repository: https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android; branch `development`; never merge/push to `main`.
- Starting HEAD: `5b5882615777f008691ff17f6243f5dc43cfd7fa`. CI #1142 / run `48420585931` was still executing Vehicle Staging when code review found the manual-throttle restart path bypassed the newly fixed `VehicleStack.restart_active_stage()`.
- Stack-level restart fix clears planned cutoff indices, preserves failed-engine indices and journals reactivated engines. New follow-up routes manual relights through the same lifecycle method, permits restart eligibility despite zero available thrust caused solely by planned cutoff, and rejects restart when every engine has genuinely failed.
- Vehicle-staging regression now tests manual throttle relight after planned engine-group cutoff and checks active thrust restoration. New code is NOT AUTOMATED TESTED until CI completes.
- Apollo mission evidence from CI #1141: S-IC separation63.47 km /2.32 km/s /732 m/s; S-II separation108.33 km /6.33 km/s /33.5 m/s; S-IVB cutoff706.3 s at112.80 km /7.04 km/s /30.4 m/s with75,022 kg remaining. The coast decayed to ground; S-IVB TLI restart logged but thrust0 due persistent cutoff state. Separate ascent guidance tuning remains unresolved.
- Next exact task: inspect CI for unified restart. Confirm the stage relight regression passes and Apollo TLI engine has nonzero available thrust after restart. Then diagnose ascent: the S-II stage needs to reach the NASA 174.161 km / 6,571 m/s Earth-fixed state by its cutoff; the current model reaches only108.33 km /6.33 km/s horizontal. Review the Apollo 16 Press Kit's velocity field as scalar total velocity, not an explicitly horizontal component, and validate the Earth's rotation frame conversion before further tuning.
- Do not change NASA event times, source thrust/mass/propellant or acceptance thresholds. Issue #29 OPEN; #27 OPEN / NOT FIXED. Continue paired Starship/Super Heavy wave once Saturn trajectory is addressed.
- No manual Godot/APK/device tests were run. No autonomous background work is guaranteed.

## LATEST HANDOVER — 2026-12-09, S-IVB relight state correction

- Repository: https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android; branch `development`; never merge/push to `main`.
- Starting HEAD: `c67f15f31eb916e6ffcac8ba5c27acf6ebfac41e`. CI #1141 / run `48419955984` passed import, flight execution, vehicle staging, orbital mechanics, landing guidance, booster recovery guidance, dual catch tower and plan configuration tests; it reached and FAILED the Apollo integrated mission.
- Exact Apollo trace: S-IC separation t=161.8 s, altitude63,471.4 m, horizontal2,320.3 m/s, vertical732.4 m/s. S-II separation t=559.6 s, altitude108,332.9 m, horizontal6,333.3 m/s, vertical33.5 m/s. S-IVB first-burn cutoff t=706.3 s, altitude112,803.9 m, horizontal7,038.2 m/s, vertical30.4 m/s, propellant75,022.3 kg. The 8,500.29 s coast decayed to ground.
- At TLI restart the S-IVB still had75,022.3 kg propellant, but thrust was0 N and cutoff event `apollo16.s_ivb.tli_cutoff` was rejected. Root cause confirmed in code: `cutoff_engine_indices` persists after `restart_active_stage()`, so the restart event was logged without restoring the J-2's available thrust.
- Current fix in this checkpoint: `VehicleStack.restart_active_stage()` clears planned cutoff indices, preserves failed-engine indices, and records reactivated engine indices/active count. Vehicle-staging regression now performs planned cutoff then restart and asserts thrust returns.
- Remaining independent failure: S-IC/S-II ascent still misses NASA endpoint states; first-burn cutoff at706.21 s occurs at only112.8 km /7.04 km/s, below the172.914 km parking-orbit target. Do not relax timeline or target. The S-IC exponent0.5 experiment lowered separation altitude and improved horizontal speed but left S-II far below target; next tune gravity-turn shape using actual endpoint telemetry.
- Previous CI #1141 run: https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48419955984. Current checkpoint NOT AUTOMATED TESTED until new CI completes.
- Do not change NASA event times, stage thrust/mass/propellant or acceptance thresholds. Issue #29 remains OPEN; #27 remains OPEN / NOT FIXED. After the Saturn fix, resume the paired Starship/Super Heavy recovery wave.
- No manual Godot/APK/device tests were run. No autonomous background work is guaranteed.

## LATEST HANDOVER — 2026-12-09, CI #1140 vehicle-staging fixture correction

- Repository: https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android; branch `development`; do not merge/push to `main`.
- Current HEAD before this fixture correction: `6eeaff69b974f14ec220bfb4e31c3546540d3d3d`. CI #1140 / run `48419633713` passed project import and integrated flight-execution tests, including the new gravity-turn shaping and timed-cutoff assertions. It failed one vehicle-staging assertion because the post-TLI coast duration still referenced step14 instead of step13 in the 16-step plan. The spacecraft ejection event is step14.
- Test correction updates only the post-TLI coast duration index. No simulation source changes in this checkpoint. The modular content registry/Apollo mission did not run in #1140.
- Physics changes still awaiting integrated validation: Apollo S-IC gravity-turn exponent0.5; S-IVB parking-orbit tolerance2 m/s; first-burn cutoff706.21 s, ten-second coast to716.21 s and TLI cutoff9558.42 s. Radial-priority guidance passed focused QA in CI #1138.
- Next exact task: inspect CI for this correction. Vehicle staging and modular content registry must pass before assessing S-IC/S-II/S-IVB trajectory and TLI. If mission runs, capture all insertion completion events, S-IVB propellant, coast-start osculating periapsis and final payload/ejection state.
- Do not change NASA event times, thrust, stage propellant, acceptance thresholds or catch tolerances. Issue #29 OPEN; #27 OPEN / NOT FIXED. Keep paired Starship/Super Heavy development active after the Apollo blocker.
- No manual Godot/APK/device tests were run. No autonomous background work is guaranteed.

## LATEST HANDOVER — 2026-12-09, CI #1139 fixture correction

- Repository: https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android; branch `development`; do not merge/push to `main`.
- Current source checkpoint: `a7670f985e59e951c4f7151f4fe874434c82ddda`. CI #1139 / run `48419252060` imported/compiled the project and passed the new gravity-turn shaping assertions, but FAILED one legacy flight-execution assertion requiring `SHUTDOWN_ACTIVE_STAGE`. The Apollo plan now uses timed engine-cutoff events on the insertion steps. The spacecraft ejection test also used the old 17-step index.
- Corrective test-only checkpoint updates the flight-execution assertion to validate the S-IVB timed first-burn/TLI cutoff events and updates the ejection event index to step14 in the 16-step plan. The integrated Apollo mission was NOT run in #1139 because the earlier flight-execution test failed.
- Physics changes awaiting integrated validation: Apollo S-IC gravity-turn exponent0.5; parking-orbit horizontal/vertical tolerances2 m/s; S-IVB first-burn cutoff706.21 s, 10 s coast to716.21 s insertion and TLI cutoff9558.42 s. Earlier radial-priority correction passed its focused test in CI #1138.
- Next exact task: inspect CI for this fixture correction. Ensure flight execution and vehicle staging pass; then inspect the Apollo mission report for S-IC separation state, S-II cutoff state, S-IVB parking orbit and TLI. Do not claim the mission is working until payload separation and final ejection complete.
- No NASA event time, thrust, stage propellant or acceptance criterion may be changed to force a pass. Issue #29 OPEN; #27 OPEN / NOT FIXED. Keep both vehicle programmes moving in paired waves.
- No local Godot tests/APK/device tests were run. No autonomous background work is guaranteed.

## LATEST HANDOVER — 2026-12-09, Apollo 16 orbit-coast and S-IC gravity-turn correction

- Repository: https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android; branch `development`; never merge or push to `main`.
- Starting HEAD: `2eac3c76e6962ac30f702e198d69d4dd322e2a8e`. CI #1138 / run `48417926116` passed focused radial-priority guidance but FAILED integrated Apollo mission.
- Trace: S-II separation t=559.6 s, altitude169,230.9 m, horizontal speed6,031.2 m/s, vertical speed+2.84 m/s. S-IVB insertion completed t=899.4 s at altitude169,676.5 m, horizontal speed7,783.2 m/s, vertical speed+1.63 m/s, propellant40,485.7 kg. The 8,500.29 s coast decayed into Earth; S-IVB restarted at t=9,216.5 s but TLI/payload separation were not reached. Run: https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48417926116.
- The osculating coast-start periapsis derived from the reported state is below Earth's surface; the former25 m/s insertion tolerance accepted an unstable orbit. Dossier `data/vehicles/saturn_v/references/apollo16_sa511_reference.json` records first-burn cutoff706.21 s, Earth-orbit insertion716.21 s, TLI cutoff9558.42 s. The old plan used716.21 s as cutoff and omitted the ten-second interval.
- S-II cutoff horizontal speed was ~949 m/s below the6,980 m/s inertial target; S-IC separation was ~970 m/s below its2,784 m/s target.
- Current checkpoint implementation: Apollo S-IC gravity-turn exponent0.5 with desired-pitch telemetry; parking-orbit horizontal/vertical tolerances2 m/s; S-IVB cutoff706.21 s, ten-second coast to716.21 s and TLI cutoff9558.42 s as explicit events; integrated mission requires all three orbital insertion completions. New changes NOT VERIFIED until CI finishes.
- Files changed in this checkpoint: `simulation/autopilot.gd`, `simulation/flight_plan.gd`, `qa/test_flight_execution.gd`, `qa/test_vehicle_staging.gd`, `qa/test_content_registry.gd`, `docs/DEVELOPMENT_LOG.md`, `docs/QA_TEST_REGISTER.md`, `docs/VEHICLE_COMPLETION_MATRIX.md`, `docs/ISSUE_REGISTER.md`, and this handover.
- No NASA event time, source thrust/mass/propellant value, acceptance threshold or catch tolerance was weakened. Issue #29 remains OPEN; issue #27 remains OPEN / NOT FIXED. Starship/Super Heavy stays in the paired development wave.
- Next exact task: inspect CI for this commit. Verify S-IC separation improves toward2,784 m/s and69,094 m altitude; inspect S-II 6,980 m/s cutoff, S-IVB stable periapsis, 706.21/716.21 events, parking coast, TLI and payload separation. If any state fails, diagnose from trace rather than relax the acceptance.
- No manual Godot tests, APK export/install or Galaxy A15 device tests were run. No autonomous background wake-ups are guaranteed.

## LATEST HANDOVER — 2026-12-09, Apollo 16 radial-priority guidance correction

- Repository: https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android; branch `development`; current commit to be verified after this checkpoint. Never merge or push to `main`.
- Session-start gate completed: read `AGENTS.md`, the full live `docs/AI_HANDOVER.md` and `docs/AI_INSTRUCTIONS.md`; refreshed branch HEAD, open issues and Actions.
- Starting HEAD: `ce67fe2028b5148a44863f18b6b17c50b37c8223`.
- Active wave: paired Starship/Super Heavy recovery and Saturn V Apollo 16 mission execution. Saturn V remains ahead of Neutron. Neither vehicle is ready for joint QA.
- CI #1135 / run 48218574266 FAILED in Apollo 16 integration. Exact trace: S-II separated at t=559.6 s, altitude 82,246.8 m, horizontal speed 6,166.1 m/s, vertical speed -110.9 m/s. S-IVB first burn stayed in orbital insertion and exhausted 106,821 kg propellant by t=1,043 s; no parking-orbit insertion, coast, restart, TLI or payload separation. Full run: https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48218574266.
- Corrective implementation in this checkpoint: non-prograde orbital guidance prioritises feasible radial acceleration up to available thrust/mass acceleration, then allocates remaining vector capacity to prograde acceleration. Added applied horizontal acceleration and tangential saturation telemetry. Regression test covers the observed S-IVB state and asserts bounded allocation. Updated stale QA plan expectations to 17 steps, 8,500.29 s coast and 10,840 m/s TLI; removed synthetic altitude jumps that bypassed mission-time events.
- Files changed: `simulation/orbital_guidance.gd`, `qa/test_orbital_guidance.gd`, `qa/test_content_registry.gd`, `docs/DEVELOPMENT_LOG.md`, `docs/QA_TEST_REGISTER.md`, `docs/VEHICLE_COMPLETION_MATRIX.md`, `docs/ISSUE_REGISTER.md`, and this handover.
- Validation: no local Godot tests/build/APK/device tests were run. New implementation is NOT AUTOMATED TESTED until CI for this commit finishes. CI #1137 / 48218637451 on the previous documentation-only commit was CANCELLED.
- Do not change NASA mission event times, stage propellant, thrust source values, acceptance thresholds or Super Heavy catch tolerances to force a pass. Issue #29 remains OPEN; issue #27 remains OPEN / NOT FIXED.
- Next exact task: inspect CI for this commit. If focused orbital guidance passes, inspect the new Apollo report for S-II cutoff state and S-IVB parking-orbit recovery. If still failing, diagnose the next trajectory error from telemetry; then continue Super Heavy boostback/return/catch implementation in the same tiered wave.
- Ten-minute active-session cadence applies. No autonomous background wake-ups are guaranteed after this session ends.

## LATEST HANDOVER — 2026-12-09, radial-thrust correction logged and CI refreshed

- Repository: https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android; branch `development`; current documentation HEAD [195430a](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/195430a906c945a70a3589285ee44edbb7ccc138). Never merge or push to `main`.
- Source implementation [4f338cd](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/4f338cd1ea619e1079ae5c52717e05b071dfc2e4) and focused regression assertions [c475b4e](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/c475b4e6663b14752bc9b1b5e79e4dbb5536c6ad) are recorded in `docs/DEVELOPMENT_LOG.md` commit [195430a].
- Controller behavior: keep raw requested radial acceleration for diagnosis; clamp applied radial thrust to zero when the request is negative; calculate pitch/throttle from feasible tangential and nonnegative radial acceleration; expose applied acceleration and saturation. TLI prograde behavior unchanged. No NASA event schedule, acceptance threshold, catch tolerance or fuel value changed.
- QA source asserts feasible orbit-raising pitch, nonnegative applied radial thrust, negative raw radial request and saturation at the S-II high-vertical-speed condition, and pitch within the powered upper hemisphere.
- CI: #1133 / 48218460614 on intermediate source commit 4f338cd CANCELLED; #1134 / 48218495723 on test commit c475b4e CANCELLED/superseded by documentation commits; #1135 / 48218574266 on handover commit f04b75d was IN PROGRESS at last check. The latest log-only commit 195430a has no associated push run returned yet. Refresh CI and inspect job logs before claiming validation.
- No manual Godot test/import/build/APK/device QA was run. Implementation status is IN PROGRESS / NOT YET AUTOMATED TESTED. Apollo 16 issue #29 remains OPEN / NOT VALIDATED; Super Heavy issue #27 remains OPEN / NOT FIXED.
- Next: refresh #1135 and latest branch workflow. If CI reaches the focused orbital guidance test, inspect its result. Then inspect integrated Apollo 16 trajectory telemetry and tune only against trace-backed physics while preserving NASA event times and acceptance thresholds. Continue paired Super Heavy powered-return/catch development without relaxing catch limits.
- No autonomous background work is guaranteed after session/app closure.

## LATEST HANDOVER — 2026-12-09, ascent radial-thrust feasibility correction

- Repository: https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android; active branch: `development`; do not merge or push to `main`.
- Latest code/test commits: [4f338cd](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/4f338cd1ea619e1079ae5c52717e05b071dfc2e4) constrains non-prograde orbital guidance to the upper thrust hemisphere; [c475b4e](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/c475b4e6663b14752bc9b1b5e79e4dbb5536c6ad) adds focused regression assertions.
- Implementation: preserve the raw requested radial thrust acceleration for diagnosis, clamp the applied radial thrust component to zero when the request is negative, compute pitch/throttle from the feasible tangential + nonnegative radial vector, and report applied radial acceleration plus saturation state. This prevents powered ascent from commanding below-horizon thrust. TLI prograde mode is unchanged. No NASA event time, mission acceptance threshold, catch tolerance or vehicle fuel value was changed.
- Focused QA now checks feasible orbit-raising attitude, nonnegative applied radial thrust, the infeasible high-vertical-speed S-II state, saturation telemetry, and upper-hemisphere pitch. Test file: `qa/test_orbital_guidance.gd`.
- Validation: no manual Godot test/import/build/APK/device QA was run. CI #1133 (run 48218460614) on intermediate code commit 4f338cd was CANCELLED/superseded. CI #1134 (run 48218495723) on test commit c475b4e was IN PROGRESS at handover update; refresh its final result before claiming validation.
- Status: controller feasibility correction IMPLEMENTED / NOT YET AUTOMATED TESTED. This is not proof that Apollo 16 meets the S-II cutoff altitude/speed acceptance; issue #29 remains OPEN / NOT VALIDATED. Super Heavy issue #27 remains OPEN / NOT FIXED.
- Next: inspect #1134 completion and logs. If focused tests pass, inspect the new Apollo 16 integrated trajectory telemetry to determine whether a positive-radial-only controller now produces a viable S-II ascent. Do not alter published event times or weaken acceptance. Then continue the paired Super Heavy return/catch work, preserving catch tolerances.
- No autonomous background work is guaranteed after session/app closure.

## LATEST HANDOVER — 2026-12-09, orbital ascent diagnostics and recovery budget correction

- Repository: https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android; branch `development`; never merge or push to `main`.
- Latest code checkpoint: `4bd78ad3cceff8227f4a6d87d42b04642bf97b52`. Preceding commits in this work wave: `02168617abee1ff7b610f3a9cf34dc889108b89a` (orbital guidance diagnostics) and `7933e729bcc585ec27f76a418ba3e3e4d20bdc97` (regression assertions).
- Apollo 16 source diagnosis: the S-II orbital guidance computes the required radial thrust component as `vertical_velocity_gain * (desired_vertical_speed - current_vertical_speed) + effective_radial_gravity`. At the failing trace state (altitude ~87 km, vertical speed ~1.16 km/s, horizontal speed ~1.81 km/s), this can become strongly negative. Since the flight model thrust vector is `(sin(attitude), cos(attitude))`, a negative radial component commands the vehicle to rotate below the local horizon and apply downward thrust. That explains the trajectory's severe vertical-speed reversal and descent by S-II cutoff. This is a controller feasibility problem: an ascent vehicle cannot generate downward radial thrust without pitching through the horizon. No controller behavior or NASA milestone was changed in this checkpoint.
- Added diagnostic fields to non-prograde orbital-guidance results: requested horizontal acceleration, requested radial thrust acceleration/fraction, effective radial gravity after curvature, and `requires_retrograde_radial_thrust`. Added regression assertions in `qa/test_orbital_guidance.gd`. These expose when a guidance command asks an ascent vehicle for a physically retrograde radial thrust component; tests NOT RUN.
- Starship/Super Heavy recovery code inspection found two references to undefined `braking_distance_from_horizontal`; corrected both to the already-calculated `horizontal_braking_distance` in the entry and landing terminal budget calls. This preserves the existing braking estimate and catch tolerances; it fixes the diagnostic call argument only.
- No manual tests, Godot import, APK build/export, install or device QA were run. No CI result is yet available for checkpoint `4bd78ad`; refresh workflow status before claiming anything passed.
- Saturn V issue #29 remains OPEN / NOT VALIDATED. Super Heavy issue #27 remains OPEN / NOT FIXED; the typo correction is not proof of catch feasibility. The previous Apollo failure evidence remains applicable until new CI provides updated results.
- Next: implement an ascent-feasible radial guidance strategy that does not request negative radial thrust during powered ascent, with separate behavior for orbit-raising and circularisation. Preserve published Apollo event times and acceptance thresholds. Then continue Super Heavy powered-return/divert feasibility without changing catch limits.
- No autonomous background work is guaranteed after app/session closure.

## LATEST HANDOVER — 2026-12-09, Apollo 16 CI trajectory diagnosis

- Repository: https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android; branch `development`; never merge or push to `main`.
- Starting HEAD: `9aa17a110de9372c2b9b472702dd12b2cc1524a9`.
- Read the complete prior handover before continuing. This session did so.
- Latest automatic CI run #1126 (run ID `48215016131`, commit `9aa17a1`) FAILED in the Apollo 16 integrated mission acceptance. The isolated flight-plan/staging checks and general flight execution checks passed before the integrated mission assertions.
- Actual trace shows S-IC separation at about 161.8 s, S-II ignition at 165.2 s, S-II planned cutoff/separation at about 559.6 s, then S-IVB ignition at 563.6 s. At the S-II cutoff boundary the vehicle was only about 31.9 km altitude, horizontal speed 5.36 km/s and vertical speed -1.41 km/s; S-II propellant was nearly exhausted. The plan then entered S-IVB insertion at about 24.8 km and continued descending. This is a real ascent trajectory/vehicle-control failure, not a missing plan step or stale assertion.
- Do NOT alter NASA event times, weaken altitude/speed acceptance, invent telemetry, or mark Apollo complete. The published SA-511 data dossier remains the reference source. The mission's current gravity-turn/orbital guidance does not reproduce the required ascent state at S-II cutoff.
- Starship/Super Heavy recovery issue #27 remains OPEN / NOT FIXED. Saturn V issue #29 remains OPEN / NOT VALIDATED. No manual tests/build/APK/device QA were run by this session; CI was automatic.
- Next coding task: inspect the actual Apollo end-to-end test and Saturn V runtime stage definitions/guidance parameters. Determine why the simulator produces a steep negative vertical velocity at S-II cutoff despite correct event timing. Use trace-backed physics diagnosis; correct control/vehicle model rather than changing historical milestones. Then resume paired Starship recovery development without modifying catch tolerances.
- CI #1126 was a full pipeline failure; later downstream steps were skipped, so there is no Android APK artifact from this run.
- No autonomous background work is guaranteed after app/session closure.

## LATEST HANDOVER — 2026-12-09, tower-relative braking diagnostics

- Repository: https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android; branch `development`; never merge or push to `main`.
- Starting HEAD: `9aa17a110de9372c2b9b472702dd12b2cc1524a9`.
- Added a tower-relative projected braking diagnostic to the Super Heavy terminal-state budget: predicted no-thrust downrange error is compared with the controller's existing horizontal stopping-distance estimate. Output is labelled as a projected margin only; it does not gate or claim catch feasibility.
- Boostback uses the current horizontal velocity correction and available acceleration for its stopping distance; entry/landing reuse the controller's horizontal braking-distance estimate. Existing attitude-slew burn-window estimate remains.
- Automatic CI #1126 is in progress on 9aa17a1; #1125 on ec10e80 failed because the Apollo mission remained in S-IC step after timed cutoffs. Source fix in 9aa17a1 advances the plan when all current-step engine cutoffs are processed. No result yet.
- No manual tests/build/APK/device QA. Issues #27/#29 OPEN.

## LATEST HANDOVER — 2026-12-09, Apollo timed cutoff step completion

- Repository: https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android; branch `development`; never merge or push to `main`.
- Starting HEAD: `ec10e801ea6d610b4b9397097139a41cfcd1c2e2`.
- Automatic CI #1124 on 404e942 showed the Apollo 16 mission remained in S-IC gravity-turn step after both S-IC engine groups had cut off; the old altitude/speed completion target could no longer be reached with zero thrust.
- Corrective implementation: when all scheduled engine-cutoff events on the current ascent step are processed, the simulator journals `PLAN_STEP_COMPLETE_ENGINE_CUTOFF_EVENTS`, disengages the active guidance mode and advances to the scheduled stage-separation step. This applies to S-IC gravity turn and S-II orbital ascent only when their declared event groups are complete.
- No tests run manually; this is a source correction. Full mission acceptance remains unproven. Await automatic CI.
- Latest recovery model includes attitude-slew time in the advisory terminal burn window; issue #27 remains OPEN / NOT FIXED. Apollo issue #29 remains OPEN.
- Do not weaken mission targets or catch tolerances to force green CI.

## LATEST HANDOVER — 2026-12-09, Super Heavy attitude-slew budget

- Repository: https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android; branch `development`; never merge or push to `main`.
- Latest source checkpoint: [404e942](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/404e942cf16af0ba831a8dd10fc0b74ee362382f), parent `9d3d6c613f3557f9b103c2565fe768310d836e4e`.
- User instruction: development-only; do not run manual tests, Godot import, APK export/install or device QA.
- Starship/Super Heavy: ideal rocket-equation budget uses actual detached mass/propellant, conservative lower sea-level/vacuum Isp, actual recovery cluster thrust/count and burn duration. Bounded no-thrust forecast uses existing atmosphere/drag, Earth gravity and local curvature. Terminal-velocity propellant lower bound reports downrange error and burn-window margin. Latest refinement subtracts controller-estimated attitude turn time for boostback horizontal attitude, entry flight-path alignment and landing braking vector.
- Model is advisory only: constant attitude-rate estimate, no attitude acceleration/transients, powered trajectory, grid-fin lift/wind, positional steering or validated landing reserve. No auto-abort, fuel increase, throttle gate or catch tolerance relaxation. Issue #27 OPEN / NOT FIXED.
- Saturn V Apollo 16: NASA-timed S-IC/S-II engine cutoffs and stage events implemented in lunar plan; coast exact-event timing retains 200 substeps and shortens final per-substep dt. Test fixture updated to expect exact event boundary. Issue #29 OPEN / mission not validated.
- CI history: #1113 modular content registry failure unresolved; #1114/#1117 coast substep assertion failure addressed; #1118 compile error addressed; #1120 old coast expectation failure addressed by test fixture [2b3fdb5](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/2b3fdb53a663cc4ce21a32815e401a2034f90e2e); #1124 / 48214574155 PENDING on 404e942. No tests manually run.
- Next: continue powered recovery/position budget and ocean-divert feasibility, and Saturn V S-II insertion/S-IVB orbit acceptance. Keep both programmes balanced; joint QA remains deferred.
- No autonomous background work can be guaranteed after app/session closure.

## LATEST HANDOVER — 2026-12-09, recovery attitude-slew budget

- Repository: https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android; branch `development`; never merge or push to `main`.
- Starting HEAD: `9d3d6c613f3557f9b103c2565fe768310d836e4e`.
- Recovery terminal-state lower-bound budget now subtracts attitude turn time from the ballistic descent window. Boostback uses turn time to the horizontal boostback attitude; entry uses turn time to flight-path alignment; landing uses turn time to the powered braking vector. The budget reports included turn time and the remaining burn window. No controller gating or catch guarantee.
- Existing model limitations remain: fixed drag coefficient/area during no-thrust forecast, no lift/grid-fin steering, wind, powered trajectory integration or positional correction. Diagnostic only.
- Added regression assertion for attitude-slew window subtraction; NOT RUN. No manual tests/build/APK/device QA.
- Apollo 16 timed mission schedule and coast exact-event handling remain. Latest source/test checkpoint was 2b3fdb5; automatic CI #1122 was in progress on that test commit at last check. Refresh after push.
- Issues #27/#29 OPEN. Continue paired vehicle development; do not claim tests pass.

## LATEST HANDOVER — 2026-12-09, AFK implementation and regression fixture checkpoint

- Repository: https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android; branch `development`; never merge or push to `main`.
- Latest source/test checkpoint: [2b3fdb5](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/2b3fdb53a663cc4ce21a32815e401a2034f90e2e), parent `2606060957093b53c2e59fad6125fdfa999fc5cc`.
- User instruction: implement work that can proceed without manual testing. No manual Godot tests, APK export/install or device QA have been run.
- Saturn V Apollo 16: separate planned cutoffs from failures; cutoffs at S-IC 137.85/161.78 s and S-II 461.77/559.54 s; timed S-IC/S-II separation, S-II/S-IVB ignition, S-IVB cutoff/restart/TLI cutoff and CSM/LM ejection; timed ignition suppresses stale manual throttle; accelerated coast retains 200 substeps and shortens final per-substep dt. Apollo events are attached only to the Apollo 16 lunar plan, not the Earth-orbit test plan.
- Starship/Super Heavy: advisory rocket-equation fuel estimate using actual dry mass/propellant, conservative sea-level/vacuum Isp, available 13-engine recovery thrust/count and ideal burn duration; bounded ballistic no-thrust forecast with drag/gravity/curvature; terminal velocity lower-bound propellant and burn-window margin. Attitude turn time and powered positional correction are excluded; no catch proof, abort/divert, fuel increase or tolerance relaxation.
- Automatic CI: #1113 failed modular content registry (undiganosed); #1114/#1117 coast assertion failure from earlier reduced substep count; #1118 compile error `manual_throttle` out of scope fixed in 837ff0b; #1120 failed because old test expected 20 s overshoot for a 5 s coast. Updated test fixture in 2b3fdb5 to expect exact 5 s event boundary. CI #1121 / 48214200701 was in progress on preceding docs commit; no result yet for 2b3fdb5. No tests run manually.
- Issues #27 OPEN / NOT FIXED; #29 OPEN / Apollo mission not validated; #28 CLOSED.
- Next: continue Starship attitude-slew/landing-reserve/divert feasibility and Saturn V S-II insertion/S-IVB orbital acceptance. Keep development balanced; joint QA remains deferred.
- No autonomous background execution can be guaranteed after the app/session closes.

## LATEST HANDOVER — 2026-12-09, coast test expectation aligned

- Repository: https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android; branch `development`; never merge or push to `main`.
- Starting HEAD: `2606060957093b53c2e59fad6125fdfa999fc5cc`.
- Automatic CI #1120 on code checkpoint 837ff0b reached integrated flight execution; only failure was the old high-speed coast assertion expecting a 5-second coast with 200x time scale to advance 20 seconds. The new scheduler intentionally stops at the configured 5.0-second event boundary while retaining 200 substeps and reducing per-substep dt, so the test expectation was stale.
- Updated `qa/test_flight_execution.gd` to assert exact coast-duration completion with no overshoot. This is a test-fixture update only; NOT RUN manually.
- The prior #1118 compile error is corrected in 837ff0b. CI #1113 modular content registry failure remains undiagnosed. Wait for automatic CI after the fixture update; do not claim pass.
- Apollo 16 event schedule and Super Heavy diagnostic boundaries remain as in the preceding handover. Issues #27/#29 OPEN.

## LATEST HANDOVER — 2026-12-09, AFK implementation checkpoint

- Repository: https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android; working branch: `development`; never merge or push to `main`.
- Current code HEAD: [837ff0b](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/837ff0bd186bc74eca9f7fa74af9ab6799a58494). Parent: `d25c0d7efc4f0da6c1456fa36ab2afe81976e7fd`.
- User instruction: while AFK, develop work that does not need manual testing. No manual Godot tests, APK export/install or device QA were run.
- Saturn V / Apollo 16 implemented:
  - Separate planned engine cutoffs from failures; persistent cutoff indices; stack event journalling and telemetry.
  - NASA event times: S-IC centre 137.85 s, outboards 161.78 s, separation 163.5 s; S-II ignition 165.2 s, centre cutoff 461.77 s, outboards 559.54 s, separation 560.5 s; S-IVB ignition 563.6 s; parking-orbit cutoff 716.21 s; TLI restart 9216.5 s; TLI cutoff 9558.42 s; CSM/LM ejection 14355.1 s.
  - These timed events are attached to `configure_saturn_v_apollo16_lunar_mission()` only. Earth-orbit test plan remains untimed.
  - Simulator waits for not-before event times; delayed ignition/restart suppresses manual throttle and disengages prior guidance. Accelerated coast keeps 200 stable substeps and shortens per-substep dt on final frame.
  - Regression assertions exist; NOT RUN.
- Starship / Super Heavy implemented diagnostics:
  - Rocket-equation current correction estimate from actual detached booster dry mass, remaining propellant and conservative lower sea-level/vacuum Isp.
  - Actual recovery-cluster thrust/count and ideal burn-duration estimate.
  - Bounded 2D ballistic no-thrust forecast using existing atmospheric density/drag, Earth gravity and local curvature; terminal velocity and downrange forecast.
  - Terminal-velocity propellant lower bound and burn-window margin. It excludes attitude-turn time, powered positional correction, grid-fin lift/wind/attitude-dependent drag and validated landing reserve. It explicitly does not prove catch feasibility; no auto-abort, fuel increase or catch-radius change.
  - Regression assertions exist; NOT RUN.
- Automatic CI evidence: #1113 FAILED at modular content registry tests (undiganosed); #1114/#1117 FAILED at integrated flight execution due 200-substep coast assertion (source corrected in [761eee2](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/761eee294c101e3dee7490cbefa3179fe360f9fe)); #1118 FAILED GDScript parse due `manual_throttle` out of scope (corrected in [837ff0b](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/837ff0bd186bc74eca9f7fa74af9ab6799a58494)); #1119 CANCELLED; #1120 / 48214018283 IN PROGRESS on 837ff0b at last check. Do not claim CI passes.
- Issues #27 OPEN / NOT FIXED; #29 OPEN / Apollo mission not validated; #28 CLOSED after CI #1097.
- Next work: continue Starship attitude-slew/landing-reserve/divert feasibility design and Saturn V S-II insertion/S-IVB orbit acceptance. Keep both vehicles in balanced development waves; do not run one into joint QA alone.
- Ten-minute check-ins apply only while session is active. Autonomous background work cannot be guaranteed after app/session closure.

## LATEST HANDOVER — 2026-12-09, timed ignition throttle-suppression correction

- Repository: https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android; branch `development`; never merge or push to `main`.
- Starting HEAD: `d25c0d7efc4f0da6c1456fa36ab2afe81976e7fd`.
- Automatic CI #1118 exposed a compile error in the timed-ignition interlock: `manual_throttle` is a step-function parameter, not a class field accessible inside `_apply_current_step()`.
- Corrective implementation: compute a per-frame `suppress_manual_throttle` in `step()` while the current timed ignition/restart step is waiting; remove the invalid assignment from `_apply_current_step()`. The wait still disengages autopilot, clears manual override and holds the stage unpowered.
- CI #1114/#1117 coast substep failure was separately addressed in commit [761eee2](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/761eee294c101e3dee7490cbefa3179fe360f9fe), preserving 200 substeps while shortening final per-substep dt. #1113 modular content registry failure remains undiagnosed.
- No manual tests/build/APK/device QA run. Await automatic CI; do not claim pass.
- Issues #27/#29 remain OPEN. Next: record CI evidence and continue the AFK development queue without running manual tests.

## LATEST HANDOVER — 2026-12-09, current recovery and Apollo checkpoint

- Repository: https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android; branch `development`; never merge or push to `main`.
- Starting HEAD: `761eee294c101e3dee7490cbefa3179fe360f9fe`.
- Super Heavy: advisory fuel model now includes actual mass/propellant, conservative lower sea-level/vacuum Isp, available 13-engine recovery thrust/count, estimated burn duration, and bounded ballistic no-thrust forecast. Terminal budget compares propellant and ideal burn time to the forecast descent window; it explicitly excludes attitude turn time and does not prove position/catch feasibility. No control gating/abort/fuel/tolerance change.
- Apollo 16: timed cutoff, separation, ignition, S-IVB cutoff/restart and spacecraft ejection events are attached to the Apollo lunar plan. Earth-orbit test plan remains untimed. Delayed ignition holds manual throttle at zero. Coast final frame preserves configured 200 substeps while shortening per-substep dt.
- Automatic CI #1114/#1117 failed in integrated flight execution on the older coast implementation; failure was the established 200-substep coast assertion. Corrected in [761eee2](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/761eee294c101e3dee7490cbefa3179fe360f9fe) by keeping 200 substeps and shortening dt. Do not rerun manually; await any automatic CI result.
- CI #1113 failed in modular content registry tests and remains undiagnosed. No manual tests/build/APK/device QA run.
- Issues #27 and #29 remain OPEN. Next: continue recovery feasibility and Apollo mission implementation; later run the paired vehicle QA batch.
- User asked for development that does not need testing; tests remain deferred. No autonomous background work can be guaranteed after app/session closure.

## LATEST HANDOVER — 2026-12-09, coast substep compatibility correction

- Repository: https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android; branch `development`; never merge or push to `main`.
- Starting HEAD: `fb5fc4b844c6934f25d2fe938bc0fc4f584bab7a`.
- Automatic CI #1114 failed in `Run integrated flight execution tests`; log identified one assertion: accelerated coast no longer used 200 stable substeps. The previous coast fix reduced the substep count for the final frame, breaking that established contract.
- Corrective implementation: retain the configured 200 substeps and reduce the per-substep `dt` for the final coast frame to consume only the remaining mission time. This preserves the stable integration count while preventing event-time overshoot.
- CI #1113 separately failed at modular content registry tests; not diagnosed in this development-only session. CI #1114 is not rerun manually. Tests/build/APK/device checks remain deferred by user request.
- Apollo 16 plan event times remain attached only to the lunar mission plan; S-IC/S-II cutoffs and separation/ignition events are scheduled separately.
- Next: record this correction, continue recovery diagnostics and Saturn V mission implementation. Do not claim tests pass until later paired QA.
- Issues #27 and #29 remain OPEN.

## LATEST HANDOVER — 2026-12-09, recovery burn-window feasibility

- Repository: https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android; branch `development`; never merge or push to `main`.
- Starting HEAD: `11857c68483ba9c8a1efafe0e67716de8bd8cdb8`.
- Recovery budget refinement: the ballistic terminal-state lower bound now compares ideal propellant requirement AND ideal burn duration against the remaining no-thrust descent window. It reports burn-time margin and a separate `trajectory_lower_bound_feasible`; status explicitly says `LOWER_BOUND_PASSES_NOT_CATCH_PROOF` when both pass. Attitude turn time is explicitly not included yet.
- Budget Isp now uses the lower of the detached booster’s sea-level/vacuum Isp references for a conservative constant-Isp estimate; available recovery thrust and engine count are included in burn duration.
- No controller gating, throttle change, abort decision, catch-radius change or fuel increase. Still advisory; no catch proof.
- Regression assertions added; NOT RUN. No build/APK/device validation.
- Apollo 16 timed plan events and coast final-step correction remain in the latest branch. Static plan placement was corrected; no tests run.
- Next: develop a validated attitude-slew + burn-start window model and explicit ocean-divert target feasibility, then continue Saturn V orbital/mission work. Issues #27/#29 remain OPEN.

## LATEST HANDOVER — 2026-12-09, Apollo 16 timed ignition interlock

- Repository: https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android; branch `development`; never merge or push to `main`.
- Starting HEAD: `c83421e0f6fb555dea657a543f0687c0ed0862f2`.
- Apollo 16 plan now has source-backed not-before times for S-IC/S-II separation, S-II/S-IVB ignition, S-IVB parking-orbit cutoff, TLI restart/cutoff and spacecraft ejection. Earth-orbit test plan is restored to untimed baseline.
- Timed ignition/restart waiting now disables the prior autopilot, clears manual throttle/override and holds the active stage unpowered, preventing a stale manual throttle command from igniting the next stage before its event time. Disabled steps are skipped before timed wait evaluation.
- Simulator coast acceleration shortens the final substep to reduce elapsed-time overshoot. Assertions added; NOT RUN.
- No manual tests/build/APK/device checks. Latest Actions state needs refreshing.
- Next: continue Apollo S-II insertion/S-IVB circularisation and Starship recovery development in balanced waves. Issues #27 and #29 remain OPEN.

## LATEST HANDOVER — 2026-12-09, Apollo 16 timed mission events

- Repository: https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android; branch `development`; never merge or push to `main`.
- Starting HEAD: `7512df751c1603be33063d610ae72686cc127a98`.
- Timed mission-step scheduling is implemented through `not_before_mission_elapsed_s`; event actions wait until due, delayed ignition/restart disables prior guidance to prevent accidental automatic ignition, and coast substeps are shortened to avoid large event-time overshoot.
- Static review found three duplicate-anchor time fields (S-IC separation 163.5 s, S-II ignition 165.2 s, S-II separation 560.5 s) had been applied to the Earth-orbit test plan instead of Apollo 16. Corrected them into the Apollo 16 plan only. Earth-orbit test plan is restored to its untimed baseline. Disabled plan steps are now skipped before timed waiting is evaluated.
- Apollo 16 test assertions already target the mission plan's steps 3, 4 and 6; tests remain NOT RUN.
- No manual tests, Godot import, APK export or device QA run. Automatic CI may run on push; record exact results separately.
- Next: continue source-backed Saturn V ascent/orbit implementation and Starship recovery budget/abort development in balanced waves. Issues #29 and #27 remain OPEN.
- Prior commits: cutoff placement [c43aa80](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/c43aa808096b9721e3e10cd07e482bfc72be9839); timed-sequence checkpoint [7512df7](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/7512df751c1603be33063d610ae72686cc127a98).

## LATEST HANDOVER — 2026-12-09, Apollo 16 mission event sequencing

- Repository: https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android; branch `development`; never merge or push to `main`.
- Starting HEAD: `2ecda4854b8c06ebcc536a1b46444c56fd8c8624`.
- Added `not_before_mission_elapsed_s` support to flight-plan steps and simulator scheduling. Apollo 16 S-IC/S-II separations, S-II/S-IVB ignition, S-IVB parking-orbit cutoff, TLI restart/cutoff and CSM/LM ejection now carry NASA timeline times. Ignition/restart waits explicitly disengage prior guidance and hold engines off, preventing accidental auto-ignition while waiting.
- Coast acceleration now reduces its final simulation substep to avoid the previous up-to-20-second overshoot of published coast durations.
- Added plan-data assertions for the event times. Tests NOT RUN.
- Static correction from c43aa80 remains: Apollo cutoff events are attached to the Apollo 16 lunar plan, not the Earth-orbit test plan.
- Next: continue S-II insertion/S-IVB circularisation trajectory work and balanced Starship recovery development. No test/build/APK/device validation in this AFK session.
- CI #1112 was in progress on the earlier correction commit; refresh after push. No result claimed.
- Issue #29 OPEN; #27 OPEN / NOT FIXED.

## LATEST HANDOVER — 2026-12-09, Apollo 16 event placement corrected

- Repository: https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android; branch `development`; never merge or push to `main`.
- Source correction: [c43aa80](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/c43aa808096b9721e3e10cd07e482bfc72be9839), parent `3ca0c76ce3e684e48309a4f78459db46e07bafbe`.
- Static review found the previous cutoff schedule had been attached to the separate Saturn V Earth-orbit test plan due to a duplicate string anchor. Corrected: Earth-orbit test plan no longer contains Apollo-specific engine events; Apollo 16 lunar mission now contains S-IC centre/outboard cutoffs at 137.85/161.78 s and S-II centre/outboard cutoffs at 461.77/559.54 s. Existing regression assertions target these Apollo plan steps.
- No tests/build/APK/device checks run. Source correction remains NOT AUTOMATED TESTED.
- Latest automatic CI #1112 / 48212488279 was IN PROGRESS on c43aa80; no result claimed.
- Next Saturn task: make separation/ignition sequencing align with the remaining NASA event points without weakening orbital/velocity acceptance. Next Starship task: extend recovery budget/forecast and explicit divert feasibility. Keep both vehicle programmes active in parallel.
- Prior Starship recovery diagnostics: [7c4ab9b](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/7c4ab9b977cec9a566ddafe5d05d7422b8562a47). Issue #27 OPEN / NOT FIXED; #29 OPEN / not mission-validated.
- User requested development that does not need testing; no manual tests are to be run. No autonomous background work can be guaranteed after app/session closure.

## LATEST HANDOVER — 2026-12-09, Apollo 16 plan-target correction

- Repository: https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android; branch `development`; never merge or push to `main`.
- Starting HEAD: `3ca0c76ce3e684e48309a4f78459db46e07bafbe`.
- Static review found a configuration-placement defect in the prior engine-cutoff commit: the first duplicate Saturn ascent-step anchor belonged to the separate Earth-orbit test plan, so the Apollo 16 event schedules had been attached there instead of the Apollo 16 lunar mission. This correction removes Apollo-specific events from the Earth-orbit test plan and places them in `configure_saturn_v_apollo16_lunar_mission()`, matching existing regression assertions.
- Source correction only. No tests, build, APK export or device QA run. The prior implementation remains NOT AUTOMATED TESTED.
- Next: review S-IC/S-II event scheduling in the correct Apollo plan, then continue orbital insertion and Starship recovery implementation. Validation stays deferred to the later paired vehicle QA batch.
- Prior work: Apollo engine cutoffs [df8a71f](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/df8a71ff61139467ae5935f5f33a25e0d235a8dd); Starship recovery diagnostics [7c4ab9b](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/7c4ab9b977cec9a566ddafe5d05d7422b8562a47).
- Latest automatic CI #1110 was in progress on earlier source commit 7c4ab9b; refresh Actions after this correction. No result claimed.
- Tests remain NOT RUN by user request.

## LATEST HANDOVER — 2026-12-09, ballistic terminal-state recovery budget

- Repository: https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android; branch `development`; never merge or push to `main`.
- Code checkpoint: [7c4ab9b](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/7c4ab9b977cec9a566ddafe5d05d7422b8562a47), parent `100b69d2a2ef5df62603d692f18d8d2bdf0c06c4`. Refresh branch ref for current docs checkpoint.
- User instruction: development-only work; no manual tests, APK export, installation or device QA.
- Starship/Super Heavy implementation: `RecoveryFuelBudget.forecast_ballistic_descent()` integrates a bounded 2D no-thrust forecast using existing atmosphere, drag, Earth gravity and local curvature. Guidance exposes predicted position/velocity at catch altitude and drag/gravity delta-v. `evaluate_ballistic_terminal_budget()` estimates ideal propellant for terminal velocity correction using actual mass, propellant, Isp and available engine cluster. Reports downrange error, but `position_controlled=false`.
- Model boundary: diagnostic only; excludes lift/grid-fin steering, wind, attitude-dependent drag, powered trajectory optimisation, positional control and a validated landing reserve. No throttle gate, automatic abort, fuel changes or catch tolerance changes.
- Regression assertions added to `qa/test_booster_recovery_guidance.gd`; NOT RUN. No verified result is claimed.
- Saturn V: NASA-timed S-IC/S-II centre/outboard cutoffs implemented in [df8a71f](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/df8a71ff61139467ae5935f5f33a25e0d235a8dd); tests NOT RUN.
- Issues #27 OPEN / NOT FIXED; #29 OPEN / Apollo mission not validated; #28 CLOSED after CI #1097.
- CI #1110 / 48212101426 observed IN PROGRESS on code commit 7c4ab9b. Runs #1107–#1109 cancelled after later pushes. Refresh Actions before next task; no test result claimed.
- Next: continue a trajectory-wide recovery reserve estimate with explicit limitations, then implement catch wave-off/ocean-divert feasibility only when supported by validated trajectory estimates. Keep Saturn V mission work progressing in parallel.
- No background execution can be guaranteed after app/session closure.

## LATEST HANDOVER — 2026-12-09, ballistic terminal-state recovery budget

- Repository: https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android; branch `development`; never merge or push to `main`.
- Starting HEAD: `100b69d2a2ef5df62603d692f18d8d2bdf0c06c4`.
- User instruction: develop without running tests/build/device validation.
- Added a bounded 2D ballistic no-thrust forecast (16–64 integration segments, horizon capped at 180 s) using the existing atmosphere, drag, Earth gravity and local-curvature model. The forecast reports terminal position/velocity, drag/gravity delta-v and whether catch altitude is reached.
- Added an advisory lower-bound fuel estimate for correcting the forecast terminal velocity, using actual dry mass, propellant, Isp and available engine-cluster thrust/count. It separately reports predicted downrange error and whether the no-thrust forecast would fall within the catch radius. It explicitly sets `position_controlled=false`; this is not a powered trajectory or catch-feasibility proof.
- Simulator telemetry now contains `booster_ballistic_forecast` and `booster_trajectory_fuel_budget`. No control gate, throttle change, fuel change, catch tolerance change or abort behaviour added.
- Regression assertions were added in `qa/test_booster_recovery_guidance.gd`; NOT RUN. Previous tests remain NOT RUN.
- Issues #27 and #29 remain OPEN. Next work: use trajectory diagnostics to design a staged burn / landing reserve estimate and a distinct ocean-divert feasibility branch; no auto-abort until validated. Keep Saturn V mission implementation progressing in parallel.
- Prior commits: [df8a71f](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/df8a71ff61139467ae5935f5f33a25e0d235a8dd), [46cef23](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/46cef236b4bed40d743274c7aaca537ad5f72d3a), [8d3e921](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/8d3e9215dcfa72bc2b8ce42ff897dc13675bfc4d), [100b69d](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/100b69d2a2ef5df62603d692f18d8d2bdf0c06c4).
- Latest CI #1107 was in progress on e74c3e0; refresh after push. No test result is claimed.
- Background work cannot continue after app/session closure unless the session remains active.

## LATEST HANDOVER — 2026-12-09, Super Heavy ballistic-descent forecast

- Repository: https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android; branch `development`; never merge or push to `main`.
- Starting HEAD: `8d3e9215dcfa72bc2b8ce42ff897dc13675bfc4d`.
- User instruction: development-only work; do not run tests, APK export, installation or device QA.
- Implemented in this slice: `RecoveryFuelBudget.forecast_ballistic_descent()` integrates a short-horizon, fixed-step 2D ballistic forecast using the existing atmosphere density, drag model, Earth gravity and local-curvature terms. It uses the detached booster’s actual drag coefficient, reference area and mass. Guidance exposes predicted catch-altitude position/velocity, drag/gravity delta-v contributions and whether the forecast reaches catch altitude. Simulator includes it in booster telemetry.
- Model boundary: BALLISTIC_2D_NO_THRUST. It excludes powered thrust, lift/grid-fin steering, changing attitude-dependent aerodynamics, wind and full trajectory optimisation. It is a diagnostic forecast, not a safe-divert or catch-feasibility decision.
- Existing fuel-budget diagnostic includes actual dry mass, propellant, Isp, 13-engine recovery cluster thrust/count and ideal burn-duration estimate. It remains current-correction-only; no automatic abort or throttle gate.
- Regression assertions added to `qa/test_booster_recovery_guidance.gd`; NOT RUN. Prior Saturn V engine-group implementation remains untested.
- Issues: #27 OPEN / NOT FIXED; #29 OPEN / not mission-validated. Next: use the ballistic forecast and actual engine/burn budget to produce a trajectory-wide advisory feasibility estimate with landing reserve, then implement explicit catch wave-off/divert only after the model is validated.
- Prior commits: Apollo engine sequencing [df8a71f](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/df8a71ff61139467ae5935f5f33a25e0d235a8dd); fuel-budget diagnostic [46cef23](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/46cef236b4bed40d743274c7aaca537ad5f72d3a); burn-time refinement [8d3e921](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/8d3e9215dcfa72bc2b8ce42ff897dc13675bfc4d).
- Latest known Actions #1107 was IN PROGRESS on earlier docs checkpoint e74c3e0; refresh branch and workflow status after this push. No test result is claimed.
- No background execution can be guaranteed after app/session closure.

## LATEST HANDOVER — 2026-12-09, Super Heavy fuel-budget burn-time refinement

- Repository: https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android; branch `development`; never merge or push to `main`.
- Starting HEAD: `e74c3e0840c158d4aae8ae294e01470070ab910a`.
- User instruction: development-only work; no manual tests, APK export, installation or device QA.
- Current recovery diagnostic is advisory/current-correction-only. This refinement adds available engine-cluster thrust/count and an ideal estimated burn duration for the propellant needed to deliver the requested delta-v. It still does not claim whole-trajectory feasibility or alter recovery control.
- Code files: `simulation/recovery_fuel_budget.gd`, `simulation/booster_recovery_guidance.gd`, `simulation/flight_simulator.gd`; regression assertion in `qa/test_booster_recovery_guidance.gd`. Tests NOT RUN.
- Previous source checkpoints: Apollo engine sequencing [df8a71f](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/df8a71ff61139467ae5935f5f33a25e0d235a8dd); recovery budget [46cef23](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/46cef236b4bed40d743274c7aaca537ad5f72d3a).
- Issue #27 remains OPEN / NOT FIXED; issue thread records the diagnostic scope. Issue #29 remains OPEN / mission not validated.
- Latest CI before this refinement: #1107 / 48211534741 IN PROGRESS on docs checkpoint `e74c3e0`; no result yet. Refresh Actions after push.
- Next: design trajectory-wide advisory budget with atmosphere/drag and landing reserve, then an explicit abort/divert path only once the budget can distinguish catch feasibility from ocean-divert feasibility. Keep Saturn V implementation progressing in parallel.
- No background execution can be guaranteed after the app/session closes.

## LATEST HANDOVER — 2026-12-09, Super Heavy recovery fuel-budget diagnostics

- Repository: https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android; branch: `development`; never merge or push to `main`.
- Code checkpoint: [46cef23](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/46cef236b4bed40d743274c7aaca537ad5f72d3a), parent `18014fa4fa5364a34cb62f6dd0a388b2c234ed25`. Refresh the branch ref to capture the latest docs checkpoint.
- User instruction: develop implementation that can proceed without runtime/device testing. No manual Godot tests, APK export, installation or device QA were run.
- Starship/Super Heavy slice: added `simulation/recovery_fuel_budget.gd`, integrated into `simulation/booster_recovery_guidance.gd`, and exposed through `simulation/flight_simulator.gd` telemetry. It calculates ideal rocket-equation available delta-v and estimated propellant for the current requested correction using actual detached booster mass, propellant and Isp. This is advisory/current-correction-only, not a full mission reserve model and does not gate/alter recovery behaviour.
- Saturn V slice remains in [df8a71f](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/df8a71ff61139467ae5935f5f33a25e0d235a8dd): timed S-IC/S-II centre and outboard engine cutoffs; separate from stage separation.
- Regression assertions were added for both slices; NOT RUN. No automated-tested or device-tested status is claimed.
- CI: #1106 / 48211386780 was observed IN PROGRESS on code commit 46cef23. #1104 and #1105 were cancelled after superseding pushes. Refresh Actions before further work; no result for #1106 is claimed here.
- Issues: #27 OPEN / NOT FIXED; the implementation comment records the diagnostic boundary. #29 OPEN; Apollo mission still not executed through payload separation. #28 CLOSED after CI #1097.
- Next exact implementation task: extend the advisory Super Heavy budget to a trajectory-wide return-feasibility estimate using explicit atmospheric drag, attitude slew, available engine cluster, burn duration and landing reserve. Keep it advisory until validated; then implement evidence-based catch wave-off/ocean-divert. Continue Saturn V mission implementation in parallel. Do not add fuel or relax catch tolerances to force success.
- Active-session cadence: check in at least every 10 minutes while the session remains open; autonomous background wake-ups after app closure cannot be guaranteed.

## LATEST HANDOVER — 2026-12-09, Super Heavy recovery fuel-budget diagnostics

- Repository: https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android; branch `development`; never merge or push to `main`.
- Starting HEAD for this implementation slice: `18014fa4fa5364a34cb62f6dd0a388b2c234ed25`.
- User instruction: implement work that can be developed without runtime/device testing. Do not run Godot tests, APK export, installation or device QA.
- Prior implementation commit: [Apollo 16 engine-group cutoff sequencing](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/df8a71ff61139467ae5935f5f33a25e0d235a8dd); project records were updated in `18014fa`.
- Saturn V slice status: IMPLEMENTED — NOT AUTOMATED TESTED. Timed S-IC/S-II centre and outboard cutoffs are in the Apollo plan; stage separation remains distinct.
- Starship/Super Heavy active issue #27 remains OPEN. Current integrated failure evidence: booster ended at ~39.8 km downrange with 0 kg propellant and no catch. Do not invent fuel, change catch tolerances or assume the root cause without telemetry.
- This slice adds an ideal rocket-equation fuel-budget diagnostic to booster recovery guidance. It estimates available delta-v from actual dry mass, remaining propellant and specific impulse, then estimates propellant for the current commanded velocity correction. It is diagnostic only: scope is explicitly `CURRENT_GUIDANCE_CORRECTION_ONLY`; it excludes trajectory-wide gravity losses, aerodynamic assistance and engine transients. It does not gate, throttle or abort the recovery controller.
- Files in this slice: `simulation/recovery_fuel_budget.gd` (new pure calculation); `simulation/booster_recovery_guidance.gd` (budget included in boostback/landing guidance results); `simulation/flight_simulator.gd` (passes actual detached booster mass/propellant/Isp and records budget in telemetry); `qa/test_booster_recovery_guidance.gd` (regression assertions added, NOT RUN).
- Tests/build/APK/device checks: NOT RUN by user request. Do not call this controller fixed or validated.
- Next: extend the budget from current-command diagnostics into a trajectory-wide recovery feasibility estimate using explicit atmospheric drag, attitude slew, engine availability and a separately identified landing reserve; keep it advisory until validated. Then implement evidence-based abort/divert decisions. Continue Saturn V mission work in parallel and keep both vehicle programmes in coordinated waves.
- Latest observed Actions before this slice: #1104 cancelled on code commit `df8a71f` when the documentation checkpoint superseded it; #1105 was in progress on docs commit `18014fa`. Refresh Actions before any further work.
- Ten-minute check-ins apply only while the session is actively running; background wake-ups after closure cannot be guaranteed.

## LATEST HANDOVER — 2026-12-09, Apollo 16 engine-group sequencing implementation

- Repository: https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android; branch: `development`. Never merge or push to `main`.
- Code checkpoint: [df8a71f](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/df8a71ff61139467ae5935f5f33a25e0d235a8dd), parent `426d3be7da7c99e06de48cb7a989eea977c16f76`. The current branch ref must be refreshed before further work to capture any documentation-only checkpoint after this code commit.
- User instruction: develop implementation that does not need runtime/device testing while AFK. Do not run Godot tests, APK export, installation or device QA in this session.
- Latest CI before the code commit: #1103 / 48209766740 on parent HEAD; FAILED at “Run modular content registry tests”. This is prior-commit evidence, not validation of the new implementation. #27 OPEN (integrated Super Heavy catch unproven); #28 CLOSED (CI #1097 verified SA-511 thrust reconciliation); #29 OPEN (Apollo mission not validated).
- Implemented:
  - `simulation/vehicle_stage.gd`: planned cutoff indices are separate from failed engines, affect active engine count and persist.
  - `simulation/vehicle_stack.gd`: validates/applies engine-group cutoff and journals `ENGINE_GROUP_CUTOFF`.
  - `simulation/flight_plan.gd`: validates timed cutoff event IDs, stage IDs, mission times and engine indices; Apollo 16 plan contains S-IC/S-II centre and outboard schedules.
  - `simulation/flight_simulator.gd`: processes due events against the active stage, persists processed IDs and exposes cutoff indices/count in telemetry.
  - `qa/test_vehicle_staging.gd`: added assertions for cutoff semantics, invalid/duplicate indices, persistence and NASA schedule values. NOT RUN.
  - Backlog, development log, QA register, vehicle matrix and issue register are being updated in the documentation checkpoint.
- NASA event points in `data/vehicles/saturn_v/references/apollo16_sa511_reference.json`: S-IC centre cutoff 137.85 s; S-IC outboard cutoff 161.78 s; S-IC/S-II separation 163.5 s; S-II centre cutoff 461.77 s; S-II outboard cutoff 559.54 s; S-II/S-IVB separation 560.5 s. Discrete event points, not continuous telemetry reconstruction.
- Tests/build/APK/device validation: NOT RUN by user request. Do not claim code works until focused staging and full mission tests run.
- Known issue: prior CI #1103 failed in modular content registry tests. Inspect the complete workflow job log before diagnosing or changing it; do not assume it is related to cutoff implementation.
- Next exact implementation task: return to OPEN #27 and develop physically constrained Super Heavy recovery energy/fuel budget and tower-relative terminal return logic using existing telemetry, without invented fuel or relaxed catch tolerances. Then update all records. Keep Starship and Saturn V moving in balanced waves; neither enters joint QA alone.
- Repository map: `simulation/` owns physics/guidance/staging; `qa/` owns Godot tests; `data/vehicles/saturn_v/` contains SA-511 research; `data/content_packs/saturn/` supplies runtime stages; `docs/DEVELOPMENT_BACKLOG.md` is the queue; `docs/AI_HANDOVER.md` is the live job sheet; `.github/workflows/android-ci.yml` runs CI.
- Ten-minute check-ins apply during an actively running session; autonomous background wake-ups after app/session closure cannot be guaranteed.

## LATEST HANDOVER — 2026-12-09, Apollo 16 engine-group sequencing implementation

- Repository: https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android; working branch: `development`. Never merge or push to `main`.
- Starting HEAD: `426d3be7da7c99e06de48cb7a989eea977c16f76`. Refresh the branch ref after this checkpoint to obtain its commit SHA.
- User instruction: implement development work that does not need runtime/device testing while AFK. Do not run Godot tests, APK export, installation or device QA in this session.
- Latest CI before this change: #1103 / 48209766740 on parent HEAD; FAILED at “Run modular content registry tests”. This is prior-commit evidence, not validation of this implementation. #27 OPEN (integrated Super Heavy catch unproven); #28 CLOSED (CI #1097 verified SA-511 thrust reconciliation); #29 OPEN (Apollo mission not validated).
- Implemented in this code checkpoint:
  - `simulation/vehicle_stage.gd`: planned cutoff engine indices are separate from failed engines, affect active engine count and persist in stage snapshots.
  - `simulation/vehicle_stack.gd`: validates/applies engine-group cutoff and appends `ENGINE_GROUP_CUTOFF` event.
  - `simulation/flight_plan.gd`: validates timed cutoff event IDs, stage IDs, mission times and engine-index arrays; Apollo 16 plan now contains S-IC and S-II centre/outboard schedules.
  - `simulation/flight_simulator.gd`: processes due plan events against the active stage, persists processed event IDs and exposes cutoff indices/count in telemetry.
  - `qa/test_vehicle_staging.gd`: regression assertions for cutoff semantics, invalid/duplicate indices, persistence and NASA schedule values. NOT RUN.
- NASA Apollo 16 event points from `data/vehicles/saturn_v/references/apollo16_sa511_reference.json`: S-IC centre cutoff 137.85 s; S-IC outboard cutoff 161.78 s; S-IC/S-II separation 163.5 s; S-II centre cutoff 461.77 s; S-II outboard cutoff 559.54 s; S-II/S-IVB separation 560.5 s. These are discrete published event points, not continuous telemetry reconstruction.
- Tests/build/APK/device validation: NOT RUN by user request. Do not claim the new code works until focused staging and full mission tests run.
- Known issue: prior CI #1103 failed in modular content registry tests. Inspect the complete workflow job log before diagnosing or changing it; do not assume it is related to cutoff implementation.
- Exact next implementation task: return to OPEN #27; develop physically constrained Super Heavy recovery energy/fuel budget and tower-relative terminal return logic using existing telemetry, without invented fuel or relaxed catch tolerances. Then update all records. Keep Starship and Saturn V moving in balanced waves; neither enters joint QA alone.
- Repository map: `simulation/` owns physics/guidance/staging; `qa/` owns Godot tests; `data/vehicles/saturn_v/` contains SA-511 research; `data/content_packs/saturn/` supplies runtime stage data; `docs/DEVELOPMENT_BACKLOG.md` is the queue; `docs/AI_HANDOVER.md` is the live job sheet; `.github/workflows/android-ci.yml` runs CI.
- Ten-minute check-ins apply during an actively running session; autonomous background wake-ups after app/session closure cannot be guaranteed.

## LATEST HANDOVER — 2026-12-09, development backlog established

- Current branch HEAD before this backlog documentation commit: [281f396](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/281f3964ea85d73efb6e9020f260df8fafb8cc71), branch `development`.
- Latest CI [#1102 / 48208335689](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48208335689) failed the modular content registry / Apollo mission assertions. The handover gate, JSON validation, project import and Flight Execution passed. Apollo report: t=157.2 s; active S-IC; propellant 0 kg; altitude 80,379.7 m; velocity 1,812.8 m/s horizontal and 1,252.7 m/s vertical; plan step 2; no S-IC separation. This is the current blocking mission failure. No Starship E2E result is available from this run.
- #28 CLOSED (S-IC thrust/Isp source reconciliation and runtime interpolation verified in CI #1097). #29 OPEN (Apollo 16 mission cannot yet reach stage separation/orbit/TLI). #27 OPEN (focused booster guidance passed earlier, integrated catch remains unproven).
- Added [docs/DEVELOPMENT_BACKLOG.md](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/blob/development/docs/DEVELOPMENT_BACKLOG.md), a sequenced implementation queue that separates development work from later validation batches. It does not waive tests or permit claims of verified behaviour. GitHub Actions may still run automatically on pushes; continue independent coding while runs are pending/blocked and record results.
- Immediate next coding task: inspect S-IC engine group/cutoff and Apollo plan-step execution; implement source-backed centre-engine cutoff event and stage transition without increasing propellant or forcing separation. Then continue balanced Starship recovery work once the Saturn mission can reach the integrated suite.
- No code, gameplay data or tests were changed in this backlog-only checkpoint. No tests were run by this documentation task. The only observed CI result is #1102 above.

## LATEST HANDOVER — 2026-12-09, CI #1101 staging assertions correction

- Parent HEAD: [1b97849](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/1b978495b01d46d5f8380d4188b7b1b964d53916), branch `development`.
- CI [#1101 / 48208043881](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48208043881): handover gate, JSON validation, project import and Flight Execution PASSED. Vehicle Staging then failed three stale Apollo plan assertions: expected 16 steps, 9,217 s coast and 10,850 m/s TLI. Current profile is 17 steps, 8,500.29 s parking coast and 10,840 m/s TLI. Updating those assertions and adding the post-TLI coast assertion. Later tests (content registry, Apollo full mission, Starship E2E, APK export) did not run in #1101.
- #28 CLOSED after CI #1097 S-IC thrust/Isp and atmosphere-interpolation checks passed.
- #29 OPEN. NASA-aligned Apollo 16 profile: S-IC separation conditions; S-II partial insertion 6,980 m/s at174,161m; parking orbit172,914m; parking coast8,500.29s; TLI10,840m/s; post-TLI coast4,796.68s to CSM/LM ejection14,355.1s. Reference dossier contains NASA timeline/propellant-use event points. Centre-engine cutoff schedule remains outstanding.
- #27 OPEN. Focused booster recovery passed #1097; integrated Starship end-to-end still not reached. Recovery diagnostics and ground-contact gating are in place.
- Next: run CI on staging assertion correction. If staging passes, inspect content registry and Apollo full-mission report, then Starship E2E. Do not weaken assertions.

## LATEST HANDOVER — 2026-12-09, CI #1100 stale assertion correction

- Parent HEAD: [803d4f7](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/803d4f76ccdef07fba195b1ce42ce657a0d9ef6d), branch `development`.
- CI [#1100 / 48207580904](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48207580904): handover gate PASSED; JSON QA configuration and project import PASSED. Flight execution test then failed only because an old assertion expected the former 10,850 m/s TLI target. The current NASA-aligned target is 10,840 m/s. The assertion is being updated to check both 10,840 m/s and prograde-transfer mode, with coast-duration assertions added. No content-registry, Apollo full mission or Starship end-to-end test ran in #1100.
- #28 remains CLOSED after CI #1097 verified the SA-511 S-IC thrust/Isp runtime and atmosphere interpolation.
- #29 remains OPEN. The Apollo 16 profile now uses the published S-IC/S-II separation altitude/speed/time constraints, S-II partial insertion at 6,980 m/s / 174,161 m, parking orbit at 172,914 m, 8,500.29 s parking coast, 10,840 m/s TLI, and 4,796.68 s post-TLI coast to CSM/LM ejection at 14,355.1 s. NASA timeline and propellant-use sources are in the reference dossier.
- #27 remains OPEN. Focused booster guidance passed CI #1097, but the integrated Starship mission has not yet run. Ground-contact failure recording is gated on active recovery; E2E trace includes throttle and dynamic braking/attitude diagnostics.
- Next: run CI on the assertion correction. If flight-execution passes, inspect the Apollo 16 mission report and then the Starship end-to-end result. Do not relax mission conditions without trajectory/mass evidence.

## LATEST HANDOVER — 2026-12-09, Apollo 16 timeline and trajectory correction

- Parent HEAD: [08a672f](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/08a672fabbaacffc36950af99c9030a8d67a0ddc), branch `development`.
- The CI run on 08a672f is superseded by this more accurate NASA-timeline update; do not treat it as acceptance evidence. The previous #1098 run failed the startup smoke test because an out-of-scope booster throttle sample was referenced. That duplicate was removed in 08a672f.
- #28 remains CLOSED: CI #1097 verified the SA-511 S-IC stage thrust/Isp runtime assertions and atmosphere interpolation.
- #29 remains OPEN. The earlier 6,500 m/s S-II partial-insertion correction addressed altitude-only staging, but the NASA Apollo 16 timeline/propellant tables revealed that the prior mission profile also misread 9,217 s as coast duration. It is TLI ignition mission elapsed time. NASA records parking-orbit insertion at 716.21 s and S-IVB second ignition at 9,216.50 s: the actual parking-orbit coast is 8,500.29 s.
- Apollo 16 reference points now digitised as discrete events (not continuous telemetry): S-IC/S-II separation command 163.5 s at 69,094 m / 2,375 m/s Earth-fixed; S-II/S-IVB separation 560.5 s at 174,161 m / 6,571 m/s Earth-fixed; parking-orbit insertion 716.21 s at 172,914 m; TLI ignition 9,216.50 s; TLI cutoff 9,558.42 s; TLI event 9,568.42 s; CSM/LM ejection from S-IVB 14,355.1 s.
- Simulator horizontal velocity is inertial. The published Earth-fixed velocities are converted using approximately 409 m/s Earth rotation at Kennedy Space Center latitude: S-IC separation target 2,784 m/s; S-II separation target 6,980 m/s. TLI target is 10,840 m/s.
- Apollo 16 plan now requires S-IC gravity-turn altitude, horizontal-speed and minimum-duration conditions; S-II partial insertion targets 6,980 m/s at 174,161 m; S-IVB circularises at 172,914 m; parking coast is 8,500.29 s; TLI targets 10,840 m/s; post-TLI coast 4,796.68 s reaches the published CSM/LM ejection event.
- S-IC/S-II planned centre-engine cutoffs are published at 137.85 s and 461.77 s respectively but are not yet modelled as independent engine cutoffs. Add this as the next vehicle-fidelity task after the mission trajectory passes; do not claim it is implemented.
- #27 remains OPEN. Focused booster guidance passed CI #1097, but integrated Starship end-to-end has not yet passed. New trace telemetry records throttle and dynamic braking/attitude values; ground-contact failure recording is gated on active recovery.
- Next: run CI on the latest commit. Inspect Apollo 16 event/step trace first. If S-IC/S-II targets fail, use stage propellant and velocity telemetry to diagnose; do not relax target tolerances. Once Saturn mission passes, run the Starship integrated catch test.

## LATEST HANDOVER — 2026-12-09, CI #1098 telemetry compile correction

- Parent HEAD: [abd5f2c](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/abd5f2c4d4f8ab6f8966b0e9f5cd1558245ea4e2), branch `development`.
- CI [#1098 / 48206207106](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48206207106) failed at startup smoke test because the newly added sample export referenced local `booster_throttle` outside its substep scope. The same throttle is already written into the sample inside the valid scope. Removed the invalid duplicate; dynamic braking telemetry fields remain.
- CI #1098 did not run any project QA, Saturn mission or Starship end-to-end tests. No validation result from that run.
- #28 is CLOSED; CI #1097 verified S-IC runtime thrust/Isp and atmosphere interpolation.
- #29 remains OPEN. CI #1097 identified premature S-II staging at 185 km with only 1.68 km/s horizontal velocity. Commit abd5f2c adds partial orbital insertion target 6.5 km/s with altitude/vertical control, S-IVB circularisation and TLI prograde mode; full mission retest awaits a successful startup compile.
- #27 remains OPEN. Focused booster guidance passed CI #1097; integrated Starship mission has not yet run. The new trace includes commanded throttle and dynamic braking/attitude fields. Ground-contact reporting is now gated on active recovery.
- Next: run CI on the current compile correction. If startup passes, inspect the Apollo 16 mission report first; then let Starship end-to-end execute.

## LATEST HANDOVER — 2026-12-09, Apollo 16 first-flight diagnosis

- Parent HEAD: [0851ffb](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/0851ffb94733cc0dba8bc9b855e9a9a874fac116), branch `development`.
- CI [#1097 / 48205461634](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48205461634) passed the handover gate and all focused tests through entry guidance. The expanded Saturn content-registry test executed and verified the S-IC thrust/Isp runtime values and atmosphere interpolation, but failed the full Apollo 16 mission assertions. Starship end-to-end did not run after the content-registry failure.
- #28 is RESOLVED: the Apollo 16 SA-511 S-IC runtime now matches the Press Kit stage thrust range (34,356,850 N lift-off; 40,576,160 N centre-engine cutoff endpoint) and 265.4/304.1 s sea-level/vacuum Isp. The generic five-engine F-1 vacuum rating 38.881905 MN remains engine-level reference. Runtime field and atmosphere-interpolation assertions passed in CI #1097.
- #29 remains OPEN. CI #1097 report: at t=279.6 s, the S-II had been separated when altitude reached 185,022 m, despite horizontal speed only 1,676.5 m/s and vertical speed 799.4 m/s. The S-IVB then failed to establish orbit; at t=759 s the vehicle was at ground level, still on plan step 8, with no orbital insertion completion, coast, restart, TLI or payload separation. Root cause: S-II plan step was altitude-only `AUTOPILOT_TARGET_ALTITUDE`, so it staged before reaching orbital velocity. The new plan uses a 6,500 m/s partial orbital-insertion target with radial/vertical control; S-IVB then completes circularisation, and TLI remains a prograde transfer.
- CI #1097 also exposed the new ground-contact detector labelling the expendable S-IC as `SUPER_HEAVY_GROUND_CONTACT_BEFORE_CATCH`. The detector is now gated on active booster recovery; Saturn expendable stages are no longer classified as Super Heavy recovery failures.
- #27 remains OPEN / NOT FIXED. Focused booster recovery guidance tests passed in #1097, but the integrated Starship end-to-end test did not run. The E2E trace now records commanded throttle, dynamic braking altitude/distances and attitude alignment error.
- Next: inspect CI on this commit once. If the Apollo mission still fails, use `SATURN_V_APOLLO16_MISSION_REPORT` and the step-transition trace to tune the S-II partial target and S-IVB circularisation. Do not relax stage/fuel limits without mass-budget evidence. Then run the integrated Starship mission and inspect the booster trace.

## LATEST HANDOVER — 2026-12-09, CI #1096 and Saturn thrust-curve correction

- Parent HEAD: [3cb08df](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/3cb08df567be4a621ddb12311ba56818152caca2), branch `development`.
- CI [#1096 / 48205084605](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48205084605) passed the handover gate and all tests through entry guidance, including the corrected booster recovery guidance regression. It failed while parsing the expanded Saturn content-registry test: GDScript could not infer `saturn_payload_active` and `saturn_mission_complete`. Neither the Apollo mission nor the Starship end-to-end mission ran. The two booleans now have explicit types.
- #27: dynamic braking/attitude alignment, stopping-speed cap and ground-contact reporting are implemented. Focused recovery tests pass; integrated mission is still unverified because the end-to-end step has not run since the harness changes.
- #28: further reading of the Apollo 16 Press Kit shows the SA-511 S-IC thrust range is 34,356,850 N at lift-off to 40,576,160 N at center engine cutoff (PDF pages labelled 139-140). NASA F-1 characteristics separately list 1,748,200 lbf nominal vacuum thrust per engine (38.881905 MN for five engines). The prior comparison was incomplete: generic F-1 vacuum rating is not the mission-specific stage CCO endpoint. This commit sets the runtime S-IC sea-level/high-altitude endpoints to the Apollo 16 stage values, keeps the nominal engine rating as reference-only, and adds a FlightBody density-interpolation probe. Sea-level/vacuum Isp remains 265.4/304.1 s.
- #29: full Apollo 16 mission execution test is present, with stage transitions, parking orbit, 9,217 s coast, S-IVB restart, TLI and payload separation assertions. It has not yet parsed/executed due the content-registry test parse failure; bool annotations are fixed in this commit.
- Next: inspect CI on this commit once. If content-registry tests pass, use `SATURN_V_APOLLO16_MISSION_REPORT` to fix the first actual mission failure. Then inspect the Starship end-to-end booster report. Keep #27/#28/#29 open until their acceptance tests pass.

## LATEST HANDOVER — 2026-12-09, end-to-end harness correction

- Parent HEAD: [a3cfd94](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/a3cfd94b02252b719b9730dd0d9ec48e9f9135ee), branch `development`.
- CI [#1094 / 48204682634](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48204682634) passed the handover gate and all focused tests, including the corrected booster recovery test, catch tower, modular content, vehicle components, aerodynamic and entry guidance. The end-to-end test script then failed to parse because GDScript could not infer the type of `early_recovery_sample`; no flight ran and APK export was skipped.
- Corrected that declaration to explicit `bool` in the current checkpoint. This is a test-harness parse fix, not a physics result.
- Parent commit a3cfd94 added the Saturn V S-IC reference-condition reconciliation and actual runtime assertions, plus a full Apollo 16 mission execution test with `SATURN_V_APOLLO16_MISSION_REPORT`. These additions are not yet validated by CI.
- #27 remains OPEN / NOT FIXED. #28 remains OPEN pending the runtime assertions. #29 remains OPEN pending the complete mission test. No device-tested result is claimed.
- Next: inspect CI on the new commit once. If content-registry QA fails, inspect the Apollo 16 report and fix the first failing flight-plan phase. If end-to-end Starship runs, inspect its booster threshold/phase/throttle/impact trace.

## LATEST HANDOVER — 2026-12-09, Saturn reference and mission execution checkpoint

- Parent commit: [1b2c074](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/1b2c07459ca906b4ef001f94b0df3a46063ef967), branch `development`.
- CI #1093 on 2605817 passed the handover gate and all checks through orbital guidance, then failed one new booster guidance test fixture. The fixture used 28 km while its own calculated braking threshold was about 25.6 km; corrected to 24 km in parent commit 1b2c074. CI #1093 did not reach end-to-end mission testing. New CI verification is pending.
- #27 remains OPEN. The dynamic braking/attitude-alignment and explicit ground-contact changes are implemented, but not yet verified in a full Starship/Super Heavy mission. Do not change catch tolerances or fuel inventory to make the test pass.
- #28 source reconciliation: NASA Apollo 16 Press Kit reports S-IC stage liftoff thrust 34,356,850 N. NASA F-1 characteristics separately report 1,522,000 lbf sea-level and 1,748,200 lbf vacuum thrust per engine, plus 265.4 s sea-level and 304.1 s vacuum Isp. The vehicle-family catalogue already carries separate S-IC sea-level 34.360 MN and vacuum 38.881905 MN values; 38.881905 MN is the five-engine vacuum rating, not liftoff thrust. The reference dossier had a mislabeled sea-level Isp and a false unresolved thrust discrepancy. This commit corrects the dossier and catalog-only manifest, and adds live-runtime assertions. #28 remains OPEN pending CI.
- #29: the 16-step Apollo 16 plan previously had plan-shape and manual staging assertions but no complete executable mission test. This commit adds a full simulator run that must prove S-IC/S-II/S-IVB separations, parking orbit, 9,217 s coast, S-IVB restart, TLI, spacecraft payload separation and final cutoff. It is NOT YET TESTED; issue #29 remains OPEN.
- Next: refresh branch HEAD and inspect CI once. If the Apollo mission test fails, use its `SATURN_V_APOLLO16_MISSION_REPORT` step-transition trace to fix the first failing phase. If #27 fails, use the new booster braking/ground-contact trace. Never mark either vehicle complete from plan definitions alone.

## LATEST CHECKPOINT — 2026-12-09, post-CI #1093

- Current code commit: [2605817](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/2605817875400309ef1f514b998ab5d8fd2e3566), branch `development`.
- CI [#1093 / 48204356187](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48204356187) passed the handover gate, project/import/startup checks, flight model, integrated execution, vehicle staging, engine/gimbal, orbital mechanics, landing guidance and orbital guidance. It failed only the new booster recovery guidance test; later jobs were skipped.
- The failed test fixture used y=28,000 m for a state whose calculated dynamic braking threshold was approximately 25,600 m. The test expected LANDING above its own calculated threshold. This is a fixture error, not evidence of an integrated-flight regression. The fixture is corrected to y=24,000 m, inside the computed braking window.
- Commit 2605817's controller and end-to-end ground-contact changes are still UNVERIFIED; CI #1093 did not reach the end-to-end mission test.
- Next: run the corrected focused test and full CI. Do not close #27 or claim a booster catch until the end-to-end assertion passes.

## LATEST REPOSITORY STATE — 2026-12-09 (active recovery fix checkpoint)

- Branch: `development`; starting HEAD for this work: [5095bab](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/5095bab5f93496be9436c0bf728619b351fd5d2c).
- Latest CI on that exact HEAD: [Android and QA Foundation #1092 / 48200707406](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48200707406), FAILED at the end-to-end mission acceptance test. The mandatory handover gate passed. Focused tests through entry guidance passed; Android APK export was skipped after the mission failure.
- CI #1092 gives a clearer #27 diagnosis: at separation (t=132.3 s), booster state was x=37,547 m, y=68,191 m, speed=1,720 m/s, propellant=400,550 kg. At t=200 s it had 112,334 kg left; at t=400 s it was at 78,331 m altitude, descending at 1,251 m/s, x=14,440 m, vx=-227 m/s, propellant=103,709 kg. By t=500 s it had contacted ground around x=-1,390 m with horizontal speed about 94 m/s and 6,965 kg propellant remaining. The ground clamp then allowed it to slide; by t=600 s propellant was zero. Thus the prior final x≈39.8 km report was post-contact ground drift, not the actual first contact point.
- Root cause established in code and trace: recovery guidance kept the booster in a zero-thrust ENTRY phase until a fixed 5 km altitude, despite a high-energy descent and a large attitude reversal to the landing burn vector. The terminal controller also targeted horizontal velocity from distance/time alone, without a stopping-speed cap. Ground contact was not surfaced as a failed recovery state, allowing post-impact sliding to obscure the actual miss. The 13-engine telemetry count also remained nonzero after propellant depletion.
- Issues remain OPEN: [#27](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/issues/27), [#28](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/issues/28), [#29](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/issues/29).
- Current code checkpoint in this commit: dynamic braking-window calculation, attitude pre-alignment before relight, stopping-distance-limited horizontal approach speed, zero active-engine count with empty tanks, explicit booster ground-contact failure state, and focused regression/trace additions. These changes are IMPLEMENTED but NOT YET AUTOMATED TESTED. Do not mark #27 fixed until the integrated tower catch and mission-completion assertions pass.
- Next: inspect CI on this commit once; if parsing/focused tests pass but the full mission still fails, use the new threshold/phase/throttle/impact trace to adjust the actual guidance physics. Do not relax catch limits or change fuel inventory without trajectory/mass-budget evidence.

## LATEST REPOSITORY STATE — 2026-12-09 01:00 UTC

- Exact current branch HEAD before this handover checkpoint: [d722b45](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/d722b450aa2e982fda93fd41f012c64941cf432b), branch development.
- Latest workflow on this exact HEAD: [CI #1091 / 48200631164](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48200631164), PENDING at last check. It includes the safe.directory fix for the handover gate. No result claimed.
- Earlier run #1090 / 48200505714 is IN PROGRESS on older commit 761b1b8 and does not include the safe.directory fix. Do not use it to validate the fix.
- Handover gate correction commit: [d722b45](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/d722b450aa2e982fda93fd41f012c64941cf432b). It adds the Actions workspace as a Git safe.directory before querying the changed-file list.
- Actual mission blocker remains [#27](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/issues/27): CI #1088 executed the mission; Ship landed, booster ended at about 39.8 km downrange at ground level with zero propellant and no catch. Issue is OPEN / NOT FIXED.
- Other unresolved issues: [#28](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/issues/28) S-IC thrust discrepancy; [#29](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/issues/29) Saturn V Apollo 16 executable mission.

# Asterion AI Development Handover

> **Mandatory entry point for every AI agent, coding assistant or developer taking over this repository.**
> Read this file, then read `AGENTS.md` and `docs/AI_INSTRUCTIONS.md` before making changes. You must keep these records current throughout your work and leave a usable handover when stopping.

## Mandatory 10-minute check-in and code handover cadence

**User requirement:** while actively working, check in at least every 10 minutes, finish a coherent code submission, commit it, then update this handover so another AI can pick up immediately. Treat this like a practical shift handover: no mystery about the task, tools/files, point reached or next operation.

At each 10-minute checkpoint:
1. Send a concise progress report: task, concrete progress, files changed, tests/results, blocker and next action.
2. Finish and commit the coherent code/test chunk reached during that interval. Keep commits small and reviewable.
3. If a change is incomplete or unsafe to call complete, label it WIP or leave it uncommitted and describe exactly what remains.
4. Update this file to the exact new HEAD and link the commit, changed files, relevant tests and CI run.
5. Append to DEVELOPMENT_LOG.md and QA_TEST_REGISTER.md as applicable.

Before stopping, perform a final checkpoint. Never say tests passed unless run. **This cadence applies during an active session only:** ChatGPT cannot guarantee autonomous wake-ups or messages after the chat/session ends or the app closes. Do not claim background monitoring is active; the committed handover bridges sessions.

## Anti-loop rule — mandatory, highest priority

**User requirement: development loops must be avoided at all costs.** This is an operational rule for every AI agent and developer, not a preference.

A development loop is any repeated action that does not produce new evidence or move the implementation forward. Examples include repeatedly polling the same completed/in-progress Actions run, re-fetching unchanged files without a specific reason, retrying the same failed command with identical inputs, re-explaining the same status, or cycling between diagnosis and status checks without a new test, code change or decision.

Required safeguards:
1. **One check per state:** inspect a branch HEAD, workflow run, job log or file once. Recheck only when a new commit/run was created, the previous operation returned an incomplete result, or a specific new question requires it. Never poll the same unchanged run repeatedly.
2. **Every tool call needs a purpose:** before calling a tool, state internally what new fact it should establish or what concrete change it should make. If it cannot establish either, do not call it.
3. **Use a bounded investigation:** define the failing behaviour, inspect the smallest relevant source/test/log set, form a testable hypothesis, then reproduce it. Do not keep expanding the search without evidence.
4. **Change the state after evidence:** once a root cause is established, make the smallest coherent fix and add/adjust a regression test. Run the narrow test first, then the relevant broader suite. Do not rerun an unchanged failing command hoping for a different result.
5. **Handle failures explicitly:** capture the exact error and classify it (code defect, test defect, environment/tool failure, or transient infrastructure). Change the relevant input or environment before retrying. If blocked, record the blocker and switch to a useful independent task rather than repeating the blocked operation.
6. **Prevent status-only cycles:** a status check is not progress. Each work cycle must produce at least one concrete outcome: verified evidence, a code/test/documentation change, a committed checkpoint, or a clearly recorded blocker plus a different next action.
7. **Detect and break repetition:** if two consecutive actions return materially identical information without changing state, stop that path immediately. Do not make a third identical call. Summarise what is known, identify the missing evidence, and choose a different diagnostic method or proceed to another useful task.
8. **Do not manufacture progress:** never claim a fix, test pass, commit, artifact or completed task unless the tool/repository result confirms it. Do not hide failures by weakening assertions or changing acceptance criteria.
9. **Leave a recoverable handover:** record the exact last action and result, what changed, what did not change, the evidence already gathered (so the next agent does not repeat it), and one precise next action.

If an agent notices it is looping, it must acknowledge the loop, stop repeating calls immediately, and resume from the last verified repository state. The next action must add new evidence or make a concrete change. This rule overrides any tendency to keep checking, retrying or narrating without progress.


## NON-NEGOTIABLE SESSION ENTRY GATE — READ LIVE FILES FIRST

At the start of EVERY new chat/session and every context reset, before any other repository tool call or code work:
1. Read the complete live AGENTS.md from the current development branch.
2. Read this entire docs/AI_HANDOVER.md from the current development branch.
3. Read the complete live docs/AI_INSTRUCTIONS.md.
4. Refresh branch HEAD, open GitHub issues and latest Actions run; inspect the active issue and its evidence.
5. Confirm the last task, unresolved issues, prior failures, fixes and exact next action are understood. If any document is unavailable or contradictory, stop and resolve the handover before coding.

Do not treat chat summaries, saved memory, earlier context windows or a previous agent's statement as a substitute for reading the live files. The repository is the source of truth. CI requires this file to be updated in every pushed commit/PR. The PR template requires an explicit read attestation. CI cannot prove semantic reading, but it blocks submissions that leave the handover untouched.

## GitHub issue lifecycle — mandatory

- Every material unresolved bug, failed acceptance criterion, research discrepancy or blocked task must have an open GitHub issue with evidence and measurable acceptance criteria.
- Search before creating issues; avoid duplicates. Keep issues open until acceptance is verified, not merely until code is written.
- Every fix must be recorded in the issue thread with root cause, fix commit link, changed files, regression test and exact CI run/result. Preserve original failures in QA history.
- Update docs/ISSUE_REGISTER.md on issue creation, status change, fix, verification or closure. The register is an index; GitHub issue threads hold full history.
- Handover must list active/blocking issue numbers and URLs, what is fixed but unverified, and what has actually been verified. Never silently drop an issue.

## CURRENT CHECKPOINT — 2026-12-09 00:58 UTC

- Repository branch: development
- Current source HEAD before this checkpoint commit: [761b1b8](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/761b1b87cae652e642162b1a5ff8e89306b7f582)
- Latest CI: [#1090 / 48200505714](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48200505714), queued on 761b1b8. It does not contain the safe.directory correction below.
- CI #1089 / [48200318550](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48200318550) FAILED at the new handover gate before tests. Exact root cause: Git inside the Godot container refused the checkout as dubious ownership (exit 128). The gate script now marks only GITHUB_WORKSPACE/PWD as a safe directory before using git diff. This is a CI environment compatibility fix, not a product test result.
- CI #1088 / [48198887650](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48198887650) executed the full end-to-end mission script but FAILED the mission completion assertion. Ship landed; booster ended at approximately [39,759 m, 0 m], propellant 0 kg, velocity approximately [0.99 m/s, 0 m/s], recovery phase TERMINAL; no catch; plan remains at BOOSTER_RECOVERY. Issue [#27](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/issues/27) contains full evidence and remains OPEN.
- Open issues: [#27](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/issues/27), [#28](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/issues/28), [#29](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/issues/29).

### Next actions
1. Validate the safe-directory gate correction in the first CI run on the new commit. Do not re-run #1089 unchanged.
2. Investigate #27 with one bounded read of booster recovery guidance, end-to-end report builder and final telemetry around boostback/terminal transition. Root cause is not yet established; do not change fuel, throttle or catch limits yet.
3. Add a regression test for the observed empty-propellant/ground-level/downrange miss once the failing transition is identified.
4. Continue Saturn V #29 in parallel; do not change S-IC thrust until #28 is resolved.

## CURRENT VERIFIED CHECKPOINT — 2026-12-09 00:52 UTC

- Repository: https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android
- Branch: development
- Current policy/handover commit: [d58c838](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/d58c83814ce7505084b2d42ee17dea52a6551718)
- Latest CI at this checkpoint: [#1089 / 48200318550](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48200318550), commit d58c838, IN PROGRESS. This run includes the new handover gate; do not claim it passed until completion.
- Most important new evidence: [CI #1088 / 48198887650](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48198887650), commit 6e849f3, FAILED in the actual end-to-end mission assertion. The test now compiled and ran. Ship touchdown succeeded, but Super Heavy did not catch; the mission remained at step 7 BOOSTER_RECOVERY.
- Final observed booster state at about simulation t=9000 s: position approximately [39,759 m, 0 m], propellant 0 kg, velocity approximately [0.99 m/s, 0 m/s], phase TERMINAL. Active engine count still reported 13 despite no propellant. Ship was landed at near-zero speed. This is a real integrated recovery failure, not a parser failure.
- GitHub issue [#27](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/issues/27) has been updated with this exact telemetry and remains OPEN / NOT FIXED.
- Other open issues: [#28](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/issues/28) Saturn V S-IC thrust discrepancy; [#29](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/issues/29) Saturn V Apollo 16 assembly and executable mission.
- Handover gate and issue lifecycle policy are implemented in [d58c838](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/d58c83814ce7505084b2d42ee17dea52a6551718): live-file session-entry rule in AGENTS/instructions/handover, CI script requires docs/AI_HANDOVER.md changed in every pushed commit/PR, and PR template requires read attestation. CI cannot prove semantic reading, but it blocks a pushed commit/PR that leaves handover untouched.

### Immediate next task — do not loop

1. Inspect CI #1089 once when complete to validate the new handover gate. If it fails, inspect its exact failing step and fix only that.
2. For issue #27, inspect the existing end-to-end report generation and booster recovery telemetry path; derive why boostback leaves ~39.8 km downrange and why propellant is exhausted before catch. Use one bounded source/test investigation, then add a targeted telemetry/regression test before altering guidance/fuel logic.
3. Keep issue #27 open until an actual catch is reported by CatchTowerRegistry and mission completion passes. Do not change tower tolerances or fabricate a catch.
4. Continue Saturn V issue #29 independently; reconcile #28 before changing S-IC thrust.

## CURRENT SESSION CHECKPOINT — 2026-12-09 00:45 UTC

**This checkpoint supersedes older session-state sections below.**

- Repository: `SelfBot2004/SpaceX-Starship-Sim-Test-Android`
- Branch: `development`
- Exact HEAD: [`6e849f3b826f71010514f3fbedecc5a5d072105a`](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/6e849f3b826f71010514f3fbedecc5a5d072105a)
- CI #1083: [run 48197270768](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48197270768) **FAILED** at Step 25, end-to-end mission test. The Godot parser error was `Cannot infer the type of "booster_max_aero_deceleration" variable` at `qa/test_mission_end_to_end.gd:65`. Steps 4–24, including booster recovery guidance, catch tower registry, vehicle catalogue, aerodynamic model and entry guidance tests, completed successfully. The end-to-end mission did not execute; no gameplay conclusion can be drawn from this failure.
- Code fix [`faf3dc2`](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/faf3dc2cd787f615a2deb0d01cdaac49b0f22474) explicitly types the booster aerodynamic-deceleration telemetry value as `float`.
- Saturn V background QA work [`10b85d8`](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/10b85d8a23abf31de93491cec244471b71f95d1b) adds assertions for the Apollo 16 flight-plan sequence, S-IC/S-II/S-IVB ignition order, three separation events, parking-orbit coast, single S-IVB restart, TLI target parameter and save/restore. Follow-up [`f76f077`](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/f76f07724c90e56d4cecb59922a094e0eaeb5028) adds the required FlightPlan preload and removes an unsupported wording claim from the test description.
- CI #1084 [run 48198522494](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48198522494) was cancelled. CI #1085 [run 48198627923](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48198627923) was queued on parent commit `10b85d8`, before the preload correction in `f76f077`; it does **not** validate the current HEAD. No confirmed test execution exists yet for `f76f077`.
- No APK export, complete booster catch, physical-device test or full Saturn V flight validation is established.

### Work completed in this checkpoint

1. Fixed the end-to-end test's static type inference error without changing its acceptance assertions.
2. Added Saturn V Apollo 16 mission-plan regression coverage to the already-run vehicle staging QA entry point. This is plan/data contract coverage, not proof of a flown Saturn V mission.
3. Preserved the existing recovery and vehicle acceptance requirements; no assertions were weakened.

### Exact next actions

1. Inspect the first CI run on or after this checkpoint commit once. Confirm whether the updated end-to-end script and Saturn V assertions parse and execute. Do not poll unchanged runs.
2. If compilation succeeds, use the new end-to-end report to diagnose booster return trajectory, propellant use and actual tower-catch eligibility. Do not infer catch success from guidance unit tests.
3. Continue Saturn V in a separate wave: verify the Apollo 16 stage/payload assembly and make the staged mission executable only after the stage graph and payload separation semantics are proven. Keep Saturn V ahead of Neutron.
4. Repair the Godot 4.4.1 Android export-template installation only after the relevant gameplay acceptance steps pass; verify an actual APK artifact.

## CURRENT SESSION CHECKPOINT — 2026-12-08

**This section supersedes the older repository snapshot, test-state and immediate-next-action sections below.** Historical entries remain for audit; refresh GitHub before relying on any older SHA or run.

- Repository: `SelfBot2004/SpaceX-Starship-Sim-Test-Android`
- Working branch: `development`
- Latest source-code HEAD before this handover commit: [`35da28d98380f391122a07cca122cb011de4db91`](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/35da28d98380f391122a07cca122cb011de4db91)
- Latest workflow: [Android and QA Foundation #1068](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48190276732), run ID `48190276732`, on source HEAD `35da28d`. The end-to-end Ship landing test **PASSED**. The workflow overall **FAILED** at Android debug APK export because Godot 4.4.1 export templates were absent from the CI container.
- No APK was produced. The export log explicitly reports missing `android_debug.apk` and `android_release.apk` templates under `/github/home/.local/share/godot/export_templates/4.4.1.stable/`.
- Ship touchdown report: landed=true; altitude=0 m; total speed=1.999948 m/s; remaining Ship propellant=0 kg; simulation time=6831.6 s. This passes the current Ship-only assertion but has effectively no fuel reserve.
- **Booster catch remains FAILED / NOT OBSERVED:** `booster_catch_seen=false`, `booster_caught=false`, `booster_catch_ready=false`; booster ended at approximately 329,610 m downrange with zero propellant. The default flight plan stopped at step 7 (`CUTOFF`) without waiting for booster catch. The current end-to-end test does not assert booster catch, so its pass must not be described as full Starship/Super Heavy mission success.
- CI #1067 [run 48189877727](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48189877727) failed before the landing-guidance fix: Ship reached ground but horizontal speed was about 3.67 m/s. #1068 passed after the landing-guidance fix.
- CI #1063–#1066 were diagnostic failures of the original end-to-end Ship landing assertion. They established that the Ship reached orbital insertion with only 79,364 kg propellant, and the deorbit controller repeatedly re-armed as orbital speed oscillated around its threshold.
- No physical Samsung Galaxy A15 test has been performed.

### Source commits in this session

- [`6906861`](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/6906861f15a2a8242ca23446a449abd59a53d903) — initial end-to-end failure telemetry.
- [`98b3cc0`](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/98b3cc03652407d0a8ea832f99ad4589fbc0de76) — mission phase/propellant transition log.
- [`d64e125`](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/d64e1254f483c75c9b9d4ddae9f75b474e8c067b) — periodic Ship/booster guidance trace.
- [`2cdde3c`](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/2cdde3c7b993c939c8fb8768d9c967a3f8bb3109) — periapsis and deorbit transition telemetry.
- [`bf8db9c`](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/bf8db9c9ebc909049312f73504a2357eb23c0f9d) — one-way deorbit completion latch and regression tests.
- [`35da28d`](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/35da28d98380f391122a07cca122cb011de4db91) — landing guidance now keeps thrust active until both vertical and horizontal touchdown speeds are safe; deorbit latch state is persisted and tested.

### Verified fixes and remaining limitations

1. **Ship deorbit guidance:** confirmed defect was repeated deorbit re-arming when horizontal orbital speed oscillated around the threshold. A latched completion state prevents additional deorbit burns after the target is first reached. The state is included in simulator save/load.
2. **Ship touchdown:** landing guidance previously cut thrust when vertical speed was safe even if horizontal speed exceeded the 2 m/s touchdown limit. Shutdown now requires both components to be within limits. CI #1068 reports Ship touchdown at 1.999948 m/s, but with zero propellant remaining; improve reserve margin later.
3. **Booster recovery:** still unresolved. At stage separation the booster has approximately 141,000 kg propellant remaining; it is exhausted early and the body finishes hundreds of kilometres downrange. The current mission plan stops after Ship cutoff and does not wait for tower catch. Do not mark booster recovery or integrated stack recovery complete.
4. **CI Android export:** workflow is missing the Godot 4.4.1 Android export templates. Add a deterministic template installation step to the workflow, verify the installed version/path, then rerun export. Do not claim APK availability until the artifact exists.

### Exact next actions — resume here

1. Read current `simulation/booster_recovery_guidance.gd`, `simulation/flight_simulator.gd`, `simulation/flight_plan.gd`, default stack data and `qa/test_booster_recovery_guidance.gd`. Diagnose why the booster burns its remaining propellant and ends ~329.6 km downrange. Trace thrust vector, phase transitions, propellant flow and tower eligibility; do not guess fuel values.
2. Make the default mission wait for the booster recovery result after Ship entry/landing and before final mission completion. The existing `BOOSTER_RECOVERY` action already waits on `booster_catch_ready`; integrate it without prematurely cutting off the booster. Extend `qa/test_mission_end_to_end.gd` to assert `booster_caught` and a valid tower catch, not merely that recovery guidance started.
3. Add focused booster regression tests, then rerun the end-to-end mission. A Ship-only touchdown pass is not a full stack pass.
4. Repair the CI export-template installation and verify a real Android APK artifact/checksum. Then plan install/performance checks on the Samsung Galaxy A15; none have been run.
5. Once the Starship/Super Heavy recovery wave is stable, continue the balanced Saturn V development wave and keep Saturn V ahead of Neutron. Preserve all approved requirements in `docs/DEVELOPMENT_PLAN.md`.

### Files changed in this session

- `qa/test_mission_end_to_end.gd` — failure telemetry, plan-step transitions and guidance traces.
- `simulation/entry_guidance.gd`, `qa/test_entry_guidance.gd` — deorbit completion latch and re-arm regression.
- `simulation/landing_guidance.gd`, `qa/test_landing_guidance.gd` — safe horizontal touchdown braking and regression.
- `simulation/flight_simulator.gd`, `qa/test_flight_execution.gd` — save/load persistence for deorbit completion state.
- This handover, development log, QA register and vehicle completion matrix — checkpoint evidence only.

## Last verified repository snapshot

- Repository: `SelfBot2004/SpaceX-Starship-Sim-Test-Android`
- Working branch: `development`
- Last repository HEAD inspected before this cadence update: `e3f9288ce08e4e45f0f914a280e98c13e206081a`. This documentation update creates a new commit; refresh HEAD afterwards.
- Latest source-code commit currently identified: `20c2bdfe9e399505b5d92a74621b9d4e69c6dde8` (8 Dec 2026, 22:37 UTC).
- Commits after the source-code commit are documentation-only handover/logging updates. No later simulation/vehicle source changes were found in the checked commit history.
- Latest workflow observed before this documentation update: [#1061](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48186845597), run ID `48186845597`, on exact HEAD `e3f9288ce08e4e45f0f914a280e98c13e206081a`; status **IN PROGRESS** at observation. Previous #1059 failed on the repeated mission assertion; #1060 was cancelled. Refresh Actions before relying on this state.
- Runs #1052–#1057 were cancelled/superseded during docs pushes. Runs #1058 and #1059 failed on the same end-to-end mission assertion and produced no APK. Run #1060 was cancelled. Run #1061 was in progress on HEAD `e3f9288`.
- Previous source validation [#1045](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48178459007) **FAILED** on source commit `20c2bdfe9e399505b5d92a74621b9d4e69c6dde8`.
- No successful APK artifact or physical Galaxy A15 device validation has been established.
- This documentation refresh creates another commit and may trigger CI asynchronously. No result for that new commit is recorded in this snapshot. **Refresh branch HEAD and latest workflow runs before continuing**; do not assume any pending/in-progress run above validates the current HEAD.

## Exact current test state

Workflow #1045, job `validate-and-export`:
- Steps 1–24 passed. These included project verification/import, startup smoke, sprite asset/manifest checks, simulation contracts, flight model, integrated flight execution, family-bound profiles, staging, engine cluster/gimbal, orbital mechanics and guidance, landing guidance, booster recovery guidance, dual catch towers, modular content registry, shared component/variant checks, aerodynamic model and entry guidance.
- Step 25, end-to-end mission, failed on: `Default mission completes ship return and safe touchdown`.
- Telemetry: active stage `starship`; altitude `156326.953125 m`; speed `7580.74267578125 m/s`; max altitude `195000.125 m`; sim time `6763.20000000707 s`; `landed=false`; `booster_separated=true`; `booster_recovery_seen=true`; `booster_catch_seen=false`; `entry_guidance_seen=true`; `orbital_guidance_seen=true`; `plan_running=true`.
- Therefore the integrated mission did not complete Ship touchdown and did not observe booster catch. The root cause is not yet established.
- Android debug APK export was skipped after the mission test failed; artifact upload found no APK/checksum. Do not claim a build artifact exists.
- Full detail and evidence URL are in `docs/QA_TEST_REGISTER.md`.

## Current project direction and non-negotiable priorities

- Android-first Godot 4.x Asterion launch/flight simulator.
- `docs/DEVELOPMENT_PLAN.md` governs approved scope; read it before implementation.
- Develop Starship/Super Heavy and Saturn V in balanced, tiered waves so both reach meaningful completion and QA together. Do not silently abandon one.
- Saturn V is the first historic test vehicle before Neutron is advanced as a completed vehicle.
- Reuse components only when geometry, dimensions and engineering role genuinely match. Variants inherit shared base assemblies plus explicit, evidence-backed patches.
- Autopilot must be fully optional/toggleable; manual flight must remain viable.
- Recovery must be vehicle-specific and modular. Implement accurate parachute systems only for vehicles that actually use them; also support tower catch, powered landing, runway recovery, splashdown and other applicable methods. Record canopy count/geometry, staged deployment, reefing, deployment envelope, opening loads, drift and terminal landing mode from traceable sources. Starship/Super Heavy recovery is distinct from Apollo Command Module parachute recovery.
- Saturn V is an expendable launch vehicle, not a parachute-recovered vehicle. Apollo CM parachutes apply to the spacecraft payload/recovery phase, not the Saturn V rocket.
- Preserve legal/free asset policy, attribution and AI-use disclosure. No SpaceX logo or implied endorsement.
- Keep changes on `development` or an explicitly approved child branch. Do not merge to `main`, delete branches or rewrite history without explicit approval.


## User-approved product scope reconciliation — 2026-12-08

These decisions were explicitly confirmed by the user after auditing prior chats. They supersede conflicting earlier planning statements:

- **Four persistent Worlds:** four independent persistent Earth-based sandbox saves in V1; no career or replay mode implied.
- **Launch locations:** retain the full researched location catalogue and release sites in phases. Starbase is the initial playable location.
- **Camera/rendering:** strict 2D simulation, 2D camera and separate 2D orbital/trajectory map. Preserve the existing sprite-based 2.5D visual depth cues; no 3D scene, mesh, camera, physics or 360-degree free camera.
- **Weather:** advanced dynamic weather is a V1 requirement. Build a bounded 2D weather/atmosphere model (wind/gusts, changing atmospheric and visibility conditions, moving cloud/weather layers, launch/recovery constraints) that affects relevant flight physics. Full CFD, real-time fluid oceans and volumetric 3D clouds are not implied.
- Android is portrait-only at 720×1280, ARM64; retain stable 30 FPS as the acceptance floor and 60 FPS as the optimisation target.
- Ten priority research families: Saturn V, Falcon 9, Falcon Heavy, Titan II GLV, Soyuz, N1, New Glenn, New Shepard, Neutron and Electron. This is not the full catalogue limit.
- Audit historical claims of 41 variants / 67 profiles against actual repository data and runtime registration before treating the counts as facts.
- Vehicle dossiers must source dimensions, mass, propellant, engines, performance, staging, mission/recovery and historical data. Classify each datum by evidence quality; digitise reliable historical telemetry without inventing gaps.
- Preserve variant-specific flight profiles, fully toggleable autopilot/manual handoff, engine state/failure modelling, shared physics for planner and live flight, and vehicle-appropriate mission phases.
- Four-World persistence covers World state, vehicle designs, mission/scenario state and flight telemetry/history.
- Track loading/main menu, Vehicle Hangar, Launch Sites, Flight Plans and Settings. Preserve Asterion colours graphite #10151B, titanium #E7EBEF and industrial grey #65717D; no company logos or implied endorsement.
- Add a three-minute core regression sweep and five-minute performance soak as supplementary QA; keep the 40–80 full-flight campaign and ten physical Galaxy A15 tests as separate acceptance gates.

The full reconciled specification is in docs/DEVELOPMENT_PLAN.md. All newly recorded requirements are scope only until implemented and evidenced; do not promote them to IMPLEMENTED or TESTED based on this documentation update.

## Current known development state

Treat these as documented/code/test evidence, not blanket proof of vehicle completion.

### Foundations and focused test coverage
- Godot Android application shell and arm64 debug export configuration.
- 2D SI-unit simulation architecture and flight simulation/control subsystems.
- Modular content registry, base Starship/Super Heavy pack and launch-site selection.
- Dual Starbase tower registry and initial catch-envelope logic.
- Family-bound flight-profile catalogue with reference-only gating for unimplemented families.
- Saturn V / Apollo 16 data and runtime assembly work, including three launch stages, payload representation, staging and a TLI-oriented flight plan.
- Starship/Super Heavy generation-specific catalogue/runtime baselines and paired stack configurations.
- CI #1045 focused tests for staging, propulsion, orbital/entry/landing guidance, booster recovery guidance, catch towers, modular content and shared component/variant contracts passed.
- Prior conversation records report a Godot Prototype Validation pass and saved work on variant-specific flight-plan/autopilot compatibility, Starship bellyflop/landing, Saturn V Apollo ascent/staging telemetry, Falcon 9 recovery, New Shepard booster/capsule recovery and Electron parachute/aerial recovery. Treat those as historical reported progress only; refresh current files and verify before promoting to tested/complete.

### Not established as complete
- End-to-end Starship mission and recovery reliability (current CI mission fails).
- Actual Super Heavy tower catch in integrated mission.
- Full Saturn V mission validation and later Apollo spacecraft mission phases.
- Complete vehicle-specific parachute/recovery subsystem and per-vehicle sourced numerical data.
- Full 40–80 complete-flight campaign with telemetry/evidence.
- Ten-test physical Galaxy A15 acceptance suite.
- Successful final Android export, install and device performance validation.
- Release readiness.

## Immediate next actions — do these in order

1. **Refresh GitHub first:** read actual `development` HEAD, latest Actions runs and any active job results. Documentation commits have triggered/cancelled several workflows; only the newest run for the newest commit is relevant to current CI status.
2. Inspect `qa/test_mission_end_to_end.gd`, the default mission flight plan, `simulation/flight_simulator.gd`, entry/landing guidance and booster recovery/catch integration. Reproduce the failing assertion from #1045 and identify the real root cause.
3. Fix the mission integration so Ship return/touchdown and booster catch complete as intended. Add targeted regression coverage; do not weaken the end-to-end assertion or fake success.
4. Run the focused failing test, related landing/recovery tests, then the full CI workflow. Record all run IDs, outcomes, exact logs and APK export result in `docs/QA_TEST_REGISTER.md`.
5. Continue the next balanced Starship + Saturn V development wave. Validate Saturn V ascent, staging, orbit/restart and TLI while Starship mission/recovery is being repaired. Keep Neutron behind Saturn V in completion priority.
6. Design/implement the shared data-driven recovery contract. Research exact parachute specifications from authoritative sources before setting vehicle-specific numerical values. Add dedicated recovery tests and then full mission tests.
7. Implement and validate four-World persistence, phased location catalogue, strict 2D presentation and advanced dynamic weather in small tested slices after the current mission failure is diagnosed. Add regression coverage for weather effects and independent World save/load.
8. Update `docs/DEVELOPMENT_LOG.md`, `docs/QA_TEST_REGISTER.md`, `docs/VEHICLE_COMPLETION_MATRIX.md` and this handover after each meaningful wave and before stopping.

## Where to record work

- `AGENTS.md`: repository-wide mandatory rules for every agent.
- `docs/AI_INSTRUCTIONS.md`: detailed start/work/stop procedure and mandatory logging.
- `docs/AI_HANDOVER.md`: concise current checkpoint and exact next actions.
- `docs/DEVELOPMENT_LOG.md`: append-only chronological record.
- `docs/QA_TEST_REGISTER.md`: append-only test/build/CI/device results.
- `docs/VEHICLE_COMPLETION_MATRIX.md`: per-family/per-variant and subsystem status.
- `docs/DEVELOPMENT_PLAN.md`: approved scope, architecture and phases.

## Handover update rule

At the end of every meaningful development wave, update the handover and relevant registers in the same work session. Before stopping, record exact branch/commit, files changed, what works, what failed, tests actually run, unresolved issues and the next concrete action. Never leave the next AI to infer whether an operation succeeded.


## Active job sheet — exact next task and source map

### Current job

- **Active wave:** diagnose and repair the integrated default Starship/Super Heavy end-to-end mission.
- **Status:** BLOCKED / IN PROGRESS. The end-to-end test repeatedly fails; root cause has not been proven.
- **Last source-code commit identified:** [20c2bdfe9e399505b5d92a74621b9d4e69c6dde8](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/20c2bdfe9e399505b5d92a74621b9d4e69c6dde8). Later commits were documentation-only at last inspection; verify current history before assuming this remains true.
- **Failing acceptance test:** [qa/test_mission_end_to_end.gd](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/blob/development/qa/test_mission_end_to_end.gd).
- **Primary runtime files:** [flight_simulator.gd](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/blob/development/simulation/flight_simulator.gd), [flight_plan.gd](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/blob/development/simulation/flight_plan.gd), [flight_state.gd](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/blob/development/simulation/flight_state.gd), [entry_guidance.gd](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/blob/development/simulation/entry_guidance.gd), [landing_guidance.gd](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/blob/development/simulation/landing_guidance.gd), [booster_recovery_guidance.gd](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/blob/development/simulation/booster_recovery_guidance.gd), [catch_tower_registry.gd](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/blob/development/simulation/catch_tower_registry.gd).
- **Focused tests:** [flight execution](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/blob/development/qa/test_flight_execution.gd), [entry guidance](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/blob/development/qa/test_entry_guidance.gd), [landing guidance](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/blob/development/qa/test_landing_guidance.gd), [booster recovery](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/blob/development/qa/test_booster_recovery_guidance.gd), [catch tower registry](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/blob/development/qa/test_catch_tower_registry.gd), [vehicle staging](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/blob/development/qa/test_vehicle_staging.gd), [orbital guidance](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/blob/development/qa/test_orbital_guidance.gd).
- **CI history:** [#1045](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48178459007), [#1058](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48184394359), [#1059](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48186346329) failed at `Default mission completes ship return and safe touchdown`. [#1061](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48186845597) was running on the last observed HEAD; check its final result and the newest run first.
- **Observed failure telemetry:** active stage `starship`; altitude `156326.953125 m`; speed `7580.74267578125 m/s`; maximum altitude `195000.125 m`; simulation time `6763.20000000707 s`; `landed=false`; `booster_separated=true`; `booster_recovery_seen=true`; `booster_catch_seen=false`; `entry_guidance_seen=true`; `orbital_guidance_seen=true`; `plan_running=true`. This is symptom evidence, not a diagnosis.
- **Do not:** weaken/remove the assertion, fake landing/catch flags, treat recovery-guidance tests as proof of integrated catch, or count unit tests as full flights.

### Exact next actions

1. Refresh development HEAD, newest Actions runs and active job logs. Confirm #1061 result and whether a newer run exists.
2. Read the complete failing test and default mission/profile data. Trace Ship state transitions from orbit through deorbit, entry and landing; separately trace booster recovery and catch eligibility/contact.
3. Reproduce the failure and capture intermediate state transitions. Establish whether Ship and booster symptoms share a cause or are independent.
4. Add targeted regression test(s), fix the proven cause, run focused tests and then full CI.
5. Commit each coherent code/test chunk and check in with the user at least every 10 minutes; refresh this job sheet at each checkpoint.
6. Then continue balanced Starship/Super Heavy and Saturn V tiered development. Saturn V remains the first historic vehicle ahead of Neutron.

### Repository structure — quick navigation

Repository: [GitHub](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android) · [development branch](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/tree/development) · [full tree](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/tree/development).

```text
AGENTS.md                         Mandatory repository-wide agent rules
README.md                         Project overview and links
project.godot                     Godot project configuration
export_presets.cfg                Android/export presets
app/                              Bootstrap, diagnostics, flight-view integration
  bootstrap.gd                    Application startup
  flight_view.gd                  Flight screen integration
  vehicle_sprite_layer.gd         Sprite presentation
scenes/main.tscn                  Main scene
simulation/                       Physics, guidance, state and vehicle systems
  flight_simulator.gd             Integrated simulation loop
  flight_model.gd                 Flight dynamics
  flight_state.gd                 Runtime state
  flight_plan.gd                  Flight-plan execution
  entry_guidance.gd               Atmospheric entry
  landing_guidance.gd             Ship landing
  booster_recovery_guidance.gd     Booster recovery
  catch_tower_registry.gd         Tower catch registry/eligibility
  orbital_guidance.gd             Orbital guidance
  vehicle_catalog.gd              Vehicle catalogue/runtime assembly
  content_registry.gd             Modular content registry
data/                             JSON catalogues, profiles, schemas and packs
  vehicles/                       Per-family vehicle directories
  content_packs/base/             Base vehicle/content pack
  content_packs/saturn/           Saturn pack
  flight_profiles/                Flight and mission profiles
  engines/                         Engine configuration/reference data
  facilities/                      Launch complex/location data
  recovery/                        Recovery profiles
  schemas/                          Data contracts and validation
assets/                           Sprite, visual and branding assets
qa/                               Godot QA tests and runners
  test_mission_end_to_end.gd      Current failing integrated acceptance test
  test_*_guidance.gd              Focused guidance/recovery tests
  flight_campaign_matrix.json     Full-flight campaign definitions
  DEVICE_ACCEPTANCE.md            Physical Android acceptance plan
android/                          Android build/export notes
docs/                             Product plan, research and status records
  DEVELOPMENT_PLAN.md             Approved scope and phases
  AI_HANDOVER.md                  Live operational job sheet
  AI_INSTRUCTIONS.md              AI workflow rules
  DEVELOPMENT_LOG.md              Append-only work history
  QA_TEST_REGISTER.md             Test/build/CI evidence
  VEHICLE_COMPLETION_MATRIX.md    Vehicle/subsystem status
  research/                       Technical studies and sources
.github/                          GitHub Actions workflows
```

Useful docs: [development plan](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/blob/development/docs/DEVELOPMENT_PLAN.md) · [AI instructions](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/blob/development/docs/AI_INSTRUCTIONS.md) · [development log](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/blob/development/docs/DEVELOPMENT_LOG.md) · [QA register](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/blob/development/docs/QA_TEST_REGISTER.md) · [vehicle matrix](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/blob/development/docs/VEHICLE_COMPLETION_MATRIX.md) · [research archive index](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/blob/development/docs/RESEARCH_ARCHIVE_INDEX.md).

### State after this documentation task

- The code task was not advanced in this documentation-only update. Start with the integrated mission failure diagnosis above.
- No gameplay source or tests were changed; no tests were run in this update.
- Last observed CI was #1061 IN PROGRESS on starting HEAD. Refresh status.
- First user check-in is due no later than 10 minutes after active work begins, then every 10 minutes.


## ISSUE TRACKING SNAPSHOT — 2026-12-09

- OPEN #27 — https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/issues/27 — Super Heavy end-to-end return and tower catch remain unproven.
- OPEN #28 — https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/issues/28 — Saturn V SA-511 S-IC thrust reference discrepancy remains unresolved; no runtime value changed.
- OPEN #29 — https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/issues/29 — Saturn V Apollo 16 stage assembly and executable mission remain unvalidated.
- Historical parser issue in qa/test_mission_end_to_end.gd fixed in faf3dc2; awaiting successful end-to-end CI verification.
- Historical FlightSimulator telemetry indentation issue fixed in c2d8cd1; later CI passed earlier script-loading/focused tests, but integrated mission acceptance remains unresolved.
## LATEST HANDOVER — 2026-12-09, Apollo 16 engine-group sequencing implementation

- Repository: https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android; branch: `development`. Never merge or push to `main`.
- Code checkpoint: [df8a71f](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/df8a71ff61139467ae5935f5f33a25e0d235a8dd), parent `426d3be7da7c99e06de48cb7a989eea977c16f76`. The current branch ref must be refreshed before further work to capture any documentation-only checkpoint after this code commit.
- User instruction: develop implementation that does not need runtime/device testing while AFK. Do not run Godot tests, APK export, installation or device QA in this session.
- Latest CI before the code commit: #1103 / 48209766740 on parent HEAD; FAILED at “Run modular content registry tests”. This is prior-commit evidence, not validation of the new implementation. #27 OPEN (integrated Super Heavy catch unproven); #28 CLOSED (CI #1097 verified SA-511 thrust reconciliation); #29 OPEN (Apollo mission not validated).
- Implemented:
  - `simulation/vehicle_stage.gd`: planned cutoff indices are separate from failed engines, affect active engine count and persist.
  - `simulation/vehicle_stack.gd`: validates/applies engine-group cutoff and journals `ENGINE_GROUP_CUTOFF`.
  - `simulation/flight_plan.gd`: validates timed cutoff event IDs, stage IDs, mission times and engine indices; Apollo 16 plan contains S-IC/S-II centre and outboard schedules.
  - `simulation/flight_simulator.gd`: processes due events against the active stage, persists processed IDs and exposes cutoff indices/count in telemetry.
  - `qa/test_vehicle_staging.gd`: added assertions for cutoff semantics, invalid/duplicate indices, persistence and NASA schedule values. NOT RUN.
  - Backlog, development log, QA register, vehicle matrix and issue register are being updated in the documentation checkpoint.
- NASA event points in `data/vehicles/saturn_v/references/apollo16_sa511_reference.json`: S-IC centre cutoff 137.85 s; S-IC outboard cutoff 161.78 s; S-IC/S-II separation 163.5 s; S-II centre cutoff 461.77 s; S-II outboard cutoff 559.54 s; S-II/S-IVB separation 560.5 s. Discrete event points, not continuous telemetry reconstruction.
- Tests/build/APK/device validation: NOT RUN by user request. Do not claim code works until focused staging and full mission tests run.
- Known issue: prior CI #1103 failed in modular content registry tests. Inspect the complete workflow job log before diagnosing or changing it; do not assume it is related to cutoff implementation.
- Next exact implementation task: return to OPEN #27 and develop physically constrained Super Heavy recovery energy/fuel budget and tower-relative terminal return logic using existing telemetry, without invented fuel or relaxed catch tolerances. Then update all records. Keep Starship and Saturn V moving in balanced waves; neither enters joint QA alone.
- Repository map: `simulation/` owns physics/guidance/staging; `qa/` owns Godot tests; `data/vehicles/saturn_v/` contains SA-511 research; `data/content_packs/saturn/` supplies runtime stages; `docs/DEVELOPMENT_BACKLOG.md` is the queue; `docs/AI_HANDOVER.md` is the live job sheet; `.github/workflows/android-ci.yml` runs CI.
- Ten-minute check-ins apply during an actively running session; autonomous background wake-ups after app/session closure cannot be guaranteed.

## LATEST HANDOVER — 2026-12-09, Apollo 16 engine-group sequencing implementation

- Repository: https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android; working branch: `development`. Never merge or push to `main`.
- Starting HEAD: `426d3be7da7c99e06de48cb7a989eea977c16f76`. Refresh the branch ref after this checkpoint to obtain its commit SHA.
- User instruction: implement development work that does not need runtime/device testing while AFK. Do not run Godot tests, APK export, installation or device QA in this session.
- Latest CI before this change: #1103 / 48209766740 on parent HEAD; FAILED at “Run modular content registry tests”. This is prior-commit evidence, not validation of this implementation. #27 OPEN (integrated Super Heavy catch unproven); #28 CLOSED (CI #1097 verified SA-511 thrust reconciliation); #29 OPEN (Apollo mission not validated).
- Implemented in this code checkpoint:
  - `simulation/vehicle_stage.gd`: planned cutoff engine indices are separate from failed engines, affect active engine count and persist in stage snapshots.
  - `simulation/vehicle_stack.gd`: validates/applies engine-group cutoff and appends `ENGINE_GROUP_CUTOFF` event.
  - `simulation/flight_plan.gd`: validates timed cutoff event IDs, stage IDs, mission times and engine-index arrays; Apollo 16 plan now contains S-IC and S-II centre/outboard schedules.
  - `simulation/flight_simulator.gd`: processes due plan events against the active stage, persists processed event IDs and exposes cutoff indices/count in telemetry.
  - `qa/test_vehicle_staging.gd`: regression assertions for cutoff semantics, invalid/duplicate indices, persistence and NASA schedule values. NOT RUN.
- NASA Apollo 16 event points from `data/vehicles/saturn_v/references/apollo16_sa511_reference.json`: S-IC centre cutoff 137.85 s; S-IC outboard cutoff 161.78 s; S-IC/S-II separation 163.5 s; S-II centre cutoff 461.77 s; S-II outboard cutoff 559.54 s; S-II/S-IVB separation 560.5 s. These are discrete published event points, not continuous telemetry reconstruction.
- Tests/build/APK/device validation: NOT RUN by user request. Do not claim the new code works until focused staging and full mission tests run.
- Known issue: prior CI #1103 failed in modular content registry tests. Inspect the complete workflow job log before diagnosing or changing it; do not assume it is related to cutoff implementation.
- Exact next implementation task: return to OPEN #27; develop physically constrained Super Heavy recovery energy/fuel budget and tower-relative terminal return logic using existing telemetry, without invented fuel or relaxed catch tolerances. Then update all records. Keep Starship and Saturn V moving in balanced waves; neither enters joint QA alone.
- Repository map: `simulation/` owns physics/guidance/staging; `qa/` owns Godot tests; `data/vehicles/saturn_v/` contains SA-511 research; `data/content_packs/saturn/` supplies runtime stage data; `docs/DEVELOPMENT_BACKLOG.md` is the queue; `docs/AI_HANDOVER.md` is the live job sheet; `.github/workflows/android-ci.yml` runs CI.
- Ten-minute check-ins apply during an actively running session; autonomous background wake-ups after app/session closure cannot be guaranteed.

## LATEST HANDOVER — 2026-12-09, development backlog established

- Current branch HEAD before this backlog documentation commit: [281f396](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/281f3964ea85d73efb6e9020f260df8fafb8cc71), branch `development`.
- Latest CI [#1102 / 48208335689](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48208335689) failed the modular content registry / Apollo mission assertions. The handover gate, JSON validation, project import and Flight Execution passed. Apollo report: t=157.2 s; active S-IC; propellant 0 kg; altitude 80,379.7 m; velocity 1,812.8 m/s horizontal and 1,252.7 m/s vertical; plan step 2; no S-IC separation. This is the current blocking mission failure. No Starship E2E result is available from this run.
- #28 CLOSED (S-IC thrust/Isp source reconciliation and runtime interpolation verified in CI #1097). #29 OPEN (Apollo 16 mission cannot yet reach stage separation/orbit/TLI). #27 OPEN (focused booster guidance passed earlier, integrated catch remains unproven).
- Added [docs/DEVELOPMENT_BACKLOG.md](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/blob/development/docs/DEVELOPMENT_BACKLOG.md), a sequenced implementation queue that separates development work from later validation batches. It does not waive tests or permit claims of verified behaviour. GitHub Actions may still run automatically on pushes; continue independent coding while runs are pending/blocked and record results.
- Immediate next coding task: inspect S-IC engine group/cutoff and Apollo plan-step execution; implement source-backed centre-engine cutoff event and stage transition without increasing propellant or forcing separation. Then continue balanced Starship recovery work once the Saturn mission can reach the integrated suite.
- No code, gameplay data or tests were changed in this backlog-only checkpoint. No tests were run by this documentation task. The only observed CI result is #1102 above.

## LATEST HANDOVER — 2026-12-09, CI #1101 staging assertions correction

- Parent HEAD: [1b97849](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/1b978495b01d46d5f8380d4188b7b1b964d53916), branch `development`.
- CI [#1101 / 48208043881](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48208043881): handover gate, JSON validation, project import and Flight Execution PASSED. Vehicle Staging then failed three stale Apollo plan assertions: expected 16 steps, 9,217 s coast and 10,850 m/s TLI. Current profile is 17 steps, 8,500.29 s parking coast and 10,840 m/s TLI. Updating those assertions and adding the post-TLI coast assertion. Later tests (content registry, Apollo full mission, Starship E2E, APK export) did not run in #1101.
- #28 CLOSED after CI #1097 S-IC thrust/Isp and atmosphere-interpolation checks passed.
- #29 OPEN. NASA-aligned Apollo 16 profile: S-IC separation conditions; S-II partial insertion 6,980 m/s at174,161m; parking orbit172,914m; parking coast8,500.29s; TLI10,840m/s; post-TLI coast4,796.68s to CSM/LM ejection14,355.1s. Reference dossier contains NASA timeline/propellant-use event points. Centre-engine cutoff schedule remains outstanding.
- #27 OPEN. Focused booster recovery passed #1097; integrated Starship end-to-end still not reached. Recovery diagnostics and ground-contact gating are in place.
- Next: run CI on staging assertion correction. If staging passes, inspect content registry and Apollo full-mission report, then Starship E2E. Do not weaken assertions.

## LATEST HANDOVER — 2026-12-09, CI #1100 stale assertion correction

- Parent HEAD: [803d4f7](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/803d4f76ccdef07fba195b1ce42ce657a0d9ef6d), branch `development`.
- CI [#1100 / 48207580904](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48207580904): handover gate PASSED; JSON QA configuration and project import PASSED. Flight execution test then failed only because an old assertion expected the former 10,850 m/s TLI target. The current NASA-aligned target is 10,840 m/s. The assertion is being updated to check both 10,840 m/s and prograde-transfer mode, with coast-duration assertions added. No content-registry, Apollo full mission or Starship end-to-end test ran in #1100.
- #28 remains CLOSED after CI #1097 verified the SA-511 S-IC thrust/Isp runtime and atmosphere interpolation.
- #29 remains OPEN. The Apollo 16 profile now uses the published S-IC/S-II separation altitude/speed/time constraints, S-II partial insertion at 6,980 m/s / 174,161 m, parking orbit at 172,914 m, 8,500.29 s parking coast, 10,840 m/s TLI, and 4,796.68 s post-TLI coast to CSM/LM ejection at 14,355.1 s. NASA timeline and propellant-use sources are in the reference dossier.
- #27 remains OPEN. Focused booster guidance passed CI #1097, but the integrated Starship mission has not yet run. Ground-contact failure recording is gated on active recovery; E2E trace includes throttle and dynamic braking/attitude diagnostics.
- Next: run CI on the assertion correction. If flight-execution passes, inspect the Apollo 16 mission report and then the Starship end-to-end result. Do not relax mission conditions without trajectory/mass evidence.

## LATEST HANDOVER — 2026-12-09, Apollo 16 timeline and trajectory correction

- Parent HEAD: [08a672f](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/08a672fabbaacffc36950af99c9030a8d67a0ddc), branch `development`.
- The CI run on 08a672f is superseded by this more accurate NASA-timeline update; do not treat it as acceptance evidence. The previous #1098 run failed the startup smoke test because an out-of-scope booster throttle sample was referenced. That duplicate was removed in 08a672f.
- #28 remains CLOSED: CI #1097 verified the SA-511 S-IC stage thrust/Isp runtime assertions and atmosphere interpolation.
- #29 remains OPEN. The earlier 6,500 m/s S-II partial-insertion correction addressed altitude-only staging, but the NASA Apollo 16 timeline/propellant tables revealed that the prior mission profile also misread 9,217 s as coast duration. It is TLI ignition mission elapsed time. NASA records parking-orbit insertion at 716.21 s and S-IVB second ignition at 9,216.50 s: the actual parking-orbit coast is 8,500.29 s.
- Apollo 16 reference points now digitised as discrete events (not continuous telemetry): S-IC/S-II separation command 163.5 s at 69,094 m / 2,375 m/s Earth-fixed; S-II/S-IVB separation 560.5 s at 174,161 m / 6,571 m/s Earth-fixed; parking-orbit insertion 716.21 s at 172,914 m; TLI ignition 9,216.50 s; TLI cutoff 9,558.42 s; TLI event 9,568.42 s; CSM/LM ejection from S-IVB 14,355.1 s.
- Simulator horizontal velocity is inertial. The published Earth-fixed velocities are converted using approximately 409 m/s Earth rotation at Kennedy Space Center latitude: S-IC separation target 2,784 m/s; S-II separation target 6,980 m/s. TLI target is 10,840 m/s.
- Apollo 16 plan now requires S-IC gravity-turn altitude, horizontal-speed and minimum-duration conditions; S-II partial insertion targets 6,980 m/s at 174,161 m; S-IVB circularises at 172,914 m; parking coast is 8,500.29 s; TLI targets 10,840 m/s; post-TLI coast 4,796.68 s reaches the published CSM/LM ejection event.
- S-IC/S-II planned centre-engine cutoffs are published at 137.85 s and 461.77 s respectively but are not yet modelled as independent engine cutoffs. Add this as the next vehicle-fidelity task after the mission trajectory passes; do not claim it is implemented.
- #27 remains OPEN. Focused booster guidance passed CI #1097, but integrated Starship end-to-end has not yet passed. New trace telemetry records throttle and dynamic braking/attitude values; ground-contact failure recording is gated on active recovery.
- Next: run CI on the latest commit. Inspect Apollo 16 event/step trace first. If S-IC/S-II targets fail, use stage propellant and velocity telemetry to diagnose; do not relax target tolerances. Once Saturn mission passes, run the Starship integrated catch test.

## LATEST HANDOVER — 2026-12-09, CI #1098 telemetry compile correction

- Parent HEAD: [abd5f2c](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/abd5f2c4d4f8ab6f8966b0e9f5cd1558245ea4e2), branch `development`.
- CI [#1098 / 48206207106](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48206207106) failed at startup smoke test because the newly added sample export referenced local `booster_throttle` outside its substep scope. The same throttle is already written into the sample inside the valid scope. Removed the invalid duplicate; dynamic braking telemetry fields remain.
- CI #1098 did not run any project QA, Saturn mission or Starship end-to-end tests. No validation result from that run.
- #28 is CLOSED; CI #1097 verified S-IC runtime thrust/Isp and atmosphere interpolation.
- #29 remains OPEN. CI #1097 identified premature S-II staging at 185 km with only 1.68 km/s horizontal velocity. Commit abd5f2c adds partial orbital insertion target 6.5 km/s with altitude/vertical control, S-IVB circularisation and TLI prograde mode; full mission retest awaits a successful startup compile.
- #27 remains OPEN. Focused booster guidance passed CI #1097; integrated Starship mission has not yet run. The new trace includes commanded throttle and dynamic braking/attitude fields. Ground-contact reporting is now gated on active recovery.
- Next: run CI on the current compile correction. If startup passes, inspect the Apollo 16 mission report first; then let Starship end-to-end execute.

## LATEST HANDOVER — 2026-12-09, Apollo 16 first-flight diagnosis

- Parent HEAD: [0851ffb](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/0851ffb94733cc0dba8bc9b855e9a9a874fac116), branch `development`.
- CI [#1097 / 48205461634](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48205461634) passed the handover gate and all focused tests through entry guidance. The expanded Saturn content-registry test executed and verified the S-IC thrust/Isp runtime values and atmosphere interpolation, but failed the full Apollo 16 mission assertions. Starship end-to-end did not run after the content-registry failure.
- #28 is RESOLVED: the Apollo 16 SA-511 S-IC runtime now matches the Press Kit stage thrust range (34,356,850 N lift-off; 40,576,160 N centre-engine cutoff endpoint) and 265.4/304.1 s sea-level/vacuum Isp. The generic five-engine F-1 vacuum rating 38.881905 MN remains engine-level reference. Runtime field and atmosphere-interpolation assertions passed in CI #1097.
- #29 remains OPEN. CI #1097 report: at t=279.6 s, the S-II had been separated when altitude reached 185,022 m, despite horizontal speed only 1,676.5 m/s and vertical speed 799.4 m/s. The S-IVB then failed to establish orbit; at t=759 s the vehicle was at ground level, still on plan step 8, with no orbital insertion completion, coast, restart, TLI or payload separation. Root cause: S-II plan step was altitude-only `AUTOPILOT_TARGET_ALTITUDE`, so it staged before reaching orbital velocity. The new plan uses a 6,500 m/s partial orbital-insertion target with radial/vertical control; S-IVB then completes circularisation, and TLI remains a prograde transfer.
- CI #1097 also exposed the new ground-contact detector labelling the expendable S-IC as `SUPER_HEAVY_GROUND_CONTACT_BEFORE_CATCH`. The detector is now gated on active booster recovery; Saturn expendable stages are no longer classified as Super Heavy recovery failures.
- #27 remains OPEN / NOT FIXED. Focused booster recovery guidance tests passed in #1097, but the integrated Starship end-to-end test did not run. The E2E trace now records commanded throttle, dynamic braking altitude/distances and attitude alignment error.
- Next: inspect CI on this commit once. If the Apollo mission still fails, use `SATURN_V_APOLLO16_MISSION_REPORT` and the step-transition trace to tune the S-II partial target and S-IVB circularisation. Do not relax stage/fuel limits without mass-budget evidence. Then run the integrated Starship mission and inspect the booster trace.

## LATEST HANDOVER — 2026-12-09, CI #1096 and Saturn thrust-curve correction

- Parent HEAD: [3cb08df](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/3cb08df567be4a621ddb12311ba56818152caca2), branch `development`.
- CI [#1096 / 48205084605](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48205084605) passed the handover gate and all tests through entry guidance, including the corrected booster recovery guidance regression. It failed while parsing the expanded Saturn content-registry test: GDScript could not infer `saturn_payload_active` and `saturn_mission_complete`. Neither the Apollo mission nor the Starship end-to-end mission ran. The two booleans now have explicit types.
- #27: dynamic braking/attitude alignment, stopping-speed cap and ground-contact reporting are implemented. Focused recovery tests pass; integrated mission is still unverified because the end-to-end step has not run since the harness changes.
- #28: further reading of the Apollo 16 Press Kit shows the SA-511 S-IC thrust range is 34,356,850 N at lift-off to 40,576,160 N at center engine cutoff (PDF pages labelled 139-140). NASA F-1 characteristics separately list 1,748,200 lbf nominal vacuum thrust per engine (38.881905 MN for five engines). The prior comparison was incomplete: generic F-1 vacuum rating is not the mission-specific stage CCO endpoint. This commit sets the runtime S-IC sea-level/high-altitude endpoints to the Apollo 16 stage values, keeps the nominal engine rating as reference-only, and adds a FlightBody density-interpolation probe. Sea-level/vacuum Isp remains 265.4/304.1 s.
- #29: full Apollo 16 mission execution test is present, with stage transitions, parking orbit, 9,217 s coast, S-IVB restart, TLI and payload separation assertions. It has not yet parsed/executed due the content-registry test parse failure; bool annotations are fixed in this commit.
- Next: inspect CI on this commit once. If content-registry tests pass, use `SATURN_V_APOLLO16_MISSION_REPORT` to fix the first actual mission failure. Then inspect the Starship end-to-end booster report. Keep #27/#28/#29 open until their acceptance tests pass.

## LATEST HANDOVER — 2026-12-09, end-to-end harness correction

- Parent HEAD: [a3cfd94](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/a3cfd94b02252b719b9730dd0d9ec48e9f9135ee), branch `development`.
- CI [#1094 / 48204682634](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48204682634) passed the handover gate and all focused tests, including the corrected booster recovery test, catch tower, modular content, vehicle components, aerodynamic and entry guidance. The end-to-end test script then failed to parse because GDScript could not infer the type of `early_recovery_sample`; no flight ran and APK export was skipped.
- Corrected that declaration to explicit `bool` in the current checkpoint. This is a test-harness parse fix, not a physics result.
- Parent commit a3cfd94 added the Saturn V S-IC reference-condition reconciliation and actual runtime assertions, plus a full Apollo 16 mission execution test with `SATURN_V_APOLLO16_MISSION_REPORT`. These additions are not yet validated by CI.
- #27 remains OPEN / NOT FIXED. #28 remains OPEN pending the runtime assertions. #29 remains OPEN pending the complete mission test. No device-tested result is claimed.
- Next: inspect CI on the new commit once. If content-registry QA fails, inspect the Apollo 16 report and fix the first failing flight-plan phase. If end-to-end Starship runs, inspect its booster threshold/phase/throttle/impact trace.

## LATEST HANDOVER — 2026-12-09, Saturn reference and mission execution checkpoint

- Parent commit: [1b2c074](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/1b2c07459ca906b4ef001f94b0df3a46063ef967), branch `development`.
- CI #1093 on 2605817 passed the handover gate and all checks through orbital guidance, then failed one new booster guidance test fixture. The fixture used 28 km while its own calculated braking threshold was about 25.6 km; corrected to 24 km in parent commit 1b2c074. CI #1093 did not reach end-to-end mission testing. New CI verification is pending.
- #27 remains OPEN. The dynamic braking/attitude-alignment and explicit ground-contact changes are implemented, but not yet verified in a full Starship/Super Heavy mission. Do not change catch tolerances or fuel inventory to make the test pass.
- #28 source reconciliation: NASA Apollo 16 Press Kit reports S-IC stage liftoff thrust 34,356,850 N. NASA F-1 characteristics separately report 1,522,000 lbf sea-level and 1,748,200 lbf vacuum thrust per engine, plus 265.4 s sea-level and 304.1 s vacuum Isp. The vehicle-family catalogue already carries separate S-IC sea-level 34.360 MN and vacuum 38.881905 MN values; 38.881905 MN is the five-engine vacuum rating, not liftoff thrust. The reference dossier had a mislabeled sea-level Isp and a false unresolved thrust discrepancy. This commit corrects the dossier and catalog-only manifest, and adds live-runtime assertions. #28 remains OPEN pending CI.
- #29: the 16-step Apollo 16 plan previously had plan-shape and manual staging assertions but no complete executable mission test. This commit adds a full simulator run that must prove S-IC/S-II/S-IVB separations, parking orbit, 9,217 s coast, S-IVB restart, TLI, spacecraft payload separation and final cutoff. It is NOT YET TESTED; issue #29 remains OPEN.
- Next: refresh branch HEAD and inspect CI once. If the Apollo mission test fails, use its `SATURN_V_APOLLO16_MISSION_REPORT` step-transition trace to fix the first failing phase. If #27 fails, use the new booster braking/ground-contact trace. Never mark either vehicle complete from plan definitions alone.

## LATEST CHECKPOINT — 2026-12-09, post-CI #1093

- Current code commit: [2605817](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/2605817875400309ef1f514b998ab5d8fd2e3566), branch `development`.
- CI [#1093 / 48204356187](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48204356187) passed the handover gate, project/import/startup checks, flight model, integrated execution, vehicle staging, engine/gimbal, orbital mechanics, landing guidance and orbital guidance. It failed only the new booster recovery guidance test; later jobs were skipped.
- The failed test fixture used y=28,000 m for a state whose calculated dynamic braking threshold was approximately 25,600 m. The test expected LANDING above its own calculated threshold. This is a fixture error, not evidence of an integrated-flight regression. The fixture is corrected to y=24,000 m, inside the computed braking window.
- Commit 2605817's controller and end-to-end ground-contact changes are still UNVERIFIED; CI #1093 did not reach the end-to-end mission test.
- Next: run the corrected focused test and full CI. Do not close #27 or claim a booster catch until the end-to-end assertion passes.

## LATEST REPOSITORY STATE — 2026-12-09 (active recovery fix checkpoint)

- Branch: `development`; starting HEAD for this work: [5095bab](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/5095bab5f93496be9436c0bf728619b351fd5d2c).
- Latest CI on that exact HEAD: [Android and QA Foundation #1092 / 48200707406](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48200707406), FAILED at the end-to-end mission acceptance test. The mandatory handover gate passed. Focused tests through entry guidance passed; Android APK export was skipped after the mission failure.
- CI #1092 gives a clearer #27 diagnosis: at separation (t=132.3 s), booster state was x=37,547 m, y=68,191 m, speed=1,720 m/s, propellant=400,550 kg. At t=200 s it had 112,334 kg left; at t=400 s it was at 78,331 m altitude, descending at 1,251 m/s, x=14,440 m, vx=-227 m/s, propellant=103,709 kg. By t=500 s it had contacted ground around x=-1,390 m with horizontal speed about 94 m/s and 6,965 kg propellant remaining. The ground clamp then allowed it to slide; by t=600 s propellant was zero. Thus the prior final x≈39.8 km report was post-contact ground drift, not the actual first contact point.
- Root cause established in code and trace: recovery guidance kept the booster in a zero-thrust ENTRY phase until a fixed 5 km altitude, despite a high-energy descent and a large attitude reversal to the landing burn vector. The terminal controller also targeted horizontal velocity from distance/time alone, without a stopping-speed cap. Ground contact was not surfaced as a failed recovery state, allowing post-impact sliding to obscure the actual miss. The 13-engine telemetry count also remained nonzero after propellant depletion.
- Issues remain OPEN: [#27](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/issues/27), [#28](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/issues/28), [#29](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/issues/29).
- Current code checkpoint in this commit: dynamic braking-window calculation, attitude pre-alignment before relight, stopping-distance-limited horizontal approach speed, zero active-engine count with empty tanks, explicit booster ground-contact failure state, and focused regression/trace additions. These changes are IMPLEMENTED but NOT YET AUTOMATED TESTED. Do not mark #27 fixed until the integrated tower catch and mission-completion assertions pass.
- Next: inspect CI on this commit once; if parsing/focused tests pass but the full mission still fails, use the new threshold/phase/throttle/impact trace to adjust the actual guidance physics. Do not relax catch limits or change fuel inventory without trajectory/mass-budget evidence.

## LATEST REPOSITORY STATE — 2026-12-09 01:00 UTC

- Exact current branch HEAD before this handover checkpoint: [d722b45](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/d722b450aa2e982fda93fd41f012c64941cf432b), branch development.
- Latest workflow on this exact HEAD: [CI #1091 / 48200631164](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48200631164), PENDING at last check. It includes the safe.directory fix for the handover gate. No result claimed.
- Earlier run #1090 / 48200505714 is IN PROGRESS on older commit 761b1b8 and does not include the safe.directory fix. Do not use it to validate the fix.
- Handover gate correction commit: [d722b45](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/d722b450aa2e982fda93fd41f012c64941cf432b). It adds the Actions workspace as a Git safe.directory before querying the changed-file list.
- Actual mission blocker remains [#27](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/issues/27): CI #1088 executed the mission; Ship landed, booster ended at about 39.8 km downrange at ground level with zero propellant and no catch. Issue is OPEN / NOT FIXED.
- Other unresolved issues: [#28](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/issues/28) S-IC thrust discrepancy; [#29](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/issues/29) Saturn V Apollo 16 executable mission.

# Asterion AI Development Handover

> **Mandatory entry point for every AI agent, coding assistant or developer taking over this repository.**
> Read this file, then read `AGENTS.md` and `docs/AI_INSTRUCTIONS.md` before making changes. You must keep these records current throughout your work and leave a usable handover when stopping.

## Mandatory 10-minute check-in and code handover cadence

**User requirement:** while actively working, check in at least every 10 minutes, finish a coherent code submission, commit it, then update this handover so another AI can pick up immediately. Treat this like a practical shift handover: no mystery about the task, tools/files, point reached or next operation.

At each 10-minute checkpoint:
1. Send a concise progress report: task, concrete progress, files changed, tests/results, blocker and next action.
2. Finish and commit the coherent code/test chunk reached during that interval. Keep commits small and reviewable.
3. If a change is incomplete or unsafe to call complete, label it WIP or leave it uncommitted and describe exactly what remains.
4. Update this file to the exact new HEAD and link the commit, changed files, relevant tests and CI run.
5. Append to DEVELOPMENT_LOG.md and QA_TEST_REGISTER.md as applicable.

Before stopping, perform a final checkpoint. Never say tests passed unless run. **This cadence applies during an active session only:** ChatGPT cannot guarantee autonomous wake-ups or messages after the chat/session ends or the app closes. Do not claim background monitoring is active; the committed handover bridges sessions.

## Anti-loop rule — mandatory, highest priority

**User requirement: development loops must be avoided at all costs.** This is an operational rule for every AI agent and developer, not a preference.

A development loop is any repeated action that does not produce new evidence or move the implementation forward. Examples include repeatedly polling the same completed/in-progress Actions run, re-fetching unchanged files without a specific reason, retrying the same failed command with identical inputs, re-explaining the same status, or cycling between diagnosis and status checks without a new test, code change or decision.

Required safeguards:
1. **One check per state:** inspect a branch HEAD, workflow run, job log or file once. Recheck only when a new commit/run was created, the previous operation returned an incomplete result, or a specific new question requires it. Never poll the same unchanged run repeatedly.
2. **Every tool call needs a purpose:** before calling a tool, state internally what new fact it should establish or what concrete change it should make. If it cannot establish either, do not call it.
3. **Use a bounded investigation:** define the failing behaviour, inspect the smallest relevant source/test/log set, form a testable hypothesis, then reproduce it. Do not keep expanding the search without evidence.
4. **Change the state after evidence:** once a root cause is established, make the smallest coherent fix and add/adjust a regression test. Run the narrow test first, then the relevant broader suite. Do not rerun an unchanged failing command hoping for a different result.
5. **Handle failures explicitly:** capture the exact error and classify it (code defect, test defect, environment/tool failure, or transient infrastructure). Change the relevant input or environment before retrying. If blocked, record the blocker and switch to a useful independent task rather than repeating the blocked operation.
6. **Prevent status-only cycles:** a status check is not progress. Each work cycle must produce at least one concrete outcome: verified evidence, a code/test/documentation change, a committed checkpoint, or a clearly recorded blocker plus a different next action.
7. **Detect and break repetition:** if two consecutive actions return materially identical information without changing state, stop that path immediately. Do not make a third identical call. Summarise what is known, identify the missing evidence, and choose a different diagnostic method or proceed to another useful task.
8. **Do not manufacture progress:** never claim a fix, test pass, commit, artifact or completed task unless the tool/repository result confirms it. Do not hide failures by weakening assertions or changing acceptance criteria.
9. **Leave a recoverable handover:** record the exact last action and result, what changed, what did not change, the evidence already gathered (so the next agent does not repeat it), and one precise next action.

If an agent notices it is looping, it must acknowledge the loop, stop repeating calls immediately, and resume from the last verified repository state. The next action must add new evidence or make a concrete change. This rule overrides any tendency to keep checking, retrying or narrating without progress.


## NON-NEGOTIABLE SESSION ENTRY GATE — READ LIVE FILES FIRST

At the start of EVERY new chat/session and every context reset, before any other repository tool call or code work:
1. Read the complete live AGENTS.md from the current development branch.
2. Read this entire docs/AI_HANDOVER.md from the current development branch.
3. Read the complete live docs/AI_INSTRUCTIONS.md.
4. Refresh branch HEAD, open GitHub issues and latest Actions run; inspect the active issue and its evidence.
5. Confirm the last task, unresolved issues, prior failures, fixes and exact next action are understood. If any document is unavailable or contradictory, stop and resolve the handover before coding.

Do not treat chat summaries, saved memory, earlier context windows or a previous agent's statement as a substitute for reading the live files. The repository is the source of truth. CI requires this file to be updated in every pushed commit/PR. The PR template requires an explicit read attestation. CI cannot prove semantic reading, but it blocks submissions that leave the handover untouched.

## GitHub issue lifecycle — mandatory

- Every material unresolved bug, failed acceptance criterion, research discrepancy or blocked task must have an open GitHub issue with evidence and measurable acceptance criteria.
- Search before creating issues; avoid duplicates. Keep issues open until acceptance is verified, not merely until code is written.
- Every fix must be recorded in the issue thread with root cause, fix commit link, changed files, regression test and exact CI run/result. Preserve original failures in QA history.
- Update docs/ISSUE_REGISTER.md on issue creation, status change, fix, verification or closure. The register is an index; GitHub issue threads hold full history.
- Handover must list active/blocking issue numbers and URLs, what is fixed but unverified, and what has actually been verified. Never silently drop an issue.

## CURRENT CHECKPOINT — 2026-12-09 00:58 UTC

- Repository branch: development
- Current source HEAD before this checkpoint commit: [761b1b8](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/761b1b87cae652e642162b1a5ff8e89306b7f582)
- Latest CI: [#1090 / 48200505714](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48200505714), queued on 761b1b8. It does not contain the safe.directory correction below.
- CI #1089 / [48200318550](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48200318550) FAILED at the new handover gate before tests. Exact root cause: Git inside the Godot container refused the checkout as dubious ownership (exit 128). The gate script now marks only GITHUB_WORKSPACE/PWD as a safe directory before using git diff. This is a CI environment compatibility fix, not a product test result.
- CI #1088 / [48198887650](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48198887650) executed the full end-to-end mission script but FAILED the mission completion assertion. Ship landed; booster ended at approximately [39,759 m, 0 m], propellant 0 kg, velocity approximately [0.99 m/s, 0 m/s], recovery phase TERMINAL; no catch; plan remains at BOOSTER_RECOVERY. Issue [#27](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/issues/27) contains full evidence and remains OPEN.
- Open issues: [#27](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/issues/27), [#28](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/issues/28), [#29](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/issues/29).

### Next actions
1. Validate the safe-directory gate correction in the first CI run on the new commit. Do not re-run #1089 unchanged.
2. Investigate #27 with one bounded read of booster recovery guidance, end-to-end report builder and final telemetry around boostback/terminal transition. Root cause is not yet established; do not change fuel, throttle or catch limits yet.
3. Add a regression test for the observed empty-propellant/ground-level/downrange miss once the failing transition is identified.
4. Continue Saturn V #29 in parallel; do not change S-IC thrust until #28 is resolved.

## CURRENT VERIFIED CHECKPOINT — 2026-12-09 00:52 UTC

- Repository: https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android
- Branch: development
- Current policy/handover commit: [d58c838](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/d58c83814ce7505084b2d42ee17dea52a6551718)
- Latest CI at this checkpoint: [#1089 / 48200318550](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48200318550), commit d58c838, IN PROGRESS. This run includes the new handover gate; do not claim it passed until completion.
- Most important new evidence: [CI #1088 / 48198887650](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48198887650), commit 6e849f3, FAILED in the actual end-to-end mission assertion. The test now compiled and ran. Ship touchdown succeeded, but Super Heavy did not catch; the mission remained at step 7 BOOSTER_RECOVERY.
- Final observed booster state at about simulation t=9000 s: position approximately [39,759 m, 0 m], propellant 0 kg, velocity approximately [0.99 m/s, 0 m/s], phase TERMINAL. Active engine count still reported 13 despite no propellant. Ship was landed at near-zero speed. This is a real integrated recovery failure, not a parser failure.
- GitHub issue [#27](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/issues/27) has been updated with this exact telemetry and remains OPEN / NOT FIXED.
- Other open issues: [#28](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/issues/28) Saturn V S-IC thrust discrepancy; [#29](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/issues/29) Saturn V Apollo 16 assembly and executable mission.
- Handover gate and issue lifecycle policy are implemented in [d58c838](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/d58c83814ce7505084b2d42ee17dea52a6551718): live-file session-entry rule in AGENTS/instructions/handover, CI script requires docs/AI_HANDOVER.md changed in every pushed commit/PR, and PR template requires read attestation. CI cannot prove semantic reading, but it blocks a pushed commit/PR that leaves handover untouched.

### Immediate next task — do not loop

1. Inspect CI #1089 once when complete to validate the new handover gate. If it fails, inspect its exact failing step and fix only that.
2. For issue #27, inspect the existing end-to-end report generation and booster recovery telemetry path; derive why boostback leaves ~39.8 km downrange and why propellant is exhausted before catch. Use one bounded source/test investigation, then add a targeted telemetry/regression test before altering guidance/fuel logic.
3. Keep issue #27 open until an actual catch is reported by CatchTowerRegistry and mission completion passes. Do not change tower tolerances or fabricate a catch.
4. Continue Saturn V issue #29 independently; reconcile #28 before changing S-IC thrust.

## CURRENT SESSION CHECKPOINT — 2026-12-09 00:45 UTC

**This checkpoint supersedes older session-state sections below.**

- Repository: `SelfBot2004/SpaceX-Starship-Sim-Test-Android`
- Branch: `development`
- Exact HEAD: [`6e849f3b826f71010514f3fbedecc5a5d072105a`](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/6e849f3b826f71010514f3fbedecc5a5d072105a)
- CI #1083: [run 48197270768](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48197270768) **FAILED** at Step 25, end-to-end mission test. The Godot parser error was `Cannot infer the type of "booster_max_aero_deceleration" variable` at `qa/test_mission_end_to_end.gd:65`. Steps 4–24, including booster recovery guidance, catch tower registry, vehicle catalogue, aerodynamic model and entry guidance tests, completed successfully. The end-to-end mission did not execute; no gameplay conclusion can be drawn from this failure.
- Code fix [`faf3dc2`](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/faf3dc2cd787f615a2deb0d01cdaac49b0f22474) explicitly types the booster aerodynamic-deceleration telemetry value as `float`.
- Saturn V background QA work [`10b85d8`](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/10b85d8a23abf31de93491cec244471b71f95d1b) adds assertions for the Apollo 16 flight-plan sequence, S-IC/S-II/S-IVB ignition order, three separation events, parking-orbit coast, single S-IVB restart, TLI target parameter and save/restore. Follow-up [`f76f077`](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/f76f07724c90e56d4cecb59922a094e0eaeb5028) adds the required FlightPlan preload and removes an unsupported wording claim from the test description.
- CI #1084 [run 48198522494](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48198522494) was cancelled. CI #1085 [run 48198627923](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48198627923) was queued on parent commit `10b85d8`, before the preload correction in `f76f077`; it does **not** validate the current HEAD. No confirmed test execution exists yet for `f76f077`.
- No APK export, complete booster catch, physical-device test or full Saturn V flight validation is established.

### Work completed in this checkpoint

1. Fixed the end-to-end test's static type inference error without changing its acceptance assertions.
2. Added Saturn V Apollo 16 mission-plan regression coverage to the already-run vehicle staging QA entry point. This is plan/data contract coverage, not proof of a flown Saturn V mission.
3. Preserved the existing recovery and vehicle acceptance requirements; no assertions were weakened.

### Exact next actions

1. Inspect the first CI run on or after this checkpoint commit once. Confirm whether the updated end-to-end script and Saturn V assertions parse and execute. Do not poll unchanged runs.
2. If compilation succeeds, use the new end-to-end report to diagnose booster return trajectory, propellant use and actual tower-catch eligibility. Do not infer catch success from guidance unit tests.
3. Continue Saturn V in a separate wave: verify the Apollo 16 stage/payload assembly and make the staged mission executable only after the stage graph and payload separation semantics are proven. Keep Saturn V ahead of Neutron.
4. Repair the Godot 4.4.1 Android export-template installation only after the relevant gameplay acceptance steps pass; verify an actual APK artifact.

## CURRENT SESSION CHECKPOINT — 2026-12-08

**This section supersedes the older repository snapshot, test-state and immediate-next-action sections below.** Historical entries remain for audit; refresh GitHub before relying on any older SHA or run.

- Repository: `SelfBot2004/SpaceX-Starship-Sim-Test-Android`
- Working branch: `development`
- Latest source-code HEAD before this handover commit: [`35da28d98380f391122a07cca122cb011de4db91`](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/35da28d98380f391122a07cca122cb011de4db91)
- Latest workflow: [Android and QA Foundation #1068](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48190276732), run ID `48190276732`, on source HEAD `35da28d`. The end-to-end Ship landing test **PASSED**. The workflow overall **FAILED** at Android debug APK export because Godot 4.4.1 export templates were absent from the CI container.
- No APK was produced. The export log explicitly reports missing `android_debug.apk` and `android_release.apk` templates under `/github/home/.local/share/godot/export_templates/4.4.1.stable/`.
- Ship touchdown report: landed=true; altitude=0 m; total speed=1.999948 m/s; remaining Ship propellant=0 kg; simulation time=6831.6 s. This passes the current Ship-only assertion but has effectively no fuel reserve.
- **Booster catch remains FAILED / NOT OBSERVED:** `booster_catch_seen=false`, `booster_caught=false`, `booster_catch_ready=false`; booster ended at approximately 329,610 m downrange with zero propellant. The default flight plan stopped at step 7 (`CUTOFF`) without waiting for booster catch. The current end-to-end test does not assert booster catch, so its pass must not be described as full Starship/Super Heavy mission success.
- CI #1067 [run 48189877727](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48189877727) failed before the landing-guidance fix: Ship reached ground but horizontal speed was about 3.67 m/s. #1068 passed after the landing-guidance fix.
- CI #1063–#1066 were diagnostic failures of the original end-to-end Ship landing assertion. They established that the Ship reached orbital insertion with only 79,364 kg propellant, and the deorbit controller repeatedly re-armed as orbital speed oscillated around its threshold.
- No physical Samsung Galaxy A15 test has been performed.

### Source commits in this session

- [`6906861`](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/6906861f15a2a8242ca23446a449abd59a53d903) — initial end-to-end failure telemetry.
- [`98b3cc0`](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/98b3cc03652407d0a8ea832f99ad4589fbc0de76) — mission phase/propellant transition log.
- [`d64e125`](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/d64e1254f483c75c9b9d4ddae9f75b474e8c067b) — periodic Ship/booster guidance trace.
- [`2cdde3c`](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/2cdde3c7b993c939c8fb8768d9c967a3f8bb3109) — periapsis and deorbit transition telemetry.
- [`bf8db9c`](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/bf8db9c9ebc909049312f73504a2357eb23c0f9d) — one-way deorbit completion latch and regression tests.
- [`35da28d`](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/35da28d98380f391122a07cca122cb011de4db91) — landing guidance now keeps thrust active until both vertical and horizontal touchdown speeds are safe; deorbit latch state is persisted and tested.

### Verified fixes and remaining limitations

1. **Ship deorbit guidance:** confirmed defect was repeated deorbit re-arming when horizontal orbital speed oscillated around the threshold. A latched completion state prevents additional deorbit burns after the target is first reached. The state is included in simulator save/load.
2. **Ship touchdown:** landing guidance previously cut thrust when vertical speed was safe even if horizontal speed exceeded the 2 m/s touchdown limit. Shutdown now requires both components to be within limits. CI #1068 reports Ship touchdown at 1.999948 m/s, but with zero propellant remaining; improve reserve margin later.
3. **Booster recovery:** still unresolved. At stage separation the booster has approximately 141,000 kg propellant remaining; it is exhausted early and the body finishes hundreds of kilometres downrange. The current mission plan stops after Ship cutoff and does not wait for tower catch. Do not mark booster recovery or integrated stack recovery complete.
4. **CI Android export:** workflow is missing the Godot 4.4.1 Android export templates. Add a deterministic template installation step to the workflow, verify the installed version/path, then rerun export. Do not claim APK availability until the artifact exists.

### Exact next actions — resume here

1. Read current `simulation/booster_recovery_guidance.gd`, `simulation/flight_simulator.gd`, `simulation/flight_plan.gd`, default stack data and `qa/test_booster_recovery_guidance.gd`. Diagnose why the booster burns its remaining propellant and ends ~329.6 km downrange. Trace thrust vector, phase transitions, propellant flow and tower eligibility; do not guess fuel values.
2. Make the default mission wait for the booster recovery result after Ship entry/landing and before final mission completion. The existing `BOOSTER_RECOVERY` action already waits on `booster_catch_ready`; integrate it without prematurely cutting off the booster. Extend `qa/test_mission_end_to_end.gd` to assert `booster_caught` and a valid tower catch, not merely that recovery guidance started.
3. Add focused booster regression tests, then rerun the end-to-end mission. A Ship-only touchdown pass is not a full stack pass.
4. Repair the CI export-template installation and verify a real Android APK artifact/checksum. Then plan install/performance checks on the Samsung Galaxy A15; none have been run.
5. Once the Starship/Super Heavy recovery wave is stable, continue the balanced Saturn V development wave and keep Saturn V ahead of Neutron. Preserve all approved requirements in `docs/DEVELOPMENT_PLAN.md`.

### Files changed in this session

- `qa/test_mission_end_to_end.gd` — failure telemetry, plan-step transitions and guidance traces.
- `simulation/entry_guidance.gd`, `qa/test_entry_guidance.gd` — deorbit completion latch and re-arm regression.
- `simulation/landing_guidance.gd`, `qa/test_landing_guidance.gd` — safe horizontal touchdown braking and regression.
- `simulation/flight_simulator.gd`, `qa/test_flight_execution.gd` — save/load persistence for deorbit completion state.
- This handover, development log, QA register and vehicle completion matrix — checkpoint evidence only.

## Last verified repository snapshot

- Repository: `SelfBot2004/SpaceX-Starship-Sim-Test-Android`
- Working branch: `development`
- Last repository HEAD inspected before this cadence update: `e3f9288ce08e4e45f0f914a280e98c13e206081a`. This documentation update creates a new commit; refresh HEAD afterwards.
- Latest source-code commit currently identified: `20c2bdfe9e399505b5d92a74621b9d4e69c6dde8` (8 Dec 2026, 22:37 UTC).
- Commits after the source-code commit are documentation-only handover/logging updates. No later simulation/vehicle source changes were found in the checked commit history.
- Latest workflow observed before this documentation update: [#1061](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48186845597), run ID `48186845597`, on exact HEAD `e3f9288ce08e4e45f0f914a280e98c13e206081a`; status **IN PROGRESS** at observation. Previous #1059 failed on the repeated mission assertion; #1060 was cancelled. Refresh Actions before relying on this state.
- Runs #1052–#1057 were cancelled/superseded during docs pushes. Runs #1058 and #1059 failed on the same end-to-end mission assertion and produced no APK. Run #1060 was cancelled. Run #1061 was in progress on HEAD `e3f9288`.
- Previous source validation [#1045](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48178459007) **FAILED** on source commit `20c2bdfe9e399505b5d92a74621b9d4e69c6dde8`.
- No successful APK artifact or physical Galaxy A15 device validation has been established.
- This documentation refresh creates another commit and may trigger CI asynchronously. No result for that new commit is recorded in this snapshot. **Refresh branch HEAD and latest workflow runs before continuing**; do not assume any pending/in-progress run above validates the current HEAD.

## Exact current test state

Workflow #1045, job `validate-and-export`:
- Steps 1–24 passed. These included project verification/import, startup smoke, sprite asset/manifest checks, simulation contracts, flight model, integrated flight execution, family-bound profiles, staging, engine cluster/gimbal, orbital mechanics and guidance, landing guidance, booster recovery guidance, dual catch towers, modular content registry, shared component/variant checks, aerodynamic model and entry guidance.
- Step 25, end-to-end mission, failed on: `Default mission completes ship return and safe touchdown`.
- Telemetry: active stage `starship`; altitude `156326.953125 m`; speed `7580.74267578125 m/s`; max altitude `195000.125 m`; sim time `6763.20000000707 s`; `landed=false`; `booster_separated=true`; `booster_recovery_seen=true`; `booster_catch_seen=false`; `entry_guidance_seen=true`; `orbital_guidance_seen=true`; `plan_running=true`.
- Therefore the integrated mission did not complete Ship touchdown and did not observe booster catch. The root cause is not yet established.
- Android debug APK export was skipped after the mission test failed; artifact upload found no APK/checksum. Do not claim a build artifact exists.
- Full detail and evidence URL are in `docs/QA_TEST_REGISTER.md`.

## Current project direction and non-negotiable priorities

- Android-first Godot 4.x Asterion launch/flight simulator.
- `docs/DEVELOPMENT_PLAN.md` governs approved scope; read it before implementation.
- Develop Starship/Super Heavy and Saturn V in balanced, tiered waves so both reach meaningful completion and QA together. Do not silently abandon one.
- Saturn V is the first historic test vehicle before Neutron is advanced as a completed vehicle.
- Reuse components only when geometry, dimensions and engineering role genuinely match. Variants inherit shared base assemblies plus explicit, evidence-backed patches.
- Autopilot must be fully optional/toggleable; manual flight must remain viable.
- Recovery must be vehicle-specific and modular. Implement accurate parachute systems only for vehicles that actually use them; also support tower catch, powered landing, runway recovery, splashdown and other applicable methods. Record canopy count/geometry, staged deployment, reefing, deployment envelope, opening loads, drift and terminal landing mode from traceable sources. Starship/Super Heavy recovery is distinct from Apollo Command Module parachute recovery.
- Saturn V is an expendable launch vehicle, not a parachute-recovered vehicle. Apollo CM parachutes apply to the spacecraft payload/recovery phase, not the Saturn V rocket.
- Preserve legal/free asset policy, attribution and AI-use disclosure. No SpaceX logo or implied endorsement.
- Keep changes on `development` or an explicitly approved child branch. Do not merge to `main`, delete branches or rewrite history without explicit approval.


## User-approved product scope reconciliation — 2026-12-08

These decisions were explicitly confirmed by the user after auditing prior chats. They supersede conflicting earlier planning statements:

- **Four persistent Worlds:** four independent persistent Earth-based sandbox saves in V1; no career or replay mode implied.
- **Launch locations:** retain the full researched location catalogue and release sites in phases. Starbase is the initial playable location.
- **Camera/rendering:** strict 2D simulation, 2D camera and separate 2D orbital/trajectory map. Preserve the existing sprite-based 2.5D visual depth cues; no 3D scene, mesh, camera, physics or 360-degree free camera.
- **Weather:** advanced dynamic weather is a V1 requirement. Build a bounded 2D weather/atmosphere model (wind/gusts, changing atmospheric and visibility conditions, moving cloud/weather layers, launch/recovery constraints) that affects relevant flight physics. Full CFD, real-time fluid oceans and volumetric 3D clouds are not implied.
- Android is portrait-only at 720×1280, ARM64; retain stable 30 FPS as the acceptance floor and 60 FPS as the optimisation target.
- Ten priority research families: Saturn V, Falcon 9, Falcon Heavy, Titan II GLV, Soyuz, N1, New Glenn, New Shepard, Neutron and Electron. This is not the full catalogue limit.
- Audit historical claims of 41 variants / 67 profiles against actual repository data and runtime registration before treating the counts as facts.
- Vehicle dossiers must source dimensions, mass, propellant, engines, performance, staging, mission/recovery and historical data. Classify each datum by evidence quality; digitise reliable historical telemetry without inventing gaps.
- Preserve variant-specific flight profiles, fully toggleable autopilot/manual handoff, engine state/failure modelling, shared physics for planner and live flight, and vehicle-appropriate mission phases.
- Four-World persistence covers World state, vehicle designs, mission/scenario state and flight telemetry/history.
- Track loading/main menu, Vehicle Hangar, Launch Sites, Flight Plans and Settings. Preserve Asterion colours graphite #10151B, titanium #E7EBEF and industrial grey #65717D; no company logos or implied endorsement.
- Add a three-minute core regression sweep and five-minute performance soak as supplementary QA; keep the 40–80 full-flight campaign and ten physical Galaxy A15 tests as separate acceptance gates.

The full reconciled specification is in docs/DEVELOPMENT_PLAN.md. All newly recorded requirements are scope only until implemented and evidenced; do not promote them to IMPLEMENTED or TESTED based on this documentation update.

## Current known development state

Treat these as documented/code/test evidence, not blanket proof of vehicle completion.

### Foundations and focused test coverage
- Godot Android application shell and arm64 debug export configuration.
- 2D SI-unit simulation architecture and flight simulation/control subsystems.
- Modular content registry, base Starship/Super Heavy pack and launch-site selection.
- Dual Starbase tower registry and initial catch-envelope logic.
- Family-bound flight-profile catalogue with reference-only gating for unimplemented families.
- Saturn V / Apollo 16 data and runtime assembly work, including three launch stages, payload representation, staging and a TLI-oriented flight plan.
- Starship/Super Heavy generation-specific catalogue/runtime baselines and paired stack configurations.
- CI #1045 focused tests for staging, propulsion, orbital/entry/landing guidance, booster recovery guidance, catch towers, modular content and shared component/variant contracts passed.
- Prior conversation records report a Godot Prototype Validation pass and saved work on variant-specific flight-plan/autopilot compatibility, Starship bellyflop/landing, Saturn V Apollo ascent/staging telemetry, Falcon 9 recovery, New Shepard booster/capsule recovery and Electron parachute/aerial recovery. Treat those as historical reported progress only; refresh current files and verify before promoting to tested/complete.

### Not established as complete
- End-to-end Starship mission and recovery reliability (current CI mission fails).
- Actual Super Heavy tower catch in integrated mission.
- Full Saturn V mission validation and later Apollo spacecraft mission phases.
- Complete vehicle-specific parachute/recovery subsystem and per-vehicle sourced numerical data.
- Full 40–80 complete-flight campaign with telemetry/evidence.
- Ten-test physical Galaxy A15 acceptance suite.
- Successful final Android export, install and device performance validation.
- Release readiness.

## Immediate next actions — do these in order

1. **Refresh GitHub first:** read actual `development` HEAD, latest Actions runs and any active job results. Documentation commits have triggered/cancelled several workflows; only the newest run for the newest commit is relevant to current CI status.
2. Inspect `qa/test_mission_end_to_end.gd`, the default mission flight plan, `simulation/flight_simulator.gd`, entry/landing guidance and booster recovery/catch integration. Reproduce the failing assertion from #1045 and identify the real root cause.
3. Fix the mission integration so Ship return/touchdown and booster catch complete as intended. Add targeted regression coverage; do not weaken the end-to-end assertion or fake success.
4. Run the focused failing test, related landing/recovery tests, then the full CI workflow. Record all run IDs, outcomes, exact logs and APK export result in `docs/QA_TEST_REGISTER.md`.
5. Continue the next balanced Starship + Saturn V development wave. Validate Saturn V ascent, staging, orbit/restart and TLI while Starship mission/recovery is being repaired. Keep Neutron behind Saturn V in completion priority.
6. Design/implement the shared data-driven recovery contract. Research exact parachute specifications from authoritative sources before setting vehicle-specific numerical values. Add dedicated recovery tests and then full mission tests.
7. Implement and validate four-World persistence, phased location catalogue, strict 2D presentation and advanced dynamic weather in small tested slices after the current mission failure is diagnosed. Add regression coverage for weather effects and independent World save/load.
8. Update `docs/DEVELOPMENT_LOG.md`, `docs/QA_TEST_REGISTER.md`, `docs/VEHICLE_COMPLETION_MATRIX.md` and this handover after each meaningful wave and before stopping.

## Where to record work

- `AGENTS.md`: repository-wide mandatory rules for every agent.
- `docs/AI_INSTRUCTIONS.md`: detailed start/work/stop procedure and mandatory logging.
- `docs/AI_HANDOVER.md`: concise current checkpoint and exact next actions.
- `docs/DEVELOPMENT_LOG.md`: append-only chronological record.
- `docs/QA_TEST_REGISTER.md`: append-only test/build/CI/device results.
- `docs/VEHICLE_COMPLETION_MATRIX.md`: per-family/per-variant and subsystem status.
- `docs/DEVELOPMENT_PLAN.md`: approved scope, architecture and phases.

## Handover update rule

At the end of every meaningful development wave, update the handover and relevant registers in the same work session. Before stopping, record exact branch/commit, files changed, what works, what failed, tests actually run, unresolved issues and the next concrete action. Never leave the next AI to infer whether an operation succeeded.


## Active job sheet — exact next task and source map

### Current job

- **Active wave:** diagnose and repair the integrated default Starship/Super Heavy end-to-end mission.
- **Status:** BLOCKED / IN PROGRESS. The end-to-end test repeatedly fails; root cause has not been proven.
- **Last source-code commit identified:** [20c2bdfe9e399505b5d92a74621b9d4e69c6dde8](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/20c2bdfe9e399505b5d92a74621b9d4e69c6dde8). Later commits were documentation-only at last inspection; verify current history before assuming this remains true.
- **Failing acceptance test:** [qa/test_mission_end_to_end.gd](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/blob/development/qa/test_mission_end_to_end.gd).
- **Primary runtime files:** [flight_simulator.gd](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/blob/development/simulation/flight_simulator.gd), [flight_plan.gd](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/blob/development/simulation/flight_plan.gd), [flight_state.gd](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/blob/development/simulation/flight_state.gd), [entry_guidance.gd](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/blob/development/simulation/entry_guidance.gd), [landing_guidance.gd](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/blob/development/simulation/landing_guidance.gd), [booster_recovery_guidance.gd](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/blob/development/simulation/booster_recovery_guidance.gd), [catch_tower_registry.gd](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/blob/development/simulation/catch_tower_registry.gd).
- **Focused tests:** [flight execution](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/blob/development/qa/test_flight_execution.gd), [entry guidance](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/blob/development/qa/test_entry_guidance.gd), [landing guidance](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/blob/development/qa/test_landing_guidance.gd), [booster recovery](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/blob/development/qa/test_booster_recovery_guidance.gd), [catch tower registry](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/blob/development/qa/test_catch_tower_registry.gd), [vehicle staging](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/blob/development/qa/test_vehicle_staging.gd), [orbital guidance](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/blob/development/qa/test_orbital_guidance.gd).
- **CI history:** [#1045](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48178459007), [#1058](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48184394359), [#1059](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48186346329) failed at `Default mission completes ship return and safe touchdown`. [#1061](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48186845597) was running on the last observed HEAD; check its final result and the newest run first.
- **Observed failure telemetry:** active stage `starship`; altitude `156326.953125 m`; speed `7580.74267578125 m/s`; maximum altitude `195000.125 m`; simulation time `6763.20000000707 s`; `landed=false`; `booster_separated=true`; `booster_recovery_seen=true`; `booster_catch_seen=false`; `entry_guidance_seen=true`; `orbital_guidance_seen=true`; `plan_running=true`. This is symptom evidence, not a diagnosis.
- **Do not:** weaken/remove the assertion, fake landing/catch flags, treat recovery-guidance tests as proof of integrated catch, or count unit tests as full flights.

### Exact next actions

1. Refresh development HEAD, newest Actions runs and active job logs. Confirm #1061 result and whether a newer run exists.
2. Read the complete failing test and default mission/profile data. Trace Ship state transitions from orbit through deorbit, entry and landing; separately trace booster recovery and catch eligibility/contact.
3. Reproduce the failure and capture intermediate state transitions. Establish whether Ship and booster symptoms share a cause or are independent.
4. Add targeted regression test(s), fix the proven cause, run focused tests and then full CI.
5. Commit each coherent code/test chunk and check in with the user at least every 10 minutes; refresh this job sheet at each checkpoint.
6. Then continue balanced Starship/Super Heavy and Saturn V tiered development. Saturn V remains the first historic vehicle ahead of Neutron.

### Repository structure — quick navigation

Repository: [GitHub](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android) · [development branch](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/tree/development) · [full tree](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/tree/development).

```text
AGENTS.md                         Mandatory repository-wide agent rules
README.md                         Project overview and links
project.godot                     Godot project configuration
export_presets.cfg                Android/export presets
app/                              Bootstrap, diagnostics, flight-view integration
  bootstrap.gd                    Application startup
  flight_view.gd                  Flight screen integration
  vehicle_sprite_layer.gd         Sprite presentation
scenes/main.tscn                  Main scene
simulation/                       Physics, guidance, state and vehicle systems
  flight_simulator.gd             Integrated simulation loop
  flight_model.gd                 Flight dynamics
  flight_state.gd                 Runtime state
  flight_plan.gd                  Flight-plan execution
  entry_guidance.gd               Atmospheric entry
  landing_guidance.gd             Ship landing
  booster_recovery_guidance.gd     Booster recovery
  catch_tower_registry.gd         Tower catch registry/eligibility
  orbital_guidance.gd             Orbital guidance
  vehicle_catalog.gd              Vehicle catalogue/runtime assembly
  content_registry.gd             Modular content registry
data/                             JSON catalogues, profiles, schemas and packs
  vehicles/                       Per-family vehicle directories
  content_packs/base/             Base vehicle/content pack
  content_packs/saturn/           Saturn pack
  flight_profiles/                Flight and mission profiles
  engines/                         Engine configuration/reference data
  facilities/                      Launch complex/location data
  recovery/                        Recovery profiles
  schemas/                          Data contracts and validation
assets/                           Sprite, visual and branding assets
qa/                               Godot QA tests and runners
  test_mission_end_to_end.gd      Current failing integrated acceptance test
  test_*_guidance.gd              Focused guidance/recovery tests
  flight_campaign_matrix.json     Full-flight campaign definitions
  DEVICE_ACCEPTANCE.md            Physical Android acceptance plan
android/                          Android build/export notes
docs/                             Product plan, research and status records
  DEVELOPMENT_PLAN.md             Approved scope and phases
  AI_HANDOVER.md                  Live operational job sheet
  AI_INSTRUCTIONS.md              AI workflow rules
  DEVELOPMENT_LOG.md              Append-only work history
  QA_TEST_REGISTER.md             Test/build/CI evidence
  VEHICLE_COMPLETION_MATRIX.md    Vehicle/subsystem status
  research/                       Technical studies and sources
.github/                          GitHub Actions workflows
```

Useful docs: [development plan](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/blob/development/docs/DEVELOPMENT_PLAN.md) · [AI instructions](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/blob/development/docs/AI_INSTRUCTIONS.md) · [development log](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/blob/development/docs/DEVELOPMENT_LOG.md) · [QA register](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/blob/development/docs/QA_TEST_REGISTER.md) · [vehicle matrix](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/blob/development/docs/VEHICLE_COMPLETION_MATRIX.md) · [research archive index](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/blob/development/docs/RESEARCH_ARCHIVE_INDEX.md).

### State after this documentation task

- The code task was not advanced in this documentation-only update. Start with the integrated mission failure diagnosis above.
- No gameplay source or tests were changed; no tests were run in this update.
- Last observed CI was #1061 IN PROGRESS on starting HEAD. Refresh status.
- First user check-in is due no later than 10 minutes after active work begins, then every 10 minutes.


## ISSUE TRACKING SNAPSHOT — 2026-12-09

- OPEN #27 — https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/issues/27 — Super Heavy end-to-end return and tower catch remain unproven.
- OPEN #28 — https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/issues/28 — Saturn V SA-511 S-IC thrust reference discrepancy remains unresolved; no runtime value changed.
- OPEN #29 — https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/issues/29 — Saturn V Apollo 16 stage assembly and executable mission remain unvalidated.
- Historical parser issue in qa/test_mission_end_to_end.gd fixed in faf3dc2; awaiting successful end-to-end CI verification.
- Historical FlightSimulator telemetry indentation issue fixed in c2d8cd1; later CI passed earlier script-loading/focused tests, but integrated mission acceptance remains unresolved.
