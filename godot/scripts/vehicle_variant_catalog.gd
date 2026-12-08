extends RefCounted
class_name VehicleVariantCatalog
const CATALOG_PATH := "res://config/vehicle_variants.json"
static func load_catalog() -> Dictionary:
	var f := FileAccess.open(CATALOG_PATH, FileAccess.READ)
	if f == null: return {}
	var value: Variant = JSON.parse_string(f.get_as_text())
	return value if value is Dictionary else {}
static func load_variant(identifier: String) -> Dictionary:
	for entry in load_catalog().get("variants", []):
		if str(entry.get("id", "")) == identifier:
			return entry.duplicate(true)
	return {}
static func display_label(identifier: String, kind: String) -> String:
	var key := "flight_type_definitions" if kind == "flight" else "autopilot_mode_definitions"
	for entry in load_catalog().get(key, []):
		if str(entry.get("id", "")) == identifier: return str(entry.get("label", identifier))
	return identifier
