# Falcon 9 Full Thrust / v1.2 — variant research record

- Variant ID: `falcon9_full_thrust`
- Family: falcon-9
- Evidence status: flown_historical
- Published overall height: 70 m
- Published overall diameter: 3.66 m
- Published launch mass: 549000 kg
- Research repository: [SelfBot2004/Rocket-launch-game-research-data](https://github.com/SelfBot2004/Rocket-launch-game-research-data/tree/main/requested_vehicles/falcon-9)

## Variant-specific distinction

Densified propellant and landing hardware.

## Variant-specific stage and module data

| Stage/module | Engine | Count | Thrust per engine (N) | Propellant | Stage order | Landing guidance |
|---|---|---:|---:|---|---:|---|
| first_stage | Merlin 1D falcon9_full_thrust | 9 | 775000 | LOX/RP-1 | 0 | YES |
| second_stage | Merlin Vacuum | 1 | 981000 | LOX/RP-1 | 1 | NO |

## Flight and guidance eligibility

- Flight types: ORBITAL_INSERTION, BOOSTER_RECOVERY
- Autopilot modes: ASCENT_AND_STAGING, ORBITAL_INSERTION, BOOSTER_RECOVERY
- Recovery-capable stages: first_stage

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
