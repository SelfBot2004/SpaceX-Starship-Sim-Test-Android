# New Shepard crew system — variant research baseline

- **Variant ID:** `new_shepard_crew`
- **Family:** new-shepard
- **Evidence/status class:** `flown_operational_reference`
- **Overall height:** 18 m
- **Maximum diameter:** 3.5 m
- **Published launch mass:** unknown kg
- **Primary-stage engine count:** 1
- **Primary-stage total thrust:** 489000 N
- **Runtime research source:** [SelfBot2004/Rocket-launch-game-research-data](https://github.com/SelfBot2004/Rocket-launch-game-research-data)
- **Source folder:** [requested_vehicles/new-shepard](https://github.com/SelfBot2004/Rocket-launch-game-research-data/tree/main/requested_vehicles/new-shepard)

## Variant-specific configuration

Crew capsule up to six; powered booster landing and capsule parachutes.

## Stage and module data

Masses and thrust are only shown where the research catalogue contains a value. “Unknown” means no value has been established for this exact configuration in the current data baseline.

| Stage/module | Engine | Count | Thrust/engine (N) | Propellant | Wet mass (kg) | Dry mass (kg) | Usable propellant (kg) | Landing guidance | Stage guidance modes |
|---|---|---:|---:|---|---:|---:|---:|---|---|
| booster | BE-3PM | 1 | 489000 | LOX/LH2 | unknown | unknown | unknown | YES | ASCENT_GUIDANCE, STAGING, BOOSTBACK, ENTRY_GUIDANCE, LANDING_BURN |
| crew_or_payload_capsule | separate_recoverable_capsule | — | unknown | — | unknown | unknown | unknown | NO | CAPSULE_PARACHUTE |

## Mission profiles and compatible autopilots

| Flight type | Trajectory | Mission class | Compatible autopilots |
|---|---|---|---|
| CREWED_SUBORBITAL | SUBORBITAL | CAPSULE | ASCENT_AND_STAGING, CAPSULE_PARACHUTE |
| CAPSULE_ABORT_TEST | SUBORBITAL | CAPSULE_ABORT | ASCENT_AND_STAGING, CAPSULE_PARACHUTE, CAPSULE_ABORT |

## Simulation tuning and evidence

- Evidence class: `GAME_TUNED_OR_UNKNOWN`
- Runtime dry-mass proxy: unknown kg
- Runtime propellant proxy: unknown kg
- Runtime specific impulse: unknown s
- Tuning note: Mass split is a temporary gameplay proxy, not a published property.

Runtime fallback values are gameplay parameters only. They must not be cited as published engineering values. Stage separation must not discard mass unless a sourced stage mass and residual-propellant model are available.

## Detailed source research

- [Technical dossier](https://github.com/SelfBot2004/Rocket-launch-game-research-data/blob/main/requested_vehicles/new-shepard/technical_dossier.md)
- [Variant comparison](https://github.com/SelfBot2004/Rocket-launch-game-research-data/blob/main/requested_vehicles/new-shepard/variant_comparison.md)
- [Variant specifications](https://github.com/SelfBot2004/Rocket-launch-game-research-data/blob/main/requested_vehicles/new-shepard/variant_specifications.md)
- [Deep technical research](https://github.com/SelfBot2004/Rocket-launch-game-research-data/blob/main/requested_vehicles/new-shepard/deep_technical_research.md)

## Known research gaps

- stage wet/dry mass
- usable propellant
- engine Isp and thrust maps
- mixture ratio and throttle envelope
- detailed flight guidance and telemetry

## Accuracy constraints

- This file describes only `new_shepard_crew`; do not substitute data from another revision.
- Preserve source conditions for thrust, Isp, payload capacity, launch mass and dimensions.
- Keep sea-level and vacuum engine ratings separate.
- Keep optional stages and spacecraft buses distinct from standard stages.
- Proposed and announced configurations must remain clearly labelled and must not inherit operational performance.
- Unknown values remain null in runtime JSON until a source supports a value.
