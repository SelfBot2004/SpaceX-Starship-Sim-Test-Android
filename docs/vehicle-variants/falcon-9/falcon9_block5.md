# Falcon 9 Block 5 — variant research baseline

- **Variant ID:** `falcon9_block5`
- **Family:** falcon-9
- **Evidence/status class:** `flown_operational_reference`
- **Overall height:** 70 m
- **Maximum diameter:** 3.7 m
- **Published launch mass:** 549054 kg
- **Primary-stage engine count:** 9
- **Primary-stage total thrust:** 7605000 N
- **Runtime research source:** [SelfBot2004/Rocket-launch-game-research-data](https://github.com/SelfBot2004/Rocket-launch-game-research-data)
- **Source folder:** [requested_vehicles/falcon-9](https://github.com/SelfBot2004/Rocket-launch-game-research-data/tree/main/requested_vehicles/falcon-9)

## Variant-specific configuration

Modern structure, TPS, grid fins and legs.

## Stage and module data

| Stage/module | Engine | Count | Base thrust/engine (N) | Sea-level thrust (N) | Vacuum thrust (N) | Sea-level Isp (s) | Vacuum Isp (s) | Wet mass (kg) | Dry mass (kg) | Propellant (kg) | Landing guidance |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|
| first_stage | Merlin 1D+ | 9 | 845000 | — | — | — | — | unknown | unknown | unknown | YES |
| second_stage | Merlin Vacuum | 1 | 981000 | — | — | — | — | unknown | unknown | unknown | NO |

## Mission profiles and compatible autopilots

| Flight type | Trajectory | Mission class | Compatible autopilots | Sequence template | Evidence |
|---|---|---|---|---|---|
| ORBITAL_INSERTION | ORBITAL | ASCENT | ASCENT_AND_STAGING, ORBITAL_INSERTION | FALCON9_LEO | OFFICIAL_SAMPLE_MISSION_TIMELINE |
| BOOSTER_RECOVERY | SUBORBITAL | RECOVERY | ASCENT_AND_STAGING, BOOSTER_RECOVERY | FALCON9_RECOVERY | OFFICIAL_SAMPLE_SEQUENCE_AND_MISSION_TIMELINE |
| EXPENDABLE_ORBITAL | ORBITAL | ASCENT | ASCENT_AND_STAGING, ORBITAL_INSERTION | FALCON9_LEO | OFFICIAL_SAMPLE_MISSION_TIMELINE |

## Sequence and telemetry details

### ORBITAL_INSERTION — FALCON9_LEO

- Evidence: `OFFICIAL_SAMPLE_MISSION_TIMELINE`
- Reference: SpaceX Falcon 9 sample LEO mission
- Altitude target: not published m
- Sequence: T+0s LIFTOFF; T+67s MAX_Q; T+145s MECO; T+148s STAGE_SEPARATION; T+156s SES_1; T+195s FAIRING_SEPARATION; T+514s SECO_1; T+3086s SES_2; T+3090s SECO_2; T+3390s PAYLOAD_SEPARATION
- Sources: [source](https://www.spacex.com/assets/media/falcon-users-guide-2025-05-09.pdf)

### BOOSTER_RECOVERY — FALCON9_RECOVERY

- Evidence: `OFFICIAL_SAMPLE_SEQUENCE_AND_MISSION_TIMELINE`
- Reference: Falcon 9 recovery sequence and Twilight mission
- Altitude target: 80000 m
- Sequence: T+0s LIFTOFF; T+72s MAX_Q; T+135s MECO; T+138s STAGE_SEPARATION; T+142s BOOSTER_FLIP; T+152s BOOSTBACK_START; T+156s SECOND_STAGE_IGNITION; T+176s FAIRING_SEPARATION; T+206s BOOSTBACK_CUTOFF; T+368s ENTRY_BURN_START; T+379s ENTRY_BURN_END; T+436s LANDING_BURN_START; T+454s BOOSTER_LANDING; T+489s SECO_1; T+3086s SECOND_STAGE_RESTART; T+3090s SECO_2; T+3390s PAYLOAD_DEPLOYMENT
- Sources: [source](https://www.spacex.com/assets/media/falcon-users-guide-2025-05-09.pdf), [source](https://www.spacex.com/launches/twilight)

### EXPENDABLE_ORBITAL — FALCON9_LEO

- Evidence: `OFFICIAL_SAMPLE_MISSION_TIMELINE`
- Reference: SpaceX Falcon 9 sample LEO mission
- Altitude target: not published m
- Sequence: T+0s LIFTOFF; T+67s MAX_Q; T+145s MECO; T+148s STAGE_SEPARATION; T+156s SES_1; T+195s FAIRING_SEPARATION; T+514s SECO_1; T+3086s SES_2; T+3090s SECO_2; T+3390s PAYLOAD_SEPARATION
- Sources: [source](https://www.spacex.com/assets/media/falcon-users-guide-2025-05-09.pdf)


## Simulation tuning and evidence

- Evidence class: `GAME_TUNED_OR_UNKNOWN`
- Runtime dry-mass proxy: 98830 kg
- Runtime propellant proxy: 450224 kg
- Runtime specific impulse: unknown s
- Tuning note: Mass split is a temporary gameplay proxy, not a published property.

Runtime fallback values are gameplay parameters only. They must not be cited as published specifications. Unknown values remain null.

## Accuracy constraints

- This file describes only `falcon9_block5`; do not substitute data from another revision.
- Preserve sea-level/vacuum conditions and the original units in source records.
- Keep proposed and announced configurations clearly labelled; do not present them as flown hardware.
- No orbital insertion or landing success is claimed where the historical record does not support it.
- Stage separation mass is separate from dry mass and residual propellant; only fully sourced stage mass data is eligible for jettison accounting.
