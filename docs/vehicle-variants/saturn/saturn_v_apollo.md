# Saturn V Apollo — variant research record

- Variant ID: `saturn_v_apollo`
- Family: saturn
- Evidence status: flown_historical
- Published overall height: 110.6 m
- Published overall diameter: 10.1 m
- Published launch mass: 2825000 kg
- Research repository: [SelfBot2004/Rocket-launch-game-research-data](https://github.com/SelfBot2004/Rocket-launch-game-research-data/tree/main/requested_vehicles/saturn)

## Variant-specific distinction

S-IC 5 F-1, S-II 5 J-2, S-IVB restartable J-2.

## Variant-specific stage and module data

| Stage/module | Engine | Count | Thrust per engine (N) | Propellant | Stage order | Landing guidance |
|---|---|---:|---:|---|---:|---|
| S-IC | F-1 | 5 | 6872000 | LOX/RP-1 | 0 | NO |
| S-II | J-2 | 5 | 1030000 | LOX/LH2 | 1 | NO |
| S-IVB | J-2 | 1 | 920000 | LOX/LH2 | 2 | NO |

## Flight and guidance eligibility

- Flight types: ORBITAL_INSERTION, LUNAR_INJECTION
- Autopilot modes: ASCENT_AND_STAGING, ORBITAL_INSERTION, UPPER_STAGE_RESTART
- Recovery-capable stages: none

## Primary research documents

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

Unknown values remain null. Any runtime mass calibration is game-tuned, not a published stage mass or engine performance claim. Variant data must not be inherited from another block unless the source explicitly establishes common hardware.
