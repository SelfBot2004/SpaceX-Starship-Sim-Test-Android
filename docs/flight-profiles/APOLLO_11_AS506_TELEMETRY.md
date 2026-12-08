# Saturn V Apollo 11 (AS-506) — telemetry and mass baseline

**Evidence class:** actual post-flight evaluation data, supplemented by the Apollo 11 Press Kit and Saturn V Flight Manual.  
**Mission:** Apollo 11, Saturn V SA-506.  
**Time origin:** launch vehicle first motion unless a row says otherwise.  
**Runtime file:** `godot/config/flight_sequence_profiles.json` → `SATURN_V_APOLLO11`.

## Primary sources

- [AS-506 Apollo 11 Launch Vehicle Flight Evaluation Report](https://www.ibiblio.org/apollo/Documents/lvfea-AS506-Apollo11.pdf), especially trajectory tables 4-1 to 4-3 and mass tables 20-1 and 20-9.
- [NASA Apollo 11 ascent phase data](https://www.nasa.gov/wp-content/uploads/static/history/SP-4029/Apollo_11d_Ascent_Phase.htm).
- [Apollo 11 Press Kit](https://assets.science.nasa.gov/content/dam/science/psd/solar/2023/09/a/Apollo_11.pdf).
- [Saturn V Flight Manual SA-504](https://www.ibiblio.org/apollo/Documents/Saturn_V_Flight_Manual_SA_504.pdf).

## Trajectory telemetry

Values below are stored in SI units. The source distinguishes space-fixed and Earth-fixed velocity; the runtime JSON preserves that distinction.

| T+ (s) | Event | Altitude (km) | Range (km) | Velocity (m/s) | Other |
|---:|---|---:|---:|---:|---|
| 66.3 | Mach 1 | 7.8 | — | — | |
| 83.0 | Maximum dynamic pressure | 13.6 | — | — | 35.2 kPa |
| 135.2 | S-IC centre-engine cutoff | 44.0 | 46.4 | 1,979.0 | FPA 22.957° |
| 161.6 | S-IC outboard-engine cutoff | 66.1 | 93.6 | 2,764.1 | FPA 19.114° |
| 162.3 | S-IC/S-II separation | 66.7 | 95.1 | 2,773.9 | FPA 19.020° |
| 269.1 | S-IC stage apex | 115.0 | 327.4 | — | |
| 460.6 | S-II centre-engine cutoff | 180.2 | 1,114.3 | 5,707.5 | FPA 0.897° |
| 548.2 | S-II outboard-engine cutoff | 187.3 | 1,617.0 | 6,916.1 | FPA 0.608° |
| 549.0 | S-II/S-IVB separation | 187.4 | 1,623.4 | 6,918.8 | FPA 0.611° |
| 587.0 | S-II stage apex | 188.8 | 1,862.9 | — | |
| 699.3 | S-IVB first-burn cutoff | 191.1 | 2,634.0 | 7,791.2 | Space-fixed |
| 709.33 | Parking-orbit velocity checkpoint | — | — | 7,389.5 | Earth-fixed |
| 10,203.11 | S-IVB second-burn/TLI cutoff | 320.9 | — | 10,841.0 | FPA 6.913° |
| 11,723 | S-IVB/CSM separation | 7,065.7 | — | 7,608.6 | FPA 45.148° |

Maximum inertial acceleration checkpoints: S-IC 38.61 m/s² near T+161.7; S-II 17.84 m/s² near T+460.7; S-IVB first burn 6.73 m/s² near T+699.41; S-IVB second burn 14.23 m/s² near T+10,203.11.

## Stage transition gates

| Transition | Actual event time | Altitude | Upper-stage ignition |
|---|---:|---:|---:|
| S-IC → S-II | T+162.3 s | 66.7 km | T+163.2 s |
| S-II → S-IVB | T+549.0 s | 187.4 km | T+555.4 s |

The runtime sequence uses the source time gate and then applies the documented ignition delay. It does not use a single generic altitude threshold for these Saturn V transitions.

## Actual mass checkpoints

The post-flight report records the full launch stack at actual ignition as 2,938,315 kg. The Press Kit planned ignition mass is 2,941,221 kg. These are deliberately kept as separate fields.

| Checkpoint | Actual mass |
|---|---:|
| Actual ignition | 2,938,315 kg |
| Hold-down arm release | 2,899,008 kg |
| S-IC centre-engine cutoff | 1,110,189 kg |
| S-IC outboard-engine cutoff | 827,292 kg |
| S-IC/S-II separation, pre-jettison | 823,625 kg |
| Upper stack after S-IC separation | 659,244 kg |
| S-II/S-IVB separation, second-stage component | 213,757 kg |
| S-IVB first ignition, third-stage component | 166,571 kg |
| S-IVB first cutoff, third-stage component | 135,182 kg |
| S-IVB second ignition, third-stage component | 134,046 kg |
| S-IVB second cutoff, third-stage component | 63,189 kg |

Stage separation mass is not identical to stage dry mass. The post-flight mass tables separate stage dry mass, interstage dry mass, interstage propellant and residual stage propellant. The runtime stores those values separately, jettisons only the sourced dry/interstage mass, removes the simulated remaining stage propellant, and records the simulated residual against the post-flight reference.

| Separation | Total jettison mass | Dry stage + interstage | Expected residual propellant |
|---|---:|---:|---:|
| S-IC / S-II | 164,381 kg | 131,036 kg | 33,262 kg |
| S-II aft interstage (T+192.3 s) | 3,180 kg dry + 484 kg propellant | — | — |
| S-II / S-IVB | 43,436 kg | 36,250.2 kg | 7,185.8 kg |

The S-II aft interstage is jettisoned earlier at the second-plane separation event (T+192.3 s); its 3,180 kg dry mass and 484 kg propellant are removed separately from the S-II stage at T+549.0 s.

## Apollo 11-specific stage data

The stage records use the Apollo 11 vehicle's stage masses and propulsion data, not a generic Saturn V figure. The runtime stores separate sea-level/vacuum thrust and F-1 sea-level/vacuum specific impulse where available. J-2 values are used for the high-altitude S-II/S-IVB stages.

| Stage | Engine | Engines | Wet mass (kg) | Dry mass (kg) | Propellant (kg) | Recovery |
|---|---|---:|---:|---:|---:|---|
| S-IC | F-1 | 5 | 2,278,688 | 130,422 | 2,147,272 | Expendable |
| S-II | J-2 | 5 | 479,964 | 36,250 | 444,177 | Expendable |
| S-IVB | J-2 | 1 | 119,119 | 11,250 | 106,831 | Expendable |

## What the simulator does with this data

- Uses the Apollo 11 telemetry checkpoints for max-Q, stage cutoffs, stage separation and upper-stage restart timing.
- Records the AS-506 yaw, pitch/roll, tilt-arrest, IGM phase 1/2/3, terminal-guidance, chi-freeze, local-horizontal and S-IVB restart-preparation events in the flight event state.
- Uses S-IC centre-engine cutoff followed by outboard-engine cutoff, not a generic all-engine cutoff at one instant.
- Places the S-IC/S-II and S-II/S-IVB transitions at their actual mission times, with separate upper-stage ignition times.
- Models the Saturn V five-engine cluster with a central engine and four outboard engines.
- Changes F-1 thrust and specific impulse with altitude using separate sea-level/vacuum data.
- Tracks stage-specific propellant and jettisons sourced dry/interstage mass at separation.
- Does **not** apply Starship bellyflop, aerodynamic flap control, terminal landing flip, grid fins or booster landing guidance to Saturn V.

## Remaining calibration work

The telemetry and mass checkpoints are source data; they are not a claim that the Godot trajectory already reproduces every point. The LVDC/IGM event phases and command milestones are now represented, but the complete historical LVDC closed-loop guidance law is not yet reconstructed. The next validation pass must compare simulated altitude, velocity, dynamic pressure, acceleration and total mass at each checkpoint, then calibrate the gravity-turn and guidance law without changing source measurements.
