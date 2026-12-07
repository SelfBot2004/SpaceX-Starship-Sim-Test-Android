extends SceneTree

const Guidance = preload("res://simulation/entry_guidance.gd")
var failures: Array[String] = []

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var guidance = Guidance.new()
	guidance.reset()
	var entry: Dictionary = guidance.compute(120000.0, Vector2(1000.0, -100.0), 0.0)
	_check(str(entry.phase) == "ENTRY", "Entry interface phase selected")
	var belly: Dictionary = guidance.compute(30000.0, Vector2(1000.0, -100.0), 0.0)
	_check(str(belly.phase) == "BELLY_FLOP", "Belly-flop phase selected")
	_check(float(belly.target_attitude_rad) > 0.0, "Belly-flop commands a nonvertical attitude")
	var flip: Dictionary = guidance.compute(2000.0, Vector2(100.0, -50.0), 1.0)
	_check(str(flip.phase) == "LANDING_BURN", "Landing-burn phase selected below burn altitude")
	_check(float(flip.target_attitude_rad) == 0.0, "Landing sequence commands upright attitude")
	_check(float(flip.attitude_rate_limit_rad_s) > 0.45, "Flip permits faster attitude slew")
	var touchdown: Dictionary = guidance.compute(0.0, Vector2(0.0, -1.0), 0.0)
	_check(bool(touchdown.touchdown), "Touchdown state detected")
	if failures.is_empty():
		print("ENTRY_GUIDANCE_TESTS_PASS")
		quit(0)
	else:
		for failure in failures:
			push_error(failure)
		print("ENTRY_GUIDANCE_TESTS_FAIL count=%d" % failures.size())

func _check(condition: bool, description: String) -> void:
	if condition:
		print("PASS: " + description)
	else:
		failures.append(description)
