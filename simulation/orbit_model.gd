class_name OrbitModel
extends RefCounted
## Planar two-body orbital utilities in SI units. Central body is Earth by default.

const MU_EARTH_M3_S2 := 3.986004418e14
const EARTH_RADIUS_M := 6371000.0

static func specific_energy_j_kg(position_m: Vector2, velocity_m_s: Vector2, mu: float = MU_EARTH_M3_S2) -> float:
	var radius := position_m.length()
	if radius <= 0.0 or mu <= 0.0:
		return 0.0
	return 0.5 * velocity_m_s.length_squared() - mu / radius

static func specific_angular_momentum_m2_s(position_m: Vector2, velocity_m_s: Vector2) -> float:
	return position_m.x * velocity_m_s.y - position_m.y * velocity_m_s.x

static func eccentricity(position_m: Vector2, velocity_m_s: Vector2, mu: float = MU_EARTH_M3_S2) -> float:
	var radius := position_m.length()
	if radius <= 0.0 or mu <= 0.0:
		return 0.0
	var energy := specific_energy_j_kg(position_m, velocity_m_s, mu)
	var angular_momentum := specific_angular_momentum_m2_s(position_m, velocity_m_s)
	var e_squared := 1.0 + (2.0 * energy * angular_momentum * angular_momentum) / (mu * mu)
	return sqrt(maxf(0.0, e_squared))

static func semi_major_axis_m(position_m: Vector2, velocity_m_s: Vector2, mu: float = MU_EARTH_M3_S2) -> float:
	var energy := specific_energy_j_kg(position_m, velocity_m_s, mu)
	if absf(energy) < 0.000001:
		return INF
	return -mu / (2.0 * energy)

static func apsides_altitude_m(position_m: Vector2, velocity_m_s: Vector2, body_radius_m: float = EARTH_RADIUS_M, mu: float = MU_EARTH_M3_S2) -> Dictionary:
	var a := semi_major_axis_m(position_m, velocity_m_s, mu)
	var e := eccentricity(position_m, velocity_m_s, mu)
	if is_inf(a) or a <= 0.0 or e >= 1.0:
		return {"valid": false, "apoapsis_altitude_m": null, "periapsis_altitude_m": null, "eccentricity": e}
	var apo := a * (1.0 + e) - body_radius_m
	var peri := a * (1.0 - e) - body_radius_m
	return {"valid": true, "apoapsis_altitude_m": apo, "periapsis_altitude_m": peri, "eccentricity": e, "semi_major_axis_m": a}

static func circular_velocity_m_s(radius_m: float, mu: float = MU_EARTH_M3_S2) -> float:
	if radius_m <= 0.0 or mu <= 0.0:
		return 0.0
	return sqrt(mu / radius_m)

static func vis_viva_velocity_m_s(radius_m: float, semi_major_axis_m_value: float, mu: float = MU_EARTH_M3_S2) -> float:
	if radius_m <= 0.0 or semi_major_axis_m_value <= 0.0 or mu <= 0.0:
		return 0.0
	var speed_squared := mu * (2.0 / radius_m - 1.0 / semi_major_axis_m_value)
	return sqrt(maxf(0.0, speed_squared))
