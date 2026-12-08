# Asterion QA Test Register

This is the durable register of executed test/build/CI/device results. **Append results; never delete a failure after a later fix.** Link to raw GitHub Actions runs and commits wherever possible.

## Latest observed checkpoint — 2026-12-08 23:11 UTC

| Field | Value |
|---|---|
| Branch | `development` |
| Last source-code commit in current history | `20c2bdfe9e399505b5d92a74621b9d4e69c6dde8` |
| Current documentation HEAD before this refresh | `902036af64f9140c3c52d9283be3323b9e2ae726` |
| Latest observed workflow | Android and QA Foundation #1052 |
| Run ID | `48184064070` |
| Result at observation | **IN PROGRESS** |
| Run URL | https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48184064070 |
| Previous source validation | #1045, ID `48178459007`, **FAILED** |
| Physical Galaxy A15 test | Not established |
| Successful APK artifact | Not established |

Runs #1046–#1051 were cancelled as successive documentation commits were pushed. These are not test passes or source-code regressions. This documentation refresh itself will trigger a new workflow run; always query GitHub for the actual latest state before relying on this snapshot.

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
