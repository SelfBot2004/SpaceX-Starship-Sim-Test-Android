# Asset Group 04 — Mechazilla, Dual Catch Towers and Launch Pads

**Status:** First-pass dual-tower sprite kit and catch registry implemented; reference-calibrated art and full mechanism simulation remain open.

## Scope and gameplay requirement

The Starbase environment contains two distinct launch/catch installations:

- **Pad 1 / Tower 1:** historic first tower and launch mount. Retain its own dated silhouette, carriage, chopsticks, QD arms and ground equipment.
- **Pad 2 / Tower 2:** newer tower and redesigned launch mount. Its shorter chopsticks, revised electromechanical drive arrangement and updated QD arm must not be copied onto Tower 1.

Both towers are independently selectable and both support catching either vehicle:
- Starship Ship (upper stage)
- Super Heavy Booster (first stage)

Do not hard-code Tower 1 as booster-only or Tower 2 as ship-only. A tower may be marked unavailable independently for maintenance, damage or mission configuration. The player may select the return tower for each stage separately.

## Reference register

- SpaceX official Starship V3 and Pad 2 update: https://new.spacex.com/updates
- SpaceX Starbase overview / original tower catch description: https://www.spacex.com/vehicles/starship/assets/media/Starbase%20Overview.pdf
- Space.com second tower construction imagery: https://www.space.com/spacex-starbase-starship-second-launch-tower-photos
- Spaceflight Now coverage of the November 2026 first Ship tower catch and booster divert: https://spaceflightnow.com/2026/11/13/live-coverage-starship-flight-15-attempts-to-recover-full-vehicle-in-double-launch-pad-catch/
- Space.com Flight 15 Ship catch photo report: https://www.space.com/space-exploration/launches-spacecraft/relive-starships-historic-flight-15-with-our-best-photos-from-launch-and-mechazilla-tower-catch
- Existing image/asset archive: `docs/assets/FULL_ASSET_PHOTOGRAPHIC_REFERENCE_REGISTER.md` and `docs/assets/ASSET_GROUP_04_MECHAZILLA_AND_LAUNCH_TOWERS.md`.

Reference dates, hardware generation and image rights must be retained in the asset manifest. A source URL is not a redistribution licence.

## Sprite asset breakdown

Each tower has a separate sprite identity and shared modular hardware:
- four-leg lattice structure, cross-bracing and platform silhouettes;
- upper carriage, vertical travel rails, drive housings and protective cladding;
- two chopstick arms with separate pivot points and contact pads;
- pad-specific orbital launch mount, hold-downs and support hardware;
- Ship quick-disconnect arm and booster LOX/methane QD interfaces;
- cable trays, lights, cameras, service lines, ladders and foundations;
- flame deflector, water-deluge and ground service sprites.

The current atlas is `assets/sprites/starbase_dual_tower_atlas.svg`. It contains distinct Tower 1 and Tower 2 silhouettes, arm artwork, carriage, separate Pad 1/Pad 2 OLM sprites and utility/contact-pad regions. It is a first-pass blockout, not final dimensionally calibrated artwork.

## Mechanical and simulation contract

All moving hardware must read from a single tower controller state per tower. Required deterministic states:
- parked / ready;
- carriage travel;
- chopstick deploy / open / close;
- vehicle approach;
- capture / contact confirmation;
- hold / stabilise;
- lower / release;
- safing / maintenance;
- fault / abort.

Catch eligibility is checked independently for each tower and each vehicle. The first-pass registry checks:
- horizontal alignment with the tower's target;
- vertical catch-height tolerance;
- relative speed;
- vehicle attitude;
- tower availability and vehicle compatibility.

Current implementation: `simulation/catch_tower_registry.gd` and integration points in `simulation/flight_simulator.gd`. Both tower IDs advertise Ship and Super Heavy catch capability. A valid booster catch records a tower-specific event and freezes the recovered booster body. A Ship catch-attempt API exists for the future Ship return-guidance path.

The present envelope is a simplified 2D gameplay check. It is not a full mechanical model. Do not claim structural load fidelity or successful autonomous Ship return-to-tower guidance yet.

## Remaining mechanism work

- Calibrate tower and pad silhouettes against orthographic and photographic references for each site snapshot.
- Implement independent carriage translation, chopstick rotation, end-effector/contact-pad travel and load settling.
- Add collision proxies for the vehicle catch interfaces and tower contact points.
- Add interlocks, braking, emergency stop, maintenance lockout and tower availability events.
- Add allowable relative velocity, attitude, lateral/vertical offset and structural load envelopes from evidence-tagged engineering estimates.
- Connect Ship return guidance to either tower and provide safe divert/abort behaviour.
- Capture visual regression frames for both towers in parked, open, capture, hold and release states.

## Acceptance tests

- Exactly two independent tower definitions exist.
- Both towers can accept Ship and Super Heavy catches.
- Both towers can be disabled independently.
- Valid catch envelopes are accepted; excessive speed, misalignment, height error or attitude are rejected.
- The selected tower ID is retained in mission telemetry and catch events.
- Tower arms and carriage animate from controller state, not decorative random motion.
- No tower or vehicle artwork is used as a collision surface.
- Import, headless runtime, flight regression and Galaxy A15 performance checks pass before release.
