extends SceneTree

const Stack = preload("res://simulation/vehicle_stack.gd")

var failures: Array[String] = []

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var stack = Stack.new()
	_check(stack.stages.size() == 2, "Default stack contains booster and ship")
	var initial_mass := stack.total_mass_kg()
	_check(initial_mass > 4000000.0, "Stack mass includes both attached stages")
	_check(stack.ignite_active_stage(1.0), "Booster engine ignition accepted")
	_check(stack.arm_hot_staging(), "Upper-stage pre-ignition accepted")
	_check(stack.stages[1].engines_ignited, "Upper-stage engine state armed before separation")
	_check(stack.separate_active_stage(2.0), "Hot staging separation succeeds")
	_check(stack.active_stage().stage_id == "starship", "Ship becomes active after staging")
	_check(not stack.stages[0].attached, "Separated booster no longer contributes attached mass")
	_check(stack.total_mass_kg() < initial_mass, "Stack mass drops after booster separation")
	_check(stack.events.size() == 3, "Ignition and staging events recorded")
	_check(stack.events[2].event == "HOT_STAGE_SEPARATION", "Hot staging event is explicitly classified")
	var restored = Stack.new()
	_check(restored.from_dict(stack.to_dict()), "Stack configuration round-trips")
	_check(restored.active_stage().stage_id == "starship", "Active stage survives round-trip")
	var armed_stack := Stack.new()
	_check(armed_stack.ignite_active_stage(1.0) and armed_stack.arm_hot_staging(), "Valid pre-separation hot-stage state can be prepared")
	var armed_snapshot: Dictionary = armed_stack.to_dict()
	var unarmed_upper_snapshot: Dictionary = armed_snapshot.duplicate(true)
	unarmed_upper_snapshot["hot_staging_armed"] = false
	var unarmed_upper_restore := Stack.new()
	_check(not unarmed_upper_restore.from_dict(unarmed_upper_snapshot), "Stack restore rejects an ignited upper stage without hot-staging armed")
	var orphaned_upper_command: Dictionary = armed_snapshot.duplicate(true)
	orphaned_upper_command["hot_staging_armed"] = false
	orphaned_upper_command["stages"][1]["engines_ignited"] = false
	orphaned_upper_command["stages"][1]["throttle"] = 0.1
	var orphaned_upper_restore := Stack.new()
	_check(not orphaned_upper_restore.from_dict(orphaned_upper_command), "Stack restore rejects upper-stage throttle commands without hot-staging armed")
	var thrusting_upper_snapshot: Dictionary = armed_snapshot.duplicate(true)
	thrusting_upper_snapshot["stages"][1]["throttle"] = 0.1
	var thrusting_upper_restore := Stack.new()
	_check(not thrusting_upper_restore.from_dict(thrusting_upper_snapshot), "Stack restore rejects non-zero upper-stage throttle before separation")
	var malformed_stack_data: Dictionary = stack.to_dict()
	var malformed_stages: Array = malformed_stack_data.get("stages", []).duplicate(true)
	malformed_stages[0]["attached"] = true
	malformed_stack_data["stages"] = malformed_stages
	var malformed_stack := Stack.new()
	_check(not malformed_stack.from_dict(malformed_stack_data), "Stack restore rejects a detached-stage/active-index contradiction")
	if failures.is_empty():
		print("VEHICLE_STAGING_TESTS_PASS")
		quit(0)
	else:
		for failure in failures:
			push_error(failure)
		print("VEHICLE_STAGING_TESTS_FAIL count=%d" % failures.size())
		quit(1)

func _check(condition: bool, description: String) -> void:
	if condition:
		print("PASS: " + description)
	else:
		failures.append(description)
