extends SceneTree

const BoosterScript = preload("res://scripts/super_heavy_vehicle.gd")
const HotStagingRingScript = preload("res://scripts/hot_staging_ring.gd")
const BoosterScene = preload("res://scenes/super_heavy_vehicle.tscn")
var failures: Array[String] = []


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var booster := BoosterScene.instantiate() as SuperHeavyVehicle
	root.add_child(booster)
	await process_frame
	var config := {
		"id": "qa_booster_config",
		"vehicle_id": "booster_qa_01",
		"dry_mass_kg": 100000.0,
		"propellant_capacity_kg": 10000.0,
		"engines": [
			{"id":"engine_a","max_thrust_n":100000.0,"specific_impulse_s":300.0,"position_m":Vector3(-1.0,0.0,0.0)},
			{"id":"engine_b","max_thrust_n":100000.0,"specific_impulse_s":300.0,"position_m":Vector3(1.0,0.0,0.0)}
		],
		"aerodynamic_surfaces": [
			{"id":"grid_fin_a","area_m2":2.0,"drag_coefficient":0.8,"lift_coefficient_per_rad":1.5,"control_limit_rad":0.25,"position_m":Vector3(4.0,30.0,0.0),"normal_local":Vector3.RIGHT},
			{"id":"grid_fin_b","area_m2":2.0,"drag_coefficient":0.8,"lift_coefficient_per_rad":1.5,"control_limit_rad":0.25,"position_m":Vector3(-4.0,30.0,0.0),"normal_local":Vector3.LEFT}
		]
	}
	_expect(booster.configure(config), "A valid independent booster configuration should load.")
	_expect(booster.visual_variant == "v3" and booster.visual_grid_fin_count == 3,"Default V3 booster visual should use the documented three-grid-fin layout.")
	var booster_wear := booster.visual_detail_root.get_node_or_null("BoosterHistoricalWear") as Node3D
	_expect(booster_wear != null and not booster_wear.visible,"V3 booster should not inherit the earlier-block weathering layer.")
	_expect(booster.visual_engine_count == 33,"Booster visual should expose the documented 33-engine cluster.")
	_expect(booster.hot_staging_ring != null and booster.hot_staging_ring.design_id == "V3_INTEGRATED_HOT_STAGE","V3 should use the integrated hot-stage component.")
	_expect(_count_named_nodes(booster.hot_staging_ring,"IntegratedTrussStrut_") == 40 and _count_named_nodes(booster.hot_staging_ring,"IntegratedTrussLowerBracket_") == 20,"V3 integrated hot-stage should use an open 20-station truss with 40 diagonal struts.")
	_expect(_count_named_nodes(booster.hot_staging_ring,"RetractableInterstageActuator_") == 4,"V3 integrated hot-stage should model four representative retractable actuator assemblies.")
	_expect(not booster.hot_staging_ring.jettison_after_staging,"V3 integrated hot-stage must remain attached rather than jettisoning as a single-use ring.")
	_expect(is_equal_approx(booster.visual_overall_height,72.3) and is_equal_approx(booster.visual_interstage_height,5.0),"V3 booster visual should use its 72.3 m envelope and integrated interstage representation.")
	var booster_hull := booster.get_node_or_null("BoosterHull") as MeshInstance3D
	var booster_collision := booster.get_node_or_null("CollisionShape3D") as CollisionShape3D
	_expect(booster_hull != null and booster_hull.mesh is CylinderMesh and is_equal_approx((booster_hull.mesh as CylinderMesh).height,72.3),"The actual booster scene hull mesh should resize to the V3 72.3 m envelope.")
	_expect(booster_collision != null and booster_collision.shape is CylinderShape3D and is_equal_approx((booster_collision.shape as CylinderShape3D).height,72.3),"The actual booster collision envelope should match the V3 visual height.")
	_expect(booster.visual_ring_course_count == 37,"Booster construction detail should represent 33 standard courses plus four shorter aft courses.")
	_expect(_count_named_nodes(booster.visual_detail_root,"BoosterMainRingSeam_") == 32,"Thirty-three main barrel courses should have 32 internal circumferential joints.")
	_expect(_count_named_nodes(booster.visual_detail_root,"BoosterAftShortRingSeam_") == 3,"Four short aft courses should have three internal circumferential joints.")
	_expect(_count_named_nodes(booster.visual_detail_root,"BoosterRaptorNozzle_") == 33,"All 33 Raptor nozzle visual positions should be present.")
	_expect(_count_named_nodes(booster.visual_detail_root,"BoosterGridFin_") == 3,"V3 grid fin mesh group count should be three.")
	_expect(_count_named_nodes(booster.visual_detail_root,"BoosterGridFinLatticeVertical_") == 12,"Each V3 grid fin should include four vertical lattice bars.")
	_expect(_count_named_nodes(booster.visual_detail_root,"BoosterEngineMountSupportRing") == 1,"Booster engine cluster should have a distinct support-ring detail.")
	_expect(not booster.configure({"id":"bad","dry_mass_kg":-1.0,"propellant_capacity_kg":1.0,"engines":[]}), "Invalid booster configuration must be rejected.")
	_expect(booster.set_engine_running("engine_a", true), "Known engine should start.")
	_expect(booster.set_engine_running("missing_engine", true) == false, "Unknown engine ID must be rejected.")
	booster.set_throttle(0.5)
	var first: Dictionary = booster.simulate_propulsion_step(2.0, false)
	var expected_thrust := 50000.0
	var expected_flow := expected_thrust / (300.0 * BoosterScript.STANDARD_GRAVITY_M_S2)
	_expect(bool(first.get("valid", false)), "Propulsion step should return a valid result.")
	_expect(is_equal_approx(float(first.get("thrust_n", 0.0)), expected_thrust), "One active engine at half throttle should produce half configured thrust.")
	_expect(is_equal_approx(float(first.get("propellant_consumed_kg", 0.0)), expected_flow * 2.0), "Propellant consumption must follow thrust / (Isp * g0).")
	_expect(is_equal_approx(float(first.get("engine_throttle_actual",[])[0]),0.5),"Booster engine must spool to commanded throttle rather than changing instantaneously.")
	_expect(booster.set_engine_running("engine_a",false),"A running booster engine should accept a shutdown command.")
	_expect(not booster.set_engine_running("engine_a",true),"A shutdown booster engine must observe its restart cooldown.")
	booster.simulate_propulsion_step(0.5,false)
	_expect(booster.set_engine_running("engine_a",true),"A healthy booster engine may restart after cooldown.")
	_expect(booster.set_engine_failed("engine_b","qa_ignition_fault"),"A booster engine fault should latch the engine unavailable.")
	_expect(not booster.set_engine_running("engine_b",true),"A failed booster engine must reject a restart request.")
	_expect(is_equal_approx(float(first.get("mass_kg", 0.0)), 110000.0 - expected_flow * 2.0), "Vehicle mass must decrease with consumed propellant.")


	_expect(booster.set_aerodynamic_surface_command("grid_fin_a", 0.5), "Known grid fin command should be accepted and bounded.")
	_expect(is_equal_approx(float(booster.aerodynamic_surfaces[0]["command_rad"]), 0.25), "Grid fin deflection must clamp to its configured limit.")
	_expect(booster.set_aerodynamic_surface_command("missing_fin", 0.1) == false, "Unknown grid fin IDs must be rejected.")
	var aero: Dictionary = booster.simulate_aerodynamic_step(Vector3(0.0,0.0,100.0), 1.2, false)
	_expect(bool(aero.get("valid", false)), "Valid airflow should produce an aerodynamic result.")
	_expect(is_equal_approx(float(aero.get("dynamic_pressure_pa", 0.0)), 6000.0), "Dynamic pressure must use one half rho V squared.")
	var aero_force: Vector3 = aero.get("total_force_n", Vector3.ZERO)
	_expect(aero_force.z < 0.0, "Grid-fin drag must oppose relative airflow.")
	_expect(aero_force.x > 0.0, "Positive fin deflection must generate force along the configured lift direction.")
	_expect(not booster.simulate_aerodynamic_step(Vector3.ZERO, -1.0, false).get("valid", true), "Negative atmospheric density must be rejected.")

	_expect(booster.set_flight_phase("ASCENT"),"Booster should enter ascent before hot staging.")
	_expect(booster.set_flight_phase("STAGING"),"Booster should enter staging before Ship ignition.")
	_expect(booster.arm_hot_staging(),"Integrated hot-stage ring should arm in staging.")
	_expect(booster.register_ship_hot_stage_ignition(6,0.65),"Six Ship engines should be accepted as an ignition event.")
	var ring_thermal := booster.step_hot_staging_ring(100000.0,35000.0,2500000.0,0.25)
	_expect(bool(ring_thermal.get("valid",false)),"Hot-stage ring should accept finite exhaust heat and structural loads.")
	_expect(float(ring_thermal.get("peak_heat_flux_w_m2",ring_thermal.get("heat_flux_w_m2",0.0))) > 0.0,"Hot-stage ring should record peak heat flux.")
	_expect(booster.hot_staging_ring.is_separation_ready(),"Healthy exposed integrated ring should permit separation.")
	_expect(booster.hot_staging_ring.complete_stage_separation(),"Integrated hot-stage ring should record stage separation.")
	booster.hot_staging_ring.tick(120.0)
	_expect(booster.hot_staging_ring.ring_state == "SEPARATED","V3 integrated hot-stage must remain attached after the nominal V2 jettison delay.")
	_expect(booster.set_recovery_target(Vector3(500.0,0.0,200.0)),"Booster should accept a finite recovery target.")
	var saved: Dictionary = booster.get_persistent_state()
	_expect(saved.engine_states[0]["gimbal_actual_rad"] is Array and saved.engine_states[0]["gimbal_command_rad"] is Array,"Engine gimbal state must serialize to World-safe numeric arrays.")
	var restored = BoosterScript.new()
	root.add_child(restored)
	await process_frame
	_expect(restored.configure(config), "A second booster instance should accept the same configuration.")
	_expect(restored.apply_persistent_state(saved), "Booster state should restore against the matching configuration.")
	_expect(is_equal_approx(restored.propellant_remaining_kg, float(saved.get("propellant_remaining_kg", -1.0))), "Restored booster must retain the propellant value captured in the saved snapshot.")
	_expect(restored.engine_states[0]["running"], "Restored booster must retain individual engine states.")
	_expect(restored.hot_staging_ring.ring_state == "SEPARATED","Restored booster must retain integrated hot-stage state.")
	_expect(restored.recovery_target_configured and restored.recovery_target_position.is_equal_approx(Vector3(500.0,0.0,200.0)),"Booster recovery target must survive World persistence.")
	_expect(restored.hot_staging_ring.peak_temperature_k >= booster.hot_staging_ring.peak_temperature_k,"Restored hot-stage ring must retain thermal history.")
	_expect(not restored.engine_states[1]["running"], "Restored booster must not start an engine that was shut down.")
	_expect(is_equal_approx(float(restored.aerodynamic_surfaces[0]["command_rad"]), 0.25), "Grid-fin command should survive persistent-state restoration.")
	_expect(booster.configure(config),"Booster should reset to its pad configuration after the hot-stage persistence test.")

	_expect(booster.set_flight_phase("ASCENT"), "Booster should transition from pad to ascent.")
	_expect(booster.set_flight_phase("LANDING") == false, "Booster must reject impossible phase skips.")
	_expect(booster.set_flight_phase("STAGING"), "Booster should transition to staging.")
	_expect(booster.set_flight_phase("BOOSTBACK"), "Booster should transition to boostback.")
	_expect(booster.set_flight_phase("ENTRY"), "Booster should transition to entry.")
	_expect(booster.set_flight_phase("LANDING"), "Booster should transition to landing.")
	_expect(booster.set_flight_phase("SECURED"), "Booster should transition to secured.")
	_expect(booster.set_engine_running("engine_a", true) == false, "Secured booster must reject engine starts.")
	_expect(not booster.apply_persistent_state({"configuration_id":"qa_booster_config","propellant_remaining_kg":20000.0,"engine_states":[]}), "Invalid restored propellant or engine roster must be rejected.")
	var profile_json: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://config/super_heavy_v3.json"))
	_expect(profile_json is Dictionary,"Evidence-labelled Super Heavy V3 profile must parse.")
	var v3_profile_booster := BoosterScene.instantiate() as SuperHeavyVehicle
	root.add_child(v3_profile_booster)
	await process_frame
	_expect(v3_profile_booster.configure(profile_json),"Super Heavy V3 profile must configure the independent booster.")
	_expect(v3_profile_booster.engine_states.size() == 33,"V3 profile must configure 33 independently addressable Raptor 3 engines.")
	var booster_telemetry := v3_profile_booster.get_telemetry()
	_expect(booster_telemetry.engine_states.size() == 33 and booster_telemetry.hot_staging_ring.design_id == "V3_INTEGRATED_HOT_STAGE","Booster telemetry should expose the engine roster and integrated hot-stage state.")
	var gimballed_count := 0
	var fixed_count := 0
	for engine in v3_profile_booster.engine_states:
		if bool(engine.get("gimballed",false)):
			gimballed_count += 1
		else:
			fixed_count += 1
	_expect(gimballed_count == 13 and fixed_count == 20,"V3 booster profile must distinguish 13 gimballed engines from 20 fixed outer engines.")
	_expect(is_equal_approx(v3_profile_booster.propellant_capacity_kg,3650000.0),"V3 booster profile must load the documented estimate for propellant capacity.")
	v3_profile_booster.set_throttle(0.1)
	_expect(v3_profile_booster.set_engine_running("raptor3_center_01",true),"V3 centre engine must be independently startable.")
	var tank_step := v3_profile_booster.simulate_propulsion_step(1.0,false)
	_expect(bool(tank_step.get("valid",false)) and float(tank_step.get("oxidizer_consumed_kg",0.0)) > float(tank_step.get("methane_consumed_kg",0.0)),"Booster propulsion must consume both propellants using its configured mixture.")
	_expect(is_equal_approx(float(tank_step.get("propellant_remaining_kg",0.0)),v3_profile_booster.oxidizer_remaining_kg+v3_profile_booster.methane_remaining_kg),"Booster total propellant must equal its independent tank inventories.")
	_expect(v3_profile_booster.current_inertia_kg_m2.x > 0.0 and v3_profile_booster.current_inertia_kg_m2.y > 0.0 and v3_profile_booster.current_inertia_kg_m2.z > 0.0,"Booster tank depletion must maintain positive principal inertia.")
	_expect(v3_profile_booster.set_flight_phase("ASCENT"),"V3 booster should transition through ascent before return guidance.")
	_expect(v3_profile_booster.set_flight_phase("STAGING"),"V3 booster should enter staging before boostback.")
	_expect(v3_profile_booster.set_flight_phase("BOOSTBACK"),"V3 booster should enter boostback after stage separation.")
	var boostback_guidance := v3_profile_booster.update_return_guidance(0.1,Vector3(100.0,0.0,50.0))
	_expect(bool(boostback_guidance.get("valid",false)) and int(boostback_guidance.get("selected_engine_count",0)) == 33,"V3 high-thrust boostback guidance should select the full 33-engine roster.")
	_expect(float(boostback_guidance.get("throttle_command",0.0)) > 0.0,"Boostback guidance should calculate a positive thrust command.")
	_expect(v3_profile_booster.engine_states[0]["gimbal_command_rad"] is Vector2,"Gimballed engine command must be represented as a two-axis vector.")
	_expect(v3_profile_booster.set_flight_phase("ENTRY"),"V3 booster should transition from boostback to entry.")
	var entry_guidance := v3_profile_booster.update_return_guidance(0.1,Vector3(0.0,0.0,0.0),Vector3(0.0,-150.0,20.0),0.4)
	_expect(bool(entry_guidance.get("valid",false)) and is_equal_approx(v3_profile_booster.throttle_command,0.0),"Entry guidance should coast on aerodynamic control rather than request a continuous burn.")
	_expect(absf(float(v3_profile_booster.aerodynamic_surfaces[0]["command_rad"])) > 0.0,"Entry guidance should command grid-fin control surfaces.")
	_expect(v3_profile_booster.set_flight_phase("LANDING"),"V3 booster should transition from entry to landing.")
	v3_profile_booster.global_position.y = 200.0
	var landing_high := v3_profile_booster.update_return_guidance(0.1,Vector3.ZERO)
	_expect(int(landing_high.get("selected_engine_count",0)) == 13 and v3_profile_booster.landing_engine_stage == "HIGH_THRUST_13","Landing high-thrust stage should use the 13-engine cluster.")
	v3_profile_booster.global_position.y = 80.0
	var landing_divert := v3_profile_booster.update_return_guidance(0.1,Vector3.ZERO)
	_expect(int(landing_divert.get("selected_engine_count",0)) == 5 and v3_profile_booster.landing_engine_stage == "DIVERT_5","Landing divert stage should transition to five engines.")
	v3_profile_booster.global_position.y = 20.0
	var landing_terminal := v3_profile_booster.update_return_guidance(0.1,Vector3.ZERO)
	_expect(int(landing_terminal.get("selected_engine_count",0)) == 3 and v3_profile_booster.landing_engine_stage == "TERMINAL_3","Terminal landing stage should transition to three centre engines.")
	v3_profile_booster.queue_free()
	await process_frame
	var v2_profile_json: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://config/super_heavy_v2.json"))
	_expect(v2_profile_json is Dictionary,"Evidence-labelled Super Heavy V2 profile must parse.")
	var v2_profile_booster := BoosterScene.instantiate() as SuperHeavyVehicle
	root.add_child(v2_profile_booster)
	await process_frame
	_expect(v2_profile_booster.configure(v2_profile_json),"Super Heavy V2 profile must configure.")
	_expect(v2_profile_booster.visual_variant == "v2" and v2_profile_booster.visual_grid_fin_count == 4,"V2 profile must select the four-fin first-generation booster geometry.")
	_expect(v2_profile_booster.hot_staging_ring.design_id == "V2_VENTED_RING" and v2_profile_booster.hot_staging_ring.jettison_after_staging,"V2 profile must select the detachable vented ring.")
	_expect(v2_profile_booster.engine_states.size() == 33,"V2 profile must also provide 33 independent engine records.")
	v2_profile_booster.queue_free()
	await process_frame

	var early_config := config.duplicate(true)
	early_config["id"] = "super_heavy_v1"
	_expect(booster.configure(early_config),"V1 booster configuration should be accepted for visual variant selection.")
	_expect(booster.visual_variant == "v1" and booster.visual_grid_fin_count == 4,"V1/V2 booster visual should use the earlier four-grid-fin arrangement.")
	_expect(booster.hot_staging_ring.design_id == "V2_VENTED_RING" and booster.hot_staging_ring.jettison_after_staging,"Earlier booster should use the detachable vented hot-staging ring.")
	_expect(_count_named_nodes(booster.hot_staging_ring,"VentedPanel_") == 32,"Vented hot-stage ring should expose 32 separately modelled vent panels.")
	booster_wear = booster.visual_detail_root.get_node_or_null("BoosterHistoricalWear") as Node3D
	_expect(booster_wear != null and booster_wear.visible and _count_named_nodes(booster_wear,"BoosterWeldHeatScuff_") == 10,"Earlier boosters should show a distinct qualitative weld/handling scuff layer.")
	_expect(is_equal_approx(booster.visual_overall_height,71.0) and is_equal_approx(booster.visual_interstage_height,1.8),"V1/V2 booster should use the 71 m envelope and separate 1.8 m hot-staging ring.")
	_expect(booster_hull != null and booster_hull.mesh is CylinderMesh and is_equal_approx((booster_hull.mesh as CylinderMesh).height,71.0),"Switching to V1 must resize the actual booster scene hull to 71 m.")
	_expect(booster_collision != null and booster_collision.shape is CylinderShape3D and is_equal_approx((booster_collision.shape as CylinderShape3D).height,71.0),"Switching to V1 must resize the actual booster collision envelope to 71 m.")
	_expect(_count_named_nodes(booster.visual_detail_root,"BoosterGridFin_") == 4,"Early booster should instantiate four grid-fin assemblies.")
	_expect(booster.set_flight_phase("ASCENT"),"V1 booster should enter ascent before its hot-stage test.")
	_expect(booster.set_flight_phase("STAGING"),"V1 booster should enter staging before its hot-stage test.")
	_expect(booster.arm_hot_staging(),"Vented V2-generation ring should arm.")
	_expect(booster.register_ship_hot_stage_ignition(6,0.7),"Vented ring should record Ship engine ignition.")
	_expect(booster.hot_staging_ring.complete_stage_separation(),"Vented ring should enter its post-separation retention interval.")
	booster.hot_staging_ring.tick(61.0)
	_expect(booster.hot_staging_ring.ring_state == "SEPARATED","Vented ring must remain attached until the configured jettison delay.")
	booster.hot_staging_ring.tick(1.1)
	_expect(booster.hot_staging_ring.ring_state == "JETTISONED" and not booster.hot_staging_ring.visible,"Vented ring should jettison only after the configured delay.")
	var damaged_ring := HotStagingRingScript.new() as HotStagingRing
	root.add_child(damaged_ring)
	_expect(damaged_ring.configure({"design_id":"V2_VENTED_RING","ring_height_m":1.8,"vehicle_diameter_m":9.0}),"Standalone vented ring should configure for structural damage tests.")
	_expect(damaged_ring.arm_for_hot_staging() and damaged_ring.register_ship_ignition(6,0.7),"Standalone failure-test ring should arm after Ship ignition.")
	var overload := damaged_ring.step_thermal_exposure(0.0,50000.0,1.0e10,1.0)
	_expect(bool(overload.get("valid",false)) and damaged_ring.ring_state == "FAILED","Extreme axial overload must latch a structural ring failure.")
	damaged_ring.queue_free()
	if is_instance_valid(booster.hot_staging_ring.jettisoned_debris):
		booster.hot_staging_ring.jettisoned_debris.queue_free()

	booster.queue_free()
	restored.queue_free()
	await process_frame
	if failures.is_empty():
		print("PASS: Super Heavy independent propulsion, mass-flow, engine state, phase gates and persistence contracts.")
		quit(0)
	else:
		for failure in failures:
			push_error(failure)
		quit(1)


func _count_named_nodes(node: Node, prefix: String) -> int:
	if node == null:
		return 0
	var total := 1 if node.name.begins_with(prefix) else 0
	for child in node.get_children():
		total += _count_named_nodes(child,prefix)
	return total


func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
