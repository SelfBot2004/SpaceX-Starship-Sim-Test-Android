extends SceneTree

const BoosterScript = preload("res://scripts/super_heavy_vehicle.gd")
const StackControllerScript = preload("res://scripts/two_stage_stack_controller.gd")
var failures: Array[String] = []


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var ship := RigidBody3D.new()
	ship.name = "ShipStage"
	ship.mass = 100000.0
	ship.gravity_scale = 0.0
	ship.position = Vector3(0.0, 80.0, 0.0)
	var booster = BoosterScript.new()
	booster.name = "BoosterStage"
	booster.mass = 200000.0
	booster.gravity_scale = 0.0
	booster.position = Vector3(0.0, 0.0, 0.0)
	var controller = StackControllerScript.new()
	root.add_child(ship)
	root.add_child(booster)
	root.add_child(controller)
	await physics_frame

	var config := {
		"id": "two_stage_qa",
		"vehicle_id": "booster_stage_qa",
		"dry_mass_kg": 100000.0,
		"propellant_capacity_kg": 100000.0,
		"engines": [{"id":"qa_engine","max_thrust_n":1000000.0,"specific_impulse_s":300.0,"position_m":Vector3.ZERO}]
	}
	_expect(booster.configure(config), "Booster configuration should load.")
	_expect(controller.connect_stages(ship, booster), "Rigid ship and booster should connect with a locked interstage joint.")
	_expect(controller.interstage_joint != null and is_instance_valid(controller.interstage_joint), "Interstage joint should exist while stacked.")
	var premature := controller.separate_stages(1000000.0)
	_expect(not bool(premature.get("ok", false)), "Separation must be blocked before the booster reaches staging.")
	_expect(controller.interstage_joint != null and is_instance_valid(controller.interstage_joint), "Rejected separation must leave the interstage joint intact.")

	_expect(booster.set_flight_phase("ASCENT"), "Booster should enter ascent.")
	_expect(booster.set_flight_phase("STAGING"), "Booster should enter staging.")
	ship.linear_velocity = Vector3(0.0, 120.0, 0.0)
	booster.linear_velocity = Vector3(0.0, 120.0, 0.0)
	var before_momentum: Vector3 = ship.linear_velocity * ship.mass + booster.linear_velocity * booster.mass
	var separated := controller.separate_stages(1000000.0)
	_expect(bool(separated.get("ok", false)), "Staging should release the joint and apply the separation impulse.")
	_expect(controller.interstage_joint == null, "Interstage joint should be removed after separation.")
	_expect(controller.separation_complete, "Separation should become a one-shot event.")
	_expect(booster.flight_phase == "BOOSTBACK", "Booster should transition to boostback after separation.")
	_expect(ship.linear_velocity.y > 120.0 and booster.linear_velocity.y < 120.0, "Equal and opposite impulses should move the stages apart.")
	await physics_frame
	var after_momentum: Vector3 = ship.linear_velocity * ship.mass + booster.linear_velocity * booster.mass
	_expect((after_momentum - before_momentum).length() < 0.1, "Stage separation should conserve total linear momentum.")
	var repeat := controller.separate_stages(1000000.0)
	_expect(not bool(repeat.get("ok", false)), "Repeated stage separation must be rejected.")
	_expect(is_equal_approx(float(separated.get("momentum_error_kg_m_s", -1.0)), 0.0), "Separation telemetry should report negligible momentum error.")

	controller.queue_free()
	ship.queue_free()
	booster.queue_free()
	await process_frame
	if failures.is_empty():
		print("PASS: two-stage interstage lock, staging gate, equal-and-opposite impulse, momentum conservation and one-shot separation.")
		quit(0)
	else:
		for failure in failures:
			push_error(failure)
		quit(1)


func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
