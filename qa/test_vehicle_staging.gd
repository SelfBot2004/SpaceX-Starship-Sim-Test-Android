extends SceneTree

const Stack = preload("res://simulation/vehicle_stack.gd")
const StageModel = preload("res://simulation/vehicle_stage.gd")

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
	_check(stack.stages[1].engine_ignition_count == 1, "Hot-stage pre-ignition counts as the upper stage first engine start")
	_check(stack.separate_active_stage(2.0), "Hot staging separation succeeds")
	_check(stack.active_stage().stage_id == "starship", "Ship becomes active after staging")
	_check(not stack.stages[0].attached, "Separated booster no longer contributes attached mass")
	_check(stack.total_mass_kg() < initial_mass, "Stack mass drops after booster separation")
	_check(stack.events.size() == 3, "Ignition and staging events recorded")
	_check(stack.events[2].event == "HOT_STAGE_SEPARATION", "Hot staging event is explicitly classified")
	var restart_stack = Stack.new()
	var restart_stage = StageModel.new()
	restart_stage.stage_id = "saturn_s_ivb_restart_test"
	restart_stage.dry_mass_kg = 10000.0
	restart_stage.propellant_mass_kg = 5000.0
	restart_stage.thrust_n = 920000.0
	restart_stage.engine_count = 1
	restart_stage.engine_restart_capable = true
	restart_stage.max_engine_restarts = 1
	restart_stack.stages = [restart_stage]
	_check(restart_stack.ignite_active_stage(1.0), "Restart-capable upper stage accepts its initial ignition")
	_check(restart_stack.shutdown_active_stage(), "Upper-stage engine shutdown is recorded")
	_check(not restart_stack.active_stage().engines_ignited and restart_stack.active_stage().throttle == 0.0, "Shutdown removes thrust without discarding remaining propellant")
	_check(restart_stack.restart_active_stage(0.65), "Restart-capable upper stage accepts its one permitted restart")
	_check(restart_stack.active_stage().engine_restart_count == 1 and is_equal_approx(restart_stack.active_stage().throttle, 0.65), "Restart count and commanded throttle are retained")
	_check(not restart_stack.restart_active_stage(1.0), "Upper stage cannot exceed its configured restart limit")
	_check(not restart_stack.ignite_active_stage(1.0), "Initial ignition command cannot bypass the configured restart limit after shutdown")
	_check(restart_stack.events[-1].event == "ENGINE_RESTART", "Upper-stage restart is explicitly journalled")
	var restored_restart_stack = Stack.new()
	_check(restored_restart_stack.from_dict(restart_stack.to_dict()), "Upper-stage restart state survives stack save and restore")
	_check(restored_restart_stack.active_stage().engine_ignition_count == 2 and restored_restart_stack.active_stage().engine_restart_count == 1, "Restored restart and total ignition counters remain exact")
	var non_restart_stack = Stack.new()
	var non_restart_stage = Stack.StageDefinition.new()
	non_restart_stage.stage_id = "non_restartable_test"
	non_restart_stage.engine_count = 1
	non_restart_stage.propellant_mass_kg = 100.0
	non_restart_stack.stages = [non_restart_stage]
	_check(non_restart_stack.ignite_active_stage(), "Non-restartable stage can perform its initial ignition")
	_check(non_restart_stack.shutdown_active_stage(), "Non-restartable stage can shut down")
	_check(not non_restart_stack.restart_active_stage(), "Non-restartable engine rejects an attempted restart")
	var restored = Stack.new()
	_check(restored.from_dict(stack.to_dict()), "Stack configuration round-trips")
	_check(restored.active_stage().stage_id == "starship", "Active stage survives round-trip")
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
