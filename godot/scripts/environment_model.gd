extends RefCounted
class_name EnvironmentModel

const SEA_LEVEL_DENSITY_KG_M3: float = 1.225
const SEA_LEVEL_PRESSURE_PA: float = 101325.0
const SEA_LEVEL_TEMPERATURE_K: float = 288.15
const AIR_GAS_CONSTANT_J_KG_K: float = 287.05

# Exponential density is an explicitly simplified baseline, not a forecast or high-altitude atmosphere model.
static func density_kg_m3(altitude_m: float, scale_height_m: float = 8500.0) -> float:
	return SEA_LEVEL_DENSITY_KG_M3 * exp(-maxf(altitude_m, 0.0) / maxf(scale_height_m, 1.0))

static func temperature_k(altitude_m: float) -> float:
	var altitude := maxf(altitude_m, 0.0)
	return maxf(216.65, SEA_LEVEL_TEMPERATURE_K - 0.0065 * minf(altitude, 11000.0))

static func state_at_altitude(altitude_m: float) -> Dictionary:
	var temperature := temperature_k(altitude_m)
	var density := density_kg_m3(altitude_m)
	var pressure := density * AIR_GAS_CONSTANT_J_KG_K * temperature
	return {
		"altitude_m": maxf(altitude_m, 0.0),
		"temperature_k": temperature,
		"density_kg_m3": density,
		"pressure_pa": pressure,
		"model": "exponential_density_isa_inspired_temperature",
		"evidence_class": "game_designed_approximation"
	}

static func wind_velocity(speed_m_s: float, direction_from_degrees: float) -> Vector3:
	var radians := deg_to_rad(direction_from_degrees)
	return Vector3(-sin(radians), 0.0, -cos(radians)) * maxf(speed_m_s, 0.0)

static func dynamic_pressure_pa(air_velocity_m_s: Vector3, altitude_m: float) -> float:
	return 0.5 * density_kg_m3(altitude_m) * air_velocity_m_s.length_squared()
