# Starship V3 Solo 6 km Flight Test

This is a standalone Godot Android test scene containing one Starship upper stage and no Super Heavy booster. The exterior reference is Starship V3 / Block 3: Ship 42 is the recent caught-vehicle reference, while Ship 40 is the separate barge-recovered vehicle reference.

Tap **AUTO FLIGHT / 6 KM → BELLYFLOP → CATCH** to reset to the spawn pad and start the scripted ascent, unpowered belly-flop, powered flip and mock Mechazilla catch approach. The two tower arms close around the vehicle when the autopilot reaches the suspended catch envelope. The catch is a visual/gameplay prototype: it does not yet model real arm contact, structural loads, tower motion or catch sensors.

The control selector exposes exactly two modes:
- **Manual:** throttle, pitch, yaw and roll are direct pilot commands.
- **Autopilot:** guidance controls the flight phases and throttle. Pitch, yaw and roll remain active as additive pilot torque inputs; using them does not disengage autopilot. Throttle is guidance-managed in this mode.

The target is a textured bullseye at the spawn/catch centre; telemetry reports horizontal miss distance. Flap aerodynamic authority is driven by dynamic pressure, so the surfaces have little effect in thin air and more authority in dense air. Individual engines can be shut down or restarted. Fuel flow is calculated from thrust and the configured specific impulse; current mass is dry mass plus remaining propellant.

Visuals include a procedural brushed stainless-steel hull texture, a staggered hexagonal TPS texture on the windward hull/nose and all four flaps, patchy cryogenic frost/condensation, cryogenic vent particle clouds, four moving aerodynamic flaps, six Raptor 3-inspired engine assemblies, individual contoured sea-level/vacuum nozzles, gimbal details, animated per-engine plumes and dynamic engine light. The max-Q ring and Mach ring are visual indicators rather than physically modelled shock structures.

The initial mass is 570 tonnes: 120 t dry and 450 t propellant. This is a deliberately simplified gameplay mass/fuel calibration, not an official Starship mass breakdown. Engine dimensions, thrust, Isp, aero coefficients, tile pattern, frost distribution and autopilot gains remain approximations. Legacy landing-contact helpers are hidden; Starship is intended to be recovered by tower catch rather than landing legs.

The environment is a simple flat test range with a mock catch tower, textured target, sky, sun and editable density, scale-height, gravity and wind settings. The current autopilot is an experimental game controller, not a verified full 6-DOF landing guidance system. The 6 km belly-flop/flip/catch sequence needs repeatable full 3D simulation and on-device validation before it should be described as reliably recovering Starship. CI parser and numerical tests cannot replace an actual Galaxy A15 test flight.
