# Research-driven Starship vehicle profiles and landing scenarios

Status: IN DEVELOPMENT  
Runtime bundle: `godot/config/research_vehicle_catalog.json`  
Runtime loader: `godot/scripts/research_vehicle_catalog.gd`

This implementation turns the repository's research into selectable, visible in-game vehicle profiles and optional historical failure challenges. The research documents remain the source of truth; the Godot JSON file is the small runtime bundle used by the Android build.

## Research inputs

- `docs/RESEARCH_SOURCES.md`
- `docs/STARSHIP_VEHICLE_DEVELOPMENT_AND_VARIANT_ANALYSIS.md`
- `docs/STARSHIP_FLIGHT_HISTORY_AND_FAILURE_ANALYSIS.md`
- `docs/STARSHIP_FLIGHT_TELEMETRY_DATABASE.md`
- `docs/FLIGHT_PROFILES_AND_SITE_RESEARCH.md`
- `data/vehicles/vehicle_catalog.json`
- `data/engines/engine_catalog.json`
- `data/flight_profiles/flight_manifest.json`
- `data/failures/failure_scenarios.json`

## Evidence policy

The game distinguishes:
- **DOCUMENTED / PRIMARY_PUBLISHED** — a public source states the value or event.
- **RECONSTRUCTED** — dimensions or geometry are reconstructed from public material.
- **ESTIMATED / INFERRED** — useful approximations where the source material is incomplete.
- **GAME_DESIGN** — a tunable value introduced solely to make a playable scenario.

Unknown values remain unknown in the catalogue. In particular, early Raptor thrust and detailed thrust/restart curves are not silently copied from Raptor 2 or Raptor 3. The in-game profile panel shows the evidence class and the handling/recovery notes.

## Selectable vehicle profiles

| Profile | Envelope shown in game | Propulsion representation | Historical recovery / current game status |
|---|---|---|---|
| Starship V1 | 50.3 m × 9 m; documented/reconstructed envelope | 3 sea-level + 3 vacuum pre-V3 Raptors; 230 tf / 258 tf headline values | Ocean splashdown; playable simplified flotation outcome, without recovery-vessel/tow simulation |
| Starship V2 | 52.1 m × 9 m; documented/reconstructed envelope | 3 sea-level + 3 vacuum pre-V3 Raptors; 230 tf / 258 tf headline values | Ocean splashdown; playable simplified flotation outcome, without recovery-vessel/tow simulation |
| Starship V3 | 52.1 m × 9 m; documented/reconstructed envelope | 3 sea-level + 3 vacuum Raptor 3; 250 tf / 275 tf headline values | Ship catch or ocean return; physical Mechazilla catch prototype is playable |
| SN8, SN9, SN10, SN11, SN15 | 50 m × 9 m family-level visual estimate; not a serial-specific survey | Three early Raptor sea-level engines. Historical thrust is unknown; 2.25 MN/engine is a labelled game-tuned proxy | Prototype landing-leg pad touchdown; reconstructed gear and collision supports |

V1 and V2 are launchable when the offshore ocean-splashdown destination is selected. They do not receive V3 catch pins or SN prototype landing legs. The ocean surface, sea-level contact, impact classification and low-cost flotation response are implemented as a playable approximation; this is not a validated hull-hydrodynamics model.

V2 Ship flights 7–11 are not represented as a V2 booster stack: the documented pairing was a V2 Ship with a first-generation Super Heavy booster. The selectable Ship profile does not imply that a corresponding V2 booster exists. The V2 profile also moves the forward flap pair closer together than the V1 baseline; exact offsets are reconstructed from public imagery and are not claimed as CAD dimensions.

V3's orbital propellant capacity is set to the public 1,600 t reference. The underlying tank/feed dynamics, propellant distribution and engine transient behaviour remain simplified. V1/V2 orbital loading is not presented as a verified capacity.

## Flight handling and historical context

- **SN8:** three-engine high-altitude ascent, transition to header tanks, belly-flop, flip and landing burn. The documented failure chain includes low methane header-tank pressure and insufficient landing performance.
- **SN9:** high-altitude ascent and belly-flop; a landing engine failed to relight, leaving inadequate landing thrust. The game does not claim the identity of the failed engine.
- **SN10:** hard touchdown followed by a post-landing fire. The game separates the touchdown result from the later fire event.
- **SN11:** poor-visibility flight; the documented retrospective describes an in-flight fire damaging engine-controller avionics and an abnormal landing engine start.
- **SN15:** three-engine high-altitude ascent, header-tank transition, belly-flop, flip and successful soft landing.

The mission manifest contains event ordering but not verified numeric timestamps for every event. Scenario altitudes (SN8 12.5 km; SN9/SN10/SN11/SN15 10 km) are mission-plan presets, not claims of digitised telemetry samples. No exact per-second flight timeline or undocumented thrust curve is invented. The planner also defaults V1/V2 to a 150 km orbital-return setup and offshore splashdown, but this is a convenient game starting configuration rather than a claim that every historical flight used that exact orbit.

## Optional failure challenges

The flight planner defaults to **No injected failure**. Historical faults are opt-in and should be selected only with the matching prototype:

- SN8 header-tank pressure shortfall — a 0.58 landing-thrust multiplier is a game-design proxy, not a measured pressure or thrust value.
- SN9 landing-engine relight failure — one engine is unavailable at the landing start; the failed engine's identity is not claimed.
- SN10 hard touchdown / delayed fire — touchdown damage uses game-tuned acceptance thresholds; the post-landing fire delay is a gameplay sequence, not an exact historical clock.
- SN15 small post-touchdown fire / suppression — an optional small procedural fire appears after a successful soft landing and can be explicitly suppressed by the player. Its trigger delay is game-designed; the historical fire was observed and extinguished.
- SN11 controller damage / abnormal engine start — one engine does not achieve stable relight, simplifying the reported controller/ignition chain. Selecting this optional challenge also applies the qualitative FOG weather preset to represent the documented poor-visibility conditions; it does not claim a measured visibility value.
- Generic single-engine ascent-out training — a separate non-historical optional training fault.

Normal V1/V2/V3/SN flights do not receive an automatic engine-out. This corrects the former behaviour where every qualifying 6 km ascent could be forced into an engine-out test.

## Landing implementation

- SN high-altitude profiles use six reconstructed landing-leg supports with individual rigid-body collision shapes. They can make a physical ground contact; no success animation teleports the vehicle to the pad.
- Touchdown records vertical/lateral speed, attitude error, landing-gear damage and a soft/hard result. The 2.5 m/s vertical, 1.5 m/s lateral and 8-degree attitude thresholds are **GAME_DESIGN** tuning values, not published SpaceX acceptance criteria.
- SN10's delayed fire is queued only after a hard touchdown in the optional SN10 scenario; a procedural flame effect and explicit suppression control are provided.
- The optional SN15 scenario adds a smaller post-touchdown fire after a successful soft landing, reflecting the observed fire and extinguishing response.
- V3 uses its catch pins, real pad overlap detection and two physical latch constraints. It does not use prototype landing legs.
- Princess House remains a catch-only recovery destination; SN prototype legs cannot be used there.

## In-game historical flight browser

The flight-planner panel now includes a separate **Flight History / 20 Research References** window. It exposes all five high-altitude prototype records (SN8, SN9, SN10, SN11, SN15) and IFT-01 through IFT-15 from `data/flight_profiles/flight_manifest.json`.

Each record shows the vehicle IDs, reported outcome, source-ordered event sequence, key lesson, source IDs and numeric-telemetry status. The runtime copy deliberately omits `mission_time_s` fields because the source marks these events as not digitised or sequence-only. IFT-15 preserves the split outcome: the Ship achieved orbital payload delivery and tower catch while Super Heavy aborted its catch and diverted offshore. The viewer is a research reference, not a time-coded replay and not a claim that the integrated two-stage mission is already playable.

## Remaining simulation limitations

This is a research-informed playable approximation, not an engineering-grade digital twin. The active model still lacks validated 6-DOF inertia tensors, changing centre of mass, propellant slosh, measured tank pressure/feed dynamics, full engine start/transient/restart maps, calibrated aerodynamic coefficients, and serial-specific landing-leg structural properties. The 0.58 SN8 feed multiplier, early Raptor thrust proxy, landing gear geometry, touchdown thresholds and fire delay are explicitly game-designed or reconstructed.

The flight-history event list should continue to be expanded from public sources. Do not add precise numeric time-series values unless they are sourced, digitised with a documented method, or clearly labelled as estimates.

## Verification

A dedicated headless suite checks the profile evidence classes, dimensions, engine thrust classes, optional failure selection, SN prototype landing gear, soft/hard touchdown state, and World save/restore. The gameplay workflow runs this alongside the existing flight-model, autopilot, facility, World, two-stage and runtime contract suites.

This milestone is CI-verifiable but is not yet Android-device-tested on the Galaxy A15.

## Offshore ocean splashdown milestone

- V1 and V2 can now be launched only when `OFFSHORE / OCEAN SPLASHDOWN` is selected. They cannot be routed to the tower or prototype landing pad.
- V3 may also use the offshore destination; SN prototypes remain restricted to landing-leg pad recovery.
- The offshore recovery zone is visually represented by a water surface and uses the existing sea-level physics contact plane. Impact is classified as `CONTROLLED_SPLASHDOWN`, `HARD_SPLASHDOWN`, or `LOST_AT_SEA` from vertical/lateral speed, attitude and angular rate.
- Controlled and hard splashdowns remain afloat under a low-cost buoyancy/damping approximation. Severe impact is recorded as loss at sea. Damage/outcome state is included in World persistence and telemetry.
- All impact thresholds and flotation forces are `GAME_DESIGN` approximations. There is no CFD, wave model, flooding simulation, measured hull response, recovery vessel or post-splashdown tow operation yet.


## V2 forward-flap variant handling

The V2 Ship profile applies a separate forward-flap angular arrangement, moving the two forward surfaces closer together than the V1 baseline. The runtime stores the original hinge geometry and restores it when switching profiles. The V2 angular offsets are a `RECONSTRUCTED` visual/control-surface approximation based on public imagery, not surveyed hinge coordinates or published aerodynamic coefficients. A regression test verifies the V2 pair is geometrically closer than V1.


SN11's optional failure challenge applies the FOG weather preset as a qualitative representation of its documented poor-visibility conditions. This is a scenario/environment cue, not a reconstructed visibility measurement or meteorological record.


## Ambient-pressure thrust response

Sea-level engines now interpolate between the profile's published sea-level and vacuum headline thrust endpoints using ambient-pressure fraction. Vacuum-engine assemblies use their vacuum endpoint. This linear interpolation is explicitly a lightweight `GAME_DESIGN` thrust-response proxy; it is not a measured Raptor thrust curve, chamber-pressure model or nozzle-flow simulation. Early SN Raptor endpoints remain unknown and therefore use the same labelled game-tuned proxy at both ends.


The 1,200 t orbital propellant value used when V1/V2 profiles do not provide a variant-specific capacity is a generic pre-V3 game/reference default, not a measured V1 or V2 tank capacity. V3's 1,600 t value is separately identified from the public SpaceX vehicle reference. The 450 t suborbital test load remains a gameplay preset.


The offshore water plane uses a lightweight animated surface-shading shader for visual wave bands. Its collision surface remains flat and static; there is no vertex-displaced wave geometry, hydrodynamic force coupling, wave-height simulation or sea-state-dependent impact model.

## Exterior construction fidelity

The procedural exterior pass is specified in [VEHICLE_VISUAL_FIDELITY_GUIDE.md](VEHICLE_VISUAL_FIDELITY_GUIDE.md). The Ship fallback now represents 21 barrel courses at 1.83 m pitch with 20 internal circumferential joints, one longitudinal weld detail per course, section-joint accents and approximate raceway collars. V1 retains the 38.4 m straight barrel and reaches its shorter 50.3 m envelope by shortening only the nose/upper hardware.

The Super Heavy visual now represents 33 standard courses plus four shorter aft courses, separate V1/V2 and V3 interstage treatments, four earlier grid fins versus the V3 three-fin T layout, and a 33-nozzle cluster. These are simplified procedural meshes, not CAD. Early SN profiles receive a separate qualitative handling/weld-weathering layer; the current family fallback does not yet claim article-specific ring counts or weld layouts.

KSP Starship Expansion Project is a visual reference only: its art assets are listed All Rights Reserved and are not copied. Project StarCraft's CC BY-NC-SA art is not used because its non-commercial restriction conflicts with possible commercial distribution. See the visual guide and asset pipeline for source/licence notes.
