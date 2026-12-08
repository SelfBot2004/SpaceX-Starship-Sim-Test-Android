# Soyuz-ST-B — variant research record

- ID: `soyuz_st_b` · Family: soyuz · Status: flown_historical
- Height: 46.3 m · Diameter: 10.3 m · Launch mass: 313000 kg

## Variant distinction
Kourou adaptation of Soyuz-2.1b; RD-0124.

## Stage and module data

| Stage | Engine | Count | Thrust/engine N | Propellant | Stage order | Landing guidance |
|---|---|---:|---:|---|---:|---|
| strap_on_boosters | RD-107A | 4 | 1020000 | LOX/kerosene | 0 | NO |
| central_core | RD-118/RD-108A | 1 | 1010000 | LOX/kerosene | 0 | NO |
| third_stage | RD-0124 | 1 | 294000 | LOX/kerosene | 1 | NO |
| fregat_optional | S5.98M | 1 | unknown | UDMH/N2O4 | 2 | NO |

## Flight and autopilot eligibility

- Flight types: ORBITAL_INSERTION, FREGAT_TRANSFER
- Autopilot modes: ASCENT_AND_STAGING, ORBITAL_INSERTION, UPPER_STAGE_RESTART
- Recovery-capable stages: none

## Source research

- [Technical dossier](https://github.com/SelfBot2004/Rocket-launch-game-research-data/blob/main/requested_vehicles/soyuz/technical_dossier.md)
- [Variant comparison](https://github.com/SelfBot2004/Rocket-launch-game-research-data/blob/main/requested_vehicles/soyuz/variant_comparison.md)
- [Variant specifications](https://github.com/SelfBot2004/Rocket-launch-game-research-data/blob/main/requested_vehicles/soyuz/variant_specifications.md)
- [Deep technical research](https://github.com/SelfBot2004/Rocket-launch-game-research-data/blob/main/requested_vehicles/soyuz/deep_technical_research.md)

## Known gaps

- stage wet/dry mass
- usable propellant
- engine Isp and thrust maps
- mixture ratio and throttle envelope
- detailed flight guidance and telemetry

Unknown values remain null. Runtime mass calibration is game-tuned, not a published mass property. Do not inherit another variant's engine mark, performance, geometry or recovery systems without a source establishing common hardware.
