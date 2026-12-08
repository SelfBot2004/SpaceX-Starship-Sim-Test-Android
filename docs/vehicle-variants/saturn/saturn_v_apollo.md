# Saturn V Apollo — variant research baseline

- **Variant ID:** `saturn_v_apollo`
- **Family:** saturn
- **Evidence/status class:** `flown_historical`
- **Overall height:** 110.6 m
- **Maximum diameter:** 10.1 m
- **Published launch mass:** 2941221 kg
- **Primary-stage engine count:** 5
- **Primary-stage total thrust:** 34046021.009961575 N
- **Runtime research source:** [SelfBot2004/Rocket-launch-game-research-data](https://github.com/SelfBot2004/Rocket-launch-game-research-data)
- **Source folder:** [requested_vehicles/saturn-v](https://github.com/SelfBot2004/Rocket-launch-game-research-data/tree/main/requested_vehicles/saturn-v)

## Variant-specific configuration

S-IC 5 F-1, S-II 5 J-2, S-IVB restartable J-2.

## Stage and module data

| Stage/module | Engine | Count | Base thrust/engine (N) | Sea-level thrust (N) | Vacuum thrust (N) | Sea-level Isp (s) | Vacuum Isp (s) | Wet mass (kg) | Dry mass (kg) | Propellant (kg) | Landing guidance |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|
| S-IC | F-1 | 5 | 6809204.2 | 6809204.2 | 7776381.03 | 265.4 | 304.1 | 2278688 | 130422 | 2147271.81 | NO |
| S-II | J-2 | 5 | 1023090.97 | 1023090.97 | 1023090.97 | — | 430 | 479964 | 36250.2 | 444177.15 | NO |
| S-IVB | J-2 | 1 | 792499.61 | 792499.61 | 906454.15 | — | 421 | 119119 | 11250 | 106831.44 | NO |

## Mission profiles and compatible autopilots

| Flight type | Trajectory | Mission class | Compatible autopilots | Sequence template | Evidence |
|---|---|---|---|---|---|
| ORBITAL_INSERTION | ORBITAL | ASCENT | ASCENT_AND_STAGING, ORBITAL_INSERTION, UPPER_STAGE_RESTART | SATURN_V_APOLLO11 | NASA_FLIGHT_TELEMETRY_AND_PRESS_KIT |
| LUNAR_INJECTION | ORBITAL | ASCENT | ASCENT_AND_STAGING, ORBITAL_INSERTION, UPPER_STAGE_RESTART | SATURN_V_APOLLO11 | NASA_FLIGHT_TELEMETRY_AND_PRESS_KIT |

## Sequence and telemetry details

### ORBITAL_INSERTION — SATURN_V_APOLLO11

- Evidence: `NASA_FLIGHT_TELEMETRY_AND_PRESS_KIT`
- Reference: Apollo 11 / AS-506
- Altitude target: 191000 m
- Sequence: T+0.63s LIFTOFF; T+83s MAX_Q; T+135.2s S_IC_CENTER_CUTOFF; T+161.63s S_IC_OUTBOARD_CUTOFF; T+162.3s S_IC_S_II_SEPARATION; T+163.2s S_II_IGNITION; T+460.6s S_II_CENTER_CUTOFF; T+548.2s S_II_OUTBOARD_CUTOFF; T+549s S_II_S_IVB_SEPARATION; T+555.4s S_IVB_IGNITION; T+699.3s S_IVB_FIRST_CUTOFF; T+709.33s PARKING_ORBIT_INSERTION; T+9854.8s S_IVB_TLI_RESTART; T+10203.11s S_IVB_TLI_CUTOFF; T+10213.1s TRANSLUNAR_INJECTION
- Sources: [source](https://www.nasa.gov/wp-content/uploads/static/history/SP-4029/Apollo_11d_Ascent_Phase.htm), [source](https://assets.science.nasa.gov/content/dam/science/psd/solar/2023/09/a/Apollo_11.pdf), [source](https://www.ibiblio.org/apollo/Documents/Saturn_V_Flight_Manual_SA_504.pdf)

### LUNAR_INJECTION — SATURN_V_APOLLO11

- Evidence: `NASA_FLIGHT_TELEMETRY_AND_PRESS_KIT`
- Reference: Apollo 11 / AS-506
- Altitude target: 191000 m
- Sequence: T+0.63s LIFTOFF; T+83s MAX_Q; T+135.2s S_IC_CENTER_CUTOFF; T+161.63s S_IC_OUTBOARD_CUTOFF; T+162.3s S_IC_S_II_SEPARATION; T+163.2s S_II_IGNITION; T+460.6s S_II_CENTER_CUTOFF; T+548.2s S_II_OUTBOARD_CUTOFF; T+549s S_II_S_IVB_SEPARATION; T+555.4s S_IVB_IGNITION; T+699.3s S_IVB_FIRST_CUTOFF; T+709.33s PARKING_ORBIT_INSERTION; T+9854.8s S_IVB_TLI_RESTART; T+10203.11s S_IVB_TLI_CUTOFF; T+10213.1s TRANSLUNAR_INJECTION
- Sources: [source](https://www.nasa.gov/wp-content/uploads/static/history/SP-4029/Apollo_11d_Ascent_Phase.htm), [source](https://assets.science.nasa.gov/content/dam/science/psd/solar/2023/09/a/Apollo_11.pdf), [source](https://www.ibiblio.org/apollo/Documents/Saturn_V_Flight_Manual_SA_504.pdf)


## Simulation tuning and evidence

- Evidence class: `AS506_APOLLO11_POSTFLIGHT_MASS_AND_TRAJECTORY_DATA`
- Runtime dry-mass proxy: 240035 kg
- Runtime propellant proxy: 2698280.4 kg
- Runtime specific impulse: 421 s
- Tuning note: Full-stack dry and propellant masses close to the AS-506 actual ignition mass. Stage dry weights and stage separation masses use AS-506 postflight evaluation Tables 20-1 and 20-9; engine thrust/Isp uses F-1/J-2 published performance. Runtime stage fuel burn is tracked per stage and stage dry/interstage mass is discarded at separation. Aerodynamics and guidance control are calibrated separately.

Runtime fallback values are gameplay parameters only. They must not be cited as published specifications. Unknown values remain null.

## Accuracy constraints

- This file describes only `saturn_v_apollo`; do not substitute data from another revision.
- Preserve sea-level/vacuum conditions and the original units in source records.
- Keep proposed and announced configurations clearly labelled; do not present them as flown hardware.
- No orbital insertion or landing success is claimed where the historical record does not support it.
- Stage separation mass is separate from dry mass and residual propellant; only fully sourced stage mass data is eligible for jettison accounting.

## AS-506 stage separation mass accounting

- S-IC stage + S-IC/S-II small interstage dry jettison: 131,036 kg.
- S-IC residual propellant reference at separation: 33,262 kg.
- S-II aft interstage is jettisoned separately at T+192.3 s: 3,180 kg dry mass plus 484 kg propellant.
- S-II stage dry mass at S-II/S-IVB separation: 36,250.2 kg.
- S-II residual propellant reference at separation: 7,185.8 kg.
- S-IVB stage dry mass: 11,250 kg.

The runtime does not merge the S-II aft interstage into the later S-II stage jettison. Actual AS-506 mass checkpoints and event timing are in [the Apollo 11 telemetry dossier](../../flight-profiles/APOLLO_11_AS506_TELEMETRY.md).

## Expanded Saturn V control sequence

The runtime profile includes prelaunch engine-start milestones, tower-clearance yaw, pitch/roll manoeuvres, tilt arrest, S-IC centre/outboard cutoffs, S-II engine start/solenoid/mainstage, second-plane separation, S-II IGM phases 1–3, EMR shift, S-IVB ullage and mainstage, terminal guidance, parking-orbit insertion, local-horizontal manoeuvre, restart preparation, TLI restart/cutoff and S-IVB/CSM separation. The exact event times are stored in `godot/config/flight_sequence_profiles.json`.
