# Starship V3 exterior model reference

**Reference snapshot:** Starship V3 / Block 3 public configuration, using SpaceX's 12 May 2026 V3 update.  
**Purpose:** visual and aerodynamic-layout reference for the standalone solo-ship flight-test prototype. This is not a manufacturing drawing or a replica of a specific ship serial number.

## High-confidence public design features

- Starship is the upper-stage spacecraft, separate from the Super Heavy booster.
- Public envelope target used by this prototype: approximately **52.1 m tall and 9.0 m in diameter**. The height is measured from the aft skirt to the nose tip; the model barrel and ogive are composed to that overall length.
- The spacecraft has **four aerodynamic flaps**: two forward flaps near the nose/payload bay and two aft flaps near the engine bay. The SpaceX Starbase overview describes independent movement of both pairs for controlled belly-first atmospheric descent.
- Starship V3 uses a six-engine ship arrangement: three sea-level Raptor engines and three Raptor Vacuum engines.
- The V3 update identifies Raptor 3 and a revised aft-end propulsion/thermal-protection layout. It also states that each aft flap's actuation system changed from two actuators to one actuator with three motors.

## Geometry represented in the prototype

| Assembly | Current model treatment | Confidence |
|---|---|---|
| Main barrel | 9 m diameter cylindrical stainless-steel hull | Public envelope; simplified surface |
| Nose | Smooth multi-station ogive profile, rather than a straight cone | Shape approximated from public imagery |
| Forward flaps | Two thin, swept panels on the upper payload-bay region, on the leeward side, approximately 140° apart | Count/location grounded; outline and exact clocking approximated |
| Aft flaps | Two larger swept panels low on the ship, opposite each other | Count/location grounded; outline approximated |
| TPS | Curved dark ceramic-tile sector over the windward side of the barrel and nose | Coverage is photo-derived approximation; tile texture is procedural |
| Engines | Three smaller sea-level bells in the central cluster and three larger vacuum bells around them | Six-engine class layout grounded; exact mount coordinates and dimensions are illustrative |
| Aft end | Darkened thrust-structure/skirt region with exposed engine bells | Simplified; not a detailed Raptor 3 installation |
| Landing contact | Existing four-foot contact system is retained only as prototype test hardware | Not represented as operational V3 landing hardware |

The forward and aft flap pivots are now physically located at opposite ends of the vehicle. Their panels have different outlines and sizes. The forward pair is thinner and shorter; the aft pair is larger and swept. The flight-test flap command mapping addresses all four pivots separately.

## Explicit approximations and limitations

SpaceX does not publish a complete dimensioned external drawing or exact flap outlines, hinge coordinates, engine mount coordinates, tile pitch, internal tank station dimensions, or flight-control coefficients. Those values must not be presented as exact. The prototype uses visual approximations for those features.

The six-engine positions, bell dimensions, hull seam spacing, nose profile, tile coverage boundaries, flap chord/span, hinge fairings, and material response are approximate. The procedural tile pattern is a visual texture, not a literal reproduction of the tile layout. The aerodynamic force model is still a simplified gameplay model and is not calibrated against Starship flight data.

The prototype's dry mass, propellant mass, thrust per engine, specific impulse, aerodynamic coefficients and controller gains remain gameplay placeholders. The 6 km test flight is not flight-qualified guidance. The four test contact feet are not part of the public V3 exterior configuration.

## Primary references

1. SpaceX, [Introducing Starship V3](https://www.spacex.com/updates/starship-mars-2025) — V3 architecture, Raptor 3, revised aft systems and single-actuator/three-motor aft-flap actuation.
2. SpaceX, [Starship overview](https://www.spacex.com/vehicles/starship) — six-engine ship architecture: three Raptor sea-level engines and three Raptor Vacuum engines.
3. SpaceX, [Starbase overview PDF](https://www.spacex.com/vehicles/starship/assets/media/Starbase%20Overview.pdf) — explains the two forward and two aft flaps and their role in belly-first controlled descent.
4. SpaceX, [2026 public prospectus, Starship overview](https://content.spacex.com/cms-assets/FINAL_Documents%20and%20Updates/SpaceX%20-%20EU%20Prospectus%20%28Approved%20by%20Bafin%29%20-%20June%205%2C%202026.pdf) — public Starship system overview and reusable upper-stage concept.
5. Independent photo-measurement reference: [Starship V3 dimensions and design notes](https://github.com/spacecraft-models/starship/blob/main/dimensions.md) — used only as a secondary estimate for the 52.1 m / 9 m envelope and flap placement details; its inferred dimensions are not SpaceX-issued drawings.

## Next fidelity gates

1. Render a front, side, rear and three-quarter inspection view and compare the silhouette against dated V3 reference images.
2. Correct any flap hinge clocking, span, chord or sweep errors identified by those views.
3. Replace the simplified flap-force approximation with per-surface aerodynamic forces and moments using local airflow and dynamic pressure.
4. Add V3-specific Raptor 3 nozzle geometry and the revised aft thermal-protection details from public photographs.
5. Keep visual fidelity claims separate from simulation fidelity; validate flight dynamics independently from the mesh.
