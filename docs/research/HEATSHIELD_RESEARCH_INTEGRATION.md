# Heat Shield Research Integration

Research branch: research/starship-heatshield-tps

## Repository artifacts

- docs/research/STARSHIP_HEATSHIELD_DESIGN_STUDY.md — expanded evidence-qualified V1/V2/V3 design study, source citations, uncertainty register, damage/maintenance model and acceptance tests.
- data/thermal_protection/starship_tps_profiles.json — machine-readable versioned profiles, region templates, tile classes, attachment categories, source ledger, generation parameters and persistent state model.
- data/thermal_protection/starship_tps_profiles.schema.json — JSON Schema for dataset structure validation.
- docs/research/STARSHIP_TPS_IMAGE_REFERENCE_MANIFEST.md — photo discovery, attribution and rights workflow. Links are not redistribution permission.
- docs/research/STARSHIP_TPS_PROCEDURAL_IMPLEMENTATION.md — deterministic pattern generator, region parameterization, persistence, LOD and test specification.

## Evidence rules

1. Do not merge this research branch automatically.
2. Treat the 0.24 m short-diagonal and 0.033 m thickness/underlayer figures as approximate IFT-4-era published estimates only.
3. Keep exact current V3 material chemistry, dimensions, attachment geometry, tile count and gap width unknown unless a reliable source establishes them.
4. Treat secondary photo measurements as low-confidence geometry hints, not specifications.
5. Separate SpaceX statements, published estimates, photo observations, engineering inference and game approximations in both data and UI.
6. Do not redistribute third-party imagery without a verified licence or written permission.
7. Keep coverage masks and tile topology revision-specific.
8. Persist tile damage, inspection and repair state in each of the four Worlds; replacing a tile must not clear underlayer or hull damage.

## Next engineering sequence

1. Digitize revision-specific surface coverage and row-reset seams from licensed or permission-cleared references.
2. Build deterministic staggered-hex generator and transition-polygon clipping.
3. Add separate nose, barrel, flap, hinge/aerocover and aft-region meshes.
4. Add attachment/seal/underlayer state and separate ascent versus entry failure paths.
5. Add sparse thermal network, inspection UI and service/repair loop.
6. Validate save/load across four Worlds.
7. Benchmark 720p on the Galaxy A15 before increasing visible tile geometry or thermal detail.

No simulator code was changed by this research-only branch update.


## Full simulator feature research expansion

The remaining approved feature set is now documented in the following research pack:

- [Remaining feature research master](STARSHIP_SIMULATOR_REMAINING_FEATURE_RESEARCH.md)
- [Orbital, payload and space operations](STARSHIP_ORBITAL_PAYLOAD_OPERATIONS_RESEARCH.md)
- [Earth facilities and ground operations](STARSHIP_EARTH_FACILITIES_GROUND_OPERATIONS_RESEARCH.md)
- [Environment, terrain and mobile rendering](STARSHIP_ENVIRONMENT_TERRAIN_MOBILE_RESEARCH.md)
- [Damage, maintenance and engineering workflows](STARSHIP_DAMAGE_MAINTENANCE_ENGINEERING_RESEARCH.md)
- [Mission control, controls, cameras and audio](STARSHIP_MISSION_CONTROL_AND_PRESENTATION_RESEARCH.md)
- [QA, flight recorder and Flight Test Farm](STARSHIP_QA_FLIGHT_TEST_FARM_RESEARCH.md)
- [Research source catalogue](STARSHIP_SIMULATOR_RESEARCH_SOURCES.md)
- [Feature research coverage matrix](../../data/research/simulator_feature_research_matrix.json)

The canonical approved scope and execution order are carried into this branch as `docs/MASTER_FEATURE_REGISTER.md`, `docs/IMPLEMENTATION_WORK_ORDER.md`, `docs/IMPLEMENTATION_HANDBOOK.md`, `docs/DEVELOPMENT_ROADMAP.md` and `AGENTS.md`.

Research coverage does not change implementation lifecycle status. Existing PRs remain open/unmerged; no gameplay code was changed in this research pass.
