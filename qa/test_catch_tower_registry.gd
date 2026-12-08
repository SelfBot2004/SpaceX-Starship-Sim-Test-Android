extends SceneTree

const Registry = preload("res://simulation/catch_tower_registry.gd")
const Simulator = preload("res://simulation/flight_simulator.gd")
const FlightBody = preload("res://simulation/flight_state.gd")

var failures: Array[String] = []

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var registry = Registry.new()
	var ids: Array[String] = registry.tower_ids()
	_check(ids.size() == 2, "Exactly two independent Starbase catch towers are registered")
	for tower_id in ids:
		_check(registry.supports(tower_id, "ship"), "%s supports Starship catch" % tower_id)
		_check(registry.supports(tower_id, "super_heavy"), "%s supports Super Heavy catch" % tower_id)
		var ship_result: Dictionary = registry.evaluate_catch(tower_id, "ship", Vector2(0.0, 50.0), Vector2.ZERO, 0.0)
		var booster_result: Dictionary = registry.evaluate_catch(tower_id, "super_heavy", Vector2(0.0, 50.0), Vector2.ZERO, 0.0)
		_check(bool(ship_result.get("accepted", false)), "%s accepts a valid ship catch envelope" % tower_id)
		_check(bool(booster_result.get("accepted", false)), "%s accepts a valid booster catch envelope" % tower_id)
		var fast_result: Dictionary = registry.evaluate_catch(tower_id, "ship", Vector2(0.0, 50.0), Vector2(0.0, 5.0), 0.0)
		_check(not bool(fast_result.get("accepted", true)), "%s rejects excessive relative speed" % tower_id)
	_check(not registry.supports("unknown_tower", "ship"), "Unknown tower IDs cannot be selected")
	_check(registry.set_available(Registry.TOWER_1, false), "Tower 1 availability can be controlled")
	_check(not registry.supports(Registry.TOWER_1, "ship"), "Unavailable Tower 1 rejects catches")
	var simulator = Simulator.new()
	_check(simulator.set_ship_catch_tower(Registry.TOWER_1), "Ship can target Tower 1")
	simulator.vehicle.position_m = Vector2(0.0, 50.0)
	simulator.vehicle.velocity_m_s = Vector2.ZERO
	simulator.vehicle.attitude_rad = 0.0
	simulator.vehicle.acceleration_m_s2 = Vector2(3.0, 4.0)
	simulator.vehicle.angular_velocity_rad_s = 0.2
	var ship_catch: Dictionary = simulator.attempt_ship_tower_catch()
	_check(bool(ship_catch.get("accepted", false)), "Simulator accepts a valid ship catch at selected tower")
	_check(simulator.ship_caught, "Ship catch outcome is persisted in simulator state")
	_check(not bool(simulator.attempt_ship_tower_catch().get("accepted", true)), "Repeated ship catch attempts are rejected explicitly")
	_check(simulator.vehicle.flight_phase == "CAUGHT", "Captured ship reports an explicit CAUGHT flight phase")
	var captured_ship_position: Vector2 = simulator.vehicle.position_m
	var captured_ship_time: float = simulator.vehicle.simulation_time_s
	simulator.step(1.0 / 60.0)
	_check(simulator.vehicle.position_m.is_equal_approx(captured_ship_position), "Captured ship remains held at the tower")
	_check(simulator.vehicle.simulation_time_s > captured_ship_time, "Mission clock continues while the ship is held at the tower")
	_check(not simulator.vehicle.powered, "Captured ship remains safed after capture")
	_check(not simulator.stack.active_stage().engines_ignited, "Ship engine ignition is safed after tower capture")
	_check(simulator.vehicle.acceleration_m_s2 == Vector2.ZERO and is_zero_approx(simulator.vehicle.angular_velocity_rad_s), "Captured ship telemetry is frozen with zero acceleration and angular rate")
	var dual_catch_simulator = Simulator.new()
	_check(dual_catch_simulator.ignite_active_stage(1.0), "Dual-catch mission ignites its booster")
	_check(dual_catch_simulator.separate_stage(), "Dual-catch mission creates a real detached booster body")
	_check(dual_catch_simulator.engage_booster_recovery(0.0), "Booster recovery runs independently while the ship continues")
	_check(dual_catch_simulator.start_plan() and dual_catch_simulator.plan_running, "Ship flight plan can run alongside independent booster recovery")
	_check(dual_catch_simulator.set_ship_catch_tower(Registry.TOWER_1), "Ship can target Tower 1")
	dual_catch_simulator.vehicle.position_m = Vector2(0.0, 50.0)
	dual_catch_simulator.vehicle.velocity_m_s = Vector2.ZERO
	dual_catch_simulator.vehicle.attitude_rad = 0.0
	dual_catch_simulator.vehicle.acceleration_m_s2 = Vector2(2.0, 1.0)
	var dual_ship_catch: Dictionary = dual_catch_simulator.attempt_ship_tower_catch()
	_check(bool(dual_ship_catch.get("accepted", false)), "Dual-catch mission accepts a valid ship catch")
	_check(not dual_catch_simulator.entry_guidance_active and not dual_catch_simulator.plan_running, "Ship catch ends ship guidance and the flight plan")
	_check(dual_catch_simulator.booster_recovery_active, "Ship catch does not stop independent booster recovery")
	dual_catch_simulator.booster_body.position_m = Vector2(0.0, 50.0)
	dual_catch_simulator.booster_body.velocity_m_s = Vector2.ZERO
	dual_catch_simulator.booster_body.attitude_rad = 0.0
	dual_catch_simulator.booster_body.acceleration_m_s2 = Vector2(2.0, 1.0)
	dual_catch_simulator.booster_body.angular_velocity_rad_s = 0.3
	dual_catch_simulator.booster_body.last_throttle_command = 0.7
	_check(dual_catch_simulator.set_booster_catch_tower(Registry.TOWER_2), "Booster can target Tower 2")
	var booster_catch: Dictionary = dual_catch_simulator.attempt_booster_tower_catch()
	_check(bool(booster_catch.get("accepted", false)), "Simulator accepts a valid booster catch at selected tower")
	_check(dual_catch_simulator.booster_caught, "Booster catch outcome is persisted in simulator state")
	_check(not bool(dual_catch_simulator.attempt_booster_tower_catch().get("accepted", true)), "Repeated booster catch attempts are rejected explicitly")
	_check(dual_catch_simulator.booster_body.flight_phase == "CAUGHT", "Captured booster reports an explicit CAUGHT flight phase")
	_check(is_equal_approx(dual_catch_simulator.booster_body.last_throttle_command, 0.0), "Booster catch clears achieved-throttle telemetry")
	_check(dual_catch_simulator.booster_body.acceleration_m_s2 == Vector2.ZERO and is_zero_approx(dual_catch_simulator.booster_body.angular_velocity_rad_s), "Captured booster telemetry is frozen with zero acceleration and angular rate")
	var restored = Simulator.new()
	_check(restored.from_dict(dual_catch_simulator.to_dict()), "Dual tower and catch state survives flight snapshot round-trip")
	_check(restored.ship_caught and restored.booster_caught, "Both caught stages remain recorded after restore")
	_check(restored.selected_ship_tower_id == Registry.TOWER_1, "Ship tower selection survives restore")
	_check(restored.selected_booster_tower_id == Registry.TOWER_2, "Booster tower selection survives restore")
	if failures.is_empty():
		print("DUAL CATCH TOWER TESTS PASSED")
		quit(0)
		return
	for failure in failures:
		push_error(failure)
	quit(1)

func _check(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
