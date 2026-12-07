# Asset Variant Configuration Matrix

This matrix prevents visually and mechanically incompatible generations from sharing one generic mesh. A configuration selects component variants and evidence references; it does not silently change the base model.

| Family | Variant keys | Distinguishing design controls | Status |
|---|---|---|---|
| Starship | prototype, V1, V2, V3, future_concept | hull length/profile, flap planform, aft actuation, TPS atlas, engine bay, RCS, docking/transfer fittings, PEZ | V1–V3 design; V4 concept only |
| Booster | BN_prototype, flight_test, V1, V2, V3 | tank dome, interstage/hot-stage, grid-fin count/clocking, catch point, engine cluster, QD | V3 public changes documented |
| Raptor | R1_SL, R1_VAC, R2_SL, R2_VAC, R3_SL, R3_VAC | chamber envelope, nozzle contour, external plumbing, sensors, thermal covers, gimbal | R2/R3 SL/Vac procedural study configurations; R1 remains design-only |
| Tower | tower_1, tower_2_pad2, future_study | height, bracing, carriage, arm length, actuator type, QD arm | first generic proxy only |
| OLM | pad1, pad2 | mount deck, hold-down, QD side, valve bunker, flame deflector, deluge | design matrix |
| Orbital | cargo, tanker, depot, HLS, PEZ | payload bay, transfer couplings, docking, legs/elevator, dispenser | design matrix |
| Site | primary_starbase_pad, simplified_support_area | essential pad/tower/farm/QD, focused terrain and nearby access | initial-release focus |
| Marine | droneship, tug, support_vessel, barge | hull type, deck equipment, mooring, crane and lights | design matrix |
| Environment | day, night, cloud_cover, surface_wind, basic_water | simple lighting/weather state, optimised water visuals and basic interaction | initial-release focus |

## Current V3 evidence-driven deltas

- Super Heavy: three grid fins rather than four; each 50% larger; changed clocking and lower placement; new catch point; shaft/actuator/fixed structure moved inside main fuel tank; integrated hot-stage replaces legacy single-use protective interstage.
- Starship: clean-sheet propulsion system; increased propellant volume; revised RCS; aft systems rerouted; deletion of individual engine shrouds and large aft close-out volume; one actuator with three motors per aft flap; four docking drogues; propellant-transfer connections; upgraded PEZ mechanism.
- Raptor 3: 250 tf sea-level / 275 tf vacuum public figures; reduced external shrouding through integrated sensors/controllers and thermal protection; redesigned ignition.
- Pad 2: redesigned launch mount/hold-downs; bidirectional flame diverter and top-deck deflector; split methane/LOX QD mechanisms relocated; hardened valve bunker; higher-capacity farm and additional pumps.
- Tower 2: shorter chopsticks; electromechanical main actuators; revised QD arm packaging and rotation.

Sources: https://new.spacex.com/updates ; https://new.spacex.com/vehicles/starship ; https://www.nasa.gov/directorates/esdmd/artemis-campaign-development-division/human-landing-system-program/

## Configuration data schema (required fields)

Every variant resource must define:
- id, display_name, generation, date_range, status (historical/current/concept)
- dimensions_m and confidence per dimension
- component_variant_ids and disabled_components
- engine family/count/layout/gimbal axes
- flap/grid-fin count, pivot transforms, travel limits and actuator family
- attachment sockets and mate compatibility
- mass, centre of mass and inertia estimates with confidence
- material/texture atlas IDs
- collision profile ID
- photo references, licence metadata and evidence classes
- notes for known unknowns and deliberate simplifications

Never infer a specific serial's geometry from a different serial without recording the substitution.


## Procedural preview coverage

The selectable gallery currently implements Starship V1/V2/V3, a separate Starship internal tank cutaway, Super Heavy V1/V2/V3 and Raptor 2/3 sea-level/vacuum configurations. The internal cutaway deliberately uses generic tank-volume labels until public evidence supports a specific propellant assignment and exact internal component placement. The Raptor nozzle profiles are UV-mapped procedural studies, not dimensioned engine models.


## Initial-release configuration filter — 7 December 2026

Only current Starship/Super Heavy configurations and a small set of major milestone generations are active initial-release asset targets. Historical serial-by-serial and speculative future variants remain research/archive material. Keep Raptor configuration differences only where they materially support the selected vehicle generation and propulsion model.

The initial site target is one primary Starbase launch/recovery area. Full Kennedy/VAB, broad campus reconstruction, advanced weather states, high-fidelity ocean/wave simulation and large-scale procedural scenery are deferred. Internal cutaways remain simplified inspection aids; detailed interactive hidden systems are not a production requirement.

Do not delete reusable preview scenes automatically. Exclude deferred configurations from mandatory release gates and avoid loading nonessential preview content in the shipped runtime.
