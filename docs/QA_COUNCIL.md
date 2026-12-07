# Starship Simulator — Executable QA Council

The council contains 15 deterministic specialist test batteries. Each battery launches one or more real Godot SceneTree regression scripts in a separate headless process, captures its exit code, duration and diagnostic output, and reports unmet specialist scenarios separately.

**Honesty rule:** These are 15 executable specialist test batteries, not 15 human testers or 15 independent AI models. A battery is not a full PASS merely because its mapped existing suite passes. If important scenarios remain uncovered, its verdict is PARTIAL_PASS.

## The 15 batteries

| # | Reviewer | Executed suites | Main challenge |
|---|---|---|---|
| 1 | Propulsion Traditionalist | Super Heavy vehicle | Engine ignition, thrust and propellant |
| 2 | Physics Purist | Integrated two-stage flight; stack controller | Coupled rigid-body behaviour and momentum |
| 3 | Guidance Absolutist | Autopilot; Starship flight systems | Guidance and phase transitions |
| 4 | Structural Skeptic | Super Heavy vehicle; integrated flight | Structural loads and damage |
| 5 | Staging Hardliner | Hot-staging ring; two-stage stack | Interlocks, release and separation |
| 6 | Thermal Alarmist | Hot-staging ring | Heat exposure and thermal state |
| 7 | Aerodynamics Contrarian | Flight model; research vehicle profiles | Atmosphere and control surfaces |
| 8 | Recovery Cynic | Booster catch; ocean recovery; recovery planner | Recovery envelopes and contact |
| 9 | Save-Game Auditor | World store; two-stage stack | Persistence and restoration |
| 10 | Android Device Snob | Physical-device report parser | Handset performance and lifecycle |
| 11 | Reliability Paranoiac | Hot-staging ring and catch, each run twice | Repeatability and timeouts |
| 12 | Test-Quality Prosecutor | Integrated two-stage flight | Black-box versus white-box coverage |
| 13 | Telemetry Stickler | Integrated flight; gameplay QA | Diagnostics and measurement quality |
| 14 | Adversarial Breaker | Booster, catch, World store and hot-stage suites | Failure and invalid-state handling |
| 15 | Release Gatekeeper | Scene smoke test plus council aggregation | Exact evidence and release gate |

## Verdicts

- **PASS:** all mapped executable suites passed and no known scenario gap is listed.
- **PARTIAL_PASS:** mapped suites passed, but important specialist scenarios remain uncovered.
- **FAIL:** a mapped suite failed or timed out. This blocks the council.
- **BLOCKED:** required evidence cannot be produced in the current environment, notably a physical Android handset run.

A green Godot suite does not turn a PARTIAL_PASS into PASS. The council never changes or overrides the underlying Godot exit codes.

## Reports

Each workflow run uploads:
- `qa-council-report.md` — readable findings, suite outcomes, acceptance criteria and uncovered scenarios.
- `qa-council-report.json` — machine-readable results for dashboards and regression comparisons.
- `gameplay-qa.log` — original gameplay regression log.

## Running

```bash
python3 -m py_compile tools/qa_council.py
python3 tools/qa_council.py --godot /path/to/Godot --project godot --runtime-log gameplay-qa.log --out qa-council-report
```

An optional `--android-device-report` JSON file can be supplied only when a real device test has been performed. It must contain `device_tested: true`, `device_model`, `build_id`, `cold_launch_s`, `fps_samples`, `memory_peak_mb`, `thermal_result`, `touch_result` and `suspend_resume_result`. Never fabricate this report.

## Defect workflow

1. Treat FAIL and TIMEOUT as defects. Preserve the scenario log.
2. Treat PARTIAL_PASS as an explicit coverage task, not a successful test.
3. Reproduce a failure and record expected versus observed values with units.
4. Find the first divergent physics tick or state transition; fix the cause, not the assertion.
5. Add a regression scenario to the responsible battery and rerun it plus the full council.
6. Keep Android DEVICE_TESTED separate from desktop CI.

## Dedicated fault-injection suites

Three specialist batteries now have dedicated Godot scripts and are executed directly by CI as well as by the council runner:

- `godot/tests/test_qa_physics_forensics.gd`: checks thrust-to-mass-flow accounting, oxidizer and methane consumption, mass depletion, engine failure/relight rejection, separation velocity increments and total linear-momentum conservation.
- `godot/tests/test_qa_structural_fault_injection.gd`: injects a named engine-out fault and an extreme axial-load case into the hot-staging ring; checks degraded thrust, latched engine health, structural damage and separation lockout.
- `godot/tests/test_qa_staging_fault_matrix.gd`: exercises invalid phase/interlock requests, zero-engine and zero-thrust ignition, duplicate ignition, exposure readiness, successful separation, momentum conservation and duplicate-separation rejection.

These are deterministic model-level fault-injection tests, not flight-certified structural analysis or plume CFD. The physics test verifies the implemented propulsion and impulse contracts; it does not yet prove a complete two-body six-degree-of-freedom flight trajectory. Any uncovered envelope or calibration work remains PARTIAL_PASS in the council.
