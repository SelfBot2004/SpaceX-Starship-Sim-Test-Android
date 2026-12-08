# Electron with Photon spacecraft — variant research baseline

- **Variant ID:** `electron_photon`
- **Family:** electron
- **Evidence/status class:** `flown_operational_reference`
- **Overall height:** 18 m
- **Maximum diameter:** 1.2 m
- **Published launch mass:** 13000 kg
- **Primary-stage engine count:** 9
- **Primary-stage total thrust:** 189900 N
- **Runtime research source:** [SelfBot2004/Rocket-launch-game-research-data](https://github.com/SelfBot2004/Rocket-launch-game-research-data)
- **Source folder:** [requested_vehicles/electron](https://github.com/SelfBot2004/Rocket-launch-game-research-data/tree/main/requested_vehicles/electron)

## Variant-specific configuration

Photon is a spacecraft bus, not an extra rocket stage.

## Stage and module data

Masses and thrust are only shown where the research catalogue contains a value. “Unknown” means no value has been established for this exact configuration in the current data baseline.

| Stage/module | Engine | Count | Thrust/engine (N) | Propellant | Wet mass (kg) | Dry mass (kg) | Usable propellant (kg) | Landing guidance | Stage guidance modes |
|---|---|---:|---:|---|---:|---:|---:|---|---|
| first_stage | Rutherford sea-level | 9 | 21100 | LOX/RP-1 | unknown | unknown | unknown | NO | ASCENT_GUIDANCE, STAGING |
| second_stage | Rutherford Vacuum | 1 | 25800 | LOX/RP-1 | unknown | unknown | unknown | NO | UPPER_STAGE_BURN, ORBITAL_INSERTION |
| photon_spacecraft | spacecraft_bus | — | unknown | — | unknown | unknown | unknown | NO | none |

## Mission profiles and compatible autopilots

| Flight type | Trajectory | Mission class | Compatible autopilots |
|---|---|---|---|
| ORBITAL_INSERTION | ORBITAL | ASCENT | ASCENT_AND_STAGING, ORBITAL_INSERTION, PHOTON_SPACECRAFT_OPERATIONS |
| HOSTED_PAYLOAD | ORBITAL | ASCENT | ASCENT_AND_STAGING, ORBITAL_INSERTION, PHOTON_SPACECRAFT_OPERATIONS |
| INTERPLANETARY_SPACECRAFT | ORBITAL | ASCENT | ASCENT_AND_STAGING, ORBITAL_INSERTION, PHOTON_SPACECRAFT_OPERATIONS |

## Simulation tuning and evidence

- Evidence class: `GAME_TUNED_OR_UNKNOWN`
- Runtime dry-mass proxy: 2340 kg
- Runtime propellant proxy: 10660 kg
- Runtime specific impulse: unknown s
- Tuning note: Mass split is a temporary gameplay proxy, not a published property.

Runtime fallback values are gameplay parameters only. They must not be cited as published engineering values. Stage separation must not discard mass unless a sourced stage mass and residual-propellant model are available.

## Detailed source research

- [Technical dossier](https://github.com/SelfBot2004/Rocket-launch-game-research-data/blob/main/requested_vehicles/electron/technical_dossier.md)
- [Variant comparison](https://github.com/SelfBot2004/Rocket-launch-game-research-data/blob/main/requested_vehicles/electron/variant_comparison.md)
- [Variant specifications](https://github.com/SelfBot2004/Rocket-launch-game-research-data/blob/main/requested_vehicles/electron/variant_specifications.md)
- [Deep technical research](https://github.com/SelfBot2004/Rocket-launch-game-research-data/blob/main/requested_vehicles/electron/deep_technical_research.md)

## Known research gaps

- stage wet/dry mass
- usable propellant
- engine Isp and thrust maps
- mixture ratio and throttle envelope
- detailed flight guidance and telemetry

## Accuracy constraints

- This file describes only `electron_photon`; do not substitute data from another revision.
- Preserve source conditions for thrust, Isp, payload capacity, launch mass and dimensions.
- Keep sea-level and vacuum engine ratings separate.
- Keep optional stages and spacecraft buses distinct from standard stages.
- Proposed and announced configurations must remain clearly labelled and must not inherit operational performance.
- Unknown values remain null in runtime JSON until a source supports a value.
