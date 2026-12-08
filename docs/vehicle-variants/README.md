# Vehicle variant research baseline index

This directory contains one baseline record for every non-Starship vehicle variant currently selectable in the simulator. The records are generated from the machine-readable runtime catalogue and link back to the detailed research repository. They are integration baselines, not a claim that every vehicle is fully validated against flight telemetry.

## Data rules

- Every variant has its own stable ID, stage/module roster, mission list, autopilot profile and research provenance.
- Variant-specific engine marks, counts, thrust, propellant, geometry and development status must not be silently inherited from another block.
- Stage landing guidance is enabled only on a stage whose configuration explicitly supports it; upper stages, expendable stages and payload spacecraft do not inherit booster landing controls.
- Capsule parachute and abort functions are separate from powered booster recovery.
- Unknown public values remain null. Runtime fallback values are game-tuned and are not represented as published specifications.
- Future or proposed configurations are labelled as such and must not be presented as flown hardware.

## Variant records

### saturn

- [Saturn I Block I](./saturn/saturn_i_block_i.md) — `saturn_i_block_i` · flown_historical
- [Saturn I Block II](./saturn/saturn_i_block_ii.md) — `saturn_i_block_ii` · flown_historical
- [Saturn IB](./saturn/saturn_ib.md) — `saturn_ib` · flown_historical
- [Saturn V Apollo](./saturn/saturn_v_apollo.md) — `saturn_v_apollo` · flown_historical

### falcon-9

- [Falcon 9 v1.0](./falcon-9/falcon9_v1_0.md) — `falcon9_v1_0` · flown_historical
- [Falcon 9 v1.1](./falcon-9/falcon9_v1_1.md) — `falcon9_v1_1` · flown_historical
- [Falcon 9 Full Thrust / v1.2](./falcon-9/falcon9_full_thrust.md) — `falcon9_full_thrust` · flown_historical
- [Falcon 9 Block 3](./falcon-9/falcon9_block3.md) — `falcon9_block3` · flown_historical
- [Falcon 9 Block 4](./falcon-9/falcon9_block4.md) — `falcon9_block4` · flown_historical
- [Falcon 9 Block 5](./falcon-9/falcon9_block5.md) — `falcon9_block5` · flown_operational_reference

### falcon-heavy

- [Falcon Heavy 2018 Demonstration](./falcon-heavy/falcon_heavy_demo_2018.md) — `falcon_heavy_demo_2018` · flown_historical
- [Falcon Heavy Block 5-derived](./falcon-heavy/falcon_heavy_block5.md) — `falcon_heavy_block5` · flown_operational_reference

### titan-ii

- [Titan II Missile](./titan-ii/titan_ii_missile.md) — `titan_ii_missile` · flown_historical
- [Titan II GLV / Gemini](./titan-ii/titan_ii_glv.md) — `titan_ii_glv` · flown_historical

### soyuz

- [Soyuz-U](./soyuz/soyuz_u.md) — `soyuz_u` · flown_historical
- [Soyuz-U2](./soyuz/soyuz_u2.md) — `soyuz_u2` · flown_historical
- [Soyuz-FG](./soyuz/soyuz_fg.md) — `soyuz_fg` · flown_historical
- [Soyuz-2.1a](./soyuz/soyuz_2_1a.md) — `soyuz_2_1a` · flown_operational_reference
- [Soyuz-2.1b](./soyuz/soyuz_2_1b.md) — `soyuz_2_1b` · flown_operational_reference
- [Soyuz-2.1v](./soyuz/soyuz_2_1v.md) — `soyuz_2_1v` · flown_historical
- [Soyuz-ST-A](./soyuz/soyuz_st_a.md) — `soyuz_st_a` · flown_historical
- [Soyuz-ST-B](./soyuz/soyuz_st_b.md) — `soyuz_st_b` · flown_historical

### n1

- [N1 flight article 3L](./n1/n1_3l.md) — `n1_3l` · flown_test_article
- [N1 flight article 5L](./n1/n1_5l.md) — `n1_5l` · flown_test_article
- [N1 flight article 6L](./n1/n1_6l.md) — `n1_6l` · flown_test_article
- [N1 flight article 7L](./n1/n1_7l.md) — `n1_7l` · flown_test_article
- [N1-L3 planned lunar stack](./n1/n1_l3_planned.md) — `n1_l3_planned` · planned_unflown
- [N1F proposed upgraded launcher](./n1/n1f_proposed.md) — `n1f_proposed` · proposed_unflown

### new-glenn

- [New Glenn 7x2](./new-glenn/new_glenn_7x2.md) — `new_glenn_7x2` · flown_reference_configuration
- [New Glenn announced 9x4](./new-glenn/new_glenn_9x4.md) — `new_glenn_9x4` · announced_future_configuration

### new-shepard

- [New Shepard early development/test](./new-shepard/new_shepard_development.md) — `new_shepard_development` · flown_historical
- [New Shepard crew system](./new-shepard/new_shepard_crew.md) — `new_shepard_crew` · flown_operational_reference
- [New Shepard payload system](./new-shepard/new_shepard_payload.md) — `new_shepard_payload` · flown_operational_reference

### neutron

- [Neutron Revision A 2021](./neutron/neutron_revision_a_2021.md) — `neutron_revision_a_2021` · historical_concept
- [Neutron Revision B 2022](./neutron/neutron_revision_b_2022.md) — `neutron_revision_b_2022` · development_concept
- [Neutron Revision C 2025 PUG](./neutron/neutron_revision_c_2025.md) — `neutron_revision_c_2025` · development_design_not_flight_validated

### electron

- [Electron standard orbital](./electron/electron_standard.md) — `electron_standard` · flown_operational_reference
- [Electron with Kick Stage](./electron/electron_kick_stage.md) — `electron_kick_stage` · flown_operational_reference
- [Electron with Photon spacecraft](./electron/electron_photon.md) — `electron_photon` · flown_operational_reference
- [Electron selected recovery mission](./electron/electron_recovery.md) — `electron_recovery` · flown_historical
- [HASTE suborbital derivative](./electron/haste.md) — `haste` · flown_operational_reference

## Primary research repository

[ Asterion rocket research master index ](https://github.com/SelfBot2004/Rocket-launch-game-research-data/blob/main/RESEARCH_MASTER_INDEX.md)

[ Research completeness matrix ](https://github.com/SelfBot2004/Rocket-launch-game-research-data/blob/main/engineering/RESEARCH_COMPLETENESS_MATRIX.md)

[ Normalized data contract ](https://github.com/SelfBot2004/Rocket-launch-game-research-data/blob/main/engineering/data-contract.md)

