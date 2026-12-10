# Asset Group 03 — Raptor Propulsion Systems

Status: DESIGN SPECIFICATION / PROCEDURAL BLOCKOUT IMPLEMENTED. Four Raptor 2/3 sea-level/vacuum configurations now have a first-pass revolved nozzle mesh; production geometry, calibrated dimensions and final materials are not complete.
Primary evidence: SpaceX Starship V3 update https://new.spacex.com/updates ; official vehicle overview https://new.spacex.com/vehicles/starship ; NASA technical programme material https://www.nasa.gov/directorates/esdmd/artemis-campaign-development-division/human-landing-system-program/ ; NASA Starship/Raptor imagery in programme documents https://www.nasa.gov/wp-content/uploads/2016/05/05-final-cldp-nac.pdf ; Raptor 3 photo and production context: https://www.space.com/space-exploration/space-exploration/spacexs-new-raptor-3-rocket-engine-is-a-beast-of-a-machine
Close-up photo indexes: https://starshipdesk.com/media/ and https://commons.wikimedia.org/wiki/Category:SpaceX_Starship_at_SpaceX_Starbase_Build_Site . Check original photographer and licence before use.

## Asset families
Create distinct Raptor 1, Raptor 2 and Raptor 3 configuration families, plus sea-level and vacuum variants where supported. Do not use Raptor 3 external geometry for earlier engine generations. Build combustion chamber, throat/nozzle, injector/head-end envelope, turbomachinery housings, preburner/exhaust plumbing, valves, actuators, gimbal frame, mounts, sensors, thermal blankets/shields and service connections as modular subassemblies. Internal cutaway geometry is a separate inspection-only variant and must be clearly identified where details are inferred.
Sea-level and vacuum nozzle profiles must be distinct. Vacuum extension uses a separate thin-wall mesh and thermal state. Engine cluster layouts are data-driven for ship and booster, with correct engine type, count, radial placement and gimbal envelope per generation.

## Geometry / materials
Nozzle contour must be a smooth, physically plausible bell/extension profile, not a straight cone. Include cooling-channel appearance only where externally evidenced; do not invent exposed channel routing. Raptor 3's reduced external plumbing/integrated design must be visibly distinct from Raptor 2. Metallic surfaces need heat tint, soot, oxidation and service wear as layered masks, not random grunge. Gimbal joints require mechanical pivots and hard stops. Engine bay occlusion, plume origin and thrust-vector axis are explicit attachment data.

## State and animation
States: cold, chilldown, spin-up, ignition transient, steady burn, throttle change, shutdown, purge, hot-soak, inspection and fault. Art states are driven by propulsion telemetry: chamber pressure, throttle, mixture ratio, turbopump speed proxy, chamber/nozzle temperature, gimbal angle, vibration, ignition state and health. Plume is a separate scalable VFX system; never bake the flame into the engine mesh. Engine failure visuals must correspond to a fault state and not be random.

## LOD ceilings per engine
| LOD | Triangles | Detail |
|---|---:|---|
| LOD0 | 90k–160k | Full external assembly, joints, fasteners, hoses and nozzle internals visible at inspection distance |
| LOD1 | 30k–55k | Simplified pipework and housings |
| LOD2 | 8k–18k | Main housings/nozzle, baked surface detail |
| LOD3 | 2k–5k | Chamber/nozzle silhouette |
| LOD4 | 400–1,000 | Simple nozzle/housing proxy |
Cluster budgets must be capped by camera distance and engine count; avoid keeping every engine LOD0. Use shared generation materials, instancing for repeated components where practical and separate collision proxies for gimbal motion.

## Acceptance
Compare engine silhouette, nozzle exit ratio, gimbal pivot, mount position and plumbing envelope against licensed close-up photographs. Publicly undisclosed internal dimensions remain inferred. Profile clustered engines on Galaxy A15 before enabling high-detail exhaust, heat distortion or per-engine shadow casting.


## Current procedural implementation

The asset gallery now exposes four explicit study configurations:
- Raptor 2 sea-level
- Raptor 2 vacuum
- Raptor 3 sea-level
- Raptor 3 vacuum

The first-pass generator uses a revolved chamber/throat/bell profile with UV coordinates and generation-specific external equipment proxies. Raptor 2 retains the legacy external turbopump/valve placeholders; Raptor 3 uses a simplified integrated service-housing proxy rather than reusing the same external boxes. The nozzle profiles are illustrative and must not be treated as measured Raptor contours.

Implementation and evidence limits: `godot/tools/procedural_assets/procedural_hardware_asset.gd` and `docs/assets/RAPTOR_GENERATION_GEOMETRY_AND_CALIBRATION.md`.
