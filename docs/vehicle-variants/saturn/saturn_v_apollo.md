# Saturn V Apollo — variant research baseline

- **Variant ID:** `saturn_v_apollo`
- **Family:** saturn
- **Evidence/status class:** `flown_historical`
- **Overall height:** 110.6 m
- **Maximum diameter:** 10.1 m
- **Published launch mass:** 2825000 kg
- **Primary-stage engine count:** 5
- **Primary-stage total thrust:** 34360000 N
- **Runtime research source:** [SelfBot2004/Rocket-launch-game-research-data](https://github.com/SelfBot2004/Rocket-launch-game-research-data)
- **Source folder:** [requested_vehicles/saturn-v](https://github.com/SelfBot2004/Rocket-launch-game-research-data/tree/main/requested_vehicles/saturn-v)

## Variant-specific configuration

S-IC 5 F-1, S-II 5 J-2, S-IVB restartable J-2.

## Stage and module data

Masses and thrust are only shown where the research catalogue contains a value. “Unknown” means no value has been established for this exact configuration in the current data baseline.

| Stage/module | Engine | Count | Thrust/engine (N) | Propellant | Wet mass (kg) | Dry mass (kg) | Usable propellant (kg) | Landing guidance | Stage guidance modes |
|---|---|---:|---:|---|---:|---:|---:|---|---|
| S-IC | F-1 | 5 | 6872000 | LOX/RP-1 | 2245280 | 130641 | 2114639 | NO | ASCENT_GUIDANCE, STAGING |
| S-II | J-2 | 5 | 1030000 | LOX/LH2 | 505750 | 37820 | 467930 | NO | UPPER_STAGE_BURN, ORBITAL_INSERTION |
| S-IVB | J-2 | 1 | 920000 | LOX/LH2 | 118161 | 11340 | 106821 | NO | UPPER_STAGE_BURN, ORBITAL_INSERTION |

## Mission profiles and compatible autopilots

| Flight type | Trajectory | Mission class | Compatible autopilots |
|---|---|---|---|
| ORBITAL_INSERTION | ORBITAL | ASCENT | ASCENT_AND_STAGING, ORBITAL_INSERTION, UPPER_STAGE_RESTART |
| LUNAR_INJECTION | ORBITAL | ASCENT | ASCENT_AND_STAGING, ORBITAL_INSERTION, UPPER_STAGE_RESTART |

## Simulation tuning and evidence

- Evidence class: `PUBLISHED_STAGE_MASS_PLUS_GAME_TUNED_GUIDANCE`
- Runtime dry-mass proxy: 508500 kg
- Runtime propellant proxy: 2316500 kg
- Runtime specific impulse: unknown s
- Tuning note: Stage wet/dry/propellant masses transcribed from the Saturn V Apollo 16 press-kit specification. Engine curves and closed-loop guidance remain game-tuned or unknown.

Runtime fallback values are gameplay parameters only. They must not be cited as published engineering values. Stage separation must not discard mass unless a sourced stage mass and residual-propellant model are available.

## Detailed source research

- [Technical dossier](https://github.com/SelfBot2004/Rocket-launch-game-research-data/blob/main/requested_vehicles/saturn-v/technical_dossier.md)
- [Variant comparison](https://github.com/SelfBot2004/Rocket-launch-game-research-data/blob/main/requested_vehicles/saturn-v/variant_comparison.md)
- [Variant specifications](https://github.com/SelfBot2004/Rocket-launch-game-research-data/blob/main/requested_vehicles/saturn-v/variant_specifications.md)
- [Deep technical research](https://github.com/SelfBot2004/Rocket-launch-game-research-data/blob/main/requested_vehicles/saturn-v/deep_technical_research.md)

## Known research gaps

- stage wet/dry mass
- usable propellant
- engine Isp and thrust maps
- mixture ratio and throttle envelope
- detailed flight guidance and telemetry

## Accuracy constraints

- This file describes only `saturn_v_apollo`; do not substitute data from another revision.
- Preserve source conditions for thrust, Isp, payload capacity, launch mass and dimensions.
- Keep sea-level and vacuum engine ratings separate.
- Keep optional stages and spacecraft buses distinct from standard stages.
- Proposed and announced configurations must remain clearly labelled and must not inherit operational performance.
- Unknown values remain null in runtime JSON until a source supports a value.
