# Asterion 2D / 2.5D Architecture

**Status:** Authoritative architecture decision — 8 December 2026  
**Applies to:** Asterion game runtime, simulation, UI, vehicle presentation and future content  
**Platform priority:** Android; initial performance target is the Samsung Galaxy A15 5G  
**Decision:** Asterion remains a 2D / 2.5D game. A fully 3D simulator is not the target architecture.

This document supersedes any earlier design wording that describes the finished game as fully 3D. Older 3D prototype descriptions are historical implementation records, not a change to the product direction. The canonical game plan and prototype status must be reconciled against this decision in subsequent documentation updates.

## 1. Product presentation

Asterion uses a 2D gameplay foundation with selective 2.5D depth and perspective. The rocket, launch site, ground equipment, atmosphere, planets, orbital maps and recovery scenes are presented through authored 2D artwork, layered sprites, vector graphics, parallax, lighting, shadows, perspective transforms and controlled camera movement.

The game must not require a fully 3D world or a full 3D rigid-body simulation to deliver its core experience.

Primary presentation modes:
- Side-on flight view for launch, ascent, staging, entry, landing and recovery.
- Angled 2.5D launch-site views with layered pads, towers, chopsticks, ground systems and landscape.
- Close-up vehicle and engine views using layered artwork, animated sprite parts and camera framing.
- 2D orbital and planetary maps with logical coordinates, selectable bodies, trajectories and mission markers.
- Cinematic camera modes that move through authored 2D/2.5D scene layers without changing simulation state.
- Engineering views for telemetry, stage diagrams, engine layouts, flight paths and post-flight analysis.

## 2. Authoritative simulation state

The simulation owns position, velocity, mass, propellant, attitude, angular rate, engine state, aerodynamic state, damage, mission phase and orbital state. Rendering reads this state and produces the appropriate sprite/layer presentation.

For local flight, the initial model uses a planar coordinate frame:
- +X: horizontal downrange.
- +Y: altitude.
- Attitude: rotation in the flight plane, measured from vertical.
- Gravity: negative Y.
- Wind: a 2D air-relative velocity vector.

The local model is independent of Godot Node2D/Node3D transforms. It must be possible to run flight tests without loading a visual scene. Simulation integration uses a fixed-step accumulator with bounded catch-up. Rendering interpolates between simulation snapshots; changing render frame rate must not change authoritative flight outcomes.

A 2D model is not automatically aerospace-accurate. Aerodynamic coefficients, propulsion data, staging impulses, thermal loads and control authority remain versioned, sourced or explicitly labelled gameplay estimates until validated.

## 3. 2.5D presentation boundary

2.5D depth is visual only. It may include foreground, vehicle, pad, tower, terrain, sky and atmospheric layers; parallax; sprite deformation; part animation; authored perspective; screen-space lighting; plume glow; steam; dust; and restrained post-processing.

Visual axial roll is strictly presentation-only. It must not rotate planar velocity, change drag/lift direction, alter thrust direction or modify trajectory. The 2D physical attitude used by the flight model is a separate state variable. Axial roll can be animated independently on the vehicle sprite.

If a future vehicle or mission genuinely requires out-of-plane motion, it must be represented through an explicitly defined additional logical degree of freedom and tested separately. It must not be smuggled into the simulation through camera or sprite transforms.

## 4. Vehicle and stage model

Vehicles are data-driven families, not hard-coded Starship assumptions. A vehicle definition supplies dimensions, dry mass, propellant capacity, engine layout, thrust curves, specific impulse, aerodynamic coefficients, control limits, stage graph, visual assets and supported mission profiles.

The builder is menu-driven. Players choose a vehicle family or supported modular components from structured menus and configuration panels. No literal drag-and-drop construction is required. Compatibility, attachment, mass, thrust-to-weight, propellant, payload and stage validation happen before launch.

Each stage has an independent simulation state, propulsion state, mission phase, autopilot and recovery plan. Stage separation creates independent entities from the current authoritative state; camera selection may follow either without changing either simulation.

## 5. Mission planning and trajectory

The Flight Planner is a pre-launch operations page, not a decorative preview. It must support launch site and configuration, destination and objective, vehicle/stage/engine/payload/recovery configuration, planned phases for every stage, a trajectory plot driven by the same plan data used by guidance, launch windows, recovery sites, facility/tower assignment, saved plans, and readiness checks.

Where supported, show time, delta-v, propellant, mass, thrust-to-weight, constraints and uncertainty. A trajectory must be labelled according to its actual source: schematic, commanded profile, numerically propagated prediction or measured flown path. Never present a schematic curve or placeholder estimate as a propagated trajectory.

The current one-stage vertical test planner is only a prototype capability. It is not the completed planner.

## 6. Orbital and planetary representation

Orbital mechanics use logical coordinates and suitable numerical propagation, not a requirement for a full 3D scene. Use 2D plots and map projections for planning and monitoring. Convert nearby bodies into presentation coordinates only when drawing the scene. Keep long-range state separate from local display coordinates to avoid precision loss.

Mission phases, orbital elements, body-relative position/velocity and event times belong to simulation data. Camera orientation and sprite perspective do not define orbital state.

## 7. Simulation / presentation interfaces

Required separation:
1. Vehicle configuration: immutable/versioned physical and visual definition.
2. Simulation state: mutable authoritative flight data.
3. Simulation model: fixed-step force, mass-flow, attitude and phase integration.
4. Guidance/autopilot: consumes live state and mission plan; emits bounded commands.
5. Mission model: stages, phases, destinations, events and recovery plan.
6. Presentation adapter: converts state snapshots to sprite, layer, animation and camera inputs.
7. UI: displays measured/derived values with provenance and confidence.

No gameplay physics script may depend on a camera transform, sprite scale, parallax offset or visual axial-roll value. No presentation script may directly mutate authoritative velocity, mass or trajectory.

## 8. Existing 3D prototype disposition

The existing Godot 4.4.1 3D rigid-body scene is an experimental reference implementation. It is not the target runtime architecture and must not be expanded by default into a full 3D game.

Pure calculation functions and regression tests may be extracted if correct and independent of 3D transforms. Vehicle configuration data and UI/theme concepts may be retained after validation. 3D rigid-body coupling, Node3D camera assumptions, mesh-based vehicle visuals and 3D collision dependencies are not foundations for the finished game.

Do not delete the existing prototype until the replacement planar path has equivalent or better tested coverage. Keep the prototype isolated and labelled accurately.

## 9. Initial implementation sequence

1. Establish planar authoritative state and deterministic fixed-step integration.
2. Add isolated tests for gravity, thrust, drag, lift, mass flow, attitude response, repeatability and visual-roll independence.
3. Add a 2D/2.5D presentation adapter and a minimal side-on flight scene that reads simulation snapshots only.
4. Port the existing HUD and navigation shell to the new scene without claiming unsupported mission functions.
5. Replace the vertical-only planner incrementally with shared mission-plan data and propagated trajectories.
6. Add stage separation and independent stage states, then guidance/autopilot handoff.
7. Add vehicle-family data and menu-based configuration.
8. Add launch-site, tower, recovery and orbital/planetary presentation layers.

## 10. Acceptance gates

- Headless flight-model tests run without loading a 3D scene.
- Repeating identical initial state, fixed-step duration and commands produces matching state.
- Changing visual axial roll leaves physical trajectory unchanged.
- Camera movement, zoom and parallax leave simulation state unchanged.
- The same mission-plan object drives displayed trajectory and guidance targets.
- Every displayed physical value has an authoritative source or is explicitly marked estimated/schematic.
- Galaxy A15 CPU, GPU, memory, frame time, thermal behaviour and touch usability are profiled before any device-performance claim.
- Existing Worlds remain isolated and persist simulation state rather than rendered transforms.

## 11. Current first-slice implementation

The first planar implementation now includes:

- `PlanarFlightState` and `PlanarFlightModel`, independent of scene transforms.
- A side-on `Node2D` flight demo with throttle, pitch, ignition/cutoff, reset, telemetry, trajectory trace and presentation-only two-axis camera tracking.
- A basic deterministic vertical autopilot for ascent, altitude hold and powered descent, with manual throttle/pitch override. It is validated only for the generic vertical test profile.
- Four independently commanded, rate-smoothed Starship flap visuals and a bounded deterministic Raptor plume-flicker presentation. These are visual-only at this milestone; no Starship return guidance or flap aerodynamics are claimed.
- A native 2D main scene and Hangar entry point that open the planar demo; the legacy 3D prototype is isolated and not loaded by the default application.
- A shared mission-plan structure containing stage records, ordered mission phases and trajectory waypoints.
- A trajectory view that reads numerically propagated waypoints from the same mission-plan data used by the planner and the vertical autopilot. Propagation uses the shared planar flight model and guidance controller, and records predicted peak altitude, duration, touchdown speed and remaining propellant.
- Headless tests for planar forces, propellant cutoff, repeatability, visual-roll isolation, camera/presentation isolation, powered ascent, manual pitch response, vertical autopilot touchdown/repeatability, reset, stage/phase plan data and trajectory provenance.

The current plan still supports only one integrated test vehicle, one prototype pad, a local vertical test range and one stage. Orbital destinations and additional launch sites are visibly marked unavailable rather than offered as working mission choices. The current vertical trajectory is numerically propagated through the planar test model; it is not an orbital trajectory and contains no lateral guidance or multi-stage propagation. The project now starts in a native Node2D application shell. The former 3D main scene is retained as a separately testable legacy reference and is not loaded by the default 2D application. The planar flight scene is still an early demonstrator rather than a complete replacement for all planned vehicle, orbital, recovery and mission systems.
