# QA, Flight Recorder and Flight Test Farm Research

## 1. Local-first test architecture

The simulator must remain fully usable offline. Local CI artifacts and on-device diagnostics are the source of truth. Cloudflare Worker/D1/R2 is an optional transport/indexing layer; failure to connect must never block flight or discard locally stored results.

Every test run records:
- build SHA, app version, Godot version, physics/model version;
- World ID, scenario ID, deterministic seed;
- vehicle variants, mass/propellant, payload manifest;
- launch/recovery site, weather and environment;
- test harness version and test objective;
- raw telemetry, event journal, summary, pass/fail and failure reason.

## 2. Flight recorder

Use separate streams for Ship, booster, facilities, payloads, orbital objects, environment and player input. High-frequency sampling is configurable; event-driven capture records ignition, staging, engine-out, control handoff, payload release, contact, damage, abort, landing and save. Store SI units and frame labels.

Exports: documented CSV for time-series analysis and JSON for structured state/events. Each file includes schema version, build/physics version, scenario/seed and source confidence. User controls export; no automatic upload of personal logs.

## 3. Test campaign design

The approved goal is 40–80 complete automated flights, not 40–80 unit tests. Use a matrix covering:
- Ship-only and full stack;
- nominal and perturbed mass/propellant;
- nominal and engine-out;
- nominal and degraded flaps/grid fins;
- crosswind, gusts, density and sea state;
- cold/hot stage configurations;
- manual, assisted and autopilot;
- successful catch, miss, one-pin contact, overload and divert;
- orbital insertion, payload deployment and return;
- save/load interruption and four-World isolation.

Each run should complete a meaningful end-to-end objective or record a legitimate failure outcome. Do not count an isolated state transition as a completed flight.

## 4. Scoring and analysis

Score objective completion, trajectory error, fuel reserve, control saturation, peak dynamic pressure, thermal exposure, structural loads, catch contact quality, damage, repeatability and numerical stability. Scores should be multidimensional; do not collapse all quality into one opaque number.

Compare telemetry across builds using tolerances and regression thresholds. A changed physics model must carry a model version and explain expected output changes. A failure fingerprint combines stable subsystem/event code and normalized state signature; avoid including random timestamps in the fingerprint.

## 5. Fifteen-specialist review council

The user-requested 15-persona tester council is a qualitative review layer. Each reviewer should have a distinct discipline and a deliberately critical remit:
1. flight dynamics;
2. propulsion and feed systems;
3. guidance/navigation/control;
4. aerodynamics and re-entry;
5. TPS and thermal;
6. structures and loads;
7. booster recovery;
8. Ship catch / Mechazilla;
9. orbital mechanics and RPO;
10. launch-site and ground operations;
11. mission-control UX;
12. touch/accessibility;
13. Android GPU/CPU performance;
14. persistence/data integrity;
15. QA/reproducibility and licensing.

Each reviewer returns: severity-ranked findings, exact evidence/commit/file/test, physical or software rationale, reproducible scenario, proposed fix, regression test and confidence. Reviewers must be allowed to disagree. Do not fabricate that 15 real humans reviewed the build; this is a set of specialist review personas unless actual human reviewers are engaged.

Council result is NOT_APPROVED if any critical/high blocker remains, evidence is missing, or device gate is absent. A prior reported council run was NOT_APPROVED with 14 partial reviews and one physical-device block; retain that result until a new exact-commit review is completed.

## 6. Cloudflare Flight Test Farm

Existing PR #6 describes a Worker health/telemetry/run/bug receiver, D1 indexed records and R2 raw batches with idempotent sequence semantics. It is not an operational farm until deployed, schema-applied, authenticated live-smoke-tested and connected to a Godot scenario runner/exporter.

Required workflow:
1. local deterministic runner executes scenario;
2. raw log and summary are saved locally;
3. schema validation and privacy filtering run;
4. optional authenticated batch is sent;
5. server reserves sequence/idempotency record;
6. raw batch stored in R2;
7. D1 index and bug fingerprints updated;
8. retry/conflict is surfaced without duplicate runs;
9. dashboard/report aggregates results.

No unattended code edits, commits or merges. Automated issue suggestions require human review. Keep secrets out of Git and never upload private logs by default.

## 7. Ten-test physical-device acceptance suite

After automated campaigns, run the focused 10-test suite on Galaxy A15:
1. cold install/launch and app identity;
2. four World create/load/switch/reset isolation;
3. full touch control and camera gesture separation;
4. nominal Ship flight;
5. engine-out/degraded-control flight;
6. two-stage ascent and hot staging;
7. booster focus handoff and recovery;
8. physical Ship/booster catch contact/load;
9. save/restore, background/resume, interruption and diagnostics export;
10. sustained performance/thermal soak and visual readability.

Capture build SHA, device model, Android version, test result, frame-time, memory, temperature and logs. A desktop test, APK export or emulator is not a device test.

## 8. Acceptance tests

- Test results reproduce from stored seed/configuration within declared tolerance.
- Full-flight count is unique and each run meets campaign completion criteria.
- Cloud failure leaves local result intact.
- Identical telemetry retry is idempotent; changed payload conflict is visible.
- Regression reports compare the same scenario/model versions.
- Specialist council output is evidence-linked and honestly labelled.
- Physical device suite is recorded against exact APK SHA.
