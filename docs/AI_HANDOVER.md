# Asterion AI Development Handover

> **Mandatory entry point for every AI agent, coding assistant or developer taking over this repository.**
> Read this file, then read `AGENTS.md` and `docs/AI_INSTRUCTIONS.md` before making changes. You must keep these records current throughout your work and leave a usable handover when stopping.

## Last verified repository snapshot

- Repository: `SelfBot2004/SpaceX-Starship-Sim-Test-Android`
- Working branch: `development`
- Last repository HEAD inspected immediately before this final handover update: `dc6dc15349027fcd69815b928afbf5edefae5a09`. This handover refresh is committed separately; refresh the branch HEAD before relying on this historical checkpoint.
- Latest source-code commit currently identified: `20c2bdfe9e399505b5d92a74621b9d4e69c6dde8` (8 Dec 2026, 22:37 UTC).
- Commits after the source-code commit are documentation-only handover/logging updates. No later simulation/vehicle source changes were found in the checked commit history.
- Latest workflow observed at final refresh: [#1056](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48184338842), run ID `48184338842`, on documentation commit `dc6dc15349027fcd69815b928afbf5edefae5a09`; status was **in progress**. It does not validate any subsequent handover-only commit.
- Runs #1052–#1055 were cancelled or superseded during successive documentation pushes. No completed CI result for the handover commit itself was observed at the final refresh.
- Previous source validation [#1045](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48178459007) **FAILED** on source commit `20c2bdfe9e399505b5d92a74621b9d4e69c6dde8`.
- No successful APK artifact or physical Galaxy A15 device validation has been established.
- This documentation refresh creates another commit and may trigger CI asynchronously. No result for that new commit is recorded in this snapshot. **Refresh branch HEAD and latest workflow runs before continuing**; do not assume any pending/in-progress run above validates the current HEAD.

## Exact current test state

Workflow #1045, job `validate-and-export`:
- Steps 1–24 passed. These included project verification/import, startup smoke, sprite asset/manifest checks, simulation contracts, flight model, integrated flight execution, family-bound profiles, staging, engine cluster/gimbal, orbital mechanics and guidance, landing guidance, booster recovery guidance, dual catch towers, modular content registry, shared component/variant checks, aerodynamic model and entry guidance.
- Step 25, end-to-end mission, failed on: `Default mission completes ship return and safe touchdown`.
- Telemetry: active stage `starship`; altitude `156326.953125 m`; speed `7580.74267578125 m/s`; max altitude `195000.125 m`; sim time `6763.20000000707 s`; `landed=false`; `booster_separated=true`; `booster_recovery_seen=true`; `booster_catch_seen=false`; `entry_guidance_seen=true`; `orbital_guidance_seen=true`; `plan_running=true`.
- Therefore the integrated mission did not complete Ship touchdown and did not observe booster catch. The root cause is not yet established.
- Android debug APK export was skipped after the mission test failed; artifact upload found no APK/checksum. Do not claim a build artifact exists.
- Full detail and evidence URL are in `docs/QA_TEST_REGISTER.md`.

## Current project direction and non-negotiable priorities

- Android-first Godot 4.x Asterion launch/flight simulator.
- `docs/DEVELOPMENT_PLAN.md` governs approved scope; read it before implementation.
- Develop Starship/Super Heavy and Saturn V in balanced, tiered waves so both reach meaningful completion and QA together. Do not silently abandon one.
- Saturn V is the first historic test vehicle before Neutron is advanced as a completed vehicle.
- Reuse components only when geometry, dimensions and engineering role genuinely match. Variants inherit shared base assemblies plus explicit, evidence-backed patches.
- Autopilot must be fully optional/toggleable; manual flight must remain viable.
- Recovery must be vehicle-specific and modular. Implement accurate parachute systems only for vehicles that actually use them; also support tower catch, powered landing, runway recovery, splashdown and other applicable methods. Record canopy count/geometry, staged deployment, reefing, deployment envelope, opening loads, drift and terminal landing mode from traceable sources. Starship/Super Heavy recovery is distinct from Apollo Command Module parachute recovery.
- Saturn V is an expendable launch vehicle, not a parachute-recovered vehicle. Apollo CM parachutes apply to the spacecraft payload/recovery phase, not the Saturn V rocket.
- Preserve legal/free asset policy, attribution and AI-use disclosure. No SpaceX logo or implied endorsement.
- Keep changes on `development` or an explicitly approved child branch. Do not merge to `main`, delete branches or rewrite history without explicit approval.

## Current known development state

Treat these as documented/code/test evidence, not blanket proof of vehicle completion.

### Foundations and focused test coverage
- Godot Android application shell and arm64 debug export configuration.
- 2D SI-unit simulation architecture and flight simulation/control subsystems.
- Modular content registry, base Starship/Super Heavy pack and launch-site selection.
- Dual Starbase tower registry and initial catch-envelope logic.
- Family-bound flight-profile catalogue with reference-only gating for unimplemented families.
- Saturn V / Apollo 16 data and runtime assembly work, including three launch stages, payload representation, staging and a TLI-oriented flight plan.
- Starship/Super Heavy generation-specific catalogue/runtime baselines and paired stack configurations.
- CI #1045 focused tests for staging, propulsion, orbital/entry/landing guidance, booster recovery guidance, catch towers, modular content and shared component/variant contracts passed.
- Prior conversation records report a Godot Prototype Validation pass and saved work on variant-specific flight-plan/autopilot compatibility, Starship bellyflop/landing, Saturn V Apollo ascent/staging telemetry, Falcon 9 recovery, New Shepard booster/capsule recovery and Electron parachute/aerial recovery. Treat those as historical reported progress only; refresh current files and verify before promoting to tested/complete.

### Not established as complete
- End-to-end Starship mission and recovery reliability (current CI mission fails).
- Actual Super Heavy tower catch in integrated mission.
- Full Saturn V mission validation and later Apollo spacecraft mission phases.
- Complete vehicle-specific parachute/recovery subsystem and per-vehicle sourced numerical data.
- Full 40–80 complete-flight campaign with telemetry/evidence.
- Ten-test physical Galaxy A15 acceptance suite.
- Successful final Android export, install and device performance validation.
- Release readiness.

## Immediate next actions — do these in order

1. **Refresh GitHub first:** read actual `development` HEAD, latest Actions runs and any active job results. Documentation commits have triggered/cancelled several workflows; only the newest run for the newest commit is relevant to current CI status.
2. Inspect `qa/test_mission_end_to_end.gd`, the default mission flight plan, `simulation/flight_simulator.gd`, entry/landing guidance and booster recovery/catch integration. Reproduce the failing assertion from #1045 and identify the real root cause.
3. Fix the mission integration so Ship return/touchdown and booster catch complete as intended. Add targeted regression coverage; do not weaken the end-to-end assertion or fake success.
4. Run the focused failing test, related landing/recovery tests, then the full CI workflow. Record all run IDs, outcomes, exact logs and APK export result in `docs/QA_TEST_REGISTER.md`.
5. Continue the next balanced Starship + Saturn V development wave. Validate Saturn V ascent, staging, orbit/restart and TLI while Starship mission/recovery is being repaired. Keep Neutron behind Saturn V in completion priority.
6. Design/implement the shared data-driven recovery contract. Research exact parachute specifications from authoritative sources before setting vehicle-specific numerical values. Add dedicated recovery tests and then full mission tests.
7. Update `docs/DEVELOPMENT_LOG.md`, `docs/QA_TEST_REGISTER.md`, `docs/VEHICLE_COMPLETION_MATRIX.md` and this handover after each meaningful wave and before stopping.

## Where to record work

- `AGENTS.md`: repository-wide mandatory rules for every agent.
- `docs/AI_INSTRUCTIONS.md`: detailed start/work/stop procedure and mandatory logging.
- `docs/AI_HANDOVER.md`: concise current checkpoint and exact next actions.
- `docs/DEVELOPMENT_LOG.md`: append-only chronological record.
- `docs/QA_TEST_REGISTER.md`: append-only test/build/CI/device results.
- `docs/VEHICLE_COMPLETION_MATRIX.md`: per-family/per-variant and subsystem status.
- `docs/DEVELOPMENT_PLAN.md`: approved scope, architecture and phases.

## Handover update rule

At the end of every meaningful development wave, update the handover and relevant registers in the same work session. Before stopping, record exact branch/commit, files changed, what works, what failed, tests actually run, unresolved issues and the next concrete action. Never leave the next AI to infer whether an operation succeeded.
