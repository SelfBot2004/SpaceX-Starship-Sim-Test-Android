# Starship Vehicle Asset Design Pack — Group 1

Status: DESIGN SPECIFICATION / PHOTO RESEARCH COMPLETE FOR FIRST PASS  
Branch: `assets/starship-vehicle-design-lod0-4`  
Scope: Starship upper-stage family only. Booster, engines as standalone assets, facilities and environment are separate groups.  
Engine target: Godot 4.4.1, Android ARM64 first, desktop-quality source meshes retained where practical.

## 1. Modelling principles

This is a physically scaled, modular asset family, not one generic rocket mesh with different labels. Each historically distinct configuration receives its own configuration data and only shares geometry where the real hardware is demonstrably common.

- Reference hierarchy: current SpaceX vehicle and update pages; dated SpaceX flight material; NASA technical material; high-resolution ground photography; specialist photo analysis; finally measured estimates.
- Never use a later vehicle's details to fill gaps in an earlier prototype without marking the substitution.
- Distinguish observed, officially stated, photo-measured estimate, inferred, and speculative geometry.
- No SpaceX logo or trademark applied as game branding. Vehicle serials and real-world markings may be represented only where appropriate to the selected historical vehicle.
- Keep mesh scale in metres. Model origin at vehicle longitudinal axis, base plane at aft skirt reference, +Y longitudinal in Godot project convention to be confirmed against existing project coordinates before import.
- Make vehicle configuration data-driven: height, diameter, tank volumes, flap geometry, TPS coverage, engine interface, nose shape, catch features, access ports and variant date/source.

## 2. Reference dimensions and confidence

### Current public Starship V3 reference envelope

SpaceX's public Starship page states approximately 52 m upper-stage height and 9 m diameter; the full stack is approximately 124 m. SpaceX's V3 update describes redesigned propulsion, increased propellant volume, improved RCS, revised aft systems, single actuator with three motors per aft flap, four docking drogues, propellant transfer connections and an enhanced PEZ mechanism.

Use these as the baseline for the V3 asset:
- Overall ship height: 52.0 m nominal design envelope (public rounded figure).
- Outer diameter: 9.0 m.
- Cylindrical barrel, forward ogive/nose, forward flaps, aft flaps and engine bay.
- Exact nose profile, flap planform, hinge geometry, tile boundaries and most small-system dimensions are not fully published. These must be photographically reconstructed and tagged as estimated, not asserted as official dimensions.

### V1 / V2 / V3 versioning

- V1: first orbital-test-era design. Shorter ship (about 50.3 m in public comparison material), four-flap layout and early aft/engine details. Model the actual serial's state where photographs support it.
- V2: taller upper stage (about 52.1 m in public comparison material), revised nose/flap/tank details and the separate vented hot-stage ring belongs to the booster/stack interface, not the standalone ship hull.
- V3: approximately 52 m ship; revised aft plumbing and flap actuation; no generic V2 aft close-out assumptions; docking/propellant-transfer features and revised payload deployment system.
- Historical serial families (Mk1/Mk2/Mk3, SN1–SN19, Ship 20–29, 30–39, 40–47) are not all clean-sheet meshes. Use configuration deltas and per-serial evidence, including prototypes which were incomplete, ground-test-only, destroyed or never flown.

### Uncertainty policy

| Feature | Treatment |
|---|---|
| 9 m diameter | Published baseline |
| V1/V2/V3 rounded ship heights | Public comparison values; retain source/version context |
| Exact ogive profile | Photo-measured estimate; store measurement method and uncertainty |
| Flap outlines / hinges | Per-generation photographic reconstruction |
| TPS tile size, pinning, adhesive and coverage | Per-generation photographic evidence; no assumed universal pattern |
| Tank dome / internal bulkhead geometry | Use disclosed engineering evidence only; otherwise simplified and flagged |
| V3 docking drogues / propellant interfaces | Feature presence from SpaceX update; precise dimensions and placement require photo/diagram evidence |
| V4 and later | Concept / future gate only; no false “accurate” geometry |
| Crew, tanker, depot and lunar configurations | Build from disclosed architecture where available; mark proposed geometry as fictional interpretation |

## 3. Shared master mesh architecture

Create a master ship assembly from independently authored components:
1. Nose cap and ogive shell.
2. Forward payload-bay barrel.
3. Mid barrel / tank barrel.
4. Aft barrel and LOX tank section.
5. Aft skirt / engine bay transition.
6. Forward flap pair, hinges, actuators and fairings.
7. Aft flap pair, hinges, actuators and fairings.
8. Heat-shield tile field and local transition tiles.
9. Leeward-side exposed stainless-steel shell and raceways.
10. Catch / lifting pins or sockets only on generations where evidenced.
11. Payload door and deployment hardware only on relevant payload variants.
12. RCS ports, vents, antennae, cameras and docking/propellant-transfer fittings only on evidenced generations.

Each component must have:
- Stable component ID and parent attachment.
- Real-world scale and local coordinate frame.
- Collision representation separate from render mesh.
- LOD visibility group.
- Material slot and UV channel contract.
- Animation pivot and mechanical limits if moving.
- Source IDs, confidence, variant applicability and revision history.

Avoid one monolithic mesh. The design must permit flap replacement, damaged tile patches, missing panels, refurbishment and variant swaps without remodelling the entire vehicle.

## 4. Shape and surface construction

### Nose and ogive
- Reconstruct longitudinal profile from orthographic or near-orthographic photographs with perspective correction.
- Preserve nose tip radius and shoulder transition; do not use a mathematically perfect cone.
- Use enough radial segments for a smooth highlight at LOD0, with silhouette-preserving decimation at lower levels.
- Model visible circumferential and longitudinal weld/seam lines as geometry only when they create real silhouette or shadow; otherwise use normal/roughness detail.
- Keep TPS tile boundaries as a separate conformal surface, not painted black polygons on the steel shell.

### Cylindrical hull
- Use a high-sided cylinder with controlled radial segmentation and separate ring/barrel sections.
- Circumferential welds, longitudinal seams, local reinforcement and access openings must align to reference photographs.
- Avoid repeating identical weld spacing across every historical vehicle.
- Steel appearance is not mirror chrome. Use anisotropic/brushed roughness variation, broad environment reflections and restrained panel-to-panel differences.
- Cryogenic frost and condensation are dynamic optional overlays, not permanent albedo.

### Flaps
- Four-flap configuration is represented by four separate mechanical assemblies.
- Forward and aft flap planforms are version-specific.
- Include hinge barrels, clevises, actuator housings, linkages, fairings and visible fasteners where photographs support them.
- Animate around physically plausible hinge axes; avoid rigid-body rotation around the flap centre.
- V3 aft flap actuation must support the SpaceX-described single actuator with three motors per flap. Earlier generations retain their own arrangement where evidence supports it.
- Collision surfaces follow flap deflection and cannot be left at the stowed pose.

### Thermal protection
- TPS is a separate mesh/material system with explicit coverage mask, tile boundaries, edge transitions and damaged/missing tile states.
- Tile topology must follow the vehicle's local curvature and tile-size variation at compound surfaces.
- Do not proceduralise a perfectly uniform honeycomb across nose, barrel, flap, aft and transition areas.
- Keep a small gap/edge treatment based on photo evidence; do not invent precise tile thickness.
- Reuse the existing TPS research data and profile system; this group does not overwrite it.

### Aft section
- Model the outer skirt/engine-bay silhouette accurately, with the generation-specific close-out geometry.
- V3 must not inherit V1/V2 shroud and aft close-out details where SpaceX says those were deleted/rerouted.
- Detailed engine nozzle meshes belong to the separate propulsion group; this asset exposes accurate mount apertures, attachment positions and occlusion masks.

## 5. LOD budgets

Budgets are per complete ship render assembly, excluding separately instanced engine internals, optional debris, shadow proxies and cockpit/UI assets. These are initial ceilings to profile, not promises of frame rate.

| LOD | Ship triangles | Hull radial segments | TPS representation | Small hardware |
|---|---:|---:|---|---|
| LOD0 | 350k–650k | 192–256 | Individual tile geometry in close inspection zones; remainder high-quality tile surface | Geometry for visible hinges, pins, fasteners and ports |
| LOD1 | 120k–220k | 128–160 | Tile mesh with baked normals; selected edge geometry | Simplified hinges and actuator housings |
| LOD2 | 35k–70k | 64–96 | Normal/roughness atlas, no individual tile geometry | Remove bolts, merge small fittings |
| LOD3 | 8k–18k | 32–48 | Baked tile/steel contrast and silhouette | Remove most hardware |
| LOD4 | 1.5k–4k | 16–24 | Material-level colour blocks | None; preserve only recognisable flap silhouette |

Additional constraints:
- Use shared materials and texture atlases across same-generation ships.
- LOD0 should be loaded only near the player, inspection camera or replay camera.
- Use hysteresis for LOD transitions to prevent visible popping.
- Use normal-map/baked surface detail rather than high-poly microgeometry at distance.
- Do not make all 47 historical serials simultaneously resident in memory. Stream selected vehicles and unload inactive variants.
- Use impostor/billboard only for distant static display vehicles, not active flight or catch-critical assets.
- Collision LOD is independent: simple capsule/cylinder for broad flight collision, detailed local collision only around catch/contact/inspection interactions.

## 6. Texture and material specification

| Map | Close-up target | Mid-distance target | Notes |
|---|---|---|---|
| Base colour | 4K atlas per vehicle family, optional 8K only for hero inspection asset | 2K or shared atlas | Keep albedo physically restrained |
| Normal | 4K | 2K | Welds, tile edges, brushed grain and shallow fasteners |
| Roughness | 2K–4K | 1K–2K | Essential to distinguish stainless steel, black TPS and soot |
| Metallic | 1K–2K | 1K | Steel/TPS/paint masks |
| AO | 2K | 1K | Baked only for stable geometry |
| Decal atlas | 2K | 1K | Serial marks, warning stencils, camera windows, inspection marks |

Target Android texture memory: keep the active ship's base set within a measured budget; stream higher-resolution inspection textures only when requested. Prefer KTX2/Basis-compatible compressed imports after visual quality checks on Mali-G57. Avoid relying on desktop-only anisotropic or shader effects.

## 7. Variant catalogue

### Early prototypes
- Starhopper: distinct squat steel test hopper; separate model, not a stretched ship.
- Mk1/Mk2: early full-scale prototype construction differences and test hardware.
- Mk3: use only if a specific photographed/configuration definition exists; avoid invented in-between design.
- SN1–SN19: per-serial configuration states, including incomplete, test-only and retired/destroyed states. Prioritise SN8, SN9, SN10, SN11, SN15, SN16 where photo coverage is richer; other serials can be lower-fidelity display variants until better evidence exists.

### Ship 20–29
- Preserve the early orbital prototype shape and construction state.
- Ship 20/21 etc. should not all receive the same tile and flap treatment.
- Include tile inspection and non-tiled leeward-side photographs as separate surface references.
- Capture the prototype-specific engine section and forward flap support geometry.

### Ship 30–39
- Represent V2-to-V3 transition as explicit deltas, not one generic generation.
- Ship 33 and Ship 37 photo studies are useful for tank, TPS and flap experiments.
- Ship 39 / first V3: use nose, aft fin/tile, rollout and cryoproof imagery as a key hero reference set.

### Ship 40–47
- Use dated per-vehicle photographs and official updates to establish actual state.
- Do not assume serial number alone proves a specific internal or external configuration.
- Keep prototype/test articles separate from flight-ready state where the evidence indicates this.

### V1, V2 and V3 production variants
- Maintain separate generation presets with component-level deltas.
- V1: early flight geometry and four grid/catch interface context belongs partly to the booster asset; do not accidentally attach booster details to ship.
- V2: later hull/flap/TPS and hot-stage stack interface context.
- V3: updated Raptor 3 interface, aft close-out, flap actuation, docking and propellant transfer features, payload dispenser changes.

### Specialist configurations
- Tanker: variant is primarily fluid-system and mission-equipment changes; do not invent external tanks unless supported.
- Depot: long-duration cryogenic management, docking/transfer hardware and mission-specific insulation/thermal details.
- Crew: pressure vessel, life-support, abort/escape and crew access details require substantiated architecture; until then it is a fictional gameplay variant clearly labelled.
- Lunar/HLS: landing configuration, lunar propulsion and surface systems must be based on NASA/SpaceX disclosed HLS architecture. It is not a standard Earth-return ship with landing legs pasted on.
- PEZ/payload deployment: dedicated internal payload bay and door/dispenser arrangement, with deployment animation and payload-clearance envelopes.

## 8. Photographic reference atlas

The following references are visual evidence, not blanket permission to redistribute source images. Link to originals and retain photographer/organisation credit. Before shipping any photograph or derivative texture, verify its individual licence and usage terms. For production, prefer original procedural textures and geometry traced from licensed/public-domain imagery.

| ID | Subject / use | Reference |
|---|---|---|
| SHIP-PHOTO-001 | Ship 39 nose cone, tile field and manufacturing context | https://www.ixbt.com/news/2026/1/5/HCHcEXHXEAA8cqm_large.jpg |
| SHIP-PHOTO-002 | Ship 39 tail/flap tile coverage and edge transitions | https://www.ixbt.com/news/2026/1/5/HCHcEXHXEAA8cqm_large.jpg |
| SHIP-PHOTO-003 | V2 flap hinge and actuator arrangement, close-up | https://api.ringwatchers.com/images/7fbcc639-6c95-4de2-933d-7ac3030a4435-large.jpg |
| SHIP-PHOTO-004 | Ship 37 heatshield tile and flap edge detail | https://api.ringwatchers.com/images/5bf4baf0-2365-4e5b-be91-53d9011bcb17-medium.jpg |
| SHIP-PHOTO-005 | Ship 33 hull tank access ports and reinforcement | https://api.ringwatchers.com/images/b74ebac6-2e0c-4dba-8451-7acea967d674-medium.jpg |
| SHIP-PHOTO-006 | Ship 39 tiled nosecone in Megabay 2 | https://pbs.twimg.com/media/HAyYmR0WYAA-Zu3.jpg |
| SHIP-PHOTO-007 | Ship 20 tile inspection and tile attach points | https://commons.wikimedia.org/wiki/Category:SpaceX_Starship_(spacecraft)_at_SpaceX_Starbase_Launch_Site |
| SHIP-PHOTO-008 | Ship 20 non-tiled side / exposed stainless-steel comparison | https://commons.wikimedia.org/wiki/Category:SpaceX_Starship_(spacecraft)_at_SpaceX_Starbase_Launch_Site |
| SHIP-PHOTO-009 | SN9 open rear flap and early actuator arrangement | https://commons.wikimedia.org/wiki/Category:SpaceX_Starship_(spacecraft)_at_SpaceX_Starbase_Launch_Site |
| SHIP-PHOTO-010 | SN16 external pipework, hoses and surface construction | https://commons.wikimedia.org/wiki/Category:SpaceX_Starship_(spacecraft)_at_SpaceX_Starbase_Build_Site |
| SHIP-PHOTO-011 | Ship 39 rollout and V3 production context | https://www.space.com/space-exploration/spacexs-ship-39-is-so-cool-in-starship-v3-test-space-photo-of-the-day-for-march-9-2026 |
| SHIP-PHOTO-012 | SpaceX official V3 design changes and vehicle configuration | https://new.spacex.com/updates |
| SHIP-PHOTO-013 | SpaceX official Starship baseline dimensions and system overview | https://new.spacex.com/vehicles/starship |
| SHIP-PHOTO-014 | Dated official flight imagery for vehicle-specific states | https://www.spacex.com/launches/starship-flight-13 |

### Reference capture requirements still open
- Capture orthographic front, side, rear, windward, leeward and 3/4 views for every hero generation.
- Capture flap hinge, actuator, tile transition, nose tip, aft skirt, tank port, raceway, docking fitting and catch-pin macro views.
- Record source date, vehicle serial, generation, camera angle, likely focal length/perspective distortion and licence status.
- Current atlas is a first-pass curated index; it is not yet a fully downloaded, licence-cleared image pack.

## 9. Asset acceptance checklist

- [ ] Overall diameter and height match the selected generation's documented envelope.
- [ ] Side silhouette aligns with a corrected reference image within stated tolerance.
- [ ] Flap planforms and hinge axes are version-specific and mechanically coherent.
- [ ] TPS coverage mask matches the selected serial/generation, not a generic full-wrap pattern.
- [ ] Welds, access ports, raceways, pins and fittings are placed only where supported.
- [ ] Materials read correctly under neutral daylight, overcast, night and high-contrast lighting.
- [ ] No chrome-like stainless steel or uniformly black TPS unless a specific photo supports it.
- [ ] LOD0–LOD4 silhouettes and shading are visually compared side-by-side.
- [ ] No LOD transition changes vehicle silhouette visibly at normal gameplay distances.
- [ ] Collision proxies match the physical body and moving flap state.
- [ ] Asset loads on Android with texture and draw-call budgets recorded.
- [ ] Source, licence, confidence and variant applicability metadata are complete.

## 10. Source notes

- SpaceX, Starship vehicle overview: https://new.spacex.com/vehicles/starship
- SpaceX, Introducing Starship V3: https://new.spacex.com/updates
- SpaceX, Starship Flight 13: https://www.spacex.com/launches/starship-flight-13
- NASA, Starship V3 wind tunnel tests: https://www.nasa.gov/directorates/esdmd/artemis-campaign-development-division/human-landing-system-program/nasa-spacex-advance-wind-tunnel-tests-for-starship-rocket/
- Wikimedia Commons Starship build-site category: https://commons.wikimedia.org/wiki/Category:SpaceX_Starship_(spacecraft)_at_SpaceX_Starbase_Build_Site
- Wikimedia Commons Starship launch-site category: https://commons.wikimedia.org/wiki/Category:SpaceX_Starship_(spacecraft)_at_SpaceX_Starbase_Launch_Site
- Ringwatchers, flap/nosecone analysis: https://ringwatchers.com/article/s33-nose
- Ringwatchers, Ship 37 TPS analysis: https://ringwatchers.com/article/s37-tps
- Ringwatchers, Ship 33 tank analysis: https://ringwatchers.com/article/s33-tanks

This is a design/research deliverable. No claim is made that these meshes or textures have already been built or imported into the game.
