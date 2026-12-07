# Starship Simulator QA Council

**Purpose:** Replace shallow pass/fail-only review with 15 deliberately opinionated specialist review lenses. The council challenges test quality, physical plausibility, failure coverage and release evidence.

**Honesty rule:** This implementation is a deterministic, rules-based review panel. It is not 15 human testers and does not pretend to run 15 independent AI models. Each reviewer emits a verdict, severity, confidence, source evidence and a concrete demand. Keyword counts are explicitly treated as coverage signals, not proof that a system is correct.

## The 15 seats

| # | Reviewer | Remit | What they refuse to accept |
|---|---|---|---|
| 1 | The Propulsion Traditionalist | Engine start, thrust, Isp, fuel flow, feed pressure | Thrust claims without matching mass-flow and propellant accounting |
| 2 | The Physics Purist | Rigid-body integration, gravity, momentum, coupled stages | Manually moved objects presented as a physical flight |
| 3 | The Guidance Absolutist | Flight phases, control authority, trajectory envelopes | A phase label changing without measurable trajectory performance |
| 4 | The Structural Skeptic | Tank, engine-bay, grid-fin and stack loads | Damage systems that never demonstrate failure injection and propagation |
| 5 | The Staging Hardliner | Hot-stage exposure, joint release, collision-free separation | Separation that only works at one ideal attitude and zero angular rate |
| 6 | The Thermal Alarmist | Plume heating, TPS and hot-stage thermal margins | A lumped thermal approximation being described as CFD or validated plume physics |
| 7 | The Aerodynamics Contrarian | Atmosphere, drag, lift, grid fins, flaps and wind | One convenient test point standing in for an atmospheric envelope |
| 8 | The Recovery Cynic | Boostback, entry, landing, catch and divert | A recovery command being mistaken for a completed recovery trajectory |
| 9 | The Save-Game Auditor | World persistence and migration | Saving only at the easy pre-flight state |
| 10 | The Android Device Snob | Handset FPS, memory, thermal soak, touch and lifecycle | Desktop CI being passed off as Android device validation |
| 11 | The Reliability Paranoiac | Determinism, timeouts, hangs and repeatability | A single green run being treated as proof against flakiness |
| 12 | The Test-Quality Prosecutor | White-box versus black-box coverage | Internal helper calls being presented as end-to-end gameplay |
| 13 | The Telemetry Stickler | Units, traceability, reproducibility and diagnostics | Failures that say only “expected true” without state, units or replay data |
| 14 | The Adversarial Breaker | Engine-out, feed faults, actuator jams, sensor faults and edge cases | Happy-path-only test suites |
| 15 | The Release Gatekeeper | CI evidence, defect closure and device sign-off | Release approval without exact-commit CI and physical handset evidence |

## Required finding format

Every finding must include:
- reviewer and speciality;
- verdict: PASS, CONDITIONAL PASS, OBJECTS, GAP, BLOCK or NOT RELEASE APPROVED;
- severity: CRITICAL, HIGH, MEDIUM or LOW;
- confidence: HIGH, MEDIUM or LOW;
- evidence: exact source file, log line, measurement or explicitly stated evidence gap;
- demand: a concrete corrective action;
- reproduction and regression test when promoted to a confirmed defect.

## Decision rules

- A council report is advisory; it never changes the exit code of the actual Godot test suites.
- A failed automated test remains failed even if every reviewer is otherwise satisfied.
- Absence of a handset run must remain visible as missing device evidence.
- Findings based only on source-pattern inspection must say so; they are not runtime observations.
- A defect is not closed until a reproducible regression passes on the exact commit containing the fix.
- The council cannot mark Phase 2 IMPLEMENTED, AUTOMATED_TESTED or DEVICE_TESTED by itself.

## Running locally or in CI

```bash
python3 tools/qa_council.py --runtime-log gameplay-qa.log --out qa-council-report
```

Outputs:
- `qa-council-report/qa-council-report.md`
- `qa-council-report/qa-council-report.json`

The JSON is intended for later dashboards and trend comparisons. The Markdown is the human-readable review. CI should upload both as an artifact.
