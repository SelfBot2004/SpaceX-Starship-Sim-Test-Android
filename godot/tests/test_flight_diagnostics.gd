extends SceneTree
const DiagnosticsScript = preload("res://scripts/flight_diagnostics.gd")
var failures: Array[String] = []

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var diagnostics = DiagnosticsScript.new()
	_expect(diagnostics.bind_world("world-1"), "Diagnostics should bind to a World.")
	diagnostics.set_flight_context("ASCENT", 42.5)
	var first: Dictionary = diagnostics.report_issue("ENGINE_IGNITION_REJECTED", "PROPULSION", "ERROR", "Ship engine ignition was rejected.", {"engine_index": 2, "cooldown_s": 1.5}, "Wait for the restart cooldown, then retry ignition.")
	_expect(first.get("id") == "FD-000001", "Issue IDs should be sequential and human-readable.")
	_expect(first.get("flight_phase") == "ASCENT" and first.get("simulation_time_s") == 42.5, "Issues should capture flight context.")
	var duplicate: Dictionary = diagnostics.report_issue("ENGINE_IGNITION_REJECTED", "PROPULSION", "ERROR", "Ship engine ignition was rejected again.", {"engine_index": 2}, "Wait for cooldown.")
	_expect(duplicate.get("id") == first.get("id") and duplicate.get("occurrence_count") == 2, "Repeated open faults should deduplicate and increment occurrence count.")
	_expect(diagnostics.get_summary().get("highest_open_severity") == "ERROR", "Summary should report highest active severity.")
	_expect(diagnostics.acknowledge_issue(str(first.get("id", ""))), "An issue should be acknowledgeable.")
	_expect(not diagnostics.acknowledge_issue("missing"), "Unknown issue IDs should be rejected.")
	_expect(diagnostics.resolve_issue(str(first.get("id", "")), "Restart succeeded."), "An acknowledged issue should resolve.")
	_expect(diagnostics.get_summary().get("open_issues") == 0, "Resolved issues should no longer count as open.")
	var second: Dictionary = diagnostics.report_issue("STRUCTURAL_OVERLOAD", "STRUCTURES", "CRITICAL", "Structural load limit exceeded.", {"axial_g": 8.4, "position": Vector3(1.0,2.0,3.0)}, "Reduce thrust and inspect vehicle damage.")
	_expect(second.get("id") == "FD-000002", "New issues should receive the next sequence ID.")
	_expect(second.get("details", {}).get("position", {}).get("y") == 2.0, "Vector evidence should be normalised for export.")
	var state: Dictionary = diagnostics.snapshot()
	var restored = DiagnosticsScript.new()
	_expect(restored.restore(state, "world-1"), "A valid World diagnostic snapshot should restore.")
	_expect(restored.get_issue("FD-000002").get("severity") == "CRITICAL", "Restored diagnostics should retain severity and evidence.")
	_expect(not restored.restore(state, "world-2"), "A diagnostic snapshot must not restore into another World.")
	_expect(restored.build_report().contains("STRUCTURAL_OVERLOAD"), "Human-readable reports should contain fault codes.")
	_expect(restored.build_report("CRITICAL", "OPEN").contains("STRUCTURAL_OVERLOAD"), "Severity and lifecycle filters should retain matching issues.")
	_expect(not restored.build_report("WARNING", "OPEN").contains("STRUCTURAL_OVERLOAD"), "Severity filters should exclude non-matching issues.")
	_expect(not restored.build_report("CRITICAL", "RESOLVED").contains("STRUCTURAL_OVERLOAD"), "Status filters should exclude non-matching lifecycle states.")
	_expect(diagnostics.bind_world("world-2") and diagnostics.issues.is_empty(), "Switching Worlds should isolate diagnostic history.")
	_expect(not diagnostics.report_issue("", "SYSTEM", "ERROR", "Invalid"), "Invalid issue codes should be rejected.")
	if failures.is_empty():
		print("PASS: flight diagnostics IDs, deduplication, severity, lifecycle, evidence, report export and World isolation.")
		quit(0)
	else:
		for failure in failures:
			push_error(failure)
		quit(1)

func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
