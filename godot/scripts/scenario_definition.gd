extends RefCounted
class_name ScenarioDefinition

static func validate(definition: Dictionary) -> Array[String]:
	var errors: Array[String] = []
	if str(definition.get("id", "")).strip_edges().is_empty():
		errors.append("Scenario requires a stable id.")
	if str(definition.get("vehicle_id", "")).strip_edges().is_empty():
		errors.append("Scenario requires vehicle_id.")
	if str(definition.get("facility_id", "")).strip_edges().is_empty():
		errors.append("Scenario requires facility_id.")
	if not definition.has("random_seed") or int(definition.get("random_seed", -1)) < 0:
		errors.append("Scenario requires a non-negative deterministic random_seed.")
	var initial_state: Variant = definition.get("initial_state", {})
	if not initial_state is Dictionary:
		errors.append("Scenario initial_state must be an object.")
	else:
		for numeric_key in ["altitude_m", "mass_kg", "propellant_mass_kg"]:
			if initial_state.has(numeric_key) and (not is_finite(float(initial_state[numeric_key])) or float(initial_state[numeric_key]) < 0.0):
				errors.append("Scenario initial_state.%s must be finite and non-negative." % numeric_key)
	var weather: Variant = definition.get("weather", {})
	if not weather is Dictionary:
		errors.append("Scenario weather must be an object.")
	elif float(weather.get("wind_speed_m_s", 0.0)) < 0.0:
		errors.append("Scenario wind speed cannot be negative.")
	return errors
