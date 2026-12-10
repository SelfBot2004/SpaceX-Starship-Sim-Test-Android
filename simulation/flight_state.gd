class_name FlightState
extends RefCounted

const FlightModelRef = preload("res://simulation/flight_model.gd")
const OrbitModelRef = preload("res://simulation/orbit_model.gd")
## Deterministic 2D flight body. World axes: +X downrange, +Y altitude.

var position_m := Vector2.ZERO
var velocity_m_s := Vector2.ZERO
var attitude_rad := 0.0
var thrust_direction_rad := 0.0
var angular_velocity_rad_s := 0.0
## Axial roll is a visual/control degree of freedom; it does not change the 2D flight plane.
var axial_roll_rad := 0.0
var axial_roll_rate_rad_s := 0.0
var axial_roll_rate_limit_rad_s := PI * 0.5
var axial_roll_acceleration_rad_s2 := 4.0
var dry_mass_kg := 100000.0
var propellant_kg := 100000.0
var thrust_vacuum_n := 2000000.0
var thrust_sea_level_n := 0.0
var last_effective_thrust_n := 0.0
var specific_impulse_s := 330.0
var specific_impulse_sea_level_s := 0.0
var last_effective_specific_impulse_s := 330.0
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
var max_aerodynamic_deceleration_m_s2 := 0.0
var acceleration_m_s2 := Vector2.ZERO
var angular_acceleration_rad_s2 := 0.0
var body_length_m := 50.0
var maximum_angular_acceleration_rad_s2 := 0.65
var angular_response_gain := 2.5
var aerodynamic_moment_coefficient := 0.04
var last_throttle_command := 0.0
var last_gimbal_command_rad := 0.0

func orbital_position_m() -> Vector2:
	var radius := FlightModelRef.EARTH_RADIUS_M + maxf(0.0, position_m.y)
	var angle := position_m.x / FlightModelRef.EARTH_RADIUS_M
	return Vector2(sin(angle), cos(angle)) * radius

func orbital_velocity_m_s() -> Vector2:
	var angle := position_m.x / FlightModelRef.EARTH_RADIUS_M
	var radial := Vector2(sin(angle), cos(angle))
	var tangent := Vector2(cos(angle), -sin(angle))
	return radial * velocity_m_s.y + tangent * velocity_m_s.x

func total_mass_kg() -> float:
	return maxf(1.0, dry_mass_kg + propellant_kg)

func step(delta_time_s: float, throttle: float, pitch_command_rad: float, wind_m_s: Vector2 = Vector2.ZERO, feed_limit_kg: float = -1.0, thrust_gimbal_rad: float = 0.0, axial_roll_command: float = 0.0) -> Dictionary:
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
	var aerodynamic_acceleration := (drag_force + lift_force).length() / total_mass_kg()
	max_aerodynamic_deceleration_m_s2 = maxf(max_aerodynamic_deceleration_m_s2, aerodynamic_acceleration)
	var atmospheric_pressure_ratio := clampf(density / FlightModelRef.SEA_LEVEL_DENSITY_KG_M3, 0.0, 1.0)
	var reference_vacuum_thrust := thrust_vacuum_n if thrust_vacuum_n > 0.0 else thrust_sea_level_n
	var effective_thrust := reference_vacuum_thrust
	if thrust_sea_level_n > 0.0 and thrust_vacuum_n > 0.0:
		effective_thrust = lerpf(thrust_vacuum_n, thrust_sea_level_n, atmospheric_pressure_ratio)
	var effective_isp := specific_impulse_s
	if specific_impulse_sea_level_s > 0.0:
		effective_isp = lerpf(specific_impulse_s, specific_impulse_sea_level_s, atmospheric_pressure_ratio)
	var available_thrust := effective_thrust * command
	last_effective_specific_impulse_s = effective_isp
	var delivered_thrust := available_thrust
	var thrust_angle := attitude_rad + clampf(thrust_gimbal_rad, -deg_to_rad(15.0), deg_to_rad(15.0))
	thrust_direction_rad = thrust_angle
	var thrust_force := Vector2(sin(thrust_angle), cos(thrust_angle)) * available_thrust
	var thrust_torque_nm := 0.0
	var mass_flow := available_thrust / maxf(1.0, effective_isp * FlightModelRef.STANDARD_GRAVITY)
	var available_feed := propellant_kg if feed_limit_kg < 0.0 else minf(propellant_kg, maxf(0.0, feed_limit_kg))
	var actual_flow := minf(mass_flow, available_feed / dt)
	if mass_flow > 0.0 and actual_flow < mass_flow:
		var feed_fraction := actual_flow / mass_flow
		thrust_force *= feed_fraction
		delivered_thrust *= feed_fraction
	if propellant_kg <= 0.0:
		thrust_force = Vector2.ZERO
		delivered_thrust = 0.0
		actual_flow = 0.0
	last_effective_thrust_n = delivered_thrust
	propellant_burn(actual_flow * dt)
	thrust_torque_nm = body_length_m * 0.5 * thrust_force.length() * sin(clampf(thrust_gimbal_rad, -deg_to_rad(15.0), deg_to_rad(15.0)))
	var local_radius := FlightModelRef.EARTH_RADIUS_M + maxf(0.0, position_m.y)
	var gravity := FlightModelRef.EARTH_MU / (local_radius * local_radius)
	var total_force := thrust_force + drag_force + lift_force
	# Local tangent/radial equations on a spherical Earth. The vx^2/r term
	# supplies the curvature needed for a stable circular orbit.
	acceleration_m_s2 = Vector2(
		total_force.x / total_mass_kg() - velocity_m_s.x * velocity_m_s.y / local_radius,
		total_force.y / total_mass_kg() - gravity + velocity_m_s.x * velocity_m_s.x / local_radius
	)
	var moment_of_inertia := maxf(1.0, total_mass_kg() * body_length_m * body_length_m / 12.0)
	var aerodynamic_torque_nm := -dynamic_pressure * reference_area_m2 * body_length_m * aerodynamic_moment_coefficient * angle_of_attack_rad
	var commanded_torque_acceleration := (thrust_torque_nm + aerodynamic_torque_nm) / moment_of_inertia
	angular_acceleration_rad_s2 = clampf(control_angular_acceleration + commanded_torque_acceleration, -maximum_angular_acceleration_rad_s2, maximum_angular_acceleration_rad_s2)
	angular_velocity_rad_s += angular_acceleration_rad_s2 * dt
	attitude_rad = wrapf(attitude_rad + angular_velocity_rad_s * dt, -PI, PI)
	# Axial roll is intentionally decoupled from planar pitch/yaw physics.
	var target_roll_rate := clampf(axial_roll_command, -1.0, 1.0) * axial_roll_rate_limit_rad_s
	var roll_rate_delta := clampf(target_roll_rate - axial_roll_rate_rad_s, -axial_roll_acceleration_rad_s2 * dt, axial_roll_acceleration_rad_s2 * dt)
	axial_roll_rate_rad_s += roll_rate_delta
	axial_roll_rad = wrapf(axial_roll_rad + axial_roll_rate_rad_s * dt, -PI, PI)
	velocity_m_s += acceleration_m_s2 * dt
	position_m.x += velocity_m_s.x * dt * FlightModelRef.EARTH_RADIUS_M / local_radius
	position_m.y += velocity_m_s.y * dt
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
		"effective_thrust_n": last_effective_thrust_n,
		"effective_specific_impulse_s": last_effective_specific_impulse_s,
		"position_m": [position_m.x, position_m.y],
		"velocity_mps": [velocity_m_s.x, velocity_m_s.y],
		"acceleration_mps2": [acceleration_m_s2.x, acceleration_m_s2.y],
		"attitude_deg": rad_to_deg(attitude_rad),
		"angular_velocity_dps": rad_to_deg(angular_velocity_rad_s),
		"axial_roll_rad": axial_roll_rad,
		"axial_roll_deg": rad_to_deg(axial_roll_rad),
		"axial_roll_rate_dps": rad_to_deg(axial_roll_rate_rad_s),
		"angular_acceleration_rad_s2": angular_acceleration_rad_s2,
		"throttle": last_throttle_command,
		"thrust_gimbal_deg": rad_to_deg(last_gimbal_command_rad),
		"propellant_kg": propellant_kg,
		"mass_kg": total_mass_kg(),
		"dynamic_pressure_pa": 0.5 * FlightModelRef.atmospheric_density_kg_m3(maxf(0.0, position_m.y)) * velocity_m_s.length_squared(),
		"max_dynamic_pressure_pa": max_q_pa,
		"max_aerodynamic_deceleration_m_s2": max_aerodynamic_deceleration_m_s2,
		"orbital_position_m": [orbital_position_m().x, orbital_position_m().y],
		"orbital_velocity_mps": [orbital_velocity_m_s().x, orbital_velocity_m_s().y],
		"orbital_specific_energy_j_kg": OrbitModelRef.specific_energy_j_kg(orbital_position_m(), orbital_velocity_m_s()),
		"orbital_angular_momentum_m2_s": OrbitModelRef.specific_angular_momentum_m2_s(orbital_position_m(), orbital_velocity_m_s()),
		"orbital_apsides": OrbitModelRef.apsides_altitude_m(orbital_position_m(), orbital_velocity_m_s()),
		"angle_of_attack_rad": angle_of_attack_rad,
		"lift_coefficient": lift_coefficient
	}

func to_dict() -> Dictionary:
	return {
		"schema_version": 1,
		"position_m": [position_m.x, position_m.y],
		"velocity_m_s": [velocity_m_s.x, velocity_m_s.y],
		"attitude_rad": attitude_rad,
		"thrust_direction_rad": thrust_direction_rad,
		"angular_velocity_rad_s": angular_velocity_rad_s,
		"axial_roll_rad": axial_roll_rad,
		"axial_roll_rate_rad_s": axial_roll_rate_rad_s,
		"dry_mass_kg": dry_mass_kg,
		"propellant_kg": propellant_kg,
		"thrust_vacuum_n": thrust_vacuum_n,
		"thrust_sea_level_n": thrust_sea_level_n,
		"last_effective_thrust_n": last_effective_thrust_n,
		"specific_impulse_s": specific_impulse_s,
		"specific_impulse_sea_level_s": specific_impulse_sea_level_s,
		"last_effective_specific_impulse_s": last_effective_specific_impulse_s,
		"drag_coefficient": drag_coefficient,
		"lift_slope_per_rad": lift_slope_per_rad,
		"maximum_lift_coefficient": maximum_lift_coefficient,
		"angle_of_attack_rad": angle_of_attack_rad,
		"lift_coefficient": lift_coefficient,
		"attitude_rate_limit_rad_s": attitude_rate_limit_rad_s,
		"reference_area_m2": reference_area_m2,
		"powered": powered,
		"simulation_time_s": simulation_time_s,
		"flight_phase": flight_phase,
		"max_q_pa": max_q_pa,
		"max_aerodynamic_deceleration_m_s2": max_aerodynamic_deceleration_m_s2,
		"acceleration_m_s2": [acceleration_m_s2.x, acceleration_m_s2.y],
		"angular_acceleration_rad_s2": angular_acceleration_rad_s2,
		"body_length_m": body_length_m,
		"maximum_angular_acceleration_rad_s2": maximum_angular_acceleration_rad_s2,
		"angular_response_gain": angular_response_gain,
		"aerodynamic_moment_coefficient": aerodynamic_moment_coefficient,
		"last_throttle_command": last_throttle_command,
		"last_gimbal_command_rad": last_gimbal_command_rad
	}

func from_dict(data: Dictionary) -> bool:
	var position_data: Array = data.get("position_m", [0.0, 0.0])
	var velocity_data: Array = data.get("velocity_m_s", [0.0, 0.0])
	var acceleration_data: Array = data.get("acceleration_m_s2", [0.0, 0.0])
	if position_data.size() != 2 or velocity_data.size() != 2 or acceleration_data.size() != 2:
		return false
	position_m = Vector2(float(position_data[0]), float(position_data[1]))
	velocity_m_s = Vector2(float(velocity_data[0]), float(velocity_data[1]))
	acceleration_m_s2 = Vector2(float(acceleration_data[0]), float(acceleration_data[1]))
	attitude_rad = float(data.get("attitude_rad", 0.0))
	thrust_direction_rad = float(data.get("thrust_direction_rad", attitude_rad))
	angular_velocity_rad_s = float(data.get("angular_velocity_rad_s", 0.0))
	axial_roll_rad = wrapf(float(data.get("axial_roll_rad", 0.0)), -PI, PI)
	axial_roll_rate_rad_s = clampf(float(data.get("axial_roll_rate_rad_s", 0.0)), -axial_roll_rate_limit_rad_s, axial_roll_rate_limit_rad_s)
	dry_mass_kg = maxf(1.0, float(data.get("dry_mass_kg", 1.0)))
	propellant_kg = maxf(0.0, float(data.get("propellant_kg", 0.0)))
	thrust_vacuum_n = maxf(0.0, float(data.get("thrust_vacuum_n", 0.0)))
	thrust_sea_level_n = maxf(0.0, float(data.get("thrust_sea_level_n", 0.0)))
	last_effective_thrust_n = maxf(0.0, float(data.get("last_effective_thrust_n", 0.0)))
	specific_impulse_s = maxf(1.0, float(data.get("specific_impulse_s", 330.0)))
	specific_impulse_sea_level_s = maxf(0.0, float(data.get("specific_impulse_sea_level_s", 0.0)))
	last_effective_specific_impulse_s = maxf(0.0, float(data.get("last_effective_specific_impulse_s", specific_impulse_s)))
	drag_coefficient = maxf(0.0, float(data.get("drag_coefficient", 0.35)))
	lift_slope_per_rad = float(data.get("lift_slope_per_rad", 1.2))
	maximum_lift_coefficient = maxf(0.0, float(data.get("maximum_lift_coefficient", 1.5)))
	angle_of_attack_rad = float(data.get("angle_of_attack_rad", 0.0))
	lift_coefficient = float(data.get("lift_coefficient", 0.0))
	attitude_rate_limit_rad_s = maxf(0.0, float(data.get("attitude_rate_limit_rad_s", 0.45)))
	reference_area_m2 = maxf(0.0, float(data.get("reference_area_m2", 60.0)))
	powered = bool(data.get("powered", false))
	simulation_time_s = maxf(0.0, float(data.get("simulation_time_s", 0.0)))
	flight_phase = str(data.get("flight_phase", "PAD"))
	max_q_pa = maxf(0.0, float(data.get("max_q_pa", 0.0)))
	max_aerodynamic_deceleration_m_s2 = maxf(0.0, float(data.get("max_aerodynamic_deceleration_m_s2", 0.0)))
	angular_acceleration_rad_s2 = float(data.get("angular_acceleration_rad_s2", 0.0))
	body_length_m = maxf(1.0, float(data.get("body_length_m", 50.0)))
	maximum_angular_acceleration_rad_s2 = maxf(0.01, float(data.get("maximum_angular_acceleration_rad_s2", 0.65)))
	angular_response_gain = maxf(0.0, float(data.get("angular_response_gain", 2.5)))
	aerodynamic_moment_coefficient = float(data.get("aerodynamic_moment_coefficient", 0.04))
	last_throttle_command = clampf(float(data.get("last_throttle_command", 0.0)), 0.0, 1.0)
	last_gimbal_command_rad = float(data.get("last_gimbal_command_rad", 0.0))
	return true
