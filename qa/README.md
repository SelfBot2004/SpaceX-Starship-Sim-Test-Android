# QA system

## Implemented foundation
- Headless Godot startup smoke test: `run_headless_smoke.gd`.
- Dual Starbase tower catch test: `test_catch_tower_registry.gd` validates Pad 1 and Pad 2 against Ship and Super Heavy catch envelopes, rejection conditions, manual capture and snapshot persistence.
- Modular content test: `test_content_registry.gd` validates base pack loading, rocket/pad compatibility, feature dependencies, script rejection, simulator loadout configuration, save/load provenance and feature gating.
- Sprite import test: `test_sprite_assets.gd` checks the dual-tower atlas alongside vehicle materials and sprite sheets.
- Mobile two-thumb console smoke test: `test_mobile_flight_ui.gd` checks the primary action and thumb-target dimensions, bottom-dock/navigation clearance, camera framing modes, standalone autopilot persistence, throttle-continuous manual takeover and guidance disengagement, normal and hot-stage handoffs, explicit deorbit/landing ignition, engine-off staging/catch actions, independent booster return after ship catch, return-to-menu warning and exhausted-propellant messaging.
- Flight execution regressions cover explicit engine ignition, propellant-depletion cutoff, valid JSON recorder exports, flight-plan start guards, independent ship/booster guidance, throttle telemetry, transactional snapshot restoration and manual-override save/load state.
- Vehicle-stack restoration rejects contradictory detached/attached stages, unarmed upper-stage ignition, non-zero pre-separation hot-stage throttle and orphaned upper-stage throttle commands.
- Catch/recovery regressions verify caught-state freeze, explicit terminal phase, repeated-catch rejection, ship-plan shutdown without stopping booster return, and booster-recovery abort when propulsion is depleted.
- Bounded 60 Hz simulation catch-up: no more than 20 physics steps are processed per rendered frame to limit mobile catch-up spirals.
- Structured local diagnostics through the `Diagnostics` autoload.
- 15-specialist evidence-based review council in `review_council.json`.
- 40-flight deterministic campaign runner (`run_flight_campaign.gd`) and scenario/environment dimensions in `flight_campaign_matrix.json`.
- Versioned QA run report schema in `run_report.schema.json`.
- Ten-test physical-device acceptance suite in `DEVICE_ACCEPTANCE.md`.
- Optional Cloudflare D1/R2 schema and API contract in `cloudflare/`.

## Review council
The 15 reviewers are specialist AI-review personas, not 15 real human testers. Each review must cite exact evidence and a reproducible scenario. Required verdicts are PASS, PARTIAL_PASS, FAIL, BLOCKED and NOT_APPROVED. Any critical/high blocker, missing evidence or missing device gate prevents approval.

## Automated flight farm
The campaign target is 40–80 complete simulated flights. Unit tests do not count. Every counted run must execute a complete objective or record a legitimate failure outcome. Each run stores build SHA, simulation-model version, scenario, seed, vehicle configuration, telemetry, event journal, elapsed time, outcome and evidence paths.

The integrated runner executes 40 complete-mission attempts across seven deterministic atmosphere profiles. `.github/workflows/qa-flight-campaign.yml` triggers when the campaign runner/matrix/workflow changes on the authorised feature branch and splits the 40 flights into five parallel batches of eight, each with a ten-minute job limit. A manual dispatch is also defined for when the workflow is available from the repository's default branch. Each run writes a telemetry export and a schema-shaped report; each batch writes a summary. The recorded seed is a reproducibility identifier, not a stochastic physics input. The campaign status is **IMPLEMENTED — NOT RUN** until the workflow is dispatched and artifacts are reviewed. A run is PASS only after ascent, staging, orbital insertion, entry guidance and safe ship touchdown, with independent booster recovery guidance started. The runner does not claim physical booster contact or a complete booster catch.

## Rapid QA tiers
- 15-second Micro QA: whitespace/diff integrity, required project entrypoints and Bash syntax checks. Static-only by design; it does not claim Godot runtime validation.
- 30-second Startup QA: bounded Godot editor import/class-cache preparation followed by the headless startup smoke test, sharing the tier's 30-second budget.
- 45-second Focused QA: mobile two-thumb UI, booster-recovery guidance and recursive JSON syntax validation.
- 2-minute Mini QA: all discovered `qa/test_*.gd` scripts except the dedicated engine-performance benchmark, executed in batches of up to four parallel Godot processes under one shared 120-second deadline. Failures do not stop sibling tests; each test retains its own log.
- Import/class-cache preparation is performed once and shared by all later tiers. The test runner stops launching new work when the shared tier deadline is exhausted; every running test has a hard timeout.
- Evidence includes a JSONL tier ledger plus per-test logs under `artifacts/rapid-qa-logs/`, uploaded together as a 30-day Actions artifact. Failed test logs are also printed into the job log.
- A failure in any tier prevents approval even if later independent tests pass. A timeout is distinct from an assertion failure.
- These tiers are CI/headless checks only. They do not establish Galaxy A15 GPU performance, Android thermal behaviour, touch latency or physical-device acceptance.
## Tiered CI QA
- The rapid 15s / 30s / 45s / 2m workflow is the single automatic QA push gate. It is designed to give fast feedback without starting several overlapping Godot runners for the same commit.
- Dedicated 30-second, 60-second, 3-minute, mobile UI and 5-minute performance workflows remain available through manual Actions dispatch. The 40-flight campaign is also manual because it is intentionally a longer, resource-intensive validation.
- 60-second Quick QA: `qa/run_quick_qa.sh` checks application startup, mobile flight controls, content registration and booster recovery eligibility.
- 3-minute Regression QA: `qa/run_regression_3m.sh` runs the complete `test_*.gd` regression collection, including the end-to-end mission, within a hard 180-second test budget. The dedicated engine benchmark is excluded from this tier.
- 5-minute Engine Performance QA: `qa/run_engine_performance_5m.sh` runs repeatable headless CPU/simulation throughput, per-step p95/p99 timing, bounded telemetry-history, memory-growth and repeated flight-scene instantiation checks. It reports raw measurements rather than asserting a hardware-independent FPS threshold.
- These CI tiers run on a GitHub-hosted Linux runner. They do not measure the Galaxy A15 GPU, Android thermal throttling, touch latency, or real-device frame pacing; those remain device-acceptance tests.

## Device QA
Use `DEVICE_ACCEPTANCE.md` for the 10-test Galaxy A15 acceptance suite. Record exact APK SHA, device/Android version, results, frame-time, memory, temperature and logs. CI jobs are bounded to ten minutes each. CI, emulator and APK export are not device validation.

## Cloud reporting
Cloudflare D1 database `debugtest` and R2 bucket `appdebugtest` are optional reporting destinations. The schema and API contract are preparatory only; no live Worker integration or deployment is claimed. Local evidence is authoritative and must remain available offline. Do not add credentials to Git or upload private logs without explicit user action.

## Deterministic test scenarios

The development console includes reusable QA starting states for launch, ascent, stage separation, Super Heavy booster return/catch, and Starship entry/landing/catch. See [TEST_SCENARIOS.md](TEST_SCENARIOS.md). Run `godot --headless --path . --script res://qa/test_test_scenario_registry.gd` for the bounded registry and snapshot checks. Scenario loads use fresh in-memory simulator instances and never touch player save files.
