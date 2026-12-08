class_name BoosterRecoveryGuidance
extends RefCounted
## Prototype planar booster return controller. It does not yet model aerodynamic lift or grid-fin forces.

enum Phase { BOOSTBACK, COAST, ENTRY, LANDING, TERMINAL, ABORT }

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

func compute(position_m: Vector2, velocity_m_s: Vector2, mass_kg: float, thrust_n: float) -> Dictionary:
	var altitude := maxf(0.0, position_m.y)
	var horizontal_error := target_downrange_m - position_m.x
	var radius := FlightModelRef.EARTH_RADIUS_M + altitude
	var gravity := FlightModelRef.gravitational_acceleration_m_s2(FlightModelRef.EARTH_MU, radius)
	var time_to_ground := maxf(1.0, (velocity_m_s.y + sqrt(maxf(0.0, velocity_m_s.y * velocity_m_s.y + 2.0 * gravity * altitude))) / maxf(0.1, gravity))
	var desired_horizontal_speed := clampf(-horizontal_error / time_to_ground, -250.0, 250.0)
	var horizontal_velocity_error := desired_horizontal_speed - velocity_m_s.x
	var max_acceleration := maxf(0.1, thrust_n / maxf(1.0, mass_kg))

	# Boostback is a distinct retrograde horizontal burn. Do not combine it with
	# vertical braking: that points the thrust almost straight down and wastes the
	# limited return propellant before the booster has corrected its downrange path.
	if altitude > 50000.0 and absf(horizontal_velocity_error) > boostback_velocity_tolerance_m_s:
		phase = Phase.BOOSTBACK
		var requested_horizontal_acceleration := absf(horizontal_velocity_error) * boostback_velocity_gain
		var throttle := clampf(requested_horizontal_acceleration / max_acceleration, 0.0, 1.0)
		var pitch := signf(horizontal_velocity_error) * PI * 0.5
		return {
			"phase": Phase.keys()[phase],
			"throttle": throttle,
			"pitch_rad": pitch,
			"horizontal_error_m": horizontal_error,
			"desired_horizontal_speed_m_s": desired_horizontal_speed,
			"desired_vertical_speed_m_s": velocity_m_s.y,
			"catch_ready": false,
			"abort": false
		}

	# Once the horizontal return velocity is established, coast ballistically
	# until meaningful atmospheric authority is available.
	if altitude > 50000.0:
		phase = Phase.COAST
		return {
			"phase": Phase.keys()[phase],
			"throttle": 0.0,
			"pitch_rad": 0.0,
			"horizontal_error_m": horizontal_error,
			"desired_horizontal_speed_m_s": desired_horizontal_speed,
			"desired_vertical_speed_m_s": velocity_m_s.y,
			"catch_ready": false,
			"abort": false
		}

	var ax := clampf(horizontal_velocity_error * horizontal_gain, -12.0, 12.0)
	var braking_height := maxf(0.0, altitude - catch_altitude_m)
	var desired_sink := -minf(maximum_sink_speed_m_s, sqrt(maxf(0.0, 2.0 * braking_acceleration_m_s2 * braking_height)))
	if altitude <= catch_altitude_m:
		desired_sink = maxf(desired_sink, target_vertical_speed_m_s)
	var ay := vertical_gain * (desired_sink - velocity_m_s.y)
	var effective_gravity := gravity - velocity_m_s.x * velocity_m_s.x / radius
	ay += effective_gravity
	var required := Vector2(ax, ay)
	var throttle := clampf(required.length() / max_acceleration, 0.0, 1.0)
	var pitch := atan2(required.x, required.y)
	if altitude > 5000.0:
		phase = Phase.ENTRY
	elif altitude > catch_altitude_m:
		phase = Phase.LANDING
	else:
		phase = Phase.TERMINAL
	var catch_ready := altitude <= catch_altitude_m and absf(horizontal_error) <= catch_radius_m and velocity_m_s.length() <= catch_speed_m_s
	return {
		"phase": Phase.keys()[phase],
		"throttle": throttle,
		"pitch_rad": pitch,
		"horizontal_error_m": horizontal_error,
		"desired_horizontal_speed_m_s": desired_horizontal_speed,
		"desired_vertical_speed_m_s": desired_sink,
		"catch_ready": catch_ready,
		"abort": phase == Phase.ABORT
	}
extends RefCounted
## Prototype planar booster return controller. It does not yet model aerodynamic lift or grid-fin forces.

enum Phase { BOOSTBACK, COAST, ENTRY, LANDING, TERMINAL, ABORT }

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

func compute(position_m: Vector2, velocity_m_s: Vector2, mass_kg: float, thrust_n: float) -> Dictionary:
	var altitude := maxf(0.0, position_m.y)
	var horizontal_error := target_downrange_m - position_m.x
	var desired_horizontal_speed := clampf(horizontal_error * 0.012, -250.0, 250.0)
	var ax := clampf((desired_horizontal_speed - velocity_m_s.x) * horizontal_gain, -12.0, 12.0)
	var braking_height := maxf(0.0, altitude - catch_altitude_m)
	var desired_sink := -minf(maximum_sink_speed_m_s, sqrt(maxf(0.0, 2.0 * braking_acceleration_m_s2 * braking_height)))
	if altitude <= catch_altitude_m:
		desired_sink = maxf(desired_sink, target_vertical_speed_m_s)
	var ay := vertical_gain * (desired_sink - velocity_m_s.y)
	var radius := FlightModelRef.EARTH_RADIUS_M + altitude
	var gravity := FlightModelRef.gravitational_acceleration_m_s2(FlightModelRef.EARTH_MU, radius)
	var effective_gravity := gravity - velocity_m_s.x * velocity_m_s.x / radius
	ay += effective_gravity
	var max_acceleration := maxf(0.1, thrust_n / maxf(1.0, mass_kg))
	var required := Vector2(ax, ay)
	var throttle := clampf(required.length() / max_acceleration, 0.0, 1.0)
	var pitch := atan2(required.x, required.y)
	if altitude > 50000.0:
		phase = Phase.BOOSTBACK
	elif altitude > 5000.0:
		phase = Phase.ENTRY
	elif altitude > catch_altitude_m:
		phase = Phase.LANDING
	else:
		phase = Phase.TERMINAL
	var catch_ready := altitude <= catch_altitude_m and absf(horizontal_error) <= catch_radius_m and velocity_m_s.length() <= catch_speed_m_s
	return {
		"phase": Phase.keys()[phase],
		"throttle": throttle,
		"pitch_rad": pitch,
		"horizontal_error_m": horizontal_error,
		"desired_horizontal_speed_m_s": desired_horizontal_speed,
		"desired_vertical_speed_m_s": desired_sink,
		"catch_ready": catch_ready,
		"abort": phase == Phase.ABORT
	}
