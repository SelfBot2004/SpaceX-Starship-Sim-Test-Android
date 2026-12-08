extends RefCounted
class_name FlightPlanModel

const DEFAULT_ALTITUDE_M := 180.0
const MIN_ALTITUDE_M := 60.0
const MAX_ALTITUDE_M := 300.0

static func build_plan(config: Dictionary, target_altitude_m: float, engine_count: int, propellant_fraction: float, control_profile: String) -> Dictionary:
	var engines: Dictionary = config.get("engines", {})
	var dry_mass := maxf(float(config.get("dry_mass_kg", 0.0)), 1.0)
	var propellant_capacity := maxf(float(config.get("propellant_mass_kg", 0.0)), 0.0)
	var propellant := propellant_capacity * clampf(propellant_fraction, 0.5, 1.0)
	var count := clampi(engine_count, 1, maxi(int(engines.get("count", 1)), 1))
	var thrust := float(engines.get("thrust_per_engine_n", 0.0)) * count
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
	if target > 240.0 and twr < 1.5:
		issues.append("The selected altitude exceeds the current prototype profile's conservative envelope.")
	var profile := "Stable" if control_profile == "Stable" else "Responsive"

	# These are authored profile waypoints, not numerically propagated flight states.
	# The source flag travels with the points so the UI cannot imply higher fidelity.
	var trajectory_points: Array[Dictionary] = [
		{"progress": 0.0, "altitude_m": 0.0, "event": "LIFTOFF"},
		{"progress": 0.18, "altitude_m": target * 0.18, "event": "ASCENT"},
		{"progress": 0.46, "altitude_m": target * 0.68, "event": "ASCENT"},
		{"progress": 0.62, "altitude_m": target, "event": "TARGET ALTITUDE"},
		{"progress": 0.78, "altitude_m": target * 0.36, "event": "DESCENT"},
		{"progress": 1.0, "altitude_m": 0.0, "event": "TOUCHDOWN"}
	]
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
		"trajectory_points": trajectory_points,
		"trajectory_source": "Authored commanded vertical profile",
		"trajectory_propagated": false,
		"trajectory_type": "Commanded vertical profile preview; not an orbital propagation.",
		"readiness": "READY" if issues.is_empty() else "REVIEW REQUIRED",
		"issues": issues
	}


static func plan_is_launchable(plan: Dictionary) -> bool:
	return str(plan.get("readiness", "REVIEW REQUIRED")) == "READY" and float(plan.get("twr", 0.0)) >= 1.05 and float(plan.get("propellant_mass_kg", 0.0)) > 0.0
