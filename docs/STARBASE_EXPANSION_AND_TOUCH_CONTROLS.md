# Starbase Expansion and Landscape Touch Controls

Status: first operational-selection pass implemented on the development branch. A data-driven registry now exposes the original Starbase pad, four additional OLM facilities, one legacy no-OLM test stand, two catch-only towers and Kennedy. The seven new Starbase structures remain low-poly prototypes; active operations are supplied by a shared site-configurable controller, not independent engineering-grade machinery.

## Boca Chica / Starbase campus expansion

The existing Starbase coastal scenery now adds seven separate launch/recovery complex prototypes beyond the original pad:

| Complex | Type | Distinguishing structures |
|---|---|---|
| OLM Complex North | Modern OLM-style | Elevated launch mount, service columns, fluid pipes, QD arms, chopsticks |
| OLM Complex East | Modern OLM-style | OLM deck, flame-deflector apron, service gantry and tank cluster |
| OLM Complex South | Modern OLM-style | OLM deck, QD structures, catch-arm silhouette |
| OLM Complex Coast | Modern OLM-style | OLM deck, service tower and local tank farm |
| Legacy Test Stand A | Older test stand | Open steel frame, instrument deck and static test mount; no OLM |
| Catch Tower West | Catch-only | Open vehicle bay and paired catch arms; no OLM |
| Catch Tower East | Catch-only | Open vehicle bay and paired catch arms; no OLM |

The campus boundary has been extended to include the new complexes, with perimeter markers and security gatehouse proxies. The complexes are distributed over an expanded game-world coastal site to make room for their approach and service aprons. Their locations are design approximations, not surveyed SpaceX property coordinates. Publicly available maps and permits are references; no third-party satellite tiles have been bundled.

Each complex has a coarse collision envelope for flight-clearance prototyping. These envelopes need refinement into separate tower, arm, hardstand and service-vehicle colliders before they can be used for final trajectory validation.

### Operational selection pass

The flight-plan UI now lists the original Starbase pad, all four added OLM complexes, the legacy test stand, both catch-only towers and Kennedy. Selecting a facility moves the active launch origin, reconstructs the shared Mechazilla controller using that facility profile, and persists the selected ID with the World save. The selected static tower prototype is hidden and its coarse collision envelope disabled while the active controller is in use. Flight telemetry also reports propellant reserve margin, reserve-floor status and estimated time-to-empty under current thrust, with an explicit low-reserve warning. Catch-only towers reject PREPARE and COUNTDOWN; the legacy stand can prepare for launch but does not advertise a catch capability. Launch countdown now has a hard 95% propellant interlock, while the existing 8,000 kg/s servicing loop can refill a secured vehicle before countdown. The shared procedural controller scales its lattice, decks, carriage and catch envelope to the selected facility height, and the active tower has four physical leg collision bodies. Princess House remains a separate landing-only destination and is deliberately excluded from the launch registry. Its recovery arms now use a -90° sweep yaw toward the simulator's +X town-centre-facing side, and the central building plus both neighbouring tower blocks retain collision bodies for flight-path clearance. The scene smoke suite iterates all nine registry entries, checks controller capabilities, dimensions and pad origins, verifies static tower/collision handoff, and confirms a secondary OLM selection persists independently in a World save. Both the flight-plan and direct-launch entry points reject recovery-only facilities.

This is an operational-selection foundation, not seven independent fully modelled Mechazillas. All facilities currently share the same procedural controller implementation with different height/capability settings. Pad-specific arm geometry, deluge, hold-down/release mechanics, separate actuator models, fine collision meshes beyond the four tower-leg colliders, load transfer and per-facility full-flight trajectory QA remain unfinished. The site coordinates and dimensions are simulator layout assumptions, not surveyed SpaceX data.

## Landscape touch controls

The flight HUD now has a **PILOT UI** toggle. It opens/closes the right-side flight-control panel and a compact lower-left touch pad. The touch pad uses press-and-hold buttons for pitch, yaw and roll; releasing a button returns that axis input to zero. The old attitude sliders have been removed from the visible control panel. Throttle remains a slider for continuous fine control.

The touch pad uses a transparent dark panel and larger buttons intended for 16:9 landscape use on the Galaxy A15 5G. It is hidden by default so the vehicle and camera remain visible. The panel still contains advanced controls for users who want them.

Device acceptance remains outstanding. Test on the physical Galaxy A15 at native landscape resolution, check Android safe areas, simultaneous multi-touch, button release when the app loses focus, and ensure touch controls do not obstruct the vehicle during camera-critical manoeuvres.

## Physics and engine development sequence

The project must not claim engineering-grade fidelity based only on visually plausible effects. The next development sequence is:

1. **Flight-model verification:** independently validate mass properties, centre of mass, inertia tensor, thrust curves, engine throttle limits, gimbal response, propellant consumption, aerodynamic drag/lift, flap authority, RCS and angular damping.
2. **Atmosphere model:** altitude-dependent density, pressure, temperature, speed of sound, viscosity/Reynolds effects where justified, wind profiles, dynamic pressure and heating proxies. Use documented reference atmospheres and explicitly label game-tuning assumptions.
3. **Thermal model:** convective heating trends, radiative cooling, material temperature states, thermal protection limits and damage accumulation. Keep a bounded real-time approximation suitable for mobile hardware.
4. **Space environment:** vacuum drag suppression, near-zero ambient pressure, solar illumination/shadow, radiative heat exchange and thermal inertia. Space is not represented as a volume of air at a very low temperature; exposed surfaces heat and cool according to radiation and absorbed energy.
5. **Orbital mechanics:** inertial/world reference frames, gravitational acceleration, atmosphere transition, orbital energy, angular momentum, numerical integration stability and re-entry interface.
6. **Staging and recovery:** independently simulated Super Heavy, separation impulses, boostback, entry, landing burn, vehicle-to-tower relative motion, contact constraints and load transfer.
7. **Facility operations:** selectable launch complex, pad-specific collision meshes, quick disconnects, deluge, propellant service, hold-down/release, catch arm motion, actuator limits and fault states.
8. **QA and device profiling:** deterministic unit tests, parameter sweeps, Monte Carlo dispersions, long-duration stability tests, Android APK validation, thermal/performance profiling and physical-device play tests.

The mobile performance target remains a stable 60 FPS at 720p-equivalent rendering where feasible. Prefer deterministic low-poly geometry, instancing, LOD, culling and bounded particle counts over dense unoptimised scene meshes. High-detail rendering must remain optional.

## Acceptance gates

- No flight profile is called reliable until repeated nominal runs and off-nominal cases pass without fuel starvation, ground penetration, collision-envelope violations or unstable numerical behaviour.
- No launch complex is called operational until its controller, pad services, collision geometry, launch sequence and recovery sequence have passed automated tests.
- No Android control layout is called accepted until checked on the target phone in landscape with multi-touch.
- No atmosphere or space model is called physically validated until compared with reference equations/data and documented with its limitations.


## Visual environment pass (implemented prototype)

The main scene now has a lightweight environment controller with:
- Accelerated automatic day/night cycle (a complete game day in approximately ten real minutes).
- Manually cycled dawn, noon, sunset, night and early-night time presets through the always-visible TIME button.
- Sun elevation/azimuth and warm/cool light colour changes, ambient fill changes and a low-energy moonlight directional fill.
- Procedural sky colour transitions, twilight warmth and night starfield.
- Low-poly drifting cloud clusters with CLEAR, CLOUDY, OVERCAST, FOG and STORM presets.
- Distance fog tuned per weather preset.
- A bounded 320-particle rain effect for STORM.
- Weather and game-time readout in the flight HUD.

The cloud and rain effects are deliberately non-volumetric and mobile-oriented. This is a visual weather layer, not a meteorological simulation: cloud formation, precipitation physics, lightning, wind shear and local weather fronts remain future work. The current rain is a visual particle effect and does not yet alter aerodynamic wind or wet-surface friction.

## Atmosphere and thermal pass (implemented prototype)

Regression coverage now checks the atmosphere profile at sea level, 6 km, 11 km, 20 km and 80 km, including custom density/scale-height inputs and pressure consistency. Thermal trend tests cover speed-cubed, density-square-root and nose-radius-square-root scaling. These tests validate the implemented equations, not the equations against flight measurements.

The FlightModel atmosphere_state function now provides temperature, configurable exponential density, pressure derived from rho-R-T, and speed of sound. The vehicle uses this state for Mach calculation and records pressure/temperature telemetry. A Sutton-Graves-style Earth-air stagnation heating trend proxy is added, with peak heat-flux telemetry and a lumped TPS surface-temperature / damage accumulator with radiative cooling.

These are useful simulator approximations, not a validated real-time CFD or thermal-protection solver. Density scale height remains configurable and exponential; the current atmosphere does not yet model the full layered ISA, humidity, composition, ionisation, plasma blackout, shock-layer chemistry, spatial weather fields or detailed tile-by-tile heat conduction. The TPS scalar state must not be interpreted as flight-certification data.

## Development phase tracking

| Phase | Work | Status |
|---|---|---|
| 1 | Core vehicle and flight-model regression baseline | Existing prototype; further calibration required |
| 2 | Day/night, weather presentation and mobile visual budget | First implementation committed; device review outstanding |
| 3 | Atmosphere pressure, temperature, Mach and heat-flux telemetry | First implementation committed; reference validation outstanding |
| 4 | Seven Starbase facility profiles and selection | Registry and flight-plan selection implemented; pad-specific validation outstanding |
| 5 | Facility-specific launch/catch controller, actuator and structural load model | Not complete |
| 6 | Full Super Heavy stage, staging and recovery simulation | Not complete |
| 7 | Orbital/re-entry validation and robust landing fuel planning | Not complete |
| 8 | Android interaction, safe-area and sustained performance testing | Automated APK pipeline exists; physical-device review outstanding |
| 9 | Mission progression, tutorials, challenges, save polish and final UI/UX | Not complete |

## Immediate next engineering priorities

1. Add automated tests for the new atmosphere and thermal functions, then validate their outputs at sea level, tropopause, high-altitude ascent and re-entry conditions.
2. Make weather presets reproducible and test transitions at day/night boundaries, while preventing cloud materials or particle systems from being recreated every frame.
3. Validate all nine facility profiles with pad-specific launch/catch trajectories, collision envelopes and Android visual review; current shared-controller profiles are an initial operational-selection pass.
4. Correct catch physics and implement a constraint/load-transfer model rather than relying on a frozen vehicle state.
5. Split the simulated vehicle into Starship and Super Heavy with independent mass, thrust, fuel and staging.
6. Improve orbital integration and re-entry guidance using energy and orbital-state checks rather than altitude-only triggers.
7. Profile the complete game on the target Android handset and tune quality tiers against sustained frame time, memory and thermal throttling.


The near-vacuum thermal approximation now switches from atmospheric convection to radiative cooling with a 3 K radiative sink plus approximate absorbed sunlight and Earth infrared loading. The vehicle receives the world-space solar direction from the environment controller so the simplified Earth-shadow test depends on orbital position rather than vehicle attitude. This is a first-order gameplay model only; it omits attitude-dependent panel absorptivity, Earth albedo geometry, eclipses through a full orbital ephemeris, internal heat paths and detailed TPS layers.
