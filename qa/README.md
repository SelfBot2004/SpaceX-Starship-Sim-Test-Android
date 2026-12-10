# QA system

## Implemented foundation
- Headless Godot startup smoke test: `run_headless_smoke.gd`.
- Dual Starbase tower catch test: `test_catch_tower_registry.gd` validates Pad 1 and Pad 2 against Ship and Super Heavy catch envelopes, rejection conditions, manual capture and snapshot persistence.
- Modular content test: `test_content_registry.gd` validates base pack loading, rocket/pad compatibility, feature dependencies, script rejection, simulator loadout configuration, save/load provenance and feature gating.
- Family-bound flight profile test: `test_flight_profile_catalog.gd` checks family/variant matching, profile ownership and reference-only gating for vehicle families without implemented dynamics.
- Autopilot/manual-mixing regression: `test_flight_execution.gd` checks plan-data binding, standalone autopilot, manual throttle authority, additive pitch trim and continued plan execution while guidance remains active.
- Sprite import test: `test_sprite_assets.gd` checks the dual-tower atlas alongside vehicle materials and sprite sheets.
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

An integrated simulation runner, default multi-step flight plan, and end-to-end mission regression test are now present. The automated campaign target remains **BLOCKED pending execution and validation**: CI must first run the tests, then a seeded 40–80-flight campaign runner must produce complete per-flight evidence. A single mission regression test does not count as 40–80 campaign flights. Do not fabricate results or mark the campaign complete until those runs execute.

## Device QA
Use `DEVICE_ACCEPTANCE.md` for the 10-test Galaxy A15 acceptance suite. Record exact APK SHA, device/Android version, results, frame-time, memory, temperature and logs. CI, emulator and APK export are not device validation.

## Cloud reporting
Cloudflare D1 database `debugtest` and R2 bucket `appdebugtest` are optional reporting destinations. The schema and API contract are preparatory only; no live Worker integration or deployment is claimed. Local evidence is authoritative and must remain available offline. Do not add credentials to Git or upload private logs without explicit user action.
