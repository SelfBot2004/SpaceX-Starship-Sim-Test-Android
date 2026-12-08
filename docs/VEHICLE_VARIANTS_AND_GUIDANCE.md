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
