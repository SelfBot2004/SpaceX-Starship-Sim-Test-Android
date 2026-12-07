# Mission Control, Controls, Cameras and Audio Research

## 1. Mission-control design principles

Create an original, compact flight-deck interface. Avoid copying branded SpaceX/NASA broadcast layouts. Prioritise readable flight-critical data over decoration. The screen should show MET, mission phase, vehicle focus, stage state, altitude, velocity, attitude, propellant reserve, engine status, guidance mode and warnings. Detailed telemetry lives in expandable pages.

Ship and booster have independent panels. When the player changes vehicle focus, the panel and controls update without losing the other vehicle's state. Camera focus and control focus remain independent.

## 2. Telemetry and alert hierarchy

Required telemetry groups:
- propulsion: engine-by-engine command/thrust/gimbal/state, tank inventory and feed state;
- guidance: target, tracking error, mode, actuator saturation and handoff;
- flight: altitude, inertial and air-relative velocity, vertical speed, attitude and angular rates;
- atmosphere: density, pressure, temperature, Mach, dynamic pressure and wind;
- thermal/structure: zone temperature, heat exposure, flap/grid-fin loads, pin/tower loads;
- orbital: frame, orbit elements, target state, relative position/velocity and manoeuvre plan;
- ground: launch checklist, tank farm, umbilicals, tower actuator and weather state.

Alerts should be priority-coded:
- advisory: useful information, no immediate action;
- caution: degraded margin or non-nominal state;
- warning: time-sensitive action may be required;
- critical: imminent loss of vehicle/facility or hard safety limit.

Every alert must include the measured condition, threshold/limit, affected entity and suggested response. Colour is never the only signal; include icon/text and accessible contrast. No false alert from a disconnected decorative sensor.

## 3. Mission director

The live mission director reads authoritative state and current mission plan. It may explain countdown readiness, holds, engine events, recovery approach and maintenance blockers. It cannot change vehicle state or take control without explicit user action. Recommendations include reason, confidence and source state. It should avoid constant chatter.

## 4. Touch controls

Landscape-first layout with safe-area support. Provide configurable touch zones, separate throttle, attitude, engine selection, staging and camera controls. Offer one-thumb simplified controls and dual-stick advanced controls without changing physics fidelity.

Control requirements:
- large launch/abort/stage hit targets with deliberate confirmation where appropriate;
- sensitivity, dead zone, inversion and response curve;
- immediate manual override and visible mode;
- camera gestures do not leak into flight inputs;
- gyro optional and calibrated;
- gamepad optional, not required;
- haptics for meaningful events only;
- lifecycle handling for background, calls and process recreation.

The Samsung A15 is the first ergonomic gate. Test actual thumb reach, landscape safe areas, touch latency and readability.

## 5. Camera system

Camera state is independent of simulation state. Support full world-relative 360° orbit, broad vertical orbit, pinch zoom, one-finger drag, double-tap recenter, stable horizon, smooth damping and whole-vehicle bounds. Do not lock the camera to ship-local axes during belly-flop/flip. Vehicle selection updates framing from mesh/appendage/plume bounds.

Presets: cinematic follow, chase, ground tracking, launch pad, orbital overview, Ship, booster, engine close-up, flap close-up, fuel-tank/vent inspection, TPS inspection, payload bay, tower/chopstick and contact cameras. Each preset is a camera target/pose, not a different physics mode.

Manual camera input always interrupts automation. Camera shake is driven by actual force/event intensity and can be reduced/disabled. Time warp interpolation must not teleport or overshoot.

## 6. Audio and callouts

Audio is event-driven and original/licensed. Layers:
- engine sound responding to throttle, engine count and distance;
- RCS, vent, valve, pump and hydraulic sounds;
- weather/ocean/ambient;
- impact/catch/contact sounds driven by collision/load;
- UI alerts and optional mission-control voice callouts.

Provide separate volume controls, optional radio channel, subtitles/transcripts and audio ducking for critical callouts. Do not use copied launch broadcast audio. Voice cues are optional and can be disabled independently.

## 7. Visual effects

Effects read simulation events/state:
- ignition plume follows engine state and throttle;
- vent/frost/condensation follows fluid and environment state;
- re-entry plasma/thermal glow follows heating estimate;
- tile damage appears only when damage state changes;
- landing dust/spray follows touchdown and surface;
- deluge follows water-system state;
- stage debris appears only when a modeled separation/damage event creates it.

Cinematic effects must not obscure controls or telemetry. Quality scaling changes effect detail, not simulation outcome.

## 8. Accessibility and quality-of-life

Text scaling, high contrast, colour-blind-safe warnings, reduced motion, haptic/audio controls, tooltips, units preferences, camera sensitivity, input test/calibration, clear saving/error/offline states, safe back navigation and destructive-action confirmation. Every visible control must work or be explicitly disabled with reason.

## 9. Acceptance tests

- All HUD values match authoritative World state.
- No decorative/inert control.
- Manual override always wins immediately.
- Camera gesture tests cannot change vehicle attitude/throttle.
- All camera presets frame Ship, booster and full stack.
- Alerts map to real state thresholds and include actionable reasons.
- Voice/subtitles/haptics can be independently disabled.
- Lifecycle and touch ergonomics verified on Galaxy A15.
