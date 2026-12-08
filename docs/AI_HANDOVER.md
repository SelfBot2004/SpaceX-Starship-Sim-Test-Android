# Asterion AI Development Handover

> **Mandatory entry point for every AI agent, coding assistant or developer taking over this repository.**
> Read this file, then read `AGENTS.md` and `docs/AI_INSTRUCTIONS.md` before making changes. You must keep these records current throughout your work and leave a usable handover when stopping.

## Last verified repository snapshot

- Repository: `SelfBot2004/SpaceX-Starship-Sim-Test-Android`
- Working branch: `development`
- Last checked branch HEAD: `20c2bdfe9e399505b5d92a74621b9d4e69c6dde8`
- Snapshot date: 8 December 2026 (UTC)
- Latest observed Actions run: [#1045](https://github.com/SelfBot2004/SpaceX-Starship-Sim-Test-Android/actions/runs/48178459007)
- Run #1045: **FAILED** on commit above. Do not treat the branch as green. Inspect the current run and raw job logs before deciding the exact cause or claiming a fix.
- Previous run #1044 was cancelled. The latest known state is therefore not a clean passing pipeline.
- No physical Galaxy A15 device validation or release APK is established by this snapshot.

Always refresh the branch HEAD, latest workflow runs, relevant logs and working tree before relying on this snapshot. This document is a checkpoint, not a substitute for checking GitHub.

## Current project direction and non-negotiable priorities

- Android-first Godot 4.x Asterion launch/flight simulator.
- Current approved simulation direction in `docs/DEVELOPMENT_PLAN.md` governs scope; read it before implementation.
- User wants Starship/Super Heavy and Saturn V developed in balanced, tiered waves so both can reach meaningful completion and QA together. Do not silently abandon one while completing the other.
- Saturn V is the first historic test vehicle before Neutron is advanced as a completed vehicle.
- Reuse components only when geometry, dimensions and engineering role genuinely match. Model variants as shared base assemblies plus explicit, evidence-backed patches; do not force incompatible parts to share.
- Autopilot must be fully optional/toggleable, with manual flight remaining viable.
- Recovery must be vehicle-specific and modular. Implement accurate parachute systems for capsules/vehicles that actually use parachutes; support tower catch, powered landing, runway recovery, splashdown and other applicable modes. Do not assign parachutes to vehicles that do not use them. Record canopy count/geometry, staged deployment, reefing, deployment envelope, opening loads, drift and terminal landing mode from traceable sources. Starship/Super Heavy recovery remains distinct from Apollo Command Module parachute recovery.
- The Apollo Command/Service Module and Lunar Module payload are distinct spacecraft elements; Saturn V itself is an expendable launch vehicle, not a parachute-recovered vehicle.
- Preserve the legal/free asset policy, attribution and AI-use disclosure requirements. No SpaceX logo or implied endorsement.
- Keep changes on `development` or an explicitly approved child branch. Do not merge to `main`, delete branches or rewrite history without explicit approval.

## Current known development state

These are repository/documentation claims at the snapshot above; verify implementation and test evidence before promoting any item to a verified-complete status.

### Implemented foundations / documented as present
- Godot Android application shell and arm64 debug export configuration.
- 2D SI-unit simulation architecture and flight simulation/control subsystems.
- Modular content registry, base Starship/Super Heavy pack and launch-site selection.
- Dual Starbase tower registry and initial catch-envelope logic.
- Family-bound flight-profile catalogue with reference-only gating for unimplemented families.
- Saturn V / Apollo 16 data and runtime assembly work, including three launch stages, payload representation, staging and a TLI-oriented flight plan.
- Starship/Super Heavy generation-specific catalogue/runtime baselines and paired stack configurations.
- QA test suite, campaign matrix, review council and Android CI workflow.

### Not yet established as complete
- End-to-end Starship mission and recovery reliability.
- Full Saturn V mission validation and later Apollo spacecraft mission phases.
- Complete vehicle-specific parachute/recovery subsystem.
- Full 40–80 complete-flight campaign with evidence.
- Ten-test physical Galaxy A15 acceptance suite.
- Successful final Android export, install and device performance validation.
- Release readiness.

## Immediate next actions

1. Refresh branch HEAD and inspect the latest GitHub Actions run; capture exact failed job, step, assertion and relevant log lines.
2. Inspect and fix the current end-to-end mission regression. Add a targeted regression test for the root cause; do not weaken assertions to make CI green.
3. Re-run the affected test and full CI. Record both failed and subsequent passing run IDs.
4. Continue the next balanced Starship + Saturn V development wave. Saturn V must remain ahead of Neutron in the vehicle completion queue.
5. Design/implement the shared, data-driven recovery contract with vehicle-specific modes. Research and verify parachute specifications before entering numerical values.
6. Update the QA register, vehicle matrix, development log and this handover after meaningful work and before handing off.

## Where to record work

- `AGENTS.md`: repository-wide mandatory rules for every agent.
- `docs/AI_INSTRUCTIONS.md`: detailed start/work/stop procedure and logging requirements.
- `docs/AI_HANDOVER.md`: concise current checkpoint and next exact actions.
- `docs/DEVELOPMENT_LOG.md`: append-only chronological record of work and decisions.
- `docs/QA_TEST_REGISTER.md`: append-only test outcomes and evidence.
- `docs/VEHICLE_COMPLETION_MATRIX.md`: per-family/per-variant implementation and verification status.
- `docs/DEVELOPMENT_PLAN.md`: scope, architecture and phase plan; update only when the plan itself changes.

## Handover update rule

At the end of every meaningful development wave, update the handover and relevant registers in the same work session. Before stopping for any reason, record: current branch and commit, files changed, what works, what failed, tests actually run, unresolved issues, and the exact next action. Never leave the next AI to infer whether an operation succeeded.
