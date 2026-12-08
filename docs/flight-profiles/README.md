# Flight plan profiles and real-world telemetry

The flight planner now resolves a **variant-specific mission profile**, not a universal rocket autopilot. The runtime source of truth is `godot/config/flight_sequence_profiles.json`; physical stage and engine parameters remain in `godot/config/vehicle_variants.json`.

## Accuracy model

1. **Vehicle identity first.** Each profile is keyed by `vehicle_variant_id:flight_type_id`. The selected family controls which flight types can be chosen.
2. **Stage order is vehicle-specific.** The stage roster is resolved from the selected variant, including strap-on boosters, centre cores, upper stages, kick stages and capsule modules.
3. **Guidance is stage-specific.** A landing controller is available only where the selected stage has explicit recovery capability. Expendable upper stages do not inherit booster landing logic.
4. **Flight behaviour is family-specific.** Starship has bellyflop, aerodynamic flap control and terminal flip; Saturn V has roll/pitch/gravity-turn, engine cutoffs, staging and restartable J-2 operation; Falcon 9 has flip/boostback/entry/landing; Electron recovery uses parachutes and aerial/ocean recovery; New Shepard separates powered booster return from capsule parachutes.
5. **Evidence is explicit.** Actual post-flight telemetry, official example mission profiles, public procedure descriptions, historical test profiles and unflown design profiles are different evidence classes.
6. **No invented telemetry.** Unknown values remain null. A sample guide profile is not labelled as a flown telemetry trace. Announced designs are not labelled as operational vehicles.

## Data sources

- [NASA AS-506 Apollo 11 Saturn V Launch Vehicle Flight Evaluation Report](https://www.ibiblio.org/apollo/Documents/lvfea-AS506-Apollo11.pdf) — actual post-flight trajectory, staging, mass and acceleration data.
- [NASA Apollo 11 ascent phase data](https://www.nasa.gov/wp-content/uploads/static/history/SP-4029/Apollo_11d_Ascent_Phase.htm) — additional ascent checkpoints.
- [NASA Saturn V Flight Manual SA-504](https://www.ibiblio.org/apollo/Documents/Saturn_V_Flight_Manual_SA_504.pdf) — Saturn V architecture, operating procedures and stage/engine context.
- [SpaceX Falcon User's Guide](https://www.spacex.com/assets/media/falcon-users-guide-2025-05-09.pdf) — Falcon 9 sample LEO profile and Falcon Heavy sequence diagrams.
- [SpaceX Twilight mission](https://www.spacex.com/launches/twilight) — mission-specific Falcon 9 recovery event timeline.
- [Spaceflight Now CRS-4 launch timeline](https://www.spaceflightnow.com/falcon9/013/launchtimeline.html) — Falcon 9 v1.1 ascent and stage-separation checkpoints; recovery events remain sequence-only.
- [Rocket Lab Electron Payload User Guide v8](https://rocketlabcorp.com/assets/Rocket-Lab-Electron-Payload-User-Guide-8.0.pdf) — Electron sample orbital mission profile and Kick Stage operations.
- [Rocket Lab There And Back Again press kit](https://rocketlabcorp.com/assets/Uploads/There-And-Back-Again-Press-Kit2.pdf) — Electron first-stage parachute recovery and helicopter capture timeline.
- [Blue Origin New Shepard experience](https://www.blueorigin.com/new-shepard/experience) — suborbital ascent, Kármán-line crossing, booster landing and capsule parachute milestones.
- [NASA Gemini I](https://www.nasa.gov/mission/gemini-i/) and [Gemini II](https://www.nasa.gov/mission/gemini-ii/) — Titan II GLV orbital/suborbital reference missions.
- [Blue Origin NG-1](https://www.blueorigin.com/missions/ng-1) and [NG-3](https://www.blueorigin.com/missions/ng-3) — New Glenn flight profile and booster landing procedure.
- [NASA N1 history](https://www.nasa.gov/wp-content/uploads/static/history/SP-4408pt1.pdf) and [The Soviet Reach for the Moon](https://www.lpi.usra.edu/publications/books/sovietReach/index.pdf) — historical N1 test-flight outcomes and unflown L3 architecture.
- [ESA launcher background](https://www.esa.int/articles/about-us/directorates/earth-observation-programmes/launcher) — Soyuz stage architecture and sequence context.
- [Rocket Lab Neutron](https://www.rocketlabusa.com/launch/neutron/) — announced design only; no flight telemetry exists for the unflown vehicle.
- [SpaceX Starship Flight 15](https://www.spacex.com/launches/starship-flight-15/) — official mission timeline for the integrated Starship system and Ship phase reference.

## Important modelling limits

- Event timestamps from a specific mission are tied to that mission and source. They are not silently copied to every vehicle in a family.
- When no event timing is public, the profile is state/altitude driven and only the documented event order is used.
- The Starship Ship-only test configuration does not contain a simulated Super Heavy booster. Its dedicated bellyflop controller remains separate from the generic event runner; integrated booster events are not falsely executed on the solo Ship body.
- Falcon Heavy's side-booster and centre-core recoveries are separate selectable missions.
- Electron's experimental recovery is parachute-based, not a powered landing.
- New Shepard has a dedicated vertical booster recovery profile and a separate capsule parachute return profile.
- Saturn V is expendable: it has no booster landing, bellyflop, grid-fin or capsule parachute guidance.
- Stage mass jettison is enabled only when the selected stage has complete sourced dry-mass and propellant data. Other vehicles retain explicitly marked gameplay mass tuning until their stage mass tables are verified.

## Runtime data dictionary

- `variant_profiles`: exact vehicle variant + flight type to sequence template, stage sequence, recovery-capable stages and target altitude.
- `templates`: reference mission, evidence class, source URLs, event sequence, maneuvers, telemetry samples, stage transitions and mass checkpoints.
- `telemetry_samples`: measured or published checkpoints with SI units and the source field semantics retained.
- `mass_checkpoints`: actual mass checkpoints; stage mass, interstage mass and residual propellant are kept separate.
- `stage_transitions`: stage order, elapsed-time gate, altitude gate when published, ignition time and separation mass reference.

See [the complete profile matrix](PROFILE_MATRIX.md), [Apollo 11 telemetry dossier](APOLLO_11_AS506_TELEMETRY.md), [Falcon 9 recovery profile](FALCON_9_RECOVERY.md), [Electron recovery and Photon](ELECTRON_RECOVERY.md), [New Shepard booster/capsule profiles](NEW_SHEPARD.md), and [family guidance behaviour matrix](FAMILY_GUIDANCE_BEHAVIOURS.md).
