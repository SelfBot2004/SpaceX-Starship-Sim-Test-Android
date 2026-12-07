extends SceneTree

const BoosterScript = preload("res://scripts/super_heavy_vehicle.gd")
const BoosterScene = preload("res://scenes/super_heavy_vehicle.tscn")
const CatchScript = preload("res://scripts/super_heavy_catch_controller.gd")
var failures: Array[String] = []


func _initialize() -> void:
	call_deferred("_run")


func _make_landing_booster(vehicle_id: String) -> SuperHeavyVehicle:
	var booster := BoosterScene.instantiate() as SuperHeavyVehicle
	root.add_child(booster)
	await process_frame
	# Keep catch-envelope tests deterministic: gravity drift between setup and contact
	# must not turn a valid synthetic contact into an unrelated envelope failure.
	booster.gravity_scale = 0.0
	booster.global_position = Vector3.ZERO
	booster.global_rotation = Vector3.ZERO
	booster.linear_velocity = Vector3.ZERO
	booster.angular_velocity = Vector3.ZERO
	var config := {
		"id":"catch_test_config",
		"vehicle_id":vehicle_id,
		"dry_mass_kg":100000.0,
		"propellant_capacity_kg":10000.0,
		"engines":[
			{"id":"catch_engine_a","max_thrust_n":100000.0,"specific_impulse_s":300.0,"position_m":[0.0,0.0,0.0]},
			{"id":"catch_engine_b","max_thrust_n":100000.0,"specific_impulse_s":300.0,"position_m":[1.0,0.0,0.0]}
		],
		"aerodynamic_surfaces":[]
	}
	booster.configure(config)
	booster.set_flight_phase("ASCENT")
	booster.set_flight_phase("STAGING")
	booster.set_flight_phase("BOOSTBACK")
	booster.set_flight_phase("ENTRY")
	booster.set_flight_phase("LANDING")
	return booster


func _run() -> void:
	var sensor_parent := Node3D.new()
	sensor_parent.name = "CatchSensorTestParent"
	root.add_child(sensor_parent)
	var controller := CatchScript.new() as SuperHeavyCatchController
	sensor_parent.add_child(controller)
	await process_frame
	_expect(controller.configure(sensor_parent,Vector3.ZERO,0.0,51.0,10.0),"Booster catch controller should configure its two tower contact sensors.")
	_expect(controller.left_sensor != null and controller.right_sensor != null,"Both independent grid-fin catch sensors should exist.")
	var booster := await _make_landing_booster("booster_catch_qa")
	booster.linear_velocity = Vector3(0.0,-0.5,0.0)
	booster.set_engine_running("catch_engine_a",true)
	booster.set_throttle(0.5)
	_expect(controller.arm(),"Catch controller should arm before booster arrival.")
	var position_before := booster.global_position
	var velocity_before := booster.linear_velocity
	_expect(controller.register_contact("LEFT",booster),"First valid catch-arm contact should register.")
	_expect(controller.contact_state == "CONTACT_PENDING" and booster.flight_phase == "LANDING","One contact alone must not secure the booster.")
	_expect(controller.register_contact("RIGHT",booster),"Second independent contact should complete capture.")
	_expect(controller.contact_state == "CAPTURED" and booster.flight_phase == "SECURED","Two valid contacts should secure the booster.")
	_expect(booster.recovery_outcome == "CAUGHT" and booster.recovery_event.get("event","") == "SUPER_HEAVY_CAUGHT","Successful catch outcome must be written into booster persistence state.")
	_expect(booster.global_position.is_equal_approx(position_before) and booster.linear_velocity.is_equal_approx(velocity_before),"Catch must not teleport the booster or zero its velocity.")
	_expect(is_equal_approx(booster.throttle_command,0.0) and not booster.engine_states[0]["running"],"Successful catch must command engine shutdown and zero throttle.")
	_expect(bool(controller.capture_event.get("teleport_or_velocity_zeroing",true)) == false,"Catch telemetry must explicitly record no teleport or velocity zeroing.")
	var saved := controller.get_persistent_state()
	var restored_controller := CatchScript.new() as SuperHeavyCatchController
	root.add_child(restored_controller)
	await process_frame
	_expect(restored_controller.configure(sensor_parent,Vector3.ZERO,0.0,51.0,10.0),"A second catch controller should configure for persistence restore.")
	_expect(restored_controller.restore_persistent_state(saved,booster),"Captured booster catch state should restore.")
	_expect(restored_controller.contact_state == "CAPTURED","Restored catch controller should remain captured.")

	var missed_booster := await _make_landing_booster("booster_missed_qa")
	missed_booster.global_position = Vector3(5.0,0.0,0.0)
	restored_controller.reset()
	_expect(restored_controller.arm(),"Catch controller should re-arm for a separate recovery attempt.")
	_expect(not restored_controller.register_contact("LEFT",missed_booster),"Out-of-envelope contact must be rejected.")
	_expect(restored_controller.contact_state == "MISSED","Out-of-envelope contact should be recorded as a missed catch.")

	var timeout_booster := await _make_landing_booster("booster_timeout_qa")
	timeout_booster.linear_velocity = Vector3(0.0,-0.5,0.0)
	restored_controller.reset()
	_expect(restored_controller.arm(),"Catch controller should re-arm for a timeout test.")
	_expect(restored_controller.register_contact("LEFT",timeout_booster),"Single contact should begin the catch timeout window; state=%s reason=%s position=%s speed=%s" % [restored_controller.contact_state,restored_controller.last_failure_reason,str(timeout_booster.global_position),str(timeout_booster.linear_velocity)])
	restored_controller._process(1.0)
	_expect(restored_controller.contact_state == "MISSED" and restored_controller.last_failure_reason == "second_contact_timeout","A missing second contact should produce a missed-catch outcome.")
	_expect(timeout_booster.recovery_outcome == "MISSED_CATCH","Missed catch should persist on the booster for divert/recovery handling.")

	controller.queue_free()
	restored_controller.queue_free()
	sensor_parent.queue_free()
	booster.queue_free()
	missed_booster.queue_free()
	timeout_booster.queue_free()
	await process_frame
	if failures.is_empty():
		print("PASS: Super Heavy two-contact catch, envelope/load gates, no-teleport capture, missed catch and persistence.")
		quit(0)
	else:
		for failure in failures:
			push_error(failure)
		quit(1)


func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
