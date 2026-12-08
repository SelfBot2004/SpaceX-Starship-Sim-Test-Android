extends SceneTree

const Guidance = preload("res://simulation/booster_recovery_guidance.gd")
const Simulator = preload("res://simulation/flight_simulator.gd")
const FlightPlanModel = preload("res://simulation/flight_plan.gd")
var failures: Array[String] = []

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var guidance = Guidance.new()
	guidance.reset(0.0)
	var return_command: Dictionary = guidance.compute(Vector2(20000.0, 60000.0), Vector2(500.0, -100.0), 200000.0, 2000000.0)
	_check(str(return_command.phase) == "BOOSTBACK", "High-altitude booster enters boostback phase")
	_check(float(return_command.pitch_rad) < 0.0, "Booster commands retrograde/downrange correction")
	_check(float(return_command.throttle) >= 0.0 and float(return_command.throttle) <= 1.0, "Booster throttle remains bounded")
	var entry_command: Dictionary = guidance.compute(Vector2(10000.0, 30000.0), Vector2(100.0, -50.0), 150000.0, 1500000.0)
	_check(str(entry_command.phase) == "ENTRY", "Booster transitions to entry phase")
	var landing_command: Dictionary = guidance.compute(Vector2(20.0, 1000.0), Vector2(5.0, -20.0), 120000.0, 1200000.0)
	_check(str(landing_command.phase) == "LANDING", "Booster transitions to landing phase")
	var catch_command: Dictionary = guidance.compute(Vector2(0.0, 50.0), Vector2(0.0, -1.0), 120000.0, 1200000.0)
	_check(str(catch_command.phase) == "TERMINAL", "Booster enters terminal catch phase")
	_check(bool(catch_command.catch_ready), "Catch envelope recognises aligned low-speed booster at tower height")
	var below_tower_command: Dictionary = guidance.compute(Vector2(0.0, 30.0), Vector2(0.0, -1.0), 120000.0, 1200000.0)
	_check(not bool(below_tower_command.catch_ready), "Booster does not claim catch readiness after falling below the tower envelope")
	var caught_simulator = Simulator.new()
	_check(caught_simulator.ignite_active_stage(1.0) and caught_simulator.separate_stage(), "Booster recovery test creates a detached powered booster")
	_check(caught_simulator.engage_booster_recovery(0.0), "Powered detached booster accepts recovery guidance")
	caught_simulator.booster_body.position_m = Vector2(0.0, 50.0)
	caught_simulator.booster_body.velocity_m_s = Vector2.ZERO
	_check(bool(caught_simulator.attempt_booster_tower_catch().get("accepted", false)), "Detached booster accepts a valid tower catch")
	_check(not caught_simulator.engage_booster_recovery(0.0), "A caught booster cannot be sent back into recovery guidance")
	var unpowered_simulator = Simulator.new()
	_check(unpowered_simulator.ignite_active_stage(1.0) and unpowered_simulator.separate_stage(), "Unpowered-booster test creates a detached booster")
	unpowered_simulator.booster_body.propellant_kg = 0.0
	unpowered_simulator.booster_body.powered = false
	_check(not unpowered_simulator.engage_booster_recovery(0.0), "A booster with no propellant cannot engage recovery guidance")
	var thrustless_simulator = Simulator.new()
	_check(thrustless_simulator.ignite_active_stage(1.0) and thrustless_simulator.separate_stage(), "Thrustless-booster test creates a detached booster")
	thrustless_simulator.booster_body.thrust_vacuum_n = 0.0
	_check(not thrustless_simulator.engage_booster_recovery(0.0), "A booster with no available thrust cannot engage recovery guidance")
	var depletion_simulator = Simulator.new()
	_check(depletion_simulator.ignite_active_stage(1.0) and depletion_simulator.separate_stage(), "Propellant-depletion test creates a detached booster")
	depletion_simulator.booster_body.position_m = Vector2(0.0, 10000.0)
	depletion_simulator.booster_body.velocity_m_s = Vector2(0.0, -100.0)
	depletion_simulator.booster_body.propellant_kg = 0.1
	_check(depletion_simulator.engage_booster_recovery(0.0), "Booster with residual propellant starts recovery")
	depletion_simulator.step(0.1)
	depletion_simulator.step(0.1)
	_check(not depletion_simulator.booster_recovery_active, "Booster recovery aborts after propellant depletion")
	var abort_recorded := false
	for event in depletion_simulator.stack.events:
		if str(event.get("event", "")) == "BOOSTER_RECOVERY_ABORTED_NO_THRUST":
			abort_recorded = true
	_check(abort_recorded, "Booster propulsion loss is recorded as a recovery-abort event")
	var blocking_plan_simulator = Simulator.new()
	_check(blocking_plan_simulator.ignite_active_stage(1.0) and blocking_plan_simulator.separate_stage(), "Blocking-plan test creates a detached booster")
	var blocking_plan = FlightPlanModel.new()
	blocking_plan.steps.clear()
	_check(blocking_plan.add_step({"id": "wait_for_booster", "phase": "RECOVERY", "action": "BOOSTER_RECOVERY", "enabled": true}), "Blocking booster-recovery plan step is valid")
	_check(blocking_plan_simulator.start_plan(blocking_plan) and blocking_plan_simulator.plan_running, "Blocking booster-recovery plan starts")
	blocking_plan_simulator.booster_body.position_m = Vector2(0.0, 10000.0)
	blocking_plan_simulator.booster_body.velocity_m_s = Vector2(0.0, -100.0)
	blocking_plan_simulator.booster_body.propellant_kg = 0.1
	blocking_plan_simulator.step(0.1)
	blocking_plan_simulator.step(0.1)
	_check(not blocking_plan_simulator.plan_running, "Blocking flight plan fails cleanly when booster recovery loses propulsion")
	_check(blocking_plan_simulator.plan_error.contains("BOOSTER_RECOVERY_ABORTED_NO_THRUST"), "Blocking plan reports the booster recovery abort reason")
	if failures.is_empty():
		print("BOOSTER_RECOVERY_GUIDANCE_TESTS_PASS")
		quit(0)
	else:
		for failure in failures:
			push_error(failure)
		print("BOOSTER_RECOVERY_GUIDANCE_TESTS_FAIL count=%d" % failures.size())
		quit(1)

func _check(condition: bool, description: String) -> void:
	if condition:
		print("PASS: " + description)
	else:
		failures.append(description)
