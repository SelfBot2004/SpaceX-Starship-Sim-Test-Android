# Falcon 9 Full Thrust / v1.2 — variant research baseline

- **Variant ID:** `falcon9_full_thrust`
- **Family:** falcon-9
- **Evidence/status class:** `flown_historical`
- **Overall height:** 70 m
- **Maximum diameter:** 3.66 m
- **Published launch mass:** 549000 kg
- **Primary-stage engine count:** 9
- **Primary-stage total thrust:** 6975000 N
- **Runtime research source:** [SelfBot2004/Rocket-launch-game-research-data](https://github.com/SelfBot2004/Rocket-launch-game-research-data)
- **Source folder:** [requested_vehicles/falcon-9](https://github.com/SelfBot2004/Rocket-launch-game-research-data/tree/main/requested_vehicles/falcon-9)

## Variant-specific configuration

Densified propellant and landing hardware.

## Stage and module data

Masses and thrust are only shown where the research catalogue contains a value. “Unknown” means no value has been established for this exact configuration in the current data baseline.

| Stage/module | Engine | Count | Thrust/engine (N) | Propellant | Wet mass (kg) | Dry mass (kg) | Usable propellant (kg) | Landing guidance | Stage guidance modes |
|---|---|---:|---:|---|---:|---:|---:|---|---|
| first_stage | Merlin 1D falcon9_full_thrust | 9 | 775000 | LOX/RP-1 | unknown | unknown | unknown | YES | ASCENT_GUIDANCE, STAGING, BOOSTBACK, ENTRY_GUIDANCE, LANDING_BURN |
| second_stage | Merlin Vacuum | 1 | 981000 | LOX/RP-1 | unknown | unknown | unknown | NO | UPPER_STAGE_BURN, ORBITAL_INSERTION |

## Mission profiles and compatible autopilots

| Flight type | Trajectory | Mission class | Compatible autopilots |
|---|---|---|---|
| ORBITAL_INSERTION | ORBITAL | ASCENT | ASCENT_AND_STAGING, ORBITAL_INSERTION |
| BOOSTER_RECOVERY | SUBORBITAL | RECOVERY | ASCENT_AND_STAGING, BOOSTER_RECOVERY |

## Simulation tuning and evidence

- Evidence class: `GAME_TUNED_OR_UNKNOWN`
- Runtime dry-mass proxy: 98820 kg
- Runtime propellant proxy: 450180 kg
- Runtime specific impulse: unknown s
- Tuning note: Mass split is a temporary gameplay proxy, not a published property.

Runtime fallback values are gameplay parameters only. They must not be cited as published engineering values. Stage separation must not discard mass unless a sourced stage mass and residual-propellant model are available.

## Detailed source research

- [Technical dossier](https://github.com/SelfBot2004/Rocket-launch-game-research-data/blob/main/requested_vehicles/falcon-9/technical_dossier.md)
- [Variant comparison](https://github.com/SelfBot2004/Rocket-launch-game-research-data/blob/main/requested_vehicles/falcon-9/variant_comparison.md)
- [Variant specifications](https://github.com/SelfBot2004/Rocket-launch-game-research-data/blob/main/requested_vehicles/falcon-9/variant_specifications.md)
- [Deep technical research](https://github.com/SelfBot2004/Rocket-launch-game-research-data/blob/main/requested_vehicles/falcon-9/deep_technical_research.md)

## Known research gaps

- stage wet/dry mass
- usable propellant
- engine Isp and thrust maps
- mixture ratio and throttle envelope
- detailed flight guidance and telemetry

## Accuracy constraints

- This file describes only `falcon9_full_thrust`; do not substitute data from another revision.
- Preserve source conditions for thrust, Isp, payload capacity, launch mass and dimensions.
- Keep sea-level and vacuum engine ratings separate.
- Keep optional stages and spacecraft buses distinct from standard stages.
- Proposed and announced configurations must remain clearly labelled and must not inherit operational performance.
- Unknown values remain null in runtime JSON until a source supports a value.
