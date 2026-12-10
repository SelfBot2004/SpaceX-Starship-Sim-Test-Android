class_name LandingGuidance
extends RefCounted

const FlightModelRef = preload("res://simulation/flight_model.gd")
## Prototype powered-descent controller for a near-vertical terminal landing.

var target_vertical_speed_m_s := -1.5
var maximum_sink_speed_m_s := 45.0
var braking_acceleration_m_s2 := 18.0
var proportional_gain := 0.55
var derivative_gain := 0.0
var last_velocity_error := 0.0
var horizontal_gain := 0.08
var maximum_lateral_acceleration_m_s2 := 8.0

func configure_from_step(step: Dictionary) -> void:
	target_vertical_speed_m_s = clampf(float(step.get("target_vertical_speed_m_s", target_vertical_speed_m_s)), -5.0, -0.2)
	maximum_sink_speed_m_s = clampf(float(step.get("maximum_sink_speed_m_s", maximum_sink_speed_m_s)), 5.0, 100.0)
	braking_acceleration_m_s2 = clampf(float(step.get("braking_acceleration_m_s2", braking_acceleration_m_s2)), 2.0, 30.0)
	proportional_gain = clampf(float(step.get("proportional_gain", proportional_gain)), 0.05, 2.0)
	derivative_gain = clampf(float(step.get("derivative_gain", derivative_gain)), 0.0, 1.0)
	horizontal_gain = clampf(float(step.get("horizontal_gain", horizontal_gain)), 0.0, 0.5)
	maximum_lateral_acceleration_m_s2 = clampf(float(step.get("maximum_lateral_acceleration_m_s2", maximum_lateral_acceleration_m_s2)), 0.5, 20.0)


func configuration_data() -> Dictionary:
	return {
		"target_vertical_speed_m_s": target_vertical_speed_m_s,
		"maximum_sink_speed_m_s": maximum_sink_speed_m_s,
		"braking_acceleration_m_s2": braking_acceleration_m_s2,
		"proportional_gain": proportional_gain,
		"derivative_gain": derivative_gain,
		"horizontal_gain": horizontal_gain,
		"maximum_lateral_acceleration_m_s2": maximum_lateral_acceleration_m_s2
	}

func reset() -> void:
	last_velocity_error = 0.0

func compute(altitude_m: float, vertical_speed_m_s: float, mass_kg: float, available_thrust_n: float, delta_time_s: float, horizontal_speed_m_s: float = 0.0) -> Dictionary:
	var altitude := maxf(0.0, altitude_m)
	var radius := FlightModelRef.EARTH_RADIUS_M + altitude
	var gravity := FlightModelRef.gravitational_acceleration_m_s2(FlightModelRef.EARTH_MU, radius)
	var effective_gravity := gravity - horizontal_speed_m_s * horizontal_speed_m_s / radius
	var max_acceleration := maxf(0.0, available_thrust_n) / maxf(1.0, mass_kg)
	var braking_limit := maxf(0.1, minf(braking_acceleration_m_s2, max_acceleration * 0.8))
	var desired_sink := -minf(maximum_sink_speed_m_s, sqrt(maxf(0.0, 2.0 * braking_limit * altitude)))
	desired_sink = maxf(desired_sink, target_vertical_speed_m_s) if altitude < 5.0 else desired_sink
	var velocity_error := desired_sink - vertical_speed_m_s
	var dt := maxf(0.001, delta_time_s)
	var derivative := (velocity_error - last_velocity_error) / dt
	last_velocity_error = velocity_error
	var required_acceleration := effective_gravity + proportional_gain * velocity_error + derivative_gain * derivative
	var lateral_acceleration := clampf(-horizontal_speed_m_s * horizontal_gain, -maximum_lateral_acceleration_m_s2, maximum_lateral_acceleration_m_s2)
	var required_vector := Vector2(lateral_acceleration, required_acceleration)
	var pitch_command := atan2(required_vector.x, maxf(0.1, required_vector.y))
	var throttle := clampf(required_vector.length() / maxf(0.1, max_acceleration), 0.0, 1.0)
	if altitude <= 0.5 and absf(vertical_speed_m_s) <= 2.0 and absf(horizontal_speed_m_s) <= 2.0:
		throttle = 0.0
	return {
		"active": true,
		"throttle": throttle,
		"pitch_rad": pitch_command,
		"lateral_acceleration_m_s2": lateral_acceleration,
		"desired_vertical_speed_m_s": desired_sink,
		"vertical_speed_error_m_s": velocity_error,
		"max_acceleration_m_s2": max_acceleration
	}
