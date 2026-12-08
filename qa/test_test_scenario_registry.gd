extends SceneTree

const Registry = preload("res://simulation/test_scenario_registry.gd")
const Simulator = preload("res://simulation/flight_simulator.gd")

var failures: Array[String] = []

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var registry = Registry.new()
	var ids: Array[String] = registry.scenario_ids()
	_check(ids.size() == 8, "Eight deterministic QA scenarios are registered")
	for scenario_id in ids:
		var snapshot: Dictionary = registry.build_snapshot(scenario_id)
		_check(registry.validate_snapshot(snapshot), "%s snapshot validates" % scenario_id)
		var restored = Simulator.new()
		_check(restored.from_dict(snapshot.get("state", {})), "%s restores into a fresh simulator" % scenario_id)
	_check(not registry.validate_snapshot({}), "Empty scenario snapshot is rejected")
	_check(registry.build_snapshot("not_a_scenario").is_empty(), "Unknown scenario ID is rejected")

	var booster_return: Dictionary = registry.build_snapshot("booster_boostback")
	var booster_sim = Simulator.new()
	_check(booster_sim.from_dict(booster_return.state), "Booster return scenario restores")
	_check(booster_sim.booster_body != null, "Booster return scenario contains an independent booster body")
	_check(booster_sim.booster_separated, "Booster return scenario has a separated stack")
	_check(booster_sim.booster_recovery_active, "Booster return guidance is active")
	_check(booster_sim.stack.active_stage().stage_id == "starship", "Ship remains the active upper stage")

	var booster_catch: Dictionary = registry.build_snapshot("booster_terminal_catch")
	var booster_catch_sim = Simulator.new()
	_check(booster_catch_sim.from_dict(booster_catch.state), "Booster catch scenario restores")
	var booster_result: Dictionary = booster_catch_sim.attempt_booster_tower_catch()
	_check(bool(booster_result.get("accepted", false)), "Booster catch scenario starts inside the tower catch envelope")
	_check(booster_catch_sim.booster_caught, "Accepted booster catch updates simulation state")

	var ship_entry: Dictionary = registry.build_snapshot("ship_bellyflop")
	var ship_entry_sim = Simulator.new()
	_check(ship_entry_sim.from_dict(ship_entry.state), "Ship belly-flop scenario restores")
	_check(ship_entry_sim.entry_guidance_active, "Ship entry guidance is active")
	_check(ship_entry_sim.booster_caught, "Ship recovery scenario isolates the ship by parking the booster in a caught state")

	var ship_landing: Dictionary = registry.build_snapshot("ship_landing_burn")
	var ship_landing_sim = Simulator.new()
	_check(ship_landing_sim.from_dict(ship_landing.state), "Ship landing-burn scenario restores")
	_check(is_equal_approx(ship_landing_sim.vehicle.position_m.y, 1200.0), "Ship landing-burn scenario starts at its declared altitude")
	_check(ship_landing_sim.entry_guidance_active, "Ship landing-burn scenario has entry sequencer enabled")

	var ship_catch: Dictionary = registry.build_snapshot("ship_terminal_catch")
	var ship_catch_sim = Simulator.new()
	_check(ship_catch_sim.from_dict(ship_catch.state), "Ship tower-catch scenario restores")
	var ship_result: Dictionary = ship_catch_sim.attempt_ship_tower_catch()
	_check(bool(ship_result.get("accepted", false)), "Ship catch scenario starts inside the tower catch envelope")
	_check(ship_catch_sim.ship_caught, "Accepted ship catch updates simulation state")

	var first_reset: Dictionary = registry.build_snapshot("booster_boostback")
	var second_reset: Dictionary = registry.build_snapshot("booster_boostback")
	_check(JSON.stringify(first_reset.state) == JSON.stringify(second_reset.state), "Reloading a scenario produces a deterministic baseline")

	if failures.is_empty():
		print("TEST_SCENARIO_REGISTRY_TESTS_PASS")
		quit(0)
	else:
		for failure in failures:
			push_error(failure)
		print("TEST_SCENARIO_REGISTRY_TESTS_FAIL count=%d" % failures.size())
		quit(1)

func _check(condition: bool, description: String) -> void:
	if condition:
		print("PASS: " + description)
	else:
		failures.append(description)
