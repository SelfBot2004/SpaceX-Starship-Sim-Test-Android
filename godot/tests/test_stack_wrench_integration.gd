extends SceneTree

const StackControllerScript = preload("res://scripts/two_stage_stack_controller.gd")
var failures: Array[String] = []

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var controller = StackControllerScript.new()
	root.add_child(controller)
	_test_wrench_conservation(controller)
	_test_invalid_inputs(controller)
	controller.queue_free()
	print("QA_STACK_WRENCH_SUMMARY failed=%d" % failures.size())
	quit(1 if not failures.is_empty() else 0)

func _test_wrench_conservation(controller: TwoStageStackController) -> void:
	var force := Vector3(1200000.0, 34000000.0, -800000.0)
	var torque := Vector3(4200000.0, -900000.0, 1700000.0)
	var delta_s := 0.02
	var ship_mass := 120000.0
	var booster_mass := 3850000.0
	var booster_offset := Vector3(0.0, -35.0, 0.0)
	var result: Dictionary = controller.calculate_shared_stack_wrench(force, torque, delta_s, ship_mass, booster_mass, booster_offset)
	_check(bool(result.get("valid", false)), "Finite stack wrench with positive stage masses is accepted.")
	var total_linear: Vector3 = result.get("total_linear_impulse_ns", Vector3.ZERO)
	var split_linear: Vector3 = result.get("ship_linear_impulse_ns", Vector3.ZERO) + result.get("booster_linear_impulse_ns", Vector3.ZERO)
	var total_angular: Vector3 = result.get("total_angular_impulse_nms", Vector3.ZERO)
	var split_angular: Vector3 = result.get("ship_angular_impulse_nms", Vector3.ZERO) + result.get("booster_angular_impulse_nms", Vector3.ZERO)
	_check((split_linear-total_linear).length() < 0.0001, "Ship and booster linear impulses sum to the single engine resultant.")
	_check((split_angular-total_angular).length() < 0.0001, "Ship and booster angular impulses sum to the single engine resultant torque.")
	_check((total_linear-force*delta_s).length() < 0.0001, "Stack linear impulse equals force multiplied by the physics step.")
	var expected_stack_torque := torque + booster_offset.cross(force)
	_check((total_angular-expected_stack_torque*delta_s).length() < 0.0001, "Booster torque is translated to the combined-stack centre of mass before integration.")
	var ship_fraction := float(result.get("ship_mass_fraction", 0.0))
	var booster_fraction := float(result.get("booster_mass_fraction", 0.0))
	_check(is_equal_approx(ship_fraction+booster_fraction, 1.0), "Mass fractions sum to one.")
	_check(ship_fraction < booster_fraction, "The heavier booster receives the larger share of the partitioned wrench.")
	print("QA_STACK_WRENCH_TRACE linear_error=%.8f angular_error=%.8f ship_fraction=%.8f booster_fraction=%.8f" % [(split_linear-total_linear).length(), (split_angular-total_angular).length(), ship_fraction, booster_fraction])

func _test_invalid_inputs(controller: TwoStageStackController) -> void:
	_check(not bool(controller.calculate_shared_stack_wrench(Vector3.ZERO, Vector3.ZERO, 0.0, 1.0, 1.0).get("valid", false)), "Zero physics delta is rejected.")
	_check(not bool(controller.calculate_shared_stack_wrench(Vector3.ZERO, Vector3.ZERO, 0.01, 0.0, 1.0).get("valid", false)), "Zero ship mass is rejected.")
	_check(not bool(controller.calculate_shared_stack_wrench(Vector3(INF, 0.0, 0.0), Vector3.ZERO, 0.01, 1.0, 1.0).get("valid", false)), "Non-finite force is rejected.")
	_check(not bool(controller.calculate_shared_stack_wrench(Vector3.ZERO, Vector3.ZERO, 0.01, 1.0, 1.0, Vector3(INF, 0.0, 0.0)).get("valid", false)), "Non-finite stack COM offset is rejected.")

func _check(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
		push_error("FAIL: " + message)
	else:
		print("PASS: " + message)
