class_name FlightModel
extends RefCounted
## Small, deterministic SI-unit helpers for the 2D flight simulation.
## Pure functions only: no scene tree, rendering, global state or frame timing.

const STANDARD_GRAVITY := 9.80665
const EARTH_MU := 3.986004418e14
const EARTH_RADIUS_M := 6371000.0
const EARTH_ROTATION_RATE_RAD_S := 7.2921159e-5
const SEA_LEVEL_DENSITY_KG_M3 := 1.225
const SCALE_HEIGHT_M := 8500.0

static func launch_site_rotation_speed_m_s(latitude_deg: float, altitude_m: float = 0.0) -> float:
	var radius := EARTH_RADIUS_M + maxf(0.0, altitude_m)
	return EARTH_ROTATION_RATE_RAD_S * radius * cos(deg_to_rad(clampf(latitude_deg, -90.0, 90.0)))

static func atmospheric_density_kg_m3(altitude_m: float) -> float:
	if altitude_m >= 100000.0:
		return 0.0
	return SEA_LEVEL_DENSITY_KG_M3 * exp(-maxf(0.0, altitude_m) / SCALE_HEIGHT_M)

static func remaining_propellant(current_mass_kg: float, mass_flow_kg_s: float, delta_time_s: float) -> float:
	return maxf(0.0, current_mass_kg - maxf(0.0, mass_flow_kg_s) * maxf(0.0, delta_time_s))

static func acceleration_from_thrust(thrust_n: float, total_mass_kg: float) -> float:
	if total_mass_kg <= 0.0:
		return 0.0
	return maxf(0.0, thrust_n) / total_mass_kg

static func drag_force_n(air_density_kg_m3: float, speed_m_s: float, drag_coefficient: float, reference_area_m2: float) -> float:
	var density := maxf(0.0, air_density_kg_m3)
	var speed := absf(speed_m_s)
	var coefficient := maxf(0.0, drag_coefficient)
	var area := maxf(0.0, reference_area_m2)
	return 0.5 * density * speed * speed * coefficient * area

static func gravitational_acceleration_m_s2(gravitational_parameter_m3_s2: float, radius_m: float) -> float:
	if radius_m <= 0.0:
		return 0.0
	return maxf(0.0, gravitational_parameter_m3_s2) / (radius_m * radius_m)

static func rocket_equation_delta_v_m_s(specific_impulse_s: float, initial_mass_kg: float, final_mass_kg: float) -> float:
	if specific_impulse_s <= 0.0 or initial_mass_kg <= 0.0 or final_mass_kg <= 0.0 or final_mass_kg > initial_mass_kg:
		return 0.0
	return STANDARD_GRAVITY * specific_impulse_s * log(initial_mass_kg / final_mass_kg)
