extends RefCounted
class_name ResearchVehicleCatalog

const DATA_PATH := "res://config/research_vehicle_catalog.json"


static func load_data() -> Dictionary:
	var file := FileAccess.open(DATA_PATH,FileAccess.READ)
	if file == null:
		push_error("Research vehicle catalogue could not be opened: " + DATA_PATH)
		return {}
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if not parsed is Dictionary:
		push_error("Research vehicle catalogue is not a JSON object.")
		return {}
	return parsed


static func get_profiles() -> Array:
	var data := load_data()
	var profiles: Variant = data.get("profiles",[])
	return profiles if profiles is Array else []


static func get_profile(profile_id: String) -> Dictionary:
	for item in get_profiles():
		if item is Dictionary and str(item.get("id","")) == profile_id:
			return item.duplicate(true)
	return {}


static func get_failure_scenarios() -> Array:
	var data := load_data()
	var scenarios: Variant = data.get("failure_scenarios",[])
	return scenarios if scenarios is Array else []


static func get_failure_scenario(scenario_id: String) -> Dictionary:
	for item in get_failure_scenarios():
		if item is Dictionary and str(item.get("id","")) == scenario_id:
			return item.duplicate(true)
	return {}


static func get_profile_display(profile: Dictionary) -> String:
	if profile.is_empty():
		return "Unknown vehicle configuration"
	var height := "unknown" if profile.get("height_m") == null else "%.1f m" % float(profile.get("height_m"))
	var diameter := "unknown" if profile.get("diameter_m") == null else "%.1f m" % float(profile.get("diameter_m"))
	var dimensions_evidence := str(profile.get("dimension_evidence","UNKNOWN"))
	var engine_count := int(profile.get("engine_count",0))
	var thrust_evidence := str(profile.get("thrust_evidence","UNKNOWN"))
	var recovery_status := "PLAYABLE" if bool(profile.get("playable_recovery",true)) else "NOT IMPLEMENTED"
	return "%s\nDimensions: %s × %s diameter (%s)\nPropulsion: %d %s engines (%s)\nRecovery: %s · %s" % [
		str(profile.get("name","Vehicle")),height,diameter,dimensions_evidence,engine_count,
		str(profile.get("engine_family","unknown")),thrust_evidence,str(profile.get("recovery_mode","unknown")),recovery_status
	]
