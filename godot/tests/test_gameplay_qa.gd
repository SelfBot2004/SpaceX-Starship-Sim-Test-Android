extends SceneTree

const VehicleScene = preload("res://scenes/flight_vehicle.tscn")
const FlightModel = preload("res://scripts/flight_model.gd")
var passed := 0
var failed := 0

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var vehicle := VehicleScene.instantiate() as FlightVehicle
	root.add_child(vehicle)
	await process_frame
	await physics_frame
	_case("01_scene_initialization", vehicle != null and is_instance_valid(vehicle) and vehicle.get_node_or_null("CollisionShape3D") != null, "Starship scene and collision shape instantiate.")

	_case("02_engine_roster", vehicle.engine_running.size() == 6 and vehicle.engine_is_vacuum.size() == 6 and vehicle.plume_nodes.size() == 6, "Six engines and six individual plume nodes exist.")
	vehicle.start_automated_test_flight()
	_case("03_autopilot_engagement", vehicle.control_mode == "AUTOPILOT" and vehicle.autopilot_phase == "ASCENT" and vehicle.get_running_engine_count() == 3, "Autopilot starts with three sea-level engines.")

	vehicle._update_automated_flight(1.0/60.0,9.81,2250000.0)
	_case("04_liftoff_guidance", vehicle.throttle_command > 0.0 and vehicle.throttle_command <= 1.0, "Ascent guidance commands a valid positive throttle.")

	var start_height := vehicle.global_position.y
	for frame in range(240):
		await physics_frame
	var clearance := vehicle.global_position.y-start_height
	_case("05_physical_pad_clearance", clearance > 2.0 and vehicle.linear_velocity.y > 0.0, "RigidBody clears launch position in four seconds; clearance %.2f m, vertical speed %.2f m/s, throttle %.3f, actual=%s, thrust %.0f N, engines=%s." % [clearance,vehicle.linear_velocity.y,vehicle.throttle_command,str(vehicle.engine_actual_throttle),vehicle.current_thrust_n,str(vehicle.engine_running)])

	var drag := FlightModel.aerodynamic_drag_force(Vector3(0.0,-100.0,0.0),6000.0,1.05,420.0)
	_case("06_atmosphere_and_drag", FlightModel.air_density(6000.0) < FlightModel.air_density(0.0) and drag.y > 0.0 and FlightModel.dynamic_pressure(100.0,6000.0) > 1000.0, "Density, descent drag and dynamic pressure behave consistently.")

	var flip_slow := FlightModel.flip_initiation_altitude_m(-60.0)
	var flip_fast := FlightModel.flip_initiation_altitude_m(-100.0)
	var flip_extreme := FlightModel.flip_initiation_altitude_m(-160.0)
	_case("07_dynamic_flip_altitude", flip_slow >= 1200.0 and flip_fast > flip_slow and flip_extreme <= 2200.0, "Trigger scales with descent speed: %.0f / %.0f / %.0f m." % [flip_slow,flip_fast,flip_extreme])

	vehicle.autopilot_phase = "BELLYFLOP"
	vehicle.global_position = Vector3(-120.0,1100.0,0.0)
	vehicle.linear_velocity = Vector3(0.0,-60.0,0.0)
	vehicle._update_automated_flight(1.0/60.0,9.81,2250000.0)
	_case("08_bellyflop_to_flip", vehicle.autopilot_phase == "FLIP" and vehicle.get_running_engine_count() >= 2, "Bellyflop guidance starts the powered flip at the calculated trigger.")

	vehicle.global_basis = Basis.IDENTITY
	vehicle._update_automated_flight(1.0/60.0,9.81,2250000.0)
	_case("09_flip_to_landing", vehicle.autopilot_phase == "LANDING" and vehicle.throttle_command > 0.0, "Upright attitude transitions to powered landing.")

	vehicle.set_throttle(0.42)
	vehicle._update_automated_flight(1.0/60.0,9.81,2250000.0)
	var override_ok := vehicle.control_mode == "AUTOPILOT" and vehicle.pilot_throttle_override and is_equal_approx(vehicle.throttle_command,0.42)
	vehicle.clear_throttle_override()
	var saved := vehicle.get_persistent_state()
	var restored := VehicleScene.instantiate() as FlightVehicle
	root.add_child(restored)
	await process_frame
	restored.apply_persistent_state(saved)
	var saved_position := Vector3(float(saved.get("position_m",[0.0,0.0,0.0])[0]),float(saved.get("position_m",[0.0,0.0,0.0])[1]),float(saved.get("position_m",[0.0,0.0,0.0])[2]))
	var restore_ok := restored.global_position.distance_to(saved_position) < 0.01 and is_equal_approx(restored.propellant_remaining_kg,float(saved.get("propellant_remaining_kg",-1.0)))
	_case("10_controls_and_world_restore", override_ok and restore_ok, "Manual throttle override and World vehicle-state restoration work.")

	vehicle.queue_free()
	restored.queue_free()
	print("GAMEPLAY_QA_SUMMARY passed=%d failed=%d total=%d" % [passed,failed,passed+failed])
	quit(0 if failed == 0 else 1)

func _case(test_name: String, condition: bool, detail: String) -> void:
	if condition:
		passed += 1
		print("PASS %s :: %s" % [test_name,detail])
	else:
		failed += 1
		push_error("FAIL %s :: %s" % [test_name,detail])
