# New Shepard crew system — variant research record

- ID: `new_shepard_crew` · Family: new-shepard · Status: flown_operational_reference
- Height: 18 m · Diameter: 3.5 m · Launch mass: unknown kg

## Variant distinction
Crew capsule up to six; powered booster landing and capsule parachutes.

## Stage and module data

| Stage | Engine | Count | Thrust/engine N | Propellant | Stage order | Landing guidance |
|---|---|---:|---:|---|---:|---|
| booster | BE-3PM | 1 | 489000 | LOX/LH2 | 0 | YES |
| crew_or_payload_capsule | separate_recoverable_capsule | — | unknown | — | separate | NO |

## Flight and autopilot eligibility

- Flight types: CREWED_SUBORBITAL, CAPSULE_ABORT_TEST
- Autopilot modes: ASCENT_AND_STAGING, BOOSTER_RECOVERY, CAPSULE_PARACHUTE, CAPSULE_ABORT
- Recovery-capable stages: booster

## Source research

- [Technical dossier](https://github.com/SelfBot2004/Rocket-launch-game-research-data/blob/main/requested_vehicles/new-shepard/technical_dossier.md)
- [Variant comparison](https://github.com/SelfBot2004/Rocket-launch-game-research-data/blob/main/requested_vehicles/new-shepard/variant_comparison.md)
- [Variant specifications](https://github.com/SelfBot2004/Rocket-launch-game-research-data/blob/main/requested_vehicles/new-shepard/variant_specifications.md)
- [Deep technical research](https://github.com/SelfBot2004/Rocket-launch-game-research-data/blob/main/requested_vehicles/new-shepard/deep_technical_research.md)

## Known gaps

- stage wet/dry mass
- usable propellant
- engine Isp and thrust maps
- mixture ratio and throttle envelope
- detailed flight guidance and telemetry

Unknown values remain null. Runtime mass calibration is game-tuned, not a published mass property. Do not inherit another variant's engine mark, performance, geometry or recovery systems without a source establishing common hardware.
