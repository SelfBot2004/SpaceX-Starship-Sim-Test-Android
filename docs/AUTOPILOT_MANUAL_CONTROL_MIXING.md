# Autopilot and manual-control coordination

## Control contract

The flight plan remains the mission authority: it selects the active phase, target conditions, staging events, orbital objectives and recovery sequences. The guidance controller converts the active phase's data into continuous control commands. Manual pilot input is mixed into those commands; it does not implicitly disengage guidance or cancel the plan.

## Input mixing

- **Throttle:** when the pilot has touched the throttle control, the manual throttle setpoint takes authority over the throttle channel only. Guidance remains active on attitude and mission sequencing.
- **Pitch trim:** pilot pitch input is an additive trim in radians on top of the current guidance pitch command. The final command is bounded and the vehicle's attitude-rate limits still apply.
- **Axial roll:** remains a separate pilot channel and does not cancel pitch/throttle guidance.
- **Gimbal:** remains an independent actuator command and is constrained by the active stage's configured gimbal limit.
- **AUTO INPUTS:** clears latched manual throttle and pitch-trim inputs and returns those channels to guidance control.

Manual staging is also allowed without disabling the plan. If the pilot stages before the planned staging step, the plan recognises the already-separated booster and skips redundant hot-staging/separation actions.

## Data binding

The active flight-plan step supplies target_altitude_m, target_pitch_rad, max_throttle and gravity_turn_exponent to ascent guidance. The gravity-turn target is shaped against the configured target altitude and exponent; it no longer assumes a hard-coded 80 km target. Orbital insertion, entry, powered landing and booster recovery controllers also accept phase-specific targets and gains from their own plan step, including catch-envelope and transition altitudes. The plan validator rejects non-finite or out-of-range guidance values. All four specialised controller configurations are included in flight snapshots.

Standalone autopilot operation is supported independently of a running flight plan. Guidance state and its active target parameters are persisted in flight snapshots.

## Safety and precedence

A manual channel only changes its corresponding command. It does not switch off orbital, entry, landing or booster-recovery guidance. The explicit manual_override API remains a separate full-guidance suspension mechanism and is not activated by ordinary UI slider movement. Manual throttle can deliberately reduce thrust, including to zero; the pilot remains responsible for that command.

## Telemetry and QA

Telemetry records whether guidance is active, whether manual input is active, which manual channels are active, the pitch trim and the final mixed throttle/pitch commands. The flight-execution regression suite checks that manual inputs coexist with active guidance, that the plan remains on its current objective, that step parameters reach the controller, and that standalone autopilot remains engaged.

A passing source-level test or CI run is not a substitute for validating the resulting flight on the Android device. Verify launch, staging, orbital insertion, entry, landing, booster recovery and manual takeover/return-to-guidance in separate repeatable scenarios.
