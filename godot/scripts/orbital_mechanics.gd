extends RefCounted
class_name OrbitalMechanics

const EARTH_MU_M3_S2: float = 3.986004418e14
const EARTH_MEAN_RADIUS_M: float = 6371008.8

static func gravitational_acceleration(position_m: Vector3, mu_m3_s2: float = EARTH_MU_M3_S2) -> Vector3:
	var radius := position_m.length()
	if radius <= 1.0:
		return Vector3.ZERO
	return -position_m.normalized() * maxf(mu_m3_s2, 0.0) / (radius * radius)

# Velocity-Verlet two-body propagation. Suitable as a deterministic baseline, not a precision ephemeris.
static func propagate_two_body(position_m: Vector3, velocity_m_s: Vector3, delta_s: float, mu_m3_s2: float = EARTH_MU_M3_S2) -> Dictionary:
	if delta_s <= 0.0 or position_m.length() <= 1.0:
		return {"position_m": position_m, "velocity_m_s": velocity_m_s, "valid": false}
	var acceleration_0 := gravitational_acceleration(position_m, mu_m3_s2)
	var next_position := position_m + velocity_m_s * delta_s + 0.5 * acceleration_0 * delta_s * delta_s
	var acceleration_1 := gravitational_acceleration(next_position, mu_m3_s2)
	var next_velocity := velocity_m_s + 0.5 * (acceleration_0 + acceleration_1) * delta_s
	return {
		"position_m": next_position,
		"velocity_m_s": next_velocity,
		"valid": true,
		"model": "earth_central_two_body_velocity_verlet",
		"evidence_class": "game_designed_approximation"
	}

static func circular_speed_m_s(radius_from_centre_m: float, mu_m3_s2: float = EARTH_MU_M3_S2) -> float:
	var radius := maxf(radius_from_centre_m, 1.0)
	return sqrt(maxf(mu_m3_s2, 0.0) / radius)

static func specific_orbital_energy_j_kg(position_m: Vector3, velocity_m_s: Vector3, mu_m3_s2: float = EARTH_MU_M3_S2) -> float:
	var radius := maxf(position_m.length(), 1.0)
	return 0.5 * velocity_m_s.length_squared() - maxf(mu_m3_s2, 0.0) / radius
