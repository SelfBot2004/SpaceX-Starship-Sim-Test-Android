extends RefCounted
class_name FlightPlanModel

const DEFAULT_ALTITUDE_M := 180.0
const MIN_ALTITUDE_M := 60.0
const MAX_ALTITUDE_M := 300.0
const SIMULATION_STEP_S := 1.0 / 60.0
const MAX_PROPAGATION_STEPS := 60 * 120

const StateScript = preload("res://scripts/planar_flight_state.gd")
const FlightModel = preload("res://scripts/planar_flight_model.gd")
const AutopilotScript = preload("res://scripts/planar_vertical_autopilot.gd")

static func build_plan(config: Dictionary, target_altitude_m: float, engine_count: int, propellant_fraction: float, control_profile: String) -> Dictionary:
	var engines: Dictionary = config.get("engines", {})
	var aerodynamics: Dictionary = config.get("aerodynamics", {})
	var dry_mass := maxf(float(config.get("dry_mass_kg", 0.0)), 1.0)
	var propellant_capacity := maxf(float(config.get("propellant_mass_kg", 0.0)), 0.0)
	var propellant := propellant_capacity * clampf(propellant_fraction, 0.5, 1.0)
	var count := clampi(engine_count, 1, maxi(int(engines.get("count", 1)), 1))
	var thrust_per_engine := maxf(float(engines.get("thrust_per_engine_n", 0.0)), 0.0)
	var thrust := thrust_per_engine * count
	var initial_mass := dry_mass + propellant
	var twr := thrust / maxf(initial_mass * 9.81, 0.001)
	var isp := maxf(float(config.get("specific_impulse_s", 0.0)), 1.0)
	var ideal_delta_v := isp * 9.80665 * log(maxf(initial_mass / dry_mass, 1.0))
	var mass_flow := thrust / (isp * 9.80665)
	var burn_duration := propellant / maxf(mass_flow, 0.001)
	var target := clampf(target_altitude_m, MIN_ALTITUDE_M, MAX_ALTITUDE_M)
	var issues: Array[String] = []
	if thrust <= 0.0:
		issues.append("No usable engine thrust is configured.")
	if twr < 1.05:
		issues.append("Liftoff thrust-to-weight ratio is below the 1.05 planning margin.")
	if propellant <= 0.0:
		issues.append("No propellant is available.")

	var profile := "Stable" if control_profile == "Stable" else "Responsive"
	var prediction := _propagate_vertical_profile(
		dry_mass,
		propellant,
		thrust,
		isp,
		target,
		maxf(float(aerodynamics.get("drag_coefficient", 0.35)), 0.0),
		maxf(float(aerodynamics.get("reference_area_m2", 8.0)), 0.0)
	)
	if not bool(prediction.get("complete", false)):
		issues.append("Numerical profile did not reach a controlled touchdown with the selected vehicle and propellant load.")

	var stages: Array[Dictionary] = [{
		"id": "integrated_test_vehicle",
		"name": str(config.get("display_name", "Test vehicle")),
		"stage_number": 1,
		"role": "Integrated vehicle",
		"dry_mass_kg": dry_mass,
		"propellant_mass_kg": propellant,
		"engine_count": count,
		"thrust_n": thrust,
		"separation_planned": false,
		"recovery": "Vertical touchdown at the test pad"
	}]
	var phases: Array[Dictionary] = [
		{"id": "liftoff", "label": "Liftoff and vertical ascent", "stage_id": "integrated_test_vehicle", "progress_start": 0.0, "progress_end": 0.46},
		{"id": "altitude_hold", "label": "Target altitude hold", "stage_id": "integrated_test_vehicle", "progress_start": 0.46, "progress_end": 0.62},
		{"id": "powered_descent", "label": "Powered descent", "stage_id": "integrated_test_vehicle", "progress_start": 0.62, "progress_end": 1.0}
	]
	return {
		"vehicle_id": str(config.get("config_id", "unknown")),
		"vehicle_name": str(config.get("display_name", "Unknown vehicle")),
		"launch_site": "Prototype test pad",
		"destination": "Local vertical test range",
		"mission_type": "Vertical ascent, hold and powered landing",
		"target_altitude_m": target,
		"engine_count": count,
		"propellant_fraction": clampf(propellant_fraction, 0.5, 1.0),
		"control_profile": profile,
		"initial_mass_kg": initial_mass,
		"propellant_mass_kg": propellant,
		"thrust_n": thrust,
		"twr": twr,
		"ideal_delta_v_m_s": ideal_delta_v,
		"estimated_full_thrust_burn_s": burn_duration,
		"stage_count": stages.size(),
		"stage_description": "Single integrated test vehicle; staging is not implemented.",
		"stages": stages,
		"mission_phases": phases,
		"trajectory_points": prediction.get("trajectory_points", []),
		"trajectory_source": "Numerically propagated planar autopilot profile" if bool(prediction.get("complete", false)) else "Incomplete numerical propagation",
		"trajectory_propagated": bool(prediction.get("complete", false)),
		"predicted_peak_altitude_m": float(prediction.get("peak_altitude_m", 0.0)),
		"predicted_flight_duration_s": float(prediction.get("flight_duration_s", 0.0)),
		"predicted_touchdown_speed_m_s": float(prediction.get("touchdown_speed_m_s", 0.0)),
		"predicted_propellant_remaining_kg": float(prediction.get("propellant_remaining_kg", 0.0)),
		"trajectory_type": "Numerically propagated planar vertical test profile; not an orbital trajectory.",
		"readiness": "READY" if issues.is_empty() else "REVIEW REQUIRED",
		"issues": issues
	}


static func _propagate_vertical_profile(dry_mass: float, propellant: float, thrust: float, isp: float, target_altitude: float, drag_coefficient: float, reference_area: float) -> Dictionary:
	var state: PlanarFlightState = StateScript.new()
	state.dry_mass_kg = dry_mass
	state.propellant_mass_kg = propellant
	state.reset()
	var autopilot: PlanarVerticalAutopilot = AutopilotScript.new()
	if not autopilot.start(target_altitude, 3.0):
		return {"complete": false, "trajectory_points": []}

	var raw_points: Array[Dictionary] = []
	var elapsed := 0.0
	var peak_altitude := 0.0
	var last_phase := autopilot.phase
	_append_prediction_point(raw_points, elapsed, state, last_phase)

	for step_index in range(MAX_PROPAGATION_STEPS):
		var guidance := autopilot.update(state, thrust, 9.81, SIMULATION_STEP_S)
		var phase := str(guidance.get("phase", ""))
		if phase != last_phase:
			_append_prediction_point(raw_points, elapsed, state, phase)
			last_phase = phase
		if phase == PlanarVerticalAutopilot.PHASE_LANDED:
			var touchdown_speed := absf(state.velocity_m_s.y)
			_append_prediction_point(raw_points, elapsed, state, phase)
			return {
				"complete": touchdown_speed <= 2.0 and state.propellant_mass_kg > 0.0,
				"trajectory_points": _normalise_prediction_points(raw_points, elapsed),
				"peak_altitude_m": peak_altitude,
				"flight_duration_s": elapsed,
				"touchdown_speed_m_s": touchdown_speed,
				"propellant_remaining_kg": state.propellant_mass_kg
			}
		if phase == PlanarVerticalAutopilot.PHASE_ABORTED:
			break

		FlightModel.step(state, {
			"gravity_m_s2": 9.81,
			"thrust_n": thrust,
			"throttle": float(guidance.get("throttle", 0.0)),
			"specific_impulse_s": isp,
			"drag_coefficient": drag_coefficient,
			"reference_area_m2": reference_area,
			"sea_level_density_kg_m3": 1.225,
			"scale_height_m": 8500.0
		}, SIMULATION_STEP_S)
		if state.position_m.y < 0.0:
			state.position_m.y = 0.0
			state.velocity_m_s.y = maxf(state.velocity_m_s.y, 0.0)
		elapsed += SIMULATION_STEP_S
		peak_altitude = maxf(peak_altitude, state.position_m.y)
		if step_index % 15 == 0:
			_append_prediction_point(raw_points, elapsed, state, phase)

	return {
		"complete": false,
		"trajectory_points": _normalise_prediction_points(raw_points, maxf(elapsed, SIMULATION_STEP_S)),
		"peak_altitude_m": peak_altitude,
		"flight_duration_s": elapsed,
		"touchdown_speed_m_s": absf(state.velocity_m_s.y),
		"propellant_remaining_kg": state.propellant_mass_kg
	}


static func _append_prediction_point(points: Array[Dictionary], elapsed: float, state: PlanarFlightState, phase: String) -> void:
	points.append({
		"time_s": elapsed,
		"altitude_m": maxf(state.position_m.y, 0.0),
		"downrange_m": state.position_m.x,
		"vertical_speed_m_s": state.velocity_m_s.y,
		"phase": phase
	})


static func _normalise_prediction_points(raw_points: Array[Dictionary], duration_s: float) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var duration := maxf(duration_s, SIMULATION_STEP_S)
	for point in raw_points:
		var item := point.duplicate(true)
		item["progress"] = clampf(float(point.get("time_s", 0.0)) / duration, 0.0, 1.0)
		item["event"] = str(point.get("phase", "FLIGHT"))
		result.append(item)
	return result


static func plan_is_launchable(plan: Dictionary) -> bool:
	return str(plan.get("readiness", "REVIEW REQUIRED")) == "READY" and bool(plan.get("trajectory_propagated", false)) and float(plan.get("twr", 0.0)) >= 1.05 and float(plan.get("propellant_mass_kg", 0.0)) > 0.0
