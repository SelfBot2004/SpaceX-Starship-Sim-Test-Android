# Starship Flight Simulator — Implementation Handbook

**Purpose:** durable entry point for future ChatGPT agents, contributors and the project owner. Read this before planning or changing code.
**Baseline audited:** 7 December 2026
**Audited active implementation branch:** `feature/cinematic-camera-gameplay-qa-demo`
**Audited baseline commit:** `e8dad4792c3bf2909e9adcda832df2cd3b541737`
**Handbook branch:** `docs/implementation-handbook`
**Status:** planning and implementation instructions; not a claim that planned systems exist.

## 1. What we are building

An Android-first, physically coherent, 3D sandbox flight simulator focused on Starship and Super Heavy. Players can create and maintain four independent persistent Worlds, configure vehicles and missions, launch, fly manually or with autopilot, deploy payloads, return, land or catch vehicles, inspect, repair, refuel, restack and repeat.

This is not a career mode, tycoon, progression ladder or replay system. The player should be free to spawn/configure systems and experiment without an artificial unlock grind.

Initial device: Samsung Galaxy A15 5G, 4 GB RAM, Mali-G57 MC2. Aim for stable 720p/60 where the device can sustain it; provide a stable lower frame-rate and scalable-quality fallback. Do not promise performance until measured on the actual handset.

## 2. Read these guides in order

The [Master Feature Register](MASTER_FEATURE_REGISTER.md) is the canonical approved product backlog. It is intentionally broader than the immediate implementation queue and includes long-term lunar/Mars expansion. Use it to ensure features are not forgotten, but use the work order below to determine implementation dependencies and priority.

| Order | Guide | Use |
|---|---|---|
| 1 | [AGENTS.md](../AGENTS.md) | Non-negotiable repository rules |
| 2 | [Master Feature Register](MASTER_FEATURE_REGISTER.md) | Complete approved product scope and long-term ideas |
| 3 | [Implementation work order](IMPLEMENTATION_WORK_ORDER.md) | Dependencies, priorities and exit gates |
| 4 | [Ship flight physics and recovery](SHIP_PHYSICS_AND_RECOVERY_GUIDE.md) | Ship model, flight dynamics, thermal model, contact catch |
| 5 | [Super Heavy and two-stage stack](SUPER_HEAVY_AND_STACK_GUIDE.md) | Booster, staging, independent flight and recovery |
| 6 | [Worlds, payloads and sandbox content](WORLDS_PAYLOADS_AND_SANDBOX_GUIDE.md) | Four Worlds, catalogues, mission and orbital objects |
| 7 | [Facilities, research and assets](FACILITIES_RESEARCH_AND_ASSETS_GUIDE.md) | Starbase, Kennedy, Princess House, evidence and licensing |
| 8 | [QA, Android and release](QA_ANDROID_AND_RELEASE_GUIDE.md) | Automated tests, Galaxy A15 validation, release gates |
| 9 | [Flight Test Farm](FLIGHT_TEST_FARM_GUIDE.md) | Deterministic automated flights, telemetry and Cloudflare |

Existing detailed design/research documents remain authoritative for their subject matter; these guides explain how to implement and verify the work. If documents conflict, do not guess: record the discrepancy and reconcile the canonical plan before coding.

## 3. Audited baseline — what exists and what does not

The audit found a working Godot 4.4.1 Android ARM64 prototype, a Kotlin Android shell, CI workflows, a procedural Starship V3-inspired test vehicle, a simplified suborbital flight sequence, manual/autopilot controls, camera modes, atmosphere approximations, four-slot World persistence, facility profiles and a Mechazilla visual/gameplay prototype. Ten gameplay QA scenarios passed on the audited commit. The Android APK workflow also passed.

Important: passing ten QA scenarios does not mean ten complete end-to-end flights. CI does not prove Galaxy A15 performance or real Android file behaviour.

The current catch success routine is coordinate/envelope based and then snaps/freezes the Ship. It is not a true physics-contact catch. The orbital model is an experiment, not a validated orbital flight simulator. The content catalogue is not yet fully connected to the runtime. The Kotlin shell and Godot flight app are separate packages. Super Heavy is not yet a separate simulated vehicle. Payload deployment, persistent satellites/depot operations, full damage/repair, and 40–80 automated test flights are outstanding.

The existing data catalogue contains many vehicle, facility, flight-profile, failure and location records. A catalogue entry is not a playable feature. Treat only runtime behaviour with tests as implemented.

## 4. Product invariants

1. Exactly four persistent Worlds; no mutable state leaks between them.
2. SI units; 1 m = 1 Godot unit in physical scenes.
3. Ship and Super Heavy are separate rigid bodies and independent operational vehicles.
4. Manual/autopilot handoff must preserve state and be available per vehicle.
5. Recovery must be contact-driven and physically constrained.
6. Research facts carry provenance and confidence labels.
7. No SpaceX logo, false affiliation, or unlicensed redistributable asset.
8. Android is primary; desktop/headless CI supplements but never substitutes for phone testing.
9. Never describe approximations as engineering-validated simulation.
10. Every claimed completion has a reproducible test and evidence.

## 5. Status reporting

Every subsystem uses the lifecycle in `docs/DEVELOPMENT_ROADMAP.md`: PLANNED → IN DEVELOPMENT → IMPLEMENTED → AUTOMATED TESTED → DEVICE TESTED → RELEASED. Status is per feature, not per project. A model can be implemented while its flight physics remain planned. A test scene can pass while the full mission remains untested.

A future agent should begin each session by:
1. Reading `AGENTS.md` and this handbook.
2. Checking current Git branch, HEAD, open PRs and recent commits.
3. Reading the execution work order and the relevant system guide.
4. Inspecting actual runtime code and tests rather than trusting stale prose.
5. Reporting the exact task, files to change, risks and test plan before making broad changes.
6. Keeping the change scoped and the PR unmerged unless explicitly told otherwise.

## 6. Working baseline and existing branches

At audit time, the implementation branch was `feature/cinematic-camera-gameplay-qa-demo` at `e8dad4792c3bf2909e9adcda832df2cd3b541737`. PR #7 was draft/open. The Flight Test Farm work was on a separate draft branch `feature/flight-test-farm-cloudflare` and PR #6. Do not assume these refs remain current: check GitHub before every operation.

This handbook is being added on its own branch. It must not overwrite or merge the active gameplay or Cloudflare branches.

## 7. Definition of done

A subsystem is done only when:
- its runtime behaviour exists (not only a JSON record or design document);
- its data contracts and save/load behaviour are defined;
- automated unit/integration/regression tests pass;
- failure paths and edge cases are exercised;
- performance is measured on the target phone when applicable;
- credits, licences and evidence are documented;
- user-facing controls and diagnostics are usable;
- roadmap/status docs match the actual commit;
- known limitations are stated plainly.
