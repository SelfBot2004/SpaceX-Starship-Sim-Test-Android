extends SceneTree

const Stack = preload("res://simulation/vehicle_stack.gd")
const StageModel = preload("res://simulation/vehicle_stage.gd")
const Simulator = preload("res://simulation/flight_simulator.gd")
const FlightPlanModel = preload("res://simulation/flight_plan.gd")

var failures: Array[String] = []

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var stack = Stack.new()
	_check(stack.stages.size() == 2, "Default stack contains booster and ship")
	var initial_mass := stack.total_mass_kg()
	_check(initial_mass > 4000000.0, "Stack mass includes both attached stages")
	_check(is_equal_approx(stack.stages[0].dry_mass_kg, 311000.0) and is_equal_approx(stack.stages[0].propellant_mass_kg, 3300000.0), "Default Super Heavy runtime stack uses the attributed DLR V1 mass baseline")
	_check(is_equal_approx(stack.stages[1].dry_mass_kg, 118000.0) and is_equal_approx(stack.stages[1].propellant_mass_kg, 1200000.0), "Default Starship runtime stack uses the attributed DLR V1 mass baseline")
	_check(stack.ignite_active_stage(1.0), "Booster engine ignition accepted")
	_check(stack.arm_hot_staging(), "Upper-stage pre-ignition accepted")
	_check(stack.stages[1].engines_ignited, "Upper-stage engine state armed before separation")
	_check(stack.stages[1].engine_ignition_count == 1, "Hot-stage pre-ignition counts as the upper stage first engine start")
	_check(stack.separate_active_stage(2.0), "Hot staging separation succeeds")
	_check(stack.active_stage().stage_id == "starship", "Ship becomes active after staging")
	_check(not stack.stages[0].attached, "Separated booster no longer contributes attached mass")
	_check(stack.total_mass_kg() < initial_mass, "Stack mass drops after booster separation")
	_check(stack.events.size() == 3, "Ignition and staging events recorded")
	_check(stack.events[2].event == "HOT_STAGE_SEPARATION", "Hot staging event is explicitly classified")
	var restart_stack = Stack.new()
	restart_stack.stages.clear()
	var restart_stage = StageModel.new()
	restart_stage.stage_id = "saturn_s_ivb_restart_test"
	restart_stage.dry_mass_kg = 10000.0
	restart_stage.propellant_mass_kg = 5000.0
	restart_stage.thrust_n = 920000.0
	restart_stage.engine_count = 1
	restart_stage.height_m = 20.0
	restart_stage.diameter_m = 5.0
	restart_stage.attached_component_dimensions.append({"component_id": "test_instrument_unit", "height_m": 1.0, "diameter_m": 5.0, "position": "above"})
	restart_stage.engine_restart_capable = true
	restart_stage.max_engine_restarts = 1
	restart_stack.stages.append(restart_stage)
	_check(restart_stack.ignite_active_stage(1.0), "Restart-capable upper stage accepts its initial ignition")
	_check(restart_stack.shutdown_active_stage(), "Upper-stage engine shutdown is recorded")
	_check(not restart_stack.active_stage().engines_ignited and restart_stack.active_stage().throttle == 0.0, "Shutdown removes thrust without discarding remaining propellant")
	_check(restart_stack.restart_active_stage(0.65), "Restart-capable upper stage accepts its one permitted restart")
	_check(restart_stack.active_stage().engine_restart_count == 1 and is_equal_approx(restart_stack.active_stage().throttle, 0.65), "Restart count and commanded throttle are retained")
	_check(not restart_stack.restart_active_stage(1.0), "Upper stage cannot exceed its configured restart limit")
	_check(not restart_stack.ignite_active_stage(1.0), "Initial ignition command cannot bypass the configured restart limit after shutdown")
	_check(restart_stack.events[-1].event == "ENGINE_RESTART", "Upper-stage restart is explicitly journalled")
	var restored_restart_stack = Stack.new()
	_check(restored_restart_stack.from_dict(restart_stack.to_dict()), "Upper-stage restart state survives stack save and restore")
	_check(restored_restart_stack.active_stage().engine_ignition_count == 2 and restored_restart_stack.active_stage().engine_restart_count == 1, "Restored restart and total ignition counters remain exact")
	_check(is_equal_approx(restored_restart_stack.active_stage().height_m, 20.0) and is_equal_approx(restored_restart_stack.active_stage().diameter_m, 5.0) and restored_restart_stack.active_stage().attached_component_dimensions.size() == 1, "Stage envelope and attached component geometry survive flight save and restore")
	var cutoff_stage = StageModel.new()
	cutoff_stage.stage_id = "saturn_s_ic_cutoff_test"
	cutoff_stage.engine_count = 5
	cutoff_stage.engines_ignited = true
	_check(cutoff_stage.cutoff_engine(0), "Planned centre-engine cutoff is accepted independently of engine failure")
	_check(cutoff_stage.active_engine_count() == 4 and cutoff_stage.failed_engine_indices.is_empty(), "Centre-engine cutoff leaves four active engines without recording a failure")
	_check(not cutoff_stage.cutoff_engine(0) and not cutoff_stage.cutoff_engine(5), "Duplicate and out-of-range planned engine cutoffs are rejected")
	var restored_cutoff_stage = StageModel.from_dict(cutoff_stage.to_dict())
	_check(restored_cutoff_stage.cutoff_engine_indices == [0] and restored_cutoff_stage.active_engine_count() == 4, "Planned engine cutoff state survives stage save and restore")
	var cutoff_stack = Stack.new()
	cutoff_stack.stages.clear()
	cutoff_stack.stages.append(cutoff_stage)
	var outboard_cutoff_indices: Array[int] = [1, 2, 3, 4]
	_check(cutoff_stack.cutoff_active_stage_engines(outboard_cutoff_indices, "test.outboard_cutoff"), "Remaining engine group accepts a planned cutoff")
	_check(cutoff_stack.active_stage().active_engine_count() == 0 and cutoff_stack.events[-1].event == "ENGINE_GROUP_CUTOFF", "Engine-group cutoff is journalled and removes thrust from all selected engines")
	var cluster_stage = StageModel.new()
	cluster_stage.engine_count = 6
	cluster_stage.sea_level_engine_count = 3
	cluster_stage.vacuum_engine_count = 3
	var restored_cluster_stage = StageModel.from_dict(cluster_stage.to_dict())
	_check(restored_cluster_stage.sea_level_engine_count == 3 and restored_cluster_stage.vacuum_engine_count == 3, "Sea-level and vacuum engine cluster counts survive stage save and restore")
	var non_restart_stack = Stack.new()
	non_restart_stack.stages.clear()
	var non_restart_stage = Stack.StageDefinition.new()
	non_restart_stage.stage_id = "non_restartable_test"
	non_restart_stage.engine_count = 1
	non_restart_stage.propellant_mass_kg = 100.0
	non_restart_stack.stages.append(non_restart_stage)
	_check(non_restart_stack.ignite_active_stage(), "Non-restartable stage can perform its initial ignition")
	_check(non_restart_stack.shutdown_active_stage(), "Non-restartable stage can shut down")
	_check(not non_restart_stack.restart_active_stage(), "Non-restartable engine rejects an attempted restart")
	var manual_cutoff_sim = Simulator.new()
	var manual_cutoff_stack = Stack.new()
	manual_cutoff_stack.stages.clear()
	var manual_cutoff_stage = StageModel.new()
	manual_cutoff_stage.stage_id = "manual_cutoff_non_restartable"
	manual_cutoff_stage.dry_mass_kg = 1000.0
	manual_cutoff_stage.propellant_mass_kg = 10000.0
	manual_cutoff_stage.thrust_n = 100000.0
	manual_cutoff_stage.engine_count = 1
	manual_cutoff_stack.stages.append(manual_cutoff_stage)
	manual_cutoff_sim.configure_stage_stack(manual_cutoff_stack)
	manual_cutoff_sim.step(0.1, 1.0, 0.0)
	_check(manual_cutoff_sim.stack.active_stage().engine_ignition_count == 1 and manual_cutoff_sim.vehicle.powered, "Manual throttle can perform a stage's first ignition")
	_check(manual_cutoff_sim.shutdown_active_stage(), "Manual throttle test stage accepts engine cutoff")
	var propellant_after_cutoff: float = manual_cutoff_sim.stack.active_stage().propellant_mass_kg
	manual_cutoff_sim.step(0.1, 1.0, 0.0)
	_check(not manual_cutoff_sim.vehicle.powered and manual_cutoff_sim.stack.active_stage().engine_ignition_count == 1, "Manual throttle cannot bypass a non-restartable engine's ignition limit")
	_check(is_equal_approx(manual_cutoff_sim.stack.active_stage().propellant_mass_kg, propellant_after_cutoff), "Rejected manual relight does not consume propellant")
	var manual_restart_sim = Simulator.new()
	var manual_restart_stack = Stack.new()
	manual_restart_stack.stages.clear()
	var manual_restart_stage = StageModel.new()
	manual_restart_stage.stage_id = "manual_cutoff_restartable"
	manual_restart_stage.dry_mass_kg = 1000.0
	manual_restart_stage.propellant_mass_kg = 10000.0
	manual_restart_stage.thrust_n = 100000.0
	manual_restart_stage.engine_count = 1
	manual_restart_stage.engine_restart_capable = true
	manual_restart_stage.max_engine_restarts = 1
	manual_restart_stack.stages.append(manual_restart_stage)
	manual_restart_sim.configure_stage_stack(manual_restart_stack)
	print("Vehicle staging: manual restart regression — initial ignition")
	_check(manual_restart_sim.ignite_active_stage(1.0), "Restartable stage ignites before the planned cutoff")
	var manual_restart_cutoff_indices: Array[int] = [0]
	print("Vehicle staging: manual restart regression — before planned cutoff")
	_check(manual_restart_sim.stack.cutoff_active_stage_engines(manual_restart_cutoff_indices, "manual_restart_test"), "Restartable stage accepts a planned engine-group cutoff")
	print("Vehicle staging: manual restart regression — after planned cutoff")
	manual_restart_sim.shutdown_active_stage()
	print("Vehicle staging: manual restart regression — after shutdown")
	print("Vehicle staging: manual restart regression — before manual control synchronizer")
	# Exercise the same manual-throttle control synchronizer called by step(),
	# without coupling this lifecycle regression to a full physics integration tick.
	manual_restart_sim._sync_active_stage_controls(0.5)
	print("Vehicle staging: manual restart regression — after manual control synchronizer")
	_check(manual_restart_sim.vehicle.powered and manual_restart_sim.stack.active_stage().engine_restart_count == 1, "Manual throttle can perform a permitted restart and records its restart count")
	_check(manual_restart_sim.stack.active_stage().active_engine_count() == 1 and is_equal_approx(manual_restart_sim.stack.active_stage().available_thrust_n(), 100000.0) and is_equal_approx(manual_restart_sim.stack.active_stage().throttle, 0.5), "Restart reactivates planned-cutoff engines and restores commanded thrust")
	_check(manual_restart_sim.stack.active_stage().cutoff_engine_indices.is_empty(), "Restart clears planned cutoff state without marking engines failed")
	# Saturn V is an expendable three-stage vehicle: its Apollo profile must
	# preserve the parking-orbit coast and the single S-IVB relight before TLI.
	var saturn_plan = FlightPlanModel.new()
	saturn_plan.configure_saturn_v_apollo16_lunar_mission()
	var saturn_actions: Array[String] = []
	for plan_step in saturn_plan.steps:
		saturn_actions.append(str(plan_step.get("action", "")))
	_check(saturn_plan.plan_id == "saturn.apollo16_lunar_mission", "Saturn V Apollo 16 plan retains its stable mission identity")
	_check(saturn_actions.size() == 16, "Saturn V Apollo 16 plan contains the complete sixteen-step sequence")
	_check(saturn_actions.count("IGNITE_ACTIVE_STAGE") == 3, "Saturn V plan ignites S-IC, S-II and S-IVB as separate stages")
	_check(saturn_actions.count("STAGE_SEPARATION") == 3, "Saturn V plan separates S-IC, S-II and the spent S-IVB after spacecraft deployment")
	_check(is_equal_approx(float(saturn_plan.steps[3].get("not_before_mission_elapsed_s", 0.0)), 163.5), "Apollo 16 S-IC separation observes the published mission elapsed event")
	_check(is_equal_approx(float(saturn_plan.steps[4].get("not_before_mission_elapsed_s", 0.0)), 165.2), "Apollo 16 S-II ignition observes the published mission elapsed event")
	_check(is_equal_approx(float(saturn_plan.steps[6].get("not_before_mission_elapsed_s", 0.0)), 560.5), "Apollo 16 S-II separation observes the published mission elapsed event")
	_check(is_equal_approx(float(saturn_plan.steps[7].get("not_before_mission_elapsed_s", 0.0)), 563.6), "Apollo 16 S-IVB ignition observes the published mission elapsed event")
	var first_s_ivb_cutoff: Array = saturn_plan.steps[8].get("engine_cutoff_events", [])
	_check(first_s_ivb_cutoff.size() == 1 and is_equal_approx(float(first_s_ivb_cutoff[0].get("mission_elapsed_s", 0.0)), 706.21), "Apollo 16 S-IVB first-burn cutoff uses the published 706.21 s event")
	_check(saturn_plan.steps[9].get("id", "") == "parking_orbit_event_coast" and is_equal_approx(float(saturn_plan.steps[9].get("duration_s", 0.0)), 10.0), "Apollo 16 preserves the ten-second cutoff-to-orbit-insertion interval")
	_check(is_equal_approx(float(saturn_plan.steps[11].get("not_before_mission_elapsed_s", 0.0)), 9216.5), "Apollo 16 S-IVB TLI restart observes the published mission elapsed event")
	var tli_cutoff_events: Array = saturn_plan.steps[12].get("engine_cutoff_events", [])
	_check(tli_cutoff_events.size() == 1 and is_equal_approx(float(tli_cutoff_events[0].get("mission_elapsed_s", 0.0)), 9558.42), "Apollo 16 S-IVB TLI cutoff uses the published mission elapsed event")
	_check(is_equal_approx(float(saturn_plan.steps[14].get("not_before_mission_elapsed_s", 0.0)), 14355.1), "Apollo 16 spacecraft ejection observes the published mission elapsed event")
	var sic_cutoffs: Array = saturn_plan.steps[2].get("engine_cutoff_events", [])
	_check(sic_cutoffs.size() == 2 and is_equal_approx(float(sic_cutoffs[0].get("mission_elapsed_s", 0.0)), 137.85) and sic_cutoffs[0].get("engine_indices", []) == [0], "Apollo 16 S-IC centre-engine cutoff is scheduled at the NASA timeline event")
	_check(is_equal_approx(float(sic_cutoffs[1].get("mission_elapsed_s", 0.0)), 161.78) and sic_cutoffs[1].get("engine_indices", []) == [1, 2, 3, 4], "Apollo 16 S-IC outboard cutoff is scheduled before stage separation")
	var sii_cutoffs: Array = saturn_plan.steps[5].get("engine_cutoff_events", [])
	_check(sii_cutoffs.size() == 2 and is_equal_approx(float(sii_cutoffs[0].get("mission_elapsed_s", 0.0)), 461.77) and sii_cutoffs[0].get("engine_indices", []) == [0], "Apollo 16 S-II centre-engine cutoff is scheduled at the NASA timeline event")
	_check(is_equal_approx(float(sii_cutoffs[1].get("mission_elapsed_s", 0.0)), 559.54) and sii_cutoffs[1].get("engine_indices", []) == [1, 2, 3, 4], "Apollo 16 S-II outboard cutoff is scheduled before stage separation")
	_check(saturn_actions.count("RESTART_ACTIVE_STAGE") == 1 and saturn_plan.steps[8].get("engine_cutoff_events", []).size() == 1 and saturn_plan.steps[12].get("engine_cutoff_events", []).size() == 1, "S-IVB first-burn and TLI cutoffs are explicit timed engine events with one restart")
	_check(saturn_plan.steps[10].get("id", "") == "parking_orbit_coast" and is_equal_approx(float(saturn_plan.steps[10].get("duration_s", 0.0)), 8500.29), "Apollo 16 plan uses the corrected parking-orbit coast to TLI ignition")
	_check(saturn_plan.steps[12].get("id", "") == "trans_lunar_injection" and is_equal_approx(float(saturn_plan.steps[12].get("target_horizontal_speed_m_s", 0.0)), 10840.0), "Apollo 16 TLI objective uses the NASA-aligned target speed")
	_check(saturn_plan.steps[13].get("id", "") == "post_tli_coast_to_spacecraft_ejection" and is_equal_approx(float(saturn_plan.steps[13].get("duration_s", 0.0)), 4796.68), "Apollo 16 plan waits for CSM/LM ejection after TLI")
	var restored_saturn_plan = FlightPlanModel.new()
	_check(restored_saturn_plan.from_dict(saturn_plan.to_dict()), "Saturn V Apollo mission plan survives save and restore")
	_check(restored_saturn_plan.steps.size() == saturn_plan.steps.size() and restored_saturn_plan.steps[11].get("action", "") == "RESTART_ACTIVE_STAGE", "Restored Saturn V plan retains the S-IVB restart step")
	var restored = Stack.new()
	_check(restored.from_dict(stack.to_dict()), "Stack configuration round-trips")
	_check(restored.active_stage().stage_id == "starship", "Active stage survives round-trip")
	if failures.is_empty():
		print("VEHICLE_STAGING_TESTS_PASS")
		quit(0)
	else:
		for failure in failures:
			push_error(failure)
		print("VEHICLE_STAGING_TESTS_FAIL count=%d" % failures.size())
		quit(1)

func _check(condition: bool, description: String) -> void:
	if condition:
		print("PASS: " + description)
	else:
		failures.append(description)
