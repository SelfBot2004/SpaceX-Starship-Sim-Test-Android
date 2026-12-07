extends SceneTree

const BoosterScript = preload("res://scripts/super_heavy_vehicle.gd")
var failures: Array[String] = []


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var booster = BoosterScript.new()
	root.add_child(booster)
	await process_frame
	var config := {
		"id": "qa_booster_config",
		"vehicle_id": "booster_qa_01",
		"dry_mass_kg": 100000.0,
		"propellant_capacity_kg": 10000.0,
		"engines": [
			{"id":"engine_a","max_thrust_n":100000.0,"specific_impulse_s":300.0,"position_m":Vector3(-1.0,0.0,0.0)},
			{"id":"engine_b","max_thrust_n":100000.0,"specific_impulse_s":300.0,"position_m":Vector3(1.0,0.0,0.0)}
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

	var saved: Dictionary = booster.get_persistent_state()
	var restored = BoosterScript.new()
	root.add_child(restored)
	await process_frame
	_expect(restored.configure(config), "A second booster instance should accept the same configuration.")
	_expect(restored.apply_persistent_state(saved), "Booster state should restore against the matching configuration.")
	_expect(is_equal_approx(restored.propellant_remaining_kg, booster.propellant_remaining_kg), "Restored booster must retain remaining propellant.")
	_expect(restored.engine_states[0]["running"], "Restored booster must retain individual engine states.")
	_expect(not restored.engine_states[1]["running"], "Restored booster must not start an engine that was shut down.")

	_expect(booster.set_flight_phase("ASCENT"), "Booster should transition from pad to ascent.")
	_expect(booster.set_flight_phase("LANDING") == false, "Booster must reject impossible phase skips.")
	_expect(booster.set_flight_phase("STAGING"), "Booster should transition to staging.")
	_expect(booster.set_flight_phase("BOOSTBACK"), "Booster should transition to boostback.")
	_expect(booster.set_flight_phase("ENTRY"), "Booster should transition to entry.")
	_expect(booster.set_flight_phase("LANDING"), "Booster should transition to landing.")
	_expect(booster.set_flight_phase("SECURED"), "Booster should transition to secured.")
	_expect(booster.set_engine_running("engine_a", true) == false, "Secured booster must reject engine starts.")
	_expect(not booster.apply_persistent_state({"configuration_id":"qa_booster_config","propellant_remaining_kg":20000.0,"engine_states":[]}), "Invalid restored propellant or engine roster must be rejected.")

	booster.queue_free()
	restored.queue_free()
	await process_frame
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
