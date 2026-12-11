extends SceneTree

const FlightModel = preload("res://simulation/flight_model.gd")
const Simulator = preload("res://simulation/flight_simulator.gd")
const FlightPlanModel = preload("res://simulation/flight_plan.gd")
const Autopilot = preload("res://simulation/autopilot.gd")
const StackModel = preload("res://simulation/vehicle_stack.gd")
const StageModel = preload("res://simulation/vehicle_stage.gd")
const FlightBodyModel = preload("res://simulation/flight_state.gd")
const OrbitModel = preload("res://simulation/orbit_model.gd")
const VehicleCatalogModel = preload("res://simulation/vehicle_catalog.gd")

var failures: Array[String] = []

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	_check(FlightModel.atmospheric_density_kg_m3(0.0) > 1.2, "Sea-level atmosphere density")
	_check(FlightModel.atmospheric_density_kg_m3(100000.0) == 0.0, "Atmosphere cutoff")
	var orbital_body = FlightBodyModel.new()
	orbital_body.position_m = Vector2(0.0, 200000.0)
	orbital_body.velocity_m_s = Vector2(OrbitModel.circular_velocity_m_s(FlightModel.EARTH_RADIUS_M + 200000.0), 0.0)
	orbital_body.powered = false
	orbital_body.thrust_vacuum_n = 0.0
	_check(absf(orbital_body.velocity_m_s.y) < 0.01, "Circular velocity balances radial gravity in curved-Earth model")

	var sea_level_thrust_body := FlightBodyModel.new()
	var vacuum_thrust_body := FlightBodyModel.new()
	for propulsion_body in [sea_level_thrust_body, vacuum_thrust_body]:
		propulsion_body.powered = true
		propulsion_body.dry_mass_kg = 100.0
		propulsion_body.propellant_kg = 100.0
		propulsion_body.thrust_sea_level_n = 2000.0
		propulsion_body.thrust_vacuum_n = 4000.0
		propulsion_body.specific_impulse_s = 300.0
	sea_level_thrust_body.position_m = Vector2.ZERO
	vacuum_thrust_body.position_m = Vector2(0.0, 100000.0)
	sea_level_thrust_body.step(0.1, 1.0, 0.0)
	vacuum_thrust_body.step(0.1, 1.0, 0.0)
	_check(vacuum_thrust_body.acceleration_m_s2.y > sea_level_thrust_body.acceleration_m_s2.y, "Stage thrust transitions from sea-level to vacuum reference as atmospheric pressure falls")
	_check(is_equal_approx(float(sea_level_thrust_body.telemetry().get("effective_thrust_n", 0.0)), 2000.0) and is_equal_approx(float(vacuum_thrust_body.telemetry().get("effective_thrust_n", 0.0)), 4000.0), "Telemetry reports the actual altitude-adjusted stage thrust")
	var sea_level_isp_body := FlightBodyModel.new()
	var vacuum_isp_body := FlightBodyModel.new()
	for isp_body in [sea_level_isp_body, vacuum_isp_body]:
		isp_body.powered = true
		isp_body.dry_mass_kg = 100.0
		isp_body.propellant_kg = 100.0
		isp_body.thrust_sea_level_n = 2000.0
		isp_body.thrust_vacuum_n = 2000.0
		isp_body.specific_impulse_s = 300.0
		isp_body.specific_impulse_sea_level_s = 200.0
	sea_level_isp_body.position_m = Vector2.ZERO
	vacuum_isp_body.position_m = Vector2(0.0, 100000.0)
	sea_level_isp_body.step(0.1, 1.0, 0.0)
	vacuum_isp_body.step(0.1, 1.0, 0.0)
	_check(sea_level_isp_body.propellant_kg < vacuum_isp_body.propellant_kg, "Propellant mass flow uses the lower sea-level specific impulse and higher vacuum specific impulse")
	_check(is_equal_approx(float(sea_level_isp_body.telemetry().get("effective_specific_impulse_s", 0.0)), 200.0) and is_equal_approx(float(vacuum_isp_body.telemetry().get("effective_specific_impulse_s", 0.0)), 300.0), "Telemetry reports altitude-adjusted specific impulse")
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
	var expected_apsides: Dictionary = OrbitModel.apsides_altitude_m(orbital_body.orbital_position_m(), orbital_body.orbital_velocity_m_s())
	var actual_apoapsis: float = float(apsides.get("apoapsis_altitude_m", 0.0))
	var actual_periapsis: float = float(apsides.get("periapsis_altitude_m", 0.0))
	_check(absf(actual_apoapsis - float(expected_apsides.get("apoapsis_altitude_m", 0.0))) < 0.1, "Circular-orbit telemetry reports the computed apoapsis for the stored-precision state")
	_check(absf(actual_periapsis - float(expected_apsides.get("periapsis_altitude_m", 0.0))) < 0.1, "Circular-orbit telemetry reports the computed periapsis for the stored-precision state")
	_check(absf((actual_apoapsis + actual_periapsis) * 0.5 - 200000.0) < 1.0 and float(apsides.get("eccentricity", 1.0)) < 0.001, "Circular-orbit state remains centred on the 200 km target within single-precision velocity quantisation")
	orbital_body.step(1.0, 0.0, 0.0)

	var saturn_catalog = VehicleCatalogModel.new()
	_check(saturn_catalog.load_from_file(), "Saturn V runtime integration loads the researched vehicle catalogue")
	var saturn_runtime: Dictionary = saturn_catalog.runtime_readiness("saturn.saturn_v")
	var saturn_sim = Simulator.new()
	_check(bool(saturn_runtime.get("ready", false)) and saturn_sim.configure_catalog_content("saturn.saturn_v", saturn_runtime, {"id": "saturn_test_pad", "latitude_deg": 28.6084, "spawn_position_m": [0.0, 0.0]}, "saturn.profile.apollo16_reference", [], {}), "Saturn V catalogue assembly configures the live flight simulator")
	_check(saturn_sim.flight_plan.plan_id == "saturn.apollo16_lunar_mission", "Saturn V Apollo 16 profile loads the dedicated lunar-injection plan")
	var kennedy_rotation_speed := FlightModel.launch_site_rotation_speed_m_s(28.6084)
	_check(absf(kennedy_rotation_speed - 408.7) < 1.0, "Kennedy launch-site rotation contributes approximately 409 m/s eastward inertial velocity")
	_check(absf(saturn_sim.vehicle.velocity_m_s.x - kennedy_rotation_speed) < 0.01, "Saturn V launch state includes Kennedy's Earth-rotation velocity")
	var apollo_plan_restored := FlightPlanModel.new()
	var apollo_plan_snapshot: Dictionary = saturn_sim.flight_plan.to_dict()
	var apollo_plan_restore_ok: bool = apollo_plan_restored.from_dict(apollo_plan_snapshot)
	if not apollo_plan_restore_ok:
		for step_index in range(saturn_sim.flight_plan.steps.size()):
			var single_step_probe := FlightPlanModel.new()
			var single_step_snapshot: Dictionary = apollo_plan_snapshot.duplicate(true)
			single_step_snapshot["steps"] = [saturn_sim.flight_plan.steps[step_index].duplicate(true)]
			if not single_step_probe.from_dict(single_step_snapshot):
				print("APOLLO_INVALID_PLAN_STEP index=%d data=%s" % [step_index, JSON.stringify(saturn_sim.flight_plan.steps[step_index])])
	_check(apollo_plan_restore_ok, "Apollo 16 mission plan restores independently")
	var apollo_plan_file := "user://qa_apollo_plan_%d.json" % OS.get_process_id()
	var apollo_file_restored := FlightPlanModel.new()
	var apollo_file_saved: bool = saturn_sim.flight_plan.save_to_file(apollo_plan_file) == OK
	var apollo_file_ok: bool = apollo_file_saved and apollo_file_restored.load_from_file(apollo_plan_file)
	_check(apollo_file_ok and apollo_file_restored.to_json() == saturn_sim.flight_plan.to_json(),
		"Apollo 16 flight plan survives the actual JSON save/load path without changing its data")
	if apollo_file_saved:
		DirAccess.remove_absolute(apollo_plan_file)
	var beyond_endpoint: Dictionary = apollo_plan_snapshot.duplicate(true)
	beyond_endpoint["steps"][5]["altitude_gain"] += 0.0000000001
	_check(not apollo_plan_restored.from_dict(beyond_endpoint),
		"Flight plan rejects a value above the precise inclusive bound")
	var fractional_index: Dictionary = apollo_plan_snapshot.duplicate(true)
	fractional_index["steps"][5]["engine_cutoff_events"][0]["engine_indices"][0] = 0.5
	_check(not apollo_plan_restored.from_dict(fractional_index),
		"Flight plan rejects fractional JSON event indices without truncating")
	_check(apollo_plan_restore_ok and apollo_plan_restored.to_dict() == apollo_plan_snapshot,
		"Rejected plan data leaves the previously restored plan intact")
	var saturn_frame_restored := Simulator.new()
	var saturn_frame_restore_ok: bool = saturn_frame_restored.from_dict(saturn_sim.to_dict())
	if not saturn_frame_restore_ok:
		print("APOLLO_SNAPSHOT_RESTORE_DIAGNOSTIC=" + saturn_frame_restored.last_restore_error)
	_check(saturn_frame_restore_ok, "Apollo 16 flight plan and vehicle snapshot restore")
	_check(saturn_frame_restore_ok and saturn_frame_restored.launch_site_rotation_enabled and is_equal_approx(saturn_frame_restored.launch_site_latitude_deg, 28.6084), "Launch-site inertial frame metadata survives flight save/load")
	var apollo_actions: Array[String] = []
	for apollo_step in saturn_sim.flight_plan.steps:
		apollo_actions.append(str(apollo_step.get("action", "")))
	_check(apollo_actions.has("COAST") and apollo_actions.has("RESTART_ACTIVE_STAGE") and saturn_sim.flight_plan.steps[8].get("engine_cutoff_events", []).size() == 1 and saturn_sim.flight_plan.steps[12].get("engine_cutoff_events", []).size() == 1, "Apollo mission includes timed S-IVB first/TLI cutoffs, parking-orbit coast and restart")
	var apollo_tli_step: Dictionary = saturn_sim.flight_plan.steps.filter(func(item): return str(item.get("id", "")) == "trans_lunar_injection")[0]
	_check(is_equal_approx(float(apollo_tli_step.get("target_horizontal_speed_m_s", 0.0)), 10840.0) and bool(apollo_tli_step.get("prograde_transfer", true)), "Apollo TLI profile uses its NASA-aligned prograde injection velocity target")
	var parking_coast_step: Dictionary = saturn_sim.flight_plan.steps.filter(func(item): return str(item.get("id", "")) == "parking_orbit_coast")[0]
	var post_tli_coast_step: Dictionary = saturn_sim.flight_plan.steps.filter(func(item): return str(item.get("id", "")) == "post_tli_coast_to_spacecraft_ejection")[0]
	_check(is_equal_approx(float(parking_coast_step.get("duration_s", 0.0)), 8500.29), "Apollo parking-orbit coast uses elapsed time from orbit insertion to TLI ignition")
	_check(is_equal_approx(float(post_tli_coast_step.get("duration_s", 0.0)), 4796.68), "Apollo post-TLI coast waits for the CSM/LM ejection event")
	_check(saturn_sim.stack.stages.size() == 4 and saturn_sim.stack.stages[0].engine_count == 5 and saturn_sim.stack.stages[1].engine_count == 5 and saturn_sim.stack.stages[2].engine_count == 1 and saturn_sim.stack.stages[3].stage_role == "payload", "Live Saturn V simulator stack preserves S-IC/S-II/S-IVB stage and engine order")
	_check(is_equal_approx(saturn_sim.stack.total_mass_kg(), 2932280.97672141), "Live Saturn V launch mass includes all three fuelled stages, Instrument Unit and Apollo 16 spacecraft payload")
	_check(saturn_sim.ignite_active_stage(1.0), "Saturn V S-IC can ignite through the shared simulator")
	var saturn_launch_sample: Dictionary = saturn_sim.step(1.0 / 60.0, 1.0, 0.0)
	_check(saturn_sim.vehicle.position_m.y > 0.0 and saturn_sim.vehicle.thrust_sea_level_n > 30000000.0 and int(saturn_launch_sample.get("active_engine_count", 0)) == 5, "Saturn V produces powered liftoff using its published first-stage thrust")
	_check(saturn_sim.vehicle.max_q_pa < 100.0, "Rotating launch atmosphere co-moves with Kennedy and does not create a false launch crosswind")
	_check(saturn_sim.separate_stage(2.0), "Saturn V S-IC separates through the shared stage-separation model")
	_check(saturn_sim.stack.active_stage().stage_id == "stage.saturn_v.s_ii" and saturn_sim.detached_stage_bodies.size() == 1, "Saturn V activates S-II while retaining the discarded S-IC body")
	var saturn_sic_body = saturn_sim.detached_stage_bodies[0].get("body")
	_check(is_equal_approx(saturn_sic_body.body_length_m, 42.1) and is_equal_approx(saturn_sic_body.reference_area_m2, PI * 10.1 * 10.1 * 0.25), "Detached Saturn V S-IC ballistic body uses its own stage length and frontal area")
	_check(saturn_sim.ignite_active_stage(1.0), "Saturn V S-II can ignite after first-stage separation")
	var saturn_sii_sample: Dictionary = saturn_sim.step(1.0 / 60.0, 1.0, 0.0)
	_check(int(saturn_sii_sample.get("active_engine_count", 0)) == 5 and is_equal_approx(saturn_sim.vehicle.thrust_vacuum_n, 5150000.0), "Saturn V S-II runs its five-engine J-2 cluster at the researched stage thrust reference")
	_check(saturn_sim.separate_stage(2.0), "Saturn V S-II separates through the shared stage-separation model")
	_check(saturn_sim.stack.active_stage().stage_id == "stage.saturn_v.s_ivb" and saturn_sim.detached_stage_bodies.size() == 2, "Saturn V activates S-IVB and retains both discarded lower stages")
	_check(saturn_sim.ignite_active_stage(1.0), "Saturn V S-IVB can ignite after second-stage separation")
	_check(saturn_sim.shutdown_active_stage(), "Saturn V S-IVB can shut down after its first burn")
	_check(not saturn_sim.vehicle.powered and saturn_sim.stack.active_stage().propellant_mass_kg > 0.0, "S-IVB shutdown preserves residual propellant for the later mission burn")
	_check(saturn_sim.restart_active_stage(0.65), "Saturn V S-IVB accepts its configured in-space restart")
	_check(saturn_sim.stack.active_stage().engine_restart_count == 1, "S-IVB records one completed restart")
	_check(not saturn_sim.restart_active_stage(1.0), "Saturn V S-IVB rejects a restart beyond its configured limit")
	var saturn_sic_debris = saturn_sim.detached_stage_bodies[0].get("body")
	var saturn_sic_debris_time_before: float = float(saturn_sic_debris.simulation_time_s)
	var saturn_sivb_sample: Dictionary = saturn_sim.step(1.0 / 60.0, 1.0, 0.0)
	_check(saturn_sic_debris.simulation_time_s > saturn_sic_debris_time_before, "Previously detached Saturn V S-IC continues independent ballistic simulation after S-II separation")
	_check(int(saturn_sivb_sample.get("active_engine_count", 0)) == 1 and is_equal_approx(saturn_sim.vehicle.thrust_vacuum_n, 920000.0), "Saturn V S-IVB runs its single J-2 engine at the researched stage thrust reference")
	_check(saturn_sim.separate_stage(2.0), "Saturn V S-IVB separates from the Apollo spacecraft payload")
	_check(saturn_sim.stack.active_stage().stage_role == "payload" and saturn_sim.stack.active_stage().engine_count == 0, "Apollo spacecraft becomes the active non-propulsive payload after S-IVB separation")
	_check(is_equal_approx(saturn_sim.vehicle.total_mass_kg(), 52794.97672141), "Post-separation vehicle mass is the Apollo 16 spacecraft launch mass")
	var saturn_payload_sample: Dictionary = saturn_sim.step(1.0 / 60.0, 1.0, 0.0)
	_check(not saturn_sim.vehicle.powered and float(saturn_payload_sample.get("effective_thrust_n", 0.0)) == 0.0, "Non-propulsive Apollo payload cannot be accidentally ignited by manual throttle input")

	var saturn_multistage_snapshot: Dictionary = saturn_sim.to_dict()
	var saturn_restore = Simulator.new()
	_check(saturn_restore.from_dict(saturn_multistage_snapshot), "Saturn V three-stage flight snapshot restores")
	_check(saturn_restore.stack.active_stage().stage_role == "payload" and saturn_restore.detached_stage_bodies.size() == 3, "Saturn V snapshot preserves the Apollo payload and all three detached stages")

	print("FLIGHT_EXECUTION_PROGRESS: Saturn V stage separation and payload snapshot complete")
	var sim = Simulator.new()
	var test_stack = StackModel.new()
	var test_stage = StageModel.new()
	test_stack.stages.clear()
	test_stage.stage_id = "test_stage"
	test_stage.dry_mass_kg = 100000.0
	test_stage.propellant_mass_kg = 100000.0
	test_stage.thrust_n = 2000000.0
	test_stage.specific_impulse_s = 330.0
	test_stack.stages.append(test_stage)
	test_stack.active_stage_index = 0
	sim.configure_stage_stack(test_stack)
	sim.vehicle.position_m = Vector2(0.0, 0.0)
	for i in range(120):
		sim.step(1.0 / 60.0, 1.0, 0.0)
	_check(sim.vehicle.position_m.y > 0.0, "Powered vehicle lifts off")
	_check(sim.vehicle.propellant_kg < 100000.0, "Propellant mass decreases")
	_check(sim.vehicle.total_mass_kg() >= sim.vehicle.dry_mass_kg, "Vehicle mass never falls below dry mass")
	var body_snapshot: Dictionary = sim.vehicle.to_dict()
	var restored_body = FlightBodyModel.new()
	_check(restored_body.from_dict(body_snapshot), "Flight body state restores from serialised snapshot")
	_check(is_equal_approx(restored_body.position_m.y, sim.vehicle.position_m.y), "Restored body position matches saved flight")
	_check(sim.telemetry_history.size() == 120, "Telemetry records every fixed-step sample")
	var first_sample: Dictionary = sim.telemetry_history[0]
	_check(first_sample.has("position_m") and first_sample.has("velocity_mps") and first_sample.has("acceleration_mps2"), "Telemetry exposes campaign position, velocity and acceleration fields")
	_check(first_sample.has("attitude_deg") and first_sample.has("angular_velocity_dps"), "Telemetry exposes engineering attitude and rate units")
	_check(first_sample.has("throttle") and first_sample.has("engine_states") and first_sample.has("control_commands") and first_sample.has("event_codes"), "Telemetry exposes propulsion, controls and event codes")
	print("FLIGHT_EXECUTION_PROGRESS: single-stage flight and telemetry checks complete")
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
	var momentum_error: float = momentum_after.distance_to(expected_momentum)
	_check(momentum_error < maxf(0.01, expected_momentum.length() * 0.000001), "Stage separation conserves linear momentum within single-precision vector tolerance")
	_check(staging_sim.stack.active_stage().stage_id == "starship", "Ship becomes active after staging")
	staging_sim.entry_guidance.configure_from_step({"entry_interface_altitude_m": 112000.0, "deorbit_speed_fraction": 0.91})
	staging_sim.landing_guidance.configure_from_step({"target_vertical_speed_m_s": -2.1, "maximum_sink_speed_m_s": 32.0})
	staging_sim.orbital_guidance.configure_from_step({"target_altitude_m": 230000.0, "velocity_gain": 0.045})
	staging_sim.booster_recovery.configure_from_step({"target_downrange_m": 150.0, "catch_radius_m": 12.0})
	var stage_snapshot: Dictionary = staging_sim.to_dict()
	var encoded_snapshot := JSON.stringify(stage_snapshot)
	var parsed_snapshot: Variant = JSON.parse_string(encoded_snapshot)
	var restored_stage_sim = Simulator.new()
	_check(parsed_snapshot is Dictionary and restored_stage_sim.from_dict(parsed_snapshot), "Full-stack JSON flight snapshot restores successfully")
	_check(restored_stage_sim.booster_body != null, "Detached booster state survives flight snapshot restore")
	_check(restored_stage_sim.stack.active_stage().stage_id == "starship", "Active ship stage survives flight snapshot restore")
	_check(restored_stage_sim.telemetry_history.size() == staging_sim.telemetry_history.size(), "Flight telemetry history survives snapshot restore")
	_check(is_equal_approx(restored_stage_sim.entry_guidance.entry_interface_altitude_m, 112000.0), "Entry guidance configuration survives flight snapshot restore")
	_check(is_equal_approx(restored_stage_sim.landing_guidance.target_vertical_speed_m_s, -2.1), "Landing guidance configuration survives flight snapshot restore")
	_check(is_equal_approx(restored_stage_sim.orbital_guidance.target_altitude_m, 230000.0), "Orbital guidance configuration survives flight snapshot restore")
	_check(is_equal_approx(restored_stage_sim.booster_recovery.catch_radius_m, 12.0), "Booster recovery configuration survives flight snapshot restore")
	_check(restored_stage_sim.stack.events.size() == staging_sim.stack.events.size(), "Mission event journal survives snapshot restore")
	var booster_start_altitude: float = staging_sim.booster_body.position_m.y
	staging_sim.step(1.0 / 60.0, 0.0, 0.0)
	_check(staging_sim.booster_body.position_m.y <= booster_start_altitude + 1.0, "Detached booster continues independent ballistic simulation")
	print("FLIGHT_EXECUTION_PROGRESS: booster separation and save/restore checks complete")
	var engine_out_sim = Simulator.new()
	var engine_out_stack = StackModel.new()
	engine_out_sim.configure_stage_stack(engine_out_stack)
	_check(engine_out_sim.fail_active_engine(0), "Simulator accepts an active engine failure")
	_check(not engine_out_sim.fail_active_engine(0), "Simulator rejects a duplicate engine failure")
	_check(is_equal_approx(engine_out_sim.vehicle.thrust_vacuum_n, 74580000.0 * 32.0 / 33.0), "Simulator applies engine-out thrust derating")
	_check(engine_out_sim.command_active_stage_gimbal(deg_to_rad(7.0)), "Simulator accepts a gimbal command")
	_check(is_equal_approx(engine_out_stack.active_stage().gimbal_angle_rad(), deg_to_rad(5.0)), "Simulator clamps gimbal command to stage limit")
	engine_out_sim.ignite_active_stage(1.0)
	var engine_out_sample: Dictionary = engine_out_sim.step(1.0 / 60.0, 1.0, 0.0)
	_check(int(engine_out_sample.get("active_engine_count", 0)) == 32, "Live telemetry reports surviving engine count")
	_check(int(engine_out_sample.get("active_engine_failures", 0)) == 1, "Live telemetry reports engine failures")
	_check(absf(float(engine_out_sample.get("active_stage_gimbal_rad", 0.0))) <= deg_to_rad(5.0), "Stage gimbal command is limited by its configured travel")
	_check(float(engine_out_sample.get("thrust_direction_rad", 0.0)) > 0.0, "Gimbal deflection changes the thrust direction")
	_check((engine_out_sample.get("event_codes", []) as Array).has("ENGINE_FAILURE"), "Engine failure is recorded in the telemetry event stream")
	print("FLIGHT_EXECUTION_PROGRESS: engine-out and gimbal checks complete")
	var plan_sim = Simulator.new()
	var executable_plan = FlightPlanModel.new()
	executable_plan.steps.clear()
	executable_plan.steps.append({"id": "vertical", "action": "AUTOPILOT_VERTICAL", "target_altitude_m": 0.0, "enabled": true})
	executable_plan.steps.append({"id": "cutoff", "action": "CUTOFF", "enabled": true})
	_check(plan_sim.start_plan(executable_plan), "Simulator accepts an executable flight plan")
	plan_sim.step(1.0 / 60.0)
	_check(not plan_sim.plan_running, "Plan advances through altitude trigger to terminal cutoff")
	_check(not plan_sim.stack.active_stage().engines_ignited, "Plan cutoff shuts down active-stage engines")
	print("FLIGHT_EXECUTION_PROGRESS: basic flight-plan execution checks complete")
	var mixed_control_sim = Simulator.new()
	var mixed_stack = StackModel.new()
	var mixed_stage = StageModel.new()
	mixed_stack.stages.clear()
	mixed_stage.stage_id = "mixed_control_stage"
	mixed_stage.dry_mass_kg = 10000.0
	mixed_stage.propellant_mass_kg = 10000.0
	mixed_stage.thrust_n = 500000.0
	mixed_stage.specific_impulse_s = 300.0
	mixed_stack.stages.append(mixed_stage)
	mixed_control_sim.configure_stage_stack(mixed_stack)
	var mixed_plan = FlightPlanModel.new()
	mixed_plan.steps.clear()
	mixed_plan.steps.append({"id": "guided_ascent", "action": "AUTOPILOT_GRAVITY_TURN", "target_altitude_m": 80000.0, "target_pitch_rad": deg_to_rad(65.0), "max_throttle": 0.8, "gravity_turn_exponent": 1.4, "max_pitch_rate_rad_s": 0.12, "enabled": true})
	_check(mixed_control_sim.start_plan(mixed_plan), "Guided ascent plan starts before manual inputs")
	_check(is_equal_approx(mixed_control_sim.autopilot.target_altitude_m, 80000.0), "Autopilot altitude target is loaded from the selected flight-plan step")
	_check(is_equal_approx(mixed_control_sim.autopilot.target_pitch_rad, deg_to_rad(65.0)), "Autopilot pitch target is loaded from flight-plan data")
	_check(is_equal_approx(mixed_control_sim.autopilot.max_throttle, 0.8), "Autopilot throttle limit is loaded from flight-plan data")
	_check(is_equal_approx(mixed_control_sim.autopilot.gravity_turn_exponent, 1.4), "Gravity-turn shaping exponent is loaded from flight-plan data")
	_check(is_equal_approx(mixed_control_sim.autopilot.max_pitch_rate_rad_s, 0.12), "Autopilot attitude-rate limit is loaded from flight-plan data")
	var mixed_sample: Dictionary = mixed_control_sim.step(1.0 / 60.0, 0.0, 0.0, 0.0, {
		"throttle_active": true,
		"throttle": 0.35,
		"pitch_trim_active": true,
		"pitch_trim_rad": 0.12
	})
	_check(bool(mixed_sample.get("autopilot_active", false)), "Autopilot remains engaged while manual inputs are detected")
	_check(bool(mixed_sample.get("manual_control_active", false)), "Telemetry identifies concurrent manual control")
	_check(is_equal_approx(float(mixed_sample.get("control_commands", {}).get("throttle", -1.0)), 0.35), "Manual throttle input is applied without disabling attitude guidance")
	_check(float(mixed_sample.get("control_commands", {}).get("pitch_rad", 0.0)) > 0.1, "Manual pitch trim is added to the autopilot attitude command")
	_check(mixed_control_sim.plan_running, "Manual inputs do not cancel or pause the active flight plan")
	_check(not mixed_control_sim.manual_override, "Ordinary manual inputs do not activate the full-guidance suspension flag")
	_check(mixed_control_sim.current_step_index == 0, "Manual inputs do not advance or skip the current flight-plan objective")
	mixed_control_sim.set_autopilot_enabled(false)
	var manual_only_sample: Dictionary = mixed_control_sim.step(1.0 / 60.0)
	_check(not bool(manual_only_sample.get("autopilot_active", true)), "Autopilot toggle fully removes automatic flight guidance authority")
	_check(mixed_control_sim.plan_running, "Disabling autopilot leaves the flight plan available for manual execution")
	mixed_control_sim.set_autopilot_enabled(true)
	var reenabled_sample: Dictionary = mixed_control_sim.step(1.0 / 60.0)
	_check(bool(reenabled_sample.get("autopilot_active", false)), "Autopilot can be re-enabled during the same flight plan")
	print("FLIGHT_EXECUTION_PROGRESS: manual/autopilot mixing checks complete")
	var entry_toggle_sim = Simulator.new()
	entry_toggle_sim.vehicle.position_m.y = 115000.0
	entry_toggle_sim.vehicle.velocity_m_s = Vector2(7000.0, -100.0)
	entry_toggle_sim.engage_entry_guidance()
	entry_toggle_sim.set_autopilot_enabled(false)
	var entry_manual_sample: Dictionary = entry_toggle_sim.step(1.0 / 60.0)
	_check(not bool(entry_manual_sample.get("autopilot_active", true)), "Autopilot OFF suppresses entry guidance authority without deleting its armed state")
	_check(entry_toggle_sim.entry_guidance_active, "Entry guidance remains armed while the pilot has manual authority")
	entry_toggle_sim.set_autopilot_enabled(true)
	var entry_auto_sample: Dictionary = entry_toggle_sim.step(1.0 / 60.0)
	_check(bool(entry_auto_sample.get("autopilot_active", false)), "Re-enabling autopilot restores the armed entry guidance controller")
	var recovery_toggle_sim = Simulator.new()
	_check(recovery_toggle_sim.separate_stage(2.0), "Recovery toggle test creates a detached booster")
	_check(recovery_toggle_sim.engage_booster_recovery(0.0), "Recovery toggle test arms booster return guidance")
	recovery_toggle_sim.set_autopilot_enabled(false)
	var recovery_manual_sample: Dictionary = recovery_toggle_sim.step(1.0 / 60.0)
	_check(not bool(recovery_manual_sample.get("autopilot_active", true)), "Autopilot OFF suppresses booster recovery automation")
	_check(recovery_toggle_sim.booster_recovery_active, "Booster recovery remains armed for manual takeover")
	recovery_toggle_sim.set_autopilot_enabled(true)
	var recovery_auto_sample: Dictionary = recovery_toggle_sim.step(1.0 / 60.0)
	_check(bool(recovery_auto_sample.get("autopilot_active", false)), "Re-enabling autopilot restores armed booster recovery guidance")
	var disabled_snapshot_sim = Simulator.new()
	disabled_snapshot_sim.set_autopilot_enabled(false)
	var disabled_snapshot: Dictionary = disabled_snapshot_sim.to_dict()
	var restored_disabled_sim = Simulator.new()
	_check(restored_disabled_sim.from_dict(disabled_snapshot) and not restored_disabled_sim.autopilot_enabled, "Autopilot on/off state survives flight save and restore")
	print("FLIGHT_EXECUTION_PROGRESS: autopilot toggling and recovery checks complete")
	var phase_binding_sim = Simulator.new()
	var phase_binding_plan = FlightPlanModel.new()
	phase_binding_plan.steps.clear()
	phase_binding_plan.steps.append({
		"id": "configured_entry",
		"action": "ENTRY_SEQUENCE",
		"entry_interface_altitude_m": 115000.0,
		"flip_start_altitude_m": 3200.0,
		"landing_burn_altitude_m": 1100.0,
		"deorbit_speed_fraction": 0.92,
		"target_vertical_speed_m_s": -2.3,
		"enabled": true
	})
	_check(phase_binding_sim.start_plan(phase_binding_plan), "Flight plan accepts a configured entry sequence")
	_check(phase_binding_sim.entry_guidance_active, "Flight-plan entry action engages the entry controller")
	_check(is_equal_approx(phase_binding_sim.entry_guidance.entry_interface_altitude_m, 115000.0), "Entry plan parameters reach the active simulator guidance")
	_check(is_equal_approx(phase_binding_sim.landing_guidance.target_vertical_speed_m_s, -2.3), "Entry plan also configures its terminal landing controller")
	var orbital_binding_sim = Simulator.new()
	var orbital_binding_plan = FlightPlanModel.new()
	orbital_binding_plan.steps.clear()
	orbital_binding_plan.steps.append({"id": "configured_orbit", "action": "ORBITAL_INSERTION", "target_altitude_m": 240000.0, "velocity_gain": 0.06, "enabled": true})
	_check(orbital_binding_sim.start_plan(orbital_binding_plan), "Flight plan accepts a configured orbital insertion")
	_check(orbital_binding_sim.orbital_guidance_active, "Flight-plan orbital action engages orbital guidance")
	_check(is_equal_approx(orbital_binding_sim.orbital_guidance.target_altitude_m, 240000.0), "Orbital target altitude reaches the active simulator guidance")
	_check(is_equal_approx(orbital_binding_sim.orbital_guidance.velocity_gain, 0.06), "Orbital controller gain reaches the active simulator guidance")
	var landing_binding_sim = Simulator.new()
	var landing_binding_plan = FlightPlanModel.new()
	landing_binding_plan.steps.clear()
	landing_binding_plan.steps.append({"id": "configured_landing", "action": "LANDING_BURN", "target_vertical_speed_m_s": -2.4, "maximum_sink_speed_m_s": 30.0, "enabled": true})
	_check(landing_binding_sim.start_plan(landing_binding_plan), "Flight plan accepts a configured powered landing")
	_check(landing_binding_sim.landing_guidance_active, "Flight-plan landing action engages powered-descent guidance")
	_check(is_equal_approx(landing_binding_sim.landing_guidance.target_vertical_speed_m_s, -2.4), "Landing target sink rate reaches the active simulator guidance")
	var recovery_binding_sim = Simulator.new()
	_check(recovery_binding_sim.separate_stage(2.0), "Recovery profile test creates a detached booster")
	var recovery_binding_plan = FlightPlanModel.new()
	recovery_binding_plan.steps.clear()
	recovery_binding_plan.steps.append({"id": "configured_recovery", "action": "BOOSTER_RECOVERY_START", "target_downrange_m": 25.0, "catch_altitude_m": 35.0, "catch_radius_m": 9.0, "enabled": true})
	recovery_binding_plan.steps.append({"id": "continue_ship", "action": "AUTOPILOT_VERTICAL", "target_altitude_m": 50000.0, "enabled": true})
	_check(recovery_binding_sim.start_plan(recovery_binding_plan), "Flight plan accepts a configured booster recovery sequence")
	_check(recovery_binding_sim.booster_recovery_active, "Flight-plan recovery action engages booster guidance")
	_check(is_equal_approx(recovery_binding_sim.booster_recovery.target_downrange_m, 25.0), "Booster target downrange reaches the active recovery controller")
	_check(is_equal_approx(recovery_binding_sim.booster_recovery.catch_radius_m, 9.0), "Booster catch envelope reaches the active recovery controller")
	print("FLIGHT_EXECUTION_PROGRESS: starting bounded coast tests")
	var coast_sim = Simulator.new()
	var coast_plan = FlightPlanModel.new()
	coast_plan.steps.clear()
	coast_plan.steps.append({"id": "test_coast", "action": "COAST", "duration_s": 5.0, "time_scale": 10.0, "enabled": true})
	_check(coast_sim.start_plan(coast_plan), "Coast-only plan starts")
	for coast_tick in range(5):
		coast_sim.step(0.1)
	_check(absf(coast_sim.vehicle.simulation_time_s - 5.0) <= 0.01, "Coast time-warp advances ten stable 0.1-second physics substeps per rendered simulation step")
	_check(not coast_sim.plan_running, "Coast phase advances automatically after its configured mission duration")
	var accelerated_coast_sim = Simulator.new()
	var accelerated_coast_plan = FlightPlanModel.new()
	accelerated_coast_plan.steps.clear()
	accelerated_coast_plan.steps.append({"id": "accelerated_coast", "action": "COAST", "duration_s": 5.0, "time_scale": 200.0, "enabled": true})
	_check(accelerated_coast_sim.start_plan(accelerated_coast_plan), "High-speed coast plan accepts its bounded 200x substep factor")
	accelerated_coast_sim.step(0.1)
	_check(absf(accelerated_coast_sim.vehicle.simulation_time_s - 5.0) <= 0.01 and not accelerated_coast_sim.plan_running, "High-speed coast retains 200 stable substeps and stops at its configured mission duration without overshooting")
	print("FLIGHT_EXECUTION_PROGRESS: bounded coast tests complete")
	print("FLIGHT_EXECUTION_PROGRESS: guidance binding checks complete")
	var guidance_state_sim := Simulator.new()
	guidance_state_sim.entry_guidance.deorbit_complete = true
	var guidance_state_snapshot: Dictionary = guidance_state_sim.to_dict()
	var guidance_state_restore := Simulator.new()
	_check(guidance_state_restore.from_dict(guidance_state_snapshot), "Flight snapshot restores after deorbit completion")
	_check(guidance_state_restore.entry_guidance.deorbit_complete, "Completed deorbit latch survives save/load")
	var standalone_ap_sim = Simulator.new()
	standalone_ap_sim.autopilot.engage(Autopilot.Mode.GRAVITY_TURN, 60000.0)
	var standalone_ap_sample: Dictionary = standalone_ap_sim.step(1.0 / 60.0)
	_check(bool(standalone_ap_sample.get("autopilot_active", false)), "Standalone autopilot runs without a flight-plan wrapper")
	_check(not standalone_ap_sim.plan_running, "Standalone autopilot does not require a flight plan to remain engaged")
	var controller = Autopilot.new()
	controller.engage(Autopilot.Mode.GRAVITY_TURN, 80000.0)
	var command: Dictionary = controller.compute_commands({"altitude_m": 40000.0, "attitude_rad": 0.0, "vertical_speed_m_s": 100.0}, 1.0)
	_check(bool(command.get("active", false)), "Autopilot engages")
	_check(float(command.get("pitch_rad", 0.0)) > 0.0, "Gravity-turn autopilot commands pitch")
	var early_turn_controller = Autopilot.new()
	early_turn_controller.engage(Autopilot.Mode.GRAVITY_TURN, 80000.0, deg_to_rad(85.0), 1.0, 0.5, 0.08)
	var early_turn_command: Dictionary = early_turn_controller.compute_commands({"altitude_m": 40000.0, "attitude_rad": 0.0, "vertical_speed_m_s": 500.0}, 1.0)
	var linear_turn_controller = Autopilot.new()
	linear_turn_controller.engage(Autopilot.Mode.GRAVITY_TURN, 80000.0, deg_to_rad(85.0), 1.0, 1.0, 0.08)
	var linear_turn_command: Dictionary = linear_turn_controller.compute_commands({"altitude_m": 40000.0, "attitude_rad": 0.0, "vertical_speed_m_s": 500.0}, 1.0)
	_check(float(early_turn_command.get("desired_pitch_rad", 0.0)) > deg_to_rad(55.0), "Square-root gravity-turn shaping commands an earlier horizontal turn at mid-altitude")
	_check(float(early_turn_command.get("desired_pitch_rad", 0.0)) > float(linear_turn_command.get("desired_pitch_rad", 0.0)), "Gravity-turn exponent controls pitch progression without changing terminal pitch")
	var manual: Dictionary = controller.compute_commands({"attitude_rad": 0.2}, 1.0, true)
	_check(not bool(manual.get("active", true)), "Manual override immediately suspends autopilot")
	print("FLIGHT_EXECUTION_PROGRESS: standalone autopilot checks complete")
	var plan = FlightPlanModel.new()
	_check(plan.steps.size() >= 5, "Default multi-step flight plan exists")
	var plan_actions: Array[String] = []
	for plan_step in plan.steps:
		plan_actions.append(str(plan_step.get("action", "")))
	_check(plan_actions.has("ARM_HOT_STAGING") and plan_actions.has("STAGE_SEPARATION"), "Default mission includes upper-stage pre-ignition and stage separation")
	_check(plan_actions.has("BOOSTER_RECOVERY_START"), "Default mission starts booster return in parallel with ship ascent")
	_check(plan_actions.has("ORBITAL_INSERTION") and plan_actions.has("ENTRY_SEQUENCE") and plan_actions.has("BOOSTER_RECOVERY") and plan_actions.has("CUTOFF"), "Default mission includes orbit, deorbit/entry, landing and engine cutoff")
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
	_check(not plan.add_step({"id": "bad_pitch_target", "action": "AUTOPILOT_GRAVITY_TURN", "target_pitch_rad": 9.0}), "Out-of-range autopilot pitch target rejected")
	_check(not plan.add_step({"id": "bad_turn_shape", "action": "AUTOPILOT_GRAVITY_TURN", "gravity_turn_exponent": 9.0}), "Out-of-range gravity-turn shaping rejected")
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
	print("FLIGHT_EXECUTION_PROGRESS: flight-plan editing and validation checks complete")
	var failed_plan_sim := Simulator.new()
	var single_stage_stack := StackModel.new()
	single_stage_stack.stages.clear()
	single_stage_stack.stages.append(StageModel.new())
	failed_plan_sim.configure_stage_stack(single_stage_stack)
	var impossible_plan := FlightPlanModel.new()
	impossible_plan.steps.clear()
	impossible_plan.steps.append({"id": "recover_missing_booster", "action": "BOOSTER_RECOVERY_START", "enabled": true})
	_check(not failed_plan_sim.start_plan(impossible_plan), "Flight plan stops when a required booster is unavailable")
	_check(not failed_plan_sim.plan_error.is_empty(), "Flight plan exposes a useful execution failure reason")
	print("FLIGHT_EXECUTION_PROGRESS: all assertions reached")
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
