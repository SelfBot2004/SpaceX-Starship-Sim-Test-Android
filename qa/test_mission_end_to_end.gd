extends SceneTree

const Simulator = preload("res://simulation/flight_simulator.gd")

var failures: Array[String] = []

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var simulator = Simulator.new()
	_check(simulator.start_plan(), "Default full-mission flight plan starts")
	var landed := false
	var mission_complete := false
	var last_phase := ""
	var phase_changes: Array[String] = []
	var orbital_guidance_seen := false
	var entry_guidance_seen := false
	var booster_recovery_seen := false
	var booster_catch_seen := false
	var booster_boostback_engine_count_seen := false
	var booster_generic_lift_disabled := false
	var booster_drag_proxy_active := false
	var booster_propellant_at_separation_kg := -1.0
	var booster_separation_altitude_m := -1.0
	var booster_separation_speed_m_s := -1.0
	var maximum_altitude_m := 0.0
	var last_sample: Dictionary = {}
	var step_transition_log: Array[Dictionary] = []
	var last_plan_step := -1
	var guidance_trace: Array[Dictionary] = []
	var booster_separation_time_s := -1.0
	var last_booster_phase := ""
	var last_booster_altitude_m := -1.0
	for tick in range(90000):
		var sample: Dictionary = simulator.step(0.1)
		last_sample = sample
		if simulator.booster_separated and booster_separation_time_s < 0.0:
			booster_separation_time_s = simulator.vehicle.simulation_time_s
		var booster_altitude_for_trace: float = simulator.booster_body.position_m.y if simulator.booster_body != null else -1.0
		var booster_phase_for_trace := str(sample.get("booster_recovery_phase", ""))
		var crossed_recovery_altitude := false
		for threshold_m in [50000.0, 25000.0, 15000.0, 10000.0, 5000.0, 1000.0, 50.0]:
			if last_booster_altitude_m > threshold_m and booster_altitude_for_trace <= threshold_m:
				crossed_recovery_altitude = true
		var early_recovery_sample: bool = simulator.booster_recovery_active and booster_separation_time_s >= 0.0 and simulator.vehicle.simulation_time_s - booster_separation_time_s <= 600.0 and tick % 100 == 0
		if early_recovery_sample or (not booster_phase_for_trace.is_empty() and booster_phase_for_trace != last_booster_phase) or crossed_recovery_altitude:
			guidance_trace.append({"time_s": simulator.vehicle.simulation_time_s, "plan_step": simulator.current_step_index, "entry_phase": EntryGuidancePhaseName(simulator.entry_guidance.phase), "ship_altitude_m": simulator.vehicle.position_m.y, "ship_velocity_m_s": [simulator.vehicle.velocity_m_s.x, simulator.vehicle.velocity_m_s.y], "ship_attitude_rad": simulator.vehicle.attitude_rad, "ship_angular_velocity_rad_s": simulator.vehicle.angular_velocity_rad_s, "ship_propellant_kg": simulator.vehicle.propellant_kg, "ship_throttle": float(sample.get("control_commands", {}).get("throttle", -1.0)), "ship_pitch_command_rad": float(sample.get("control_commands", {}).get("pitch_rad", 0.0)), "booster_position_m": [simulator.booster_body.position_m.x, simulator.booster_body.position_m.y] if simulator.booster_body != null else [], "booster_velocity_m_s": [simulator.booster_body.velocity_m_s.x, simulator.booster_body.velocity_m_s.y] if simulator.booster_body != null else [], "booster_attitude_rad": simulator.booster_body.attitude_rad if simulator.booster_body != null else 0.0, "booster_angular_velocity_rad_s": simulator.booster_body.angular_velocity_rad_s if simulator.booster_body != null else 0.0, "booster_propellant_kg": simulator.booster_body.propellant_kg if simulator.booster_body != null else -1.0, "booster_recovery_phase": booster_phase_for_trace, "booster_active_engine_count": int(sample.get("booster_active_engine_count", 0)), "booster_throttle_command": float(sample.get("booster_throttle_command", 0.0)), "booster_landing_start_altitude_m": float(sample.get("booster_landing_start_altitude_m", 0.0)), "booster_vertical_braking_distance_m": float(sample.get("booster_vertical_braking_distance_m", 0.0)), "booster_horizontal_braking_distance_m": float(sample.get("booster_horizontal_braking_distance_m", 0.0)), "booster_attitude_alignment_error_rad": float(sample.get("booster_attitude_alignment_error_rad", 0.0)), "booster_effective_thrust_n": simulator.booster_body.last_effective_thrust_n if simulator.booster_body != null else 0.0, "booster_ground_contact": simulator.booster_ground_contact_seen, "booster_impact_velocity_m_s": [simulator.booster_impact_velocity_m_s.x, simulator.booster_impact_velocity_m_s.y], "orbital_apsides": sample.get("orbital_apsides", {}), "entry_guidance_active": simulator.entry_guidance_active})
		if booster_altitude_for_trace >= 0.0:
			last_booster_altitude_m = booster_altitude_for_trace
		last_booster_phase = booster_phase_for_trace
		var phase := str(sample.get("phase", "UNKNOWN"))
		orbital_guidance_seen = orbital_guidance_seen or bool(sample.get("orbital_guidance_active", false))
		entry_guidance_seen = entry_guidance_seen or bool(sample.get("entry_guidance_active", false))
		booster_recovery_seen = booster_recovery_seen or bool(sample.get("booster_recovery_active", false))
		booster_catch_seen = booster_catch_seen or bool(sample.get("booster_catch_ready", false)) or bool(sample.get("booster_caught", false))
		booster_boostback_engine_count_seen = booster_boostback_engine_count_seen or (str(sample.get("booster_recovery_phase", "")) == "BOOSTBACK" and int(sample.get("booster_active_engine_count", 0)) == 13)
		if booster_propellant_at_separation_kg < 0.0 and simulator.booster_separated and simulator.booster_body != null:
			booster_propellant_at_separation_kg = simulator.booster_propellant_at_separation_kg
			booster_generic_lift_disabled = is_equal_approx(simulator.booster_body.lift_slope_per_rad, 0.0) and is_equal_approx(simulator.booster_body.maximum_lift_coefficient, 0.0)
			booster_drag_proxy_active = is_equal_approx(simulator.booster_body.reference_area_m2, 80.0) and is_equal_approx(simulator.booster_body.drag_coefficient, 0.6)
			booster_separation_altitude_m = simulator.booster_body.position_m.y
			booster_separation_speed_m_s = simulator.booster_body.velocity_m_s.length()
		maximum_altitude_m = maxf(maximum_altitude_m, float(sample.get("altitude_m", 0.0)))
		if simulator.current_step_index != last_plan_step:
			var active_step: Dictionary = flight_plan_step(simulator.flight_plan.steps, simulator.current_step_index)
			step_transition_log.append({"time_s": simulator.vehicle.simulation_time_s, "plan_step": simulator.current_step_index, "action": str(active_step.get("action", "COMPLETE")), "altitude_m": simulator.vehicle.position_m.y, "horizontal_speed_m_s": simulator.vehicle.velocity_m_s.x, "vertical_speed_m_s": simulator.vehicle.velocity_m_s.y, "ship_propellant_kg": simulator.vehicle.propellant_kg, "ship_attitude_rad": simulator.vehicle.attitude_rad, "ship_throttle": float(sample.get("control_commands", {}).get("throttle", -1.0)), "booster_position_m": [simulator.booster_body.position_m.x, simulator.booster_body.position_m.y] if simulator.booster_body != null else [], "booster_propellant_kg": simulator.booster_body.propellant_kg if simulator.booster_body != null else -1.0})
			last_plan_step = simulator.current_step_index
		if phase != last_phase:
			phase_changes.append(phase)
			last_phase = phase
			step_transition_log.append({"time_s": simulator.vehicle.simulation_time_s, "phase": phase, "plan_step": simulator.current_step_index, "altitude_m": simulator.vehicle.position_m.y, "horizontal_speed_m_s": simulator.vehicle.velocity_m_s.x, "vertical_speed_m_s": simulator.vehicle.velocity_m_s.y, "propellant_kg": simulator.vehicle.propellant_kg})
		if simulator.vehicle.position_m.y <= 0.5 and simulator.vehicle.velocity_m_s.length() <= 2.0:
			landed = true
		if landed and simulator.booster_caught and not simulator.plan_running:
			mission_complete = true
			break
		if simulator.booster_ground_contact_seen and not simulator.booster_caught:
			break
		if simulator.vehicle.propellant_kg <= 0.0 and simulator.vehicle.position_m.y > 0.5:
			break
	var booster_max_aero_deceleration: float = float(simulator.booster_body.max_aerodynamic_deceleration_m_s2) if simulator.booster_body != null else 0.0
	_check(phase_changes.has("ASCENT"), "Mission enters powered ascent")
	_check(simulator.booster_separated, "Mission performs stage separation")
	_check(orbital_guidance_seen, "Mission engages orbital insertion guidance")
	_check(maximum_altitude_m >= 100000.0, "Mission reaches entry-interface altitude")
	_check(entry_guidance_seen, "Mission executes deorbit and atmospheric entry guidance")
	_check(booster_recovery_seen, "Mission starts autonomous booster return guidance")
	_check(booster_boostback_engine_count_seen, "Super Heavy boostback uses the 13-engine inner cluster")
	_check(booster_generic_lift_disabled, "Super Heavy does not use unmodelled generic lift in place of grid-fin forces")
	_check(booster_drag_proxy_active, "Super Heavy uses the documented drag-only grid-fin entry proxy")
	_check(landed, "Default mission completes ship return and safe touchdown")
	_check(booster_separation_altitude_m >= 65000.0 and booster_separation_altitude_m <= 71000.0, "Super Heavy separates within the researched V1 RTLS altitude envelope")
	_check(booster_separation_speed_m_s >= 1700.0 and booster_separation_speed_m_s <= 1900.0, "Super Heavy separation speed matches the researched V1 RTLS profile")
	_check(booster_propellant_at_separation_kg >= 265000.0, "Super Heavy retains the researched 265 t return-fuel budget at separation")
	_check(booster_max_aero_deceleration >= 50.0, "Super Heavy entry reaches the researched greater-than-50 m/s² aerodynamic deceleration envelope")
	_check(not simulator.booster_ground_contact_seen or simulator.booster_caught, "Super Heavy reaches an accepted tower catch before ground contact")
	_check(booster_catch_seen and simulator.booster_caught, "Default mission completes Super Heavy tower catch")
	_check(mission_complete, "Default mission waits for both Ship touchdown and Super Heavy catch before completion")
	print("END_TO_END_MISSION_REPORT=" + JSON.stringify({
		"landed": landed,
		"mission_complete": mission_complete,
		"simulation_time_s": simulator.vehicle.simulation_time_s,
		"altitude_m": simulator.vehicle.position_m.y,
		"speed_m_s": simulator.vehicle.velocity_m_s.length(),
		"active_stage": simulator.stack.active_stage().stage_id if simulator.stack.active_stage() != null else "NONE",
		"booster_separated": simulator.booster_separated,
		"orbital_guidance_seen": orbital_guidance_seen,
		"entry_guidance_seen": entry_guidance_seen,
		"booster_recovery_seen": booster_recovery_seen,
		"booster_catch_seen": booster_catch_seen,
		"booster_boostback_engine_count_seen": booster_boostback_engine_count_seen,
		"booster_generic_lift_disabled": booster_generic_lift_disabled,
		"booster_drag_proxy_active": booster_drag_proxy_active,
		"booster_max_aerodynamic_deceleration_m_s2": booster_max_aero_deceleration,
		"maximum_altitude_m": maximum_altitude_m,
		"plan_running": simulator.plan_running,
		"plan_step": simulator.current_step_index,
		"plan_error": simulator.plan_error,
		"entry_guidance_active": simulator.entry_guidance_active,
		"entry_guidance_phase": EntryGuidancePhaseName(simulator.entry_guidance.phase),
		"ship_propellant_remaining_kg": simulator.vehicle.propellant_kg,
		"ship_throttle_command": float(last_sample.get("control_commands", {}).get("throttle", -1.0)),
		"ship_attitude_rad": simulator.vehicle.attitude_rad,
		"ship_horizontal_speed_m_s": simulator.vehicle.velocity_m_s.x,
		"ship_vertical_speed_m_s": simulator.vehicle.velocity_m_s.y,
		"booster_position_m": [simulator.booster_body.position_m.x, simulator.booster_body.position_m.y] if simulator.booster_body != null else [],
		"booster_velocity_m_s": [simulator.booster_body.velocity_m_s.x, simulator.booster_body.velocity_m_s.y] if simulator.booster_body != null else [],
		"booster_caught": simulator.booster_caught,
		"booster_ground_contact_seen": simulator.booster_ground_contact_seen,
		"booster_impact_velocity_m_s": [simulator.booster_impact_velocity_m_s.x, simulator.booster_impact_velocity_m_s.y],
		"booster_catch_tower_id": simulator.selected_booster_tower_id,
		"booster_propellant_at_separation_kg": booster_propellant_at_separation_kg,
		"booster_separation_altitude_m": booster_separation_altitude_m,
		"booster_separation_speed_m_s": booster_separation_speed_m_s,
		"booster_catch_ready": simulator.booster_catch_ready,
		"plan_step_transition_log": step_transition_log,
		"guidance_trace": guidance_trace,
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

func flight_plan_step(steps: Array[Dictionary], index: int) -> Dictionary:
	if index < 0 or index >= steps.size():
		return {}
	return steps[index]

func EntryGuidancePhaseName(phase: int) -> String:
	return EntryGuidancePhase.keys()[phase]

const EntryGuidancePhase = preload("res://simulation/entry_guidance.gd").Phase

func _check(condition: bool, description: String) -> void:
	if condition:
		print("PASS: " + description)
	else:
		failures.append(description)
