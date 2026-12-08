# New Glenn 7x2 — variant research record

- ID: `new_glenn_7x2` · Family: new-glenn · Status: flown_reference_configuration
- Height: 98 m · Diameter: 7 m · Launch mass: unknown kg

## Variant distinction
7 BE-4 first stage, 2 BE-3U upper; ocean platform recovery.

## Stage and module data

| Stage | Engine | Count | Thrust/engine N | Propellant | Stage order | Landing guidance |
|---|---|---:|---:|---|---:|---|
| first_stage | BE-4 | 7 | 2846000 | LOX/LNG | 0 | YES |
| second_stage | BE-3U | 2 | 890000 | LOX/LH2 | 1 | NO |

## Flight and autopilot eligibility

- Flight types: ORBITAL_INSERTION, BOOSTER_RECOVERY
- Autopilot modes: ASCENT_AND_STAGING, ORBITAL_INSERTION, BOOSTER_RECOVERY
- Recovery-capable stages: first_stage

## Source research

- [Technical dossier](https://github.com/SelfBot2004/Rocket-launch-game-research-data/blob/main/requested_vehicles/new-glenn/technical_dossier.md)
- [Variant comparison](https://github.com/SelfBot2004/Rocket-launch-game-research-data/blob/main/requested_vehicles/new-glenn/variant_comparison.md)
- [Variant specifications](https://github.com/SelfBot2004/Rocket-launch-game-research-data/blob/main/requested_vehicles/new-glenn/variant_specifications.md)
- [Deep technical research](https://github.com/SelfBot2004/Rocket-launch-game-research-data/blob/main/requested_vehicles/new-glenn/deep_technical_research.md)

## Known gaps

- stage wet/dry mass
- usable propellant
- engine Isp and thrust maps
- mixture ratio and throttle envelope
- detailed flight guidance and telemetry

Unknown values remain null. Runtime mass calibration is game-tuned, not a published mass property. Do not inherit another variant's engine mark, performance, geometry or recovery systems without a source establishing common hardware.
