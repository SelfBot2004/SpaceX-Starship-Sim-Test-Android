extends RefCounted
class_name FlightDiagnostics

signal issue_reported(issue: Dictionary)
signal issue_updated(issue: Dictionary)
signal issue_resolved(issue: Dictionary)

const FORMAT_VERSION := 1
const VALID_SEVERITIES := ["INFO", "WARNING", "ERROR", "CRITICAL"]
const VALID_STATUSES := ["OPEN", "ACKNOWLEDGED", "RESOLVED"]

var world_id := ""
var flight_phase := "UNKNOWN"
var simulation_time_s := 0.0
var max_history := 300
var issues: Array[Dictionary] = []
var _next_sequence := 1
var _fingerprints: Dictionary = {}

func bind_world(new_world_id: String, restore_state: Dictionary = {}) -> bool:
	if new_world_id.strip_edges().is_empty():
		return false
	if world_id != new_world_id:
		world_id = new_world_id
		flight_phase = "UNKNOWN"
		simulation_time_s = 0.0
		issues.clear()
		_fingerprints.clear()
		_next_sequence = 1
	if not restore_state.is_empty():
		return restore(restore_state, new_world_id)
	return true

func set_flight_context(phase: String, time_s: float) -> void:
	flight_phase = phase.strip_edges() if not phase.strip_edges().is_empty() else "UNKNOWN"
	simulation_time_s = maxf(time_s, 0.0) if is_finite(time_s) else 0.0

func report_issue(code: String, subsystem: String, severity: String, summary: String, details: Dictionary = {}, suggested_action: String = "") -> Dictionary:
	var clean_code := code.strip_edges().to_upper()
	var clean_subsystem := subsystem.strip_edges().to_upper()
	var clean_severity := severity.strip_edges().to_upper()
	if clean_code.is_empty() or clean_subsystem.is_empty() or summary.strip_edges().is_empty():
		return {}
	if not VALID_SEVERITIES.has(clean_severity):
		clean_severity = "WARNING"
	var fingerprint := "%s|%s|%s" % [world_id, clean_subsystem, clean_code]
	var existing_index := _find_open_fingerprint(fingerprint)
	if existing_index >= 0:
		var existing := issues[existing_index]
		existing["occurrence_count"] = int(existing.get("occurrence_count", 1)) + 1
		existing["last_seen_utc"] = _utc_now()
		existing["last_seen_simulation_time_s"] = simulation_time_s
		existing["details"] = _normalise(details)
		existing["summary"] = summary
		if not suggested_action.is_empty():
			existing["suggested_action"] = suggested_action
		issues[existing_index] = existing
		issue_updated.emit(existing.duplicate(true))
		return existing.duplicate(true)
	var sequence := _next_sequence
	_next_sequence += 1
	var issue := {
		"id": "FD-%06d" % sequence,
		"sequence": sequence,
		"format_version": FORMAT_VERSION,
		"world_id": world_id,
		"code": clean_code,
		"subsystem": clean_subsystem,
		"severity": clean_severity,
		"status": "OPEN",
		"summary": summary,
		"details": _normalise(details),
		"suggested_action": suggested_action,
		"flight_phase": flight_phase,
		"simulation_time_s": simulation_time_s,
		"first_seen_utc": _utc_now(),
		"last_seen_utc": _utc_now(),
		"last_seen_simulation_time_s": simulation_time_s,
		"occurrence_count": 1,
		"acknowledged_utc": "",
		"resolved_utc": ""
	}
	issues.append(issue)
	_fingerprints[fingerprint] = sequence
	_trim_history()
	issue_reported.emit(issue.duplicate(true))
	return issue.duplicate(true)

func acknowledge_issue(issue_id: String) -> bool:
	return _change_status(issue_id, "ACKNOWLEDGED")

func resolve_issue(issue_id: String, resolution_note: String = "") -> bool:
	var index := _find_issue(issue_id)
	if index < 0:
		return false
	var issue := issues[index]
	if str(issue.get("status", "")) == "RESOLVED":
		return true
	issue["status"] = "RESOLVED"
	issue["resolved_utc"] = _utc_now()
	if not resolution_note.is_empty():
		issue["resolution_note"] = resolution_note
	issues[index] = issue
	_fingerprints.erase(_fingerprint_for(issue))
	issue_resolved.emit(issue.duplicate(true))
	return true

func resolve_code(code: String, subsystem: String = "") -> int:
	var resolved := 0
	for issue in issues.duplicate():
		if str(issue.get("code", "")) != code.strip_edges().to_upper():
			continue
		if not subsystem.is_empty() and str(issue.get("subsystem", "")) != subsystem.strip_edges().to_upper():
			continue
		if str(issue.get("status", "")) != "RESOLVED" and resolve_issue(str(issue.get("id", ""))):
			resolved += 1
	return resolved

func get_issue(issue_id: String) -> Dictionary:
	var index := _find_issue(issue_id)
	return issues[index].duplicate(true) if index >= 0 else {}

func get_open_issues() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for issue in issues:
		if str(issue.get("status", "")) != "RESOLVED":
			result.append(issue.duplicate(true))
	return result

func get_summary() -> Dictionary:
	var counts := {"OPEN": 0, "ACKNOWLEDGED": 0, "RESOLVED": 0, "INFO": 0, "WARNING": 0, "ERROR": 0, "CRITICAL": 0}
	for issue in issues:
		var status := str(issue.get("status", "OPEN"))
		var severity := str(issue.get("severity", "WARNING"))
		if counts.has(status):
			counts[status] = int(counts[status]) + 1
		if counts.has(severity):
			counts[severity] = int(counts[severity]) + 1
	return {"world_id": world_id, "flight_phase": flight_phase, "simulation_time_s": simulation_time_s, "total": issues.size(), "counts": counts, "open_issues": get_open_issues().size(), "highest_open_severity": _highest_open_severity()}

func build_report(severity_filter: String = "ALL", status_filter: String = "ALL") -> String:
	var lines := PackedStringArray()
	var summary := get_summary()
	lines.append("STARSHIP FLIGHT DIAGNOSTICS / FORMAT %d" % FORMAT_VERSION)
	lines.append("Generated UTC: %s" % _utc_now())
	lines.append("World: %s | Phase: %s | Simulation time: %.3f s" % [world_id, flight_phase, simulation_time_s])
	lines.append("Issues: %d total | %d open | Highest open severity: %s" % [int(summary.total), int(summary.open_issues), str(summary.highest_open_severity)])
	lines.append("")
	for issue in issues:
		if severity_filter != "ALL" and str(issue.get("severity", "")) != severity_filter:
			continue
		if status_filter != "ALL" and str(issue.get("status", "")) != status_filter:
			continue
		lines.append("[%s] %s / %s / %s — %s" % [issue.id, issue.severity, issue.status, issue.subsystem, issue.summary])
		lines.append("  Code: %s | Phase: %s | Sim time: %.3f s | Occurrences: %d" % [issue.code, issue.flight_phase, float(issue.simulation_time_s), int(issue.occurrence_count)])
		if not str(issue.suggested_action).is_empty():
			lines.append("  Suggested action: %s" % issue.suggested_action)
		if not issue.details.is_empty():
			lines.append("  Evidence: %s" % JSON.stringify(issue.details))
		if not str(issue.resolution_note if issue.has("resolution_note") else "").is_empty():
			lines.append("  Resolution: %s" % issue.resolution_note)
	return "\n".join(lines)

func snapshot() -> Dictionary:
	return {"format_version": FORMAT_VERSION, "world_id": world_id, "flight_phase": flight_phase, "simulation_time_s": simulation_time_s, "next_sequence": _next_sequence, "issues": issues.duplicate(true)}

func restore(state: Dictionary, expected_world_id: String = "") -> bool:
	if int(state.get("format_version", -1)) != FORMAT_VERSION:
		return false
	var restored_world := str(state.get("world_id", ""))
	if restored_world.is_empty() or (not expected_world_id.is_empty() and restored_world != expected_world_id):
		return false
	var restored_issues: Variant = state.get("issues", [])
	if not restored_issues is Array or restored_issues.size() > max_history:
		return false
	var rebuilt: Array[Dictionary] = []
	var fingerprints: Dictionary = {}
	var highest_sequence := 0
	for raw in restored_issues:
		if not raw is Dictionary:
			return false
		var issue: Dictionary = raw.duplicate(true)
		if str(issue.get("world_id", "")) != restored_world or not VALID_SEVERITIES.has(str(issue.get("severity", ""))) or not VALID_STATUSES.has(str(issue.get("status", ""))):
			return false
		if str(issue.get("id", "")).is_empty() or str(issue.get("code", "")).is_empty() or str(issue.get("subsystem", "")).is_empty():
			return false
		highest_sequence = maxi(highest_sequence, int(issue.get("sequence", 0)))
		rebuilt.append(issue)
		if str(issue.get("status", "")) != "RESOLVED":
			fingerprints[_fingerprint_for(issue)] = int(issue.get("sequence", 0))
	world_id = restored_world
	flight_phase = str(state.get("flight_phase", "UNKNOWN"))
	simulation_time_s = maxf(float(state.get("simulation_time_s", 0.0)), 0.0)
	issues = rebuilt
	_fingerprints = fingerprints
	_next_sequence = maxi(int(state.get("next_sequence", highest_sequence + 1)), highest_sequence + 1)
	return true

func _change_status(issue_id: String, new_status: String) -> bool:
	if not VALID_STATUSES.has(new_status):
		return false
	var index := _find_issue(issue_id)
	if index < 0:
		return false
	var issue := issues[index]
	if str(issue.get("status", "")) == "RESOLVED":
		return false
	issue["status"] = new_status
	if new_status == "ACKNOWLEDGED":
		issue["acknowledged_utc"] = _utc_now()
	issues[index] = issue
	issue_updated.emit(issue.duplicate(true))
	return true

func _find_issue(issue_id: String) -> int:
	for index in range(issues.size()):
		if str(issues[index].get("id", "")) == issue_id:
			return index
	return -1

func _find_open_fingerprint(fingerprint: String) -> int:
	for index in range(issues.size() - 1, -1, -1):
		var issue := issues[index]
		if _fingerprint_for(issue) == fingerprint and str(issue.get("status", "")) != "RESOLVED":
			return index
	return -1

func _fingerprint_for(issue: Dictionary) -> String:
	return "%s|%s|%s" % [str(issue.get("world_id", "")), str(issue.get("subsystem", "")), str(issue.get("code", ""))]

func _highest_open_severity() -> String:
	var highest := "NONE"
	var rank := -1
	for issue in issues:
		if str(issue.get("status", "")) == "RESOLVED":
			continue
		var candidate := VALID_SEVERITIES.find(str(issue.get("severity", "WARNING")))
		if candidate > rank:
			rank = candidate
			highest = str(issue.get("severity", "WARNING"))
	return highest

func _trim_history() -> void:
	while issues.size() > maxi(max_history, 1):
		var removed: Dictionary = issues.pop_front()
		_fingerprints.erase(_fingerprint_for(removed))

func _normalise(value: Variant) -> Variant:
	if value is Vector3:
		return {"x": value.x, "y": value.y, "z": value.z}
	if value is Vector2:
		return {"x": value.x, "y": value.y}
	if value is Vector3i:
		return {"x": value.x, "y": value.y, "z": value.z}
	if value is Dictionary:
		var result := {}
		for key in value:
			result[str(key)] = _normalise(value[key])
		return result
	if value is Array or value is PackedStringArray:
		var result: Array = []
		for item in value:
			result.append(_normalise(item))
		return result
	if value is Object:
		return str(value)
	return value

func _utc_now() -> String:
	return Time.get_datetime_string_from_system(true, true)
