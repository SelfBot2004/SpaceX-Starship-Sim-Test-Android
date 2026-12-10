class_name EntryGuidance
extends RefCounted
## Prototype 2D entry attitude sequencer. Aerodynamic loads remain a simplified coefficient model.

const FlightModelRef = preload("res://simulation/flight_model.gd")
const OrbitModelRef = preload("res://simulation/orbit_model.gd")

enum Phase { DEORBIT, ENTRY, BELLY_FLOP, FLIP, LANDING_BURN, TOUCHDOWN }

var entry_interface_altitude_m := 100000.0
var flip_start_altitude_m := 2500.0
var landing_burn_altitude_m := 1500.0
var target_bellyflop_aoa_rad := deg_to_rad(55.0)
var flip_rate_limit_rad_s := 1.2
var deorbit_speed_fraction := 0.96
var phase: Phase = Phase.ENTRY
## Once the retrograde target is reached, coast into entry; never re-arm from orbital speed oscillation.
var deorbit_complete := false

func configure_from_step(step: Dictionary) -> void:
	entry_interface_altitude_m = clampf(float(step.get("entry_interface_altitude_m", entry_interface_altitude_m)), 70000.0, 130000.0)
	flip_start_altitude_m = clampf(float(step.get("flip_start_altitude_m", flip_start_altitude_m)), 1000.0, 10000.0)
	landing_burn_altitude_m = clampf(float(step.get("landing_burn_altitude_m", landing_burn_altitude_m)), 500.0, minf(5000.0, flip_start_altitude_m - 1.0))
	target_bellyflop_aoa_rad = clampf(float(step.get("target_bellyflop_aoa_rad", target_bellyflop_aoa_rad)), deg_to_rad(20.0), deg_to_rad(80.0))
	flip_rate_limit_rad_s = clampf(float(step.get("flip_rate_limit_rad_s", flip_rate_limit_rad_s)), 0.1, 3.0)
	deorbit_speed_fraction = clampf(float(step.get("deorbit_speed_fraction", deorbit_speed_fraction)), 0.8, 1.0)


func configuration_data() -> Dictionary:
	return {
		"entry_interface_altitude_m": entry_interface_altitude_m,
		"flip_start_altitude_m": flip_start_altitude_m,
		"landing_burn_altitude_m": landing_burn_altitude_m,
		"target_bellyflop_aoa_rad": target_bellyflop_aoa_rad,
		"flip_rate_limit_rad_s": flip_rate_limit_rad_s,
		"deorbit_speed_fraction": deorbit_speed_fraction
	}

func reset() -> void:
	phase = Phase.ENTRY
	deorbit_complete = false

func compute(altitude_m: float, velocity_m_s: Vector2, current_attitude_rad: float) -> Dictionary:
	var altitude := maxf(0.0, altitude_m)
	var flight_path_angle := atan2(velocity_m_s.x, velocity_m_s.y)
	var bellyflop_attitude := clampf(flight_path_angle - target_bellyflop_aoa_rad, 0.0, PI * 0.5)
	var target_attitude := bellyflop_attitude
	var rate_limit := 0.45
	var deorbit_required := false
	var deorbit_target_speed := OrbitModelRef.circular_velocity_m_s(FlightModelRef.EARTH_RADIUS_M + altitude) * deorbit_speed_fraction
	if altitude > entry_interface_altitude_m and not deorbit_complete:
		if absf(velocity_m_s.x) > deorbit_target_speed:
			phase = Phase.DEORBIT
			target_attitude = -signf(velocity_m_s.x) * PI * 0.5
			rate_limit = 0.45
			deorbit_required = true
		else:
			deorbit_complete = true
			phase = Phase.ENTRY
	elif altitude > entry_interface_altitude_m:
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
		"deorbit_burn_required": deorbit_required,
		"throttle": 1.0 if deorbit_required else 0.0,
		"target_deorbit_speed_m_s": deorbit_target_speed,
		"touchdown": phase == Phase.TOUCHDOWN
	}
