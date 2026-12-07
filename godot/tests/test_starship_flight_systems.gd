extends SceneTree

const VehicleScene = preload("res://scenes/flight_vehicle.tscn")

var failures: Array[String] = []


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var vehicle := VehicleScene.instantiate() as FlightVehicle
	root.add_child(vehicle)
	await process_frame
	await physics_frame

	_expect(vehicle.engine_actual_throttle.size() == 6, "All six Ship engines must have independent actual-throttle state.")
	_expect(vehicle.engine_start_elapsed_s.size() == 6, "All six engines must have independent ignition timers.")
	_expect(vehicle.engine_health_fraction.size() == 6, "All six engines must have independent health state.")

	for i in range(vehicle.engine_running.size()):
		vehicle.engine_running[i] = i == 0
	vehicle.throttle_command = 0.5
	vehicle._step_engine_transients(0.05)
	_expect(is_equal_approx(vehicle.engine_actual_throttle[0],0.0), "Engine must observe the ignition delay before producing thrust.")
	vehicle._step_engine_transients(0.05)
	_expect(vehicle.engine_actual_throttle[0] > 0.0 and vehicle.engine_actual_throttle[0] < 0.5, "Engine must spool up progressively after ignition.")
	vehicle.pitch_command = 1.0
	vehicle._step_engine_transients(0.1)
	_expect(vehicle.engine_gimbal_pitch_actual[0] > 0.0, "Engine gimbal must respond to the pitch command.")
	_expect(vehicle.engine_gimbal_pitch_actual[0] < deg_to_rad(8.0), "Engine gimbal must not teleport to its commanded limit.")
	vehicle._step_flap_actuators(0.1)
	_expect(vehicle.current_flap_deflections[0] > 0.0, "Aerodynamic flap actuators must respond to the attitude command.")
	_expect(vehicle.current_flap_deflections[0] < deg_to_rad(30.0), "Aerodynamic flap deflection must respect the actuator rate limit.")

	var mass_at_full_load := vehicle.mass
	var com_at_full_load := vehicle.center_of_mass_local.y
	vehicle.propellant_remaining_kg = 100000.0
	vehicle._sync_mass_properties()
	_expect(vehicle.mass < mass_at_full_load, "RigidBody mass must update when propellant is consumed.")
	_expect(vehicle.center_of_mass_local.y < com_at_full_load, "RigidBody centre of mass must update as propellant mass falls.")
	_expect(vehicle.current_inertia_kg_m2.x > 0.0 and vehicle.current_inertia_kg_m2.y > 0.0, "RigidBody inertia must remain positive after mass-property updates.")

	_expect(vehicle.set_engine_health_fraction(0,0.0,"QA_ENGINE_OUT"), "Engine health API must accept a valid engine index.")
	_expect(is_equal_approx(vehicle.get_engine_available_thrust_n(0),0.0), "A failed engine must contribute no available thrust.")
	_expect(not vehicle.set_engine_running(0,true), "A failed engine must be prevented from restarting.")

	var saved_state := vehicle.get_persistent_state()
	var saved_throttle: Array = saved_state.get("engine_actual_throttle",[])
	var saved_health: Array = saved_state.get("engine_health_fraction",[])
	var saved_flaps: Array = saved_state.get("flap_deflections_rad",[])
	_expect(saved_throttle.size() == 6, "World snapshots must preserve per-engine throttle transients.")
	_expect(saved_health.size() == 6, "World snapshots must preserve per-engine health.")
	_expect(saved_flaps.size() == 4, "World snapshots must preserve the four actual flap deflections.")

	vehicle.dynamic_pressure_pa = vehicle.structural_max_q_pa*2.0
	vehicle._previous_velocity_for_loads = vehicle.linear_velocity
	vehicle._update_structural_loads(25.0,9.81)
	_expect(vehicle.structural_failure_triggered, "Sustained structural overload must trigger a vehicle failure state.")
	_expect(vehicle.autopilot_phase == "STRUCTURAL_FAILURE", "Structural failure must terminate automated flight guidance.")
	_expect(vehicle.last_flight_event == "STRUCTURAL_FAILURE", "Structural failure must emit a flight event.")
	vehicle.set_throttle(1.0)
	_expect(is_equal_approx(vehicle.throttle_command,0.0), "Throttle commands must remain locked out after structural failure.")
	_expect(not vehicle.set_engine_running(1,true), "Engine restart must remain locked out after structural failure.")
	vehicle.set_control_mode("AUTOPILOT")
	_expect(vehicle.control_mode == "MANUAL", "Autopilot must not re-engage a structurally failed vehicle.")

	vehicle.queue_free()
	await process_frame
	if failures.is_empty():
		print("PASS: Starship engine transients, gimbal rate limits, engine health, variable mass, centre of mass, inertia and persistence contracts.")
		quit(0)
	else:
		for failure in failures:
			push_error(failure)
		quit(1)


func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
