extends RefCounted
class_name FlightPlanCatalog

const PRESETS := [
	{
		"id":"STARSHIP_SUBORBITAL_CATCH",
		"name":"STARSHIP  /  SUBORBITAL TOWER CATCH",
		"description":"Short ascent, controlled belly-flop, flip and powered return to the Starbase catch tower.",
		"type":"SUBORBITAL","target_altitude_m":6000.0,"recovery_mode":"TOWER_CATCH",
		"launch_site_id":"STARBASE","coast_duration_s":0.0,"inclination_degrees":28.5,
		"available":true,"stage_count":1
	},
	{
		"id":"STARSHIP_SUBORBITAL_SPLASHDOWN",
		"name":"STARSHIP  /  WATER SPLASHDOWN",
		"description":"Suborbital flight followed by an unpowered broadside descent and simulated ocean splashdown.",
		"type":"SUBORBITAL","target_altitude_m":6000.0,"recovery_mode":"WATER_SPLASHDOWN",
		"launch_site_id":"STARBASE","coast_duration_s":0.0,"inclination_degrees":28.5,
		"available":true,"stage_count":1
	},
	{
		"id":"STARSHIP_ORBITAL_COAST",
		"name":"STARSHIP  /  ORBITAL INSERTION + COAST",
		"description":"Experimental orbital insertion followed by a full-orbit coast. Flight remains in orbit for manual follow-up.",
		"type":"ORBITAL","target_altitude_m":150000.0,"recovery_mode":"NONE",
		"launch_site_id":"STARBASE","coast_duration_s":5400.0,"inclination_degrees":28.5,
		"available":true,"stage_count":1
	},
	{
		"id":"STARSHIP_ORBITAL_SPLASHDOWN",
		"name":"STARSHIP  /  ORBITAL RETURN + SPLASHDOWN",
		"description":"Orbital insertion, timed coast, automatic de-orbit/re-entry and simulated ocean splashdown.",
		"type":"ORBITAL","target_altitude_m":150000.0,"recovery_mode":"WATER_SPLASHDOWN",
		"launch_site_id":"STARBASE","coast_duration_s":1800.0,"inclination_degrees":28.5,
		"available":true,"stage_count":1
	},
	{
		"id":"STARSHIP_ORBITAL_TOWER_RETURN",
		"name":"STARSHIP  /  ORBITAL RETURN + TOWER CATCH",
		"description":"Experimental orbital insertion, coast, re-entry, terminal flip and powered tower-catch approach.",
		"type":"ORBITAL","target_altitude_m":150000.0,"recovery_mode":"TOWER_CATCH",
		"launch_site_id":"STARBASE","coast_duration_s":1800.0,"inclination_degrees":28.5,
		"available":true,"stage_count":1
	},
	{
		"id":"INTEGRATED_SUPER_HEAVY_STARSHIP",
		"name":"LOCKED  /  SUPER HEAVY + STARSHIP STAGING",
		"description":"Two-stage launch, hot staging, booster boostback/return/catch and Starship continuation. Requires a physical Super Heavy vehicle and stage-stack implementation.",
		"type":"INTEGRATED","target_altitude_m":150000.0,"recovery_mode":"TOWER_CATCH",
		"launch_site_id":"STARBASE","coast_duration_s":1800.0,"inclination_degrees":28.5,
		"available":false,"stage_count":2,
		"unavailable_reason":"The current playable vehicle is a standalone Starship upper-stage prototype. Super Heavy separation cannot be simulated honestly until the booster vehicle and stack are implemented."
	}
]


static func get_presets() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for preset in PRESETS:
		result.append(preset.duplicate(true))
	return result


static func get_preset(preset_id: String) -> Dictionary:
	for preset in PRESETS:
		if str(preset.id) == preset_id:
			return preset.duplicate(true)
	return {}


static func build_plan(preset_id: String, overrides: Dictionary = {}) -> Dictionary:
	var plan := get_preset(preset_id)
	if plan.is_empty() or not bool(plan.get("available",false)):
		return {}
	for key in overrides:
		if key in ["target_altitude_m","inclination_degrees","launch_site_id","coast_duration_s"]:
			plan[key] = overrides[key]
	plan["preset_id"] = preset_id
	return plan


static func validate_plan(plan: Dictionary) -> Dictionary:
	var trajectory_type := str(plan.get("type",""))
	if trajectory_type not in ["SUBORBITAL","ORBITAL"]:
		return {"valid":false,"reason":"Unsupported trajectory type."}
	var preset_id := str(plan.get("preset_id",""))
	if preset_id.is_empty():
		# Backward-compatible custom single-vehicle plans are retained for scripted callers.
		if int(plan.get("stage_count",1)) > 1:
			return {"valid":false,"reason":"Two-stage plans require a physical Super Heavy stack and separation controller."}
		var legacy_recovery := str(plan.get("recovery_mode","NONE" if trajectory_type == "ORBITAL" else "TOWER_CATCH"))
		if legacy_recovery not in ["NONE","TOWER_CATCH","WATER_SPLASHDOWN"]:
			return {"valid":false,"reason":"Unsupported recovery mode."}
		return {"valid":true,"reason":""}
	var preset := get_preset(preset_id)
	if preset.is_empty():
		return {"valid":false,"reason":"Unknown flight preset."}
	if not bool(preset.get("available",false)):
		return {"valid":false,"reason":str(preset.get("unavailable_reason","This flight plan is not available."))}
	if str(plan.get("recovery_mode","")) not in ["NONE","TOWER_CATCH","WATER_SPLASHDOWN"]:
		return {"valid":false,"reason":"Unsupported recovery mode."}
	return {"valid":true,"reason":""}
