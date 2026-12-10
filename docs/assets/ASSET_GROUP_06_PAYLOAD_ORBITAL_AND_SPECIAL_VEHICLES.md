# Asset Group 06 — Payload, Orbital Hardware and Special Vehicles

Status: DESIGN SPECIFICATION / FIRST-PASS EVIDENCE REGISTER.
Primary references: SpaceX Starship overview https://new.spacex.com/vehicles/starship ; SpaceX V3 update https://new.spacex.com/updates ; NASA Human Landing System programme https://www.nasa.gov/humans-in-space/human-landing-system/ ; NASA HLS technical context https://www.nasa.gov/directorates/esdmd/artemis-campaign-development-division/human-landing-system-program/ .

## Asset families
Payload bay/PEZ deployment hardware; Starlink V3 payload mockups; generic satellite payloads; payload adapters and deployment canisters; docking target and drogue hardware; propellant-transfer couplings; tanker mission fittings; depot thermal-management equipment; long-duration cryogenic insulation; lunar HLS landing legs, footpads, elevator, surface interfaces, solar arrays and crew transfer hardware; cargo lander payloads; orbital service/inspection vehicles; generic cargo containers and science payloads.
Crewed Starship, tanker, depot and lunar HLS are mission configurations with architecture-specific external and internal modules. Do not fabricate a crew cabin or pressure-system layout as factual when public detail is absent. Clearly label game-only internal spaces and fictional fittings.

## Geometry and system interfaces
All payloads need mass, centre-of-mass, inertia approximation, attachment envelope, deployment clearance, restraint points and separation state. Payload doors and PEZ dispenser require hinge/pivot and release sequencing. Docking hardware uses alignment cones, capture latches, soft-capture then hard-capture states, relative motion limits and abort logic. Propellant transfer couplings include dust covers, alignment, seals, valves, chilldown and leak-check states; detailed internal design remains simplified unless sourced.
Depot includes thermal sunshields, radiators, propellant management, docking ports, sensors and attitude-control interfaces only where architecture evidence supports them. HLS uses landing legs and footpads sized from disclosed architecture; landing loads and lunar gravity are simulation inputs. The HLS is not an Earth-return Starship with legs attached.

## LOD ceilings per hero assembly
| LOD | Triangles | Detail |
|---|---:|---|
| LOD0 | 250k–500k | Mechanical hinges, latches, payload details, thermal hardware and inspection geometry |
| LOD1 | 80k–160k | Simplified fittings and deployed mechanisms |
| LOD2 | 20k–50k | Main shells, doors, legs and docking silhouette |
| LOD3 | 5k–12k | Main assembly silhouette |
| LOD4 | 1k–3k | Distant massing |
Use independent LOD for deployed mechanisms and payloads. Never keep all satellites or cargo objects at close-up quality simultaneously.

## Mission states
Payload: secured, door opening, dispenser ready, deployment, separation, safe drift. Docking: approach, station-keeping, alignment, soft capture, hard capture, transfer-ready, undock, abort. Transfer: leak check, chilldown, connect, transfer, isolate, disconnect, safing. HLS: transit, NRHO operations, descent, landing, surface operations, ascent and rendezvous. These states must be owned by mission systems; assets expose animation and sensor hooks only.
