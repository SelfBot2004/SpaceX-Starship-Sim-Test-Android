# Procedural Vehicle Asset Foundation — Implementation 01

Status: PROCEDURAL BLOCKOUTS ADDED INSIDE THE NESTED GODOT PROJECT; ENGINE VALIDATION AND DEVICE TESTING NOT YET RUN.
Branch: `assets/full-simulator-asset-design-programme`
Target: Godot 4.4.1, Android ARM64 first.

## Included
- `godot/tools/procedural_assets/procedural_vehicle_asset.gd`: editor-capable procedural Starship / Super Heavy assembly generator.
- `godot/tools/procedural_assets/procedural_hardware_asset.gd`: procedural Raptor engine and Mechazilla tower/carriage blockout generator.
- Four selectable preview scenes under `godot/scenes/assets/` for Starship, Super Heavy, Raptor and Mechazilla.
- Selectable Starship and Super Heavy configurations.
- Five geometry tiers generated with decreasing radial tessellation and distance visibility ranges.
- Separate named scene nodes for primary hull, aft skirt, TPS band/patches, flap pivots, engine mounts, grid-fin pivots/lattice and hot-stage interface.
- Procedural lathed pressure hulls and engine-bell proxy meshes, with modular pivot and attachment nodes.
- SI-scale dimensions in metres. Starship uses the publicly stated 52 m × 9 m envelope as its baseline.

## Fidelity and evidence boundaries
The Starship outer envelope is based on the published rounded V3 dimensions; its exact ogive profile, flap proportions and tile field are reconstructed approximations. Booster height, tank transitions, engine placements and grid-fin dimensions in this first generator are provisional visual estimates. The V3 three-grid-fin configuration and integrated hot-stage concept are represented separately from earlier variants. The generated engine bells are placeholders, not production Raptor models. No hidden internal tank geometry, thrust physics, collision catch certification or historical serial accuracy is claimed.

## Current limitations
- LODs are geometry regeneration tiers, not decimated copies of a final production mesh.
- Flap and grid-fin pivots are scene hooks; no flight-control animation binding yet.
- No UV atlas, PBR texture set, decals, collision proxies, thermal/damage shaders or calibrated reference-image overlays yet.
- Engine cluster is a silhouette proxy; standalone Group 03 Raptor design remains separate.
- Geometry must be reviewed in Godot 4.4.1 and corrected against orthographic/photo references before it can be called production-ready.
- No import validation, automated asset test or Galaxy A15 profile has been run.

## Next implementation slices
1. Add per-generation configuration resources and collision proxy builder.
2. Replace proxy engine bells with dedicated Raptor assembly generator.
3. Add UV coordinates/material IDs and photo-calibrated surface segmentation.
4. Add tower, OLM and ground-system procedural blockouts.
5. Generate reference comparison renders and run headless Godot validation.

## Correct project location and opening previews
The repository's Godot project is nested under `godot/`; scripts and scenes must live under that directory to resolve `res://` references. The gallery can be opened directly in Godot 4.4.1 as `godot/scenes/asset_gallery.tscn`. The normal flight-test main scene is not replaced.

