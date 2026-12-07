# Asset, Scale and Historical Vehicle Foundation

Status: Phase 1 foundation work. This document defines import gates; it does not claim that third-party model files have already been imported.

## Non-negotiable scale contract

- World geometry uses 1 Godot world unit = 1 metre.
- Vehicle dimensions, pad dimensions, tower geometry, catch clearances, collision meshes, camera offsets and flight telemetry use the same metre-based frame.
- Imported assets must be measured or checked against a documented reference envelope. KSP part scale is not evidence of real-world scale.
- Never silently resize a model to fit a pad or camera. Record any source-to-world transform and the reason for it.
- Missing dimensions remain unknown. Estimated dimensions carry an evidence label and uncertainty range.
- Preserve each historical vehicle's shape and hardware configuration; do not substitute a V3 model for an SN8 or Starhopper and merely change its paint.
- The game may offer a clearly labelled V4 future scale study, but it must not be presented as an operational or confirmed SpaceX vehicle.

## V4 and larger catch tower study

A preliminary public technical comparison depicts a possible V4 stack at approximately 142 m overall (61 m ship + 81 m booster, 9 m diameter). These are estimates, not confirmed production specifications. Store this as an isolated `ESTIMATED` configuration.

The V4 tower must be a separate, larger design study. Derive carriage height, chopstick elevation, opening envelope, rail length, vehicle pin spacing, service access and structural clearances from the estimated V4 geometry. Do not simply stretch the existing tower mesh. Its geometry and operating limits remain provisional until supported by reliable measurements.

## Historical Starship article coverage

The selectable historical catalogue must cover:
- Starhopper and the early Mk prototypes (Mk1, Mk2, Mk3/Mk4 where records support their existence).
- SN1 through SN19, including incomplete, scrapped, test-only and non-flying articles. Do not invent flight capability for an article that never flew.
- Ship 20 onward, including fractional/test articles and the latest numbered ships present in the catalogue.
- Integrated V1, V2 and V3 ship/booster configurations.
- A separate speculative V4 study.

The historical flight presets include Starhopper's short hops; SN5 and SN6 150 m hops; SN8's 12.5 km test; and the approximately 10 km SN9, SN10, SN11 and SN15 profiles. Flight profiles must preserve the actual article configuration and documented outcome. A historical mission is a scenario preset, not a claim that a later vehicle could reproduce the earlier hardware.

## Locations and mission sites

The location catalogue separates actual sites, historic sites, test sites, ocean zones, landmarks and simulated future facilities. It includes:
- Boca Chica Suborbital Pad A.
- Starbase orbital Pad A and Pad 2, with separate tower/catch infrastructure.
- Starbase production/Mega Bay areas and Massey's test site.
- McGregor engine test facility.
- Kennedy Space Center LC-39A, the VAB landmark and a separate simulated SpaceX Starship facility.
- Historical Cocoa construction context.
- Mission-specific Gulf of Mexico, Indian Ocean and Pacific splashdown/recovery zones.
- A generic offshore recovery vessel only as a game scenario, not as a claim that Falcon droneship operations are Starship's normal recovery method.

Operational, historic, planned and simulated sites must be visually distinguished. Coordinates and exact site dimensions should be added only from defensible sources.

## Third-party asset intake and credits

Every third-party asset receives a record containing creator, asset/mod name, original URL, exact version/commit, download date, licence identifier and URL, attribution text, modification status, source-file hashes, converted-file hashes, conversion tool/version, and destination paths.

### SpaceX Starship Block 3 — Clarence365

- Original model: https://sketchfab.com/3d-models/spacex-starship-block-3-6f6c6f88a3eb4b4d822fdca66733fbb2
- Processed source mirror: https://github.com/haskaomni/blueprint
- Attribution: `SpaceX Starship Block 3` by Clarence365, licensed CC BY 4.0.
- Build pipeline pins the upstream Git blob SHA-1 and creates a simplified mobile derivative with gltf-transform 4.5.1. Preserve attribution in redistributed builds and credits.
- It is a third-party reconstruction, not SpaceX CAD. The upstream model analysis reports only 13 Raptor meshes on the booster; do not treat that mesh as a full 33-engine booster without supplemental geometry. The game currently hides that Booster subtree in the Ship loader and uses a separate procedural booster visual.

### Project StarCraft (KAESA)

- Source: https://spacedock.info/mod/4874/Project%20StarCraft
- Repository: https://github.com/spaceedavzz/Project-StarCraft
- Attribution: "Project StarCraft by KAESA"
- Plugin/source code: MIT.
- Models, textures, part and patch configs, icons and documentation: CC BY-NC-SA 4.0.
- The CC BY-NC-SA restriction is material: no commercial use of those assets, and adapted redistributions must comply with ShareAlike. Keep the asset isolated and do not mix it into an incompatible licence bundle. Use only if the intended distribution complies; otherwise request written permission or use it as a non-redistributed reference.
- Potential relevance: Starship-like ship and booster geometry, 33-engine cluster, flaps, catch pins, tower arms, catch rail and moving chopsticks. Its KSP plugin code is not a Godot plugin and must not be copied as a drop-in runtime dependency.

### Starship Launch Expansion

- Source: https://spacedock.info/mod/2814/Starship%20Launch%20Expansion
- Candidate licence listed as MIT in mod metadata. Before importing, verify the exact downloaded release, included LICENSE/NOTICE files and any third-party sub-assets. A metadata label alone is not sufficient.
- Potential relevance: launch pads, towers, stands and ground infrastructure.

### Procedural Tiled Heatshields

- Source: https://github.com/timduebi/Procedural-Tiled-Heatshields
- Candidate MIT source. Verify the exact revision and licence before adapting code or assets.
- Potential relevance: procedural tile layout and thermal visual reference. Prefer a Godot-native implementation rather than embedding KSP/Unity runtime code.

### Starship Expansion Project (SEP) — reference only

- Source: https://github.com/Kari1407/Starship-Expansion-Project
- Release: https://spacedock.info/mod/2959/Starship%20Expansion%20Project
- Useful as a visual study for Ship/booster separation, engine cluster presentation, flap/grid-fin proportions and launch-site integration.
- SpaceDock lists the art assets as All Rights Reserved. Do not copy, extract, convert, redistribute or bundle SEP meshes, textures or animations without written permission. Its public download does not grant reuse rights.
- Treat SEP as a visual reference only. Rebuild required forms independently from public research and original procedural geometry.

### Excluded

Starship Expansion Project (SEP) art assets are not to be copied or redistributed without explicit permission from the relevant creator. Public visibility or use as a reference does not grant asset rights.

### Existing permissive sources

Kenney, Quaternius, Poly Haven and ambientCG may be considered where the exact item is CC0 or otherwise explicitly compatible. NASA models/media require item-specific NASA usage review; do not assume every NASA image or model has identical rights.

See [VEHICLE_VISUAL_FIDELITY_GUIDE.md](VEHICLE_VISUAL_FIDELITY_GUIDE.md) for the current Ship/booster ring-course, weld, wear, grid-fin and engine-cluster visual specification.

## KSP-to-Godot conversion

KSP `.mu` models may be processed offline through a compatible Blender importer, then exported as GLB/glTF. The conversion pipeline must:
1. Verify licence and record the exact source archive/revision and hashes.
2. Import the model and identify source units, axes, origins and scale.
3. Convert units and axis conventions explicitly.
4. Preserve or rebuild materials and texture references.
5. Recreate animated transforms as Godot AnimationPlayer/AnimationTree tracks where feasible.
6. Generate simple collision geometry separately from render meshes.
7. Validate pivots, moving parts, normals, tangents, UVs and texture colour spaces.
8. Export GLB and run automated scene/import validation.
9. Compare measured bounding dimensions with the reference envelope.
10. Profile draw calls, mesh complexity, texture memory and GPU cost on the Galaxy A15 target.

No KSP Unity DLL, Unity component, Harmony patch, ModuleManager config or KSP runtime dependency is shipped in the Godot game. KSP plugin behaviour may be reimplemented independently only after a clean-room design/specification review and licence review.

## Release gate

An asset is not "integrated" until its source licence is verified, its credits are present in-game and in repository documentation, its dimensions are validated, it imports on the target Godot version, its Android memory/performance cost is measured, and its relevant animations/colliders pass tests.
