# Neutron Revision C 2025 PUG — variant research record

- ID: `neutron_revision_c_2025` · Family: neutron · Status: development_design_not_flight_validated
- Height: 43 m · Diameter: 7 m · Launch mass: 480000 kg

## Variant distinction
2025 PUG: 7 m body, 5.5 m fairing, 13 t reusable/15 t expendable LEO target.

## Stage and module data

| Stage | Engine | Count | Thrust/engine N | Propellant | Stage order | Landing guidance |
|---|---|---:|---:|---|---:|---|
| first_stage | Archimedes | 9 | unknown | LOX/methane | 0 | NO |
| second_stage | Archimedes Vacuum | 1 | unknown | LOX/methane | 1 | NO |

## Flight and autopilot eligibility

- Flight types: ORBITAL_REUSABLE_TARGET, ORBITAL_EXPENDABLE_TARGET
- Autopilot modes: ASCENT_AND_STAGING, ORBITAL_INSERTION, BOOSTER_RECOVERY_DESIGN
- Recovery-capable stages: none

## Source research

- [Technical dossier](https://github.com/SelfBot2004/Rocket-launch-game-research-data/blob/main/requested_vehicles/neutron/technical_dossier.md)
- [Variant comparison](https://github.com/SelfBot2004/Rocket-launch-game-research-data/blob/main/requested_vehicles/neutron/variant_comparison.md)
- [Variant specifications](https://github.com/SelfBot2004/Rocket-launch-game-research-data/blob/main/requested_vehicles/neutron/variant_specifications.md)
- [Deep technical research](https://github.com/SelfBot2004/Rocket-launch-game-research-data/blob/main/requested_vehicles/neutron/deep_technical_research.md)

## Known gaps

- stage wet/dry mass
- usable propellant
- engine Isp and thrust maps
- mixture ratio and throttle envelope
- detailed flight guidance and telemetry

Unknown values remain null. Runtime mass calibration is game-tuned, not a published mass property. Do not inherit another variant's engine mark, performance, geometry or recovery systems without a source establishing common hardware.
