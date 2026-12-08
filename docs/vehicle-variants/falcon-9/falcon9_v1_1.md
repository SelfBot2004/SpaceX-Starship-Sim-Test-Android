# Falcon 9 v1.1 — variant research baseline

- **Variant ID:** `falcon9_v1_1`
- **Family:** falcon-9
- **Evidence/status class:** `flown_historical`
- **Overall height:** 68.4 m
- **Maximum diameter:** 3.66 m
- **Published launch mass:** 506000 kg
- **Primary-stage engine count:** 9
- **Primary-stage total thrust:** 5850000 N
- **Runtime research source:** [SelfBot2004/Rocket-launch-game-research-data](https://github.com/SelfBot2004/Rocket-launch-game-research-data)
- **Source folder:** [requested_vehicles/falcon-9](https://github.com/SelfBot2004/Rocket-launch-game-research-data/tree/main/requested_vehicles/falcon-9)

## Variant-specific configuration

Stretched tanks, octaweb, early return tests.

## Stage and module data

| Stage/module | Engine | Count | Base thrust/engine (N) | Sea-level thrust (N) | Vacuum thrust (N) | Sea-level Isp (s) | Vacuum Isp (s) | Wet mass (kg) | Dry mass (kg) | Propellant (kg) | Landing guidance |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|
| first_stage | Merlin 1D | 9 | 650000 | — | — | — | — | unknown | unknown | unknown | YES |
| second_stage | Merlin Vacuum | 1 | 801000 | — | — | — | — | unknown | unknown | unknown | NO |

## Mission profiles and compatible autopilots

| Flight type | Trajectory | Mission class | Compatible autopilots | Sequence template | Evidence |
|---|---|---|---|---|---|
| ORBITAL_INSERTION | ORBITAL | ASCENT | ASCENT_AND_STAGING, ORBITAL_INSERTION | FALCON9_LEO | OFFICIAL_SAMPLE_MISSION_TIMELINE |
| BOOSTER_RECOVERY_TEST | SUBORBITAL | RECOVERY | ASCENT_AND_STAGING, BOOSTER_RECOVERY | FALCON9_EARLY_RECOVERY_TEST | HISTORICAL_TEST_SEQUENCE_NO_UNIVERSAL_TIMESTAMPS |

## Sequence and telemetry details

### ORBITAL_INSERTION — FALCON9_LEO

- Evidence: `OFFICIAL_SAMPLE_MISSION_TIMELINE`
- Reference: SpaceX Falcon 9 sample LEO mission
- Altitude target: not published m
- Sequence: T+0s LIFTOFF; T+67s MAX_Q; T+145s MECO; T+148s STAGE_SEPARATION; T+156s SES_1; T+195s FAIRING_SEPARATION; T+514s SECO_1; T+3086s SES_2; T+3090s SECO_2; T+3390s PAYLOAD_SEPARATION
- Sources: [source](https://www.spacex.com/assets/media/falcon-users-guide-2025-05-09.pdf)

### BOOSTER_RECOVERY_TEST — FALCON9_EARLY_RECOVERY_TEST

- Evidence: `HISTORICAL_TEST_SEQUENCE_NO_UNIVERSAL_TIMESTAMPS`
- Reference: Falcon 9 v1.1 CRS-4 ascent and early booster recovery test
- Altitude target: 80000 m
- Sequence: T+0s LIFTOFF; T+70s MACH_1; T+83s MAX_Q; T+161s MECO; T+164s STAGE_SEPARATION; T+172s SECOND_STAGE_IGNITION; T+212s NOSECONE_JETTISON; T+580s SECO; T+615s DRAGON_SEPARATION; BOOSTER_FLIP; BOOSTBACK_BURN; ENTRY_BURN; GRID_FIN_GUIDANCE; LANDING_BURN; RECOVERY_TEST_RESULT
- Sources: [source](https://www.spacex.com/assets/media/falcon-users-guide-2025-05-09.pdf)


## Simulation tuning and evidence

- Evidence class: `GAME_TUNED_OR_UNKNOWN`
- Runtime dry-mass proxy: 91080 kg
- Runtime propellant proxy: 414920 kg
- Runtime specific impulse: unknown s
- Tuning note: Mass split is a temporary gameplay proxy, not a published property.

Runtime fallback values are gameplay parameters only. They must not be cited as published specifications. Unknown values remain null.

## Accuracy constraints

- This file describes only `falcon9_v1_1`; do not substitute data from another revision.
- Preserve sea-level/vacuum conditions and the original units in source records.
- Keep proposed and announced configurations clearly labelled; do not present them as flown hardware.
- No orbital insertion or landing success is claimed where the historical record does not support it.
- Stage separation mass is separate from dry mass and residual propellant; only fully sourced stage mass data is eligible for jettison accounting.
