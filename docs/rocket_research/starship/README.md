# Starship family research

**Research status:** NOT STARTED  
**Folder ID:** `starship`  
**Scope:** Starship/Super Heavy prototype and operational generations; Ship/Booster variants; Raptor generations; hot staging, tower recovery, orbital refuelling and HLS. Link to existing Starship research; extend rather than duplicate.

## Research work packages

| Work package | Status | Deliverable |
|---|---|---|
| Family history and development | NOT STARTED | `family_history.md` |
| Vehicle and variant taxonomy | NOT STARTED | `vehicle_variants.md` |
| Propulsion, stages and performance | NOT STARTED | `propulsion_and_stages.md` |
| Flight operations and guidance | NOT STARTED | `flight_operations.md` |
| Launch sites and ground infrastructure | NOT STARTED | `launch_sites_and_infrastructure.md` |
| Flight history and failure analysis | NOT STARTED | `flight_history_and_failures.md` |
| 2D simulator parameters and model | NOT STARTED | `simulation_parameters.md` |
| Sources, evidence and rights audit | NOT STARTED | `sources.md` |
| Normalized structured data | NOT STARTED | `data/` |

## Research requirements

- Research every materially distinct flown variant; separate planned, cancelled, unflown, test-only and operational vehicles.
- Record dimensions, stage dry/wet masses, propellant loads, engine arrangement, thrust, specific impulse and payload performance with operating conditions.
- Distinguish sea-level and vacuum performance. Do not assume one engine rating applies across variants.
- Capture engine cycle, throttle range, gimbal range, ignition/restart capability and shutdown behaviour only where supported by sources.
- Document stage separation, fairing events, coast phases, restart sequences, aborts and recovery/disposal modes.
- Record payload performance against orbit/trajectory, inclination, launch site and recovery mode; flag marketing-envelope values.
- Include launch pad systems, transporters, erectors, umbilicals, propellant storage and site constraints.
- Build a mission chronology and failure/anomaly register with cause, evidence, corrective action and confidence.
- Translate the evidence into an Asterion model: mass state, thrust model, gravity/atmosphere regime, drag assumptions, control authority, staging state machine, engine-out logic and telemetry.
- Use `null` for unknowns. Keep estimates and game-tuned values separate from real-world published values.
- Record exact URLs, publisher, document title, relevant section/page, publication date, access date and licence/reuse status.

## Vehicle coverage

Starship/Super Heavy prototype and operational generations; Ship/Booster variants; Raptor generations; hot staging, tower recovery, orbital refuelling and HLS. Link to existing Starship research; extend rather than duplicate.

## Data hand-off

Store family-specific JSON under this folder's `data/` directory during research. Only promote records into the central `data/vehicles/`, `data/engines/`, `data/facilities/`, `data/flight_profiles/` and `data/failures/` catalogues after validation against `data/schemas/data_contract.json`.

Do not copy third-party artwork, code, telemetry files or datasets into the repository unless their exact licence and file-level rights have been checked.
