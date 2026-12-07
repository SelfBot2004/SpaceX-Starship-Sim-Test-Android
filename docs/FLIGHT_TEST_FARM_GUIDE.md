# Flight Test Farm — Automated Simulation and Cloudflare Guide

## 1. Purpose

Build a reproducible automated flight-testing pipeline that can execute 40–80 complete scenarios, capture telemetry, detect regressions and preserve evidence. The goal is not merely to upload arbitrary log files. The simulation runner must produce meaningful, repeatable flights.

## 2. Existing work and boundary

A separate branch `feature/flight-test-farm-cloudflare` and draft PR #6 contain a first Cloudflare Worker/D1/R2 design: authenticated ingestion, batch storage, checksums, duplicate retry handling, conflict rejection, bug fingerprints and occurrence aggregation. Deployment and schema application were still pending at audit time. There is no complete Godot telemetry producer/headless flight-agent harness yet. Confirm branch/PR status before reusing it.

Previously configured Cloudflare resources: R2 bucket `appdebugtest`, D1 database `debugtest`. Verify resource names and bindings in the Cloudflare dashboard before deployment; never commit API tokens or secrets.

## 3. Architecture

Recommended pipeline:
1. **Scenario manifest:** versioned JSON defines vehicle configuration, site, weather, initial state, mission, recovery plan, seed and acceptance criteria.
2. **Headless Godot runner:** loads one scenario, runs the actual runtime simulation without rendering where supported, and emits state/telemetry.
3. **Deterministic seed:** all random variation is seeded and included in every report.
4. **Telemetry stream:** timestamp, simulation time, mission ID, vehicle ID, phase, position, velocity, attitude, mass, propellant, engines, dynamic pressure, thermal state, control mode, contact forces, damage and event IDs.
5. **Flight summary:** outcome, phase timings, reserve, peak loads, max-Q, contact/catch status, damage and reason for failure.
6. **Uploader:** batches records, signs/authenticates requests, retries safely and verifies server response.
7. **Cloudflare Worker:** validates schema/authentication, checks idempotency and stores batches.
8. **R2:** stores raw telemetry batches and larger diagnostic artifacts.
9. **D1:** indexes run metadata, summary, build SHA, scenario, seed, status and bug fingerprints.
10. **Report:** compare runs/builds and identify regression clusters.

## 4. Scenario coverage

Run at least 40–80 unique complete flights. Suggested matrix:
- nominal 6 km suborbital Ship test;
- low/high propellant mass;
- low/high wind;
- density and temperature variation;
- engine-out at safe and unsafe gates;
- guidance perturbation;
- approach offset and attitude variation;
- successful physical catch;
- missed catch / one-pin / overload / actuator fault;
- landing divert;
- separate Ship and Booster failure cases once the stack exists;
- save/load and app interruption scenarios.

Use a coverage table. Do not count multiple repetitions of a four-second pad-clearance check as complete flights. Each run must reach a defined terminal outcome (successful mission/recovery, controlled abort, or recorded failure).

## 5. Determinism and run identity

Every run needs:
- unique run ID;
- simulator commit SHA;
- Godot version and physics settings;
- scenario/config version;
- seed;
- vehicle and mission IDs;
- start/end simulation time;
- test runner version;
- telemetry schema version;
- result and failure reason.

Re-running the same commit/scenario/seed should produce results within declared numeric tolerances. If physics is nondeterministic across platforms, document the variance and compare stable summary metrics rather than requiring bit-identical floats.

## 6. Telemetry schema and validation

Use SI units and explicit names. Include units in schema documentation. Validate finite numbers, expected ranges, sequence order, timestamps, identity fields and payload size. Reject malformed batches without partially corrupting a stored run.

Include checksums for uploaded batches. Retries must be idempotent. A duplicate identical run/batch should return the existing record; a conflicting payload with the same identity must be rejected and logged as a conflict.

Do not store personal user data in flight telemetry. Keep player diagnostics separate from automated test records.

## 7. Scoring

Score each run against declared scenario criteria:
- mission phase completion;
- trajectory/target error;
- fuel reserve and fuel prediction error;
- max dynamic pressure and thermal thresholds;
- attitude/control stability;
- engine health and failure response;
- contact geometry, relative velocity and load limits;
- structural damage and recovery outcome;
- save/load integrity.

A score cannot turn a physically invalid catch into a pass. Hard safety/physics gates override aggregate score. Store raw metrics and reasons, not just one opaque score.

## 8. Security and operations

Use Cloudflare secrets for ingestion authentication. Keep tokens out of Git, logs, screenshots and Android APKs. Apply D1 schema migrations explicitly and verify them before accepting data. Restrict upload size/rate, validate JSON, and avoid trusting client-provided status without server-side checks.

Document deploy, rollback, schema migration, data export and retention. Test a failed upload, retry, duplicate and conflict case before large-scale runs.

## 9. Completion gate

The Flight Test Farm is complete only when:
- the runner executes the actual simulation;
- 40–80 complete runs are stored with commit/scenario/seed identity;
- raw telemetry exists in R2 and summaries/indexes in D1;
- retries and conflicts behave correctly;
- failures can be grouped and traced to a build/scenario;
- a comparison report identifies regressions;
- deployment and credentials are documented without exposing secrets.
