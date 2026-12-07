extends RefCounted
class_name FlightModel

static func air_density(altitude_m: float, sea_level_density_kg_m3: float = 1.225, scale_height_m: float = 8500.0) -> float:
	var altitude := maxf(altitude_m, 0.0)
	var scale_height := maxf(scale_height_m, 1.0)
	return sea_level_density_kg_m3 * exp(-altitude / scale_height)


static func drag_magnitude(speed_m_s: float, altitude_m: float, drag_coefficient: float, reference_area_m2: float, sea_level_density_kg_m3: float = 1.225, scale_height_m: float = 8500.0) -> float:
	var speed := maxf(speed_m_s, 0.0)
	var density := air_density(altitude_m, sea_level_density_kg_m3, scale_height_m)
	return 0.5 * density * maxf(drag_coefficient, 0.0) * maxf(reference_area_m2, 0.0) * speed * speed


static func aerodynamic_drag_force(air_velocity: Vector3, altitude_m: float, drag_coefficient: float, reference_area_m2: float, sea_level_density_kg_m3: float = 1.225, scale_height_m: float = 8500.0) -> Vector3:
	var speed := air_velocity.length()
	if speed <= 0.0001:
		return Vector3.ZERO
	return -air_velocity.normalized() * drag_magnitude(speed,altitude_m,drag_coefficient,reference_area_m2,sea_level_density_kg_m3,scale_height_m)


static func dynamic_pressure(air_speed_m_s: float, altitude_m: float, sea_level_density_kg_m3: float = 1.225, scale_height_m: float = 8500.0) -> float:
	return 0.5 * air_density(altitude_m,sea_level_density_kg_m3,scale_height_m) * maxf(air_speed_m_s,0.0) * maxf(air_speed_m_s,0.0)


static func total_thrust(engine_count: int, thrust_per_engine_n: float, throttle: float) -> float:
	return float(maxi(engine_count, 0)) * maxf(thrust_per_engine_n, 0.0) * clampf(throttle, 0.0, 1.0)


static func pressure_interpolated_engine_thrust(sea_level_thrust_n: float, vacuum_thrust_n: float, ambient_pressure_pa: float, sea_level_pressure_pa: float = 101325.0) -> float:
	# Linear pressure interpolation is a lightweight game proxy, not a measured Raptor thrust curve.
	var pressure_fraction := clampf(ambient_pressure_pa/maxf(sea_level_pressure_pa,1.0),0.0,1.0)
	return lerpf(maxf(vacuum_thrust_n,0.0),maxf(sea_level_thrust_n,0.0),pressure_fraction)


static func vertical_acceleration(thrust_n: float, mass_kg: float, gravity_m_s2: float = 9.81) -> float:
	var safe_mass := maxf(mass_kg, 0.001)
	return thrust_n / safe_mass - gravity_m_s2


static func vertical_hold_torque(current_up: Vector3, angular_velocity: Vector3, gain: float, damping: float) -> Vector3:
	var safe_up := current_up.normalized()
	var attitude_error := safe_up.cross(Vector3.UP)
	return attitude_error * maxf(gain, 0.0) - angular_velocity * maxf(damping, 0.0)


static func mass_flow_rate(thrust_n: float, specific_impulse_s: float, standard_gravity_m_s2: float = 9.80665) -> float:
	var effective_isp := maxf(specific_impulse_s, 0.001)
	return maxf(thrust_n, 0.0) / (effective_isp * standard_gravity_m_s2)



static func vertical_controller_throttle(mass_kg: float, gravity_m_s2: float, desired_acceleration_m_s2: float, available_thrust_n: float) -> float:
	var safe_mass := maxf(mass_kg, 0.001)
	var required_thrust := safe_mass * maxf(gravity_m_s2 + desired_acceleration_m_s2, 0.0)
	var safe_available := maxf(available_thrust_n, 0.001)
	return clampf(required_thrust / safe_available, 0.0, 1.0)


static func flip_initiation_altitude_m(vertical_speed_m_s: float, gravity_m_s2: float = 9.81, rotation_time_s: float = 3.5, braking_accel_m_s2: float = 4.0, margin_m: float = 180.0) -> float:
	# Conservative kinematic estimate: braking distance plus altitude lost while rotating.
	var descent_speed := absf(minf(vertical_speed_m_s,0.0))
	var safe_braking_accel := maxf(braking_accel_m_s2,0.5)
	var braking_distance := descent_speed*descent_speed/(2.0*safe_braking_accel)
	var rotation_distance := descent_speed*maxf(rotation_time_s,0.0)
	var gravity_margin := maxf(gravity_m_s2,0.0)*maxf(rotation_time_s,0.0)*maxf(rotation_time_s,0.0)*0.08
	return clampf(maxf(1200.0,braking_distance+rotation_distance+maxf(margin_m,0.0)+gravity_margin),1200.0,2200.0)


static func landing_descent_speed(altitude_m: float, terminal_speed_m_s: float = 6.0, touchdown_speed_m_s: float = 0.8, flare_height_m: float = 35.0) -> float:
	var altitude := maxf(altitude_m, 0.0)
	var blend := clampf(altitude / maxf(flare_height_m, 0.1), 0.0, 1.0)
	return -lerpf(touchdown_speed_m_s, terminal_speed_m_s, blend)


static func atmospheric_wind_velocity(speed_m_s: float, direction_degrees: float) -> Vector3:
	var radians := deg_to_rad(direction_degrees)
	return Vector3(sin(radians), 0.0, cos(radians)) * maxf(speed_m_s, 0.0)


static func atmosphere_state(altitude_m: float, sea_level_density_kg_m3: float = 1.225, scale_height_m: float = 8500.0) -> Dictionary:
	# Compact ISA-inspired temperature profile with a configurable exponential density profile.
	# Pressure is derived from rho*R*T so the returned state is internally consistent.
	var altitude := maxf(altitude_m,0.0)
	var temperature := maxf(216.65,288.15-0.0065*minf(altitude,11000.0))
	var density := air_density(altitude,sea_level_density_kg_m3,scale_height_m)
	var pressure := density*287.05*temperature
	var sound_speed := sqrt(1.4*287.05*temperature)
	return {"temperature_k":temperature,"density_kg_m3":density,"pressure_pa":pressure,"speed_of_sound_m_s":sound_speed}


static func convective_heat_flux(speed_m_s: float, density_kg_m3: float, nose_radius_m: float = 4.5) -> float:
	# Sutton-Graves-style Earth-air stagnation heating trend proxy; not a TPS certification model.
	var speed := maxf(speed_m_s,0.0)
	var density := maxf(density_kg_m3,0.0)
	var radius := maxf(nose_radius_m,0.05)
	return 1.83e-4*sqrt(density/radius)*speed*speed*speed
