# Preserved Research Archive

This archive is carried forward from the previous Starship simulator. It is intentionally retained independently of the old implementation. The archive is research/reference material; it does not certify implementation or validate every value.

## Machine-readable research and data
- `data/research/simulator_feature_research_matrix.json` — research coverage matrix.
- `data/vehicles/vehicle_catalog.json` — vehicle and variant records.
- `data/engines/engine_catalog.json` — engine-family records.
- `data/flight_profiles/flight_manifest.json` — historical flight profiles.
- `data/failures/failure_scenarios.json` — failure scenarios.
- `data/recovery/recovery_profiles.json` — recovery profiles.
- `data/facilities/launch_complexes.json` — launch complex and facility data.
- `data/orbital/orbital_operations.json` — orbital and payload operations.
- `data/thermal_protection/` — TPS profiles, schema and image reference manifest.
- `data/assets/` — vehicle variants, asset selection and design manifests.
- `data/schemas/`, `data/worlds/`, `data/simulation/` — supporting schemas and reference contracts.

## Technical and historical research
- `docs/RESEARCH_SOURCES.md`
- `docs/INTEGRATED_SYSTEMS_ENGINEERING_DEEP_DIVE.md`
- `docs/CINEMATOGRAPHY_AND_CAMERA_DIRECTION_STUDY.md`
- `docs/OFFICIAL_SOURCE_RESEARCH_ADDENDUM_HLS_CRYOGENICS_AND_LAUNCH_SITES.md`
- `docs/STARSHIP_FLIGHT_HISTORY_AND_FAILURE_ANALYSIS.md`
- `docs/STARSHIP_FLIGHT_TELEMETRY_DATABASE.md`
- `docs/STARSHIP_V4_AND_MECHAZILLA_INFRASTRUCTURE_ANALYSIS.md`
- `docs/STARSHIP_VEHICLE_DEVELOPMENT_AND_VARIANT_ANALYSIS.md`

## Specialised research
- `docs/research/` — heat shield, TPS, environment, terrain, launch facilities, orbital/payload operations, damage/maintenance, mission control, QA and remaining feature studies.
- `docs/assets/` — vehicle, booster, engine, tower, infrastructure, material, texture and photographic-reference design packs.

## Evidence rules
- Keep source observations separate from derived estimates and game tuning.
- Do not promote an inferred value to confirmed fact.
- Recheck time-sensitive vehicle configurations and flight history before release.
- Do not redistribute source photographs, extracted video frames, textures or third-party datasets unless their licence permits it.
- New game tuning belongs in versioned runtime configuration, not in the preserved research record.
