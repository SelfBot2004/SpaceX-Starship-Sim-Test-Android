# Starship Thermal Protection System — Design and Pattern Study

**Status:** Evidence-qualified research baseline; not a SpaceX specification.  
**Research snapshot:** 2026-12-07  
**Target:** Godot 4.4.1, Android-first Starship simulator.

## Executive findings

Starship's thermal protection system (TPS) is a versioned, modular assembly, not simply a black hexagon texture. Its visible signature is a windward-dominant ceramic tile field with a staggered hexagonal acreage pattern, but its most consequential geometry occurs at the nose, forward/aft domes, barrel transitions, flap edges, hinge/aerocover interfaces and aft skirt. These regions use smaller tiles, clipped pieces, transition shapes, seams, gap-management materials and experimental patches. Different ship blocks and flight campaigns should have distinct profiles.

A 2025 DLR-led comparative paper provides useful IFT-4-era reference dimensions: roughly 33 mm thick hexagonal tiles, a roughly 33 mm insulation mat, a tile short diagonal near 24 cm and three welded-on steel pins per tile. It describes full underside and fin coverage, partial upper coverage near the nose and above control surfaces, and 7–8 tile rows above the side midline. Crucially, it says the tile and mat composition was not publicly known. These are approximate estimates for the IFT-4 configuration, not a current V3 specification. [1]

Later public evidence documents substantial evolution. V2-era changes included more mechanical retention, an ablative underlayer in areas where tiles are pinned, tile-edge and transition redesign, and experiments with ways to seal gaps. SpaceX publicly described a compliant wrapping material around mechanically retained tiles ("crunch wrap") for Flight 11. [2][3] V3-era reporting describes revised tile geometry/retainers, experiments on aft flap and aft-skirt tile attachments, leeward test patches and instrumented load-sensing tiles for Flight 13's higher ascent dynamic pressure. [4][5] Flight 15 (13–14 November 2026) returned Ship 42 to a tower catch after a 22.5-hour mission; SpaceX publicly described the heat shield as looking good, but no public formal tile-by-tile damage map or certification was located in this research snapshot. [6]

**Design implication:** keep the tile generator, coverage masks, attachment strategy, underlayer and damage behaviour revision-specific. Do not infer a precise current tile count, composition, gap width or V3 pin layout from older estimates or fan-made diagrams.

## Evidence classes and confidence

- **Primary/public statement:** SpaceX statement or direct public briefing, usually relayed by a reputable outlet.
- **Published technical estimate:** peer-reviewed or institutional technical work; may model/estimate rather than report internal design data.
- **Photographic observation:** feature visible in attributable, dated imagery.
- **Secondary interpretation:** specialist or news analysis of imagery/statements; useful but not a primary engineering specification.
- **Engineering inference:** physically plausible explanation, not confirmed design intent.
- **Game approximation:** deliberate simulator simplification, never a claim about real hardware.
- **Unknown:** no reliable public value established.

Confidence refers to the claim as described, not the entire real-world design.

## 1. Architecture and pattern taxonomy

### 1.1 Global coverage

The TPS is strongly windward-dominant. For the IFT-4-era configuration, the DLR paper describes full underside and fin coverage, partial upper-side coverage around the nose and above control surfaces, and 7–8 rows of tiles above the side midline. [1] This is a useful baseline only. Later configurations show expanded or changed coverage, especially around the nose and flap regions. [3]

The V3 rollout imagery has been interpreted by independent model maintainers as showing a broader wrap around the nose and a different coverage boundary along the barrel. Such angular readings are photographic estimates with several-degree uncertainty, not official dimensions. Keep them as optional low-confidence mask guides, never hard-coded truth. [7]

**Implementation:** store coverage as per-region surface polygons or signed-distance masks in a named profile. Include distinct masks for nose, barrel, flaps, fairings and aft region. Permit local exceptions and experimental patches.

### 1.2 Acreage hexagonal field

The main field is a repeated hexagonal tile lattice. On a cylinder, tile rows should follow the axial direction with circumferential staggering. The field must look manufactured and aligned, not procedurally noisy. Subtle tile-to-tile colour/roughness differences are appropriate; large random rotations or spacing jitter are not.

A hexagonal grid is not a guarantee that every piece is a regular hexagon. Boundary and interference regions require custom shapes.

### 1.3 Nosecone and forward dome

The nose tapers, reducing available circumference toward the tip. If the same number of tiles were continued in every row, tile width would become implausibly small. Public comparisons describe horizontal pattern breaks/seams that reset the tile count as the nose narrows, alongside smaller pieces and revised edge lines. [3]

**Implementation:** use ring/row bands on the nose. At documented or authored reset seams, change the number of circumferential cells and restart the stagger phase. Use custom transition polygons between bands. Do not force a continuous, constant-count lattice all the way to the nose tip. The very tip and upper cap can use separately defined patches.

### 1.4 Barrel and longitudinal section transitions

The barrel is the best region for the base lattice. Public comparisons of later ships show tile-size transitions near external stringers and section boundaries; some very small pieces are placed between stringers, and horizontal seams are retained where the geometry demands a change in tile size. These are configuration-specific photographic interpretations. [3]

**Implementation:** allow axial bands with independent tile pitch, row phase and transition rules. Support narrow infill tiles between structural features. Avoid adding a horizontal seam at every tank-section join: public comparisons indicate some seams were intentionally removed while others remain.

### 1.5 Flaps, hinges and aerocovers

Flaps are independent moving surfaces and must have their own TPS topology. Tile patterns change around leading/trailing edges, static aerocovers and hinge fairings. Aft aerocover edge transitions have been reported to change from square-like edge pieces to skewed trapezoidal pieces; later designs also show gap-filler changes at interfaces. [3]

**Implementation:** separate flap mesh and tile map; explicit exclusion masks for hinge motion, actuator interfaces and clearances; dedicated edge and ramp pieces; no tile mesh spanning a moving joint. Use separate thermal zones for flap acreage, leading edge and hinge/aerocover.

### 1.6 Aft skirt and base

The aft region sees both aerothermodynamic and engine-plume environments. NASA's reusable-launch-vehicle TPS presentation explicitly distinguishes base heat shield, acreage, control surfaces and interfaces, and notes that steps, gaps and protrusions can alter local flow and heating. [8] V3 flight-test reporting says SpaceX added modified tiles and attachment mechanisms in the aft-skirt heat shield and attached multiple tiles to metallic aft-flap surfaces to compare attachment options. [4][5]

**Implementation:** treat aft skirt, engine/base shield, flap surfaces and their interfaces as separate zones. Do not extend the barrel lattice across the engine bay or treat all aft materials as identical.

### 1.7 Special tile classes

Use an explicit taxonomy: regular acreage hexagon; reduced-size hexagon; partial/half hexagon; clipped boundary tile; trapezoidal edge tile; wedge/keystone transition tile; narrow stringer infill tile; nose ring transition piece; flap edge/leading-edge tile; hinge/aerocover ramp or fairing piece; custom penetration/vent tile; experimental test-patch tile; load-sensing/instrumented tile (only where the configuration calls for it). Do not assume every class is used on every ship.

## 2. Physical stack, material and attachment evidence

### 2.1 Published IFT-4-era dimensions

The DLR paper's approximate values are: tile thickness 0.033 m; underlayer/insulation mat thickness approximately 0.033 m; hex tile short diagonal approximately 0.24 m; attachment via three welded-on steel pins per tile. These values are tied to its IFT-4-era description. [1] The 2025 specialist review of the upgraded design describes tile sizes as generally a little under 30 cm across and gives detailed visual discussion of pin groupings, small tiles and attachment variants; that is secondary analysis, not a replacement official dimension. [3]

### 2.2 Material composition — uncertainty is material

The DLR paper states the tile and mat composition was not publicly known at the time of publication. It references environmental reporting that suggests sintered silica tiles with a reaction-cured glass glaze, but uses Shuttle HRSI-like properties as modelling assumptions rather than proof of exact Starship composition. [1]

A 2025 failure-analysis paper describes a low-density silica-composite substrate and a black borosilicate-glass surface coating. This is a published technical description, but it is not an official SpaceX material specification and should be cross-labelled with the DLR uncertainty statement. [9] FAA environmental documentation independently describes the discarded/recovered heat tiles as composed primarily of silica, but does not define the full production recipe or layered stack. [10]

**Simulator policy:** represent the material generically as a low-density ceramic/silica-family insulator with a dark emissive surface coating, while marking exact chemistry, porosity, fibre architecture, coating recipe and current V3 formulation as unknown. Never copy Space Shuttle tile properties as if they were measured Starship properties.

### 2.3 Attachment evolution

- IFT-4-era paper: three welded-on pins per tile. [1]
- Later upgraded V2-era photos: mechanical pin retention is visible/reported across much of the windward field; tiny geometry-constrained pieces and some regions may use adhesive or different attachment methods. [3]
- V2 gap management: SpaceX publicly described "crunch wrap", a wrapping material around tile sides used with mechanically snapped-in tiles, intended to reduce hot-gas access through gaps. [2]
- V3: SpaceX's reported Flight 13 plan explicitly tested modified tiles and attachment mechanisms, including aft-flap and aft-skirt attachment variants and load-sensing tiles. Do not assume one attachment method across the vehicle. [4][5]

**Implementation:** per-profile attachment strategy can be welded-pin-three-point-IFT4-estimate, mechanical-clip-or-pin-reported, adhesive-or-bonded-local, compliant-gap-wrap-reported, experimental, or unknown. These are categorical labels, not a claim about exact current hardware geometry. Use an abstract retention strength and failure mode as game parameters.

### 2.4 Underlayer and gap sealing

Public Flight 10/11 reporting describes white residue and under-tile ablative material eroding where hot gas entered tile gaps. SpaceX stated that sealing the tiles was a lesson learned, then described the "crunch wrap" concept for Flight 11. [2] Specialist V2 comparisons also report a secondary ablative layer in pinned regions and differences between pinned and adhered tile regions. [3]

This is an important system interaction: tile integrity alone does not determine protection. Gap leakage can heat or erode the underlayer even if the tile remains attached.

**Implementation:** represent (a) tile face, (b) joint/gap seal or wrap, (c) compliant/insulating mat, (d) optional local ablative backup layer, and (e) stainless-steel structure as distinct logical layers. The exact local stack is profile-dependent and may be unknown. Model gas ingress through a damaged joint as a local underlayer heat/erosion source, not as uniform temperature increase over the whole hull.

## 3. Evolution by programme phase

This table is a research synthesis; flight/vehicle association is approximate where a source discusses a family rather than a single ship.

| Era / configuration | Publicly observed or reported TPS changes | Evidence and limits |
|---|---|---|
| Early V1 / IFT-1 to IFT-4 | Dark hex tile field; broad windward coverage; IFT-4 dimensions/three-pin estimate documented in 2025 technical paper. | [1]; quantitative values are IFT-4-era estimates, not universal. |
| V2 development / Ship 25–30 family | Nose edge pattern changes; reduced tiny irregular pieces near forward flaps; tile and aerocover transition revisions. | Secondary photo comparisons [3]. |
| Ship 30 / Flight 5 onward | Upgraded retention and revised field; visible pin groupings and small infill tiles in later photo analysis. | Secondary analysis [3]. |
| V2 / Flights 7–11 | Deliberate missing-tile and alternate-material tests; underlayer erosion observed; SpaceX described need to seal tile joints and tested "crunch wrap" around mechanically retained tiles for Flight 11. | SpaceX public comments reported by Ars [2]; Flight 10/11 observations. |
| V3 / Flights 12–13 | New/revised tile geometry and retention; V3-specific transition geometry; leeward experimental patches; aft flap/aft skirt attachment experiments; load-sensing tiles for higher ascent dynamic pressure. | Flight 13 SpaceX statement reported by Spaceflight Now [4][5]; V3 pattern detail from secondary comparisons [7]. |
| V3 / Flight 14 (28 Sep 2026) | Three Starlink satellites carried cameras to inspect the ship's heat shield; sample tiles were part of the mission's inspection/test programme. Public reporting records tile loss during the flight's hot-staging sequence, so ascent retention and entry performance must be assessed separately. | Mission coverage [11][12]; distinguish observed shedding from later entry damage. |
| V3 / Flight 15 (13–14 Nov 2026) | Ship 42 completed a 22.5-hour mission, returned from orbit and was caught by the launch tower. Public statements described the heat shield positively; no formal public tile-level damage/inspection report was located in this snapshot. | Reuters [6] and contemporaneous reporting [13]. |

Do not infer that successful landing or catch means the TPS required no inspection or refurbishment. Flight success, tile retention, thermal protection, post-flight condition and rapid reusability are separate acceptance dimensions.

## 4. Tile pattern generation — implementation specification

### Coordinate system
Use a local 2D surface domain for each region:
- cylinder/barrel: u = axial distance, v = circumferential arc length
- nose/dome: u = axial or meridional distance, v = circumferential angle or arc
- flap: local surface UV on the flap mesh
- irregular interface: local tangent-plane polygon domain

### Deterministic staggered hex lattice
1. Define nominal pitch and hex orientation per profile/region.
2. Generate rows in the region's 2D parameter domain.
3. Offset alternate rows by half the horizontal pitch.
4. Map each polygon to the 3D surface using the region's surface evaluator.
5. Clip polygons against the coverage mask and region boundaries.
6. If a polygon is clipped, classify it as a transition tile rather than pretending it is a regular hex.
7. At nose reset seams, change the row's circumferential cell count and reset phase.
8. Add explicit structural exclusion masks for stringers, hinges, aerocovers, vents, QD interfaces and moving clearances.
9. Fill narrow remaining spaces with approved special classes; enforce a minimum polygon area and maximum aspect ratio.
10. Assign stable IDs from vehicle profile, region, band, row, cell and piece variant.

### Geometry and appearance
- Make the tile surface conform to the underlying hull curvature.
- Use a small, consistent seam/gap width as a game approximation; do not claim it is measured real clearance.
- Use a separate dark joint/seal material and optional underlayer reveal.
- Keep tile edges crisp but slightly bevelled; avoid exaggerated grout lines.
- Use region-specific meshes/materials for nose, barrel, flaps and aft zone.
- Support tile thickness only in near-camera inspection LOD; far LOD should use baked normal/roughness and albedo.

## 5. Thermal, mechanical and maintenance model

This is a gameplay model, not CFD, finite-element analysis or a validated Starship TPS solver.

### Thermal input
Calculate a zone-level heating proxy from atmospheric density, relative velocity, angle of attack, local surface orientation, a profile-specific heating multiplier and a boundary-layer/discontinuity factor. Keep convective and radiative contributions conceptually separate if the existing flight model supports it. Interfaces, gaps, protrusions and steps deserve local multipliers because NASA TPS material notes these can alter flow and increase heat transfer. [8]

### Low-order thermal network
For each zone and selected critical tiles, track exposed surface temperature, tile bulk temperature, underlayer temperature, hull skin temperature, cumulative thermal dose and coating condition/emissivity proxy. Use a 2–3 node lumped model. Update at a lower cadence than rigid-body physics. Aggregate the bulk of the acreage by zone and only simulate detailed tile states for visible or high-risk tiles.

### Failure taxonomy
- cosmetic discoloration / soot / plasma staining
- coating erosion or loss
- surface pitting / roughness increase
- edge chip
- through-thickness crack
- tile displacement
- attachment/retention failure
- complete tile loss
- joint-seal failure / hot-gas ingress
- underlayer erosion / ablation
- local hull overtemperature / oxidation / structural damage

Do not collapse all these into one tile-health scalar. Separate tile material condition, retention condition, seal condition, underlayer condition and hull temperature.

### Load and vibration
During ascent, model inertial and aerodynamic loads on tile attachments separately from entry heating. Flight 13 load-sensing tile tests were explicitly intended to gather data under higher dynamic pressure. [4][5] Use dynamic pressure, vibration proxy and local geometry as game inputs; do not fabricate real retention load limits.

### Maintenance loop
After landing/catch: produce a visual/thermal inspection map; identify missing, cracked, displaced and suspect tiles; flag joint-seal and underlayer erosion from heat streaks/residue; inspect retention hardware and nearby structure; replace tiles or repair underlayer/seal as separate operations; record inspection confidence and work performed; calculate turnaround time and launch clearance from outstanding tasks.

Persist tile IDs, damage, inspections and repairs per vehicle in each of the four Worlds.

## 6. Godot 4.4.1 / Android performance plan

- Render tile acreage with MultiMeshInstance3D or batched mesh surfaces; do not spawn a Node per tile.
- Keep persistent tile states in compact packed arrays or dictionaries keyed by stable IDs.
- Use a shared small set of materials with per-instance custom data for tile class, shade, roughness and damage.
- Use no per-tile collision during flight; enable sparse inspection hit targets only in close-up service mode.
- Bake far-field albedo/normal/roughness maps; use instanced geometry only near the camera.
- Use a single region mesh or chunk per hull region to reduce draw calls.
- Update thermal state by region at low frequency; sparse critical-tile simulation can run on a lower-rate accumulator.
- Avoid per-tile shader loops over neighbours. Precompute adjacency only for critical regions or service inspection.
- Profile the Galaxy A15 target at 720p; record visible tile count, draw calls, CPU/GPU frame time, memory and thermal throttling.
- Add debug overlays: coverage mask, tile class, tile ID, attachment mode, heat flux proxy, surface temperature, underlayer temperature, seal leak, damage state and evidence class.

## 7. Acceptance and regression tests

### Pattern
- Deterministic seed produces identical tile IDs and placement.
- Coverage boundary exactly respects selected profile masks.
- Nose row reset changes cell count without cracks or overlaps.
- No zero-area polygons, extreme slivers or inverted normals.
- Barrel rows retain consistent stagger and do not drift circumferentially.
- Transition tiles fit flap edges, dome seams and structural exclusions.
- No tile mesh bridges a moving flap hinge or actuator clearance.

### Physics/gameplay
- Under identical conditions, a missing tile raises local underlayer/hull heat load versus intact tile.
- A leaking seam produces a localized streak/underlayer response, not uniform hull heating.
- Tile loss due to ascent loads can occur independently of entry thermal failure.
- A tile may survive thermally but fail mechanically, and vice versa.
- Ablative underlayer consumption is persistent and cannot be reset by replacing only the surface tile.
- Damage and repair survive save/load in all four Worlds.
- Successful catch/landing does not automatically mark every tile serviceable.

### Performance and diagnostics
- Galaxy A15 720p benchmark reports CPU/GPU frame time, draw calls, visible tile instances, memory and thermal state.
- Distant LOD has no per-tile Nodes/colliders.
- Every engineering parameter displays source/evidence class or game approximation.
- Profile changes cannot silently migrate a saved tile state to an incompatible topology.

## 8. Uncertainty register

| Topic | Current status | Simulator treatment |
|---|---|---|
| Exact current V3 tile chemistry | Not officially specified in sources reviewed; research papers offer material descriptions. | Generic silica-family ceramic with uncertainty label. |
| Exact tile dimensions on V3 | No reliable official public specification located. | Use IFT-4 estimate only for IFT-4 profile; V3 visual scale derived from image calibration and labelled estimate. |
| Exact current tile count | Public reporting commonly says roughly 18,000; exact per-ship count/configuration not confirmed. | Do not hard-code as a technical constant; generated count follows profile geometry. |
| V3 attachment pin/clip geometry | Modified mechanisms reported/tested; exact design not publicly documented. | Abstract retention strategy; visual variants only when reference evidence supports. |
| Gap width and seal composition | Not authoritatively quantified. | Configurable game parameter; never label as real dimension. |
| V3 coverage angular boundaries | Photo-based estimates exist, not official measurements. | Optional low-confidence profile mask with adjustable controls. |
| Reflight life / refurbishment burden | Flight 15 positive public comments, but no formal TPS damage map or certified turnaround data located. | Model inspection and maintenance; don't infer zero refurbishment. |
| Neighbour-to-neighbour damage propagation | No validated Starship-specific law located. | Optional gameplay heuristic, explicitly approximate. |

## 9. Sources

[1] GGH et al., “Comparison of SpaceX’s Starship with winged heavy-lift launcher options for Europe,” CEAS Space Journal (2025), section 2.1.4. DOI: https://doi.org/10.1007/s12567-025-00625-8 ; PDF: https://elib.dlr.de/214509/1/s12567-025-00625-8.pdf  
[2] Ars Technica, “SpaceX’s lesson from last Starship flight? ‘We need to seal the tiles.’” (2025): https://arstechnica.com/space/2025/09/spacexs-lesson-from-last-starship-flight-we-need-to-seal-the-tiles/  
[3] Ringwatchers, “The Bestagons: Starship’s Upgraded Heat Shield” (V2 comparison): https://ringwatchers.com/article/s33-tps  
[4] Spaceflight Now, Flight 13 preview and SpaceX-provided TPS test description (2026): https://spaceflightnow.com/2026/07/23/live-coverage-spacex-ready-for-2nd-attempt-to-launch-starship-flight-13-following-post-abort-engine-work/  
[5] Ars Technica, “SpaceX is gearing up for Starship’s 13th test flight later this week” (2026): https://arstechnica.com/space/2026/07/spacex-is-gearing-up-for-starships-13th-test-flight-later-this-week/  
[6] Reuters, “SpaceX’s Starship aces first return to Texas” (14 Nov 2026): https://www.reuters.com/business/aerospace-defense/spacexs-starship-aces-first-return-texas-2026-11-14/  
[7] Spacecraft Models, Starship dimensions repository, heat shield section (community-maintained image-derived estimates; low confidence): https://github.com/spacecraft-models/starship/blob/main/dimensions.md  
[8] NASA, “Considerations for future reusable launch vehicles,” Reusable Rockets Workshop (2025): https://ntrs.nasa.gov/api/citations/20250006125/downloads/NASA_TPS_Perspectives_ReusableRocketsWorkshop_RevB.pdf  
[9] “Failure Analysis of Heat Shield Tiles in Spacecraft Thermal Protection Systems,” Journal of Failure Analysis and Prevention (2025): https://doi.org/10.1007/s11668-025-02339-9  
[10] FAA, “Mitigated Finding of No Significant Impact and Record of Decision,” environmental review: https://www.faa.gov/media/94336  
[11] Space.com, Starship Flight 14 live coverage (28 Sep 2026): https://www.space.com/news/live/spacex-starship-flight-14-live-updates-sept-28-2026-starship-first-orbital-launch-attempt  
[12] Liftoff Videos, Starship Flight 14 video index: https://liftoffvideos.com/program/starship/  
[13] Shattered, Flight 15 heat shield summary (5 Dec 2026; secondary, not a formal inspection report): https://shattered.io/starship-heat-shield-looks-great-22-5-hour-flight-14-orbits/

## Image and asset rights

Do not copy imagery from linked sources into the repository unless its licence or explicit permission permits redistribution. The image manifest is a discovery/credit record, not a grant of rights. Use images only as transient visual references or link to the source page. Record photographer, original publisher, source URL, licence and permission status for every image asset before bundling it.
