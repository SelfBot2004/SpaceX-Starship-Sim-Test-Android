extends RefCounted
## Read-only game-facing roster. This metadata does not register flight models.

const DATA_PATH := "res://data/vehicle_catalog/civilian_roster.json"

static func load_entries(known_variants: Dictionary) -> Array[Dictionary]:
	var output: Array[Dictionary] = []
	if not FileAccess.file_exists(DATA_PATH):
		return output
	var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string(DATA_PATH))
	if not raw is Dictionary or raw.get("schema_version") != 1 or not raw.get("entries") is Array:
		return output
	var seen := {}
	for row in raw["entries"]:
		if not row is Dictionary:
			continue
		var id := str(row.get("id", ""))
		var label := str(row.get("name", ""))
		var phase := int(row.get("phase", 0))
		if id.is_empty() or label.is_empty() or seen.has(id) or phase < 1 or phase > 3:
			continue
		if not known_variants.has(str(row.get("catalog_variant", ""))):
			continue
		if row.get("status") not in ["prototype", "planned"]:
			continue
		seen[id] = true
		output.append(row.duplicate(true))
	return output

static func preview_text(row: Dictionary) -> String:
	var status := "Flight prototype" if row.get("status") == "prototype" else "Planned · not flyable here"
	var summary := "Phase %d · %s" % [int(row.get("phase", 0)), status]
	var note := str(row.get("note", ""))
	return summary if note.is_empty() else summary + "\n" + note
