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
