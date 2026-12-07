# Starship V3 visual, recovery and camera reference

**Reference date:** 5 December 2026  
**Target:** V3 / Block 3 Starship upper stage  
**Evidence rule:** distinguish published envelope values, reported hardware details, photo-derived estimates and simulator-only geometry.

## Public envelope and model coordinate system

SpaceX publishes a 52 m ship height and 9 m diameter. The simulator uses 52.1 m overall height and 9.0 m diameter, with a 38.4 m barrel and 13.7 m ogive. The aft-skirt bottom is local y = -22.5 m and the nose tip is y = +29.6 m. The main collision capsule is 52.1 m tall, 9 m in diameter and offset upward 3.55 m so its bounds match the procedural hull/nose envelope. Catch-pin spheres are separate collision shapes.

SpaceX reference: https://www.spacex.com/vehicles/starship  
V3 update: https://www.spacex.com/updates/starship-mars-2025

## Four-flap geometry

The vehicle has exactly four aerodynamic flaps:

- Forward pair: hinges at approximately 98° and 262° azimuth, biased toward the leeward side. Public-image analysis estimates a hinge run from 43.3 m to 48.6 m above the skirt, about 5.6 m along the surface; each panel reaches about 3.7 m outboard and has an approximately 2 m tip edge. The leading edge is strongly swept.
- Aft pair: hinges at approximately 90° and 270°. Public-image analysis places the root hinge from roughly 15 m to 8.6 m above the skirt and estimates about 4 m outboard reach per side, approximately 17 m tip-to-tip. The aft panels taper from roughly 0.7 m root thickness to 0.35 m at the outboard edge.
- The forward panels have a tiled windward face and brushed-stainless leeward face; the aft panels use tiled surfaces, a static aerodynamic strip and a leading-edge cap. The forward pair uses three hinge stations and a central actuator; the aft pair uses four hinge stations, with the third-from-top station represented by a bulkier central drive. Static wicks and hinge camera housings are visual proxies.

The flap outline and hinge measurements are photo-derived estimates, not SpaceX-issued engineering drawings. The model is deliberately built with a nose profile that follows the estimated forward hinge radii, so the forward flap root follows the ogive instead of floating above it.

Reference measurement set: https://github.com/spacecraft-models/starship/blob/main/dimensions.md  
Source-image methodology: https://github.com/spacecraft-models/starship/blob/main/source_analysis.md

## Catch pins and Mechazilla contact

The catch-pin plane is represented at approximately 39.5 m above the aft-skirt bottom (local y = 17 m), about 0.44 m beyond the 9 m hull. The fairing is represented at roughly 0.55 m wide and 0.15 m tall, with a separate steel pad and pin bar. Two smaller spherical collision proxies represent the physical pins. The two chopstick tips each have a physical box collider. The catch state requires both pin proxies to be within their corresponding closed pads, the ship to be upright, low horizontal/vertical speed, and the vehicle centre to be close to the fixed catch height.

This is a game-scale contact model, not a validated structural capture simulation. It does not yet calculate arm loads, pin stress, carriage compliance, actuator dynamics or real catch-control tolerances. The tower is a procedural 146 m lattice approximation; the carriage and arms are separate visible assemblies, with horizontal-only arm closure. At launch, an eight-point fixed mount supports the aft-skirt ring and leaves the vacuum bells clear of the ground; no generic landing legs are used.

Flight 15 catch-camera reference: SpaceX's close-up tower-camera videos were reported as four slow-motion views from cameras near the top of the tower: https://www.space.com/space-exploration/launches-spacecraft/the-view-from-the-tower-watch-starship-come-in-for-chopsticks-catch-in-epic-slo-mo-video

## Raptor and RCS details

The V3 ship architecture is represented with three sea-level Raptor engines and three larger Raptor Vacuum engines. Engine nozzle and mount coordinates remain visual approximations; the game thrust and Isp values remain gameplay tuning.

SpaceX's V3 update confirms an improved reaction-control system. It also describes the aft-flap actuator redesign. Public reporting/model analysis describes RCS outlets routed through the aft flap hinge region, but exact thruster count, outlet coordinates, thrust, propellant routing and hardware dimensions are not public. The prototype adds visible aft-hinge manifold/outlet proxies and small RCS plume indicators, plus a simplified low-dynamic-pressure attitude-control handover. It does not model individual thruster vectors, propellant consumption, pulse timing or exact RCS flight software; do not interpret the visuals as exact RCS CAD.

Official V3 update: https://www.spacex.com/updates/starship-mars-2025  
Raptor 3 public dimensions/overview: https://www.spacex.com/vehicles/starship

## Camera design

The camera selector exposes:

- **Orbital:** free 360° orbit around the vehicle, one-finger drag, two-finger pinch zoom.
- **Cinematic:** phase-aware launch tracking, ascent side-tracking, broadside bellyflop, landing-flip/tower and catch close-up shots.
- **Flap Cam:** close tracking view of the forward or aft flap assembly.
- **Engine Cam:** close view of the six-engine cluster and plume region.
- **Tower Cam:** fixed elevated view looking toward the approach and catch.

These are original camera rigs inspired by the kinds of public launch coverage used in SpaceX webcasts: pad-wide, long-lens ascent tracking, onboard/vehicle-mounted, engine close-up, tower approach and chopstick contact views. They are not copied shot-for-shot from any broadcast.

## Asset sourcing and licence policy

The procedural Godot model remains the current runtime asset. Candidate external sources were reviewed, but none was imported blindly:

- The spacecraft-models/starship repository has a useful V3 OpenSCAD model and unusually detailed dimension/source notes. Its GitHub metadata reports an unspecified/NOASSERTION licence, and the models are intended for 3D printing rather than mobile real-time rendering. Use its dimension research as a cross-check; do not redistribute its model geometry until its author clarifies permission.
- A V3 Block 3 GLB in the `haskaomni/blueprint` repository is listed as CC BY 4.0 and preserves separate ship/booster subtrees and moving-part nodes. Its analysis reports 876k vertices across 211 meshes and an 8 MB optimized file; that is a promising source for a later extraction/retopology pass, but still too heavy to ship unchanged on the Galaxy A15. Required credit includes Clarence365's Sketchfab model and the original source creator. https://github.com/haskaomni/blueprint
- A Sketchfab V3 Super Heavy model is listed as CC BY but has about 3.8 million triangles and is explicitly not game-optimised. It is unsuitable for direct Galaxy A15 runtime use without author permission, attribution compliance, retopology and LOD work.
- Older CC0 Starship Blender models are available, but their geometry predates V3 and should not be used as the V3 source of truth.
- The `AI-Mercenary/Raptor-3_SpaceX` project identifies its Raptor 3 engine geometry as CC BY 4.0 (the viewer code is MIT). It is a candidate for extracting/optimising an engine mesh with the model's original attribution retained: https://github.com/AI-Mercenary/Raptor-3_SpaceX
- Vinish.Dev has an 8-effect, 64-frame rocket-thruster sprite sheet under CC BY 4.0, including rocket thrust/shock diamonds and manoeuvring puffs. This is a candidate for a lightweight plume/attitude-jet effect if its credit is added: https://vinish.dev/free-vfx/thrusters-and-jets
- Generic CC0 rocket assets are not Starship and should not replace the vehicle model.

Preferred pipeline for any future commissioned or sourced model: obtain a written licence covering modification and redistribution; use a V3-specific source mesh; bake PBR textures; create a mobile LOD set; preserve separate flap, engine, nozzle and plume nodes; keep collision geometry simple and independent of render geometry. Target a lightweight main hull and separate low-poly moving parts rather than shipping multi-million-triangle meshes.

Candidate references:
- https://github.com/spacecraft-models/starship
- https://sketchfab.com/3d-models/spacex-starship-superheavy-v3-12c91924d743465aac22f29ad8ba2e45
- https://blendswap.com/blend/27853

## Debug log behaviour

The Godot test now appends sessions to user://flight_debug.log instead of truncating the previous run. It records app/session boundaries, app background/foreground notifications, one-second flight telemetry samples, mode changes, throttle/attitude/engine controls, atmosphere changes, camera presets and camera gestures, pause/resume, reset, menu navigation and debug export. The Pause menu's **Open Debug Log Folder** action exports a timestamped UTF-8 text copy to Documents/Starship Flight Simulator/ and asks Android to open that location.

The Godot app-private log remains the source of truth if public export fails. Android MediaStore and folder-opening behaviour still requires a real-device check; CI cannot verify Samsung My Files behaviour or Android lifecycle delivery when the process is forcibly killed.

## Launch-site scene layout

The standalone flight planner now switches between a Starbase/Boca Chica test area and a Kennedy/Cape Canaveral test area. Kennedy includes a low-poly VAB landmark and a static Artemis/SLS stack, with a separate Starship tower and pad. The active site is persisted per World. Site origins are game-space offsets for scene separation, not surveyed Earth coordinates; VAB/SLS positions are background-scene approximations.
