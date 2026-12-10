# Development Agent Rules

## Product direction
Build Asterion as an Android-first, 2D physics-driven spaceflight sandbox with a strict 2D camera and orbital/trajectory map, using the approved sprite-based 2.5D visual depth cues, four persistent Earth-based Worlds, a phased launch-location catalogue and advanced dynamic weather in V1. Read `docs/DEVELOPMENT_PLAN.md` before proposing implementation.

## Work discipline
- Work only on `development` or a specifically approved child branch.
- Never push to `main`, merge a pull request, delete legacy branches, or rewrite Git history without explicit approval.
- Make small, reviewable commits with one coherent purpose.
- Do not claim a build, test, APK install or device test passed unless it was actually run and its result observed.
- Prefer a minimal working vertical slice over scaffolding many incomplete systems.
- Keep simulation state, visual presentation, UI and content data separated.
- Use a fixed simulation timestep and explicit units (SI internally).
- Recompute mass properties as propellant is consumed and stages are separated.
- Keep the simulation deterministic enough for repeatable regression tests.
- Use real vehicle data only with source and evidence classification; distinguish confirmed, observed, inferred and game-tuned values.
- No fake telemetry, fake test results, or invented performance figures.

## Code reuse
- Inspect the exact upstream files and commit before copying or porting.
- Verify the licence applies to the exact files being reused; check subdirectory licences and asset/data terms separately.
- Preserve required notices and record source URL, commit SHA, file paths, licence, modifications and destination.
- Do not copy code with no licence, AGPL code, or proprietary SFS assemblies into this project without a separately approved licensing decision.
- Prefer small algorithm ports over wholesale framework imports.
- Do not import Unity-specific projects or large frameworks just because they are open source.
- Never copy SFS proprietary code, assets, game data or reverse-engineered assemblies.

## Android constraints
- Optimise for the Samsung Galaxy A15 5G class of device.
- Android is portrait-only at 720×1280 (720p-class), with ARM64 debug builds. Stable 30 FPS is the acceptance floor; 60 FPS is an optimisation goal. Avoid mandatory desktop-only iteration.
- Keep memory, draw calls, shader cost and scene complexity bounded.
- Avoid mandatory desktop-only build steps for routine iteration where possible.

## Research preservation
- Treat `data/`, `docs/research/`, `docs/assets/` and the retained technical studies as an evidence archive.
- Do not overwrite raw research to match game tuning.
- Add new research rather than silently changing source findings.


## Android and QA requirements
- Keep an installable Android application structure in the repository from the start.
- Android package ID is `com.selfbot2004.starshipflightsandbox`; debug builds target arm64-v8a.
- Local structured diagnostics and QA evidence must work offline. Cloudflare upload is optional and must not block gameplay.
- The 15-specialist review council is an evidence-based AI review layer, not a claim of human testing.
- Target 40–80 complete automated flight runs; unit tests do not count as flights.
- Keep a 10-test physical Galaxy A15 acceptance suite. CI/emulator/build success is not physical-device validation.
- Never mark blocked or unimplemented gameplay scenarios as passing. No fabricated flight, device, performance or upload results.
- Keep signing keys and credentials out of Git; release signing must use secure secrets.


## Mandatory AI handover and development logging

**Hard session-start gate:** before any repository tool call, file inspection, planning, coding or test, every AI agent MUST read AGENTS.md in full, then the live docs/AI_HANDOVER.md in full, then docs/AI_INSTRUCTIONS.md in full. Do this again at the start of EVERY new chat/session and after every context reset. Do not rely on chat summaries, saved memory, earlier context windows or a previous agent's claim. Then refresh actual branch HEAD, open issues and latest CI. If the files cannot be read, STOP repository work. The CI gate requires docs/AI_HANDOVER.md to change in every pushed commit/PR; the PR template requires explicit read attestation. CI cannot prove semantic reading, but this combination makes omissions visible and blocks submissions that leave the handover untouched.

Every agent that changes code, data, research or tests MUST:
- append a dated entry to `docs/DEVELOPMENT_LOG.md`;
- record every executed test/build/CI outcome, including failures and cancellations, in `docs/QA_TEST_REGISTER.md`;
- update `docs/VEHICLE_COMPLETION_MATRIX.md` for affected vehicles/subsystems;
- refresh `docs/AI_HANDOVER.md` with the exact current commit, verified state, unresolved blockers and next concrete action;
- preserve historical failures and distinguish implemented from automated-tested, device-tested and released;
- leave a checkpoint before stopping or handing off.

This is mandatory even when work is incomplete or a test fails. Never claim the logs were updated unless the GitHub commit confirms it. If logging cannot be committed, disclose that and provide the exact pending changes. The repository documents, not chat history, are the durable project memory.

## Approved product scope additions (2026-12-08)

- V1 requires four independently persistent Earth-based sandbox Worlds/save states. This does not imply career mode, replay mode or four different planets.
- Keep the full researched launch-location catalogue in project data; release locations in phases. Starbase is the initial playable location.
- Keep strict 2D simulation, 2D camera presentation and a separate 2D orbital/trajectory map. Preserve the existing sprite-based 2.5D visual depth cues; do not introduce 3D scenes, meshes, 3D cameras, 3D physics or a 360-degree free camera.
- Advanced dynamic weather is a V1 requirement. Implement mobile-bounded, time-varying 2D wind/gust and atmospheric/visibility fields, moving cloud/weather layers and launch/recovery constraints. Weather must affect relevant flight and recovery calculations, not visuals alone. Full CFD, real-time fluid simulation and volumetric 3D clouds are not implied.
- Research and catalogue the full vehicle family/variant set. Ten families are priority deep-research targets, not a cap on the catalogue. Audit reported totals such as 41 variants and 67 profiles against actual data and runtime registration before reporting them as facts.
- Technical dossiers must source dimensions, mass, propellant, engines, thrust/ISP, staging, performance, mission and recovery data. Classify evidence and digitise historical telemetry only where traceable source data exists.
- Preserve 40–80 complete automated flights and ten physical Galaxy A15 acceptance tests as separate gates. Add a three-minute core regression sweep and five-minute performance soak as supplementary tests.

## Ten-minute work-cycle and handover cadence

- During an active development session, check in with the user at least every 10 minutes. Give a factual update: task, completed work, current work, files changed, tests/results, blockers and next action. Do not send empty progress messages.
- At each checkpoint, finish and commit the coherent code submission completed in that interval where possible. Include relevant tests and project records in the same checkpoint commit where practical. Keep commits small and reviewable.
- If a change is incomplete or unsafe to submit as complete, label it WIP or leave it uncommitted and state exact files, unfinished behaviour and risks. Never claim a code submission was made when it was not.
- Immediately after each code commit, refresh docs/AI_HANDOVER.md with exact branch/commit, files changed, tests/results, blocker and next concrete action. Append to DEVELOPMENT_LOG.md and QA_TEST_REGISTER.md as applicable.
- The handover must include direct GitHub links to the branch, latest commit, active workflow, failing test, relevant source files, plans/research and a compact repository map.
- Before stopping or losing context, perform a final checkpoint and handover update, even if the larger feature remains unfinished.
- This cadence applies while an AI session is actively running. ChatGPT cannot guarantee autonomous wake-ups, messages or continued work after the session ends or the app closes. Never claim background check-ins are running; committed handovers bridge sessions.


## GitHub issue lifecycle — mandatory

- Search existing open and closed issues before creating a new one; avoid duplicates.
- Create/reuse a GitHub issue for every material unresolved defect, failed acceptance criterion, research discrepancy or blocked subsystem. Include evidence, root cause if known, impact, next steps and measurable acceptance criteria.
- Keep unresolved issues OPEN. Never close an issue because code was written or a test was added.
- Every fix must be linked in the issue thread with root cause, fix commit SHA/link, changed files, regression test and exact CI run/result. Preserve historical failures.
- Maintain docs/ISSUE_REGISTER.md as the index of open, blocked, fixed-but-unverified and resolved issues. GitHub issue threads retain full history.
- Close only after all acceptance criteria are verified. Update handover and logs whenever issue state changes.
