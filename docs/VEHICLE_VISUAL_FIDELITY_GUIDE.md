# Vehicle Exterior Fidelity — Starship and Super Heavy

Status: IN DEVELOPMENT. This document is the visual construction contract for the Ship and booster meshes. The procedural meshes are research-informed reconstructions, not SpaceX CAD and not a photogrammetric scan.

## Reference hierarchy

1. SpaceX public vehicle dimensions and current technical material take priority for published envelope dimensions.
2. NASA/SpaceX manufacturing material and reputable photo-based technical research may support construction cues, with reported/estimated labels retained.
3. KSP mods may be used as visual study references for component layout, proportions and animation presentation only. Their meshes, textures, configs and code are not automatically licensed for this project.
4. If ring count, section boundary, weld path, panel outline or hardware location is not publicly established, leave it approximate and label it. Do not invent precision to make the mesh look busy.

## Ship barrel construction

The current research source reports 21 stainless-steel barrel rings, each approximately 1.83 m high and 3.97 mm thick. That gives a nominal straight barrel course height of about 38.43 m. The procedural V2/V3 fallback barrel is 38.4 m high and 9 m in diameter.

- Model 21 ring courses and 20 internal circumferential joints; the first/last course boundaries are the barrel ends, not extra mid-barrel welds.
- Circumferential seam pitch is 1.83 m, not a generic 1.8 m repeating pattern.
- Each rolled course receives one low-profile longitudinal sheet-closing weld. Its azimuth is varied between courses as a visual reconstruction; exact weld clocking is not published.
- Six barrel subassemblies are represented as subtle section-joint accents using the reported top-down course groups N:3, FX:4, CX:3, A2:3, A3:4 and AX:4. The corresponding internal domes are not visible from the outside and must not be rendered as arbitrary external rings.
- Two bronze-coloured raceway collars are represented as approximate photo-derived features. Their heights are estimates, not surveyed dimensions.
- The leeward side remains brushed stainless steel; the windward side carries dark, individually tiled TPS coverage. Tiles must not wrap uniformly around the whole ship.

### Variant envelope

- V1 / Block 1: 50.3 m overall height, 9 m diameter.
- V2 / Block 2: 52.1 m overall height, 9 m diameter.
- V3 / Block 3: 52.1 m overall height, 9 m diameter.

The straight barrel stays full-size when a shorter historical overall envelope is selected. V1 is therefore shortened through its nose/upper hardware envelope, not by compressing all 21 barrel rings. The V1 nose shortening is a geometric approximation pending article-specific CAD/photo measurement. V2/V3 nose geometry is also reconstructed rather than SpaceX CAD.

## Early prototype finish

SN8–SN15 should not look like pristine current production vehicles with a different label. The fallback now has a separate low-frequency weld/handling weathering layer enabled for the SN profiles, with rougher stainless finish and irregular heat/scuff patches. This is deliberately qualitative.

Do not apply a universal rust coat. The real visual target is stainless steel with uneven reflections, local weld heat tint, handling marks, repairs and hardware-specific differences. Do not assume every SN article had identical welds, tiles, flaps or tank geometry. The present shared 21-course fallback is a placeholder family reconstruction until individual article photos and ring-course counts are curated.

## Super Heavy construction and silhouette

The visual reference uses the reported manufacturing description of 33 standard 1.83 m barrel courses plus four shorter approximately 1.4 m aft courses. The code represents 37 courses and their internal joints (32 main-course joints plus three short-aft joints); this is a research interpretation of the published/reporting wording, not a claim that every booster block used an identical course map.

- Nominal diameter: 9 m.
- V1/V2 booster envelope: approximately 71 m, with a separate 1.8 m vented hot-staging ring.
- V3 booster envelope: approximately 72.3 m, with an integrated vented hot-staging/interstage structure.
- V1/V2 use four grid fins; V3 uses three grid fins in a 90°/90°/180° T arrangement. V3 fins are represented larger and lower than the earlier arrangement.
- V3 engine presentation uses 33 nozzle positions: three central, ten in an inner ring and twenty in an outer ring. The meshes are visual placeholders, not exact Raptor CAD.
- Earlier V1/V2 booster profiles use a rougher, darker weld finish and local handling/heat-scuff patches. This is a qualitative generation-level visual treatment, not a photo-matched damage map for a specific Booster serial.
- The aft engine skirt, thrust puck, downcomer/service pipes, quick-disconnect housings, grid-fin frames and vented interstage are separate visual groups so they can be revised independently.
- Grid-fin hardpoints, actuator housings, COPVs, chines, vents, header-tank hardware and the exact aft dome/thrust-puck contours still need article/block-specific photo measurement.

## Existing V3 GLB asset — provenance and limits

The build workflow fetches the model `SpaceX Starship Block 3` by Clarence365 from the processed copy in https://github.com/haskaomni/blueprint. The original model is licensed CC BY 4.0; original Sketchfab source: https://sketchfab.com/3d-models/spacex-starship-block-3-6f6c6f88a3eb4b4d822fdca66733fbb2. The build script pins the upstream Git blob SHA-1, then runs gltf-transform 4.5.1 simplification, texture resizing/WebP conversion and dequantization. Attribution must remain in project credits and redistributed asset notices.

The upstream model-analysis notes describe 243 nodes, 211 meshes and about 876k source vertices. It contains a Ship subtree and a Super Heavy subtree. The Ship subtree includes body, two forward flaps, two aft flaps, cargo door and six Raptor 3 meshes. The Booster subtree has three grid fins and only 13 Raptor 3 positions (10 outer/inner ring plus a central trio), not the complete 33-engine configuration. It is a third-party visual reconstruction, not SpaceX CAD. The current Ship loader hides the Booster subtree; the independent procedural Super Heavy visual adds the full 33-nozzle presentation instead. The GLB must still be checked for ring seams, exact proportions, missing hardware and Android performance; a detailed mesh is not automatically an accurate one.

## KSP mod reference and licence rules

### Starship Expansion Project (SEP)
- Reference: https://github.com/Kari1407/Starship-Expansion-Project
- Release page: https://spacedock.info/mod/2959/Starship%20Expansion%20Project
- Useful as a KSP1 visual study for Ship/booster component separation, engine cluster presentation, flap and grid-fin proportions, and launch-site integration.
- SpaceDock lists its art assets as All Rights Reserved. Do not copy, extract, convert, redistribute or bundle SEP meshes, textures or animations without written permission. Public download access is not an asset licence.

### Project StarCraft
- Reference: https://github.com/spaceedavzz/Project-StarCraft
- Its code and art have different licence terms. The project research records its models/textures/configs as CC BY-NC-SA 4.0; that is not compatible with commercial game asset distribution. Use only as a visual reference unless explicit additional permission is obtained.

### Starship Launch Expansion
- Reference: https://github.com/SAMCG14/StarshipLaunchExpansion
- Potentially useful for launch infrastructure presentation. Verify the exact release's licence and all bundled sub-assets before reuse. No assets are imported by this visual-fidelity pass.

## Current implementation in this branch

- Ship fallback: 21 barrel courses represented by 20 circumferential joints at 1.83 m spacing, 20 per-course longitudinal weld details, five section-joint accents, two approximate raceway collars and an optional early-prototype weathering layer.
- V1 height handling: the 38.4 m barrel is kept full-size; only the nose/upper hardware envelope is shortened to reach the 50.3 m total.
- Super Heavy: 33 main plus four short aft ring courses, course welds, separate skirt, vented interstage, 3/4 variant grid-fin assemblies, 33 simplified nozzle bells, and a rougher V1/V2-only wear layer, thrust puck, downcomers and QD blocks.
- These details are procedural fallback geometry. A supplied GLB may replace the V3 Ship fallback; imported-asset topology, UV weld placement and licensing must be audited independently.

## Remaining fidelity work

1. Curate a versioned reference-photo board for each flown Ship and Booster article, with date, source, camera angle and visible configuration notes.
2. Build separate SN8, SN9, SN10, SN11 and SN15 silhouettes where photo evidence supports different nose, flap, skirt, tile and weld details.
3. Measure V1/V2/V3 Ship and Booster external features from orthogonal/known-scale imagery, recording uncertainty.
4. Add booster block-specific aft skirt, grid-fin, downcomer, chine, hardpoint and engine-bay geometry.
5. Verify the external V3 GLB's provenance, licence, node tree, ring details and exact source-to-world transform; never assume the imported asset is correct merely because it looks detailed.
6. Profile the added meshes and materials on the Galaxy A15. Prefer shared materials, low segment counts and MultiMesh for repeated details if frame-time or draw-call budgets require it.

## Evidence and source notes

- Ship 21-ring construction and 1.83 m course pitch: https://github.com/spacecraft-models/starship/blob/main/dimensions.md
- Super Heavy dimensions, grid-fin layout and ring-course reporting: https://github.com/spacecraft-models/starship/blob/main/dimensions.md
- SpaceX public overview / 124.4 m V3 stack envelope: https://content.spacex.com/cms-assets/FINAL_Documents%20and%20Updates/SpaceX%20-%20EU%20Prospectus%20%28Approved%20by%20Bafin%29%20-%20June%205%2C%202026.pdf
- Starfactory construction imagery/reporting: https://www.space.com/space-exploration/private-spaceflight/i-got-to-tour-spacexs-starfactory-facility-in-starbase-texas-and-what-i-saw-blew-my-mind
- NASA vertical weld-tool and friction-stir ring/dome manufacturing reference (general manufacturing context, not a SpaceX process claim): https://www.nasa.gov/wp-content/uploads/2025/05/g-657270-10-em-adv-metal-joining.pdf
