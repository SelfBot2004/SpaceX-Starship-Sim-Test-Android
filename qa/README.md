# QA system

## Implemented foundation
- Headless Godot startup smoke test: `run_headless_smoke.gd`.
- Structured local diagnostics through the `Diagnostics` autoload.
- 15-specialist evidence-based review council in `review_council.json`.
- 40–80 full-flight campaign target and scenario dimensions in `flight_campaign_matrix.json`.
- Versioned QA run report schema in `run_report.schema.json`.
- Ten-test physical-device acceptance suite in `DEVICE_ACCEPTANCE.md`.
- Optional Cloudflare D1/R2 schema and API contract in `cloudflare/`.

## Review council
The 15 reviewers are specialist AI-review personas, not 15 real human testers. Each review must cite exact evidence and a reproducible scenario. Required verdicts are PASS, PARTIAL_PASS, FAIL, BLOCKED and NOT_APPROVED. Any critical/high blocker, missing evidence or missing device gate prevents approval.

## Automated flight farm
The campaign target is 40–80 complete simulated flights. Unit tests do not count. Every counted run must execute a complete objective or record a legitimate failure outcome. Each run stores build SHA, simulation-model version, scenario, seed, vehicle configuration, telemetry, event journal, elapsed time, outcome and evidence paths.

Flight campaigns are currently **BLOCKED pending integration of the new simulation runner**. The repository has only an application/bootstrap scaffold at this stage. Do not fabricate flight results or mark the campaign complete until real physics scenarios execute.

## Device QA
Use `DEVICE_ACCEPTANCE.md` for the 10-test Galaxy A15 acceptance suite. Record exact APK SHA, device/Android version, results, frame-time, memory, temperature and logs. CI, emulator and APK export are not device validation.

## Cloud reporting
Cloudflare D1 database `debugtest` and R2 bucket `appdebugtest` are optional reporting destinations. The schema and API contract are preparatory only; no live Worker integration or deployment is claimed. Local evidence is authoritative and must remain available offline. Do not add credentials to Git or upload private logs without explicit user action.
