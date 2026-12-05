# Starship Solo 6 km Flight Test

This is a standalone Godot Android test scene: one Starship-like upper stage, no Super Heavy booster. Tap **AUTO 6 KM BELLYFLOP** to reset to the spawn pad and start the scripted ascent, belly-flop descent, flip and powered landing attempt. The target is the orange bullseye at the spawn point; telemetry reports horizontal miss distance.

Manual and Assist modes expose throttle, pitch, yaw and roll. Flap aerodynamic authority is driven by dynamic pressure, so the surfaces have little effect in thin air and more authority in dense air. Engine thrust is applied at each engine mount, with an 8-degree gameplay gimbal limit. Individual engines can be shut down or restarted. Fuel flow is calculated from thrust and the configured specific impulse; current mass is dry mass plus remaining propellant.

Visuals include procedural stainless-style hull texture, textured engine plumes, four moving flaps, four landing struts, a dynamic-pressure ring, a supersonic visual ring, and a translucent belly-flow cue. The orange max-Q ring and blue Mach ring are visual indicators rather than physically modelled shock structures.

The initial mass is 570 tonnes: 120 t dry and 450 t propellant. This is a deliberately simplified gameplay mass/fuel calibration, not an official Starship mass breakdown. The six engines, thrust, Isp, aero coefficients, landing-leg geometry and autopilot gains are tuning placeholders.

The environment is a simple flat test range with an illuminated spawn bullseye, sky, sun and editable density, scale-height, gravity and wind settings. The current autopilot is an experimental game controller, not a verified full 6-DOF landing guidance system. In particular, the 6 km belly-flop/flip sequence needs full 3D simulation and on-device validation before it should be described as reliably landing. CI parser and numerical tests cannot replace an actual Galaxy A15 test flight.
