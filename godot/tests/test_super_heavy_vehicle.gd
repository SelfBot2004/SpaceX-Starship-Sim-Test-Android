extends SceneTree

const BoosterScript = preload("res://scripts/super_heavy_vehicle.gd")
var failures: Array[String] = []


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var booster = BoosterScript.new()
	root.add_child(booster)
	booster.set_physics_process(false)
	await process_frame
	var config := {
		"id": "qa_booster_config",
		"vehicle_id": "booster_qa_01",
		"dry_mass_kg": 100000.0,
		"propellant_capacity_kg": 10000.0,
		"engines": [
			{"id":"engine_a","max_thrust_n":100000.0,"specific_impulse_s":300.0,"position_m":Vector3(-1.0,0.0,0.0)},
			{"id":"engine_b","max_thrust_n":100000.0,"specific_impulse_s":300.0,"position_m":Vector3(1.0,0.0,0.0)}
		],
		"aerodynamic_surfaces": [
			{"id":"grid_fin_a","area_m2":2.0,"drag_coefficient":0.8,"lift_coefficient_per_rad":1.5,"control_limit_rad":0.25,"actuator_rate_rad_s":0.5,"position_m":Vector3(4.0,30.0,0.0),"normal_local":Vector3.RIGHT},
			{"id":"grid_fin_b","area_m2":2.0,"drag_coefficient":0.8,"lift_coefficient_per_rad":1.5,"control_limit_rad":0.25,"position_m":Vector3(-4.0,30.0,0.0),"normal_local":Vector3.LEFT}
		]
	}
	_expect(booster.configure(config), "A valid independent booster configuration should load.")
	_expect(not booster.configure({"id":"bad","dry_mass_kg":-1.0,"propellant_capacity_kg":1.0,"engines":[]}), "Invalid booster configuration must be rejected.")
	_expect(booster.set_engine_running("engine_a", true), "Known engine should start.")
	_expect(booster.set_engine_running("missing_engine", true) == false, "Unknown engine ID must be rejected.")
	booster.set_throttle(0.5)
	var first: Dictionary = booster.simulate_propulsion_step(2.0, false)
	var expected_thrust := 50000.0
	var expected_flow := expected_thrust / (300.0 * BoosterScript.STANDARD_GRAVITY_M_S2)
	_expect(bool(first.get("valid", false)), "Propulsion step should return a valid result.")
	_expect(is_equal_approx(float(first.get("thrust_n", 0.0)), expected_thrust), "One active engine at half throttle should produce half configured thrust.")
	_expect(is_equal_approx(float(first.get("propellant_consumed_kg", 0.0)), expected_flow * 2.0), "Propellant consumption must follow thrust / (Isp * g0).")
	_expect(is_equal_approx(float(first.get("mass_kg", 0.0)), 110000.0 - expected_flow * 2.0), "Vehicle mass must decrease with consumed propellant.")


	_expect(booster.set_aerodynamic_surface_command("grid_fin_a", 0.5), "Known grid fin command should be accepted and bounded.")
	_expect(is_equal_approx(float(booster.aerodynamic_surfaces[0]["target_command_rad"]), 0.25), "Grid fin target deflection must clamp to its configured limit.")
	_expect(booster.set_aerodynamic_surface_command("missing_fin", 0.1) == false, "Unknown grid fin IDs must be rejected.")
	var aero: Dictionary = booster.simulate_aerodynamic_step(Vector3(0.0,0.0,100.0), 1.2, false, 0.2)
	_expect(bool(aero.get("valid", false)), "Valid airflow should produce an aerodynamic result.")
	_expect(is_equal_approx(float(aero.get("dynamic_pressure_pa", 0.0)), 6000.0), "Dynamic pressure must use one half rho V squared.")
	_expect(is_equal_approx(float(booster.aerodynamic_surfaces[0]["command_rad"]), 0.1), "Grid-fin actual deflection must slew at the configured actuator rate.")
	var aero_force: Vector3 = aero.get("total_force_n", Vector3.ZERO)
	_expect(aero_force.z < 0.0, "Grid-fin drag must oppose relative airflow.")
	_expect(aero_force.x > 0.0, "Positive fin deflection must generate force along the configured lift direction.")
	_expect(is_equal_approx(aero_force.x,900.0,0.02), "Grid-fin lift must use average actuator deflection over the simulation step.")
	_expect(not booster.simulate_aerodynamic_step(Vector3.ZERO, -1.0, false).get("valid", true), "Negative atmospheric density must be rejected.")

	var saved: Dictionary = booster.get_persistent_state()
	var restored = BoosterScript.new()
	root.add_child(restored)
	restored.set_physics_process(false)
	await process_frame
	_expect(restored.configure(config), "A second booster instance should accept the same configuration.")
	_expect(restored.apply_persistent_state(saved), "Booster state should restore against the matching configuration.")
	_expect(is_equal_approx(restored.propellant_remaining_kg, booster.propellant_remaining_kg), "Restored booster must retain remaining propellant.")
	_expect(restored.engine_states[0]["running"], "Restored booster must retain individual engine states.")
	_expect(not restored.engine_states[1]["running"], "Restored booster must not start an engine that was shut down.")
	_expect(is_equal_approx(float(restored.aerodynamic_surfaces[0]["command_rad"]), 0.1) and is_equal_approx(float(restored.aerodynamic_surfaces[0]["target_command_rad"]),0.25), "Grid-fin actual and target commands should survive persistent-state restoration.")

	_expect(booster.set_flight_phase("ASCENT"), "Booster should transition from pad to ascent.")
	_expect(booster.set_flight_phase("LANDING") == false, "Booster must reject impossible phase skips.")
	_expect(booster.set_flight_phase("STAGING"), "Booster should transition to staging.")
	_expect(booster.set_flight_phase("BOOSTBACK"), "Booster should transition to boostback.")
	_expect(booster.set_flight_phase("ENTRY"), "Booster should transition to entry.")
	_expect(booster.set_flight_phase("LANDING"), "Booster should transition to landing.")
	_expect(booster.set_flight_phase("SECURED"), "Booster should transition to secured.")
	_expect(booster.set_engine_running("engine_a", true) == false, "Secured booster must reject engine starts.")
	_expect(not booster.apply_persistent_state({"configuration_id":"qa_booster_config","propellant_remaining_kg":20000.0,"engine_states":[]}), "Invalid restored propellant or engine roster must be rejected.")

	booster.free()
	restored.free()

	var transient_booster = BoosterScript.new()
	root.add_child(transient_booster)
	transient_booster.set_physics_process(false)
	var transient_config := {
		"id": "engine_transient_qa",
		"vehicle_id": "booster_transient_qa",
		"dry_mass_kg": 100000.0,
		"propellant_capacity_kg": 10000.0,
		"engines": [{
			"id":"transient_engine",
			"max_thrust_n":100000.0,
			"specific_impulse_s":300.0,
			"position_m":Vector3.ZERO,
			"start_spool_rate_per_s":0.5,
			"shutdown_spool_rate_per_s":1.0
		}]
	}
	_expect(transient_booster.configure(transient_config), "Transient engine configuration should load.")
	_expect(transient_booster.set_engine_running("transient_engine", true), "Engine start should request spool-up.")
	transient_booster.set_throttle(1.0)
	var spool_step_one: Dictionary = transient_booster.simulate_propulsion_step(1.0, false)
	_expect(is_equal_approx(float(spool_step_one.get("thrust_n",0.0)),25000.0), "First second of a 0.5 per-second spool ramp should use average 0.25 spool.")
	_expect(is_equal_approx(float(transient_booster.engine_states[0]["spool_fraction"]),0.5), "Engine should reach half spool after one second.")
	var transient_saved: Dictionary = transient_booster.get_persistent_state()
	var transient_restored = BoosterScript.new()
	root.add_child(transient_restored)
	transient_restored.set_physics_process(false)
	_expect(transient_restored.configure(transient_config), "Restored transient engine should accept its matching configuration.")
	_expect(transient_restored.apply_persistent_state(transient_saved), "Mid-spool engine state should restore.")
	_expect(is_equal_approx(float(transient_restored.engine_states[0]["spool_fraction"]),0.5), "Saved engine spool fraction should survive restore.")
	var spool_step_two: Dictionary = transient_restored.simulate_propulsion_step(1.0, false)
	_expect(is_equal_approx(float(spool_step_two.get("thrust_n",0.0)),75000.0), "Second second should average 0.75 spool while reaching full thrust.")
	var spool_step_three: Dictionary = transient_restored.simulate_propulsion_step(1.0, false)
	_expect(is_equal_approx(float(spool_step_three.get("thrust_n",0.0)),100000.0), "Fully spooled engine should reach configured maximum thrust.")
	_expect(transient_restored.set_engine_running("transient_engine",false), "Shutdown should command spool-down.")
	var shutdown_step: Dictionary = transient_restored.simulate_propulsion_step(0.5,false)
	_expect(is_equal_approx(float(shutdown_step.get("thrust_n",0.0)),75000.0), "Shutdown thrust should decay through the configured spool-down ramp.")
	_expect(transient_restored.set_engine_failed("transient_engine","QA fuel-feed fault"), "Engine failure should latch by stable engine ID.")
	_expect(not transient_restored.set_engine_running("transient_engine",true), "A failed engine must reject a restart command.")
	transient_restored.simulate_propulsion_step(1.0,false)
	_expect(is_equal_approx(float(transient_restored.engine_states[0]["spool_fraction"]),0.0), "Failed engine should finish its shutdown transient.")
	_expect(bool(transient_restored.engine_states[0]["failed"]), "Failure state should remain latched after shutdown.")
	transient_booster.free()
	transient_restored.free()

	if failures.is_empty():
		print("PASS: Super Heavy independent propulsion, mass-flow, engine state, phase gates and persistence contracts.")
		quit(0)
	else:
		for failure in failures:
			push_error(failure)
		quit(1)


func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
