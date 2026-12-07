# 2.5D Sprite Visual System — Production Specification

**Status:** Active implementation specification  
**Target:** Godot 4.4.1, Android ARM64, Galaxy A15-class hardware  
**Branch:** `development`  
**Rendering constraint:** 2D CanvasItem/sprite rendering only. No 3D nodes, meshes, cameras, physics bodies or 3D renderer.

## 1. Visual target

The game must read as a convincing three-dimensional vehicle and launch site while remaining a 2D sprite renderer. This is a 2.5D presentation system, not a flat side-view illustration and not a hidden 3D scene.

Use authored multi-view sprite sets, modular articulated layers, high-quality material maps and consistent directional lighting. The player should perceive a cylindrical stainless-steel hull, curved nose, engine bells, tiled windward surface, shadowed leeward surface, protruding flaps and depth changes as the vehicle pitches, rolls and changes camera angle.

The renderer must not claim true volumetric geometry. Where the available sprite views cannot represent an angle accurately, blend/cross-fade to the nearest authored view or constrain the camera to a valid view rather than stretching a side sprite into an implausible shape.

## 2. Evidence and variant discipline

Every production asset must carry an evidence record with:
- asset ID, vehicle/facility generation and applicable serial range;
- reference IDs and exact source URLs;
- observation date and source capture date where known;
- evidence class: PUBLISHED, OBSERVED, MEASURED_ESTIMATE, INFERRED or FICTIONAL_GAMEPLAY;
- measured dimensions and confidence, or explicit null/unknown values;
- source creator, licence, attribution and derivative permission;
- texture/atlas version and QA status.

Never transfer later-generation hardware onto earlier vehicles. Keep Starship V1/V2/V3 and Super Heavy V1/V2/V3 configurations separate. V4+ remains disabled/speculative until supported by dated evidence. A published envelope does not establish detailed geometry.

Current public-reference anchors already encoded in the asset data include:
- public V3 Starship envelope: 52 m × 9 m;
- public V3 Super Heavy envelope: 72 m × 9 m;
- V3 Super Heavy: three larger/repositioned grid fins, revised catch point and integrated hot-stage;
- V3 Starship: revised aft flap actuation, four docking drogues, propellant-transfer interfaces and revised RCS;
- Raptor 3 external presentation differs from Raptor 2 and earlier engines;
- Pad 2 / Tower 2 differs from the historic Pad 1 / Tower 1 arrangement.

Treat these as source-data anchors, not a substitute for photographic calibration. Keep null dimensions null until supported.

## 3. Sprite-view architecture

### 3.1 Directional view atlas

Each major vehicle needs authored sprite views at a consistent pixel scale and pivot:
- broadside / reference side;
- front-on;
- rear engine-bay view;
- front three-quarter;
- rear three-quarter;
- windward and leeward side views;
- intermediate roll views for a full 360-degree axial rotation.

The initial target is 8 directional azimuth views × 16 axial-roll frames where useful. Do not multiply every combination into a huge uncompressed atlas: separate directional sheets, use atlas regions, and load only the active vehicle family. Use 4 or 8 roll frames for distant LOD and 16 for hero/close LOD. Blend adjacent views with short, bounded cross-fades; never interpolate unrelated silhouettes.

All frames for one asset share the same canvas size, vehicle origin, baseline, scale and transparent padding. Define pivots and bounding boxes in a machine-readable manifest. Keep the vehicle's longitudinal axis consistent with the current renderer's local convention.

### 3.2 Layered articulation

Vehicle layers are separate sprites with explicit pivots and animation channels:
- nose and forward hull;
- tank barrel and circumferential weld bands;
- windward TPS field and tile-edge overlay;
- leeward stainless field;
- forward flaps, aft flaps, hinge covers and actuators;
- grid fins, shafts and catch-point details;
- aft skirt / thrust structure;
- engine bells, gimbal frames and engine state overlays;
- RCS pods, vents, cameras, antennas and payload hardware;
- damage, heat tint, soot, tile loss and repair overlays.

Articulated layers must follow the same simulation state as their physical/control counterpart. No decorative flap or engine animation may contradict control telemetry. Keep collision/physics proxies separate from artwork, and use the existing articulation contract.

### 3.3 Depth cues without 3D

Use the following cues in combination:
- directional hull shading with a stable light vector;
- view-dependent highlight bands and Fresnel-like edge brightening baked into sprite variants;
- normal-map lighting on Sprite2D layers where supported and measured;
- roughness/metalness response represented through authored highlight/roughness atlases and restrained 2D light overlays;
- ambient-occlusion/contact-shadow sprites at flap roots, engine mounts, tower contacts and ground interfaces;
- perspective scale and parallax for background/site layers;
- silhouette changes between authored azimuth views;
- separate near/far sprite layers for engine clusters and tower mechanisms;
- specular highlight movement tied to camera/light direction, not random animation.

Do not apply a single generic metallic gradient to every generation. Stainless steel, oxidised stainless, ceramic TPS, painted structural steel, refractory concrete, cryogenic insulation, glass, rubber, cable and water each need their own material response.

## 4. Texture/material pipeline

Production texture sets should use:
- base colour/albedo (sRGB);
- tangent-space normal (linear);
- roughness (linear);
- metallic (linear);
- optional ambient occlusion;
- emissive for engines, lights and heating only;
- optional height only for close inspection if the measured mobile cost justifies it.

Use the normal convention documented in the texture manifest and keep atlas UVs aligned exactly across channels. Do not infer normals from arbitrary photographic lighting. Use authored normal maps or derive them from controlled source artwork and inspect the result under neutral, hard-sun, overcast, night-floodlight and wet-lighting conditions.

Material families:
- brushed stainless: anisotropic directional grain, subtle rolled-sheet variation, weld heat tint, fingerprints and rain streaks;
- oxidised stainless: rougher metal with local heat tint and salt/weather patches;
- TPS ceramic: dark high-roughness tile faces, visible gaps, edge chips and per-tile value variation;
- ablative/insulation: layered roughness, cracks, erosion and local loss;
- structural steel and safety paint: welds, mill scale, worn paint and chipped edges;
- refractory concrete: spalling, water staining and thermal erosion;
- cryogenic insulation: seams, bands, condensation and frost;
- glass/rubber/cable/water: distinct roughness, reflection and deformation cues.

Use reusable trim sheets for welds, seams, fasteners, cable jackets and pipe fittings. Do not create unique high-resolution UV/texture data for every bolt or tile.

## 5. Vehicle-specific accuracy

### Starship
Build nose ogive, nose cap/joint, forward tank, common dome transition, aft tank, aft closeout, flap planforms and TPS boundaries from generation-specific references. Tiles must be a distinct ceramic field with real gaps and transition boundaries, not a repeated checker pattern. Preserve windward/leeward differences and dated tile changes. V3-specific aft actuation and transfer/docking hardware must not appear on V1/V2.

### Super Heavy
Keep generation-specific tank segmentation, interstage/hot-stage, engine cluster, aft skirt, grid-fin count/planform/clocking, catch interface and QD positions. Public V3 baseline uses three grid fins; earlier four-fin arrangements remain separate. Do not expose internal actuators through the outer hull except in an explicit inspection/cutaway mode.

### Raptor
Separate Raptor 1/2/3 and sea-level/vacuum variants. Raptor 3 must not inherit the external pipe/shroud clutter of Raptor 2. Engine bells must use curved bell silhouettes, not straight cones. Gimbal motion, ignition, shutdown, engine-out and plume state are independent animated channels.

### Mechazilla, towers and pads
Create distinct dated Pad 1/Tower 1 and Pad 2/Tower 2 sprite kits. Tower art needs the four-leg lattice silhouette, cross-bracing, platforms, rails, carriage, chopsticks, contact pads, actuators, QD arms, cables, service lines, lights and foundations. Moving parts must be driven by the existing controller, not by independent decorative animation. Pad 2's redesigned OLM, separated methane/LOX QD mechanisms, hardened bunker and bidirectional flame-deflector arrangement must not be represented as Pad 1.

### Site and environment
Use modular sprite layers for coastal terrain, roads, fences, production buildings, tank farms, cryogenic pipe racks, pumps, substations, water-deluge systems, flame trench/deflector, ocean, sky, clouds, weather, lighting, smoke and plume interaction. Use distinct Starbase and future site snapshots; do not reskin Starbase as Kennedy.

## 6. Flight and camera response

- Pitch changes select or blend directional views while the vehicle's 2D flight state remains authoritative.
- Axial roll changes the visible circumferential surface and flap/fin orientation. Current roll state remains a visual/control channel, not a third physics axis.
- Gimbal, flap and grid-fin animations follow live control/actuator state.
- Camera tracking, pan, zoom and camera roll are presentation-only and must never feed back into simulation.
- Camera modes should include adaptive follow, manual, fixed pad/tower cameras, vehicle-mounted views, engineering close-up and event-led cinematic cuts.
- Maintain stable screen direction and a clear horizon/reference cue. Avoid abrupt view swaps during critical manual flight.
- Atmospheric effects respond to altitude, speed, dynamic pressure, throttle and environment. Space views use hard directional sunlight and no atmospheric sky glow.

## 7. Mobile performance budgets and fallbacks

Target the Galaxy A15 class device first. Initial budgets are hypotheses to measure, not claimed benchmark results:
- one primary high-detail camera view;
- no full-screen real-time normal-map post-process;
- reuse atlases and materials; no texture creation in per-frame draw code;
- pool transient exhaust, smoke, spark, debris and splash sprites;
- use 16-frame roll and higher-resolution layers only for close views;
- reduce to 4/8-frame views and 512/256 texture tiers at distance;
- cap simultaneously animated small hardware layers;
- avoid multiple live camera render targets;
- disable optional bloom, blur, heavy particles and expensive shader branches on low preset;
- use ASTC/ETC2 import compression based on device support, mipmaps where scale reduction occurs, and avoid unnecessary alpha.

Record frame time, draw calls, texture memory, shader variant count and thermal behaviour on the actual phone. Do not claim stable 60 FPS until a sustained device test demonstrates it. Provide low/medium/high visual presets and a safe fallback if normal-map rendering is too expensive.

## 8. Reference image and copyright handling

The repository currently contains reference registers and source URLs, not a checked-in photographic image library. The image register includes CC BY-SA material, NASA public-domain material and reference-only images whose rights are unverified. The image files are not present in the Git tree as of this specification.

Use photographs and video stills to observe and calibrate shape, proportions, panel boundaries, damage and lighting. Before copying or deriving any source image into a shipped asset, verify the individual image's creator, licence, attribution, ShareAlike/derivative terms and permitted commercial use. Keep a provenance ledger and checksums. SpaceX-owned and photographer-owned reference-only images may inform observation but must not be redistributed or painted over without permission. Never scrape a whole website/media library into the project.

The current research archive is the source of truth for available references:
- `docs/assets/FULL_ASSET_PHOTOGRAPHIC_REFERENCE_REGISTER.md`
- `docs/assets/STARSHIP_VEHICLE_PHOTO_REFERENCE_REGISTER.md`
- `docs/research/STARSHIP_TPS_PHOTOGRAPHIC_REFERENCE_ATLAS.md`
- `docs/research/STARSHIP_TPS_IMAGE_REFERENCE_MANIFEST.md`
- `data/thermal_protection/tps_texture_reference_manifest.json`
- `data/assets/full_asset_design_programme_manifest.json`
- `data/assets/starship_vehicle_asset_manifest.json`
- `data/assets/vehicle_variant_profiles.json`
- `data/assets/procedural_asset_selection_catalogue.json`

## 9. QA and acceptance gates

1. **Data gate:** all vehicle/facility assets have generation, evidence class, source references, dimensions/confidence and licence state.
2. **Silhouette gate:** compare each directional sprite against multiple dated reference views at matched scale; nose, hull, flaps, grid fins, engine bay and tower proportions must pass review.
3. **Material gate:** inspect albedo/normal/roughness/metallic channels under neutral studio, hard sun, overcast, night and wet conditions.
4. **Articulation gate:** test roll, pitch, flap, gimbal, grid-fin, QD-arm, chopstick and carriage movement for correct pivots and no clipping.
5. **Variant gate:** automated tests assert that generation-specific parts do not leak into incompatible variants.
6. **Runtime gate:** automated asset import tests plus headless scene startup and flight-state regression.
7. **Visual gate:** capture pad, liftoff, ascent, staging, orbit, entry, belly-flop, flip, landing and booster catch at near, medium and far zoom.
8. **Device gate:** sustained Galaxy A15 test records frame pacing, memory, thermal throttling, touch latency and battery impact.
9. **Release gate:** no unlicensed reference images, unresolved high-severity visual mismatches or unverified performance claims.

## 10. Implementation order

A. Inventory all research documents, structured manifests and image URLs; tag evidence and rights.  
B. Define common sprite pivots, directional views, roll frames, atlas layout and material channel contract.  
C. Replace the current single side-view vehicle sheets with generation-specific directional layered assemblies.  
D. Add normal/roughness/metallic material maps and view-dependent lighting.  
E. Build Starship, Super Heavy and Raptor hero assets, then Mechazilla/OLM/site sprite kits.  
F. Connect all moving sprite layers to simulation/controller state.  
G. Add LOD, pooling, compression and quality presets.  
H. Add automated variant/material/articulation QA and visual screenshot checklist.  
I. Run CI, produce an Android APK and test on the actual Galaxy A15 before declaring visual or performance acceptance.

## 11. Known limitations at start

The existing renderer is an early atlas-based 2D blockout. It currently uses a single 16-frame roll sheet and generic world/parts atlases. The current repository contains no raster photographic references and no production normal/roughness/metallic texture maps. The existing art is not yet visually accurate enough to satisfy this specification. No visual QA capture, Android build or physical-device performance test is claimed by this document.


## 12. Implementation progress — 7 December 2026

Implemented on the development branch:
- A 16-frame, two-row vehicle roll sheet remains the current blockout base.
- A roll-aware surface overlay adds a shifting windward TPS tile field and separate booster weld/panel detail.
- First-pass normal and specular SVG atlases exist for the vehicle, tile overlay and modular parts.
- Three Godot CanvasTexture resources bind diffuse, normal and specular channels.
- `app/vehicle_sprite_layer.gd` renders the vehicle assembly as a separate lit 2D CanvasItem layer, with a DirectionalLight2D restricted to that layer's light mask. The main HUD/world renderer remains outside this lighting layer.
- `qa/test_sprite_assets.gd` checks the new CanvasTexture resources, their map channels and matching vehicle atlas dimensions. `qa/test_sprite_visual_manifest.gd` checks the variant/material manifest.

These are technical foundations and first-pass procedural maps, not finished photographic-quality artwork. The directional azimuth view sets, calibrated generation-specific silhouettes, detailed Mechazilla/site sprite kits and actual device lighting/performance validation remain outstanding. The current normal/specular maps are stylised starting maps and must be replaced/refined against licensed references and inspected in-engine before they are called production-ready.


## 10. Dual-tower Starbase requirement

The initial Starbase world must show two distinct launch/catch installations, not a duplicated single tower sprite:
- Pad 1 / Tower 1 uses its own historic structure and launch-mount artwork.
- Pad 2 / Tower 2 uses its own updated structure and redesigned mount artwork.
- Each has a visible paired chopstick arm set, separate pivots and contact pads.
- Either tower can be selected to catch either Starship Ship or Super Heavy Booster. Their availability is independent.

The first-pass atlas is `assets/sprites/starbase_dual_tower_atlas.svg`. The visual layer currently draws both tower silhouettes, paired inward-facing arms and separate Pad 1/Pad 2 mounts. The arms are currently held in a deterministic open/capture-ready pose; true carriage/arm controller animation remains a follow-up.

The simulation contract is `simulation/catch_tower_registry.gd`. It validates vehicle compatibility, tower availability, horizontal alignment, catch height, relative speed and attitude. `FlightSimulator` exposes separate Ship and Booster tower selection and catch-attempt methods; the booster recovery path uses the selected tower and records a tower-specific catch event when the simplified envelope passes.

Reference baseline: SpaceX's official update describes the redesigned Pad 2 launch mount and shorter, faster chopsticks, while the November 2026 Flight 15 coverage documents the first Ship tower catch. These are distinct observations and should not be blended into a generic one-size-fits-all tower. Sources: https://new.spacex.com/updates and https://spaceflightnow.com/2026/11/13/live-coverage-starship-flight-15-attempts-to-recover-full-vehicle-in-double-launch-pad-catch/.

**Not yet complete:** reference-calibrated dimensions, full carriage and arm kinematics, physical contact proxies, structural/load limits, Ship return guidance to either tower, and device visual/performance acceptance.
