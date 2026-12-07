## Vehicle visual fidelity

Ship and Super Heavy construction detail targets, ring-course counts, weld treatment, prototype weathering, variant grid fins and KSP reference/licensing rules are documented in [docs/VEHICLE_VISUAL_FIDELITY_GUIDE.md](docs/VEHICLE_VISUAL_FIDELITY_GUIDE.md). These are procedural reconstructions with explicit evidence limits, not SpaceX CAD. The imported V3 Ship model is `SpaceX Starship Block 3` by Clarence365 (CC BY 4.0); attribution, processing and its incomplete 13-engine Booster subtree are documented in [docs/ASSET_LICENSE_AND_SCALE_PIPELINE.md](docs/ASSET_LICENSE_AND_SCALE_PIPELINE.md).

# Starship Flight Simulator

A sandbox-first, fully 3D Starship and Super Heavy flight simulator project for Android, initially targeting the Samsung Galaxy A15 5G.

> **Unofficial fan project.** This project is not affiliated with, endorsed by, sponsored by, or approved by SpaceX, NASA, or any other launch provider. SpaceX, Starship, Super Heavy, Raptor and related names and marks belong to their respective owners. Product names are used only to identify the real-world subject being studied.

## Visual identity

The project uses the plain title **Starship Flight Simulator** and an original heat-shield-inspired tile motif. The mark is a tessellating field of staggered hexagons with dark ceramic and stainless-grey tones and a restrained signal-orange accent. It deliberately avoids SpaceX logos, wordmarks and corporate visual identity. The same independent motif is used on the title screen and Android launcher icon.

## Android V1

The repository includes a native Android beta title-screen shell and a separate Godot 4 flight-test prototype. The Godot project now has selectable research-informed V1/V2/V3 Ship profiles and SN high-altitude prototypes, a 20-record in-game flight-history browser, optional historical failure challenges, SN landing-leg touchdown, V1/V2 offshore splashdown, and V3 tower-catch or ocean-return recovery. V2 has its own reconstructed forward-flap arrangement; the optional SN11 challenge applies a qualitative low-visibility weather preset. Controlled and hard splashdowns remain afloat in the simulation only; no real-world vessel recovery or tow operation is modelled. Recovery physics remain explicitly game-tuned and are not a validated digital twin. A standalone ARM64 Android beta APK has been exported and signature-verified; the original Kotlin APK remains the menu/diagnostics shell. See [Android V1 details](docs/ANDROID_V1.md), and the [APK handler and verifier](tools/README_APK.md). A GitHub Actions workflow builds and verifies a development APK. The app includes user-controlled, AI-readable diagnostics exports; see [the diagnostics format](docs/AI_READABLE_DIAGNOSTICS.md).

## AI transparency

Starship Flight Simulator is developed with assistance from artificial intelligence tools. AI is used as a development aid for brainstorming, technical planning, research assistance, code generation, debugging and documentation. AI-assisted contributions are reviewed and evaluated as part of the development process. AI tools do not replace engineering judgement, testing, source verification or responsibility for the final product. Simulation behaviour, technical claims, third-party materials and licensing requirements must be checked rather than assumed to be correct simply because an AI system suggested them. We believe players and contributors deserve transparency about how the project is developed. AI involvement is openly acknowledged rather than hidden. See [CREDITS.md](CREDITS.md) for the full statement, also available in the Android app's Credits & Licences screen.

## Project status

This repository currently contains the living design and technical plan. Features described in the plan are intended/planned unless explicitly identified as implemented and tested. Do not interpret design notes, research references, or prototype code as a claim that a complete simulator or verified Android build exists.

- [Master game plan](docs/GAME_PLAN.md)
- [Godot prototype status and limitations](docs/GODOT_PROTOTYPE_STATUS.md)
- [Godot flight test quick start](docs/GODOT_TEST_FLIGHT_GUIDE.md)
- [Cinematography and camera direction study](docs/CINEMATOGRAPHY_AND_CAMERA_DIRECTION_STUDY.md)
- [Research sources, licences and attribution register](docs/RESEARCH_SOURCES.md)
- [Research-driven vehicle profiles, historical handling, optional failures and landings](docs/RESEARCH_DRIVEN_VEHICLE_IMPLEMENTATION.md)
- [Project credits and third-party notices](CREDITS.md)
- [In-game credits screen specification](docs/CREDITS_SCREEN_SPEC.md)

## Research and attribution

The project studies publicly available flight telemetry, technical analysis, simulation approaches and mission data. We aim to credit every researcher, developer, dataset publisher, asset creator and upstream project whose work materially informs or is incorporated into this simulator.

The [research register](docs/RESEARCH_SOURCES.md) records source links, authors where known, observed licence status, intended research use and restrictions. It distinguishes:
- **Research reference:** inspected for ideas, comparisons or factual cross-checking; no source code or assets copied.
- **Data reference:** values or trends consulted for analysis; redistribution or bundling is not assumed to be permitted.
- **Code or asset reuse:** only allowed after checking the exact upstream licence and satisfying its conditions. Required notices and licence texts will be retained.
- **Unclear rights:** no copying, bundling, modification or redistribution until permission/licensing is confirmed.

A credit or link is not a substitute for permission. A repository being public on GitHub does not automatically make its code, data, images, models, videos or other assets free to reuse.

## Technical direction

- Engine: Godot 4.4.1. The current flight-test project selects the Mobile renderer in `godot/project.godot`; final renderer/quality validation remains pending a physical Galaxy A15 5G benchmark (including Mobile/Vulkan versus Compatibility/OpenGL ES).
- Platform: Android first; target device and performance budgets are documented in the master plan.
- Core focus: manual and assisted flight, ascent, staging, orbital operations, re-entry, landing, booster/ship recovery, Mechazilla catches, servicing and reuse.
- Sandbox model: exactly four independent persistent Worlds.
- Development priority: a reliable Earth flight and recovery loop before expanding to the wider Solar System.

## Accuracy and data policy

Public broadcast telemetry is not the same as internal vehicle telemetry. OCR-extracted or community-estimated data may contain gaps, smoothing, unit ambiguity, transcription errors and modelling assumptions. It must be validated against independent sources and labelled by evidence class (verified, measured/estimated, inferred or game-designed).

Vehicle performance values in the game plan are provisional tuning anchors unless explicitly backed by a cited public source. We do not claim access to confidential SpaceX engineering data or reproduce it.

## Research sources and credits

The research programme includes:
- NASA Technical Reports Server (NTRS) and NASA public technical publications.
- NASA public media, imagery, scientific datasets and 3D resources, subject to item-level usage checks.
- FAA licensing, environmental and public mishap-investigation records.
- SpaceX official public Starship updates and flight-test materials, used as factual references unless reuse rights are explicitly granted.
- Community telemetry extraction projects and independent simulation/physics repositories.
- Individually licensed 3D models, textures, UI assets, fonts, sound effects and music.

See [docs/RESEARCH_SOURCES.md](docs/RESEARCH_SOURCES.md) for the detailed source bibliography, licence status, asset-attribution template and usage rules. The in-game credits page and release-package notices will be populated from this register as material is actually incorporated. A source being listed here does not mean its files have been copied or approved for redistribution.

## Legal and trademark notice

This is an independent, unofficial fan project. It does not represent SpaceX or NASA. No affiliation or endorsement is implied. Third-party works remain the property of their respective authors and rights holders. The project will not redistribute third-party material merely because it is publicly viewable.

The repository's own licence, if/when one is selected, will apply only to original project material owned by the project author; it cannot override third-party licences or grant rights in third-party material.

## Development and Android test build

The practical task queue and phone installation procedure are tracked in [the Development Roadmap](docs/DEVELOPMENT_ROADMAP.md#immediate-build-and-install-runway-small-verifiable-tasks). The current Godot flight-test APK is a separate ARM64 test application; see [the Godot test-flight guide](docs/GODOT_TEST_FLIGHT_GUIDE.md) and [the Android V1 notes](docs/ANDROID_V1.md) before installing or updating it.

## Machine-readable simulation data

The complete catalogue inventory, cross-catalogue findings, runtime gaps and integration sequence are recorded in the [Content Library Audit](docs/CONTENT_LIBRARY_AUDIT_2026-12-06.md). All current JSON catalogues are registered in the data manifest and checked by the content validator; this does not mean they are loaded by the Godot runtime yet.

The initial data-driven content package is in [`data/`](data/README.md). It includes vehicle and engine catalogs, launch complexes, recovery profiles, historical flight records, failure scenarios, orbital operations, simulation-system definitions and the four-World persistence contract. See [`docs/GAME_PLAN.md`](docs/GAME_PLAN.md) and [`docs/STARSHIP_FLIGHT_TELEMETRY_DATABASE.md`](docs/STARSHIP_FLIGHT_TELEMETRY_DATABASE.md) for implementation and evidence rules. The data is not yet loaded by the Android app; it is a structured development asset awaiting runtime integration. See the [repository logic audit and bug-fix record](docs/REPOSITORY_AUDIT_AND_BUGFIXES_2026-12-05.md) for confirmed defects, corrections and remaining engineering gates.


## Complete product scope

The full approved feature wishlist is now maintained in the [Master Feature Register](docs/MASTER_FEATURE_REGISTER.md). It covers the application, four Worlds, vehicles, two-stage flight, physics, guidance, mission control, controls, cameras, Earth facilities, ground operations, recovery, environment, payloads, orbital operations, long-term lunar/Mars expansion, damage/maintenance, mission planning, research, analytics, audio, visual effects, accessibility, Android performance, architecture, QA, modding and advanced engineering tools. Inclusion means PLANNED, not implemented. The delivery sequence prioritises a complete and physically coherent Earth simulator before beyond-Earth expansion.

## Implementation handbook

Before changing code, read [AGENTS.md](AGENTS.md) (repository root) and the [Implementation Handbook](docs/IMPLEMENTATION_HANDBOOK.md). The handbook links the ordered work plan and system-by-system implementation guides for Ship physics/recovery, Super Heavy, the four-World sandbox and payloads, facilities/research/assets, Android QA/release and the Flight Test Farm. These guides distinguish the audited prototype from planned work and define testable completion gates. They are implementation instructions, not claims that every described feature is already built.
