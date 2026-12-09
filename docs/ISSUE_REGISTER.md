# Asterion GitHub Issue Register

Durable issue index. GitHub issue threads contain full diagnosis, evidence, fix history and acceptance checklist. Search GitHub before creating a new issue. Never remove historical rows; mark RESOLVED with verified fix commit and CI run.

Updated: 2026-12-09 (CI #1088 evidence appended)

| Issue | Status | Area | Current state / next action |
|---|---|---|---|
| [#27](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/issues/27) | OPEN — BLOCKED | Starship/Super Heavy recovery | Parser defect fixed in faf3dc2; CI #1088 now executes the mission but records booster at [39,759 m, 0 m], 0 kg propellant and no catch; root cause investigation is next. |
| [#28](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/issues/28) | OPEN — RESEARCH | Saturn V SA-511 S-IC thrust | Reconcile runtime 38.881905 MN against NASA press-kit 34.357 MN at liftoff. Do not change runtime until conditions are resolved. |
| [#29](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/issues/29) | OPEN — IN PROGRESS | Saturn V Apollo 16 mission | Validate stage assembly and plan QA, then execute ascent, parking orbit, S-IVB restart, TLI and payload separation. |

## Fixed historical defects (kept for audit)

| Defect | Root cause | Fix | Verification state |
|---|---|---|---|
| FlightSimulator script load failure | Mis-indented booster telemetry assignment in simulation/flight_simulator.gd | [c2d8cd1](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/c2d8cd1f76dde5d5ab99889e39453882d4538ffc) | Subsequent CI passed earlier script-loading and focused tests; integrated acceptance remains unresolved. |
| End-to-end test parser failure | Godot could not infer booster_max_aero_deceleration in qa/test_mission_end_to_end.gd | [faf3dc2](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/faf3dc2cd787f615a2deb0d01cdaac49b0f22474) | Fix committed; successful current-head end-to-end run not yet observed. |

## Lifecycle

1. Create/reuse GitHub issue for every material unresolved item; add evidence and acceptance criteria.
2. Comment on the issue when new evidence or a fix appears; update this register and handover.
3. On fix commit, record root cause, commit URL, files and regression test. Mark FIXED — AWAITING VERIFICATION, not closed.
4. After acceptance passes, record exact CI run/commit/result, update QA and vehicle matrix, and close only when all criteria are met.
5. On regression, reopen or create a linked issue and preserve prior fix/pass history.


## Latest evidence update — 2026-12-09

- #27: CI #1088 is a reproduced gameplay failure. Ship touchdown true; booster at approx 39,759 m downrange at ground level, propellant 0 kg, no tower catch; mission remains waiting at BOOSTER_RECOVERY. Issue body contains full observed values and run link. NOT FIXED.
- #28 and #29 remain open without new verification evidence.
- Handover gate implementation commit: d58c838. CI #1089 is the first run exercising it and was still in progress at this checkpoint.


| CI tooling failure | Root cause | Fix | Verification state |
|---|---|---|---|
| Handover gate failed before tests in CI #1089 | Git safe.directory rejected the checkout due to container UID mismatch | Gate script adds current workspace path as safe before git diff | Fix committed in next checkpoint; awaiting CI validation |


## Latest handover gate status — 2026-12-09

- Git safe.directory issue seen in CI #1089 was corrected in [d722b45](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/commit/d722b450aa2e982fda93fd41f012c64941cf432b). CI #1091 is pending on that exact commit; not yet verified.
