# Development Agent Rules

## Product direction
Build an Android-first, Starship/Super Heavy flight sandbox. The current approved direction is a 2D simulation plane with a 2.5D visual presentation, one Starbase/Earth setting, modular vehicle construction and physics-driven flight. Read `docs/DEVELOPMENT_PLAN.md` before proposing implementation.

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
- 720p is the initial target resolution; stable 30 FPS is the acceptance floor, with 60 FPS as an optimisation goal.
- Keep memory, draw calls, shader cost and scene complexity bounded.
- Avoid mandatory desktop-only build steps for routine iteration where possible.

## Research preservation
- Treat `data/`, `docs/research/`, `docs/assets/` and the retained technical studies as an evidence archive.
- Do not overwrite raw research to match game tuning.
- Add new research rather than silently changing source findings.


## Android and QA requirements
- Keep an installable Android application structure in the repository from the start.
- Android package ID is `com.selfbot2004.asterionlaunchsimulator`; display label is `Asterion Launch Simulator`; debug builds target arm64-v8a. The current export preset is version `0.2.0` / version code `2`.
- Local structured diagnostics and QA evidence must work offline. Cloudflare upload is optional and must not block gameplay.
- The 15-specialist review council is an evidence-based AI review layer, not a claim of human testing.
- Target 40–80 complete automated flight runs; unit tests do not count as flights.
- Keep a 10-test physical Galaxy A15 acceptance suite. CI/emulator/build success is not physical-device validation.
- Never mark blocked or unimplemented gameplay scenarios as passing. No fabricated flight, device, performance or upload results.
- Keep signing keys and credentials out of Git; release signing must use secure secrets.
