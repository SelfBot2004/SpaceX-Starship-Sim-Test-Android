# Soyuz-FG — variant research record

- Variant ID: `soyuz_fg`
- Family: soyuz
- Evidence status: flown_historical
- Published overall height: 46.3 m
- Published overall diameter: 10.3 m
- Published launch mass: 312000 kg
- Research repository: [SelfBot2004/Rocket-launch-game-research-data](https://github.com/SelfBot2004/Rocket-launch-game-research-data/tree/main/requested_vehicles/soyuz)

## Variant-specific distinction

Crew-launch derivative with modified injection system.

## Variant-specific stage and module data

| Stage/module | Engine | Count | Thrust per engine (N) | Propellant | Stage order | Landing guidance |
|---|---|---:|---:|---|---:|---|
| strap_on_boosters | RD-107A | 4 | 1020000 | LOX/kerosene | 0 | NO |
| central_core | RD-118/RD-108A | 1 | 1010000 | LOX/kerosene | 0 | NO |
| third_stage | RD-0110 | 1 | 298000 | LOX/kerosene | 1 | NO |
| fregat_optional | S5.98M | 1 | unknown | UDMH/N2O4 | 2 | NO |

## Flight and guidance eligibility

- Flight types: CREWED_ORBITAL_INSERTION
- Autopilot modes: ASCENT_AND_STAGING, ORBITAL_INSERTION, CREWED_LAUNCH_MONITORING
- Recovery-capable stages: none

## Primary research documents

- [Technical dossier](https://github.com/SelfBot2004/Rocket-launch-game-research-data/blob/main/requested_vehicles/soyuz/technical_dossier.md)
- [Variant comparison](https://github.com/SelfBot2004/Rocket-launch-game-research-data/blob/main/requested_vehicles/soyuz/variant_comparison.md)
- [Variant specifications](https://github.com/SelfBot2004/Rocket-launch-game-research-data/blob/main/requested_vehicles/soyuz/variant_specifications.md)
- [Deep technical research](https://github.com/SelfBot2004/Rocket-launch-game-research-data/blob/main/requested_vehicles/soyuz/deep_technical_research.md)

## Known research gaps

- stage wet/dry mass
- usable propellant
- engine Isp and thrust maps
- mixture ratio and throttle envelope
- detailed flight guidance and telemetry

Unknown values remain null. Any runtime mass calibration is game-tuned, not a published stage mass or engine performance claim. Variant data must not be inherited from another block unless the source explicitly establishes common hardware.
