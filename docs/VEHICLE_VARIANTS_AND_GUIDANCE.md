# Variant-specific rocket research and guidance

The Asterion variant catalogue contains 41 individually identified configurations. Each variant has its own stage roster, engine marks/counts, dimensions, published mass where available, mission types, autopilot modes, recovery eligibility, research provenance, variant notes and known data gaps.

- `saturn_i_block_i` — Saturn I Block I (flown_historical)
- `saturn_i_block_ii` — Saturn I Block II (flown_historical)
- `saturn_ib` — Saturn IB (flown_historical)
- `saturn_v_apollo` — Saturn V Apollo (flown_historical)
- `falcon9_v1_0` — Falcon 9 v1.0 (flown_historical)
- `falcon9_v1_1` — Falcon 9 v1.1 (flown_historical)
- `falcon9_full_thrust` — Falcon 9 Full Thrust / v1.2 (flown_historical)
- `falcon9_block3` — Falcon 9 Block 3 (flown_historical)
- `falcon9_block4` — Falcon 9 Block 4 (flown_historical)
- `falcon9_block5` — Falcon 9 Block 5 (flown_operational_reference)
- `falcon_heavy_demo_2018` — Falcon Heavy 2018 Demonstration (flown_historical)
- `falcon_heavy_block5` — Falcon Heavy Block 5-derived (flown_operational_reference)
- `titan_ii_missile` — Titan II Missile (flown_historical)
- `titan_ii_glv` — Titan II GLV / Gemini (flown_historical)
- `soyuz_u` — Soyuz-U (flown_historical)
- `soyuz_u2` — Soyuz-U2 (flown_historical)
- `soyuz_fg` — Soyuz-FG (flown_historical)
- `soyuz_2_1a` — Soyuz-2.1a (flown_operational_reference)
- `soyuz_2_1b` — Soyuz-2.1b (flown_operational_reference)
- `soyuz_2_1v` — Soyuz-2.1v (flown_historical)
- `soyuz_st_a` — Soyuz-ST-A (flown_historical)
- `soyuz_st_b` — Soyuz-ST-B (flown_historical)
- `n1_3l` — N1 flight article 3L (flown_test_article)
- `n1_5l` — N1 flight article 5L (flown_test_article)
- `n1_6l` — N1 flight article 6L (flown_test_article)
- `n1_7l` — N1 flight article 7L (flown_test_article)
- `n1_l3_planned` — N1-L3 planned lunar stack (planned_unflown)
- `n1f_proposed` — N1F proposed upgraded launcher (proposed_unflown)
- `new_glenn_7x2` — New Glenn 7x2 (flown_reference_configuration)
- `new_glenn_9x4` — New Glenn announced 9x4 (announced_future_configuration)
- `new_shepard_development` — New Shepard early development/test (flown_historical)
- `new_shepard_crew` — New Shepard crew system (flown_operational_reference)
- `new_shepard_payload` — New Shepard payload system (flown_operational_reference)
- `neutron_revision_a_2021` — Neutron Revision A 2021 (historical_concept)
- `neutron_revision_b_2022` — Neutron Revision B 2022 (development_concept)
- `neutron_revision_c_2025` — Neutron Revision C 2025 PUG (development_design_not_flight_validated)
- `electron_standard` — Electron standard orbital (flown_operational_reference)
- `electron_kick_stage` — Electron with Kick Stage (flown_operational_reference)
- `electron_photon` — Electron with Photon spacecraft (flown_operational_reference)
- `electron_recovery` — Electron selected recovery mission (flown_historical)
- `haste` — HASTE suborbital derivative (flown_operational_reference)

Full family-level technical dossiers, comparison tables, variant registers and deep research remain in [Rocket-launch-game-research-data](https://github.com/SelfBot2004/Rocket-launch-game-research-data/tree/main/requested_vehicles).

## Guidance policy

Landing guidance is enabled only for a stage explicitly marked recoverable and only for a compatible recovery mission. Expendable upper stages have orbital/upper-stage guidance, not landing guidance. New Shepard's capsule parachute controller is separate from its booster powered-landing controller. Titan II missile ballistic guidance is not orbital guidance. HASTE and New Shepard are suborbital; orbital insertion is not offered. N1 flight articles, N1-L3 and N1F remain separate flown/planned/proposed configurations.

Unknown stage mass, usable propellant, Isp, mixture ratio and control laws remain unknown. The runtime mass split is game-tuned only and must never be described as a published specification.


## Individual variant research files

- [Saturn I Block I](vehicle-variants/saturn/saturn_i_block_i.md) — `saturn_i_block_i` (flown_historical)
- [Saturn I Block II](vehicle-variants/saturn/saturn_i_block_ii.md) — `saturn_i_block_ii` (flown_historical)
- [Saturn IB](vehicle-variants/saturn/saturn_ib.md) — `saturn_ib` (flown_historical)
- [Saturn V Apollo](vehicle-variants/saturn/saturn_v_apollo.md) — `saturn_v_apollo` (flown_historical)
- [Falcon 9 v1.0](vehicle-variants/falcon-9/falcon9_v1_0.md) — `falcon9_v1_0` (flown_historical)
- [Falcon 9 v1.1](vehicle-variants/falcon-9/falcon9_v1_1.md) — `falcon9_v1_1` (flown_historical)
- [Falcon 9 Full Thrust / v1.2](vehicle-variants/falcon-9/falcon9_full_thrust.md) — `falcon9_full_thrust` (flown_historical)
- [Falcon 9 Block 3](vehicle-variants/falcon-9/falcon9_block3.md) — `falcon9_block3` (flown_historical)
- [Falcon 9 Block 4](vehicle-variants/falcon-9/falcon9_block4.md) — `falcon9_block4` (flown_historical)
- [Falcon 9 Block 5](vehicle-variants/falcon-9/falcon9_block5.md) — `falcon9_block5` (flown_operational_reference)
- [Falcon Heavy 2018 Demonstration](vehicle-variants/falcon-heavy/falcon_heavy_demo_2018.md) — `falcon_heavy_demo_2018` (flown_historical)
- [Falcon Heavy Block 5-derived](vehicle-variants/falcon-heavy/falcon_heavy_block5.md) — `falcon_heavy_block5` (flown_operational_reference)
- [Titan II Missile](vehicle-variants/titan-ii/titan_ii_missile.md) — `titan_ii_missile` (flown_historical)
- [Titan II GLV / Gemini](vehicle-variants/titan-ii/titan_ii_glv.md) — `titan_ii_glv` (flown_historical)
- [Soyuz-U](vehicle-variants/soyuz/soyuz_u.md) — `soyuz_u` (flown_historical)
- [Soyuz-U2](vehicle-variants/soyuz/soyuz_u2.md) — `soyuz_u2` (flown_historical)
- [Soyuz-FG](vehicle-variants/soyuz/soyuz_fg.md) — `soyuz_fg` (flown_historical)
- [Soyuz-2.1a](vehicle-variants/soyuz/soyuz_2_1a.md) — `soyuz_2_1a` (flown_operational_reference)
- [Soyuz-2.1b](vehicle-variants/soyuz/soyuz_2_1b.md) — `soyuz_2_1b` (flown_operational_reference)
- [Soyuz-2.1v](vehicle-variants/soyuz/soyuz_2_1v.md) — `soyuz_2_1v` (flown_historical)
- [Soyuz-ST-A](vehicle-variants/soyuz/soyuz_st_a.md) — `soyuz_st_a` (flown_historical)
- [Soyuz-ST-B](vehicle-variants/soyuz/soyuz_st_b.md) — `soyuz_st_b` (flown_historical)
- [N1 flight article 3L](vehicle-variants/n1/n1_3l.md) — `n1_3l` (flown_test_article)
- [N1 flight article 5L](vehicle-variants/n1/n1_5l.md) — `n1_5l` (flown_test_article)
- [N1 flight article 6L](vehicle-variants/n1/n1_6l.md) — `n1_6l` (flown_test_article)
- [N1 flight article 7L](vehicle-variants/n1/n1_7l.md) — `n1_7l` (flown_test_article)
- [N1-L3 planned lunar stack](vehicle-variants/n1/n1_l3_planned.md) — `n1_l3_planned` (planned_unflown)
- [N1F proposed upgraded launcher](vehicle-variants/n1/n1f_proposed.md) — `n1f_proposed` (proposed_unflown)
- [New Glenn 7x2](vehicle-variants/new-glenn/new_glenn_7x2.md) — `new_glenn_7x2` (flown_reference_configuration)
- [New Glenn announced 9x4](vehicle-variants/new-glenn/new_glenn_9x4.md) — `new_glenn_9x4` (announced_future_configuration)
- [New Shepard early development/test](vehicle-variants/new-shepard/new_shepard_development.md) — `new_shepard_development` (flown_historical)
- [New Shepard crew system](vehicle-variants/new-shepard/new_shepard_crew.md) — `new_shepard_crew` (flown_operational_reference)
- [New Shepard payload system](vehicle-variants/new-shepard/new_shepard_payload.md) — `new_shepard_payload` (flown_operational_reference)
- [Neutron Revision A 2021](vehicle-variants/neutron/neutron_revision_a_2021.md) — `neutron_revision_a_2021` (historical_concept)
- [Neutron Revision B 2022](vehicle-variants/neutron/neutron_revision_b_2022.md) — `neutron_revision_b_2022` (development_concept)
- [Neutron Revision C 2025 PUG](vehicle-variants/neutron/neutron_revision_c_2025.md) — `neutron_revision_c_2025` (development_design_not_flight_validated)
- [Electron standard orbital](vehicle-variants/electron/electron_standard.md) — `electron_standard` (flown_operational_reference)
- [Electron with Kick Stage](vehicle-variants/electron/electron_kick_stage.md) — `electron_kick_stage` (flown_operational_reference)
- [Electron with Photon spacecraft](vehicle-variants/electron/electron_photon.md) — `electron_photon` (flown_operational_reference)
- [Electron selected recovery mission](vehicle-variants/electron/electron_recovery.md) — `electron_recovery` (flown_historical)
- [HASTE suborbital derivative](vehicle-variants/electron/haste.md) — `haste` (flown_operational_reference)


## Runtime implementation boundary

- The flight planner loads the selected variant record and filters flight types and autopilot modes against that variant's capability list.
- The active stage engine roster and stage-specific guidance change at the configured stage handoff. A stage marked expendable cannot inherit a recovery controller from another stage.
- Falcon Heavy exposes separate side-booster and centre-core recovery test selections. Soyuz models simultaneous strap-on/core liftoff followed by a central-core continuation stage.
- New Shepard booster powered landing and capsule parachute/abort modes are separate guidance profiles.
- A stage handoff currently changes the active stage configuration and records the separation event. It does **not** yet detach a separate rigidbody or subtract stage dry mass, because verified stage mass properties are not available for every variant.
- Falcon Heavy's cores are represented as separate modules in the configuration and selected recovery profile, but they are not yet three independently simulated rigidbodies.
- New Shepard's capsule is a separate module in the research data; the capsule descent controller is currently a profile on the vehicle body, not a fully detached capsule body.
- Non-Starship vehicle meshes are schematic, generated from overall dimensions and engine counts. Variant-exact stage lengths, tank geometry, interstage profiles, fins and fairings remain a separate visual-asset task.
- Neutron thrust curves remain unknown in the data. The simulator does not fabricate Archimedes thrust; its development configurations are research/design targets until sourced performance is added.

These boundaries are deliberate: unknown real-world mass and propulsion values are not silently invented to make a vehicle appear more accurate than the public research supports.
