extends SceneTree

const Simulator = preload("res://simulation/flight_simulator.gd")

var failures: Array[String] = []

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var simulator = Simulator.new()
	_check(simulator.start_plan(), "Default full-mission flight plan starts")
	var landed := false
	var last_phase := ""
	var phase_changes: Array[String] = []
	var orbital_guidance_seen := false
	var entry_guidance_seen := false
	var booster_recovery_seen := false
	var booster_catch_seen := false
	var maximum_altitude_m := 0.0
	for tick in range(90000):
		var sample: Dictionary = simulator.step(0.1)
		var phase := str(sample.get("phase", "UNKNOWN"))
		orbital_guidance_seen = orbital_guidance_seen or bool(sample.get("orbital_guidance_active", false))
		entry_guidance_seen = entry_guidance_seen or bool(sample.get("entry_guidance_active", false))
		booster_recovery_seen = booster_recovery_seen or bool(sample.get("booster_recovery_active", false))
		booster_catch_seen = booster_catch_seen or bool(sample.get("booster_catch_ready", false))
		maximum_altitude_m = maxf(maximum_altitude_m, float(sample.get("altitude_m", 0.0)))
		if phase != last_phase:
			phase_changes.append(phase)
			last_phase = phase
		if not simulator.plan_running and simulator.vehicle.position_m.y <= 0.5 and simulator.vehicle.velocity_m_s.length() <= 2.0:
			landed = true
			break
		if simulator.vehicle.propellant_kg <= 0.0 and simulator.vehicle.position_m.y > 0.5:
			break
	_check(phase_changes.has("ASCENT"), "Mission enters powered ascent")
	_check(simulator.booster_separated, "Mission performs stage separation")
	_check(orbital_guidance_seen, "Mission engages orbital insertion guidance")
	_check(maximum_altitude_m >= 100000.0, "Mission reaches entry-interface altitude")
	_check(entry_guidance_seen, "Mission executes deorbit and atmospheric entry guidance")
	_check(booster_recovery_seen, "Mission starts autonomous booster return guidance")
	_check(landed, "Default mission completes ship return and safe touchdown")
	print("END_TO_END_MISSION_REPORT=" + JSON.stringify({
		"landed": landed,
		"simulation_time_s": simulator.vehicle.simulation_time_s,
		"altitude_m": simulator.vehicle.position_m.y,
		"speed_m_s": simulator.vehicle.velocity_m_s.length(),
		"active_stage": simulator.stack.active_stage().stage_id if simulator.stack.active_stage() != null else "NONE",
		"booster_separated": simulator.booster_separated,
		"orbital_guidance_seen": orbital_guidance_seen,
		"entry_guidance_seen": entry_guidance_seen,
		"booster_recovery_seen": booster_recovery_seen,
		"booster_catch_seen": booster_catch_seen,
		"maximum_altitude_m": maximum_altitude_m,
		"plan_running": simulator.plan_running,
		"phase_changes": phase_changes,
		"failures": failures
	}))
	if failures.is_empty():
		print("END_TO_END_MISSION_PASS")
		quit(0)
	else:
		for failure in failures:
			push_error(failure)
		print("END_TO_END_MISSION_FAIL count=%d" % failures.size())
		quit(1)

func _check(condition: bool, description: String) -> void:
	if condition:
		print("PASS: " + description)
	else:
		failures.append(description)
