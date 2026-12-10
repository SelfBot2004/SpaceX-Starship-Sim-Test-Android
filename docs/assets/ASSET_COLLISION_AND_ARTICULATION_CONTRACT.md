# Asset Collision and Articulation Contract

Status: design contract for implementation and automated testing.

## Core rule
Visual meshes, collision proxies, aerodynamic surfaces, interaction volumes and thermal/damage zones are separate data. Never use the high-detail render mesh as the primary physics body.

## Logical collision layers
| Layer | Purpose | Example |
|---|---|---|
| 1 | Vehicle primary hull | Simplified Starship / booster body |
| 2 | Moving control surfaces | Flaps and grid fins |
| 3 | Engine and gimbal | Engine bell exclusion and mount envelope |
| 4 | Catch interface | Vehicle catch points and chopstick pads |
| 5 | Ground contact | Landing footpad / pad support |
| 6 | Ground infrastructure | Tower, OLM, transporter and site structures |
| 7 | Soft interaction | QD arms, docking cones, payload clearances |
| 8 | Trigger / sensor | Proximity, inspection, safety and streaming zones |

Layer assignments must be centralised in project physics configuration before integration. These are logical identifiers, not confirmed bitmask assignments.

## Required articulated assemblies
### Starship
Forward and aft flap pairs each need a named hinge pivot, local axis, hard stops, actuator socket and visual deformation hooks. V3 aft flap actuation is one actuator assembly with three motor subassemblies, not two independent actuator bodies. RCS pods, docking drogues and payload door/PEZ mechanisms are separate modules.

### Super Heavy
Grid-fin pivot and actuator assemblies are generation-specific. V3 internal actuator is hidden in normal view but exposed in inspection cutaway. Engine gimbal axes and mount compliance are independent per engine group. Catch point collision attaches to reinforced structural sockets, not cosmetic fin mesh. Hot-stage separation includes clearance and collision state changes.

### Tower
Carriage rail travel; carriage body; left/right chopstick pivots; contact-pad compliance; mechanical travel stops; drive/brake state. QD arms require multiple pivots, hose payout and soft contact volumes. Tower structural frame collision is simplified and static; only contact regions use high precision.

The current procedural tower preview exposes `Carriage_moving_group`, two guide-rail/roller-track pairs, `Chopstick_left_rotation_pivot` and `Chopstick_right_rotation_pivot`, plus child `Catch_contact_pad` meshes. `carriage_height` and `chopstick_angle_degrees` are editor/runtime preview properties that rebuild the visual blockout. They are not yet a physical lift model: no winch, brake, cable tension, hard-stop constraint, contact compliance, collision proxy, actuator torque, or fault-state simulation is implemented. Keep this distinction explicit until the mechanical subsystem is connected to the flight/ground simulation.

### OLM and ground systems
Hold-downs and QD interfaces use discrete attachment volumes. Flame diverter, mount deck and trench use static collision with separate thermal zones. Pipe racks and valves need interaction proxies only when players can inspect or operate them.

### Orbital / payload
Docking soft-capture and hard-capture volumes. Transfer couplings have alignment, seal, latch and disconnect states. Payload restraints have attachment sockets and separation clearance.

## Joint metadata
Each moving component stores stable component ID, parent ID, pivot transform, local axis, min/max travel, nominal pose, actuator type, damping, speed/torque limit, collision shape ID, failure mode and reference evidence. Keep units SI and angles in radians internally.

## Catch contact tests
Test approach inside envelope; too high/low; lateral offset; excessive roll/yaw; excessive vertical/lateral velocity; arm not ready; carriage outside window; one arm fault; wind load; contact point damage; pad compliance saturation; emergency abort. Every failure should report a measurable violated condition.

## Automation
For each assembly, tests must confirm all sockets resolve; no invalid parent cycles; pivots have non-zero axes; travel limits are ordered; collision proxies have expected layers; render mesh has no collision dependency; LOD swaps preserve collision state; and moving parts return to safe/parked pose.
