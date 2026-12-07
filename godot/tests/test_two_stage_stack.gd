extends SceneTree

const BoosterScript = preload("res://scripts/super_heavy_vehicle.gd")
const StackControllerScript = preload("res://scripts/two_stage_stack_controller.gd")
const WorldStoreScript = preload("res://scripts/world_store.gd")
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
	var world_store = WorldStoreScript.new()
	root.add_child(ship)
	root.add_child(booster)
	root.add_child(controller)
	await physics_frame
	print("TRACE two-stage: initial physics frame complete")
	world_store.delete_world(3)
	_expect(world_store.create_world(3, "Two Stage QA"), "A clean QA World slot should be created.")
	var world: Dictionary = world_store.load_world(3)

	var config := {
		"id": "two_stage_qa",
		"vehicle_id": "booster_stage_qa",
		"hot_staging_required":true,
		"dry_mass_kg": 100000.0,
		"propellant_capacity_kg": 100000.0,
		"engines": [{"id":"qa_engine","max_thrust_n":1000000.0,"specific_impulse_s":300.0,"position_m":Vector3.ZERO}],
		"aerodynamic_surfaces": [{"id":"fin_qa","area_m2":2.0,"drag_coefficient":0.8,"lift_coefficient_per_rad":1.5,"control_limit_rad":0.25,"position_m":Vector3(4.0,30.0,0.0),"normal_local":Vector3.RIGHT}]
	}
	_expect(booster.configure(config), "Booster configuration should load.")
	print("TRACE two-stage: booster configured")
	_expect(booster.set_aerodynamic_surface_command("fin_qa", 0.12), "Grid-fin state should be configurable before saving the booster.")
	_expect(controller.connect_stages(ship, booster, "ship_stage_qa", "stack_qa_01"), "Rigid ship and booster should connect with a locked interstage joint.")
	print("TRACE two-stage: stages connected")
	_expect(controller.interstage_joint != null and is_instance_valid(controller.interstage_joint), "Interstage joint should exist while stacked.")
	_expect(booster.stack_attached and booster.center_of_mass_mode == RigidBody3D.CENTER_OF_MASS_MODE_AUTO,"A stacked booster must use combined-stack rigid-body mass properties until separation.")
	_expect(controller.write_to_world(world, world_store), "Both stacked stages and their stable relationship should be written to the World.")
	print("TRACE two-stage: world records written")
	_expect(world_store.save_world(3, world), "Stacked stage records should save to disk.")
	world = world_store.load_world(3)
	_expect(world.get("vehicles", []).size() == 2, "World should contain separate Ship and Super Heavy vehicle records.")
	_expect(str(world["vehicles"][0].get("vehicle_id", "")) == "ship_stage_qa", "Ship persistence must use a stable ID rather than a runtime instance ID.")
	var premature := controller.separate_stages(1000000.0)
	_expect(not bool(premature.get("ok", false)), "Separation must be blocked before the booster reaches staging.")
	_expect(controller.interstage_joint != null and is_instance_valid(controller.interstage_joint), "Rejected separation must leave the interstage joint intact.")

	_expect(booster.set_flight_phase("ASCENT"), "Booster should enter ascent.")
	_expect(booster.set_flight_phase("STAGING"), "Booster should enter staging.")
	var ignition_missing := controller.separate_stages(1000000.0)
	_expect(not bool(ignition_missing.get("ok",false)) and str(ignition_missing.get("reason","")) == "hot_staging_ignition_or_ring_interlock_not_satisfied","Required hot-stage separation must be blocked until Ship ignition is registered.")
	_expect(controller.begin_hot_staging(),"Stack controller should arm the hot-stage ring.")
	print("TRACE two-stage: hot staging armed")
	_expect(not controller.register_ship_ignition(0,0.5),"Zero-engine Ship ignition must be rejected.")
	_expect(controller.register_ship_ignition(6,0.65),"Six-engine Ship ignition should arm the separation event.")
	print("TRACE two-stage: Ship ignition registered")
	var hot_stage_exposure := controller.update_hot_staging_exposure(150000.0,42000.0,3500000.0,0.5)
	_expect(bool(hot_stage_exposure.get("valid",false)),"Stack controller should route plume exposure and structural loads into the ring.")
	ship.linear_velocity = Vector3(0.0, 120.0, 0.0)
	booster.linear_velocity = Vector3(0.0, 120.0, 0.0)
	var before_momentum: Vector3 = ship.linear_velocity * ship.mass + booster.linear_velocity * booster.mass
	print("TRACE two-stage: about to separate")
	var separated := controller.separate_stages(1000000.0)
	print("TRACE two-stage: separation returned")
	_expect(bool(separated.get("ok", false)), "Staging should release the joint and apply the separation impulse.")
	_expect(controller.interstage_joint == null, "Interstage joint should be removed after separation.")
	_expect(controller.separation_complete, "Separation should become a one-shot event.")
	_expect(booster.flight_phase == "BOOSTBACK", "Booster should transition to boostback after separation.")
	_expect(not booster.stack_attached and booster.center_of_mass_mode == RigidBody3D.CENTER_OF_MASS_MODE_CUSTOM,"After separation the booster must switch to its own variable mass properties.")
	_expect(booster.hot_staging_ring.ring_state == "SEPARATED","Successful staging must update the hot-stage ring lifecycle.")
	_expect(str(separated.get("hot_staging_ring_state","")) == "SEPARATED","Stage separation telemetry must identify the ring state.")
	_expect(ship.linear_velocity.y > 120.0 and booster.linear_velocity.y < 120.0, "Equal and opposite impulses should move the stages apart.")
	var after_momentum: Vector3 = ship.linear_velocity * ship.mass + booster.linear_velocity * booster.mass
	_expect((after_momentum - before_momentum).length() < 0.1, "Stage separation should conserve total linear momentum.")
	var repeat := controller.separate_stages(1000000.0)
	_expect(not bool(repeat.get("ok", false)), "Repeated stage separation must be rejected.")
	_expect(is_equal_approx(float(separated.get("momentum_error_kg_m_s", -1.0)), 0.0), "Separation telemetry should report negligible momentum error.")
	_expect(controller.write_to_world(world, world_store), "Separated stage states and event history should update the World.")
	_expect(world_store.save_world(3, world), "Separated stage states should save to disk.")
	print("TRACE two-stage: separated world saved")
	var reloaded_world: Dictionary = world_store.load_world(3)
	_expect(reloaded_world.get("vehicles", []).size() == 2, "Reloaded World should retain both stage records.")
	_expect(str(reloaded_world["vehicles"][0].get("stage_status", "")) == "SEPARATED", "Reloaded Ship record should retain the separated state.")
	_expect(reloaded_world.get("continuity_event_history", []).size() == 1, "World should retain a single stage-separation continuity event.")
	var saved_booster_state: Dictionary = reloaded_world["vehicles"][1]["state"]
	_expect(saved_booster_state["engine_states"][0]["position_m"] is Array, "Engine position vectors must be converted to JSON-safe arrays.")
	_expect(saved_booster_state["aerodynamic_surfaces"][0]["position_m"] is Array, "Grid-fin position vectors must be converted to JSON-safe arrays.")
	_expect(booster.apply_persistent_state(saved_booster_state), "Booster engine, grid-fin and physical state should restore from the saved World record.")
	print("TRACE two-stage: booster state restored")
	_expect(is_equal_approx(float(booster.aerodynamic_surfaces[0]["command_rad"]), 0.12), "Grid-fin deflection should survive a World save and restore.")
	var restored_stack = StackControllerScript.new()
	root.add_child(restored_stack)
	_expect(restored_stack.restore_persistent_state(reloaded_world["vehicles"][0]["stack_state"], ship, booster), "A separated stack relationship should restore without recreating the interstage joint.")
	_expect(restored_stack.separation_complete and restored_stack.interstage_joint == null, "Restored separated stack must remain physically separated.")
	world_store.delete_world(3)
	restored_stack.queue_free()

	controller.queue_free()
	ship.queue_free()
	booster.queue_free()
	await process_frame
	print("TRACE two-stage: cleanup complete")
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
