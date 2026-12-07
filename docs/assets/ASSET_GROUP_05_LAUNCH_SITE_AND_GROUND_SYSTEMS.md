# Asset Group 05 — Launch Site, Production and Ground Systems

Status: DESIGN SPECIFICATION / PHOTO RESEARCH FIRST PASS.
Photo references: https://commons.wikimedia.org/wiki/Category:SpaceX_Starship_at_SpaceX_Starbase_Launch_Site ; https://commons.wikimedia.org/wiki/Category:SpaceX_Starship_at_SpaceX_Starbase_Build_Site ; tank farm high-resolution image index https://commons.wikimedia.org/wiki/Category:SpaceX_Starship_at_SpaceX_Starbase_Launch_Site ; tower/booster and OLM photo https://commons.wikimedia.org/wiki/File:Tower_%2B_Booster.jpg ; 2026 Pad 2 overview https://commons.wikimedia.org/wiki/File:SpaceX_Starbase_Launch_Site_Early_2026.jpg .

## Site modules
Build the site as streamed modular zones: orbital launch mount (OLM), flame trench/deflector, concrete foundations, launch tower bases, tank farm, cryogenic storage vessels, subcoolers, pumps, pipe racks, high-pressure gas storage, water deluge, electrical substations, control rooms, roadways, drainage, fences, gates, lighting, cameras, production buildings, Mega Bay/Starfactory-style halls, integration stands, transporter routes, ship/booster stands, barges and recovery support areas. Kennedy/VAB and any alternate site are separate geographic/site packs, not reskinned Starbase.
Create site-specific configuration snapshots with dated construction states. Avoid inventing exact pipe routing, storage capacities or underground infrastructure where not public.

## Current procedural OLM detail pass
The Pad 2 preview now represents the deluge header as twelve separate pipe segments with individual risers, nozzle-head proxies and pipe saddles. This replaces the earlier solid cylindrical disc, which was not a credible pipework representation. The existing six hold-down modules, distinct LOX/methane QD pedestal and arm proxies, and bidirectional flame-diverter blockout remain separate named assemblies. All pipe routing, support spacing, nozzle count, dimensions and exact interfaces are schematic placeholders pending dated, perspective-correct photographic calibration. The deluge is not yet a pressurised water network or fluid simulation.

## Ground systems
Tank farm vessels have type, fluid, pressure/temperature state, fill level, insulation, vent and pipe connection metadata. QD arms, umbilicals, quick disconnects, purge systems, water deluge, flame suppression, power distribution and launch commit interfaces are interactive systems, not static props. Use reusable pipe modules with distinct diameters, bends, flanges, valves, supports and thermal insulation. Safety barriers and access routes should be legible at gameplay scale.

## Environment and construction
Terrain is layered: graded pad, concrete, compacted soil, marsh, coastal water, roads and drainage. Provide construction phases (bare ground, foundation, steel erection, outfitting, operational, damaged/repair) as data-driven variants. Include cranes, lifts, scaffolding, SPMTs, forklifts, weld stations and temporary work zones. Vegetation and distant buildings are low-cost instanced props. Sea, wetlands and launch-site weather belong to the environment system; avoid baking sky/weather into site textures.

## LOD ceilings per zone
| LOD | Triangles | Detail |
|---|---:|---|
| LOD0 | 1.5m–3.0m | Hero pad zone, detailed valves, bolts, pipe supports, interior access and close-up machinery |
| LOD1 | 500k–900k | Merged secondary structures, reduced fittings |
| LOD2 | 120k–250k | Major tanks, tower bases, buildings, road and pipe silhouettes |
| LOD3 | 30k–70k | Major facility masses and pad layout |
| LOD4 | 6k–15k | Distant site silhouette / terrain impostors |
Budgets are per streamed zone, not the whole world. Apply distance streaming, occlusion, HLOD, instancing and collision simplification. Interior scenes load only when entered.

## Acceptance
Map major pad/tower/tank-farm relative positions from georeferenced imagery where available. Distinguish known facility geometry from approximated non-public plant. Verify all ground-system interactions against launch sequencing and fault injection; profile a representative streamed zone on the target phone.
