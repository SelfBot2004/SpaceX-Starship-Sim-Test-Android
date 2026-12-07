class_name LandingGuidance
extends RefCounted

const FlightModelRef = preload("res://simulation/flight_model.gd")
## Prototype powered-descent controller for a near-vertical terminal landing.

var target_vertical_speed_m_s := -1.5
var maximum_sink_speed_m_s := 45.0
var braking_acceleration_m_s2 := 18.0
var proportional_gain := 0.12
var derivative_gain := 0.0
var last_velocity_error := 0.0

func reset() -> void:
	last_velocity_error = 0.0

func compute(altitude_m: float, vertical_speed_m_s: float, mass_kg: float, available_thrust_n: float, delta_time_s: float) -> Dictionary:
	var altitude := maxf(0.0, altitude_m)
	var gravity := FlightModelRef.gravitational_acceleration_m_s2(FlightModelRef.EARTH_MU, FlightModelRef.EARTH_RADIUS_M + altitude)
	var max_acceleration := maxf(0.0, available_thrust_n) / maxf(1.0, mass_kg)
	var braking_limit := maxf(0.1, minf(braking_acceleration_m_s2, max_acceleration * 0.8))
	var desired_sink := -minf(maximum_sink_speed_m_s, sqrt(maxf(0.0, 2.0 * braking_limit * altitude)))
	desired_sink = minf(desired_sink, target_vertical_speed_m_s) if altitude < 30.0 else desired_sink
	var velocity_error := desired_sink - vertical_speed_m_s
	var dt := maxf(0.001, delta_time_s)
	var derivative := (velocity_error - last_velocity_error) / dt
	last_velocity_error = velocity_error
	var required_acceleration := gravity + proportional_gain * velocity_error + derivative_gain * derivative
	var throttle := clampf(required_acceleration / maxf(0.1, max_acceleration), 0.0, 1.0)
	if altitude <= 0.5 and absf(vertical_speed_m_s) <= 2.0:
		throttle = 0.0
	return {
		"active": true,
		"throttle": throttle,
		"pitch_rad": 0.0,
		"desired_vertical_speed_m_s": desired_sink,
		"vertical_speed_error_m_s": velocity_error,
		"max_acceleration_m_s2": max_acceleration
	}
