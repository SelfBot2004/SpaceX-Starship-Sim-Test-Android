# Falcon Heavy 2018 Demonstration — variant research record

- Variant ID: `falcon_heavy_demo_2018`
- Family: falcon-heavy
- Evidence status: flown_historical
- Published overall height: 70 m
- Published overall diameter: 12.2 m
- Published launch mass: 1420788 kg
- Research repository: [SelfBot2004/Rocket-launch-game-research-data](https://github.com/SelfBot2004/Rocket-launch-game-research-data/tree/main/requested_vehicles/falcon-heavy)

## Variant-specific distinction

Three cores; side boosters and centre core are independent.

## Variant-specific stage and module data

| Stage/module | Engine | Count | Thrust per engine (N) | Propellant | Stage order | Landing guidance |
|---|---|---:|---:|---|---:|---|
| left_side_booster | Merlin 1D family | 9 | 650000 | LOX/RP-1 | 0 | YES |
| right_side_booster | Merlin 1D family | 9 | 650000 | LOX/RP-1 | 0 | YES |
| centre_core | Merlin 1D family | 9 | 650000 | LOX/RP-1 | 0 | YES |
| upper_stage | Merlin Vacuum | 1 | 981000 | LOX/RP-1 | 1 | NO |

## Flight and guidance eligibility

- Flight types: ORBITAL_INSERTION, SIDE_BOOSTER_RECOVERY
- Autopilot modes: ASCENT_AND_STAGING, ORBITAL_INSERTION, MULTI_CORE_RECOVERY
- Recovery-capable stages: left_side_booster, right_side_booster, centre_core

## Primary research documents

- [Technical dossier](https://github.com/SelfBot2004/Rocket-launch-game-research-data/blob/main/requested_vehicles/falcon-heavy/technical_dossier.md)
- [Variant comparison](https://github.com/SelfBot2004/Rocket-launch-game-research-data/blob/main/requested_vehicles/falcon-heavy/variant_comparison.md)
- [Variant specifications](https://github.com/SelfBot2004/Rocket-launch-game-research-data/blob/main/requested_vehicles/falcon-heavy/variant_specifications.md)
- [Deep technical research](https://github.com/SelfBot2004/Rocket-launch-game-research-data/blob/main/requested_vehicles/falcon-heavy/deep_technical_research.md)

## Known research gaps

- stage wet/dry mass
- usable propellant
- engine Isp and thrust maps
- mixture ratio and throttle envelope
- detailed flight guidance and telemetry

Unknown values remain null. Any runtime mass calibration is game-tuned, not a published stage mass or engine performance claim. Variant data must not be inherited from another block unless the source explicitly establishes common hardware.
