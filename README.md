# Starship Flight Sandbox

An Android-first, SFS-inspired Starship and Super Heavy flight sandbox. The project is restarting around modular vehicle construction, approachable physics-driven flight, rapid iteration and selective reuse of properly licensed open-source code.

## Current direction

- Godot 4.x remains the intended engine; no engine migration is approved.
- The simulation is 2D in a single flight plane, with a 2.5D visual presentation.
- The initial environment is one Starbase/Earth setting.
- The first playable path prioritises vehicle assembly, launch, staging, orbital flight, Starship entry/landing and Super Heavy recovery.
- Build from working, narrow systems. Do not build a large simulation framework before the first complete flight loop.
- Rocket, launch-pad and mission feature content is being moved into versioned data packs; the base game retains ownership of simulation and safety-critical interfaces.

## Research archive

The `data/` directory and `docs/research/`, `docs/assets/`, and retained technical reference documents contain the earlier Starship research. They are reference material, not proof that any feature has been implemented.

Start with:
- [Development plan](docs/DEVELOPMENT_PLAN.md)
- [Code reuse audit](docs/CODE_REUSE_AUDIT.md)
- [Research archive index](docs/RESEARCH_ARCHIVE_INDEX.md)
- [Modular content and future mod API](docs/MODULAR_CONTENT_AND_MOD_API.md)

## Licence and provenance

This project must not copy Spaceflight Simulator's proprietary source code, assets, branding or extracted game files. Third-party code is considered for reuse only after checking the exact repository, commit, licence, dependencies and Android/Godot compatibility. Every incorporated component must be recorded in a third-party notices register.


## Android application and QA foundation
The new branch now contains the initial Godot application shell, Android export preset, structured local diagnostics, CI smoke test and QA configuration. See [Android package setup](android/README.md), [QA system](qa/README.md) and [physical-device acceptance](qa/DEVICE_ACCEPTANCE.md). The APK is not yet built or device-tested.
