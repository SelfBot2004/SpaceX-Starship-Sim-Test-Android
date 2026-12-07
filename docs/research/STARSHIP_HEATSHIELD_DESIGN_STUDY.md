# Starship Thermal Protection System — Design and Pattern Study

Status: research baseline, not an official SpaceX specification.
Prepared: 2026-12-07
Scope: public evidence for tile geometry, layout, coverage, evolution, damage and Godot implementation.

## Executive findings

Starship's external thermal protection system is best represented as a windward-dominant field of discrete dark ceramic tiles, not a uniformly tiled shell. The tile field follows the local vehicle surface and changes around the nose, domes, flaps, hinge fairings, aerocovers, edges and penetrations. Tile boundaries, gaps, edge pieces and local repair patches are visually important. A single seamless honeycomb texture will look generic and will not reproduce the observed vehicle.

A 2025 DLR-led comparative paper describes the IFT-4-era system as approximately 33 mm thick hexagonal tiles over an insulation mat of roughly equal thickness, with a short diagonal near 24 cm and three welded attachment pins per tile. The paper explicitly says the exact tile and mat compositions were not publicly known. These are published estimates for a particular configuration, not universal or current production specifications. [1]

Public photo comparisons show changes between ship generations, including altered tile patterns near flap aerocovers, smaller transition tiles, gap fillers, attachment details and deliberate missing-tile test patches. Treat the heat shield as versioned hardware, not one timeless UV texture. [2][3][4]

## Evidence classes

- Published estimate: value stated in a public technical paper; preserve its configuration and uncertainty.
- Photographic observation: visible in attributable imagery or secondary photo comparisons.
- Engineering inference: plausible interpretation, not confirmed internal design intent.
- Game approximation: simulator tuning value, not a claim about the real vehicle.

## 1. Macro coverage and pattern

### Windward field
Photographic references show a broad dark tiled field on the windward/re-entry-facing side. The leeward side is largely bare stainless steel in many configurations, with local exceptions and experimental patches. The exact boundary varies by ship and revision. Do not model a fixed half-cylinder without allowing local changes around the nose and flap regions.

Implementation: define a windward coordinate frame, then project a configurable tile mask onto the hull. Store coverage as revision-specific surface polygons or a signed-distance mask.

### Nosecone and shoulder
The nose has converging geometry, so rows cannot remain a uniform rectangular grid. Tile footprints shrink, skew or become specially cut as curvature and boundaries change. Specialist comparisons document small and transition pieces around structural seams and local transitions. [2]

Implementation: generate a staggered hexagonal lattice in local surface coordinates, clip it against the nose coverage boundary, and replace sliver polygons with controlled transition pieces. Apply a minimum-area threshold and deterministic special-piece rule.

### Barrel
The cylindrical barrel is the clearest region for a regular staggered hexagonal field. Rows follow the longitudinal axis with circumferential staggering. Add restrained manufacturing/placement variation without making the layout random.

Implementation: use axial/circumferential coordinates, a consistent hex orientation, alternating row offsets, and per-tile small variation in roughness, brightness and edge wear. Keep stable tile IDs for persistence.

### Flaps, hinges and aerocovers
Tile boundaries become more complex around control surfaces and hinge fairings. Public comparisons show revisions to tile sizing and transitions near flap edges and aerocovers. Do not paint one continuous grid over moving flaps. [2][3]

Implementation: each flap is a separate surface with its own coverage map and tile lattice. Exclude hinges, fairings, gaps and moving interfaces; use dedicated transition pieces. Never bridge a moving hinge with one continuous tile mesh.

### Aft dome and engine region
The aft end has complex geometry and local thermal environments. Public imagery shows transitions around aft structures and flap/aerocover interfaces. Do not assume the engine-facing base is covered by the same acreage tile field. Treat plume/base heating as separate TPS or hot-structure zones.

## 2. Tile geometry and physical stack

The DLR-led 2025 paper reports an IFT-4-era tile short diagonal near 0.24 m and thickness near 0.033 m, with an insulation mat of approximately 0.033 m. These are approximate published values for that configuration only. [1]

Simulator initial anchors:
- Tile short diagonal: 0.24 m, published estimate for IFT-4-era configuration.
- Tile thickness: 0.033 m, published estimate.
- Underlayer thickness: 0.033 m, published estimate.
- Tile gap: no authoritative quantitative value established in this dataset; expose as a tuning parameter and label game-designed.
- Shape: regular hexagon for acreage; clipped, trapezoidal, partial and custom transition pieces at boundaries.

### Materials
Public work does not establish exact current production composition of tiles, coating, gap fillers or insulation mat. Secondary reports discuss silica-based ceramic/fibrous materials and coatings, but these must not be presented as verified SpaceX specifications. The DLR paper explicitly says material composition was not publicly known. [1]

Implementation: use abstract material classes for ceramic insulator, surface coating, compliant underlayer and attachment hardware. Label every unpublished numeric property as a game approximation.

### Attachment
The DLR paper describes three welded-on steel pins per tile for the IFT-4-era system. Secondary photo analysis discusses later changes in attachment details and tile variants. These observations are configuration-specific and do not establish a universal attachment design. [1][2]

Implementation: model a per-revision attachment strategy such as pin-retained, bonded/adhesive, hybrid or unknown. Do not render exact pin positions as factual without version-specific evidence. Separate attachment failure from tile fracture and thermal erosion.

## 3. Pattern-generation specification

1. Parameterize nose, barrel, forward flap, aft flap and aft transition surfaces independently.
2. Generate a staggered hex lattice in each surface domain.
3. Map vertices onto the curved mesh and preserve surface normals.
4. Clip to revision-specific coverage masks and region boundaries.
5. Convert clipped polygons to transition classes: half tile, edge tile, trapezoid, small tile or custom patch.
6. Avoid pathological slivers with a deterministic minimum-area and merge/special-piece rule.
7. Seed subtle appearance variation by vehicle ID and tile ID; do not randomize topology.
8. Render seams/gaps separately from tile faces; avoid relying only on screen-space outlines.
9. Persist per-tile states: installed, missing, cracked, chipped, displaced, heat-damaged, inspected and replaced.
10. Use LOD: geometry near camera, instanced faces at medium range, baked albedo/normal/roughness at distance.

Visual target: dense dark hexagons, narrow seams, subtle tile-to-tile tonal variation, smaller/cut tiles near geometric transitions and a clearly defined windward boundary.

## 4. Gameplay thermal and damage model

This is a low-order gameplay model, not a validated Starship thermal solver.

Heat input proxy: atmospheric density, relative velocity, angle of attack, local flow multiplier and zone-specific coefficient. Use separate zones for nose, windward acreage, flap leading edges, hinge/aerocover interfaces and base/plume regions. NASA TPS workshop material notes that protrusions, steps, gaps and geometric discontinuities can alter local flow and increase heat transfer. [5]

Tile response: track surface temperature, tile bulk temperature, underlayer temperature, hull temperature beneath the tile and cumulative thermal exposure. A two- or three-node lumped thermal network is adequate for an Android gameplay model.

Separate failure modes:
- cosmetic surface discoloration
- coating/glaze degradation
- edge chipping
- through-thickness crack
- tile detachment
- missing tile
- underlayer damage
- local hull overheating

A missing tile exposes the underlayer and increases local hull heat input. Underlayer damage increases severity and persistence of hull heating. Neighbouring-tile risk may be a configurable gameplay effect, not a claimed real propagation law.

After landing, provide a tile inspection map. Allow identification of missing, damaged or suspect tiles; replacement; underlayer patch repair; attachment inspection; and vehicle clearance for another flight. Persist inspection and replacement state in each World.

## 5. Configuration evolution

Treat ship generations as distinct TPS profiles. Each profile should record ship/configuration ID, source date and flight, tile footprint family, attachment approach (known or unknown), coverage-mask revision, transition geometry, gap-filler presence, experimental patches, evidence confidence and source links.

Specialist comparisons document changes around flap edges, aerocovers, aft transitions, small tiles, gap fillers and attachment details. Attribute these as secondary photo analysis, not internal design documentation. [2][3][4]

## 6. Godot and Android implementation

- Use MultiMeshInstance3D or equivalent instancing for tile faces.
- Keep tile state in compact arrays keyed by stable IDs; avoid thousands of heavyweight Nodes.
- Use shared materials with per-instance data for variation and damage.
- Enable collision only for selected inspection interactions.
- Bake distant tile fields into normal/roughness/albedo maps.
- Stream high-detail geometry only near the camera or during inspection.
- Aggregate thermal simulation by zones plus a sparse set of critical tiles.
- Update thermal state at a lower fixed rate than rigid-body physics.
- Add debug overlays for coverage, tile IDs, heat load, damage, missing tiles and evidence confidence.
- Add a revision selector for visual comparison.

## 7. Acceptance tests

- Same revision and seed produce identical IDs and placements.
- No tiles appear outside the selected coverage mask.
- No zero-area or pathological sliver polygons are generated.
- Tiles conform to nose/barrel/flap surfaces without floating or z-fighting.
- No tile mesh bridges a moving flap hinge.
- Missing, cracked and replaced tile states survive save/load in all four Worlds.
- A missing tile increases local underlayer/hull heat exposure versus an intact neighbour under equal conditions.
- Galaxy A15 benchmark records draw calls, visible instances, CPU frame time and GPU frame time.
- Every non-gameplay numeric value in the inspector identifies a source or is marked game approximation.

## 8. Sources

[1] GGH et al., “Comparison of SpaceX’s Starship with winged heavy-lift launcher options for Europe,” CEAS Space Journal (2025). DOI: https://doi.org/10.1007/s12567-025-00625-8 . PDF: https://elib.dlr.de/214509/1/s12567-025-00625-8.pdf  
[2] Ringwatchers, “The Bestagons: Starship’s Upgraded Heat Shield”: https://ringwatchers.com/article/s33-tps  
[3] Ringwatchers, “A Major Improvement: What Changed on Starship 25 & Booster 9?”: https://ringwatchers.com/article/s25-b9-updates  
[4] Ringwatchers, “The Tilewatchers: Analyzing Ship 37’s Tile Experiments”: https://ringwatchers.com/article/s37-tps  
[5] NASA, “NASA Perspective on the Future of Reusable Launch Vehicle Thermal Protection Systems,” 2025: https://ntrs.nasa.gov/api/citations/20250006125/downloads/NASA_TPS_Perspectives_ReusableRocketsWorkshop_RevB.pdf

## Licensing and attribution
This report contains original analysis and implementation recommendations. Linked photographs, diagrams, videos, papers and third-party analysis remain subject to their respective copyright/licence terms. Do not bundle or redistribute reference imagery merely because it is publicly viewable. Maintain source URLs, photographer/author credits, licence status and permission notes in the asset manifest.
