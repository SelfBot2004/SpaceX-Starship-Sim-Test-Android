extends RefCounted
class_name FlightDataExporter

static func to_json(records: Array[Dictionary], metadata: Dictionary = {}) -> String:
	return JSON.stringify({
		"format_version": 1,
		"metadata": metadata.duplicate(true),
		"records": records.duplicate(true)
	}, "\t", true)

static func to_jsonl(records: Array[Dictionary], metadata: Dictionary = {}) -> String:
	var lines := PackedStringArray()
	lines.append(JSON.stringify({
		"record_type":"metadata",
		"format_version":1,
		"metadata":metadata.duplicate(true)
	}))
	for record in records:
		lines.append(JSON.stringify({
			"record_type":"telemetry",
			"format_version":1,
			"record":record.duplicate(true)
		}))
	return "\n".join(lines)+"\n"

static func to_csv(records: Array[Dictionary]) -> String:
	var lines := PackedStringArray(["sequence,time_s,channel,source,values_json"])
	for record in records:
		var values_json := JSON.stringify(record.get("values", {}))
		var fields := PackedStringArray([
			str(record.get("sequence", "")),
			str(record.get("time_s", "")),
			_csv_escape(str(record.get("channel", ""))),
			_csv_escape(str(record.get("source", ""))),
			_csv_escape(values_json)
		])
		lines.append(",".join(fields))
	return "\n".join(lines) + "\n"

static func _csv_escape(value: String) -> String:
	return "\"" + value.replace("\"", "\"\"") + "\""
