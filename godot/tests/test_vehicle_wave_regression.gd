extends SceneTree

const VehicleScene = preload("res://scenes/flight_vehicle.tscn")

var failures: Array[String] = []


func _initialize() -> void:
	call_deferred("_run_tests")


func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)


func _run_tests() -> void:
	await _test_saturn_v_three_stage_profile()
	await _test_starship_v3_flight_profile()

	if failures.is_empty():
		print("PASS: paired Saturn V / Starship vehicle-wave regression tests.")
		quit(0)
	else:
		for failure in failures:
			push_error(failure)
		quit(1)


func _test_saturn_v_three_stage_profile() -> void:
	var vehicle := VehicleScene.instantiate() as FlightVehicle
	root.add_child(vehicle)
	await process_frame

	vehicle.start_planned_flight({
		"vehicle_variant_id": "saturn_v_apollo",
		"flight_type": "ORBITAL_INSERTION",
		"target_altitude_m": 191000.0
	})

	_expect(vehicle.selected_variant_id == "saturn_v_apollo", "Saturn V Apollo must be selected as the historical test vehicle.")
	_expect(vehicle.selected_flight_type == "ORBITAL_INSERTION", "Saturn V test must use its Apollo orbital-insertion profile.")
	_expect(vehicle.active_flight_sequence_profile.get("sequence_template_id", "") == "SATURN_V_APOLLO11", "Saturn V must load the Apollo 11 / AS-506 sequence template.")
	_expect(vehicle.active_flight_sequence_template.get("stage_transitions", []).size() == 2, "Apollo 11 profile must define both powered stage transitions.")
	_expect(vehicle.active_flight_sequence_template.get("events", []).size() >= 30, "Apollo 11 profile must retain the detailed source-backed ascent and restart event sequence.")
	var first_transition: Dictionary = vehicle.active_flight_sequence_template.get("stage_transitions", [])[0]
	_expect(float(first_transition.get("t_plus_s", 0.0)) < float(first_transition.get("ignition_t_plus_s", 0.0)), "S-II ignition must follow S-IC separation in the Apollo 11 sequence.")
	_expect(vehicle._variant_stage_orders().size() == 3, "Saturn V must expose exactly three powered stages.")
	_expect(vehicle._variant_stage_orders()[0] == 0 and vehicle._variant_stage_orders()[1] == 1 and vehicle._variant_stage_orders()[2] == 2, "Saturn V stages must remain in S-IC, S-II, S-IVB order.")
	_expect(vehicle.active_stage_id == "S-IC", "Saturn V must begin on S-IC.")
	_expect(vehicle.engine_running.size() == 5, "S-IC must configure five F-1 engines.")
	_expect(vehicle.active_stage_mass_accounting, "S-IC must use its sourced dry-mass and propellant accounting.")
	_expect(vehicle.get_running_engine_count() == 5, "All five S-IC engines should be available at launch.")

	var initial_mass := vehicle.mass
	vehicle._begin_variant_stage_separation(1, "ASCENT")
	_expect(vehicle.autopilot_phase == "STAGE_SEPARATION", "S-IC cutoff must enter the stage-separation state.")
	_expect(vehicle.mass < initial_mass, "S-IC separation must jettison its configured dry mass and residual propellant.")

	vehicle.mission_elapsed_s = vehicle.pending_stage_ignition_t_plus_s + 0.1
	vehicle._update_variant_flight(1.1, 9.81, 0.0)
	_expect(vehicle.active_stage_order == 1 and vehicle.active_stage_id == "S-II", "The first transition must activate S-II.")
	_expect(vehicle.engine_running.size() == 5 and vehicle.get_running_engine_count() == 5, "S-II must configure and ignite five J-2 engines.")
	_expect(vehicle.active_stage_mass_accounting, "S-II must use its own sourced stage mass and propellant accounting.")

	vehicle._begin_variant_stage_separation(2, "ASCENT")
	vehicle.mission_elapsed_s = vehicle.pending_stage_ignition_t_plus_s + 0.1
	vehicle._update_variant_flight(1.1, 9.81, 0.0)
	_expect(vehicle.active_stage_order == 2 and vehicle.active_stage_id == "S-IVB", "The second transition must activate S-IVB.")
	_expect(vehicle.engine_running.size() == 1, "S-IVB must configure its single J-2 engine.")
	_expect(bool(vehicle.variant_config.get("stages", [])[2].get("restartable", false)), "S-IVB must retain its restart capability.")
	_expect(vehicle.active_stage_mass_accounting, "S-IVB must use its own sourced stage mass and propellant accounting.")

	vehicle.engine_running[0] = false
	vehicle._execute_profile_event({"event": "S_IVB_SECOND_IGNITION", "action": "UPPER_STAGE_RESTART", "stage_order": 2})
	_expect(vehicle.engine_running[0], "The Apollo mission profile must be able to restart the S-IVB J-2.")
	vehicle.queue_free()


func _test_starship_v3_flight_profile() -> void:
	var vehicle := VehicleScene.instantiate() as FlightVehicle
	root.add_child(vehicle)
	await process_frame

	vehicle.start_planned_flight({
		"vehicle_variant_id": "starship_v3_solo_bellyflop_test",
		"type": "SUBORBITAL",
		"target_altitude_m": 6000.0
	})

	_expect(vehicle.selected_variant_id == "starship_v3_solo_bellyflop_test", "Starship V3 must remain in the paired development and QA campaign.")
	_expect(vehicle.config.get("dimensions_m", {}).get("height", 0.0) == 52.1, "Starship test configuration must retain the 52.1 m reference height.")
	_expect(vehicle.config.get("dimensions_m", {}).get("diameter", 0.0) == 9.0, "Starship test configuration must retain the 9 m reference diameter.")
	_expect(vehicle.engine_running.size() == 6 and vehicle.engine_is_vacuum.size() == 6, "Starship V3 test must retain its six-engine roster.")
	_expect(vehicle.get_running_engine_count() == 3, "The 6 km Starship test profile must initially use the three sea-level engines.")
	_expect(vehicle.flap_pivots.size() == 4, "Starship V3 must retain all four independently actuated flap assemblies.")
	_expect(vehicle.autopilot_phase == "ASCENT" and vehicle.control_mode == "AUTOPILOT", "Starship's optional autopilot must be able to start its own ascent profile.")
	_expect(vehicle.active_flight_sequence_profile.get("sequence_template_id", "") != "", "Starship must load its own flight-sequence profile, independently of Saturn V.")
	vehicle.queue_free()
