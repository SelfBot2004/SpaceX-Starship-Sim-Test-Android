extends RefCounted
class_name OceanRecoveryModel

# Thresholds are gameplay classification limits, not published SpaceX acceptance criteria.
const SOFT_VERTICAL_SPEED_M_S := 8.0
const SOFT_LATERAL_SPEED_M_S := 3.0
const SOFT_ATTITUDE_ERROR_DEG := 15.0
const SOFT_ANGULAR_RATE_RAD_S := 0.25
const LOSS_VERTICAL_SPEED_M_S := 14.0
const LOSS_LATERAL_SPEED_M_S := 8.0
const LOSS_ATTITUDE_ERROR_DEG := 35.0
const LOSS_ANGULAR_RATE_RAD_S := 0.80


static func evaluate_impact(vertical_speed_m_s: float, lateral_speed_m_s: float, attitude_error_degrees: float, angular_rate_rad_s: float) -> Dictionary:
	var vertical := absf(vertical_speed_m_s)
	var lateral := absf(lateral_speed_m_s)
	var attitude := absf(attitude_error_degrees)
	var angular := absf(angular_rate_rad_s)
	if vertical >= LOSS_VERTICAL_SPEED_M_S or lateral >= LOSS_LATERAL_SPEED_M_S or attitude >= LOSS_ATTITUDE_ERROR_DEG or angular >= LOSS_ANGULAR_RATE_RAD_S:
		return {
			"outcome":"LOST_AT_SEA",
			"damage_fraction":1.0,
			"remains_afloat":false,
			"evidence_class":"GAME_DESIGN"
		}
	var soft := vertical <= SOFT_VERTICAL_SPEED_M_S and lateral <= SOFT_LATERAL_SPEED_M_S and attitude <= SOFT_ATTITUDE_ERROR_DEG and angular <= SOFT_ANGULAR_RATE_RAD_S
	var damage := 0.0
	if not soft:
		damage = clampf(maxf(vertical/LOSS_VERTICAL_SPEED_M_S,maxf(lateral/LOSS_LATERAL_SPEED_M_S,maxf(attitude/LOSS_ATTITUDE_ERROR_DEG,angular/LOSS_ANGULAR_RATE_RAD_S))),0.25,0.95)
	return {
		"outcome":"CONTROLLED_SPLASHDOWN" if soft else "HARD_SPLASHDOWN",
		"damage_fraction":damage,
		"remains_afloat":true,
		"evidence_class":"GAME_DESIGN"
	}


static func buoyancy_force_n(vehicle_mass_kg: float, gravity_m_s2: float, immersion_fraction: float) -> float:
	return maxf(vehicle_mass_kg,0.0) * maxf(gravity_m_s2,0.0) * clampf(immersion_fraction,0.0,1.0)
