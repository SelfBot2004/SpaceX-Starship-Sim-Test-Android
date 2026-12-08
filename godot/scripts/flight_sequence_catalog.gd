extends RefCounted
class_name FlightSequenceCatalog

const PATH := "res://config/flight_sequence_profiles.json"

static func load_data() -> Dictionary:
	var file := FileAccess.open(PATH, FileAccess.READ)
	if file == null:
		push_warning("Flight sequence profile data is unavailable.")
		return {}
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	return parsed if parsed is Dictionary else {}

static func load_variant_profile(vehicle_id: String, flight_type: String) -> Dictionary:
	var data := load_data()
	var profiles: Dictionary = data.get("variant_profiles", {})
	var key := vehicle_id + ":" + flight_type
	if not profiles.has(key):
		return {}
	var profile: Dictionary = profiles[key].duplicate(true)
	var templates: Dictionary = data.get("templates", {})
	profile["sequence_template"] = templates.get(str(profile.get("sequence_template_id", "")), {}).duplicate(true)
	return profile

static func list_events(vehicle_id: String, flight_type: String) -> Array:
	return load_variant_profile(vehicle_id, flight_type).get("sequence_template", {}).get("events", [])
