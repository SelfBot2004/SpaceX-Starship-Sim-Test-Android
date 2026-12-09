class_name BoosterRecoveryGuidance
extends RefCounted
## Planar booster return controller. Entry is ballistic/drag-only until a dedicated grid-fin force model is implemented.

enum Phase { BOOSTBACK, ENTRY, LANDING, TERMINAL, ABORT }

var phase: Phase = Phase.BOOSTBACK
var target_downrange_m := 0.0
var target_vertical_speed_m_s := -1.0
var maximum_sink_speed_m_s := 55.0
var horizontal_gain := 0.035
var boostback_velocity_gain := 0.5
var boostback_velocity_tolerance_m_s := 25.0
var vertical_gain := 0.12
var catch_altitude_m := 50.0
var catch_radius_m := 8.0
var catch_speed_m_s := 2.0
var braking_acceleration_m_s2 := 16.0

const FlightModelRef = preload("res://simulation/flight_model.gd")
const FuelBudgetRef = preload("res://simulation/recovery_fuel_budget.gd")
const MINIMUM_LANDING_BURN_ALTITUDE_M := 5000.0
const BRAKING_MARGIN_FACTOR := 1.25
const LANDING_ATTITUDE_ALIGNMENT_LIMIT_RAD := deg_to_rad(20.0)
const MAX_HORIZONTAL_ACCELERATION_M_S2 := 12.0

func configure_from_step(step: Dictionary) -> void:
	reset(float(step.get("target_downrange_m", target_downrange_m)))
	target_vertical_speed_m_s = clampf(float(step.get("target_vertical_speed_m_s", target_vertical_speed_m_s)), -10.0, -0.1)
	maximum_sink_speed_m_s = clampf(float(step.get("maximum_sink_speed_m_s", maximum_sink_speed_m_s)), 5.0, 120.0)
	horizontal_gain = clampf(float(step.get("horizontal_gain", horizontal_gain)), 0.001, 0.2)
	vertical_gain = clampf(float(step.get("vertical_gain", vertical_gain)), 0.01, 1.0)
	catch_altitude_m = clampf(float(step.get("catch_altitude_m", catch_altitude_m)), 10.0, 100.0)
	catch_radius_m = clampf(float(step.get("catch_radius_m", catch_radius_m)), 1.0, 50.0)
	catch_speed_m_s = clampf(float(step.get("catch_speed_m_s", catch_speed_m_s)), 0.2, 5.0)
	braking_acceleration_m_s2 = clampf(float(step.get("braking_acceleration_m_s2", braking_acceleration_m_s2)), 2.0, 30.0)
	boostback_velocity_gain = clampf(float(step.get("boostback_velocity_gain", boostback_velocity_gain)), 0.05, 2.0)
	boostback_velocity_tolerance_m_s = clampf(float(step.get("boostback_velocity_tolerance_m_s", boostback_velocity_tolerance_m_s)), 5.0, 100.0)


func configuration_data() -> Dictionary:
	return {
		"target_downrange_m": target_downrange_m,
		"target_vertical_speed_m_s": target_vertical_speed_m_s,
		"maximum_sink_speed_m_s": maximum_sink_speed_m_s,
		"horizontal_gain": horizontal_gain,
		"vertical_gain": vertical_gain,
		"catch_altitude_m": catch_altitude_m,
		"catch_radius_m": catch_radius_m,
		"catch_speed_m_s": catch_speed_m_s,
		"braking_acceleration_m_s2": braking_acceleration_m_s2,
		"boostback_velocity_gain": boostback_velocity_gain,
		"boostback_velocity_tolerance_m_s": boostback_velocity_tolerance_m_s
	}


func reset(target_x_m: float = 0.0) -> void:
	target_downrange_m = target_x_m
	phase = Phase.BOOSTBACK


func compute(position_m: Vector2, velocity_m_s: Vector2, mass_kg: float, thrust_n: float, attitude_rad: float = 0.0, attitude_rate_limit_rad_s: float = 0.45, dry_mass_kg: float = -1.0, propellant_kg: float = -1.0, specific_impulse_s: float = 0.0, available_engine_count: int = 0, drag_coefficient: float = 0.6, reference_area_m2: float = 80.0) -> Dictionary:
	var altitude: float = maxf(0.0, position_m.y)
	var horizontal_error: float = target_downrange_m - position_m.x
	var radius: float = FlightModelRef.EARTH_RADIUS_M + altitude
	var gravity: float = FlightModelRef.EARTH_MU / (radius * radius)
	var vertical_discriminant: float = maxf(0.0, velocity_m_s.y * velocity_m_s.y + 2.0 * gravity * altitude)
	var time_to_ground: float = maxf(1.0, (velocity_m_s.y + sqrt(vertical_discriminant)) / maxf(0.1, gravity))
	var ballistic_forecast: Dictionary = FuelBudgetRef.forecast_ballistic_descent(position_m, velocity_m_s, mass_kg, drag_coefficient, reference_area_m2, time_to_ground, catch_altitude_m)
	var trajectory_fuel_budget: Dictionary = FuelBudgetRef.evaluate_ballistic_terminal_budget(dry_mass_kg, propellant_kg, specific_impulse_s, thrust_n, available_engine_count, ballistic_forecast, Vector2(0.0, target_vertical_speed_m_s), catch_speed_m_s, target_downrange_m, catch_radius_m)
	var max_acceleration: float = maxf(0.1, thrust_n / maxf(1.0, mass_kg))
	var max_horizontal_acceleration: float = maxf(1.0, minf(MAX_HORIZONTAL_ACCELERATION_M_S2, max_acceleration))
	var horizontal_direction: float = 1.0 if horizontal_error > 0.0 else (-1.0 if horizontal_error < 0.0 else 0.0)
	var time_limited_speed: float = absf(horizontal_error) / time_to_ground
	var braking_limited_speed: float = sqrt(2.0 * max_horizontal_acceleration * absf(horizontal_error))
	var desired_horizontal_speed: float = horizontal_direction * minf(250.0, minf(time_limited_speed, braking_limited_speed))
	var horizontal_velocity_error: float = desired_horizontal_speed - velocity_m_s.x
	var flight_path_angle: float = atan2(velocity_m_s.x, velocity_m_s.y)

	# Boostback is a dedicated retrograde horizontal burn. Combining vertical
	# braking with boostback points thrust almost straight down and wastes return fuel.
	if altitude > 50000.0 and absf(horizontal_velocity_error) > boostback_velocity_tolerance_m_s:
		phase = Phase.BOOSTBACK
		var requested_horizontal_acceleration: float = absf(horizontal_velocity_error) * boostback_velocity_gain
		var boostback_throttle: float = clampf(requested_horizontal_acceleration / max_acceleration, 0.0, 1.0)
		var boostback_pitch: float = -PI * 0.5 if horizontal_velocity_error < 0.0 else PI * 0.5
		var boostback_attitude_error := absf(wrapf(boostback_pitch - attitude_rad, -PI, PI))
		var boostback_attitude_turn_time := boostback_attitude_error / maxf(0.1, attitude_rate_limit_rad_s)
		var boostback_braking_distance := pow(absf(horizontal_velocity_error), 2.0) / (2.0 * maxf(0.1, max_acceleration))
		var boostback_trajectory_budget: Dictionary = FuelBudgetRef.evaluate_ballistic_terminal_budget(dry_mass_kg, propellant_kg, specific_impulse_s, thrust_n, available_engine_count, ballistic_forecast, Vector2(0.0, target_vertical_speed_m_s), catch_speed_m_s, target_downrange_m, catch_radius_m, boostback_attitude_turn_time, boostback_braking_distance)
		var boostback_fuel_budget: Dictionary = FuelBudgetRef.evaluate(dry_mass_kg, propellant_kg, specific_impulse_s, absf(horizontal_velocity_error), thrust_n, available_engine_count)
		return {
			"phase": Phase.keys()[phase],
			"throttle": boostback_throttle,
			"pitch_rad": boostback_pitch,
			"horizontal_error_m": horizontal_error,
			"desired_horizontal_speed_m_s": desired_horizontal_speed,
			"desired_vertical_speed_m_s": velocity_m_s.y,
			"fuel_budget": boostback_fuel_budget,
			"ballistic_forecast": ballistic_forecast,
			"trajectory_fuel_budget": boostback_trajectory_budget,
			"catch_ready": false,
			"abort": false
		}

	# Calculate the powered-braking window from velocity, available acceleration
	# and the time needed to rotate into the landing-burn vector. A fixed 5 km
	# relight altitude is too late for a high-energy RTLS descent.
	var braking_height: float = maxf(0.0, altitude - catch_altitude_m)
	var desired_sink: float = -minf(maximum_sink_speed_m_s, sqrt(maxf(0.0, 2.0 * braking_acceleration_m_s2 * braking_height)))
	if altitude <= catch_altitude_m:
		desired_sink = maxf(desired_sink, target_vertical_speed_m_s)
	var ax: float = clampf(horizontal_velocity_error * horizontal_gain, -MAX_HORIZONTAL_ACCELERATION_M_S2, MAX_HORIZONTAL_ACCELERATION_M_S2)
	var ay: float = vertical_gain * (desired_sink - velocity_m_s.y)
	var effective_gravity: float = gravity - velocity_m_s.x * velocity_m_s.x / radius
	ay += effective_gravity
	var required: Vector2 = Vector2(ax, ay)
	var pitch: float = atan2(required.x, required.y)
	var attitude_error: float = absf(wrapf(pitch - attitude_rad, -PI, PI))
	var attitude_turn_time: float = attitude_error / maxf(0.1, attitude_rate_limit_rad_s)

	var descending_speed: float = maxf(0.0, -velocity_m_s.y)
	var speed_after_turn: float = descending_speed + gravity * attitude_turn_time
	var vertical_speed_to_brake: float = maxf(0.0, speed_after_turn - maximum_sink_speed_m_s)
	var net_vertical_deceleration: float = maxf(1.0, max_acceleration - gravity)
	var vertical_braking_distance: float = vertical_speed_to_brake * vertical_speed_to_brake / (2.0 * net_vertical_deceleration)
	var vertical_turn_distance: float = descending_speed * attitude_turn_time + 0.5 * gravity * attitude_turn_time * attitude_turn_time

	var horizontal_direction_reversal: bool = velocity_m_s.x * desired_horizontal_speed < -0.01
	var horizontal_speed_to_brake: float = absf(velocity_m_s.x) if horizontal_direction_reversal else maxf(0.0, absf(velocity_m_s.x) - absf(desired_horizontal_speed))
	var horizontal_braking_distance: float = horizontal_speed_to_brake * horizontal_speed_to_brake / (2.0 * max_horizontal_acceleration)
	var horizontal_turn_distance: float = absf(velocity_m_s.x) * attitude_turn_time
	var braking_altitude_from_vertical: float = vertical_braking_distance * BRAKING_MARGIN_FACTOR + vertical_turn_distance + 1000.0
	var braking_altitude_from_horizontal: float = horizontal_braking_distance * BRAKING_MARGIN_FACTOR + horizontal_turn_distance + 1000.0
	var landing_start_altitude: float = maxf(MINIMUM_LANDING_BURN_ALTITUDE_M, maxf(braking_altitude_from_vertical, braking_altitude_from_horizontal))
	# Diagnostic lower-bound estimate for the current horizontal/vertical correction.
	# Aerodynamic assistance, engine transients and trajectory-wide gravity losses are not included.
	var requested_recovery_delta_v_m_s := Vector2(horizontal_speed_to_brake, vertical_speed_to_brake + gravity * attitude_turn_time).length()
	var landing_fuel_budget: Dictionary = FuelBudgetRef.evaluate(dry_mass_kg, propellant_kg, specific_impulse_s, requested_recovery_delta_v_m_s, thrust_n, available_engine_count)

	if altitude > landing_start_altitude:
		phase = Phase.ENTRY
		var entry_attitude_error := absf(wrapf(flight_path_angle - attitude_rad, -PI, PI))
		var entry_attitude_turn_time := entry_attitude_error / maxf(0.1, attitude_rate_limit_rad_s)
		trajectory_fuel_budget = FuelBudgetRef.evaluate_ballistic_terminal_budget(dry_mass_kg, propellant_kg, specific_impulse_s, thrust_n, available_engine_count, ballistic_forecast, Vector2(0.0, target_vertical_speed_m_s), catch_speed_m_s, target_downrange_m, catch_radius_m, entry_attitude_turn_time, braking_distance_from_horizontal)
		return {
			"phase": Phase.keys()[phase],
			"throttle": 0.0,
			"pitch_rad": flight_path_angle,
			"horizontal_error_m": horizontal_error,
			"desired_horizontal_speed_m_s": desired_horizontal_speed,
			"desired_vertical_speed_m_s": velocity_m_s.y,
			"landing_start_altitude_m": landing_start_altitude,
			"vertical_braking_distance_m": vertical_braking_distance,
			"horizontal_braking_distance_m": horizontal_braking_distance,
			"attitude_alignment_error_rad": attitude_error,
			"fuel_budget": landing_fuel_budget,
			"ballistic_forecast": ballistic_forecast,
			"catch_ready": false,
			"abort": false
		}

	if altitude > catch_altitude_m:
		phase = Phase.LANDING
	else:
		phase = Phase.TERMINAL
	trajectory_fuel_budget = FuelBudgetRef.evaluate_ballistic_terminal_budget(dry_mass_kg, propellant_kg, specific_impulse_s, thrust_n, available_engine_count, ballistic_forecast, Vector2(0.0, target_vertical_speed_m_s), catch_speed_m_s, target_downrange_m, catch_radius_m, attitude_turn_time, braking_distance_from_horizontal)
	var landing_throttle: float = clampf(required.length() / max_acceleration, 0.0, 1.0)
	# Rotate before lighting the recovery cluster; thrusting while facing away
	# from the commanded braking vector wastes the remaining return propellant.
	if attitude_error > LANDING_ATTITUDE_ALIGNMENT_LIMIT_RAD:
		landing_throttle = 0.0
	var catch_ready: bool = altitude <= catch_altitude_m and absf(horizontal_error) <= catch_radius_m and velocity_m_s.length() <= catch_speed_m_s
	return {
		"phase": Phase.keys()[phase],
		"throttle": landing_throttle,
		"pitch_rad": pitch,
		"horizontal_error_m": horizontal_error,
		"desired_horizontal_speed_m_s": desired_horizontal_speed,
		"desired_vertical_speed_m_s": desired_sink,
		"landing_start_altitude_m": landing_start_altitude,
		"vertical_braking_distance_m": vertical_braking_distance,
		"horizontal_braking_distance_m": horizontal_braking_distance,
		"attitude_alignment_error_rad": attitude_error,
		"fuel_budget": landing_fuel_budget,
		"ballistic_forecast": ballistic_forecast,
		"trajectory_fuel_budget": trajectory_fuel_budget,
		"catch_ready": catch_ready,
		"abort": phase == Phase.ABORT
	}
