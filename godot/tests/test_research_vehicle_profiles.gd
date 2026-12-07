extends SceneTree

const VehicleScene = preload("res://scenes/flight_vehicle.tscn")
const ResearchCatalog = preload("res://scripts/research_vehicle_catalog.gd")
const HistoricalFlightCatalog = preload("res://scripts/historical_flight_catalog.gd")


func _initialize() -> void:
	call_deferred("_run_tests")


func _run_tests() -> void:
	var profiles := ResearchCatalog.get_profiles()
	_expect(profiles.size() >= 8,"Runtime research catalogue should expose V1, V2, V3 and five high-altitude Ship prototypes.")
	var v1 := ResearchCatalog.get_profile("v1_ship")
	var v2 := ResearchCatalog.get_profile("v2_ship")
	var v3 := ResearchCatalog.get_profile("v3_ship")
	var sn8 := ResearchCatalog.get_profile("sn8")
	var sn15 := ResearchCatalog.get_profile("sn15")
	_expect(is_equal_approx(float(v1.get("height_m",0.0)),50.3),"V1 reconstructed overall height should be 50.3 m.")
	_expect(is_equal_approx(float(v2.get("height_m",0.0)),52.1),"V2 overall height should be 52.1 m.")
	_expect(is_equal_approx(float(v3.get("height_m",0.0)),52.1),"V3 overall height should be 52.1 m.")
	_expect(bool(v1.get("playable_recovery",false)) and str(v1.get("recovery_mode","")) == "ocean_splashdown","V1 should be playable only through its ocean splashdown recovery mode.")
	_expect(bool(v2.get("playable_recovery",false)) and str(v2.get("recovery_mode","")) == "ocean_splashdown","V2 should be playable only through its ocean splashdown recovery mode.")
	_expect(str(v3.get("recovery_mode","")) == "tower_catch_or_ocean_splashdown","V3 should retain both tower catch and ocean splashdown recovery modes.")
	_expect(str(sn8.get("dimension_evidence","")) == "ESTIMATED","SN prototype family height must remain explicitly estimated.")
	_expect(sn8.get("sea_level_thrust_n") == null and str(sn8.get("thrust_evidence","")) == "GAME_DESIGN","Early Raptor performance must remain unknown; the playable fallback is labelled game-designed.")
	_expect(str(sn15.get("recovery_mode","")) == "propulsive_pad_landing","SN15 should be represented as a landing-leg pad-landing article.")
	_expect(ResearchCatalog.get_failure_scenario("none").size() > 0,"No-failure baseline must be available.")
	_expect(ResearchCatalog.get_failure_scenario("generic_ascent_engine_out_training").size() > 0,"Generic engine-out training must be an explicit optional scenario.")
	_expect(ResearchCatalog.get_failure_scenario("sn15_post_landing_fire_suppression").size() > 0,"SN15 post-landing fire response should be an optional scenario.")
	_expect(str(ResearchCatalog.get_failure_scenario("sn11_fire_controller_hard_start").get("weather_preset","")) == "FOG","SN11 optional challenge should include a qualitative low-visibility weather preset.")
	var flight_records := HistoricalFlightCatalog.get_records()
	_expect(flight_records.size() == 20,"The in-game flight-history browser should contain SN8–SN15 and IFT-01–IFT-15 records.")
	var ift15 := HistoricalFlightCatalog.get_record("IFT-15")
	_expect(str(ift15.get("outcome","")).contains("ship_successful_orbital_payload"),"IFT-15 reference should preserve the split Ship-success / booster-abort outcome.")
	var ift15_events: Array = ift15.get("events",[])
	_expect(ift15_events.size() == 15,"IFT-15 event order should preserve all fifteen documented sequence entries.")
	_expect(not ift15_events[0].has("mission_time_s"),"The runtime history viewer must not invent timecodes for sequence-only research records.")
	_expect(HistoricalFlightCatalog.get_record_display(ift15).contains("not a time-coded replay"),"History viewer should clearly label event order as non-time-coded.");

	var vehicle := VehicleScene.instantiate() as FlightVehicle
	root.add_child(vehicle)
	await process_frame
	await physics_frame
	_expect(vehicle.selected_vehicle_profile_id == "v3_ship","The default active vehicle should be the V3 reference profile.")
	var weld_root := vehicle.get_node_or_null("ProceduralBodyFallback/ShipRingWeldDetails") as Node3D
	_expect(weld_root != null,"Procedural Ship should expose a dedicated ring-weld detail group.")
	var ship_ring_seam_count := 0
	var ship_longitudinal_weld_count := 0
	var ship_ring_seam_positions: Array[float] = []
	var weld_nodes: Array = weld_root.get_children() if weld_root != null else []
	for weld_node in weld_nodes:
		if weld_node.name.begins_with("ShipRingSeam_"):
			ship_ring_seam_count += 1
			ship_ring_seam_positions.append(weld_node.position.y)
		if weld_node.name.begins_with("ShipLongitudinalWeld_"):
			ship_longitudinal_weld_count += 1
	_expect(ship_ring_seam_count == 20,"A 21-course Ship barrel must have 20 internal circumferential ring joints at 1.83 m spacing.")
	_expect(ship_longitudinal_weld_count == 20,"Each rolled Ship ring course should have one longitudinal sheet-closing weld detail.")
	for seam_index in range(1,ship_ring_seam_positions.size()):
		_expect(is_equal_approx(absf(ship_ring_seam_positions[seam_index]-ship_ring_seam_positions[seam_index-1]),1.83),"Circumferential Ship welds must use the researched 1.83 m ring pitch.")
	vehicle.apply_research_profile("v1_ship",true)
	_expect(is_equal_approx(vehicle.current_profile_scale_y,11.9/13.7),"V1 should shorten only the nose section while preserving the 38.4 m barrel.")
	_expect(is_equal_approx(vehicle.body_visual_root.scale.y,1.0),"Historical Ship body barrel and 1.83 m ring courses must not be vertically compressed.")
	var v1_nose_root := vehicle.get_node_or_null("ProceduralBodyFallback/ProfileScaledNoseAndForwardHardware") as Node3D
	_expect(v1_nose_root != null and is_equal_approx(v1_nose_root.scale.y,11.9/13.7),"V1 nose should use the shorter 50.3 m overall envelope.")
	var v1_nose_top_m := v1_nose_root.position.y+v1_nose_root.scale.y*29.6 if v1_nose_root != null else 0.0
	_expect(is_equal_approx(v1_nose_top_m-(-22.5),50.3),"V1 procedural visual envelope should total 50.3 m without compressing its barrel.")
	var v1_collision := vehicle.get_node_or_null("CollisionShape3D") as CollisionShape3D
	_expect(v1_collision != null and v1_collision.shape is CapsuleShape3D and is_equal_approx((v1_collision.shape as CapsuleShape3D).height,50.3),"V1 collision capsule should match the 50.3 m reference envelope.")
	vehicle.apply_research_profile("sn15",true)
	var wear_root := vehicle.get_node_or_null("ProceduralBodyFallback/HistoricalSurfaceWear") as Node3D
	_expect(wear_root != null and wear_root.visible,"Early SN articles should use the separate historical handling/weld-weathering layer.")
	vehicle.apply_research_profile("v3_ship",true)
	_expect(vehicle.selected_failure_scenario_id == "none","Optional historical failures must be OFF by default.")
	_expect(vehicle.selected_engine_count == 6 and vehicle.get_running_engine_count() == 6,"V3 profile should retain six engines while in standby.")
	_expect(is_equal_approx(vehicle.get_nominal_engine_thrust_n(0),2451662.5),"V3 sea-level Raptor 3 should use its published headline thrust.")
	_expect(is_equal_approx(vehicle.get_nominal_engine_thrust_n(3),2696828.75),"V3 vacuum Raptor 3 should use its published headline thrust.")
	vehicle.ambient_pressure_pa = 0.0
	_expect(is_equal_approx(vehicle.get_nominal_engine_thrust_n(0),2696828.75),"Sea-level engines should approach the vacuum headline endpoint as ambient pressure falls.")
	_expect(is_equal_approx(vehicle.get_nominal_engine_thrust_n(3),2696828.75),"Vacuum engines should retain their vacuum headline thrust.")
	vehicle.ambient_pressure_pa = 101325.0
	_expect(not vehicle.landing_gear_enabled and vehicle.catch_capable,"V3 should use the Ship catch configuration, not prototype landing legs.")

	vehicle.set_failure_scenario("none")
	vehicle.start_automated_test_flight()
	vehicle.global_position.y = 4825.0
	vehicle.linear_velocity = Vector3.ZERO
	vehicle._update_automated_flight(0.02,9.81,2451662.5)
	_expect(not vehicle.engine_out_triggered and vehicle.get_running_engine_count() == 3,"A clean nominal ascent must not receive an automatic engine-out.")

	_expect(vehicle.apply_research_profile("v1_ship",true),"V1 profile should apply.")
	_expect(is_equal_approx(float(vehicle.selected_vehicle_profile.get("height_m",0.0)),50.3),"V1 profile metadata should remain selected.")
	_expect(is_equal_approx(vehicle.current_profile_scale_y,11.9/13.7),"V1 visual nose should scale to its 50.3 m overall research dimension while preserving the 38.4 m barrel.")
	_expect(is_equal_approx(vehicle.get_nominal_engine_thrust_n(0),2255529.5),"V1/V2 pre-V3 sea-level engine thrust should use the research catalogue.")
	_expect(not vehicle.catch_capable and not vehicle.landing_gear_enabled,"V1 should not inherit the V3 Ship catch or SN prototype landing gear.")
	var v1_forward_flap_gap := absf(wrapf(vehicle.flap_base_angles[1]-vehicle.flap_base_angles[0],-PI,PI))
	_expect(vehicle.apply_research_profile("v2_ship",true),"V2 profile should apply.")
	_expect(is_equal_approx(vehicle.current_profile_scale_y,1.0),"V2 visual body height should use the 52.1 m V2 reference scale.")
	var v2_forward_flap_gap := absf(wrapf(vehicle.flap_base_angles[1]-vehicle.flap_base_angles[0],-PI,PI))
	_expect(v2_forward_flap_gap < v1_forward_flap_gap,"V2 forward flap pair should be reconstructed closer together than the V1 baseline.")
	_expect(is_equal_approx(vehicle.get_nominal_engine_thrust_n(0),2255529.5),"V2 should retain the pre-V3 Raptor thrust class.")
	vehicle.start_planned_flight({"type":"ORBITAL","target_altitude_m":150000.0})
	_expect(is_equal_approx(vehicle.initial_propellant_kg,1200000.0),"V2 orbital return should use the generic 1,200 t pre-V3 planning default.")
	_expect(vehicle.flight_plan_type == "ORBITAL" and vehicle.autopilot_phase == "ASCENT","V2 orbital-return preset should start the orbital ascent state machine.")
	vehicle.apply_research_profile("v3_ship",true)
	vehicle.start_planned_flight({"type":"ORBITAL","target_altitude_m":150000.0})
	_expect(is_equal_approx(vehicle.initial_propellant_kg,1600000.0),"V3 orbital planning should use the published 1,600 t propellant-capacity reference.")

	_expect(vehicle.apply_research_profile("sn15",true),"SN15 profile should apply.")
	_expect(vehicle.selected_engine_count == 3 and vehicle.get_running_engine_count() == 3,"SN15 should run three sea-level engines only.")
	_expect(vehicle.landing_gear_enabled and not vehicle.catch_capable,"SN15 should expose landing gear and disable Ship tower catch.")
	_expect(vehicle.nozzle_nodes[3].visible == false and vehicle.nozzle_nodes[4].visible == false and vehicle.nozzle_nodes[5].visible == false,"SN15 visual engine cluster should not show three vacuum engines.")
	_expect(not is_equal_approx((vehicle.get_node("CollisionShape3D").shape as CapsuleShape3D).height,52.1),"SN prototype collision envelope should be shorter than the V3 reference body.")
	_expect(vehicle.landing_gear_collision_shapes.size() == 6,"The prototype landing gear reconstruction should provide six independently collidable support legs.")

	vehicle.set_failure_scenario("sn8_header_tank_pressure_shortfall")
	vehicle.autopilot_phase = "LANDING"
	var nominal_sn_thrust := vehicle.get_nominal_engine_thrust_n(0)
	var reduced_sn_thrust := vehicle.get_engine_available_thrust_n(0)
	_expect(is_equal_approx(reduced_sn_thrust/nominal_sn_thrust,0.58),"SN8 pressure-shortfall challenge should reduce only the landing-phase engine thrust proxy.")
	_expect(is_equal_approx(vehicle.landing_feed_pressure_fraction,0.58),"The simplified landing-feed pressure state should be visible in telemetry.")

	vehicle.apply_research_profile("sn9",true)
	vehicle.set_failure_scenario("sn9_landing_engine_no_relight")
	vehicle._apply_landing_start_failure()
	_expect(not vehicle.engine_running[1] and vehicle.get_running_engine_count() == 2,"SN9 relight failure should leave one sea-level engine unavailable at landing start.")

	vehicle.apply_research_profile("sn10",true)
	vehicle.set_failure_scenario("sn10_hard_touchdown_fire")
	vehicle.autopilot_phase = "LANDING"
	vehicle.linear_velocity = Vector3(0.0,-4.0,0.0)
	vehicle.global_basis = Basis.IDENTITY
	vehicle._complete_ground_landing()
	_expect(vehicle.autopilot_phase == "LANDED" and vehicle.landing_gear_damage_fraction > 0.0,"Hard touchdown should record landing-gear damage.")
	_expect(vehicle.post_landing_fire_pending,"SN10 optional scenario should queue a delayed post-landing fire only after a hard touchdown.")

	vehicle.apply_research_profile("sn15",true)
	vehicle.set_failure_scenario("sn15_post_landing_fire_suppression")
	vehicle.autopilot_phase = "LANDING"
	vehicle.linear_velocity = Vector3(0.0,-0.5,0.0)
	vehicle.global_basis = Basis.IDENTITY
	vehicle._complete_ground_landing()
	_expect(vehicle.post_landing_fire_pending,"SN15 optional scenario should reproduce the observed small post-touchdown fire as a separate event.")
	vehicle._update_post_landing_fire_state(4.1)
	_expect(vehicle.post_landing_fire_active and vehicle.post_landing_fire_visual.visible,"The optional post-landing fire should have a visible procedural flame effect.")
	_expect(vehicle.suppress_post_landing_fire(),"The player should be able to issue an explicit fire-suppression command.")
	_expect(not vehicle.post_landing_fire_active and vehicle.post_landing_fire_suppressed and not vehicle.post_landing_fire_visual.visible,"Fire suppression should clear the fire and preserve the safing event.")
	var suppressed_fire_state := vehicle.get_persistent_state()
	var fire_restore := VehicleScene.instantiate() as FlightVehicle
	root.add_child(fire_restore)
	await process_frame
	fire_restore.apply_persistent_state(suppressed_fire_state)
	_expect(fire_restore.post_landing_fire_suppressed and not fire_restore.post_landing_fire_active,"World save/restore should preserve the fire-suppressed safing state.")
	fire_restore.queue_free()

	vehicle.apply_research_profile("sn15",true)
	vehicle.set_failure_scenario("none")
	vehicle.autopilot_phase = "LANDING"
	vehicle.linear_velocity = Vector3(0.0,-0.5,0.0)
	vehicle.global_basis = Basis.IDENTITY
	vehicle._complete_ground_landing()
	_expect(vehicle.autopilot_phase == "LANDED" and vehicle.last_flight_event == "SOFT_TOUCHDOWN","A clean SN15 landing should be recorded as a soft touchdown.")
	_expect(not vehicle.post_landing_fire_pending and vehicle.landing_gear_damage_fraction == 0.0,"A clean SN15 landing should not inherit SN10 damage or fire.")

	# Verify the landing state is reached through an actual physics contact with the ground,
	# rather than by calling the touchdown handler as a success shortcut.
	var ground := StaticBody3D.new()
	ground.name = "GroundContactSurface"
	var ground_collision := CollisionShape3D.new()
	ground_collision.shape = WorldBoundaryShape3D.new()
	ground.add_child(ground_collision)
	root.add_child(ground)
	vehicle.apply_research_profile("sn15",true)
	vehicle.set_failure_scenario("none")
	vehicle.global_position = Vector3(0.0,23.15,0.0)
	vehicle.linear_velocity = Vector3(0.0,-0.2,0.0)
	vehicle.control_mode = "AUTOPILOT"
	vehicle.autopilot_phase = "LANDING"
	await physics_frame
	await physics_frame
	_expect(vehicle.get_colliding_bodies().has(ground),"SN prototype landing legs must physically contact the ground body.")
	vehicle._update_autopilot_touchdown()
	_expect(vehicle.autopilot_phase == "LANDED" and vehicle.last_flight_event == "SOFT_TOUCHDOWN","Ground contact should produce a recorded soft touchdown without a scripted teleport.")

	# V1/V2 must use the offshore destination and reach a water-contact outcome without landing legs.
	vehicle.apply_research_profile("v1_ship",true)
	vehicle.set_failure_scenario("none")
	vehicle.landing_destination_id = "OCEAN_SPLASHDOWN"
	# Give the offshore zone its own finite water-contact collider; the visual water plane is not itself a collider.
	var ocean_body := StaticBody3D.new()
	ocean_body.name = "OceanContactSurface"
	var ocean_shape := CollisionShape3D.new()
	var ocean_box := BoxShape3D.new()
	ocean_box.size = Vector3(100.0,0.5,100.0)
	ocean_shape.shape = ocean_box
	ocean_body.add_child(ocean_shape)
	ocean_body.position.y = -0.25
	root.add_child(ocean_body)
	# The shared hull capsule is offset +3.55 m from the rigid-body origin; place its lower end at the water surface.
	vehicle.global_position = Vector3(0.0,22.30,0.0)
	vehicle.linear_velocity = Vector3(0.0,-0.2,0.0)
	vehicle.angular_velocity = Vector3.ZERO
	vehicle.control_mode = "AUTOPILOT"
	vehicle.autopilot_phase = "LANDING"
	await physics_frame
	await physics_frame
	await physics_frame
	await physics_frame
	_expect(not vehicle.landing_gear_enabled and not vehicle.catch_capable,"V1 must not inherit SN landing legs or V3 catch hardware.")
	_expect(vehicle.get_colliding_bodies().has(ocean_body),"V1 ocean recovery must use physical water-surface contact.")
	vehicle._update_autopilot_touchdown()
	_expect(vehicle.autopilot_phase == "SPLASHDOWN" and vehicle.ocean_recovery_outcome == "CONTROLLED_SPLASHDOWN","Low-energy offshore contact should produce a controlled splashdown.")
	_expect(vehicle.ocean_damage_fraction == 0.0,"Controlled splashdown should not record structural damage.")
	vehicle.request_automated_landing()
	_expect(vehicle.autopilot_phase == "SPLASHDOWN","A completed splashdown must not be reclassified as a second landing attempt.")
	vehicle.set_control_mode("MANUAL")
	_expect(not vehicle.set_engine_running(0,true),"Terminal splashdown state must interlock engine restart.")
	vehicle.set_throttle(1.0)
	_expect(is_zero_approx(vehicle.throttle_command),"Terminal splashdown state must ignore throttle commands.")
	_expect(vehicle.telemetry().has("ocean_floating_elapsed_s"),"Ocean recovery telemetry should expose elapsed flotation time.")
	var ocean_saved_state := vehicle.get_persistent_state()
	var ocean_restore := VehicleScene.instantiate() as FlightVehicle
	root.add_child(ocean_restore)
	await process_frame
	ocean_restore.apply_persistent_state(ocean_saved_state)
	_expect(ocean_restore.autopilot_phase == "SPLASHDOWN" and ocean_restore.ocean_recovery_outcome == "CONTROLLED_SPLASHDOWN","World persistence should restore the offshore recovery outcome.")
	ocean_restore.queue_free()

	# V3 retains its physical catch hardware while allowing the separate ocean-return mode.
	vehicle.apply_research_profile("v3_ship",true)
	vehicle.set_failure_scenario("none")
	vehicle.landing_destination_id = "OCEAN_SPLASHDOWN"
	vehicle.global_position = Vector3(0.0,22.30,0.0)
	vehicle.linear_velocity = Vector3(0.0,-0.2,0.0)
	vehicle.angular_velocity = Vector3.ZERO
	vehicle.control_mode = "AUTOPILOT"
	vehicle.autopilot_phase = "LANDING"
	await physics_frame
	await physics_frame
	await physics_frame
	await physics_frame
	_expect(vehicle.get_colliding_bodies().has(ocean_body),"V3 ocean return must use the dedicated physical water surface.")
	vehicle._update_autopilot_touchdown()
	_expect(vehicle.autopilot_phase == "SPLASHDOWN" and vehicle.catch_capable and not vehicle.landing_gear_enabled,"V3 ocean return must splash down without enabling prototype landing legs or requiring tower catch.")

	# A severe water impact is terminal and must remain terminal across a World restore.
	vehicle.apply_research_profile("v1_ship",true)
	vehicle.set_failure_scenario("none")
	vehicle.landing_destination_id = "OCEAN_SPLASHDOWN"
	vehicle.linear_velocity = Vector3(0.0,-16.0,0.0)
	vehicle.control_mode = "AUTOPILOT"
	vehicle.autopilot_phase = "LANDING"
	vehicle._complete_ocean_splashdown()
	_expect(vehicle.autopilot_phase == "LOST_AT_SEA" and vehicle.freeze,"Severe impact should enter a frozen loss-at-sea terminal state.")
	var lost_state := vehicle.get_persistent_state()
	var lost_restore := VehicleScene.instantiate() as FlightVehicle
	root.add_child(lost_restore)
	await process_frame
	lost_restore.apply_persistent_state(lost_state)
	_expect(lost_restore.autopilot_phase == "LOST_AT_SEA" and lost_restore.freeze,"Loss-at-sea terminal state should survive World restore without resuming physics.")
	lost_restore.queue_free()
	ocean_body.queue_free()
	ground.queue_free()
	vehicle.apply_research_profile("sn15",true)
	vehicle.set_failure_scenario("none")
	_expect(vehicle.ocean_recovery_outcome == "NOT_ATTEMPTED" and is_zero_approx(vehicle.ocean_damage_fraction),"Starting a new vehicle flight should clear the previous ocean impact outcome.")

	var saved_state := vehicle.get_persistent_state()
	var restored := VehicleScene.instantiate() as FlightVehicle
	root.add_child(restored)
	await process_frame
	restored.apply_persistent_state(saved_state)
	_expect(restored.selected_vehicle_profile_id == "sn15","World persistence should restore the selected historical vehicle profile.")
	_expect(restored.landing_gear_enabled,"World persistence should restore the correct landing gear configuration.")
	_expect(restored.selected_failure_scenario_id == "none","World persistence should restore the no-failure setting.")
	restored.queue_free()
	vehicle.queue_free()

	if failures.is_empty():
		print("PASS: research-derived vehicle dimensions, engine classes, optional failure challenges, prototype landing gear, soft/hard touchdown and World persistence.")
		quit(0)
	else:
		for failure in failures:
			push_error(failure)
		quit(1)


var failures: Array[String] = []


func _expect(condition: bool,message: String) -> void:
	if not condition:
		failures.append(message)
