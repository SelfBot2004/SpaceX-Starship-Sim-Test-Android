extends SceneTree

const Guidance = preload("res://simulation/booster_recovery_guidance.gd")
var failures: Array[String] = []

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var guidance = Guidance.new()
	guidance.reset(0.0)
	var return_command: Dictionary = guidance.compute(Vector2(20000.0, 60000.0), Vector2(500.0, -100.0), 200000.0, 2000000.0)
	_check(str(return_command.phase) == "BOOSTBACK", "High-altitude booster enters boostback phase")
	_check(float(return_command.pitch_rad) < 0.0, "Booster commands retrograde/downrange correction")
	_check(float(return_command.throttle) >= 0.0 and float(return_command.throttle) <= 1.0, "Booster throttle remains bounded")
	var entry_command: Dictionary = guidance.compute(Vector2(10000.0, 30000.0), Vector2(100.0, -50.0), 150000.0, 1500000.0)
	_check(str(entry_command.phase) == "ENTRY", "Booster transitions to entry phase")
	var landing_command: Dictionary = guidance.compute(Vector2(20.0, 1000.0), Vector2(5.0, -20.0), 120000.0, 1200000.0)
	_check(str(landing_command.phase) == "LANDING", "Booster transitions to landing phase")
	var catch_command: Dictionary = guidance.compute(Vector2(0.0, 50.0), Vector2(0.0, -1.0), 120000.0, 1200000.0)
	_check(str(catch_command.phase) == "TERMINAL", "Booster enters terminal catch phase")
	_check(bool(catch_command.catch_ready), "Catch envelope recognises aligned low-speed booster at tower height")
	var below_tower_command: Dictionary = guidance.compute(Vector2(0.0, 30.0), Vector2(0.0, -1.0), 120000.0, 1200000.0)
	_check(not bool(below_tower_command.catch_ready), "Booster does not claim catch readiness after falling below the tower envelope")
	if failures.is_empty():
		print("BOOSTER_RECOVERY_GUIDANCE_TESTS_PASS")
		quit(0)
	else:
		for failure in failures:
			push_error(failure)
		print("BOOSTER_RECOVERY_GUIDANCE_TESTS_FAIL count=%d" % failures.size())
		quit(1)

func _check(condition: bool, description: String) -> void:
	if condition:
		print("PASS: " + description)
	else:
		failures.append(description)
