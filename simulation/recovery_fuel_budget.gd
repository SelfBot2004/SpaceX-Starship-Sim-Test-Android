class_name RecoveryFuelBudget
extends RefCounted
## Ideal rocket-equation estimate for a requested recovery correction.
## This is a diagnostic budget, not a full trajectory optimiser or a guarantee of catch feasibility.

const STANDARD_GRAVITY_M_S2 := 9.80665

static func evaluate(dry_mass_kg: float, propellant_kg: float, specific_impulse_s: float, requested_delta_v_m_s: float, available_thrust_n: float = 0.0, available_engine_count: int = 0) -> Dictionary:
	if not is_finite(dry_mass_kg) or not is_finite(propellant_kg) or not is_finite(specific_impulse_s) or not is_finite(requested_delta_v_m_s) or not is_finite(available_thrust_n):
		return _unavailable("NON_FINITE_INPUT")
	if dry_mass_kg <= 0.0 or propellant_kg < 0.0 or specific_impulse_s <= 0.0 or requested_delta_v_m_s < 0.0 or available_thrust_n < 0.0 or available_engine_count < 0:
		return _unavailable("MISSING_OR_INVALID_MASS_ISP_OR_DELTA_V")
	var wet_mass_kg := dry_mass_kg + propellant_kg
	var effective_exhaust_velocity_m_s := specific_impulse_s * STANDARD_GRAVITY_M_S2
	var available_delta_v_m_s := effective_exhaust_velocity_m_s * log(wet_mass_kg / dry_mass_kg)
	var required_propellant_kg := dry_mass_kg * (exp(requested_delta_v_m_s / effective_exhaust_velocity_m_s) - 1.0)
	var propellant_margin_kg := propellant_kg - required_propellant_kg
	var feasible := propellant_margin_kg >= -0.001
	var mass_flow_kg_s := available_thrust_n / effective_exhaust_velocity_m_s if available_thrust_n > 0.0 else 0.0
	var burn_duration_s := required_propellant_kg / mass_flow_kg_s if mass_flow_kg_s > 0.0 else -1.0
	return {
		"status": "FEASIBLE_FOR_REQUESTED_CORRECTION" if feasible else "INSUFFICIENT_PROPELLANT_FOR_REQUESTED_CORRECTION",
		"scope": "CURRENT_GUIDANCE_CORRECTION_ONLY",
		"available_delta_v_m_s": available_delta_v_m_s,
		"requested_delta_v_m_s": requested_delta_v_m_s,
		"estimated_propellant_required_kg": required_propellant_kg,
		"remaining_propellant_margin_kg": propellant_margin_kg,
		"available_thrust_n": available_thrust_n,
		"available_engine_count": available_engine_count,
		"estimated_burn_duration_s": burn_duration_s,
		"feasible": feasible,
		"model": "IDEAL_ROCKET_EQUATION"
	}

static func _unavailable(reason: String) -> Dictionary:
	return {
		"status": "UNAVAILABLE",
		"scope": "CURRENT_GUIDANCE_CORRECTION_ONLY",
		"reason": reason,
		"available_delta_v_m_s": 0.0,
		"requested_delta_v_m_s": 0.0,
		"estimated_propellant_required_kg": 0.0,
		"remaining_propellant_margin_kg": 0.0,
		"available_thrust_n": 0.0,
		"available_engine_count": 0,
		"estimated_burn_duration_s": -1.0,
		"feasible": false,
		"model": "IDEAL_ROCKET_EQUATION"
	}
