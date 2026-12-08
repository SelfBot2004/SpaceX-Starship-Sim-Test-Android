# Neutron Revision B 2022 — variant research baseline

- **Variant ID:** `neutron_revision_b_2022`
- **Family:** neutron
- **Evidence/status class:** `development_concept`
- **Overall height:** 42 m
- **Maximum diameter:** 7 m
- **Published launch mass:** unknown kg
- **Primary-stage engine count:** 9
- **Primary-stage total thrust:** unknown N
- **Runtime research source:** [SelfBot2004/Rocket-launch-game-research-data](https://github.com/SelfBot2004/Rocket-launch-game-research-data)
- **Source folder:** [requested_vehicles/neutron](https://github.com/SelfBot2004/Rocket-launch-game-research-data/tree/main/requested_vehicles/neutron)

## Variant-specific configuration

2022 redesign; wider body, nine engines, revised hinged fairing.

## Stage and module data

Masses and thrust are only shown where the research catalogue contains a value. “Unknown” means no value has been established for this exact configuration in the current data baseline.

| Stage/module | Engine | Count | Thrust/engine (N) | Propellant | Wet mass (kg) | Dry mass (kg) | Usable propellant (kg) | Landing guidance | Stage guidance modes |
|---|---|---:|---:|---|---:|---:|---:|---|---|
| first_stage | Archimedes | 9 | unknown | LOX/methane | unknown | unknown | unknown | NO | ASCENT_GUIDANCE, STAGING |
| second_stage | Archimedes Vacuum | 1 | unknown | LOX/methane | unknown | unknown | unknown | NO | UPPER_STAGE_BURN, ORBITAL_INSERTION |

## Mission profiles and compatible autopilots

| Flight type | Trajectory | Mission class | Compatible autopilots |
|---|---|---|---|
| ORBITAL_DESIGN_TARGET | ORBITAL | ASCENT | ASCENT_AND_STAGING, ORBITAL_INSERTION |

## Simulation tuning and evidence

- Evidence class: `GAME_TUNED_OR_UNKNOWN`
- Runtime dry-mass proxy: unknown kg
- Runtime propellant proxy: unknown kg
- Runtime specific impulse: unknown s
- Tuning note: Mass split is a temporary gameplay proxy, not a published property.

Runtime fallback values are gameplay parameters only. They must not be cited as published engineering values. Stage separation must not discard mass unless a sourced stage mass and residual-propellant model are available.

## Detailed source research

- [Technical dossier](https://github.com/SelfBot2004/Rocket-launch-game-research-data/blob/main/requested_vehicles/neutron/technical_dossier.md)
- [Variant comparison](https://github.com/SelfBot2004/Rocket-launch-game-research-data/blob/main/requested_vehicles/neutron/variant_comparison.md)
- [Variant specifications](https://github.com/SelfBot2004/Rocket-launch-game-research-data/blob/main/requested_vehicles/neutron/variant_specifications.md)
- [Deep technical research](https://github.com/SelfBot2004/Rocket-launch-game-research-data/blob/main/requested_vehicles/neutron/deep_technical_research.md)

## Known research gaps

- stage wet/dry mass
- usable propellant
- engine Isp and thrust maps
- mixture ratio and throttle envelope
- detailed flight guidance and telemetry

## Accuracy constraints

- This file describes only `neutron_revision_b_2022`; do not substitute data from another revision.
- Preserve source conditions for thrust, Isp, payload capacity, launch mass and dimensions.
- Keep sea-level and vacuum engine ratings separate.
- Keep optional stages and spacecraft buses distinct from standard stages.
- Proposed and announced configurations must remain clearly labelled and must not inherit operational performance.
- Unknown values remain null in runtime JSON until a source supports a value.
