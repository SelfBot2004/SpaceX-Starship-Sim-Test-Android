extends SceneTree

const FlightModel = preload("res://simulation/flight_model.gd")
const Simulator = preload("res://simulation/flight_simulator.gd")
const FlightPlanModel = preload("res://simulation/flight_plan.gd")
const Autopilot = preload("res://simulation/autopilot.gd")
const StackModel = preload("res://simulation/vehicle_stack.gd")
const StageModel = preload("res://simulation/vehicle_stage.gd")
const FlightBodyModel = preload("res://simulation/flight_state.gd")
const OrbitModel = preload("res://simulation/orbit_model.gd")
const FlightRecorderModel = preload("res://simulation/flight_data_recorder.gd")

var failures: Array[String] = []

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	_check(FlightModel.atmospheric_density_kg_m3(0.0) > 1.2, "Sea-level atmosphere density")
	_check(FlightModel.atmospheric_density_kg_m3(100000.0) == 0.0, "Atmosphere cutoff")
	var recorder = FlightRecorderModel.new()
	recorder.begin_session("qa-export-check", "recorder-json")
	recorder.record_step(0.1, {"altitude_m": 1000.0, "dynamic_pressure_pa": 250.0}, true)
	var recorder_export_path := "user://qa_flight_recorder_export.json"
	_check(recorder.export_json(recorder_export_path) == OK, "Flight recorder JSON export writes successfully")
	var recorder_export: Variant = JSON.parse_string(FileAccess.get_file_as_string(recorder_export_path))
	_check(recorder_export is Dictionary and recorder_export.get("samples", []).size() == 1, "Flight recorder export is valid parseable JSON")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(recorder_export_path))
	var orbital_body = FlightBodyModel.new()
	orbital_body.position_m = Vector2(0.0, 200000.0)
	orbital_body.velocity_m_s = Vector2(OrbitModel.circular_velocity_m_s(FlightModel.EARTH_RADIUS_M + 200000.0), 0.0)
	orbital_body.powered = false
	orbital_body.thrust_vacuum_n = 0.0
	orbital_body.step(1.0, 0.0, 0.0)
	_check(absf(orbital_body.velocity_m_s.y) < 0.01, "Circular velocity balances radial gravity in curved-Earth model")
	var roll_body := FlightBodyModel.new()
	var no_roll_body := FlightBodyModel.new()
	roll_body.powered = false
	no_roll_body.powered = false
	roll_body.thrust_vacuum_n = 0.0
	no_roll_body.thrust_vacuum_n = 0.0
	roll_body.position_m = Vector2(0.0, 1000.0)
	no_roll_body.position_m = Vector2(0.0, 1000.0)
	roll_body.velocity_m_s = Vector2(100.0, 250.0)
	no_roll_body.velocity_m_s = Vector2(100.0, 250.0)
	for roll_step in range(60):
		roll_body.step(1.0 / 60.0, 0.0, 0.0, Vector2.ZERO, -1.0, 0.0, 1.0)
		no_roll_body.step(1.0 / 60.0, 0.0, 0.0)
	_check(roll_body.axial_roll_rad > 0.1, "Axial roll command rotates the visual roll state")
	_check(roll_body.position_m.distance_to(no_roll_body.position_m) < 0.000001, "Axial roll does not alter 2D flight trajectory")
	_check(roll_body.velocity_m_s.distance_to(no_roll_body.velocity_m_s) < 0.000001, "Axial roll does not alter planar flight velocity")
	_check(roll_body.telemetry().has("axial_roll_deg"), "Telemetry reports axial roll angle")
	var roll_snapshot: Dictionary = roll_body.to_dict()
	var restored_roll_body := FlightBodyModel.new()
	_check(restored_roll_body.from_dict(roll_snapshot), "Axial roll state restores from flight snapshot")
	_check(is_equal_approx(restored_roll_body.axial_roll_rad, roll_body.axial_roll_rad), "Axial roll angle survives save/load")
	var orbital_sample: Dictionary = orbital_body.telemetry()
	var apsides: Dictionary = orbital_sample.get("orbital_apsides", {})
	_check(bool(apsides.get("valid", false)), "Flight telemetry derives a valid inertial orbital state")
	_check(absf(float(apsides.get("apoapsis_altitude_m", 0.0)) - 200000.0) < 1.0, "Circular orbit telemetry reports target apoapsis")
	_check(absf(float(apsides.get("periapsis_altitude_m", 0.0)) - 200000.0) < 1.0, "Circular orbit telemetry reports target periapsis")
	var sim = Simulator.new()
	var test_stack = StackModel.new()
	var test_stage = StageModel.new()
	test_stage.stage_id = "test_stage"
	test_stage.dry_mass_kg = 100000.0
	test_stage.propellant_mass_kg = 100000.0
	test_stage.thrust_n = 2000000.0
	test_stage.specific_impulse_s = 330.0
	test_stack.stages = [test_stage]
	test_stack.active_stage_index = 0
	sim.configure_stage_stack(test_stack)
	sim.vehicle.position_m = Vector2(0.0, 0.0)
	_check(sim.ignite_active_stage(1.0), "Explicit stage ignition is accepted before powered flight")
	for i in range(120):
		sim.step(1.0 / 60.0, 1.0, 0.0)
	_check(sim.vehicle.position_m.y > 0.0, "Powered vehicle lifts off")
	_check(sim.vehicle.propellant_kg < 100000.0, "Propellant mass decreases")
	_check(sim.vehicle.total_mass_kg() >= sim.vehicle.dry_mass_kg, "Vehicle mass never falls below dry mass")
	var depletion_sim := Simulator.new()
	var depletion_stack := StackModel.new()
	var depletion_stage := StageModel.new()
	depletion_stage.stage_id = "depletion_test"
	depletion_stage.dry_mass_kg = 1000.0
	depletion_stage.propellant_mass_kg = 0.1
	depletion_stage.thrust_n = 2000000.0
	depletion_stage.specific_impulse_s = 330.0
	depletion_stage.engine_count = 1
	depletion_stack.stages = [depletion_stage]
	depletion_sim.configure_stage_stack(depletion_stack)
	_check(depletion_sim.ignite_active_stage(1.0), "Fuel-depletion test stage ignites")
	var depletion_sample: Dictionary = depletion_sim.step(0.1, 1.0, 0.0)
	_check(not depletion_sim.stack.active_stage().engines_ignited and not depletion_sim.vehicle.powered, "Active stage shuts down when its own propellant feed is empty")
	_check((depletion_sample.get("event_codes", []) as Array).has("ENGINE_CUTOFF_PROPELLANT_DEPLETED"), "Propellant depletion records an explicit engine cutoff event")
	_check(not bool(depletion_sample.get("powered", true)) and is_equal_approx(float(depletion_sample.get("throttle", -1.0)), 0.0), "Post-step telemetry reports the actual cutoff state and zero actual throttle")
	var body_snapshot: Dictionary = sim.vehicle.to_dict()
	var restored_body = FlightBodyModel.new()
	_check(restored_body.from_dict(body_snapshot), "Flight body state restores from serialised snapshot")
	_check(is_equal_approx(restored_body.position_m.y, sim.vehicle.position_m.y), "Restored body position matches saved flight")
	_check(sim.telemetry_history.size() == 120, "Telemetry records every fixed-step sample")
	var first_sample: Dictionary = sim.telemetry_history[0]
	_check(first_sample.has("position_m") and first_sample.has("velocity_mps") and first_sample.has("acceleration_mps2"), "Telemetry exposes campaign position, velocity and acceleration fields")
	_check(first_sample.has("attitude_deg") and first_sample.has("angular_velocity_dps"), "Telemetry exposes engineering attitude and rate units")
	_check(first_sample.has("throttle") and first_sample.has("engine_states") and first_sample.has("control_commands") and first_sample.has("event_codes"), "Telemetry exposes propulsion, controls and event codes")
	var staging_sim = Simulator.new()
	staging_sim.ignite_active_stage(1.0)
	staging_sim.arm_hot_staging()
	staging_sim.step(1.0 / 60.0, 1.0, 0.0)
	var pre_separation_mass: float = staging_sim.vehicle.total_mass_kg()
	var pre_separation_velocity: Vector2 = staging_sim.vehicle.velocity_m_s
	_check(staging_sim.stack.stages[1].propellant_mass_kg == 1200000.0, "Booster burn does not consume upper-stage propellant")
	_check(staging_sim.separate_stage(2.0), "Simulator separates live booster stage")
	_check(staging_sim.booster_body != null, "Detached booster receives its own flight body")
	_check(staging_sim.vehicle.total_mass_kg() < pre_separation_mass, "Ship mass drops to upper-stage mass after separation")
	var separated_relative_speed: float = staging_sim.booster_body.velocity_m_s.distance_to(staging_sim.vehicle.velocity_m_s)
	_check(is_equal_approx(separated_relative_speed, 2.0), "Stage separation produces the configured relative separation speed")
	var booster_mass_after: float = staging_sim.booster_body.total_mass_kg()
	var ship_mass_after: float = staging_sim.vehicle.total_mass_kg()
	var momentum_after: Vector2 = staging_sim.booster_body.velocity_m_s * booster_mass_after + staging_sim.vehicle.velocity_m_s * ship_mass_after
	var expected_momentum: Vector2 = pre_separation_velocity * (booster_mass_after + ship_mass_after)
	_check(momentum_after.distance_to(expected_momentum) < 0.01, "Stage separation conserves linear momentum")
	_check(staging_sim.stack.active_stage().stage_id == "starship", "Ship becomes active after staging")
	_check(staging_sim.stack.active_stage().engines_ignited, "Hot-staged upper stage remains ignited after separation")
	staging_sim.engage_booster_recovery(0.0)
	staging_sim.set_manual_override(true)
	staging_sim.step(1.0 / 60.0, 0.0, 0.0)
	_check(staging_sim.booster_recovery_active, "Ship manual override does not cancel independent booster recovery")
	staging_sim.stop_plan()
	_check(staging_sim.booster_recovery_active, "Stopping the ship flight plan does not cancel booster recovery")
	var ship_only_plan := FlightPlanModel.new()
	ship_only_plan.steps = [{"id": "ship_vertical", "action": "AUTOPILOT_VERTICAL", "target_altitude_m": 100000.0, "enabled": true}]
	_check(staging_sim.start_plan(ship_only_plan), "A ship-only flight plan starts while booster recovery is already active")
	_check(staging_sim.booster_recovery_active, "Starting a ship-only flight plan preserves independent booster recovery")
	var stage_snapshot: Dictionary = staging_sim.to_dict()
	var encoded_snapshot := JSON.stringify(stage_snapshot)
	var parsed_snapshot: Variant = JSON.parse_string(encoded_snapshot)
	var restored_stage_sim = Simulator.new()
	_check(parsed_snapshot is Dictionary and restored_stage_sim.from_dict(parsed_snapshot), "Full-stack JSON flight snapshot restores successfully")
	_check(restored_stage_sim.booster_body != null, "Detached booster state survives flight snapshot restore")
	_check(restored_stage_sim.stack.active_stage().stage_id == "starship", "Active ship stage survives flight snapshot restore")
	_check(restored_stage_sim.telemetry_history.size() == staging_sim.telemetry_history.size(), "Flight telemetry history survives snapshot restore")
	_check(restored_stage_sim.stack.events.size() == staging_sim.stack.events.size(), "Mission event journal survives snapshot restore")
	var booster_start_altitude: float = staging_sim.booster_body.position_m.y
	staging_sim.step(1.0 / 60.0, 0.0, 0.0)
	_check(staging_sim.booster_body.position_m.y <= booster_start_altitude + 1.0, "Detached booster continues independent ballistic simulation")
	var engine_out_sim = Simulator.new()
	var engine_out_stack = StackModel.new()
	engine_out_sim.configure_stage_stack(engine_out_stack)
	_check(engine_out_sim.fail_active_engine(0), "Simulator accepts an active engine failure")
	_check(not engine_out_sim.fail_active_engine(0), "Simulator rejects a duplicate engine failure")
	_check(is_equal_approx(engine_out_sim.vehicle.thrust_vacuum_n, 70000000.0 * 32.0 / 33.0), "Simulator applies engine-out thrust derating")
	_check(engine_out_sim.command_active_stage_gimbal(deg_to_rad(7.0)), "Simulator accepts a gimbal command")
	_check(is_equal_approx(engine_out_stack.active_stage().gimbal_angle_rad(), deg_to_rad(5.0)), "Simulator clamps gimbal command to stage limit")
	engine_out_sim.ignite_active_stage(1.0)
	var engine_out_sample: Dictionary = engine_out_sim.step(1.0 / 60.0, 1.0, 0.0)
	_check(int(engine_out_sample.get("active_engine_count", 0)) == 32, "Live telemetry reports surviving engine count")
	_check(int(engine_out_sample.get("active_engine_failures", 0)) == 1, "Live telemetry reports engine failures")
	_check(absf(float(engine_out_sample.get("active_stage_gimbal_rad", 0.0))) <= deg_to_rad(5.0), "Stage gimbal command is limited by its configured travel")
	_check(float(engine_out_sample.get("thrust_direction_rad", 0.0)) > 0.0, "Gimbal deflection changes the thrust direction")
	_check((engine_out_sample.get("event_codes", []) as Array).has("ENGINE_FAILURE"), "Engine failure is recorded in the telemetry event stream")
	var plan_sim = Simulator.new()
	var executable_plan = FlightPlanModel.new()
	executable_plan.steps = [
		{"id": "ignite", "action": "IGNITE_ACTIVE_STAGE", "throttle": 1.0, "enabled": true},
		{"id": "vertical", "action": "AUTOPILOT_VERTICAL", "target_altitude_m": 0.0, "enabled": true},
		{"id": "cutoff", "action": "CUTOFF", "enabled": true}
	]
	_check(plan_sim.start_plan(executable_plan), "Simulator accepts an executable flight plan")
	plan_sim.step(1.0 / 60.0)
	_check(not plan_sim.plan_running, "Plan advances through altitude trigger to terminal cutoff")
	_check(not plan_sim.stack.active_stage().engines_ignited, "Plan cutoff shuts down active-stage engines")
	_check(is_equal_approx(plan_sim.stack.active_stage().throttle, 0.0) and is_equal_approx(plan_sim.vehicle.last_throttle_command, 0.0), "Plan cutoff clears both stage throttle and achieved-throttle telemetry")
	var idle_plan_sim := Simulator.new()
	idle_plan_sim.flight_plan.steps = [{"id": "idle_vertical", "action": "AUTOPILOT_VERTICAL", "target_altitude_m": 0.0, "enabled": true}, {"id": "idle_cutoff", "action": "CUTOFF", "enabled": true}]
	idle_plan_sim.vehicle.position_m.y = 1000.0
	idle_plan_sim.step(1.0 / 60.0)
	_check(not idle_plan_sim.plan_running and idle_plan_sim.current_step_index == 0 and idle_plan_sim.autopilot.mode == Autopilot.Mode.OFF, "Inactive saved plan does not advance or engage guidance during manual flight")
	var unignited_plan_sim = Simulator.new()
	var unignited_plan := FlightPlanModel.new()
	unignited_plan.steps = [{"id": "vertical_without_ignition", "action": "AUTOPILOT_VERTICAL", "target_altitude_m": 1000.0, "enabled": true}]
	_check(not unignited_plan_sim.start_plan(unignited_plan), "Powered flight plan is rejected when engine ignition is missing")
	_check(unignited_plan_sim.plan_error.contains("Ignite"), "Missing ignition returns an actionable plan error")
	var unignited_manual_sim = Simulator.new()
	unignited_manual_sim.vehicle.position_m = Vector2(0.0, 1000.0)
	var unignited_sample: Dictionary = unignited_manual_sim.step(1.0 / 60.0, 1.0, 0.0)
	_check(not unignited_manual_sim.stack.active_stage().engines_ignited, "Throttle command alone cannot ignite an unignited stage")
	var unignited_controls: Dictionary = unignited_sample.get("control_commands", {})
	_check(float(unignited_controls.get("requested_throttle", 0.0)) > 0.9 and is_equal_approx(float(unignited_controls.get("throttle", -1.0)), 0.0), "Telemetry separates requested throttle from actual engine throttle")
	var controller = Autopilot.new()
	controller.engage(Autopilot.Mode.GRAVITY_TURN, 80000.0)
	var command: Dictionary = controller.compute_commands({"altitude_m": 40000.0, "attitude_rad": 0.0, "vertical_speed_m_s": 100.0}, 1.0)
	_check(bool(command.get("active", false)), "Autopilot engages")
	_check(float(command.get("pitch_rad", 0.0)) > 0.0, "Gravity-turn autopilot commands pitch")
	var manual: Dictionary = controller.compute_commands({"attitude_rad": 0.2}, 1.0, true)
	_check(not bool(manual.get("active", true)), "Manual override immediately suspends autopilot")
	var seeded_controller := Autopilot.new()
	seeded_controller.engage(Autopilot.Mode.GRAVITY_TURN, 80000.0, 0.75)
	var seeded_command: Dictionary = seeded_controller.compute_commands({"altitude_m": 40000.0, "attitude_rad": 0.0, "vertical_speed_m_s": 100.0, "available_thrust_n": 2000000.0, "mass_kg": 100000.0}, 0.1)
	_check(float(seeded_command.throttle) >= 0.75, "Autopilot throttle slew starts from the current engine command")
	var guidance_snapshot_sim := Simulator.new()
	guidance_snapshot_sim.ignite_active_stage(0.75)
	guidance_snapshot_sim.autopilot.engage(Autopilot.Mode.GRAVITY_TURN, 80000.0, 0.75)
	guidance_snapshot_sim.autopilot.integral_error = 0.2
	guidance_snapshot_sim.autopilot.previous_error = 0.3
	var restored_guidance_sim := Simulator.new()
	_check(restored_guidance_sim.from_dict(guidance_snapshot_sim.to_dict()), "Autopilot controller state restores with flight snapshot")
	_check(is_equal_approx(restored_guidance_sim.autopilot.previous_throttle, 0.75) and is_equal_approx(restored_guidance_sim.autopilot.integral_error, 0.2), "Autopilot throttle slew and integral state survive save/load")
	_check(restored_guidance_sim.vehicle.powered and is_equal_approx(restored_guidance_sim.vehicle.last_throttle_command, 0.75), "Restored engine ignition and achieved throttle agree with the active stage")
	_check(restored_guidance_sim.flight_recorder.events.size() == 1 and restored_guidance_sim.flight_recorder.events[0].event == "FLIGHT_SNAPSHOT_LOADED", "Loading a snapshot starts a clean telemetry session with an explicit marker")
	var inconsistent_snapshot: Dictionary = guidance_snapshot_sim.to_dict()
	inconsistent_snapshot["booster_separated"] = true
	var rejected_restore := Simulator.new()
	_check(not rejected_restore.from_dict(inconsistent_snapshot), "Flight restore rejects a booster-separation flag without a detached booster body")
	_check(rejected_restore.stack.active_stage().stage_id == "super_heavy", "Rejected flight restore leaves the existing simulator unchanged")
	var duplicate_booster_snapshot: Dictionary = guidance_snapshot_sim.to_dict()
	duplicate_booster_snapshot["booster_separated"] = true
	duplicate_booster_snapshot["booster_body"] = FlightBodyModel.new().to_dict()
	var duplicate_booster_restore := Simulator.new()
	_check(not duplicate_booster_restore.from_dict(duplicate_booster_snapshot), "Flight restore rejects a detached booster body while the booster stage remains attached in the stack")
	var manual_override_snapshot: Dictionary = guidance_snapshot_sim.to_dict()
	manual_override_snapshot["manual_override"] = true
	manual_override_snapshot["entry_guidance_active"] = true
	var restored_manual_override := Simulator.new()
	_check(restored_manual_override.from_dict(manual_override_snapshot), "Manual-override flight snapshot restores")
	_check(restored_manual_override.manual_override and restored_manual_override.autopilot.mode == Autopilot.Mode.OFF and not restored_manual_override.entry_guidance_active, "Manual override restore clears conflicting ship guidance state")
	var disabled_feature_snapshot: Dictionary = guidance_snapshot_sim.to_dict()
	disabled_feature_snapshot["enabled_features"] = {"base.feature.axial_roll": true}
	disabled_feature_snapshot["autopilot_mode"] = Autopilot.Mode.GRAVITY_TURN
	disabled_feature_snapshot["entry_guidance_active"] = true
	disabled_feature_snapshot["landing_guidance_active"] = true
	disabled_feature_snapshot["orbital_guidance_active"] = true
	var restored_disabled_features := Simulator.new()
	_check(restored_disabled_features.from_dict(disabled_feature_snapshot), "Snapshot with a reduced feature loadout restores")
	_check(restored_disabled_features.autopilot.mode == Autopilot.Mode.OFF and not restored_disabled_features.entry_guidance_active and not restored_disabled_features.landing_guidance_active and not restored_disabled_features.orbital_guidance_active, "Restore cannot reactivate controllers excluded by the saved mission loadout")
	var plan = FlightPlanModel.new()
	_check(plan.steps.size() >= 5, "Default multi-step flight plan exists")
	_check(str(plan.steps[0].get("action", "")) == "IGNITE_ACTIVE_STAGE", "Default flight plan begins with explicit engine ignition")
	var plan_actions: Array[String] = []
	for plan_step in plan.steps:
		plan_actions.append(str(plan_step.get("action", "")))
	_check(plan_actions.has("ARM_HOT_STAGING") and plan_actions.has("STAGE_SEPARATION"), "Default mission includes upper-stage pre-ignition and stage separation")
	_check(plan_actions.has("BOOSTER_RECOVERY_START"), "Default mission starts booster return in parallel with ship ascent")
	_check(plan_actions.has("ORBITAL_INSERTION") and plan_actions.has("ENTRY_SEQUENCE") and plan_actions.has("CUTOFF"), "Default mission includes orbit, deorbit/entry, landing and engine cutoff")
	_check(plan.update_step(0, {"target_altitude_m": 2000.0}), "Flight plan step can be edited")
	var action_edit_plan := FlightPlanModel.new()
	_check(action_edit_plan.update_step(1, {"action": "AUTOPILOT_TARGET_ALTITUDE"}), "Flight plan action can be edited")
	_check(str(action_edit_plan.steps[1].get("action", "")) == "AUTOPILOT_TARGET_ALTITUDE", "Edited flight plan action is retained")
	var encoded := plan.to_json()
	var parsed = JSON.parse_string(encoded)
	var restored = FlightPlanModel.new()
	_check(parsed is Dictionary and restored.from_dict(parsed), "Flight plan JSON round-trip")
	_check(restored.steps[0].target_altitude_m == 2000.0, "Edited flight plan value survives round-trip")
	_check(not restored.add_step({"id": "", "action": "CUTOFF"}), "Invalid flight plan step rejected")
	_check(not plan.add_step({"id": "unknown_action", "action": "UNSUPPORTED_ACTION"}), "Unsupported flight plan action rejected")
	_check(not plan.add_step({"id": "liftoff", "action": "CUTOFF"}), "Duplicate flight plan step ID rejected")
	_check(not plan.add_step({"id": "bad_throttle", "action": "IGNITE_ACTIVE_STAGE", "throttle": 1.5}), "Out-of-range flight plan throttle rejected")
	var duplicate_plan_data: Dictionary = plan.to_dict()
	var duplicate_steps: Array = duplicate_plan_data.get("steps", []).duplicate(true)
	duplicate_steps.append(duplicate_steps[0].duplicate(true))
	duplicate_plan_data["steps"] = duplicate_steps
	var duplicate_plan_restore := FlightPlanModel.new()
	_check(not duplicate_plan_restore.from_dict(duplicate_plan_data), "Flight plan loader rejects duplicate step IDs")
	var malformed_plan_data: Dictionary = plan.to_dict()
	malformed_plan_data["steps"] = "not_an_array"
	var malformed_plan_restore := FlightPlanModel.new()
	_check(not malformed_plan_restore.from_dict(malformed_plan_data), "Flight plan loader rejects malformed step collections")
	var failed_plan_sim := Simulator.new()
	var blocking_recovery_plan := FlightPlanModel.new()
	blocking_recovery_plan.steps = [{"id": "recover_missing_booster", "action": "BOOSTER_RECOVERY", "enabled": true}]
	_check(not failed_plan_sim.start_plan(blocking_recovery_plan), "Long-running booster recovery plan fails cleanly when no detached booster exists")
	_check(not failed_plan_sim.plan_error.is_empty(), "Missing booster recovery reports a useful plan error")
	var single_stage_stack := StackModel.new()
	single_stage_stack.stages = [StageModel.new()]
	failed_plan_sim.configure_stage_stack(single_stage_stack)
	var impossible_plan := FlightPlanModel.new()
	impossible_plan.steps = [{"id": "recover_missing_booster", "action": "BOOSTER_RECOVERY_START", "enabled": true}]
	_check(not failed_plan_sim.start_plan(impossible_plan), "Flight plan stops when a required booster is unavailable")
	_check(not failed_plan_sim.plan_error.is_empty(), "Flight plan exposes a useful execution failure reason")
	if failures.is_empty():
		print("FLIGHT_EXECUTION_TESTS_PASS")
		quit(0)
	else:
		for failure in failures:
			push_error(failure)
		print("FLIGHT_EXECUTION_TESTS_FAIL count=%d" % failures.size())
		quit(1)

func _check(condition: bool, description: String) -> void:
	if condition:
		print("PASS: " + description)
	else:
		failures.append(description)
