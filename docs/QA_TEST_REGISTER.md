# Asterion QA Test Register

This is the durable register of executed test/build/CI/device results. **Append results; never delete a failure after a later fix.** Link to raw GitHub Actions runs and commits wherever possible.

## Latest observed checkpoint before final handover checkpoint — 2026-12-08 23:26 UTC

| Field | Value |
|---|---|
| Branch | `development` |
| Last source-code commit in current history | `20c2bdfe9e399505b5d92a74621b9d4e69c6dde8` |
| Current documentation HEAD before this refresh | `649cbc5f422790d9cb7ed16492ccda3bd5dbde5d` |
| Latest observed workflow | Android and QA Foundation #1060 |
| Run ID | `48186688078` |
| Result at observation | **QUEUED** |
| Run URL | https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48186688078 |
| Previous source validation | #1045, ID `48178459007`, **FAILED** |
| Physical Galaxy A15 test | Not established |
| Successful APK artifact | Not established |

Runs #1046–#1057 were cancelled/superseded during successive documentation commits. Run #1058 failed on the end-to-end mission assertion (details below). Run #1059 subsequently completed with failure on the same end-to-end Ship touchdown assertion. Run #1060 was QUEUED on the latest documentation HEAD at the time of this checkpoint. This correction may trigger another workflow run; always query GitHub for the actual latest state.

## 2026-12-08 — Android and QA Foundation #1058 — FAIL

- Branch: development
- Commit SHA: 188b3ca898c078fb831debf6ddff537d6bfc5a78
- Workflow: Android and QA Foundation
- Run ID: 48184394359
- Run URL: https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48184394359
- Job: validate-and-export, job ID 147895515874
- Result: FAILED at Run end-to-end mission test.
- Exact failing assertion: Default mission completes ship return and safe touchdown.
- Diagnostic report: active stage starship; altitude 156326.953125 m; speed 7580.74267578125 m/s; maximum altitude 195000.125 m; simulation time 6763.20000000707 s; landed=false; booster_separated=true; booster_recovery_seen=true; booster_catch_seen=false; entry_guidance_seen=true; orbital_guidance_seen=true; plan_running=true.
- The report matches the earlier #1045 end-to-end failure. Root cause remains unproven; do not infer a diagnosis from matching telemetry alone.
- Android APK artifact upload found no build/android/*.apk or checksum files. No APK artifact was produced.
- This is a failure on the documentation-only starting HEAD, not evidence that the newly reconciled scope has been implemented or tested.
- Follow-up: inspect the end-to-end mission test, default plan, simulator, Ship entry/landing and booster recovery/catch integration; reproduce and fix the root cause without weakening acceptance criteria.

## 2026-12-08 — Android and QA Foundation #1059 — FAIL

- Branch: development
- Commit SHA: 75baadebbc382d5d3fcd0005dbac315538f2b381
- Run ID: 48186346329
- Run URL: https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48186346329
- Job: validate-and-export, job ID 147902280863
- Result: FAILED at Run end-to-end mission test.
- Exact failing assertion: Default mission completes ship return and safe touchdown.
- Diagnostic report: active stage starship; altitude 156326.953125 m; speed 7580.74267578125 m/s; maximum altitude 195000.125 m; simulation time 6763.20000000707 s; landed=false; booster_separated=true; booster_recovery_seen=true; booster_catch_seen=false; entry_guidance_seen=true; orbital_guidance_seen=true; plan_running=true.
- This reproduces the #1045 and #1058 failure telemetry. Root cause remains unknown; do not weaken the assertion.
- No Android APK/checksum artifact was produced. Export did not complete after the mission failure.

## Documentation-only scope reconciliation — 2026-12-08

- Starting branch/commit: development / 188b3ca898c078fb831debf6ddff537d6bfc5a78.
- Updated product requirements: four persistent Earth-based Worlds; full launch-location catalogue with phased releases; strict 2D camera/rendering and 2D orbital map; advanced dynamic weather in V1; portrait-only 720×1280 ARM64 Android target; vehicle data provenance and telemetry digitisation; supplementary three-minute regression and five-minute performance checks.
- Tests/builds executed for this documentation update: none. Do not count pre-existing #1058 as validation of this commit.
- No simulation source, test code or APK was changed/created by this documentation-only update.
- Check the next workflow run for the resulting commit separately and append its actual outcome here.

## Detailed historical result — Android and QA Foundation #1045

- Commit: `20c2bdfe9e399505b5d92a74621b9d4e69c6dde8`
- Run ID: `48178459007`
- Result: **FAILED**
- Run: https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48178459007
- Failed job: `validate-and-export`, job ID `147874689314`.
- Steps 1–24 completed successfully, including project verification/import, startup smoke test, sprite import/manifest, simulation contracts, flight model, integrated flight execution, family-bound profiles, staging, engine cluster/gimbal, orbital mechanics/guidance, landing guidance, booster recovery guidance, dual catch towers, modular content registry, shared vehicle/variant tests, aerodynamic model and entry guidance.
- Step 25, `Run end-to-end mission test`, **FAILED**. The exact failing assertion was: `Default mission completes ship return and safe touchdown`.
- Diagnostic report: `active_stage=starship`; altitude `156326.953125 m`; speed `7580.74267578125 m/s`; maximum altitude `195000.125 m`; simulation time `6763.20000000707 s`; `landed=false`; `booster_separated=true`; `booster_recovery_seen=true`; `booster_catch_seen=false`; `entry_guidance_seen=true`; `orbital_guidance_seen=true`; `plan_running=true`.
- This proves the tested mission did not complete safe Ship touchdown and did not observe a booster catch. It does **not** by itself identify the root cause.
- Step 26, `Export Android debug APK`, was **SKIPPED** because the end-to-end mission step failed.
- Artifact upload step found no APK or checksum files; no APK artifact was produced.
- Next action: inspect the current source/test/flight-plan integration and reproduce the assertion; fix the root cause without weakening the acceptance test, then rerun the focused test and full workflow.

## Test evidence rules

- Record every actual CI workflow run, including cancelled, skipped and failed runs when relevant to the current task.
- Record focused local tests and full-suite tests separately.
- A test being present in the repository does not mean it has been executed.
- A green CI workflow does not prove an Android device test.
- APK export does not prove installation or gameplay.
- Unit/integration tests do not count toward the 40–80 complete-flight campaign.
- The 15 specialist AI review personas are not human testers.
- Device acceptance must include exact device/Android version, APK SHA, test-by-test outcomes, frame time, memory, thermal observations and logs.

## Append-only result template

### YYYY-MM-DD — [suite/test] — [PASS / PARTIAL / FAIL / BLOCKED / CANCELLED]
- Branch:
- Commit SHA:
- Workflow / command:
- Run ID and URL:
- Test scope:
- Result:
- Failed step/assertion:
- Relevant log excerpt:
- Artifacts:
- Follow-up / regression test:
- Verified by / notes:

## 2026-12-08 — Documentation clarification: 2D camera and sprite depth cues

- Starting branch/commit: development / 75baadebbc382d5d3fcd0005dbac315538f2b381.
- Clarified the approved camera decision: strict 2D simulation, 2D camera and 2D orbital map remain; existing sprite-based 2.5D visual depth cues are retained. No 3D scenes/meshes/cameras/physics or 360-degree free camera.
- Reconciled old plan bullets so four persistent Worlds and advanced dynamic weather are V1 requirements, while Starbase remains the first playable location and other catalogue locations are phased.
- Tests/builds executed for this documentation clarification: none. Run #1059 was still in progress on the parent documentation commit when observed; it does not validate this correction commit.

## 2026-12-08 — Final documentation checkpoint

- Starting branch/HEAD: development / 649cbc5f422790d9cb7ed16492ccda3bd5dbde5d.
- This update records #1059 as a failure and #1060 as queued at observation. No gameplay source or tests changed. No tests/builds were run for this documentation-only checkpoint.


## 2026-12-08 — Documentation-only handover cadence update

- Starting branch/commit: development / e3f9288ce08e4e45f0f914a280e98c13e206081a.
- Change: added 10-minute active-session check-in and coherent code-submission cadence; expanded handover with direct source/test/CI links and repository map.
- Tests/builds executed: none. No gameplay source or tests changed.
- Latest observed workflow before this docs commit: #1061, run ID 48186845597, status IN PROGRESS on starting HEAD. This does not validate the new documentation commit; refresh the newest run after commit.
- No APK artifact or physical-device test was produced by this documentation-only change.

## 2026-12-08 — Android and QA Foundation #1063–#1067 — DIAGNOSTIC FAILURES

- Runs: [#1063](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48188118347), [#1064](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48188466782), [#1065](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48188863131), [#1066](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48189578504), [#1067](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48189877727).
- All five runs failed the Ship safe-touchdown assertion. Added telemetry progressively to capture remaining propellant, plan-step transitions, orbital periapsis, guidance phase, attitude and booster trajectory.
- The transition report showed Ship propellant fell from 1,200,000 kg at separation to 79,364 kg at orbital insertion completion. Further traces showed the deorbit controller repeatedly re-armed after reaching its speed target, consuming propellant and preventing a stable entry trajectory.
- Commit `bf8db9c` added a latched deorbit completion state. #1067 then reached ground but failed the safe-touchdown assertion at approximately 3.67 m/s horizontal speed. This exposed a second defect: landing guidance shut down based only on vertical speed.

## 2026-12-08 — Android and QA Foundation #1068 — SHIP TOUCHDOWN PASS / ANDROID EXPORT FAIL

- Branch: `development`
- Source commit: `35da28d98380f391122a07cca122cb011de4db91`
- Run ID: `48190276732`
- Run URL: https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48190276732
- Result: end-to-end Ship landing step **PASSED**; overall workflow **FAILED** at Android debug APK export.
- Focused landing guidance, entry guidance, flight execution and prior foundation steps passed in this run.
- Mission report: `landed=true`; altitude `0 m`; total speed `1.99994826316833 m/s`; Ship propellant remaining `0 kg`; simulation time `6831.6 s`; `plan_running=false`.
- **Booster recovery did not pass:** `booster_catch_seen=false`; `booster_caught=false`; `booster_catch_ready=false`; booster ended at `329609.90625 m` downrange with zero propellant. The current test checks that booster recovery guidance starts but does not assert tower catch. The plan ends at `CUTOFF` without waiting for catch. This is not full Starship/Super Heavy recovery acceptance.
- Android export failed because Godot 4.4.1 export templates were absent: expected `/github/home/.local/share/godot/export_templates/4.4.1.stable/android_debug.apk` and `android_release.apk`. No APK or checksum artifact was produced.
- Physical Galaxy A15 validation: not run.
- Follow-up: make the flight plan wait for actual booster catch, add an end-to-end catch assertion, diagnose booster trajectory/propellant use, and install the correct Godot export templates in CI.



## 2026-12-09 — Android and QA Foundation #1083 — END-TO-END TEST SCRIPT PARSE FAILURE

- Branch: `development`; source commit: `c2d8cd1f76dde5d5ab99889e39453882d4538ffc`.
- Run: [#1083 / 48197270768](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48197270768).
- Steps 4–24 passed, including project verification/import, startup, assets, simulation contracts, flight model, integrated execution, family profiles, staging, propulsion/gimbal, orbital mechanics/guidance, landing guidance, booster guidance, catch towers, content registry, shared vehicle components, aerodynamics and entry guidance.
- Step 25 failed before executing the end-to-end mission: Godot parse error at `qa/test_mission_end_to_end.gd:65`, unable to infer the type of `booster_max_aero_deceleration`. APK export was skipped. This is a test-script compile failure, not a reproduced flight failure.
- Follow-up code fix: [`faf3dc2`](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/faf3dc2cd787f615a2deb0d01cdaac49b0f22474) adds an explicit float type. Saturn V plan assertions were then added in `qa/test_vehicle_staging.gd` in `10b85d8`, and the missing FlightPlan preload was corrected in `f76f077`.
- Run #1084 (`48198522494`) cancelled. Run #1085 (`48198627923`) queued on intermediate `10b85d8`, before the preload correction. No run has yet confirmed current HEAD `f76f077`; no tests are claimed passed for these changes.

## 2026-12-09 — Saturn V Apollo 16 plan QA added — NOT YET VALIDATED

- Added focused assertions to the existing vehicle-staging test for the Apollo 16 plan identity, sixteen-step sequence, three stage ignition commands, three separation events, S-IVB cutoff/restart, parking-orbit coast, TLI target-speed parameter and serialization round-trip.
- This validates the authored mission-plan contract only. It does not prove stage mass/propulsion performance, actual parking orbit, TLI execution or Apollo spacecraft separation in simulation.
- Code commits: `10b85d8` and correction `f76f077`.
- Automated result: NOT RUN / NOT YET VALIDATED at this checkpoint.


## 2026-12-09 — Issue lifecycle and session-entry gate

- GitHub #27: integrated Super Heavy return/tower catch unresolved; end-to-end acceptance awaits successful execution and actual catch evidence. Parser defect fixed in faf3dc2; this does not close the gameplay blocker.
- GitHub #28: S-IC thrust source-condition discrepancy unresolved; no runtime value changed.
- GitHub #29: Saturn V Apollo 16 stage/mission implementation and test coverage remain unvalidated by a successful current-HEAD CI run.
- Historical fixes: c2d8cd1 corrected simulator telemetry indentation; faf3dc2 corrected end-to-end test type inference. Preserve original failure history; no passing result is inferred.
- Session-start handover gate and issue tracking policy added. No gameplay test was executed by this policy change.


## 2026-12-09 — CI #1088 end-to-end mission executed and failed

- Run: [#1088 / 48198887650](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48198887650); commit 6e849f3; result FAILED.
- The end-to-end script compiled and executed. Final acceptance assertion failed: default mission requires both Ship touchdown and Super Heavy catch before completion.
- Report: Ship landed true; mission_complete false; plan still running at step 7 BOOSTER_RECOVERY; booster catch false. Booster at approximately [39,759 m, 0 m], propellant 0 kg, velocity approximately [0.99 m/s, 0 m/s], phase TERMINAL, engine count 13. This indicates it reached ground about 39.8 km from catch towers after propellant depletion; root cause not yet proven.
- Issue #27 updated with telemetry. No fix applied yet. Keep failure history and issue open.
- CI #1089 / run 48200318550 on d58c838 was IN PROGRESS at checkpoint; it is the first run to include the new mandatory handover gate.


## 2026-12-09 — CI #1089 handover gate environment failure

- Run [#1089 / 48200318550](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48200318550), commit d58c838: FAILED at the handover gate before project tests. Error: `fatal: detected dubious ownership in repository` (exit 128).
- Root cause: Git safe.directory ownership check in the Godot container. Gate script updated to add the current workspace as safe before git diff. This correction has not yet been validated by CI.
- Run #1090 / 48200505714 was queued on commit 761b1b8 and does not contain the correction.


## 2026-12-09 — Handover gate safe-directory fix pending validation

- Fix commit: d722b450aa2e982fda93fd41f012c64941cf432b.
- Validation run: [#1091 / 48200631164](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48200631164), PENDING at checkpoint. No pass claimed.
- CI #1090 is stale relative to the fix and must not be used as validation.


## 2026-12-09 — CI #1092 exact recovery failure trace

- Run: [Android and QA Foundation #1092 / 48200707406](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48200707406), commit `5095bab5f93496be9436c0bf728619b351fd5d2c`, result FAILED.
- Mandatory AI handover gate PASSED. Project verification, JSON configuration, import, startup, sprite/manifest, simulation contract, flight model, integrated execution, family profiles, staging, propulsion/gimbal, orbital mechanics/guidance, landing guidance, booster recovery guidance, catch tower, modular content, shared component/variant, aerodynamic and entry-guidance steps passed.
- End-to-end mission executed and failed Super Heavy tower catch / mission completion. Android debug APK export was skipped; no APK artifact was produced.
- Trace: separation t=132.3 s, x=37,546.9 m, y=68,191 m, speed=1,720.17 m/s, propellant=400,550.1 kg. At t=200.1 s propellant=112,333.7 kg; t=300.1 s=109,697.2 kg; t=400.1 s altitude=78,330.9 m, velocity=[-227.0,-1,250.9] m/s, propellant=103,709.5 kg; t=500.1 s ground contact near x=-1,389.6 m, horizontal speed=94.1 m/s, propellant=6,964.6 kg; t=600.1 s propellant=0 kg. The later x≈39.8 km value was ground drift after contact.
- New source diagnosis: fixed 5 km landing-burn activation and unbounded horizontal target velocity; no ground-contact failure state. New dynamic-braking correction and regression instrumentation are committed in the current checkpoint but NOT YET TESTED. Preserve this run as the pre-fix failure.


## CI #1093 — dynamic-braking test fixture

- Run [#1093 / 48204356187](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48204356187), commit `2605817875400309ef1f514b998ab5d8fd2e3566`: handover gate PASSED; all checks through orbital guidance PASSED; booster recovery guidance test FAILED one assertion; subsequent checks skipped.
- The failing input altitude (28 km) was above the controller's calculated landing threshold (~25.6 km). The test expected LANDING too early. Fixture corrected to 24 km; rerun pending. This run does not validate the integrated booster recovery.


## 2026-12-09 — Saturn V runtime-condition and Apollo 16 executable mission tests added

- S-IC runtime assertions now verify sea-level thrust 34.360 MN, vacuum thrust 38.881905 MN, sea-level Isp 265.4 s and vacuum Isp 304.1 s on the configured VehicleStage.
- New full Apollo 16 mission execution test checks S-IC/S-II/S-IVB separation, parking orbit, 9,217 s coast, S-IVB restart, TLI, spacecraft payload separation and final cutoff. The test emits `SATURN_V_APOLLO16_MISSION_REPORT` containing stage-transition trace and failure reason.
- Tests are added but NOT YET AUTOMATED TESTED. Issues #28 and #29 remain OPEN until the CI run passes.


## CI #1094 — end-to-end test harness parse failure

- Run [#1094 / 48204682634](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48204682634): handover gate PASSED; all focused tests through entry guidance PASSED, including booster recovery guidance.
- End-to-end script failed to parse: `Cannot infer the type of "early_recovery_sample"`. The flight simulation did not run; Android APK export was skipped.
- Corrected declaration to explicit `bool`. CI rerun pending. No integrated recovery result from this run.


## CI #1096 — expanded Saturn content-registry test parser failure

- Run [#1096 / 48205084605](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48205084605): handover gate PASSED; focused tests through entry guidance PASSED, including booster recovery guidance.
- Modular content-registry test failed to parse because GDScript could not infer types for `saturn_payload_active` and `saturn_mission_complete`. Neither Apollo 16 mission test nor Starship end-to-end test executed.
- Explicit bool annotations added. The S-IC thrust test now verifies Apollo 16 liftoff/CCO stage endpoints and actual atmosphere interpolation; rerun pending.


## CI #1097 — S-IC performance verified; Apollo 16 mission failed at orbital insertion

- Run [#1097 / 48205461634](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48205461634), commit `0851ffb94733cc0dba8bc9b855e9a9a874fac116): handover gate PASSED; focused tests through entry guidance PASSED.
- S-IC runtime stage thrust/Isp assertions and sea-level/high-altitude FlightBody interpolation probe produced no failures. #28 acceptance evidence PASSED.
- Apollo mission report: S-II staged at t=279.6 s / altitude 185,021.9 m with only 1,676.5 m/s horizontal speed and 799.4 m/s vertical speed. S-IVB could not insert; at t=759 s vehicle was at ground level, still on step 8. No parking-orbit insertion completion, coast, S-IVB restart, TLI or payload separation.
- Root cause: S-II step completed on altitude alone. Partial orbital-insertion guidance and S-II 6,500 m/s intermediate speed target added; S-IVB remains responsible for circularisation.
- S-IC ground contact was incorrectly logged as Super Heavy ground contact. Detector is now gated by active recovery. Starship end-to-end test did not run in #1097. Rerun pending.


## CI #1098 — telemetry compile failure

- Run [#1098 / 48206207106](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48206207106): failed startup smoke test; `simulation/flight_simulator.gd` referenced substep-local `booster_throttle` outside its scope.
- The in-loop sample assignment already exports throttle. Removed the out-of-scope duplicate; dynamic braking telemetry fields remain.
- No project QA, Apollo mission or Starship end-to-end tests ran in this job. Rerun pending.


## Apollo 16 timeline correction — validation pending

- Added NASA Apollo 16 Timeline and Launch Vehicle Propellant Usage sources to the SA-511 reference dossier.
- Corrected parking-orbit coast: 8,500.29 s from orbit insertion at 716.21 s to S-IVB second ignition at 9,216.50 s. The previously used 9,217 s was mission elapsed time, not coast duration.
- Updated S-IC separation constraints (69,094 m, 2,784 m/s inertial target, minimum 129.5 s in gravity-turn step), S-II partial insertion (174,161 m / 6,980 m/s), parking orbit altitude (172,914 m), TLI target (10,840 m/s), and post-TLI coast to CSM/LM ejection (4,796.68 s).
- Added test assertions for the published mission profile and final ejection time. CI pending; no claim of mission pass.


## CI #1100 — one stale Apollo TLI expectation

- Run [#1100 / 48207580904](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48207580904): handover gate, JSON validation and Godot project import PASSED. Flight-execution test failed one outdated assertion expecting 10,850 m/s; plan target is now 10,840 m/s per NASA Apollo 16 event data.
- Regression updated to check 10,840 m/s plus prograde-transfer mode, and to verify both corrected coast durations. No Saturn full-mission or Starship end-to-end QA ran in #1100.


## CI #1101 — stale Apollo staging expectations

- Run [#1101 / 48208043881](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48208043881): handover gate, JSON validation, project import and Flight Execution PASSED. Vehicle Staging failed three outdated assertions (16-step count, 9,217 s coast, 10,850 m/s TLI).
- Updated expectations to 17 steps, 8,500.29 s and 10,840 m/s; added the post-TLI ejection-coast assertion. Content-registry, Apollo full mission and Starship E2E tests did not run in #1101.


## CI #1102 — Apollo 16 mission failure checkpoint

- Run [#1102 / 48208335689](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48208335689) on starting commit `281f3964ea85d73efb6e9020f260df8fafb8cc71`.
- Handover gate, JSON validation, project import and Flight Execution PASSED. Modular content registry / Apollo mission assertions FAILED; later Starship end-to-end and Android export did not execute.
- `SATURN_V_APOLLO16_MISSION_REPORT`: simulation t=157.2 s; active S-IC; propellant 0 kg; altitude 80,379.7 m; velocity [1,812.8, 1,252.7] m/s; current step 2; only ENGINE_IGNITION event; no S-IC/S-II/S-IVB separations, parking orbit, restart, TLI or payload separation.
- The report establishes that the Apollo mission is blocked before first stage separation. Root cause needs source-level diagnosis of S-IC engine/cutoff and gravity-turn control. Do not increase propellant or force staging to satisfy the test.
- The backlog documentation task itself ran no tests.


## 2026-12-09 — Apollo 16 engine-group cutoff implementation checkpoint (NOT RUN)

- Branch: `development`
- Implementation commit: https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/df8a71ff61139467ae5935f5f33a25e0d235a8dd
- Change: implemented timed S-IC/S-II centre and outboard engine cutoffs with persisted per-engine cutoff state, plan-event validation, simulator scheduling and telemetry.
- Regression additions: `qa/test_vehicle_staging.gd` checks cutoff semantics, event journalling, persistence, NASA event times and engine index groups.
- Focused test command: NOT RUN (user requested development work that does not need testing).
- Full CI / Godot import / APK export / Galaxy A15 device suite: NOT RUN by this session. A push may trigger repository Actions automatically; this record will be amended only after an observed run result.
- Evidence source: `data/vehicles/saturn_v/references/apollo16_sa511_reference.json`, Apollo 16 Timeline event points (137.85 s, 161.78 s, 461.77 s, 559.54 s).
- Status: IMPLEMENTED — NOT AUTOMATED TESTED.


## 2026-12-09 — Super Heavy recovery fuel-budget diagnostics (NOT RUN)

- Branch: `development`
- Implementation commit: https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/46cef236b4bed40d743274c7aaca537ad5f72d3a
- Added ideal rocket-equation diagnostics based on detached booster dry mass, remaining propellant and Isp; wired through recovery guidance and simulator telemetry.
- Budget scope: current commanded correction only. It is advisory and does not establish whole-trajectory return feasibility or reserve sufficiency.
- Added assertions for feasible, insufficient-propellant and invalid-input cases. Focused test NOT RUN by user request.
- No manual Godot tests, APK export, device checks or physical Galaxy A15 validation performed.
- Automatic CI #1106 / 48211386780 was observed IN PROGRESS on the implementation commit; outcome not yet known. CI #1104 and #1105 were cancelled by later pushes.
- Status: IMPLEMENTED — NOT AUTOMATED TESTED.


## 2026-12-09 — Super Heavy ballistic terminal-state forecast (NOT RUN)

- Branch: `development`
- Implementation commit: https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/7c4ab9b977cec9a566ddafe5d05d7422b8562a47
- Added bounded 2D ballistic no-thrust forecast with atmospheric drag, Earth gravity and local-curvature terms; added ideal terminal-velocity correction propellant lower bound using available recovery-cluster thrust/count.
- Regression assertions added for forecast availability, catch-altitude reach and explicit non-claim of positional control.
- Focused test NOT RUN by user request. Full CI/Godot import/APK export/device suite NOT RUN by this session.
- Automatic CI #1110 / 48212101426 observed IN PROGRESS on the implementation commit; #1107–#1109 were cancelled after subsequent pushes.
- Status: IMPLEMENTED — NOT AUTOMATED TESTED; diagnostic only, not a recovery fix.


## 2026-12-09 — Apollo 16 schedule placement correction (NOT RUN)

- Commit: https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/c43aa808096b9721e3e10cd07e482bfc72be9839
- Static review found Apollo event cutoffs had been placed in the Saturn V Earth-orbit test plan. They are now attached to the Apollo 16 lunar plan; Earth-orbit test plan is restored without Apollo-specific event timestamps.
- Focused and full tests NOT RUN by user request. CI #1112 / 48212488279 observed IN PROGRESS on this commit.
- Status: SOURCE CORRECTED — NOT AUTOMATED TESTED.


## 2026-12-09 — AFK implementation wave QA status

- Manual Godot tests: NOT RUN by user request.
- APK export/install/device QA: NOT RUN.
- Automatic CI #1113: FAILED — modular content registry tests. Root cause not diagnosed in this development-only session.
- Automatic CI #1114 and #1117: FAILED — integrated flight execution, assertion required 200 stable substeps during accelerated coast. Source correction in [761eee2](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/761eee294c101e3dee7490cbefa3179fe360f9fe) preserves 200 substeps and shortens per-substep dt on the final coast frame.
- Automatic CI #1118: FAILED — GDScript parse error because `manual_throttle` is a step parameter and was assigned from `_apply_current_step()`. Source correction in [837ff0b](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/837ff0bd186bc74eca9f7fa74af9ab6799a58494) computes suppression inside `step()` instead.
- Automatic CI #1119: CANCELLED after superseding push.
- Automatic CI #1120 / 48214018283: IN PROGRESS on 837ff0b at log update; no result claimed.
- Status of new Apollo and recovery features: IMPLEMENTED / PARTIAL — NOT AUTOMATED TESTED. Both vehicle programmes remain out of joint QA.


## 2026-12-09 — coast exact-event test fixture update

- CI #1120 / 48214018283: FAILED at integrated flight execution. The sole failure was the legacy high-speed coast assertion expecting a 5.0 s coast with 200x scaling to advance 20.0 s.
- The new event-boundary implementation intentionally completes at 5.0 s while retaining 200 substeps and reducing final substep dt. Updated the assertion in commit [2b3fdb5](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/2b3fdb53a663cc4ce21a32815e401a2034f90e2e).
- This is a test-fixture update, NOT a test result. No manual tests/build/APK/device checks were run.
- CI #1121 / 48214200701 was IN PROGRESS on the previous docs commit; automatic CI for 2b3fdb5 not yet observed.
- CI #1113 modular content registry failure remains undiagnosed. CI #1118 compile error fixed in 837ff0b. Status remains NOT AUTOMATED TESTED.


## 2026-12-09 — Super Heavy attitude-slew burn-window refinement (NOT RUN)

- Implementation commit: https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/404e942cf16af0ba831a8dd10fc0b74ee362382f
- Added controller-derived attitude turn time to the ballistic terminal-state budget; available burn window is reduced by boostback/entry/landing attitude slew estimate.
- Regression assertion added. Focused test NOT RUN by user request; no Godot/APK/device validation.
- CI #1124 / 48214574155 PENDING on implementation commit at log update.
- Status: PARTIAL IMPLEMENTATION — NOT AUTOMATED TESTED; issue #27 remains OPEN / NOT FIXED.


## 2026-12-09 — Android and QA Foundation #1135 — FAIL (Apollo 16 mission)

- Branch: development; tested commit: f04b75d17e87f47e330bcf3a4bae784013c84146.
- Run ID: 48218574266; [workflow #1135](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48218574266).
- Startup, project import, JSON, sprite, simulation contract, flight model, flight execution, family profiles, staging, engine cluster, orbital mechanics, landing guidance, orbital guidance, booster recovery and catch tower tests passed before the Apollo/content-registry mission assertions.
- Apollo 16 report: S-II separation at t=559.6 s, altitude 82,246.8 m, horizontal speed 6,166.1 m/s, vertical speed -110.9 m/s. S-IVB reached orbital insertion step but exhausted its 106,821 kg propellant by t=1,043 s; altitude reported 0 m, no parking-orbit insertion, restart, TLI or payload separation. Plan remained running at step 8 of the then-17-step plan.
- Additional test assertions were stale: they expected a 16-step plan, 9,217 s coast and 10,850 m/s TLI. Active plan data is 17 steps, 8,500.29 s coast and 10,840 m/s TLI. Synthetic altitude-jump stage tests also bypassed the time-gated Apollo events and were removed in favour of the integrated mission path.
- Android APK export was skipped because the test job failed before export. No APK artifact, manual Godot run or Galaxy A15 device test was produced.
- Follow-up implementation in the current checkpoint adds radial-priority acceleration allocation and S-IVB recovery regression coverage. The fix is NOT VERIFIED until a later CI run executes the updated mission and tests.
- CI #1137 / 48218637451 on the subsequent documentation-only commit was CANCELLED. No validation is inferred from it.


## 2026-12-09 — Android and QA Foundation #1138 — FAIL (Apollo 16 orbit decay)

- Run: [CI #1138 / 48417926116](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48417926116), commit2eac3c76e6962ac30f702e198d69d4dd322e2a8e.
- Focused orbital guidance tests PASSED, including radial-priority acceleration at the observed S-IVB state. Booster recovery guidance tests also passed.
- Apollo trace: S-II separation t=559.6 s, altitude169,230.9 m, horizontal speed6,031.2 m/s, vertical speed+2.84 m/s. S-IVB insertion completed t=899.4 s at altitude169,676.5 m, horizontal speed7,783.2 m/s, vertical speed+1.63 m/s, propellant40,485.7 kg. The 8,500.29 s coast decayed to ground; S-IVB restarted at t=9,216.5 s but TLI/payload separation were not reached.
- Derived osculating periapsis from the coast-start state is below Earth's surface. Prior25 m/s insertion tolerance was too loose. Dossier records first-burn cutoff706.21 s and orbit insertion716.21 s; previous plan used716.21 s as cutoff.
- Android APK export skipped after the modular content registry mission assertion failed. No APK/device test.
- New source/test checkpoint tightens parking-orbit acceptance, corrects S-IVB event timing, and advances S-IC gravity-turn shaping. NOT VERIFIED until next CI.


## 2026-12-09 — Android and QA Foundation #1139 — FAIL (stale flight-plan assertion)

- Commit: a7670f985e59e951c4f7151f4fe874434c82ddda; [CI #1139 / 48419252060](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48419252060).
- Project import and earlier simulation tests passed. New gravity-turn progression assertions passed.
- `Run integrated flight execution tests` failed one stale assertion expecting `SHUTDOWN_ACTIVE_STAGE` in the Apollo plan. S-IVB cutoff is now represented as a timed engine-cutoff event. Updated test to validate timed first-burn/TLI cutoff events and fixed the spacecraft-ejection index for the new 16-step plan.
- No Apollo integrated mission test ran. No APK export/device QA. Changes remain NOT AUTOMATED TESTED pending a new full run.


## 2026-12-09 — Android and QA Foundation #1140 — FAIL (stale coast-step index)

- Commit:6eeaff69b974f14ec220bfb4e31c3546540d3d3d; [CI #1140 / 48419633713](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48419633713).
- Project import and integrated flight-execution tests PASSED, including the gravity-turn progression assertion and timed cutoff plan assertions.
- Vehicle staging tests failed one assertion: the post-TLI coast duration was checked at step14 instead of step13 in the new 16-step plan. The spacecraft ejection event remains step14. Corrected the test index.
- Apollo modular content/integrated mission test did not run. No APK export/device QA. Mission physics remains NOT VERIFIED.


## 2026-12-09 — Android and QA Foundation #1141 — FAIL (Apollo trajectory and S-IVB relight)

- Run: [CI #1141 / 48419955984](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48419955984), commitc67f15f31eb916e6ffcac8ba5c27acf6ebfac41e.
- Import, integrated flight execution, vehicle staging, orbital mechanics, landing guidance, booster recovery guidance, dual catch tower and plan/configuration assertions passed.
- Apollo mission report: S-IC separation t=161.8 s /63,471.4 m /2,320.3 m/s horizontal /732.4 m/s vertical; S-II separation t=559.6 s /108,332.9 m /6,333.3 m/s horizontal /33.5 m/s vertical. S-II target state not achieved.
- S-IVB cutoff t=706.3 s /112,803.9 m /7,038.2 m/s horizontal /30.4 m/s vertical;75,022.3 kg propellant remained. The parking orbit decayed to ground during the8,500.29 s coast. At TLI restart, the stage retained propellant but available thrust was0 N and the scheduled TLI cutoff was rejected.
- Root cause for zero TLI thrust: planned cutoff engine indices persisted across restart. Corrective stack change clears planned cutoffs on restart while retaining genuine failed-engine indices; regression added.
- No full mission completion, APK export or device test. Mission remains FAILED/NOT VERIFIED.


## 2026-12-09 — CI #1142 interrupted by manual restart-path correction

- Run: [CI #1142 / 48420585931](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48420585931), commit5b5882615777f008691ff17f6243f5dc43cfd7fa.
- CI was still executing Vehicle Staging when code review identified that manual-throttle relight duplicated the restart code and bypassed `VehicleStack.restart_active_stage()`. A follow-up commit centralises manual and plan-driven restart through the same lifecycle path. The run is superseded/cancelled by the follow-up push; no pass is claimed.
- New regression covers a planned engine-group cutoff followed by manual-throttle restart and checks thrust restoration. Validation pending next CI.


## 2026-12-09 — Android and QA Foundation #1143 — FAIL (GDScript inference)

- Run: [CI #1143 / 48421285926](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48421285926), commit4fe87c622e5e1e70ea2958511097851023e00670.
- Startup smoke test failed during script compilation: GDScript could not infer the type of four boolean locals in `FlightSimulator._sync_active_stage_controls()` because `active_stage()` is dynamically typed. Explicit boolean annotations added.
- No vehicle-staging, Apollo, Android APK or device tests ran. Restart fix remains NOT VERIFIED.


## 2026-12-09 — CI #1144 vehicle-staging test did not complete

- Run: [CI #1144 / 48421624430](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48421624430), commit9aafc9cdd57207cab784370309bbf701f1615fa4.
- Import, startup smoke, integrated flight execution and family-bound flight profile tests PASSED. `Run vehicle staging tests` remained in progress for over six minutes with no completion/log artifact available.
- The restart regression has been isolated from a full physics tick: it directly exercises the same manual-throttle synchronizer invoked by `step()`, after a planned cutoff and shutdown. It retains checks for restart count, active engine count, thrust, throttle and cleared cutoff state.
- Follow-up CI required; no APK/device or Apollo integrated mission result.


## 2026-12-09 — CI #1145 vehicle-staging step stalled

- Run: [CI #1145 / 48422343383](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48422343383), commit335f80e30688434250f5a1c809efe70165b1a220.
- Import, startup smoke, sprite validation, flight execution and flight-profile tests passed. `Run vehicle staging tests` remained active without a retrievable log artifact.
- Added a60-second timeout to the vehicle-staging step and progress markers around manual restart setup/synchronization. Next CI will provide a bounded failure and the last completed marker. No pass claimed.


## 2026-12-09 — Android and QA Foundation #1146 — FAIL (typed-array test fixture)

- Run: [CI #1146 / 48422803648](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48422803648), commit e04bca7f2be578c91b3849d5fd661d97922bd061.
- Import, startup smoke, sprite validation, simulation contracts, flight model, integrated flight execution and flight-profile tests PASSED.
- Vehicle staging hit a GDScript argument type error: untyped single-element `[0]` was passed where `Array[int]` is required. The process remained alive until the new60-second timeout. The log shows the manual restart control synchronizer was not reached.
- Test now declares `var manual_restart_cutoff_indices: Array[int] = [0]` before calling the typed API. No later staging/orbit/mission/APK/device tests ran.


## 2026-12-09 — CI #1145 vehicle-staging step stalled

- Run: [CI #1145 / 48422343383](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48422343383), commit335f80e30688434250f5a1c809efe70165b1a220.
- Import, startup smoke, sprite validation, flight execution and flight-profile tests passed. `Run vehicle staging tests` remained active without a retrievable log artifact.
- Added a60-second timeout to the vehicle-staging step and progress markers around manual restart setup/synchronization. Next CI will provide a bounded failure and the last completed marker. No pass claimed.


## 2026-12-09 — CI #1146 typed-array failure and Apollo trajectory evidence

- Run [CI #1146 / 48422803648](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48422803648), commit e04bca7f2be578c91b3849d5fd661d97922bd061. Vehicle staging timed out at60s. Log showed a typed-array mismatch at the planned engine cutoff fixture; explicit `Array[int]` fixtures now cover both cutoff calls. Additional progress markers bracket cutoff, shutdown and relight.
- CI #1147 / run48423334377 failed the Apollo 16 integrated content-registry mission. Report: S-IC separation63.47km /2320m/s horizontal /732m/s vertical; S-II separation108.33km /6333m/s horizontal /33.5m/s vertical; S-IVB cutoff112.80km /7038m/s horizontal. After coast, altitude decayed to0m and TLI began from ground; only the S-IVB restart succeeded.
- The NASA reference dossier already records the missing inertial-frame conversion: Earth-fixed timeline velocities plus approximately409m/s Earth rotation at Kennedy. Added launch-site rotational velocity to the initial inertial state and tests. This is only one identified discrepancy; orbital trajectory still requires validation and likely gravity-turn/S-II guidance correction.
- No mission pass, APK release or device test is claimed.


## 2026-12-09 — S-II radial ascent tuning pending CI

- Updated S-II orbital-guidance altitude gain from0.0005 to0.0025 to preserve a higher radial climb rate through the fixed NASA cutoff window; desired radial speed remains capped at250m/s. Controller range and profile regression updated.
- This addresses the observed S-II cutoff altitude shortfall; no performance pass claimed until integrated mission trace confirms the174.161km endpoint.


## 2026-12-09 — CI #1149 startup compile failure

- Run [CI #1149 / 48424553569](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48424553569), commit2b100f5ac8e997468d3e00745e991a90faed5683, failed startup smoke: `FlightModelRef` was not declared in `flight_simulator.gd`. Added the missing preload constant. No simulation tests ran; follow-up CI required.


## 2026-12-09 — CI #1153 synthetic launchpad fixture

- Run [CI #1153 / 48425131425](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48425131425) passed import and simulation contracts; integrated flight execution failed only the new launch-rotation state assertion because its synthetic `saturn_test_pad` had no latitude metadata. Added Kennedy latitude28.6084° to the fixture. No mission trajectory tests ran in this CI.


## 2026-12-09 — Android and QA Foundation #1155 — FAIL (handover gate)

- Run [CI #1155 / 48426033892](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48426033892), source commit9235c07eefc4c6a2cafe4ff122bd140027b9efce.
- Failed at scripts/verify_ai_handover_gate.sh before project import or tests: HANDOVER GATE FAILED: this commit/PR does not update docs/AI_HANDOVER.md. This is a repository process/gate failure, not a gameplay test result. No project tests ran and no APK was produced.
- The present documentation checkpoint updates AI_HANDOVER and the QA/development/vehicle/issue registers. A subsequent CI run is required to validate both the handover gate and the co-rotating atmosphere implementation.


## 2026-12-09 — Android and QA Foundation #1156 — FAIL (Apollo16 trajectory)

- Run [CI #1156 / 48426720280](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48426720280), documentation checkpoint5beda2dd072b3dc75e3f12170da9718a1ffe74e5.
- Mandatory handover gate, import, simulation contracts, flight model, integrated flight execution, vehicle staging, engine/gimbal, orbital mechanics/guidance, landing, booster recovery guidance and catch-tower tests PASSED.
- Modular content registry failed Apollo16 integrated mission. Report: S-II cutoff110491.73m /6757.74m/s horizontal /31.72m/s vertical; S-IVB first cutoff114875.76m /7524.30m/s horizontal /29.31m/s vertical; parking coast ended at ground; TLI began from ground; mission incomplete. S-IVB restart event was recorded.
- Root cause found in test/plan review: altitude_gain0.0025 had been set on the Saturn V Earth-orbit test builder, while Apollo16 builder still used0.0005. Corrected the Apollo16 builder and restored the unrelated Earth-orbit test to0.0005. Await next CI; no full mission pass.
- Android APK export did not run after the modular content registry failure. No APK or device test.


## 2026-12-09 — Android and QA Foundation #1157 — FAIL (flight-plan snapshot validation)

- Run [CI #1157 / 48427239089](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48427239089), source commit3d7e7f052f5145811ad1c5258bd2868451753b2d.
- Handover gate, import, simulation contracts and earlier focused suites passed. Integrated flight execution failed three save/restore assertions: launch-site inertial frame metadata, Saturn V three-stage snapshot, and detached stage/payload persistence.
- Root cause: Apollo16 S-II altitude_gain0.0025 exceeded FlightPlanModel's stale validator maximum0.001. The plan deserializer rejected the snapshot. Validator range expanded to0.005; restore assertion split for clarity. No mission test or APK export ran after this failure.


## 2026-12-09 — Android and QA Foundation #1158 — FAIL (Apollo16 trajectory)

- Run [CI #1158 / 48427671332](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48427671332), source commit a8e64dfc6b66b2df4827c91a1fbbe99da9376f7c.
- Handover gate, import, simulation contracts, flight model, integrated flight execution/save-load, vehicle staging, engine/gimbal, orbital mechanics/guidance, landing, booster recovery and catch-tower tests PASSED.
- Apollo16 mission failed: S-II cutoff141353.61m /6736.63m/s horizontal /84.50m/s vertical; S-IVB cutoff151317.28m /7506.53m/s horizontal /55.90m/s vertical; coast decayed to ground and TLI began from ground. S-IVB restart event recorded; mission/payload separation not reached.
- Correct S-II profile wiring and validator now work; altitude_gain0.0025 improved altitude but remains short. Increased Apollo16-only gain to0.02; controller and plan validator max0.02, radial-speed cap250m/s. Await next CI. No APK/device tests.


## 2026-12-09 — Apollo S-II gain0.02 implementation checkpoint

- Source commit b41c1d8216f3ae3e1d8ad81cb6a059d4ee2ee8db: Apollo16 S-II gain0.02, controller and plan validator max0.02, radial speed cap250m/s, regression assertion updated. This is IMPLEMENTED / NOT AUTOMATED TESTED.
- CI #1159 /48428172689 was IN PROGRESS at Initialize containers at last observation; it may be superseded by the documentation checkpoint. The newest run must validate current source.


## 2026-12-09 — Android and QA Foundation #1159 — FAIL (snapshot restore)

- Run [CI #1159 / 48428172689](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48428172689), source commitb41c1d8216f3ae3e1d8ad81cb6a059d4ee2ee8db.
- Handover gate, import and earlier flight-plan/autopilot/entry/coast tests passed. Integrated flight execution failed four restore assertions: Apollo plan/vehicle snapshot, launch-site metadata, Saturn V three-stage stack snapshot, detached-stage/payload persistence.
- Flight-plan JSON round-trip passed, and altitude_gain0.02 is within validator/controller max0.02; exact restore rejection was not identified. Added component-specific last_restore_error diagnostics and direct Apollo FlightPlan.from_dict regression. No Apollo mission report ran; no APK export.


## 2026-12-10 — CI #1161 snapshot validation failure

- Run: [48428884134](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48428884134), branch `development`, commit `61a75319ca7f5986b9e8c10e248e27ad1b719675`.
- Passed: handover gate, project-file validation, QA JSON validation, Godot import, startup smoke, sprite asset import, sprite visual manifest, simulation contracts and flight-model unit tests.
- Failed: integrated flight execution, five assertions. `FlightPlanModel.from_dict()` independently rejects the Apollo 16 mission plan; simulator diagnostic is `Flight plan snapshot failed validation`. Four dependent snapshot assertions fail.
- Skipped: family-bound profiles, staging, engine/gimbal, orbit, landing, orbital guidance, booster recovery, catch towers, modular registry, shared components, aero, entry, end-to-end mission and Android APK export.
- Artifact: no APK/sha256 files found; no artifact uploaded. No device test.
- Follow-up: diagnostic-only per-step probes added in the next checkpoint. No pass claimed until a new CI run identifies and resolves the exact failing step.


## 2026-12-11 — Civilian preview roster verification

- Parent `af1c3a25ef6fac0673e6edab023e91d85a8ee4ff`; development. Godot 4.7.2 baseline and post-change headless startup smoke PASSED. New checks exercise 28 actual planner preview selections, require unique ordered IDs and planned vs prototype wording, and assert the active simulated vehicle does not change. Editor import showed no parse/compile errors. Android PCK export stored the new JSON. No full flight was added to the campaign, no APK exported or installed, no physical test performed.
- [Previous CI 48597443666](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48597443666) failed before tests because its commit omitted the required handover change. Exact new-head CI pending.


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
