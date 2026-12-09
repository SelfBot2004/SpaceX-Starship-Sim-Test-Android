class_name OrbitalGuidance
extends RefCounted
## Planar insertion guidance: raises horizontal velocity toward circular speed while damping vertical velocity.
## This is a local tangent-plane controller, not a full curved-orbit propagator.

const OrbitModelRef = preload("res://simulation/orbit_model.gd")
const FlightModelRef = preload("res://simulation/flight_model.gd")
var target_altitude_m := 200000.0
var target_horizontal_speed_m_s := 0.0
var prograde_transfer := false
var velocity_gain := 0.035
var altitude_gain := 0.0005
var transfer_velocity_gain := 0.0005
var vertical_velocity_gain := 0.08
var velocity_tolerance_m_s := 25.0
var vertical_speed_tolerance_m_s := 15.0

func configure(altitude_m: float) -> void:
	target_altitude_m = clampf(altitude_m, 80000.0, 2000000.0)

func configure_from_step(step: Dictionary) -> void:
	configure(float(step.get("target_altitude_m", target_altitude_m)))
	target_horizontal_speed_m_s = clampf(float(step.get("target_horizontal_speed_m_s", 0.0)), 0.0, 12000.0)
	prograde_transfer = bool(step.get("prograde_transfer", target_horizontal_speed_m_s > 0.0))
	velocity_gain = clampf(float(step.get("velocity_gain", velocity_gain)), 0.001, 0.2)
	altitude_gain = clampf(float(step.get("altitude_gain", altitude_gain)), 0.000001, 0.001)
	transfer_velocity_gain = clampf(float(step.get("transfer_velocity_gain", transfer_velocity_gain)), 0.0001, 0.002)
	vertical_velocity_gain = clampf(float(step.get("vertical_velocity_gain", vertical_velocity_gain)), 0.01, 1.0)
	velocity_tolerance_m_s = clampf(float(step.get("velocity_tolerance_m_s", velocity_tolerance_m_s)), 1.0, 200.0)
	vertical_speed_tolerance_m_s = clampf(float(step.get("vertical_speed_tolerance_m_s", vertical_speed_tolerance_m_s)), 1.0, 100.0)


func configuration_data() -> Dictionary:
	return {
		"target_altitude_m": target_altitude_m,
		"target_horizontal_speed_m_s": target_horizontal_speed_m_s,
		"prograde_transfer": prograde_transfer,
		"velocity_gain": velocity_gain,
		"altitude_gain": altitude_gain,
		"transfer_velocity_gain": transfer_velocity_gain,
		"vertical_velocity_gain": vertical_velocity_gain,
		"velocity_tolerance_m_s": velocity_tolerance_m_s,
		"vertical_speed_tolerance_m_s": vertical_speed_tolerance_m_s
	}

func compute(altitude_m: float, horizontal_speed_m_s: float, vertical_speed_m_s: float, mass_kg: float, thrust_n: float) -> Dictionary:
	var radius := OrbitModelRef.EARTH_RADIUS_M + maxf(0.0, altitude_m)
	var target_circular_speed := OrbitModelRef.circular_velocity_m_s(radius)
	var altitude_error := target_altitude_m - altitude_m
	var target_speed := target_horizontal_speed_m_s if target_horizontal_speed_m_s > 0.0 else target_circular_speed + maxf(0.0, altitude_error) * transfer_velocity_gain
	var speed_error := target_speed - horizontal_speed_m_s
	var desired_vertical_speed := clampf(altitude_error * altitude_gain, -150.0, 250.0)
	var maximum_acceleration := maxf(0.1, thrust_n / maxf(1.0, mass_kg))
	var pitch: float
	var throttle: float
	var complete: bool
	if prograde_transfer:
		# Translunar injection is a prograde energy-adding burn, not circular-orbit altitude hold.
		pitch = PI * 0.5
		var commanded_acceleration := maxf(0.0, speed_error * velocity_gain)
		throttle = clampf(commanded_acceleration / maximum_acceleration, 0.0, 1.0)
		complete = absf(speed_error) <= velocity_tolerance_m_s
	else:
		# Earlier stages can target a partial horizontal speed while retaining
		# radial/vertical control; the upper stage completes circularisation.
		var ax := velocity_gain * speed_error
		var ay := vertical_velocity_gain * (desired_vertical_speed - vertical_speed_m_s)
		var gravity := FlightModelRef.gravitational_acceleration_m_s2(FlightModelRef.EARTH_MU, radius)
		var effective_radial_gravity := gravity - horizontal_speed_m_s * horizontal_speed_m_s / radius
		ay += effective_radial_gravity
		var required_acceleration := Vector2(ax, ay).length()
		pitch = atan2(ax, ay)
		throttle = clampf(required_acceleration / maximum_acceleration, 0.0, 1.0)
		complete = absf(speed_error) <= velocity_tolerance_m_s and absf(vertical_speed_m_s) <= vertical_speed_tolerance_m_s and absf(altitude_error) <= 5000.0
		# Keep the engine's requested radial component observable. A negative
		# value means the controller is asking for downward thrust, which an
		# ascent vehicle cannot deliver without rotating below the horizon.
		var radial_thrust_acceleration_m_s2 := ay
		var radial_thrust_fraction := ay / maximum_acceleration
		var requires_retrograde_radial_thrust := ay < 0.0
		return {
			"active": true,
			"throttle": throttle,
			"pitch_rad": pitch,
			"target_circular_speed_m_s": target_circular_speed,
			"target_horizontal_speed_m_s": target_speed,
			"horizontal_speed_error_m_s": speed_error,
			"altitude_error_m": altitude_error,
			"requested_horizontal_acceleration_m_s2": ax,
			"requested_radial_thrust_acceleration_m_s2": radial_thrust_acceleration_m_s2,
			"requested_radial_thrust_fraction": radial_thrust_fraction,
			"effective_radial_gravity_m_s2": effective_radial_gravity,
			"requires_retrograde_radial_thrust": requires_retrograde_radial_thrust,
			"complete": complete
		}
	return {
		"active": true,
		"throttle": throttle,
		"pitch_rad": pitch,
		"target_circular_speed_m_s": target_circular_speed,
		"target_horizontal_speed_m_s": target_speed,
		"horizontal_speed_error_m_s": speed_error,
		"altitude_error_m": altitude_error,
		"complete": complete
	}
