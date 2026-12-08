# Asterion QA Test Register

This is the durable register of executed test/build/CI/device results. **Append results; never delete a failure after a later fix.** Link to raw GitHub Actions runs and commits wherever possible.

## Latest verified checkpoint

| Field | Value |
|---|---|
| Branch | `development` |
| Commit | `20c2bdfe9e399505b5d92a74621b9d4e69c6dde8` |
| Latest observed workflow | Android and QA Foundation #1045 |
| Run ID | `48178459007` |
| Result | **FAILED** |
| Run URL | https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48178459007 |
| Previous run | #1044, ID `48178451146`, cancelled |
| Physical Galaxy A15 test | Not established by this checkpoint |
| Release build | Not established by this checkpoint |

Refresh this table whenever a newer run exists. Do not infer a failure cause from the overall conclusion; inspect the job, step and raw logs.

## Known historical result

### 2026-12-08 — Android and QA Foundation #1045
- Commit: `20c2bdfe9e399505b5d92a74621b9d4e69c6dde8`
- Run ID: `48178459007`
- Result: **FAILED**
- Run: https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48178459007
- Scope: repository Android/QA workflow.
- Exact failed job, step, assertion and diagnostic excerpt: **not yet transcribed into this register; next agent must inspect the run and append the precise details.**
- Do not describe this run as passing, or claim a subsequent fix, unless a later run proves it.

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
