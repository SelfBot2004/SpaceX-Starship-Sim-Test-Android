# Detailed Asset Design Master Plan — Full Simulation Library

Status: DESIGN EXPANSION / PROCEDURAL BLOCKOUT IMPLEMENTATION. Twenty preview scenes and twenty-seven gallery configurations are tracked separately from production meshes; this document defines the full asset scope and evidence gates.
Target engine: Godot 4.4.1; Android ARM64 first.
Coordinate convention: metres; vehicle longitudinal axis +Y; local +Z is nominal windward reference unless a scene config overrides it.

## Evidence policy

Every component receives one evidence class:
- **PUBLISHED** — explicitly stated in official SpaceX/NASA documentation.
- **OBSERVED** — visible in dated photographs/video, without assuming hidden dimensions.
- **MEASURED_ESTIMATE** — scale reconstructed from a known dimension and perspective-corrected imagery.
- **INFERRED** — plausible geometry required to complete a visible assembly, but not publicly specified.
- **FICTIONAL_GAMEPLAY** — invented internal or gameplay-only detail; never presented as real hardware.

Primary current references:
- SpaceX Starship overview: https://new.spacex.com/vehicles/starship
- SpaceX V3 / Pad 2 / Raptor 3 update: https://new.spacex.com/updates
- NASA V3 aerodynamic test programme: https://www.nasa.gov/directorates/esdmd/artemis-campaign-development-division/human-landing-system-program/human-landing-system-program/
- NASA HLS programme and architecture: https://www.nasa.gov/reference/human-landing-systems/
- NASA HLS configuration study: https://ntrs.nasa.gov/api/citations/20230007836/downloads/IAPG%20Artemis%20presentation.pdf
- Wikimedia Starbase vehicle and site photo indexes: https://commons.wikimedia.org/wiki/Category:SpaceX_Starship_at_SpaceX_Starbase ; https://commons.wikimedia.org/wiki/Category:SpaceX_Super_Heavy_at_SpaceX_Starbase ; https://commons.wikimedia.org/wiki/Category:SpaceX_Starbase_launch_and_catch_tower_1

A URL is a research pointer, not a licence. Store creator, capture date, source URL, licence, attribution text, derivative permission and local archive checksum for every reference. Use photographs for calibration only until the reuse licence is verified. No SpaceX logo as game branding.

## 1. Starship upper-stage family

### Variant separation
- Early prototypes: Starhopper; Mk1/Mk2; Mk3/Mk4 only when supported by dated evidence; SN-series prototypes; Ship 20–29, 30–39, 40–47 and subsequent flight-article families. Model incomplete test articles as incomplete, not polished flight vehicles.
- V1: early orbital-flight generation; preserve its aft skirt, flap geometry, thermal protection and propulsion details per serial.
- V2: taller/revised vehicle family with its own forward/aft geometry, plumbing, tile pattern and hot-stage interface compatibility.
- V3: current clean-sheet upper-stage propulsion/aft-end changes, increased tank volume, revised RCS, single actuator with three motors per aft flap, four docking drogues and propellant-transfer interfaces. PEZ mechanism revised.
- V4+: concept-only until supported by primary evidence. Keep disabled by default and mark speculative geometry.

### Component tree
1. Nose tip, nose ogive, nose cap joint and forward dome.
2. Forward tank barrel, tank dome, common dome and aft tank barrel. Internal cutaway is a separate inspectable model, not a solid render shell.
3. Payload bay, payload support rails, PEZ dispenser, doors, hinge and release actuators.
4. Forward flap pair: panel skin, ribs, spar, hinge, actuator(s), hard stops, thermal blanket and attachment reinforcement.
5. Aft flap pair: generation-specific hinge and actuator geometry; V3 single actuator / three motor arrangement.
6. TPS field: tile substrate, individual tiles, gaps, edge tiles, transition strips, missing/damaged tile states, char/oxidation and repair patches.
7. Stainless shell: circumferential/longitudinal welds, access ports, raceways, sensor windows, vents and local reinforcement.
8. Aft closeout/engine bay: generation-specific shrouds or their removal, engine mounts, plumbing corridors, cable routing and thermal zones.
9. RCS thruster pods and pressurant/propellant plumbing; V3 arrangement differs from previous generations.
10. Docking drogues (four on V3), propellant-transfer couplings, dust covers, isolation valves and connection-state animation.
11. Catch interface / lifting features only on variants where evidenced and designed for recovery.
12. Camera, antenna, navigation and inspection sensor modules.

### Variant data
Each ship configuration stores serial, generation, construction/flight date, overall height, diameter, ogive profile ID, tank segmentation, flap planform IDs, hinge/actuator type, TPS atlas, engine family and layout, RCS layout, payload system, docking/transfer equipment, catch hardware, mass/CG/inertia estimates, evidence references and uncertainty.

### Geometry and surface rules
Build the hull as a smooth lofted surface with explicit ring transitions; avoid low-segment cylinders and a conical nose. Flaps are thin structural shells with ribs and edge thickness. TPS tiles are modular instanced geometry close up and a normal/roughness atlas at distance. Welds are geometry only in close-up; bake at medium/far LOD. Stainless material requires anisotropic brushed grain, subtle panel variation and directional reflections, not a uniform grey shader.

## 2. Super Heavy booster family

### Variant families
Early BN prototypes, flight-test boosters, V1/V2 and V3 are separate configurations. Do not apply V3 grid fins, catch interface, tank dome exposure, actuator arrangement or integrated hot-stage to earlier boosters.

### Component tree
1. Nose/forward tank dome and top interface.
2. LOX tank barrel, common dome and methane tank barrel.
3. Tank barrel welds, longitudinal seams, stringers, pressurisation lines and sensor ports.
4. Interstage: legacy vented single-use protective section versus V3 integrated hot-stage interface.
5. V3 integrated hot-stage: forward dome exposure, thermal shielding and structural interface; hidden internal details stay inferred.
6. Thrust structure, engine bay ring, engine mount frames and aft skirt.
7. 33-engine installation: 13 maneuverable centre engines and 20 outer engines for the public baseline; generation-specific engine variants and cluster geometry must be data-driven.
8. Grid fins: four-fin earlier arrangements versus V3 three-fin arrangement, with V3 larger planform, revised clocking, lower location and new catch point. True open lattice at close LOD.
9. Internal grid-fin shaft/actuator/fixed structure, visible only in inspection cutaway; do not expose internal hardware through the normal outer shell.
10. Catch/lift points with load path into the booster primary structure.
11. QD and umbilical interfaces, vent valves, purge ports, sensors and cameras.
12. Damage/repair states: heat tint, soot, denting, tile/coat loss, weld repair and catch-contact scuffing.

Public SpaceX vehicle overview currently gives Super Heavy 72 m high and 9 m diameter; use this rounded envelope for the current public reference, not the earlier 71.5 m provisional blockout.

## 3. Raptor propulsion family

Raptor 1/2/3 sea-level and vacuum variants are distinct assets. Raptor 3 has a simplified/integrated external presentation, revised ignition system and integrated sensors/controllers under thermal protection; do not copy Raptor 2's external pipe/shroud clutter.

Component tree: injector/head-end envelope; combustion chamber; throat; nozzle bell or vacuum extension; turbomachinery housings; preburner/exhaust routing where externally visible; propellant inlet/outlet stubs; valves; sensor/controller covers; gimbal frame; trunnions; engine mount; thermal shielding; service connectors. Internal turbomachinery is inspection-only and mostly inferred.

The official V3 update reports Raptor 3 thrust values of 250 tf sea-level and 275 tf vacuum. Store performance in propulsion data, not model scale. Visual nozzle contours must be lofted bell profiles, never straight cones. Engine plume is a separate telemetry-driven effect.

## 4. Hot staging and separation hardware

Legacy vented interstage and V3 integrated hot-stage are separate modules. Include vent slots, structural rings, separation interface, thermal protection, cable/umbilical routing, staging sensors and clearance envelopes. Hot-staging sequence must be a deterministic simulation event: booster thrust state, ship ignition state, interface loads, separation impulse, plume interaction and debris/thermal response. Do not create a generic detachable ring on V3.

## 5. Mechazilla and tower generations

Build tower generation/site snapshots independently: Tower 1, Tower 2 / Pad 2 and future tower studies. Tower 2's V3 changes include shorter chopsticks, electromechanical primary actuators, revised QD arm packaging/rotation and updated tower systems. Preserve historical tower and Pad 1 layouts.

Component tree: foundations, four main legs, bracing, platforms, ladders, lifts, cable trays, service pipes, lightning protection, lights, cameras, carriage rails, moving carriage, chopsticks, contact pads, drive/actuator modules, brakes, hard stops, QD arms, booster umbilicals, safety systems and maintenance lockouts.

Articulated degrees of freedom: carriage translation; each chopstick rotation; contact pad compliance; QD arm multi-axis rotation; cable/umbilical payout. Physics collision is a simplified independent proxy. Catch logic validates position, velocity, attitude, vehicle catch point, arm/carriage state, wind and contact loads. Do not animate visual meshes independently of the tower controller.

## 6. Orbital launch mount and pad

Pad 1 and Pad 2 are distinct. Pad 2 is a redesigned mount with updated hold-down/load-sharing architecture, revised booster QD positions split into methane/oxygen mechanisms, hardened valve bunker, updated propellant farm and a bidirectional flame-diverter/top-deck system intended to reduce surface ablation/refurbishment.

Component tree: reinforced deck, mount ring, hold-downs, booster support points, separate methane/LOX QD arms, isolation valves, hardened bunker, filters, deluge manifolds, water tanks/pumps, bidirectional flame diverter, flame trench/deflector, foundations, drainage and sensor instrumentation. Geometry of hidden bunker interiors remains inferred.

## 7. Ground systems and site assets

Create modular asset families for cryogenic storage tanks, subcoolers, pumps, compressors, high-pressure gas bottles, pipe racks, insulated LOX/methane lines, valves, filters, electrical substations, transformers, water deluge, fire/safety equipment, transporters, cranes, forklifts, work platforms, stands, test fixtures, access roads, gates, fences and lighting. Separate methane and oxygen line materials/colour coding and keep safety zones visible.

Site packs: Starbase Pad 1, Starbase Pad 2, production campus, Boca Chica coastal area, Kennedy/VAB and LC-39A. Each site has dated construction states, road graph, streaming zones, terrain heightfield and service routes. Do not reskin Starbase as Kennedy.

## 8. Orbital payloads and special configurations

Separate configuration packages for cargo ship, tanker, depot, PEZ payload deployer, generic satellite, Starlink V3-like game payload, docking/transfer demonstrators and HLS. NASA HLS architecture references distinguish tanker, storage depot and lunar lander configurations; they are not simply the same ship with cosmetic attachments.

HLS components: landing leg assemblies, footpads, crew/cargo elevator, surface access, docking interface, thermal management, solar power if evidenced, cargo restraint and surface operations kit. Keep fictional crew interior layouts clearly labelled as gameplay interpretation. Depot components: cryogenic storage insulation, docking ports, fluid couplings, propellant management, sensors and thermal protection. Tanker components: transfer couplings, temporary plumbing, cargo/propellant state and docking gear.

Every payload has mass, CG, inertia estimate, restraint sockets, clearance envelope, deployment sequence and separation impulse.

## 9. Marine, recovery and transport assets

Drone ship, tug, support vessel, barge, recovery platform, transporter, crawler, crane, mobile work platform, fuel/water truck, generator trailer and personnel vehicle. Model deck markings, bollards, cranes, rails, fenders, navigation lights, mooring lines and sea-state response. Vessel geometry must be sourced from a chosen real-world type or clearly fictionalised; no invented real ship identity.

## 10. Environment, materials and effects

Terrain: Gulf coast, wetlands, dunes, scrub, beaches, access roads, concrete aprons, drainage, vegetation and waterline. Environment system: wind direction/gusts, cloud cover, precipitation, humidity, fog, sea state, time-of-day and lighting. Use LOD vegetation, instanced rocks and streamed terrain chunks.

Materials: brushed stainless, oxidised stainless, thermal tile, ablative coating, ceramic, refractory concrete, structural steel, painted safety steel, glass, rubber, cable jacket, insulation blanket, water, wet concrete, salt/weathered surfaces and soot.

Effects: plume by engine type/throttle/ambient pressure; ignition transient; steam/water deluge; venting and cryogenic vapour; condensation; re-entry plasma; shock heating; tile damage; structural breakup; fire; smoke; splashdown; debris and impact dust. Effects are driven by simulation state and quality settings.

## 11. Interior, inspection and mission-control assets

Create game-only but clearly identified interior cutaways for vehicle inspection, maintenance bays, payload access, HLS crew access and mission-control rooms. Instrument panels need readable telemetry, switch state, warning annunciators, camera feeds and physical control affordances. Inspection tools: cameras, lights, ladders, stands, scanners, thermal imagers, measuring devices and repair props.

## 12. Shared technical requirements

### Mesh / LOD
Each asset uses five visual LOD tiers, but triangle budgets are ceilings to be measured, not guaranteed targets. LOD0 is inspection distance; LOD1 near vehicle; LOD2 pad/cinematic; LOD3 site-wide; LOD4 horizon silhouette. Use separate physics meshes and interaction proxies. Add hysteresis to LOD switching to prevent flicker. Stream tower/site geometry by zones; instance repeated bolts, tiles, pipes, lights and vegetation.

### Materials / textures
PBR maps: base colour, normal, roughness, metallic, AO where needed, emissive and optional height. Prefer trim sheets and atlases; tile field and hull weathering masks should be variant-specific. Mobile texture compression and mipmaps required. 4K source is for hero closeups only; 2K/1K atlases for normal use and reduced tiers for mobile.

### Collision / mechanics
Separate static collision, simplified vehicle hull collision, aerodynamic surfaces, engine gimbal proxies, flap/grid-fin pivots, catch contact proxies, landing footpads, payload clearance and QD soft-contact volumes. Collision is never derived from full render mesh. Joints need explicit axes, limits, damping, hard stops and failure thresholds.

### Naming / coordinate frame
Use stable component IDs: VEH-SHIP-*, VEH-BSTR-*, ENG-RAPTOR-*, GSE-TOWER-*, GSE-OLM-*, SITE-*, ORB-*, ENV-*, VFX-*.
Every moving part has a named pivot node and attachment socket. Every socket has local transform, allowed mate IDs and tolerance. Store origin/axis metadata and source evidence.

### Android performance gates
Initial target: stable 720p/60 where achievable on Galaxy A15 class hardware; never assume this without measurement. Profile GPU frame time, CPU frame time, memory, draw calls, shader compilation, texture residency, shadow cost, transparency overdraw and LOD transitions. Provide 30/45/60 FPS modes and scalable effects. No per-tile unique draw calls; use instancing/atlas. Use clustered engine effects with quality caps.

### Acceptance / release gates
A model cannot be marked production-ready until:
1. Reference views and dimension sources are attached to its design record.
2. Geometry matches reference within documented tolerance.
3. All five LODs exist and have measured triangle counts.
4. PBR materials and texture compression pass visual review.
5. Collision and articulation tests pass.
6. Variant switching does not retain wrong-generation geometry.
7. Godot 4.4.1 import and scene-open tests pass.
8. Automated asset smoke tests pass.
9. Target-device performance is measured.
10. Credits and asset licences are complete.

## 13. Implementation order

A. Correct the vehicle/booster baseline and add generation configuration resources.
B. Replace generic Raptor placeholder with sea-level/vacuum Raptor 1/2/3 families.
C. Implement hot-stage generation-specific interface and vehicle separation sockets.
D. Implement tower/arms/OLM with mechanical pivots and collision proxies.
E. Build Starbase Pad 1/Pad 2 streamed site blockouts and ground systems.
F. Add tanker/depot/HLS/payload assemblies.
G. Add marine/recovery, terrain/environment, interiors and effects.
H. Produce calibrated reference renders, LOD measurement, automated import tests and phone profiling.

No asset is marked as device-tested until the actual Android build is installed and measured.


## Current procedural implementation snapshot

The separate branch `assets/full-simulator-asset-design-programme` currently contains nineteen asset preview scenes and a twenty-six-option selectable gallery. The gallery includes Starship V1/V2/V3, a schematic Starship internal tank cutaway, Super Heavy V1/V2/V3, Raptor 2 and Raptor 3 sea-level/vacuum study configurations, Mechazilla, Pad 2 OLM, farm, transport/recovery/facility assets, orbital payload/HLS, environment and effects studies.

Implemented geometry improvements in this pass:
- Curved, gapped windward TPS tile field generated as a single mesh per visible LOD.
- Raptor 2/3 sea-level/vacuum profiles with a revolved nozzle mesh, generated UVs and outward-normal regression checks.
- Separate schematic internal Starship tank cutaway with neutral volume labels, common-bulkhead proxy, stringers, COPV placeholders and feed-line proxies.
- Touch/mouse orbit controls and on-screen zoom controls in the asset gallery.
- Headless Godot 4.4.1 validation workflow and expanded asset regression test script.

These are procedural studies, not production assets. Godot execution, import validation, photo calibration and Galaxy A15 profiling remain unverified until the automated workflow runs successfully and the build is tested on hardware.


## Current implementation delta — asset programme continuation

The procedural gallery now includes a separate Super Heavy internal cutaway study alongside the Starship cutaway. The booster view exposes generic tank-volume envelopes, an intertank bulkhead proxy, aft thrust structure, longitudinal load-path proxies, feed/vent routing studies, engine-interface placeholders and a generation-sensitive hot-stage interface. Unsupported booster COPV placement is deliberately omitted.

The Mechazilla blockout now separates the carriage from left/right chopstick rotation pivots, guide rails, roller blocks, contact-pad meshes and cable-run placeholders. Preview properties expose carriage height and chopstick angle for visual inspection. This is not yet a mechanical drive model or collision/contact simulation.

The Pad 2 OLM blockout now uses a segmented deluge header pipe ring with risers, nozzle-head proxies and saddles instead of a solid disc. Hold-down modules and LOX/methane QD study assemblies remain separately named. No pressurised fluid network or deluge performance model is implied.

The Raptor close-up study now has separately named turbopump housing, preburner, drive-shaft, injector-dome and chamber-jacket proxies. Their locations and geometry remain inferred placeholders, not verified engine internals.

The twenty-scene / twenty-seven-option counts refer to procedural preview and gallery entries only. Production-grade CAD, calibrated photographic meshes, PBR texture atlases, collision proxies, physical actuation, fluid simulation, Android performance and automated test execution remain separate acceptance gates.
