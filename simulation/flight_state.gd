class_name FlightState
extends RefCounted

const FlightModelRef = preload("res://simulation/flight_model.gd")
## Deterministic 2D flight body. World axes: +X downrange, +Y altitude.

var position_m := Vector2.ZERO
var velocity_m_s := Vector2.ZERO
var attitude_rad := 0.0
var thrust_direction_rad := 0.0
var angular_velocity_rad_s := 0.0
var dry_mass_kg := 100000.0
var propellant_kg := 100000.0
var thrust_vacuum_n := 2000000.0
var specific_impulse_s := 330.0
var drag_coefficient := 0.35
var lift_slope_per_rad := 1.2
var maximum_lift_coefficient := 1.5
var angle_of_attack_rad := 0.0
var lift_coefficient := 0.0
var attitude_rate_limit_rad_s := 0.45
var reference_area_m2 := 60.0
var powered := true
var simulation_time_s := 0.0
var flight_phase := "PAD"
var max_q_pa := 0.0
var acceleration_m_s2 := Vector2.ZERO
var angular_acceleration_rad_s2 := 0.0
var body_length_m := 50.0
var maximum_angular_acceleration_rad_s2 := 0.65
var angular_response_gain := 2.5
var aerodynamic_moment_coefficient := 0.04
var last_throttle_command := 0.0
var last_gimbal_command_rad := 0.0

func total_mass_kg() -> float:
	return maxf(1.0, dry_mass_kg + propellant_kg)

func step(delta_time_s: float, throttle: float, pitch_command_rad: float, wind_m_s: Vector2 = Vector2.ZERO, feed_limit_kg: float = -1.0, thrust_gimbal_rad: float = 0.0) -> Dictionary:
	var dt := clampf(delta_time_s, 0.0, 0.1)
	if dt <= 0.0:
		return telemetry()
	var command := clampf(throttle, 0.0, 1.0) if powered else 0.0
	last_throttle_command = command
	last_gimbal_command_rad = thrust_gimbal_rad
	var attitude_error := wrapf(pitch_command_rad - attitude_rad, -PI, PI)
	var desired_angular_rate := clampf(attitude_error * 1.8, -attitude_rate_limit_rad_s, attitude_rate_limit_rad_s)
	var control_angular_acceleration := (desired_angular_rate - angular_velocity_rad_s) * angular_response_gain
	var density := FlightModelRef.atmospheric_density_kg_m3(maxf(0.0, position_m.y))
	var relative_velocity := velocity_m_s - wind_m_s
	var speed := relative_velocity.length()
	var dynamic_pressure := 0.5 * density * speed * speed
	max_q_pa = maxf(max_q_pa, dynamic_pressure)
	var drag_n := FlightModelRef.drag_force_n(density, speed, drag_coefficient, reference_area_m2)
	var drag_force := Vector2.ZERO
	var lift_force := Vector2.ZERO
	if speed > 0.001:
		var velocity_direction := relative_velocity / speed
		drag_force = -velocity_direction * drag_n
		var flight_path_angle := atan2(relative_velocity.x, relative_velocity.y)
		angle_of_attack_rad = wrapf(attitude_rad - flight_path_angle, -PI, PI)
		lift_coefficient = clampf(angle_of_attack_rad * lift_slope_per_rad, -maximum_lift_coefficient, maximum_lift_coefficient)
		var lift_n := dynamic_pressure * lift_coefficient * reference_area_m2
		lift_force = Vector2(-velocity_direction.y, velocity_direction.x) * lift_n
	else:
		angle_of_attack_rad = 0.0
		lift_coefficient = 0.0
	var available_thrust := thrust_vacuum_n * command
	var thrust_angle := attitude_rad + clampf(thrust_gimbal_rad, -deg_to_rad(15.0), deg_to_rad(15.0))
	thrust_direction_rad = thrust_angle
	var thrust_force := Vector2(sinf(thrust_angle), cosf(thrust_angle)) * available_thrust
	var thrust_torque_nm := 0.0
	var mass_flow := available_thrust / maxf(1.0, specific_impulse_s * FlightModelRef.STANDARD_GRAVITY)
	var available_feed := propellant_kg if feed_limit_kg < 0.0 else minf(propellant_kg, maxf(0.0, feed_limit_kg))
	var actual_flow := minf(mass_flow, available_feed / dt)
	if mass_flow > 0.0 and actual_flow < mass_flow:
		thrust_force *= actual_flow / mass_flow
	if propellant_kg <= 0.0:
		thrust_force = Vector2.ZERO
		actual_flow = 0.0
	propellant_burn(actual_flow * dt)
	thrust_torque_nm = body_length_m * 0.5 * thrust_force.length() * sinf(clampf(thrust_gimbal_rad, -deg_to_rad(15.0), deg_to_rad(15.0)))
	var gravity := FlightModelRef.EARTH_MU / pow(FlightModelRef.EARTH_RADIUS_M + maxf(0.0, position_m.y), 2.0)
	acceleration_m_s2 = (thrust_force + drag_force + lift_force) / total_mass_kg() + Vector2(0.0, -gravity)
	var moment_of_inertia := maxf(1.0, total_mass_kg() * body_length_m * body_length_m / 12.0)
	var aerodynamic_torque_nm := -dynamic_pressure * reference_area_m2 * body_length_m * aerodynamic_moment_coefficient * angle_of_attack_rad
	var commanded_torque_acceleration := (thrust_torque_nm + aerodynamic_torque_nm) / moment_of_inertia
	angular_acceleration_rad_s2 = clampf(control_angular_acceleration + commanded_torque_acceleration, -maximum_angular_acceleration_rad_s2, maximum_angular_acceleration_rad_s2)
	angular_velocity_rad_s += angular_acceleration_rad_s2 * dt
	attitude_rad = wrapf(attitude_rad + angular_velocity_rad_s * dt, -PI, PI)
	velocity_m_s += acceleration_m_s2 * dt
	position_m += velocity_m_s * dt
	if position_m.y < 0.0:
		position_m.y = 0.0
		velocity_m_s.y = maxf(0.0, velocity_m_s.y)
	simulation_time_s += dt
	if position_m.y <= 0.01 and velocity_m_s.length() < 1.0:
		flight_phase = "PAD"
	elif position_m.y < 10000.0:
		flight_phase = "ASCENT"
	else:
		flight_phase = "FLIGHT"
	return telemetry()

func propellant_burn(amount_kg: float) -> void:
	propellant_kg = maxf(0.0, propellant_kg - maxf(0.0, amount_kg))

func telemetry() -> Dictionary:
	return {
		"time_s": simulation_time_s,
		"phase": flight_phase,
		"altitude_m": position_m.y,
		"downrange_m": position_m.x,
		"speed_m_s": velocity_m_s.length(),
		"vertical_speed_m_s": velocity_m_s.y,
		"horizontal_speed_m_s": velocity_m_s.x,
		"attitude_rad": attitude_rad,
		"thrust_direction_rad": thrust_direction_rad,
		"position_m": [position_m.x, position_m.y],
		"velocity_mps": [velocity_m_s.x, velocity_m_s.y],
		"acceleration_mps2": [acceleration_m_s2.x, acceleration_m_s2.y],
		"attitude_deg": rad_to_deg(attitude_rad),
		"angular_velocity_dps": rad_to_deg(angular_velocity_rad_s),
		"angular_acceleration_rad_s2": angular_acceleration_rad_s2,
		"throttle": last_throttle_command,
		"thrust_gimbal_deg": rad_to_deg(last_gimbal_command_rad),
		"propellant_kg": propellant_kg,
		"mass_kg": total_mass_kg(),
		"dynamic_pressure_pa": 0.5 * FlightModelRef.atmospheric_density_kg_m3(maxf(0.0, position_m.y)) * velocity_m_s.length_squared(),
		"max_dynamic_pressure_pa": max_q_pa,
		"angle_of_attack_rad": angle_of_attack_rad,
		"lift_coefficient": lift_coefficient
	}
