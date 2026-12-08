extends RefCounted
class_name FlightModel

static func atmospheric_pressure(altitude_m: float, sea_level_pressure_pa: float = 101325.0, scale_height_m: float = 8500.0) -> float:
	return maxf(sea_level_pressure_pa,0.0) * exp(-maxf(altitude_m,0.0) / maxf(scale_height_m,1.0))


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


static func landing_descent_speed(altitude_m: float, terminal_speed_m_s: float = 6.0, touchdown_speed_m_s: float = 0.8, flare_height_m: float = 35.0) -> float:
	var altitude := maxf(altitude_m, 0.0)
	var blend := clampf(altitude / maxf(flare_height_m, 0.1), 0.0, 1.0)
	return -lerpf(touchdown_speed_m_s, terminal_speed_m_s, blend)


static func atmospheric_wind_velocity(speed_m_s: float, direction_degrees: float) -> Vector3:
	var radians := deg_to_rad(direction_degrees)
	return Vector3(sin(radians), 0.0, cos(radians)) * maxf(speed_m_s, 0.0)
