# Procedural Starship TPS Tile Field — Godot Implementation Specification

## Purpose and boundaries
This specification translates public heat-shield observations into a deterministic visual/gameplay system. It is not a CAD reconstruction or an authoritative Starship manufacturing definition. The profile JSON is the source of configuration labels and evidence classes.

## Data model
Each profile has region definitions. A region contains a surface evaluator, UV domain, coverage mask, lattice pitch/orientation, row reset rules, structural exclusions, tile classes and material/attachment metadata. Each generated tile stores a stable ID, polygon in region UV, mapped 3D vertices, region ID, class, state and evidence tag.

Suggested runtime records:
- TPSProfile: profile ID, evidence metadata, source IDs, region list.
- TPSRegion: region ID, surface type, UV bounds, coverage mask, exclusions, thermal zone ID.
- TPSTile: stable ID, region ID, class, UV polygon, state index, attachment mode, thermal/damage summary.
- TPSZoneState: heat flux proxy, surface/bulk/underlayer/hull temperatures, cumulative dose.
- TPSInspectionRecord: date/time, finding, confidence, repair action, technician/gameplay cost.

## Generation algorithm
1. Select a profile and build region surface evaluators.
2. For a barrel, generate a staggered hex grid in axial/circumferential coordinates. For a nose, generate independent bands with explicit row counts and reset seams. For each flap, generate in that flap's local UV.
3. Clip each cell against the region coverage mask and all structural exclusion polygons.
4. Classify resulting geometry: regular hex, partial, clipped, trapezoid, wedge, stringer infill, nose transition, flap edge, or custom patch.
5. Reject degenerate polygons. If area is below the configured threshold, merge into a neighbouring transition piece or emit a named special tile; never silently discard a coverage gap.
6. Map UV vertices to the 3D surface. Offset along the normal by the configured visual stand-off; use a small game-only seam width.
7. Compute stable ID from profile, region, band, row, cell and class; do not use random IDs.
8. Apply seeded appearance variation based on stable ID. Appearance randomness must not alter tile topology.
9. Save a generated topology hash. On load, compare profile ID and hash; if incompatible, run an explicit migration rather than reassigning old damage to new tile IDs.

## Tile state and persistence
Use separate fields for surface condition, structural integrity, retention, seal, underlayer and inspection. Replacing a tile must not automatically repair the underlayer or seal. Profile changes should preserve old topology snapshots for historic vehicles, or use an explicit migration record.

## Rendering tiers
- Close inspection: instanced geometry with bevel and visible joints; sparse collision proxies.
- Normal gameplay: MultiMesh tile faces, shared material variants, no per-tile physics bodies.
- Distant: baked albedo/normal/roughness or a compact impostor.
- Damage: per-instance custom data or sparse overlay mesh; do not create a unique material per tile.

## Performance gates
Benchmark on Galaxy A15 at target 720p: visible tile instances, draw calls, CPU frame time, GPU frame time, memory allocation/peak, thermal throttling, time to regenerate a profile and save/load time for damaged topology. Do not choose an arbitrary hard tile-count budget before profiling; start with the real generated instance count for each LOD and measure.

## Thermal and damage coupling
Use zone-level heating for the majority of acreage. Promote tiles to detailed simulation only when near camera, near high-heat regions, damaged, or selected for inspection. Model hot-gas ingress at failed joints as a local underlayer load. Ascent retention loads and re-entry thermal loads are separate failure paths.

## Required tests
- repeatable topology hash for same profile/seed
- no invalid/self-intersecting polygons
- coverage mask union and exclusion correctness
- row-reset continuity at nose seams
- no tile crossing a hinge gap
- save/load identity for all four Worlds
- replacement does not erase underlayer damage
- seam leakage remains spatially local
- thermal and mechanical damage remain distinguishable
- low/mid/high LOD visual agreement
- A15 performance and thermal-throttle capture
