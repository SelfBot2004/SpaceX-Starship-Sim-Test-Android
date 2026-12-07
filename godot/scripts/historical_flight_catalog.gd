extends RefCounted
class_name HistoricalFlightCatalog

const DATA_PATH := "res://config/historical_flight_catalog.json"


static func load_data() -> Dictionary:
	var file := FileAccess.open(DATA_PATH,FileAccess.READ)
	if file == null:
		push_error("Historical flight catalogue could not be opened: " + DATA_PATH)
		return {}
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if not parsed is Dictionary:
		push_error("Historical flight catalogue is not a JSON object.")
		return {}
	return parsed


static func get_records() -> Array:
	var data := load_data()
	var records: Variant = data.get("records",[])
	return records if records is Array else []


static func get_record(record_id: String) -> Dictionary:
	for item in get_records():
		if item is Dictionary and str(item.get("id","")) == record_id:
			return item.duplicate(true)
	return {}


static func get_record_display(record: Dictionary) -> String:
	if record.is_empty():
		return "Historical flight record unavailable."
	var events: Array = record.get("events",[])
	var event_text := ""
	for index in range(events.size()):
		var event: Dictionary = events[index]
		event_text += "%02d  %s  [%s]\n" % [
			index+1,
			str(event.get("name","Unknown event")),
			str(event.get("stage","stage not specified"))
		]
	return "%s\nVehicles: %s\nOutcome: %s\n\nEVENT ORDER (not a time-coded replay)\n%s\nKey lesson: %s\nSources: %s\nTelemetry status: %s\nEvent data status: %s" % [
		str(record.get("id","FLIGHT")),
		str(record.get("vehicle_ids",[])),
		str(record.get("outcome","unknown")),
		event_text,
		str(record.get("key_lesson","")),
		str(record.get("source_ids",[])),
		str(record.get("numeric_telemetry_status","not_digitised")),
		str(record.get("event_data_status","sequence_only_no_verified_numeric_timestamps"))
	]
