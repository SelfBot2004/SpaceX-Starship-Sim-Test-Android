# Instructions for AI Agents Working on Asterion

**These instructions are mandatory for every AI instance, coding agent and human developer.** They are project operating rules, not optional suggestions.

> STOP — on every new chat/session or context reset, read the complete live AGENTS.md, then the complete docs/AI_HANDOVER.md, then this complete file before any other repository action. Do not substitute a chat summary or memory. If you cannot read all three, do not modify the repository. The GitHub Actions gate rejects any pushed commit/PR that does not update docs/AI_HANDOVER.md. The PR template also requires explicit read attestation; CI cannot prove semantic reading.

## 1. Read before doing anything

1. Read `AGENTS.md`.
2. Read `docs/AI_HANDOVER.md`.
3. Read this file in full.
4. Read the relevant sections of `docs/DEVELOPMENT_PLAN.md`, `docs/VEHICLE_ASSEMBLY_IMPLEMENTATION_STATUS.md`, `docs/MODULAR_CONTENT_AND_MOD_API.md` and relevant research/QA documents.
5. Refresh the actual GitHub branch HEAD and latest Actions runs. Do not assume the handover's commit or run remains current.
6. Inspect the relevant source, tests and logs before proposing or changing code.

If these documents conflict, follow the latest explicit user decision, then repository-wide `AGENTS.md`, then the current development plan. Record and resolve documentation conflicts rather than silently choosing whichever is convenient.

## 2. You are responsible for maintaining project memory

### GitHub issue tracking is mandatory
- Search existing open and closed issues before creating a new issue; reuse the existing issue if it covers the same root cause or acceptance gap.
- Open an issue for every material unresolved defect, failure, missing acceptance criterion, research discrepancy or blocker. Include evidence, reproduction, impact and measurable acceptance criteria.
- Keep unresolved issues OPEN. Add comments for new evidence and fixes. Link fix commits, changed files, regression tests and exact CI runs. Do not close until acceptance is verified.
- Update docs/ISSUE_REGISTER.md whenever an issue is created, materially updated, fixed-but-unverified or resolved. Preserve historical failures.

Every AI that changes or tests the repository must update the project records. Do not assume a later AI will reconstruct your work from commit messages or chat history.

### At the start of a work session
- Record the starting branch and commit in your working notes.
- Check whether the prior handover matches the actual branch.
- Check the latest CI run and any unresolved failures.
- Identify the active development wave and exact next task.
- If the handover is stale or misleading, correct it before proceeding.

### During development
- Keep an accurate list of files changed and why.
- Record important decisions, alternatives rejected and constraints discovered.
- Track completed, in-progress, blocked and not-started tasks separately.
- Preserve failures and regressions as history. A fix adds a new result; it does not erase the old failure.
- Record research sources and evidence class for real-world vehicle data.
- Keep Starship/Super Heavy and Saturn V progress independently tracked and balanced in tiered waves.

### After each meaningful task or development wave
Update all applicable records:
- Append an entry to `docs/DEVELOPMENT_LOG.md`.
- Add every actual test/build/CI result to `docs/QA_TEST_REGISTER.md`.
- Update affected rows and evidence links in `docs/VEHICLE_COMPLETION_MATRIX.md`.
- Refresh the current state, latest verified commit, blockers and next actions in `docs/AI_HANDOVER.md`.
- Update `docs/DEVELOPMENT_PLAN.md` only when scope, architecture or phase definitions genuinely change.
- Update `AGENTS.md` only when a repository-wide rule changes.

### Before ending, handing off or losing context
Do not stop without a checkpoint. Update the handover with:
- exact branch and HEAD commit;
- last known successful and failed test runs;
- code/files changed;
- implemented but unverified work;
- known failures and blockers;
- research still required;
- next action written as a concrete task;
- any user decision still needed.

If unable to update GitHub, state that explicitly in the final response and provide the exact uncommitted changes/status. Never claim the log was updated if it was not.

## 3. Evidence and status rules

Use these statuses consistently:

- **NOT STARTED** — no implementation work yet.
- **IN PROGRESS** — active work exists but acceptance is incomplete.
- **IMPLEMENTED** — code/data exists and has been inspected; runtime correctness is not implied.
- **AUTOMATED TESTED** — relevant automated tests actually executed and passed; record run ID and commit.
- **DEVICE TESTED** — tested on physical target hardware; record device, OS, APK SHA, test results and measurements.
- **RELEASED** — approved release artifact exists and release checks are complete.
- **BLOCKED** — cannot proceed; state the dependency/reason.
- **FAILED** — an executed test or acceptance check failed.
- **PARTIAL** — some defined acceptance criteria pass and others do not.

Never use “complete”, “working”, “passed”, “fixed”, “tested” or “released” without matching evidence. Code written is not proof of runtime success. CI passing is not proof of physical-device operation. APK export is not proof of installation. A unit test is not a full flight. An AI review persona is not a human tester.

For each test record, include when available:
- test name/suite and exact command/workflow;
- branch, commit SHA, workflow run ID and URL;
- result and timestamp;
- failing assertion/step and concise log excerpt;
- artifact/log link;
- whether the run covers unit, integration, full-flight, export or device acceptance.

Do not fabricate missing details. Mark unknown values as unknown and return later to investigate.

## 4. Engineering and project constraints

- Follow docs/DEVELOPMENT_PLAN.md; current approved scope is Android-first Godot 4.x, strict 2D simulation/camera and a separate 2D orbital/trajectory map, while retaining the approved sprite-based 2.5D visual depth cues. No 3D scenes, meshes, cameras or physics.
- Use SI units internally and fixed-step simulation.
- Keep physics, rendering, UI and content data separated.
- Preserve deterministic regression tests.
- Recompute mass properties as propellant is consumed and stages separate.
- Preserve real-world evidence provenance; distinguish source-confirmed, observed, inferred/derived and game-tuned values.
- Do not invent vehicle masses, engine maps, dimensions, parachute parameters or performance figures.
- Preserve research archives; add new evidence rather than rewriting source findings.
- Reuse components only when geometry and role match. Variants inherit shared components plus explicit patches.
- Keep vehicle definitions data-driven and family/variant-bound.
- Keep unsupported vehicle families reference-only until their dynamics and runtime behaviour are implemented and tested.
- Never weaken tests, suppress failures or alter expected values solely to obtain a green CI run.
- Follow all code-reuse/licence restrictions in `AGENTS.md`.

## 4A. Approved product scope additions

- V1 includes four independently persistent Earth-based sandbox Worlds. They are not four different planets, a career mode or a replay system.
- Keep the full researched launch-location catalogue and release locations in phases; Starbase is the initial playable site.
- Advanced dynamic weather is a V1 requirement. Implement a bounded 2D time-varying weather/atmosphere model with wind/gusts, visibility and atmospheric conditions, moving cloud/weather layers, and launch/recovery constraints. Weather must influence relevant physics, not just visuals. Full CFD, real-time ocean fluid simulation and volumetric 3D clouds are not implied.
- Android is portrait-only at 720×1280, ARM64. Keep stable 30 FPS as the acceptance floor and 60 FPS as the optimisation target.
- Ten families are priority research targets (Saturn V, Falcon 9, Falcon Heavy, Titan II GLV, Soyuz, N1, New Glenn, New Shepard, Neutron and Electron), not a limit on the full vehicle catalogue.
- Audit reported totals of 41 variants and 67 mission profiles before treating them as facts. Reconcile research files, schemas and runtime registry.
- Build sourced technical dossiers for every variant. Classify each numerical value as confirmed, independently documented, observed, derived, game-tuned or unknown. Preserve source URLs/dates and raw research.
- Digitise historical telemetry only from traceable source data; preserve units, timestamps, transformations and gaps.
- Flight planner and live simulation must use compatible physics/guidance models and account for stage and propellant feasibility. Model engine ignition/shutdown/throttle/gimbal/restart/engine-out/fuel/reliability separately.
- Four-World save/load includes World state, vehicle designs, scenarios and telemetry/history. Track loading/main menu, Vehicle Hangar, Launch Sites, Flight Plans and Settings.
- Preserve Asterion colours graphite #10151B, titanium #E7EBEF and industrial grey #65717D; no company logos or implied endorsement.
- Add a three-minute core regression sweep and five-minute performance soak as supplementary tests. They do not replace full CI, the 40–80 complete-flight campaign or ten physical Galaxy A15 tests.

## 5. Vehicle development and recovery rules

- Develop Starship/Super Heavy and Saturn V in coordinated, tiered waves. Do not let one drift indefinitely behind the other.
- Complete Saturn V as the historic test vehicle before advancing Neutron as a completed vehicle.
- Starship/Super Heavy must retain its own vehicle-specific ascent, staging, orbital, entry, landing and booster-recovery behaviour.
- Saturn V is an expendable launch vehicle. Its Apollo spacecraft payload has separate spacecraft recovery and mission phases.
- Recovery is a shared framework with per-vehicle configuration, not one generic recovery behaviour.
- Implement parachutes only for vehicles that actually use them. Model vehicle-specific canopy count, canopy type/geometry/area, deployment sequencing and envelope, reefing, opening shock/load, suspension behaviour, failures, wind drift, atmosphere and terminal landing mode using sourced data.
- Support other appropriate recovery modes: tower catch, powered landing, runway landing, airbag, splashdown or expendable/no recovery. Do not force a vehicle into the wrong method.
- Do not mark a recovery mode accurate until its numerical inputs, visuals and tests have traceable evidence.

## 6. Test and delivery rules

- Run focused tests first, then the full relevant suite.
- Inspect complete failing logs before editing.
- After a fix, rerun the failing test and all relevant regression tests.
- Keep the 40–80 complete-flight campaign target distinct from unit/integration tests; a single end-to-end test is not a campaign.
- Maintain the ten-test physical Galaxy A15 acceptance suite. Emulator and CI results do not count as physical-device testing.
- Keep Android debug/release signing credentials out of Git.
- Never upload private logs or secrets to external services without explicit user approval.
- Do not merge to `main` or publish a release without explicit user approval.

## 7. Required end-of-session report

The user-facing handover must be concise and factual:
1. What changed (with commit).
2. What actually passed.
3. What failed or remains unverified.
4. Current branch/commit and latest CI run.
5. Exact next task.
6. Confirm which GitHub logs/registers were updated.

The repository is the durable source of truth. Chat messages are not a substitute for updating it.


## 9. Ten-minute check-in, code submission and handover cadence

The user wants a practical shift handover: a worker should be able to put the tools down, leave the job in a known state, and the next worker should pick up the correct tool and continue without guesswork.

### Every 10 minutes during an active session

1. Send the user a concise progress check-in: exact task, concrete progress, files touched, tests/results, blockers and next action.
2. Finish and commit the coherent code submission reached in that interval. Include relevant tests and project records where practical. Prefer small, reviewable commits.
3. If the change is incomplete or unsafe to treat as done, label it WIP or leave it uncommitted; list exact files, incomplete behaviour and risks. Never label WIP as implemented or tested.
4. Immediately update docs/AI_HANDOVER.md with exact new HEAD, commit URL, branch, files changed, test commands/results, active CI link, exact point reached and next action.
5. Append to docs/DEVELOPMENT_LOG.md and docs/QA_TEST_REGISTER.md where appropriate. Preserve failures; append new outcomes rather than erasing history.

### Required handover quality

The handover is an operational job sheet, not a vague project summary. It must let a replacement AI resume without asking what the previous AI was doing. Include:
- Exact repository URL, branch, HEAD SHA and commit link.
- Exact active task/development wave; what was inspected, changed and deliberately not changed.
- Current task status using the project status vocabulary.
- Files changed and purpose of each; direct links to source, tests, plans, research and data.
- Exact test commands, run IDs, URLs, outcomes and relevant log excerpts. Explicitly state when a test was not run.
- Current blocker/root-cause status, evidence, unproven hypotheses and things that must not be changed.
- One ordered concrete next action, followed by dependent steps.
- Compact repository map showing app code, simulation, tests, data, vehicle definitions, assets, Android config and docs.
- Newest CI status and its commit SHA. Distinguish old-run results from validation of current HEAD.

### Session boundary limitation

Ten-minute check-ins are required while the agent is actively working in an open session. The agent cannot guarantee autonomous background wake-ups, messages or continued execution after the session/app closes. Never claim background monitoring is active. The committed checkpoint and detailed handover provide continuity between sessions.
