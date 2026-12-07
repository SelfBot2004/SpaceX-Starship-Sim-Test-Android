# Asset Group 04 — Mechazilla, Launch Towers and Catch Systems

Status: DESIGN SPECIFICATION / PHOTO RESEARCH FIRST PASS.
Reference collection: https://commons.wikimedia.org/wiki/Category:SpaceX_Starbase_launch_and_catch_tower_1 ; high-resolution tower/booster photograph by Jenny Hautmann https://commons.wikimedia.org/wiki/File:Tower_%2B_Booster.jpg ; early tower/chopsticks construction video by NASASpaceflight (footage reuse restricted) https://www.youtube.com/watch?v=uxFnY9DiaHw ; SpaceX official V3 system changes https://new.spacex.com/updates ; recent catch views https://www.space.com/space-exploration/launches-spacecraft/the-view-from-the-tower-watch-starship-come-in-for-chopsticks-catch-in-epic-slo-mo-video .

## Asset breakdown
Tower primary legs, cross-bracing, platforms, ladders, elevators, cable trays, lightning protection, service lifts, work lights, cameras, chopstick carriage/skates, paired arms, arm tips/contact pads, carriage rails, winches/drive systems, hydraulic/electric service modules, Ship QD arm, booster QD/umbilical arms, tower foundations, flame deflector and launch mount. Each tower generation/site receives its own configuration. Do not assume Pad A, Pad B, older tower and future tower share exact geometry.

## Mechanical model
The chopsticks are a constrained articulated mechanism: carriage translation along tower rails; arm rotation and opening/closing; local contact pad compliance; mechanical stops; load distribution; motor/brake state; emergency stop and maintenance lockout. Contact must be resolved through simplified collision proxies with a stable catch envelope; visual steel lattice is not a collision surface.
Support booster and ship catch modes separately. Catch acceptance depends on vehicle position, attitude, velocity, grid-fin/catch interface geometry, tower state, wind and allowable structural load. Failed catch should be caused by measurable envelope/constraint violations, not arbitrary probability.
QD arms need multi-axis articulation, approach limits, soft contact, connection/disconnection state, umbilical tension and purge/vent behaviour. No rigid arm snapping through the vehicle.

## Geometry and LOD
| LOD | Triangles | Detail |
|---|---:|---|
| LOD0 | 1.2m–2.0m | Full tower bracing, platforms, stairs, rails, machinery, bolts, cables and close-up arm mechanisms |
| LOD1 | 400k–700k | Reduced secondary steelwork, merged cable trays and simplified machinery |
| LOD2 | 100k–220k | Major structural members and moving arm silhouettes |
| LOD3 | 25k–55k | Tower silhouette, platforms, arms, major QD shapes |
| LOD4 | 5k–12k | Distant tower outline |
These are whole-tower visual ceilings; use occlusion culling, meshlets/instances and spatial streaming. Never render all tower steel at LOD0 on mobile. Mechanical collision stays low-poly and independent.

## Animation / simulation integration
All moving assets read from a single tower controller state model. Record carriage height, arm angle, pad compression, motor torque/current proxy, brake state, QD connection, tower wind load, contact forces, structural strain and interlocks. Define deterministic states: parked, inspection, carriage travel, arm deploy, vehicle approach, capture, hold, release, safing and fault. Add maintenance access and visible inspection damage only when the simulation says so.

## Acceptance
Build a scale-checked structural bay first; verify carriage travel and arm clearances with ship and booster envelopes. Check tower height and member layout from orthographic photo references. Run contact/constraint stress tests and mobile occlusion/performance tests before claiming catch fidelity.
