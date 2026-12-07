# Asset Group 02 — Super Heavy Booster

Status: DESIGN SPECIFICATION / PHOTO RESEARCH FIRST PASS. No production mesh, texture, import or device test is claimed.
Target: Godot 4.4.1; Android ARM64 first; physically scaled modular assembly.

## Evidence and configuration control
Use the SpaceX Starship V3 update as primary configuration evidence. It states that V3 Super Heavy changes to three grid fins, each 50% larger and stronger, with revised clocking, lower placement, a new catch point, and the grid-fin shaft/actuator/fixed structure moved inside the main fuel tank. It also describes an integrated hot-stage arrangement replacing the previous single-use protective interstage. Do not back-port these details to earlier boosters. Source: https://new.spacex.com/updates
High-resolution visual references: Wikimedia Super Heavy category (including Booster 10, grid fins, High Bay and test imagery): https://commons.wikimedia.org/wiki/Category:SpaceX_Super_Heavy_at_SpaceX_Starbase ; SpaceX/Starbase photo collections: https://commons.wikimedia.org/wiki/Category:SpaceX_Starship_at_SpaceX_Starbase_Launch_Site ; 4,208 × 6,165 px tower/booster photo by Jenny Hautmann: https://commons.wikimedia.org/wiki/File:Tower_%2B_Booster.jpg ; new grid fin photo report: https://www.space.com/space-exploration/private-spaceflight/spacexs-super-heavy-booster-will-fly-with-fresh-grid-fins-space-photo-of-the-day-for-aug-18-2025
Photos are evidence, not automatically redistributable assets. Preserve photographer, date, source and licence metadata; verify rights before packaging images or derived textures.

## Assembly architecture
Separate components: forward tank dome; hot-stage/vented interface; LOX tank barrel; common dome; methane tank barrel; thrust structure; engine bay; aft skirt; engine mounts; grid-fin assemblies; catch/lift interfaces; raceways; pressurisation/vent hardware; QD interface; sensors/cameras; landing/catch damage state. The V3 integrated hot-stage is a structural/thermal system, not a cosmetic ring. Earlier vented interstage remains a separate variant module.
Use separate simulation collision, visual mesh, thermal zones and service-access collision. Grid fins need independent pivots, actuator constraints and aerodynamic/control surfaces; the internal actuator/shaft must remain inspectable in maintenance mode without being exposed through the outer shell in normal rendering.

## Variant families
Represent BN prototypes and B-series serials as dated configuration records, not a single generic booster. Include early test articles, flight-test generations, V1/V2 and V3. Serial-specific engines, grid-fin count/clocking, catch interfaces, interstage geometry, QD fittings, welds and test damage are controlled by configuration data. V4+ is future/concept only unless substantiated.
The booster should support empty, propellant-loaded, pressurised, venting, ignition, ascent, hot-stage, boostback, entry, landing/catch, safing and refurbishment states.

## Geometry and surface detail
Model cylindrical tank barrels with real dome transitions, ring welds, longitudinal welds, stiffeners and local reinforcement. Avoid perfectly uniform seam spacing where photos show manufacturing variation. Grid-fin lattice is true open structure at LOD0/1, not a flat texture; preserve the V3 three-fin layout and larger planform. Grid-fin hinge shafts and actuator access must match the relevant generation. Catch points require correct load path into primary structure; do not model them as decorative protrusions.
The hot-stage interface requires vent openings, support structure, thermal shielding and separation clearance. For integrated V3, represent the booster forward dome exposure and protective system only to the extent supported by disclosed information; unknown internal details remain simplified and labelled inferred.
Engine bay is a separate ring and mount structure. Standalone engine geometry is Group 03; booster model provides correctly placed mounting coordinates, plumbing corridors and thermal occlusion.

## LOD and Android budgets
Initial per-booster render ceilings, to be profiled rather than treated as guaranteed performance:
| LOD | Triangles | Detail |
|---|---:|---|
| LOD0 | 450k–800k | Full grid-fin lattice, visible pipework, welds, mount details, close-up thermal/service detail |
| LOD1 | 150k–280k | Simplified lattice, reduced fasteners, baked surface seams |
| LOD2 | 45k–90k | Grid-fin simplified bars, normal/roughness detail, merged fittings |
| LOD3 | 10k–22k | Silhouette, major rings, fins and catch points |
| LOD4 | 2k–5k | Distant silhouette and material blocks |
Collision LOD is independent. Active booster flight uses simple body collision plus aerodynamic/control proxies; catch uses local high-fidelity contact proxies around catch points and tower arms. Do not use the LOD0 render mesh as physics collision.
Texture baseline: 4K hero base/normal/roughness atlas, 2K general, 1K distant; use compressed mobile formats after Mali-G57 visual validation. Stream inactive serials and keep only the selected booster family resident.

## Mechanical and simulation hooks
Grid-fin angle, actuator rate/torque, structural load, hinge temperature, fin damage and control authority are separate state variables. Catch interfaces expose position, velocity, orientation, allowable load and damage. Tank pressure, temperature, fill fraction, slosh approximation, vent flow and structural strain should bind to existing flight systems rather than be duplicated in the art asset.
Hot-stage animation must be driven by staging state and verified clearances, not a canned visual. Provide attachment/detachment sockets, plume occlusion volumes and camera-safe collision.

## Acceptance gates
- Correct generation/serial geometry and grid-fin count/clocking.
- Hot-stage interface is generation-specific and mechanically clear.
- Catch-point load path and contact proxies are coherent.
- Side/front/rear/underside silhouettes checked against perspective-corrected references.
- LOD0–4 reviewed side-by-side; no critical silhouette loss.
- No unsupported internal dimensions represented as fact.
- Mobile import, memory and frame-time profiling remain pending until built and run on device.
