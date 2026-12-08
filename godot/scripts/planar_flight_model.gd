extends RefCounted
class_name PlanarFlightModel

const STANDARD_GRAVITY_M_S2 := 9.80665

# Integrates one bounded simulation step. Callers own the fixed-step accumulator;
# rendering frame rate and camera transforms must never call or modify this state.
static func step(state: PlanarFlightState, inputs: Dictionary, delta_s: float) -> void:
	var dt := clampf(delta_s, 0.0, 0.1)
	if dt <= 0.0:
		return

	var mass := maxf(state.mass_kg, 0.001)
	var gravity := maxf(float(inputs.get("gravity_m_s2", 9.81)), 0.0)
	var throttle := clampf(float(inputs.get("throttle", 0.0)), 0.0, 1.0)
	var requested_thrust := maxf(float(inputs.get("thrust_n", 0.0)), 0.0) * throttle
	var isp := maxf(float(inputs.get("specific_impulse_s", 0.0)), 0.0)
	var effective_thrust := 0.0
	var consumed_propellant := 0.0
	if requested_thrust > 0.0 and isp > 0.0 and state.propellant_mass_kg > 0.0:
		var requested_mass_flow := requested_thrust / (isp * STANDARD_GRAVITY_M_S2)
		var burn_duration := state.propellant_mass_kg / requested_mass_flow
		var powered_duration := minf(dt, burn_duration)
		# Average thrust over the step accounts for an engine shutting down when
		# the remaining propellant is exhausted part-way through the integration.
		effective_thrust = requested_thrust * powered_duration / dt
		consumed_propellant = minf(requested_mass_flow * powered_duration, state.propellant_mass_kg)

	var thrust_direction := Vector2(sin(state.attitude_rad), cos(state.attitude_rad))
	var total_force := thrust_direction * effective_thrust
	total_force += Vector2.DOWN * (mass * gravity)

	var wind: Vector2 = inputs.get("wind_velocity_m_s", Vector2.ZERO)
	var relative_velocity := state.velocity_m_s - wind
	var relative_speed := relative_velocity.length()
	var altitude := maxf(state.position_m.y, 0.0)
	var sea_level_density := maxf(float(inputs.get("sea_level_density_kg_m3", 1.225)), 0.0)
	var scale_height := maxf(float(inputs.get("scale_height_m", 8500.0)), 1.0)
	var density := sea_level_density * exp(-altitude / scale_height)
	var drag_coefficient := maxf(float(inputs.get("drag_coefficient", 0.0)), 0.0)
	var reference_area := maxf(float(inputs.get("reference_area_m2", 0.0)), 0.0)
	if relative_speed > 0.0001:
		var drag_n := 0.5 * density * drag_coefficient * reference_area * relative_speed * relative_speed
		total_force -= relative_velocity / relative_speed * drag_n

	# Signed lift is available for controlled planar tests. This is a tunable
	# approximation, not a validated aerodynamic model.
	if relative_speed > 0.0001:
		var vehicle_axis_angle := PI * 0.5 - state.attitude_rad
		var flight_path_angle := atan2(relative_velocity.y, relative_velocity.x)
		var angle_of_attack := wrapf(vehicle_axis_angle - flight_path_angle, -PI, PI)
		var lift_slope := float(inputs.get("lift_slope_per_rad", 0.0))
		var lift_coefficient := clampf(angle_of_attack * lift_slope, -2.0, 2.0)
		var lift_n := 0.5 * density * relative_speed * relative_speed * reference_area * lift_coefficient
		var lift_direction := Vector2(-relative_velocity.y, relative_velocity.x) / relative_speed
		total_force += lift_direction * lift_n

	var max_rate := maxf(float(inputs.get("max_attitude_rate_rad_s", 0.0)), 0.0)
	var max_angular_acceleration := maxf(float(inputs.get("max_angular_acceleration_rad_s2", 0.0)), 0.0)
	var attitude_command := clampf(float(inputs.get("attitude_command", 0.0)), -1.0, 1.0)
	var target_rate := attitude_command * max_rate
	var angular_acceleration := clampf(
		(target_rate - state.angular_velocity_rad_s) / dt,
		-max_angular_acceleration,
		max_angular_acceleration
	)
	state.angular_velocity_rad_s += angular_acceleration * dt
	state.angular_velocity_rad_s = clampf(state.angular_velocity_rad_s, -max_rate, max_rate)
	state.attitude_rad = wrapf(state.attitude_rad + state.angular_velocity_rad_s * dt, -PI, PI)

	var acceleration := total_force / mass
	state.velocity_m_s += acceleration * dt
	state.position_m += state.velocity_m_s * dt

	if consumed_propellant > 0.0:
		state.propellant_mass_kg = maxf(state.propellant_mass_kg - consumed_propellant, 0.0)
		state.mass_kg = maxf(state.dry_mass_kg, 0.001) + state.propellant_mass_kg

static func clone_state(source: PlanarFlightState) -> PlanarFlightState:
	var copy := PlanarFlightState.new()
	copy.position_m = source.position_m
	copy.velocity_m_s = source.velocity_m_s
	copy.attitude_rad = source.attitude_rad
	copy.angular_velocity_rad_s = source.angular_velocity_rad_s
	copy.dry_mass_kg = source.dry_mass_kg
	copy.propellant_mass_kg = source.propellant_mass_kg
	copy.mass_kg = source.mass_kg
	copy.visual_axial_roll_rad = source.visual_axial_roll_rad
	return copy
