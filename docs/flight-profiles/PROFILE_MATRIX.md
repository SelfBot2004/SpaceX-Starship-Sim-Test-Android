# Variant-bound flight profile matrix

Each row is a distinct selectable vehicle-variant and mission-type pairing. Shared templates describe common procedures; stage roster, hardware, autopilot eligibility and evidence status remain attached to the exact variant. A template is never permission to copy another variant's performance data.

| Vehicle variant | Flight type | Sequence template | Evidence class | Reference mission |
|---|---|---|---|---|
| saturn_i_block_i | ORBITAL_INSERTION | SATURN_GENERIC | FLIGHT_MANUAL_PROCEDURE_ONLY | Family procedure |
| saturn_i_block_ii | ORBITAL_INSERTION | SATURN_GENERIC | FLIGHT_MANUAL_PROCEDURE_ONLY | Family procedure |
| saturn_ib | ORBITAL_INSERTION | SATURN_GENERIC | FLIGHT_MANUAL_PROCEDURE_ONLY | Family procedure |
| saturn_v_apollo | ORBITAL_INSERTION | SATURN_V_APOLLO11 | NASA_FLIGHT_TELEMETRY_AND_PRESS_KIT | Apollo 11 / AS-506 |
| saturn_v_apollo | LUNAR_INJECTION | SATURN_V_APOLLO11 | NASA_FLIGHT_TELEMETRY_AND_PRESS_KIT | Apollo 11 / AS-506 |
| falcon9_v1_0 | ORBITAL_INSERTION | FALCON9_LEO | OFFICIAL_SAMPLE_MISSION_TIMELINE | SpaceX Falcon 9 sample LEO mission |
| falcon9_v1_1 | ORBITAL_INSERTION | FALCON9_LEO | OFFICIAL_SAMPLE_MISSION_TIMELINE | SpaceX Falcon 9 sample LEO mission |
| falcon9_v1_1 | BOOSTER_RECOVERY_TEST | FALCON9_EARLY_RECOVERY_TEST | HISTORICAL_TEST_SEQUENCE_NO_UNIVERSAL_TIMESTAMPS | Falcon 9 v1.1 early controlled-descent/recovery test programme |
| falcon9_full_thrust | ORBITAL_INSERTION | FALCON9_LEO | OFFICIAL_SAMPLE_MISSION_TIMELINE | SpaceX Falcon 9 sample LEO mission |
| falcon9_full_thrust | BOOSTER_RECOVERY | FALCON9_PRE_BLOCK5_RECOVERY | FAMILY_SEQUENCE_ONLY_NO_VARIANT_SPECIFIC_TELEMETRY | Falcon 9 Full Thrust / Block 3 / Block 4 recovery procedure family |
| falcon9_block3 | ORBITAL_INSERTION | FALCON9_LEO | OFFICIAL_SAMPLE_MISSION_TIMELINE | SpaceX Falcon 9 sample LEO mission |
| falcon9_block3 | BOOSTER_RECOVERY | FALCON9_PRE_BLOCK5_RECOVERY | FAMILY_SEQUENCE_ONLY_NO_VARIANT_SPECIFIC_TELEMETRY | Falcon 9 Full Thrust / Block 3 / Block 4 recovery procedure family |
| falcon9_block4 | ORBITAL_INSERTION | FALCON9_LEO | OFFICIAL_SAMPLE_MISSION_TIMELINE | SpaceX Falcon 9 sample LEO mission |
| falcon9_block4 | BOOSTER_RECOVERY | FALCON9_PRE_BLOCK5_RECOVERY | FAMILY_SEQUENCE_ONLY_NO_VARIANT_SPECIFIC_TELEMETRY | Falcon 9 Full Thrust / Block 3 / Block 4 recovery procedure family |
| falcon9_block5 | ORBITAL_INSERTION | FALCON9_LEO | OFFICIAL_SAMPLE_MISSION_TIMELINE | SpaceX Falcon 9 sample LEO mission |
| falcon9_block5 | BOOSTER_RECOVERY | FALCON9_RECOVERY | OFFICIAL_SAMPLE_SEQUENCE_AND_MISSION_TIMELINE | Falcon 9 recovery sequence and Twilight mission |
| falcon9_block5 | EXPENDABLE_ORBITAL | FALCON9_LEO | OFFICIAL_SAMPLE_MISSION_TIMELINE | SpaceX Falcon 9 sample LEO mission |
| falcon_heavy_demo_2018 | ORBITAL_INSERTION | FALCON_HEAVY | OFFICIAL_SEQUENCE_DIAGRAM | Family procedure |
| falcon_heavy_demo_2018 | SIDE_BOOSTER_RECOVERY | FALCON_HEAVY | OFFICIAL_SEQUENCE_DIAGRAM | Family procedure |
| falcon_heavy_block5 | ORBITAL_INSERTION | FALCON_HEAVY | OFFICIAL_SEQUENCE_DIAGRAM | Family procedure |
| falcon_heavy_block5 | SIDE_BOOSTER_RECOVERY | FALCON_HEAVY | OFFICIAL_SEQUENCE_DIAGRAM | Family procedure |
| falcon_heavy_block5 | CENTRE_CORE_RECOVERY | FALCON_HEAVY | OFFICIAL_SEQUENCE_DIAGRAM | Family procedure |
| falcon_heavy_block5 | FULLY_EXPENDABLE | FALCON_HEAVY | OFFICIAL_SEQUENCE_DIAGRAM | Family procedure |
| titan_ii_missile | BALLISTIC_TEST | TITAN_BALLISTIC | HISTORICAL_BALLISTIC_PROCEDURE | Family procedure |
| titan_ii_glv | CREWED_ORBITAL_INSERTION | GEMINI_TITAN | NASA_HISTORICAL_MISSION_SUMMARIES | Gemini I orbital and Gemini II suborbital flights |
| soyuz_u | ORBITAL_INSERTION | SOYUZ_ORBITAL | FAMILY_ARCHITECTURE_PROCEDURE | Family procedure |
| soyuz_u2 | ORBITAL_INSERTION | SOYUZ_ORBITAL | FAMILY_ARCHITECTURE_PROCEDURE | Family procedure |
| soyuz_fg | CREWED_ORBITAL_INSERTION | SOYUZ_ORBITAL | FAMILY_ARCHITECTURE_PROCEDURE | Family procedure |
| soyuz_2_1a | ORBITAL_INSERTION | SOYUZ_ORBITAL | FAMILY_ARCHITECTURE_PROCEDURE | Family procedure |
| soyuz_2_1a | FREGAT_TRANSFER | SOYUZ_ORBITAL | FAMILY_ARCHITECTURE_PROCEDURE | Family procedure |
| soyuz_2_1b | ORBITAL_INSERTION | SOYUZ_ORBITAL | FAMILY_ARCHITECTURE_PROCEDURE | Family procedure |
| soyuz_2_1b | FREGAT_TRANSFER | SOYUZ_ORBITAL | FAMILY_ARCHITECTURE_PROCEDURE | Family procedure |
| soyuz_2_1v | ORBITAL_INSERTION | SOYUZ_ORBITAL | FAMILY_ARCHITECTURE_PROCEDURE | Family procedure |
| soyuz_st_a | ORBITAL_INSERTION | SOYUZ_ORBITAL | FAMILY_ARCHITECTURE_PROCEDURE | Family procedure |
| soyuz_st_a | FREGAT_TRANSFER | SOYUZ_ORBITAL | FAMILY_ARCHITECTURE_PROCEDURE | Family procedure |
| soyuz_st_b | ORBITAL_INSERTION | SOYUZ_ORBITAL | FAMILY_ARCHITECTURE_PROCEDURE | Family procedure |
| soyuz_st_b | FREGAT_TRANSFER | SOYUZ_ORBITAL | FAMILY_ARCHITECTURE_PROCEDURE | Family procedure |
| n1_l3_planned | LUNAR_INJECTION | N1_L3 | UNFLOWN_L3_DESIGN | Family procedure |
| n1f_proposed | ORBITAL_INSERTION | N1F_DESIGN_ORBITAL | PROPOSED_UNFLOWN_DESIGN | Family procedure |
| n1f_proposed | LUNAR_INJECTION | N1F_DESIGN_LUNAR | PROPOSED_UNFLOWN_LUNAR_DESIGN | Family procedure |
| new_glenn_7x2 | ORBITAL_INSERTION | NEW_GLENN | OFFICIAL_MISSION_PROFILE_DESCRIPTION | Family procedure |
| new_glenn_7x2 | BOOSTER_RECOVERY | NEW_GLENN | OFFICIAL_MISSION_PROFILE_DESCRIPTION | Family procedure |
| new_glenn_9x4 | ORBITAL_INSERTION | NEW_GLENN_ANNOUNCED | ANNOUNCED_CONFIGURATION_NOT_FLOWN | Family procedure |
| new_glenn_9x4 | BOOSTER_RECOVERY_DESIGN | NEW_GLENN_ANNOUNCED | ANNOUNCED_CONFIGURATION_NOT_FLOWN | Family procedure |
| new_shepard_development | SUBORBITAL_TEST | NEW_SHEPARD | OFFICIAL_EXPERIENCE_TIMELINE | Blue Origin New Shepard Flight Experience profile |
| new_shepard_development | CAPSULE_ABORT_TEST | NEW_SHEPARD_ABORT | ABORT_PROCEDURE_ONLY | Family procedure |
| new_shepard_crew | CREWED_SUBORBITAL | NEW_SHEPARD | OFFICIAL_EXPERIENCE_TIMELINE | Blue Origin New Shepard Flight Experience profile |
| new_shepard_crew | CAPSULE_ABORT_TEST | NEW_SHEPARD_ABORT | ABORT_PROCEDURE_ONLY | Family procedure |
| new_shepard_payload | PAYLOAD_SUBORBITAL | NEW_SHEPARD | OFFICIAL_EXPERIENCE_TIMELINE | Blue Origin New Shepard Flight Experience profile |
| new_shepard_payload | CAPSULE_ABORT_TEST | NEW_SHEPARD_ABORT | ABORT_PROCEDURE_ONLY | Family procedure |
| neutron_revision_a_2021 | ORBITAL_DESIGN_TARGET | NEUTRON_DESIGN | ANNOUNCED_DESIGN_NOT_FLOWN | Family procedure |
| neutron_revision_b_2022 | ORBITAL_DESIGN_TARGET | NEUTRON_DESIGN | ANNOUNCED_DESIGN_NOT_FLOWN | Family procedure |
| neutron_revision_c_2025 | ORBITAL_REUSABLE_TARGET | NEUTRON_DESIGN | ANNOUNCED_DESIGN_NOT_FLOWN | Family procedure |
| neutron_revision_c_2025 | ORBITAL_EXPENDABLE_TARGET | NEUTRON_DESIGN | ANNOUNCED_DESIGN_NOT_FLOWN | Family procedure |
| electron_standard | ORBITAL_INSERTION | ELECTRON_STANDARD | OFFICIAL_EXAMPLE_PROFILE | Electron Payload User Guide v8 example LEO mission |
| electron_kick_stage | ORBITAL_INSERTION | ELECTRON_KICK | OFFICIAL_EXAMPLE_AND_UPPER_STAGE_DESCRIPTION | Electron User Guide example with optional Curie Kick Stage |
| electron_kick_stage | MULTI_PLANE_DEPLOYMENT | ELECTRON_KICK | OFFICIAL_EXAMPLE_AND_UPPER_STAGE_DESCRIPTION | Electron User Guide example with optional Curie Kick Stage |
| electron_photon | ORBITAL_INSERTION | ELECTRON_PHOTON | OFFICIAL_VEHICLE_AND_SPACECRAFT_ARCHITECTURE | Electron with Photon spacecraft bus |
| electron_photon | HOSTED_PAYLOAD | ELECTRON_PHOTON | OFFICIAL_VEHICLE_AND_SPACECRAFT_ARCHITECTURE | Electron with Photon spacecraft bus |
| electron_photon | INTERPLANETARY_SPACECRAFT | ELECTRON_PHOTON | OFFICIAL_VEHICLE_AND_SPACECRAFT_ARCHITECTURE | Electron with Photon spacecraft bus |
| electron_recovery | ORBITAL_INSERTION | ELECTRON_STANDARD | OFFICIAL_EXAMPLE_PROFILE | Electron Payload User Guide v8 example LEO mission |
| electron_recovery | EXPERIMENTAL_BOOSTER_RECOVERY | ELECTRON_RECOVERY | OFFICIAL_MISSION_TIMELINE | Rocket Lab There And Back Again recovery mission |
| haste | HYPERSONIC_SUBORBITAL_TEST | HASTE | FAMILY_PROCEDURE_ONLY | Family procedure |
| new_shepard_development | BOOSTER_RECOVERY | NEW_SHEPARD_BOOSTER_RECOVERY | OFFICIAL_VEHICLE_PROCEDURE_WITH_UNTIMED_PHASES | New Shepard reusable booster return procedure |
| new_shepard_crew | BOOSTER_RECOVERY | NEW_SHEPARD_BOOSTER_RECOVERY | OFFICIAL_VEHICLE_PROCEDURE_WITH_UNTIMED_PHASES | New Shepard reusable booster return procedure |
| new_shepard_payload | BOOSTER_RECOVERY | NEW_SHEPARD_BOOSTER_RECOVERY | OFFICIAL_VEHICLE_PROCEDURE_WITH_UNTIMED_PHASES | New Shepard reusable booster return procedure |
| starship_v3_solo_bellyflop_test | STARSHIP_HOP | STARSHIP_HOP | OFFICIAL_PROCEDURE_PLUS_SIM_CALIBRATION | Family procedure |
| starship_v3_solo_bellyflop_test | ORBITAL_INSERTION | STARSHIP_SHIP_ORBITAL | OFFICIAL_MISSION_TIMELINE_WITH_RELATIVE_TIME_ORIGIN | Starship Flight 15 — Ship phase only |
| n1_3l | HISTORICAL_TEST_FLIGHT | N1_HISTORICAL | HISTORICAL_FLIGHT_HISTORY_NO_SUCCESSFUL_ORBITAL_TELEMETRY | Family procedure |
| n1_5l | HISTORICAL_TEST_FLIGHT | N1_HISTORICAL | HISTORICAL_FLIGHT_HISTORY_NO_SUCCESSFUL_ORBITAL_TELEMETRY | Family procedure |
| n1_6l | HISTORICAL_TEST_FLIGHT | N1_HISTORICAL | HISTORICAL_FLIGHT_HISTORY_NO_SUCCESSFUL_ORBITAL_TELEMETRY | Family procedure |
| n1_7l | HISTORICAL_TEST_FLIGHT | N1_HISTORICAL | HISTORICAL_FLIGHT_HISTORY_NO_SUCCESSFUL_ORBITAL_TELEMETRY | Family procedure |
