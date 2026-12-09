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
	var altitude: float = maxf(0.0, position_m.y)
	var horizontal_error: float = target_downrange_m - position_m.x
	var radius: float = FlightModelRef.EARTH_RADIUS_M + altitude
	var gravity: float = FlightModelRef.EARTH_MU / (radius * radius)
	var vertical_discriminant: float = maxf(0.0, velocity_m_s.y * velocity_m_s.y + 2.0 * gravity * altitude)
	var time_to_ground: float = maxf(1.0, (velocity_m_s.y + sqrt(vertical_discriminant)) / maxf(0.1, gravity))
	var desired_horizontal_speed: float = clampf(horizontal_error / time_to_ground, -250.0, 250.0)
	var horizontal_velocity_error: float = desired_horizontal_speed - velocity_m_s.x
	var max_acceleration: float = maxf(0.1, thrust_n / maxf(1.0, mass_kg))
	var flight_path_angle: float = atan2(velocity_m_s.x, velocity_m_s.y)

	# Boostback is a dedicated retrograde horizontal burn. Combining vertical
	# braking with boostback points thrust almost straight down and wastes return fuel.
	if altitude > 50000.0 and absf(horizontal_velocity_error) > boostback_velocity_tolerance_m_s:
		phase = Phase.BOOSTBACK
		var requested_horizontal_acceleration: float = absf(horizontal_velocity_error) * boostback_velocity_gain
		var throttle: float = clampf(requested_horizontal_acceleration / max_acceleration, 0.0, 1.0)
		var pitch: float = -PI * 0.5 if horizontal_velocity_error < 0.0 else PI * 0.5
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

	# With boostback complete, keep the body aligned to the ballistic velocity
	# through entry. Generic airfoil lift is disabled on this booster until its
	# grid-fin control surfaces have their own explicit force model.
	if altitude > 5000.0:
		phase = Phase.ENTRY
		return {
			"phase": Phase.keys()[phase],
			"throttle": 0.0,
			"pitch_rad": flight_path_angle,
			"horizontal_error_m": horizontal_error,
			"desired_horizontal_speed_m_s": desired_horizontal_speed,
			"desired_vertical_speed_m_s": velocity_m_s.y,
			"catch_ready": false,
			"abort": false
		}

	var ax: float = clampf(horizontal_velocity_error * horizontal_gain, -12.0, 12.0)
	var braking_height: float = maxf(0.0, altitude - catch_altitude_m)
	var desired_sink: float = -minf(maximum_sink_speed_m_s, sqrt(maxf(0.0, 2.0 * braking_acceleration_m_s2 * braking_height)))
	if altitude <= catch_altitude_m:
		desired_sink = maxf(desired_sink, target_vertical_speed_m_s)
	var ay: float = vertical_gain * (desired_sink - velocity_m_s.y)
	var effective_gravity: float = gravity - velocity_m_s.x * velocity_m_s.x / radius
	ay += effective_gravity
	var required: Vector2 = Vector2(ax, ay)
	var throttle: float = clampf(required.length() / max_acceleration, 0.0, 1.0)
	var pitch: float = atan2(required.x, required.y)
	if altitude > catch_altitude_m:
		phase = Phase.LANDING
	else:
		phase = Phase.TERMINAL
	var catch_ready: bool = altitude <= catch_altitude_m and absf(horizontal_error) <= catch_radius_m and velocity_m_s.length() <= catch_speed_m_s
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
