# Falcon 9 v1.0 — variant research record

- Variant ID: `falcon9_v1_0`
- Family: falcon-9
- Evidence status: flown_historical
- Published overall height: 54.9 m
- Published overall diameter: 3.66 m
- Published launch mass: 333000 kg
- Research repository: [SelfBot2004/Rocket-launch-game-research-data](https://github.com/SelfBot2004/Rocket-launch-game-research-data/tree/main/requested_vehicles/falcon-9)

## Variant-specific distinction

Short first stage; expendable.

## Variant-specific stage and module data

| Stage/module | Engine | Count | Thrust per engine (N) | Propellant | Stage order | Landing guidance |
|---|---|---:|---:|---|---:|---|
| first_stage | Merlin 1C | 9 | 556000 | LOX/RP-1 | 0 | NO |
| second_stage | Merlin Vacuum | 1 | 490000 | LOX/RP-1 | 1 | NO |

## Flight and guidance eligibility

- Flight types: ORBITAL_INSERTION
- Autopilot modes: ASCENT_AND_STAGING, ORBITAL_INSERTION
- Recovery-capable stages: none

## Primary research documents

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

Unknown values remain null. Any runtime mass calibration is game-tuned, not a published stage mass or engine performance claim. Variant data must not be inherited from another block unless the source explicitly establishes common hardware.
