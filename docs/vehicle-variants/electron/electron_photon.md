# Electron with Photon spacecraft — variant research record

- ID: `electron_photon` · Family: electron · Status: flown_operational_reference
- Height: 18 m · Diameter: 1.2 m · Launch mass: 13000 kg

## Variant distinction
Photon is a spacecraft bus, not an extra rocket stage.

## Stage and module data

| Stage | Engine | Count | Thrust/engine N | Propellant | Stage order | Landing guidance |
|---|---|---:|---:|---|---:|---|
| first_stage | Rutherford sea-level | 9 | 21100 | LOX/RP-1 | 0 | NO |
| second_stage | Rutherford Vacuum | 1 | 25800 | LOX/RP-1 | 1 | NO |
| photon_spacecraft | spacecraft_bus | — | unknown | — | separate | NO |

## Flight and autopilot eligibility

- Flight types: ORBITAL_INSERTION, HOSTED_PAYLOAD, INTERPLANETARY_SPACECRAFT
- Autopilot modes: ASCENT_AND_STAGING, ORBITAL_INSERTION, PHOTON_SPACECRAFT_OPERATIONS
- Recovery-capable stages: none

## Source research

- [Technical dossier](https://github.com/SelfBot2004/Rocket-launch-game-research-data/blob/main/requested_vehicles/electron/technical_dossier.md)
- [Variant comparison](https://github.com/SelfBot2004/Rocket-launch-game-research-data/blob/main/requested_vehicles/electron/variant_comparison.md)
- [Variant specifications](https://github.com/SelfBot2004/Rocket-launch-game-research-data/blob/main/requested_vehicles/electron/variant_specifications.md)
- [Deep technical research](https://github.com/SelfBot2004/Rocket-launch-game-research-data/blob/main/requested_vehicles/electron/deep_technical_research.md)

## Known gaps

- stage wet/dry mass
- usable propellant
- engine Isp and thrust maps
- mixture ratio and throttle envelope
- detailed flight guidance and telemetry

Unknown values remain null. Runtime mass calibration is game-tuned, not a published mass property. Do not inherit another variant's engine mark, performance, geometry or recovery systems without a source establishing common hardware.
