extends SceneTree

const VehicleScene = preload("res://scenes/flight_vehicle.tscn")
const FlightModel = preload("res://scripts/flight_model.gd")

func _initialize() -> void:
	call_deferred("_run_tests")

func _run_tests() -> void:
	var vehicle := VehicleScene.instantiate() as FlightVehicle
	root.add_child(vehicle)
	await process_frame
	await physics_frame
	_expect(vehicle.engine_running.size() == 6, "Ship model must retain all six independently controllable engines.")
	_expect(vehicle.engine_is_vacuum.size() == 6, "All engines must retain their sea-level or vacuum classification.")
	_expect(vehicle.get_node_or_null("LandingLeg") == null, "Starship must not use generic deployable landing legs.")
	_expect(vehicle.plume_nodes.size() == 6, "Each engine must have its own plume mesh.")
	_expect(vehicle.rcs_plume_nodes.size() == 4, "The two aft flap hinge assemblies should expose four RCS outlet plumes.")
	vehicle.pitch_command = 0.5
	vehicle.dynamic_pressure_pa = 0.0
	vehicle._apply_attitude_stability(0.016,vehicle.config.get("attitude_control",{}))
	_expect(vehicle.rcs_active, "V3 RCS attitude authority should be available at low dynamic pressure.")
	vehicle.dynamic_pressure_pa = 3000.0
	vehicle._apply_attitude_stability(0.016,vehicle.config.get("attitude_control",{}))
	_expect(not vehicle.rcs_active, "RCS authority should yield to aerodynamic control as dynamic pressure rises.")
	var vehicle_collision := vehicle.get_node("CollisionShape3D") as CollisionShape3D
	_expect(is_equal_approx((vehicle_collision.shape as CapsuleShape3D).height,52.1), "Collision height must match the 52.1 m public V3 envelope.")
	_expect(is_equal_approx(vehicle_collision.position.y,3.55), "Collision capsule must be vertically aligned to the nose/body mesh envelope.")
	var left_pin_shape := vehicle.get_node("CatchPinCollisionLeft") as CollisionShape3D
	var right_pin_shape := vehicle.get_node("CatchPinCollisionRight") as CollisionShape3D
	_expect(left_pin_shape != null and right_pin_shape != null, "Both Starship catch pins must have physical collision shapes.")
	_expect(is_equal_approx((left_pin_shape.shape as SphereShape3D).radius,0.20), "Catch-pin collision proxy must protrude beyond the 9 m hull.")
	_expect(is_equal_approx(vehicle.flap_pivots[0].position.y,23.45), "Forward flap hinge must sit high on the nosecone.")
	_expect(is_equal_approx(vehicle.flap_pivots[2].position.y,-7.5), "Aft flap hinge must sit around the aft 15 m-above-skirt region.")
	_expect(vehicle.plume_nodes[0].get_parent() == vehicle.nozzle_nodes[0], "Each plume must be attached to its own gimballed nozzle.")
	_expect(is_equal_approx(vehicle.mass,570000.0), "Initial test mass should be 570 tonnes.")
	vehicle.start_automated_test_flight()
	_expect(vehicle.control_mode == "AUTOPILOT", "Auto flight must engage autopilot.")
	_expect(vehicle.autopilot_phase == "ASCENT", "Auto flight begins in ascent.")
	_expect(is_equal_approx(vehicle.global_position.x,-120.0) and vehicle.get_altitude_m() < 1.0, "Autopilot must begin on the offset ground launch pad, not in mid-air.")
	_expect(vehicle.get_running_engine_count() == 3, "6 km autopilot ascent must use only three sea-level Raptors.")
	_expect(not vehicle.engine_running[3] and not vehicle.engine_running[4] and not vehicle.engine_running[5], "Vacuum Raptors must remain installed but excluded from the automated test roster.")
	_expect(not vehicle.set_engine_running(3,true) and not vehicle.engine_running[3], "Manual engine override must not add a vacuum engine to an active autopilot flight.")
	vehicle.set_control_mode("MANUAL")
	vehicle.set_control_mode("AUTOPILOT")
	_expect(vehicle.control_mode == "AUTOPILOT" and vehicle.autopilot_phase == "ASCENT", "Autopilot should resume the existing flight phase after a temporary manual override.")
	vehicle.set_attitude_commands(0.25,-0.35,0.45)
	_expect(vehicle.control_mode == "AUTOPILOT", "Pilot axis input must not disengage autopilot.")
	_expect(is_equal_approx(vehicle.pilot_pitch_input,0.25) and is_equal_approx(vehicle.pilot_yaw_input,-0.35) and is_equal_approx(vehicle.pilot_roll_input,0.45), "All three pilot attitude axes should be accepted in autopilot.")
	_expect(is_equal_approx(vehicle.autopilot_target_altitude_m,6000.0), "Auto flight target must be 6 km.")
	vehicle.dry_mass_kg = 120000.0
	vehicle.propellant_remaining_kg = 230000.0
	vehicle.mass = 350000.0
	vehicle.global_position.y = 4825.0
	vehicle.linear_velocity = Vector3.ZERO
	vehicle._update_automated_flight(0.02,9.81,2250000.0)
	_expect(vehicle.autopilot_phase == "ASCENT_ENGINE_OUT", "A controlled engine-out should occur near 4.8 km only when two engines can still climb.")
	_expect(vehicle.engine_out_triggered and vehicle.get_running_engine_count() == 2, "Engine-out should shut down exactly one sea-level Raptor.")
	_expect(vehicle.last_flight_event == "ENGINE_OUT" and vehicle.flight_event_sequence == 1, "Engine-out should emit a diagnostic event.")
	_expect(vehicle.throttle_command > 0.0 and vehicle.throttle_command <= 1.0, "Two-engine ascent guidance should continue commanding a climb.")
	vehicle.global_position.y = 6025.0
	vehicle.linear_velocity = Vector3(0.0,80.0,0.0)
	vehicle._update_automated_flight(0.02,9.81,2250000.0)
	_expect(vehicle.autopilot_phase == "BELLYFLOP", "At 6 km the autopilot should cut engines and enter belly-flop.")
	_expect(vehicle.get_running_engine_count() == 0, "Engines should be cut during the unpowered belly-flop.")
	vehicle.pitch_command = 0.5
	vehicle._apply_flap_aerodynamics(Vector3.DOWN,5000.0,34.0)
	_expect(vehicle.current_flap_deflections.size() == 4 and absf(vehicle.current_flap_deflections[0]) > 0.01, "All four flaps should receive physical, dynamic-pressure-driven deflection during atmospheric flight.")
	vehicle.global_position.y = 1225.0
	vehicle.linear_velocity = Vector3(0.0,-60.0,0.0)
	vehicle._update_automated_flight(0.02,9.81,2250000.0)
	_expect(vehicle.autopilot_phase == "FLIP", "Low-altitude guidance should begin the flip.")
	_expect(vehicle.get_running_engine_count() == 2, "The failed sea-level Raptor must remain shut down for the landing burn.")
	vehicle.global_basis = Basis.IDENTITY
	vehicle._update_automated_flight(0.02,9.81,2250000.0)
	_expect(vehicle.autopilot_phase == "LANDING", "Upright attitude should transition into powered landing.")
	_expect(vehicle.throttle_command > 0.0, "Landing guidance should command powered descent.")
	_expect(vehicle.propellant_remaining_kg / vehicle.initial_propellant_kg > 0.15, "Landing test must retain at least the 15% emergency fuel floor.")
	vehicle.global_position = Vector3(0.0,58.0,0.0)
	vehicle.linear_velocity = Vector3(0.0,-0.5,0.0)
	vehicle.catch_arms_ready = false
	vehicle._update_autopilot_touchdown()
	_expect(vehicle.autopilot_phase != "CAUGHT", "Ship must not be captured while the chopsticks are open.")
	var left_arm := Node3D.new()
	left_arm.name = "ChopstickArmLeft"
	left_arm.position = Vector3(-4.74,75.0,0.0)
	root.add_child(left_arm)
	var left_pad := StaticBody3D.new()
	left_pad.name = "CatchPadContactBody"
	var left_shape := CollisionShape3D.new()
	var pad_shape := BoxShape3D.new()
	pad_shape.size = Vector3(1.2,1.6,2.0)
	left_shape.shape = pad_shape
	left_pad.add_child(left_shape)
	left_arm.add_child(left_pad)
	var right_arm := Node3D.new()
	right_arm.name = "ChopstickArmRight"
	right_arm.position = Vector3(4.74,75.0,0.0)
	root.add_child(right_arm)
	var right_pad := StaticBody3D.new()
	right_pad.name = "CatchPadContactBody"
	var right_shape := CollisionShape3D.new()
	var right_pad_shape := BoxShape3D.new()
	right_pad_shape.size = Vector3(1.2,1.6,2.0)
	right_shape.shape = right_pad_shape
	right_pad.add_child(right_shape)
	right_arm.add_child(right_pad)
	await physics_frame
	await physics_frame
	_expect(vehicle.catch_contact_sample_sequence > 0 and vehicle.catch_load_peak_total_n > 0.0, "The physics solver should record non-zero left/right pin contact impulses before latching.")
	_expect(vehicle.catch_load_history.size() <= 120, "Catch load history must remain bounded for mobile memory use.")
	var position_before_latch := vehicle.global_position
	vehicle.catch_arms_ready = true
	vehicle._update_autopilot_touchdown()
	_expect(is_instance_valid(vehicle.left_pin_contact_body) and is_instance_valid(vehicle.right_pin_contact_body), "Both pin sensors must detect their corresponding physical chopstick pads.")
	_expect(vehicle.global_position.is_equal_approx(position_before_latch), "Physical capture must not teleport the Ship to a nominal catch transform.")
	_expect(vehicle.catch_latched and vehicle.catch_latch_joints.size() == 2, "Both pin contacts must create two physical tower-supported latch joints.")
	_expect(not vehicle.freeze, "A captured vehicle must remain a dynamic rigid body constrained by the catch joints.")
	_expect(vehicle.autopilot_phase == "CAUGHT", "Both real catch-pin contacts must be present before capture.")
	_expect(vehicle.touchdown_detected, "Catch flag should be set.")
	var caught_world_state: Dictionary = vehicle.get_persistent_state()
	_expect(bool(caught_world_state.get("catch_latched",false)), "World snapshot should record that a physical catch latch exists.")
	_expect(float(caught_world_state.get("catch_load_peak_total_n",0.0)) > 0.0, "World snapshot should retain measured catch-contact load peaks.")
	vehicle.apply_persistent_state(caught_world_state)
	_expect(vehicle.autopilot_phase == "CAUGHT" and vehicle.catch_restore_pending and not vehicle.catch_latched and vehicle.freeze, "Loading a caught World should hold the vehicle safely until physical tower contacts are rebound.")
	await physics_frame
	await physics_frame
	vehicle._update_autopilot_touchdown()
	_expect(vehicle.catch_latched and not vehicle.catch_restore_pending and vehicle.catch_latch_joints.size() == 2 and not vehicle.freeze, "A restored caught vehicle should recreate both physical catch constraints from the pad contacts before resuming dynamic simulation.")
	vehicle.set_atmosphere_settings({"sea_level_density_kg_m3":1.5,"scale_height_m":9000.0,"gravity_m_s2":8.5,"wind_speed_m_s":12.0,"wind_direction_degrees":180.0})
	_expect(is_equal_approx(float(vehicle.atmosphere_settings.sea_level_density_kg_m3),1.5),"Density setting should apply.")
	_expect(is_equal_approx(float(vehicle.atmosphere_settings.wind_speed_m_s),12.0),"Wind setting should apply.")
	vehicle.reset_flight_test()
	_expect(vehicle.autopilot_phase == "IDLE","Reset should clear autopilot.")
	_expect(not vehicle.catch_latched and vehicle.catch_latch_joints.is_empty(), "Reset should release both physical catch joints.")
	vehicle.set_control_mode("AUTOPILOT")
	vehicle.set_throttle(0.45)
	vehicle._update_automated_flight(0.02,9.81,2250000.0)
	_expect(vehicle.pilot_throttle_override,"Pilot throttle input must latch an override while autopilot remains engaged.")
	_expect(is_equal_approx(vehicle.throttle_command,0.45),"Pilot throttle override must be applied after guidance computes its command.")
	vehicle.clear_throttle_override()
	_expect(not vehicle.pilot_throttle_override,"Pilot can hand throttle authority back to autopilot.")
	vehicle.reset_flight_test()
	vehicle.freeze = true
	vehicle.global_position = Vector3(15.0,325.0,-8.0)
	vehicle.linear_velocity = Vector3(4.0,12.0,-2.0)
	vehicle.set_throttle(0.0)
	var saved_vehicle_state := vehicle.get_persistent_state()
	var restored_vehicle := VehicleScene.instantiate() as FlightVehicle
	root.add_child(restored_vehicle)
	await process_frame
	restored_vehicle.apply_persistent_state(saved_vehicle_state)
	_expect(restored_vehicle.global_position.distance_to(vehicle.global_position) < 0.01,"Vehicle World snapshot must restore position.")
	_expect(restored_vehicle.linear_velocity.distance_to(vehicle.linear_velocity) < 0.01,"Vehicle World snapshot must restore velocity.")
	_expect(is_equal_approx(restored_vehicle.propellant_remaining_kg,vehicle.propellant_remaining_kg),"Vehicle World snapshot must restore propellant mass.")
	restored_vehicle.queue_free()
	vehicle.freeze = false
	vehicle.reset_flight_test()

	var orbital_vehicle := VehicleScene.instantiate() as FlightVehicle
	root.add_child(orbital_vehicle)
	await process_frame
	orbital_vehicle.start_planned_flight({"type":"ORBITAL","target_altitude_m":150000.0,"inclination_degrees":28.5})
	_expect(orbital_vehicle.flight_plan_type == "ORBITAL","Flight planner must select the orbital flight path.")
	_expect(is_equal_approx(orbital_vehicle.autopilot_target_altitude_m,150000.0),"Orbital flight plan must retain its selected target altitude.")
	_expect(is_equal_approx(orbital_vehicle.initial_propellant_kg,1200000.0),"Orbital test must use the public-reference 1,200 t propellant capacity assumption.")
	_expect(orbital_vehicle.get_running_engine_count() == 6,"Experimental orbital test starts the six-engine ship propulsion roster.")
	_expect(orbital_vehicle.get_altitude_m() < 1.0,"Earth-centred orbital coordinates must place the launch vehicle on the surface.")
	_expect(is_equal_approx(orbital_vehicle._orbital_tangent(Vector3.UP).length(),1.0),"Orbital guidance must generate a normalized tangential heading.")
	_expect(orbital_vehicle._orbital_target_basis().y.angle_to(Vector3.UP) < deg_to_rad(1.0),"Orbital launch attitude begins aligned with local radial-up.")
	var orbital_tangent := orbital_vehicle._orbital_tangent(Vector3.UP)
	orbital_vehicle.global_position = Vector3(0.0,150025.0,0.0)
	orbital_vehicle.orbital_target_speed_m_s = sqrt(3.986004418e14/(6371000.0+150025.0))
	orbital_vehicle.linear_velocity = orbital_tangent*orbital_vehicle.orbital_target_speed_m_s
	orbital_vehicle.autopilot_phase = "ORBITAL_INSERTION"
	orbital_vehicle._update_orbital_flight(0.02,9.4,2250000.0)
	_expect(orbital_vehicle.autopilot_phase == "ORBITAL_COAST","Reaching circular velocity inside the radial-speed gate must complete orbital insertion.")
	_expect(orbital_vehicle.orbital_period_s > 5000.0 and orbital_vehicle.orbital_period_s < 7000.0,"A 150 km orbit should produce a period near 90 minutes.")
	orbital_vehicle._update_orbital_flight(orbital_vehicle.orbital_period_s+1.0,9.4,2250000.0)
	_expect(orbital_vehicle.autopilot_phase == "ORBIT_COMPLETE","One complete orbital period must raise the full-orbit event.")
	orbital_vehicle.request_reentry()
	_expect(orbital_vehicle.autopilot_phase == "REENTRY","A completed orbital plan must accept a re-entry request.")
	orbital_vehicle.queue_free()
	_expect(is_equal_approx(vehicle.propellant_remaining_kg,450000.0),"Reset should restore the 450 tonne propellant load.")
	vehicle.set_control_mode("AUTOPILOT")
	_expect(vehicle.autopilot_phase == "ASCENT" and vehicle.get_running_engine_count() == 3, "Selecting Autopilot from standby should start the complete flight sequence with sea-level engines only.")
	vehicle.reset_flight_test()

	# Deterministic 1D ascent integration exercises the actual guidance and propellant budget together.
	var ascent_sim := VehicleScene.instantiate() as FlightVehicle
	root.add_child(ascent_sim)
	await process_frame
	ascent_sim.start_automated_test_flight()
	var sim_altitude := 0.0
	var sim_vertical_speed := 0.0
	var engine_out_seen := false
	var sim_dt := 1.0 / 60.0
	for frame in range(30000):
		ascent_sim.global_position.y = 25.0 + sim_altitude
		ascent_sim.linear_velocity = Vector3(0.0,sim_vertical_speed,0.0)
		ascent_sim._update_automated_flight(sim_dt,9.81,2250000.0)
		if ascent_sim.engine_out_triggered and not engine_out_seen:
			engine_out_seen = true
			_expect(ascent_sim.get_running_engine_count() == 2, "Engine-out state expected two active sea-level Raptors; phase=%s count=%d index=%d states=%s" % [ascent_sim.autopilot_phase,ascent_sim.get_running_engine_count(),ascent_sim.engine_out_index,str(ascent_sim.engine_running)])
		if ascent_sim.autopilot_phase == "BELLYFLOP":
			break
		var thrust_n := float(ascent_sim.get_running_engine_count()) * 2250000.0 * ascent_sim.throttle_command
		var flow_kg_s := FlightModel.mass_flow_rate(thrust_n,float(ascent_sim.config.get("specific_impulse_s",330.0)))
		ascent_sim.propellant_remaining_kg = maxf(ascent_sim.propellant_remaining_kg - flow_kg_s * sim_dt,0.0)
		ascent_sim.mass = ascent_sim.dry_mass_kg + ascent_sim.propellant_remaining_kg
		var vertical_accel := thrust_n / maxf(ascent_sim.mass,0.001) - 9.81
		sim_vertical_speed += vertical_accel * sim_dt
		sim_altitude += sim_vertical_speed * sim_dt
	_expect(engine_out_seen, "The integrated 6 km ascent should exercise the conditional Raptor engine-out.")
	_expect(ascent_sim.autopilot_phase == "BELLYFLOP" and sim_altitude >= 5900.0, "The two-engine vehicle should still reach the 6 km cutoff.")
	_expect(ascent_sim.propellant_remaining_kg / ascent_sim.initial_propellant_kg >= 0.15, "The integrated ascent must preserve at least the 15% landing fuel floor.")
	ascent_sim.queue_free()
	if failures.is_empty():
		print("PASS: solo Starship 6 km sea-level-Raptor ascent/belly-flop/flip/Mechazilla catch phase logic, pilot input in autopilot, fuel calibration and atmosphere.")
		quit(0)
	else:
		for failure in failures: push_error(failure)
		quit(1)

var failures: Array[String] = []
func _expect(condition: bool,message: String) -> void:
	if not condition: failures.append(message)
