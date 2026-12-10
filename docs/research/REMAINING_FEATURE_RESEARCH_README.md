# Remaining Simulator Feature Research — Index

This branch extends the approved Starship Flight Simulator feature backlog with a complete asset-family design programme. Design research is not implementation completion.

## Main research documents
- [Remaining feature research master](STARSHIP_SIMULATOR_REMAINING_FEATURE_RESEARCH.md)
- [Orbital, payload and space operations](STARSHIP_ORBITAL_PAYLOAD_OPERATIONS_RESEARCH.md)
- [Earth facilities and ground operations](STARSHIP_EARTH_FACILITIES_GROUND_OPERATIONS_RESEARCH.md)
- [Environment, terrain and mobile rendering](STARSHIP_ENVIRONMENT_TERRAIN_MOBILE_RESEARCH.md)
- [Damage, maintenance and engineering workflows](STARSHIP_DAMAGE_MAINTENANCE_ENGINEERING_RESEARCH.md)
- [Mission control, controls, cameras and audio](STARSHIP_MISSION_CONTROL_AND_PRESENTATION_RESEARCH.md)
- [QA, flight recorder and Flight Test Farm](STARSHIP_QA_FLIGHT_TEST_FARM_RESEARCH.md)
- [Research source catalogue](STARSHIP_SIMULATOR_RESEARCH_SOURCES.md)
- [Feature research coverage matrix](../../data/research/simulator_feature_research_matrix.json)

## Asset design programme — full scope
| Group | Design pack | Scope |
|---|---|---|
| 01 | [Starship upper-stage family](../assets/STARSHIP_VEHICLE_ASSET_DESIGN_GROUP_01.md) | Prototypes, V1/V2/V3, specialist configurations, LOD0–4 |
| 02 | [Super Heavy booster](../assets/ASSET_GROUP_02_SUPER_HEAVY_BOOSTER.md) | Tank barrels/domes, grid fins, catch points, hot-stage interface |
| 03 | [Raptor propulsion](../assets/ASSET_GROUP_03_RAPTOR_PROPULSION.md) | Raptor generations, sea-level/vacuum, mounts, gimbals |
| 04 | [Mechazilla and launch towers](../assets/ASSET_GROUP_04_MECHAZILLA_AND_LAUNCH_TOWERS.md) | Towers, chopsticks, skates, QD arms, contact mechanics |
| 05 | [Launch site and ground systems](../assets/ASSET_GROUP_05_LAUNCH_SITE_AND_GROUND_SYSTEMS.md) | OLM, flame trench, tank farm, production site, utilities |
| 06 | [Payload, orbital and special vehicles](../assets/ASSET_GROUP_06_PAYLOAD_ORBITAL_AND_SPECIAL_VEHICLES.md) | PEZ, satellites, tanker, depot, docking, HLS |
| 07–12 | [Quick-path asset families](../assets/ASSET_QUICK_PATHS_07_TO_12.md) | Ground support, marine assets, interiors, terrain/weather, VFX/damage, inspection props |
| — | [Asset programme manifest](../../data/assets/full_asset_design_programme_manifest.json) | Machine-readable groups, LOD tiers, references and completion state |

- [Full photographic reference register](../assets/FULL_ASSET_PHOTOGRAPHIC_REFERENCE_REGISTER.md) — high-resolution reference indexes, source provenance and licence checks for Groups 02–12.

## Heat-shield research carried forward
- [Heat-shield design study](STARSHIP_HEATSHIELD_DESIGN_STUDY.md)
- [Photographic texture reference atlas](STARSHIP_TPS_PHOTOGRAPHIC_REFERENCE_ATLAS.md)
- [Procedural implementation guide](STARSHIP_TPS_PROCEDURAL_IMPLEMENTATION.md)
- [Texture asset production specification](TPS_TEXTURE_ASSET_PRODUCTION_SPEC.md)
- [Machine-readable TPS profiles](../../data/thermal_protection/starship_tps_profiles.json)
- [TPS image/texture manifest](../../data/thermal_protection/tps_texture_reference_manifest.json)

## Production rules
- Use dated, configuration-specific photographic references; retain photographer/source/date/licence metadata.
- A source photograph is not automatically redistributable. Verify each licence before bundling images or derivative textures.
- Record observed, officially stated, measured-estimate, inferred and speculative features separately.
- Five LOD levels are design targets, not device performance guarantees. Profile on the Samsung Galaxy A15 5G.
- Keep render meshes, collision proxies, simulation state and animation controllers separate.
- Existing PRs remain open/unmerged. No asset branch authorises a merge.
- Lifecycle: design → geometry → materials/textures → import → automated validation → device profiling → release.


## Procedural asset implementation foundation

The first actual procedural geometry blockouts are now available on `assets/full-simulator-asset-design-programme`:

- `godot/scenes/assets/starship_procedural_preview.tscn`
- `godot/scenes/assets/super_heavy_procedural_preview.tscn`
- `godot/scenes/assets/raptor_engine_procedural_preview.tscn`
- `godot/scenes/assets/mechazilla_tower_procedural_preview.tscn`
- `godot/tools/procedural_assets/procedural_vehicle_asset.gd`
- `godot/tools/procedural_assets/procedural_hardware_asset.gd`
- `data/assets/procedural_asset_selection_catalogue.json`

These are selectable Godot procedural blockouts with five distance tiers and separate component nodes. They are not production assets: dimensions and proportions not publicly specified remain estimates; Raptor and tower geometry is generic; textures, collision proxies, calibrated reference overlays, import validation and Galaxy A15 profiling remain outstanding.


## Detailed design expansion and additional blockouts

- [Detailed asset design master plan](../assets/DETAILED_ASSET_DESIGN_MASTER_PLAN.md) — full component breakdowns, evidence confidence, materials, collision, mechanics, mobile budgets and acceptance gates.
- [Asset variant configuration matrix](../assets/ASSET_VARIANT_CONFIGURATION_MATRIX.md) — generation-specific geometry and current V3 deltas.
- New procedural previews: `godot/scenes/assets/olm_pad2_procedural_preview.tscn` and `godot/scenes/assets/propellant_farm_procedural_preview.tscn`.
- New generator: `godot/tools/procedural_assets/procedural_ground_asset.gd`.

Important: the Git branch currently does not expose a root `project.godot` file, so Godot editor/import/headless validation cannot be run against this branch yet. All new scenes/scripts remain unvalidated by the engine until the actual project root is available. No Android device test is claimed.

The actual Godot project is rooted at `godot/` (not the repository root). All procedural preview scenes and generator scripts are located under that project directory and use `res://` references.
