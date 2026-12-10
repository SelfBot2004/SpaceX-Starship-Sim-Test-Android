class_name RecoveryFuelBudget
extends RefCounted
## Ideal rocket-equation estimate for a requested recovery correction.
## This is a diagnostic budget, not a full trajectory optimiser or a guarantee of catch feasibility.

const STANDARD_GRAVITY_M_S2 := 9.80665
const FlightModelRef = preload("res://simulation/flight_model.gd")

## Short-horizon diagnostic forecast only: no thrust, no lift/grid-fin force and fixed vehicle drag properties.
static func forecast_ballistic_descent(position_m: Vector2, velocity_m_s: Vector2, mass_kg: float, drag_coefficient: float, reference_area_m2: float, duration_s: float, catch_altitude_m: float = 50.0, segments: int = 16) -> Dictionary:
	if not is_finite(position_m.x) or not is_finite(position_m.y) or not is_finite(velocity_m_s.x) or not is_finite(velocity_m_s.y):
		return {"available": false, "reason": "NON_FINITE_STATE"}
	if not is_finite(mass_kg) or not is_finite(drag_coefficient) or not is_finite(reference_area_m2) or not is_finite(duration_s) or not is_finite(catch_altitude_m):
		return {"available": false, "reason": "NON_FINITE_INPUT"}
	if mass_kg <= 0.0 or drag_coefficient < 0.0 or reference_area_m2 <= 0.0 or duration_s <= 0.0 or catch_altitude_m < 0.0:
		return {"available": false, "reason": "INVALID_FORECAST_INPUT"}
	var forecast_position := position_m
	var forecast_velocity := velocity_m_s
	var drag_delta_v := Vector2.ZERO
	var gravity_delta_v := Vector2.ZERO
	var sample_count := clampi(segments, 8, 64)
	var forecast_horizon_s := minf(duration_s, 180.0)
	var dt := forecast_horizon_s / float(sample_count)
	var elapsed_s := 0.0
	var reached_catch_altitude := forecast_position.y <= catch_altitude_m
	for sample_index in range(sample_count):
		if reached_catch_altitude:
			break
		var altitude := maxf(0.0, forecast_position.y)
		var radius := FlightModelRef.EARTH_RADIUS_M + altitude
		var gravity := FlightModelRef.EARTH_MU / (radius * radius)
		var speed := forecast_velocity.length()
		var density := FlightModelRef.atmospheric_density_kg_m3(altitude)
		var drag_acceleration := Vector2.ZERO
		if speed > 0.001:
			var drag_force := FlightModelRef.drag_force_n(density, speed, drag_coefficient, reference_area_m2)
			drag_acceleration = -forecast_velocity / speed * drag_force / mass_kg
		var gravity_acceleration := Vector2(0.0, -gravity)
		var curvature_acceleration := Vector2(
			-forecast_velocity.x * forecast_velocity.y / radius,
			forecast_velocity.x * forecast_velocity.x / radius
		)
		drag_delta_v += drag_acceleration * dt
		gravity_delta_v += gravity_acceleration * dt
		forecast_velocity += (drag_acceleration + gravity_acceleration + curvature_acceleration) * dt
		forecast_position.x += forecast_velocity.x * dt * FlightModelRef.EARTH_RADIUS_M / radius
		forecast_position.y += forecast_velocity.y * dt
		elapsed_s += dt
		if forecast_position.y <= catch_altitude_m:
			forecast_position.y = catch_altitude_m
			reached_catch_altitude = true
	return {
		"available": true,
		"model": "BALLISTIC_2D_NO_THRUST",
		"reached_catch_altitude": reached_catch_altitude,
		"predicted_position_m": [forecast_position.x, forecast_position.y],
		"predicted_velocity_m_s": [forecast_velocity.x, forecast_velocity.y],
		"predicted_speed_m_s": forecast_velocity.length(),
		"predicted_downrange_m": forecast_position.x,
		"drag_delta_v_m_s": [drag_delta_v.x, drag_delta_v.y],
		"gravity_delta_v_m_s": [gravity_delta_v.x, gravity_delta_v.y],
		"forecast_duration_s": elapsed_s,
		"forecast_horizon_truncated": duration_s > forecast_horizon_s and not reached_catch_altitude,
		"segments_used": sample_count
	}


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

## Lower-bound fuel estimate to correct the no-thrust ballistic forecast's terminal velocity.
## It deliberately does not claim positional/catch feasibility or include powered trajectory optimisation.
static func evaluate_ballistic_terminal_budget(dry_mass_kg: float, propellant_kg: float, specific_impulse_s: float, available_thrust_n: float, available_engine_count: int, forecast: Dictionary, target_velocity_m_s: Vector2, catch_speed_m_s: float, target_downrange_m: float, catch_radius_m: float, attitude_turn_time_s: float = 0.0, horizontal_braking_distance_m: float = 0.0) -> Dictionary:
	if not bool(forecast.get("available", false)) or not bool(forecast.get("reached_catch_altitude", false)):
		return {"status": "FORECAST_INCOMPLETE", "scope": "BALLISTIC_TERMINAL_VELOCITY_LOWER_BOUND", "feasible": false, "reason": str(forecast.get("reason", "CATCH_ALTITUDE_NOT_REACHED")), "model": str(forecast.get("model", "BALLISTIC_2D_NO_THRUST"))}
	var velocity_data: Variant = forecast.get("predicted_velocity_m_s", [])
	var position_data: Variant = forecast.get("predicted_position_m", [])
	if not velocity_data is Array or velocity_data.size() != 2 or not position_data is Array or position_data.size() != 2 or catch_speed_m_s < 0.0 or catch_radius_m <= 0.0:
		return {"status": "UNAVAILABLE", "scope": "BALLISTIC_TERMINAL_VELOCITY_LOWER_BOUND", "feasible": false, "reason": "INVALID_TERMINAL_TARGET", "model": str(forecast.get("model", "BALLISTIC_2D_NO_THRUST"))}
	var predicted_velocity := Vector2(float(velocity_data[0]), float(velocity_data[1]))
	var predicted_position := Vector2(float(position_data[0]), float(position_data[1]))
	var terminal_velocity_error := predicted_velocity - target_velocity_m_s
	var requested_delta_v := maxf(0.0, terminal_velocity_error.length() - catch_speed_m_s)
	var budget := evaluate(dry_mass_kg, propellant_kg, specific_impulse_s, requested_delta_v, available_thrust_n, available_engine_count)
	var downrange_error := predicted_position.x - target_downrange_m
	if not is_finite(horizontal_braking_distance_m) or horizontal_braking_distance_m < 0.0:
		return {"status": "UNAVAILABLE", "scope": "BALLISTIC_TERMINAL_VELOCITY_LOWER_BOUND", "feasible": false, "reason": "INVALID_BRAKING_DISTANCE", "model": str(forecast.get("model", "BALLISTIC_2D_NO_THRUST"))}
	var projected_downrange_braking_margin_m := absf(downrange_error) - horizontal_braking_distance_m
	var forecast_duration_s := maxf(0.0, float(forecast.get("forecast_duration_s", 0.0)))
	var included_attitude_turn_time_s := maxf(0.0, attitude_turn_time_s)
	var available_burn_window_s := maxf(0.0, forecast_duration_s - included_attitude_turn_time_s)
	var estimated_burn_duration_s := float(budget.get("estimated_burn_duration_s", -1.0))
	var burn_window_feasible := estimated_burn_duration_s >= 0.0 and estimated_burn_duration_s <= available_burn_window_s
	var propellant_feasible := bool(budget.get("feasible", false))
	budget["scope"] = "BALLISTIC_TERMINAL_VELOCITY_LOWER_BOUND"
	if str(budget.get("status", "")) == "UNAVAILABLE":
		budget["status"] = "UNAVAILABLE"
	elif available_thrust_n <= 0.0:
		budget["status"] = "NO_AVAILABLE_RECOVERY_THRUST"
	elif not propellant_feasible:
		budget["status"] = "INSUFFICIENT_PROPELLANT_FOR_TERMINAL_VELOCITY_LOWER_BOUND"
	elif not burn_window_feasible:
		budget["status"] = "BURN_WINDOW_EXCEEDED"
	else:
		budget["status"] = "LOWER_BOUND_PASSES_NOT_CATCH_PROOF"
	budget["predicted_terminal_velocity_m_s"] = [predicted_velocity.x, predicted_velocity.y]
	budget["target_terminal_velocity_m_s"] = [target_velocity_m_s.x, target_velocity_m_s.y]
	budget["predicted_downrange_m"] = predicted_position.x
	budget["target_downrange_m"] = target_downrange_m
	budget["predicted_downrange_error_m"] = downrange_error
	budget["horizontal_braking_distance_m"] = horizontal_braking_distance_m
	budget["projected_downrange_braking_margin_m"] = projected_downrange_braking_margin_m
	budget["within_catch_radius_without_thrust"] = absf(downrange_error) <= catch_radius_m
	budget["forecast_duration_s"] = forecast_duration_s
	budget["attitude_turn_time_s"] = included_attitude_turn_time_s
	budget["available_burn_window_s"] = available_burn_window_s
	budget["burn_time_margin_s"] = available_burn_window_s - estimated_burn_duration_s if estimated_burn_duration_s >= 0.0 else -1.0
	budget["burn_window_feasible"] = burn_window_feasible
	budget["trajectory_lower_bound_feasible"] = propellant_feasible and burn_window_feasible
	budget["attitude_turn_time_included"] = true
	budget["position_controlled"] = false
	budget["forecast_model"] = str(forecast.get("model", "BALLISTIC_2D_NO_THRUST"))
	budget["forecast_horizon_truncated"] = bool(forecast.get("forecast_horizon_truncated", false))
	return budget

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
