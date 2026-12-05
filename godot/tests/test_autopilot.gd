extends SceneTree

const VehicleScene = preload("res://scenes/flight_vehicle.tscn")


func _initialize() -> void:
	call_deferred("_run_tests")


func _run_tests() -> void:
	var packed := VehicleScene
	var vehicle := packed.instantiate() as FlightVehicle
	root.add_child(vehicle)
	await process_frame
	await physics_frame

	vehicle.start_automated_test_flight()
	_expect(vehicle.control_mode == "AUTOPILOT", "Auto test flight should engage autopilot.")
	_expect(vehicle.autopilot_phase == "ASCENT", "Auto test flight should begin in ascent phase.")
	vehicle._update_automated_flight(0.02, 9.81, 6, 2250000.0)
	_expect(vehicle.throttle_command > 0.0, "Ascent autopilot should command engine throttle.")

	vehicle.global_position.y = 205.0
	vehicle.linear_velocity = Vector3.ZERO
	vehicle._update_automated_flight(0.02, 9.81, 6, 2250000.0)
	_expect(vehicle.autopilot_phase == "HOLD", "Autopilot should enter altitude hold at its target altitude.")

	vehicle.autopilot_hold_timer_s = 2.99
	vehicle._update_automated_flight(0.02, 9.81, 6, 2250000.0)
	_expect(vehicle.autopilot_phase == "LANDING", "Autopilot should transition from hold into landing.")

	vehicle.global_position.y = 125.0
	vehicle.linear_velocity = Vector3(0.0, -2.0, 0.0)
	vehicle._update_automated_flight(0.02, 9.81, 6, 2250000.0)
	_expect(vehicle.throttle_command > 0.0, "Landing autopilot should command powered descent control.")

	vehicle.global_position.y = 25.2
	vehicle.linear_velocity = Vector3(0.0, -0.5, 0.0)
	vehicle._update_autopilot_touchdown()
	_expect(vehicle.autopilot_phase == "LANDED", "Autopilot should detect a low-speed touchdown.")
	_expect(vehicle.touchdown_detected, "Touchdown flag should be set after landing.")

	vehicle.set_atmosphere_settings({
		"sea_level_density_kg_m3": 1.5,
		"scale_height_m": 9000.0,
		"gravity_m_s2": 8.5,
		"wind_speed_m_s": 12.0,
		"wind_direction_degrees": 180.0
	})
	_expect(is_equal_approx(float(vehicle.atmosphere_settings["sea_level_density_kg_m3"]), 1.5), "Atmosphere density setting should apply.")
	_expect(is_equal_approx(float(vehicle.atmosphere_settings["gravity_m_s2"]), 8.5), "Gravity setting should apply.")
	_expect(is_equal_approx(float(vehicle.atmosphere_settings["wind_speed_m_s"]), 12.0), "Wind setting should apply.")

	vehicle.reset_flight_test()
	_expect(vehicle.autopilot_phase == "IDLE", "Reset should clear autopilot phase.")
	_expect(vehicle.get_running_engine_count() == 6, "Reset should restore the six test engines.")
	_expect(is_equal_approx(vehicle.propellant_remaining_kg, 500000.0), "Reset should restore the test propellant load.")

	if failures.is_empty():
		print("PASS: automated ascent, altitude hold, landing, atmosphere controls and reset.")
		quit(0)
	else:
		for failure in failures:
			push_error(failure)
		quit(1)


var failures: Array[String] = []


func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
