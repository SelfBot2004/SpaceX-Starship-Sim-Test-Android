class_name EntryGuidance
extends RefCounted
## Prototype 2D entry attitude sequencer. Aerodynamic loads remain a simplified coefficient model.

enum Phase { ENTRY, BELLY_FLOP, FLIP, LANDING_BURN, TOUCHDOWN }

var entry_interface_altitude_m := 100000.0
var flip_start_altitude_m := 2500.0
var landing_burn_altitude_m := 1500.0
var target_bellyflop_aoa_rad := deg_to_rad(55.0)
var flip_rate_limit_rad_s := 1.2
var phase: Phase = Phase.ENTRY

func reset() -> void:
	phase = Phase.ENTRY

func compute(altitude_m: float, velocity_m_s: Vector2, current_attitude_rad: float) -> Dictionary:
	var altitude := maxf(0.0, altitude_m)
	var flight_path_angle := atan2(velocity_m_s.x, velocity_m_s.y)
	var bellyflop_attitude := clampf(flight_path_angle - target_bellyflop_aoa_rad, 0.0, PI * 0.5)
	var target_attitude := bellyflop_attitude
	var rate_limit := 0.45
	if altitude > entry_interface_altitude_m:
		phase = Phase.ENTRY
	elif altitude > flip_start_altitude_m:
		phase = Phase.BELLY_FLOP
	elif altitude > landing_burn_altitude_m:
		phase = Phase.FLIP
		target_attitude = 0.0
		rate_limit = flip_rate_limit_rad_s
	else:
		phase = Phase.LANDING_BURN
		target_attitude = 0.0
		rate_limit = flip_rate_limit_rad_s
	if altitude <= 0.5 and absf(velocity_m_s.y) <= 2.0 and absf(velocity_m_s.x) <= 2.0:
		phase = Phase.TOUCHDOWN
		target_attitude = 0.0
	return {
		"phase": Phase.keys()[phase],
		"target_attitude_rad": target_attitude,
		"attitude_error_rad": target_attitude - current_attitude_rad,
		"attitude_rate_limit_rad_s": rate_limit,
		"landing_burn_required": phase == Phase.LANDING_BURN,
		"touchdown": phase == Phase.TOUCHDOWN
	}
