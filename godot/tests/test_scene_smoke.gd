extends SceneTree

const FacilityRegistry = preload("res://scripts/launch_facility_registry.gd")

func _initialize() -> void:
	call_deferred("_run_smoke_test")


func _run_smoke_test() -> void:
	var packed := load("res://scenes/main.tscn") as PackedScene
	if packed == null:
		push_error("Main scene could not be loaded.")
		quit(1)
		return

	var scene := packed.instantiate()
	root.add_child(scene)
	# Allow the stacked rigid bodies to settle against the eight-point launch
	# mount before measuring their final alignment; the scene nodes are created
	# before the contact solver has completed its initial support resolution.
	for frame in range(60):
		await process_frame
		await physics_frame
		if frame >= 30 and scene.get("stack_controller") != null and scene.get("hud") != null:
			break

	var vehicle := scene.get("vehicle") as FlightVehicle
	var booster := scene.get("booster") as SuperHeavyVehicle
	var stack_controller := scene.get("stack_controller") as TwoStageStackController
	var hud := scene.get("hud") as FlightHud
	if vehicle == null or booster == null or stack_controller == null:
		push_error("Main scene must create Ship, Super Heavy and the two-stage stack controller.")
		quit(1)
		return
	print("TRACE main_stack_spawn ship=%s booster=%s launch_origin=%s" % [vehicle.global_position,booster.global_position,vehicle.launch_site_origin])
	# A live rigid-body joint can settle by a few centimetres during the first
	# physics frames. Validate the mount envelope, not bit-exact floating-point
	# coordinates; larger drift still indicates a real placement defect.
	var ship_mount_error_m := absf(vehicle.global_position.x + 120.0)
	var booster_mount_error_m := absf(booster.global_position.x + 120.0)
	if ship_mount_error_m > 0.1 or booster_mount_error_m > 0.1 or booster.global_position.y < 0.0 or booster.global_position.y > 4.0:
		push_error("Two-stage stack should spawn within 0.10 m of the offset ground launch mount (Ship error=%.3f m, Booster error=%.3f m)." % [ship_mount_error_m,booster_mount_error_m])
		quit(1)
		return
	if vehicle.global_position.y < 90.0 or not is_instance_valid(stack_controller.interstage_joint):
		push_error("Ship should be positioned above Super Heavy with a live interstage constraint.")
		quit(1)
		return
	var skirt_bottom_y := vehicle.global_position.y - 22.5
	var booster_top_y := booster.global_position.y + booster.visual_overall_height
	if absf(skirt_bottom_y - booster_top_y) > 0.15:
		push_error("Ship aft skirt should seat at the booster top within 0.15 m; skirt_bottom=%.3f booster_top=%.3f." % [skirt_bottom_y,booster_top_y])
		quit(1)
		return
	var launch_mount := scene.get_node_or_null("ActiveLaunchSite/LaunchMount")
	if launch_mount == null or launch_mount.get_child_count() < 9:
		push_error("Eight-point fixed launch mount must support the Starship skirt.")
		quit(1)
		return
	# Super Heavy is the first-stage vehicle resting on the launch mount.
	# Ship's aft skirt is at the top of the booster, not at ground level.
	# The booster collider's lower datum is 0.65 m. The radial pedestals
	# must clear the cylindrical hull rather than lifting it or pushing it sideways.
	if absf(booster.global_position.y - 0.65) > 0.15:
		push_error("Super Heavy aft skirt should remain on the 0.65 m launch datum without pedestal interference; booster_root_y=%.3f." % booster.global_position.y)
		quit(1)
		return
	var ocean_visual := scene.get_node_or_null("ActiveLaunchSite/OffshoreSplashdownWater") as MeshInstance3D
	var ocean_contact := scene.get_node_or_null("ActiveLaunchSite/OceanContactSurface") as StaticBody3D
	if ocean_visual == null or ocean_contact == null or not ocean_visual.material_override is ShaderMaterial:
		push_error("Offshore splashdown must include an animated water visual and a separate physical water-contact collider.")
		quit(1)
		return
	var ocean_shape := ocean_contact.get_node_or_null("WaterColliderShape") as CollisionShape3D
	if ocean_shape == null or ocean_shape.shape == null:
		push_error("Offshore water collider is missing its collision shape.")
		quit(1)
		return
	var ocean_box := ocean_shape.shape as BoxShape3D
	if ocean_box == null:
		push_error("Offshore water collider must use a BoxShape3D; actual shape=%s." % ocean_shape.shape.get_class())
		quit(1)
		return
	if not is_equal_approx(ocean_box.size.x,2400.0) or not is_equal_approx(ocean_box.size.z,2400.0):
		push_error("Offshore water collider must cover 2,400 m by 2,400 m; actual size=%s." % str(ocean_box.size))
		quit(1)
		return
	if not is_equal_approx(ocean_contact.position.y,-0.25) or not is_equal_approx(ocean_visual.position.y,0.015):
		push_error("Water visual must sit just above the sea-level collider without changing its physical contact height.")
		quit(1)
		return
	var tower := scene.get_node_or_null("ActiveLaunchSite/MechazillaLaunchTower")
	var catch_arms: Array = scene.get("mock_catch_arms")
	if tower == null or tower.get_child_count() < 35 or catch_arms.size() != 2:
		push_error("Mechazilla should contain a detailed lattice tower and two chopstick arms.")
		quit(1)
		return
	if not is_equal_approx(catch_arms[0].position.y,75.0) or not is_equal_approx(catch_arms[1].position.y,75.0):
		push_error("Chopsticks must remain at fixed height.")
		quit(1)
		return
	if hud == null:
		push_error("Main scene did not create a FlightHud.")
		quit(1)
		return
	hud.update_telemetry({"booster_phase":"ASCENT","booster_ring_state":"ARMED"})
	if not hud.telemetry_label.text.contains("HOT STAGE RING  /  ARMED"):
		push_error("Flight telemetry must expose the live hot-staging ring lifecycle state.")
		quit(1)
		return
	var princess_operations: MechazillaOperations = scene.get("princess_mechazilla")
	var princess_scenery: Node3D = scene.get("princess_scenery")
	if princess_operations == null or princess_operations.launch_enabled or not princess_operations.catch_enabled or absf(rad_to_deg(princess_operations.arm_sweep_yaw)+90.0) > 0.1:
		push_error("Princess House must use landing-only Mechazilla with its arms oriented toward the town-centre side.")
		quit(1)
		return
	if princess_scenery == null or princess_scenery.get_node_or_null("PrincessHouse/BuildingCollision_PrincessHouse") == null or princess_scenery.get_node_or_null("NeighbouringTowerBlockNorth/BuildingCollision_NeighbouringTowerBlockNorth") == null or princess_scenery.get_node_or_null("NeighbouringTowerBlockSouth/BuildingCollision_NeighbouringTowerBlockSouth") == null:
		push_error("Princess House and both neighbouring tower blocks must retain building collision bodies.")
		quit(1)
		return
	if hud.mode_selector.item_count != 2:
		push_error("Flight UI should expose only Manual and Autopilot modes.")
		quit(1)
		return
	if vehicle.nozzle_nodes.size() != 6:
		push_error("Prototype vehicle should create six configured engine nozzles.")
		quit(1)
		return
	if vehicle.engine_running.size() != 6:
		push_error("Prototype engine state array should contain six engines.")
		quit(1)
		return
	if ResourceLoader.exists("res://assets/starship-block3-mobile.glb"):
		if not vehicle.external_model_loaded or vehicle.body_visual_root.visible:
			push_error("When the licensed mobile GLB is available, it must replace the procedural hull fallback.")
			quit(1)
			return
		if not vehicle.external_raptor_loaded:
			push_error("The licensed V3 GLB must expose its detailed Ship Raptor 3 mesh group.")
			quit(1)
			return
		if not vehicle.external_booster_group_found or not vehicle.external_booster_group_hidden:
			push_error("The imported full-stack GLB must expose its Booster subtree and keep it hidden in solo-Ship flight; the independent 33-engine booster visual is used separately.")
			quit(1)
			return
		var imported_model := vehicle.get_node_or_null("LicensedStarshipV3Exterior") as Node3D
		if imported_model == null or absf(imported_model.scale.x-4.915094) > 0.001 or absf(imported_model.position.y+93.7689) > 0.02:
			push_error("Imported V3 model must align its 52.1 m Ship envelope to the physics origin.")
			quit(1)
			return
	elif vehicle.external_model_loaded or vehicle.body_visual_root.visible == false:
		push_error("Missing optional GLB must leave the procedural body fallback visible.")
		quit(1)
		return

	if vehicle.flap_pivots.size() != 4:
		push_error("Starship must have exactly four aerodynamic flap assemblies.")
		quit(1)
		return
	if vehicle.flap_pivots[0].position.y <= 0.0 or vehicle.flap_pivots[1].position.y <= 0.0:
		push_error("The two forward flaps must be positioned in the upper half of the ship.")
		quit(1)
		return
	if vehicle.flap_pivots[2].position.y >= 0.0 or vehicle.flap_pivots[3].position.y >= 0.0:
		push_error("The two aft flaps must be positioned in the lower half of the ship.")
		quit(1)
		return
	var forward_a := Vector2(vehicle.flap_pivots[0].position.x, vehicle.flap_pivots[0].position.z)
	var forward_b := Vector2(vehicle.flap_pivots[1].position.x, vehicle.flap_pivots[1].position.z)
	var aft_a := Vector2(vehicle.flap_pivots[2].position.x, vehicle.flap_pivots[2].position.z)
	var aft_b := Vector2(vehicle.flap_pivots[3].position.x, vehicle.flap_pivots[3].position.z)
	if absf(absf(rad_to_deg(forward_a.angle_to(forward_b))) - 164.0) > 1.0:
		push_error("Forward flap hinge azimuths should be approximately 98 and 262 degrees.")
		quit(1)
		return
	if absf(absf(rad_to_deg(vehicle.flap_base_angles[0]-vehicle.flap_base_angles[1])) - 136.0) > 1.0:
		push_error("Forward flap planes should be approximately 136 degrees apart after their leeward offset.")
		quit(1)
		return
	if absf(absf(rad_to_deg(aft_a.angle_to(aft_b))) - 180.0) > 1.0:
		push_error("Aft flap pair should be opposite each other.")
		quit(1)
		return
	var dimensions: Dictionary = vehicle.config.get("dimensions_m", {})
	if not is_equal_approx(float(dimensions.get("height", 0.0)), 52.1) or not is_equal_approx(float(dimensions.get("diameter", 0.0)), 9.0):
		push_error("V3 visual reference envelope should be 52.1 m by 9.0 m.")
		quit(1)
		return
	var engine_positions: Array = vehicle.config.get("engines", {}).get("positions_m", [])
	var sea_level_count := 0
	var vacuum_count := 0
	for engine in engine_positions:
		if str(engine.get("type", "")) == "SEA_LEVEL":
			sea_level_count += 1
		elif str(engine.get("type", "")) == "VACUUM":
			vacuum_count += 1
	if sea_level_count != 3 or vacuum_count != 3:
		push_error("V3 ship engine layout should contain three sea-level and three vacuum engines.")
		quit(1)
		return

	# Main-app launch now drives the real two-stage stack. Ground servicing must
	# stop while the booster is producing thrust, even though Ship engines are inhibited.
	var active_mechazilla := scene.get("mechazilla") as MechazillaOperations
	var fuel_transfer_before := 0.0
	if active_mechazilla != null:
		active_mechazilla.fuel_service_active = true
		fuel_transfer_before = active_mechazilla.fuel_transferred_this_session_kg
	var initial_booster_mass := booster.mass
	var initial_booster_propellant := booster.propellant_remaining_kg
	var launch_start_y := booster.global_position.y
	scene.call("_on_launch_requested")
	for frame in range(180):
		await physics_frame
	if float(stack_controller.last_shared_ascent_result.get("thrust_n",0.0)) <= 0.0:
		push_error("Main-app launch did not deliver Super Heavy thrust to the coupled stack.")
		quit(1)
		return
	if booster.propellant_remaining_kg >= initial_booster_propellant or booster.mass >= initial_booster_mass:
		push_error("Super Heavy propellant consumption must reduce booster mass during ascent.")
		quit(1)
		return
	if booster.global_position.y <= launch_start_y + 0.1:
		push_error("Two-stage powered physics did not lift the stack clear of the launch mount; booster_y=%.3f start_y=%.3f booster_v=%s ship_v=%s ship_frozen=%s booster_frozen=%s ship_mass=%.0f stack_attached=%s joint_valid=%s thrust=%.0f force=%s total_impulse=%.0f ship_impulse=%.0f booster_impulse=%.0f." % [booster.global_position.y,launch_start_y,str(booster.linear_velocity),str(vehicle.linear_velocity),str(booster.freeze),str(booster.stack_attached),float(stack_controller.last_shared_ascent_result.get("thrust_n",0.0)),str(stack_controller.last_shared_ascent_result.get("thrust_force_world_n",Vector3.ZERO)),float(stack_controller.last_shared_ascent_result.get("total_impulse_ns",0.0)),float(stack_controller.last_shared_ascent_result.get("ship_impulse_ns",0.0)),float(stack_controller.last_shared_ascent_result.get("booster_impulse_ns",0.0))])
		quit(1)
		return
	if active_mechazilla != null and active_mechazilla.fuel_transferred_this_session_kg > fuel_transfer_before:
		push_error("Ground propellant servicing must interlock while booster engines are commanded or producing thrust.")
		quit(1)
		return
	scene.call("_on_stage_action_requested")
	if booster.flight_phase != "STAGING" or booster.hot_staging_ring.ring_state != "ARMED":
		push_error("Main-app stage command must enter STAGING and arm the ring; phase=%s ring=%s." % [booster.flight_phase,booster.hot_staging_ring.ring_state])
		quit(1)
		return
	# Six Raptor ignitions are staggered and spool independently. Allow a full
	# ten seconds of simulation time before treating missing ring exposure as a fault.
	for frame in range(600):
		await physics_frame
		if booster.hot_staging_ring.is_separation_ready():
			break
	if not booster.hot_staging_ring.is_separation_ready():
		var diagnostic_ship_thrust_n := 0.0
		for engine_index in range(vehicle.engine_actual_throttle.size()):
			diagnostic_ship_thrust_n += vehicle.get_engine_available_thrust_n(engine_index)*vehicle.engine_actual_throttle[engine_index]
		push_error("Main-app Ship ignition must expose and clear the hot-staging ring before separation; phase=%s ring=%s engines=%d thrust=%.0fN throttle=%s cooldown=%s control=%s autopilot=%s structural_failure=%s damage=%.3f load=%.3f peak_load=%.3f max_axial_g=%.2f q=%.0fPa grace=%.2fs accel=%s dt=%.5f gravity=%.2f ship_mass=%.0f booster_mass=%.0f ship_v=%s booster_v=%s ship_impulse=%.0f booster_impulse=%.0f stack_thrust=%.0f health=%s ignition_registered=%s armed=%s." % [booster.flight_phase,booster.hot_staging_ring.ring_state,vehicle.get_running_engine_count(),diagnostic_ship_thrust_n,str(vehicle.engine_actual_throttle),str(vehicle.engine_restart_cooldown_remaining_s),vehicle.control_mode,vehicle.autopilot_phase,str(vehicle.structural_failure_triggered),vehicle.structural_damage_fraction,vehicle.structural_load_fraction,vehicle.peak_structural_load_fraction,vehicle.structural_max_axial_g,vehicle.dynamic_pressure_pa,vehicle.structural_loads_grace_remaining_s,str(vehicle.structural_last_measured_acceleration_m_s2),vehicle.structural_last_delta_s,vehicle.structural_last_gravity_m_s2,vehicle.mass,booster.mass,str(vehicle.linear_velocity),str(booster.linear_velocity),float(stack_controller.last_shared_ascent_result.get("ship_impulse_ns",0.0)),float(stack_controller.last_shared_ascent_result.get("booster_impulse_ns",0.0)),float(stack_controller.last_shared_ascent_result.get("thrust_n",0.0)),str(vehicle.engine_health_fraction),str(stack_controller.ship_ignition_registered),str(stack_controller.hot_staging_armed)])
		quit(1)
		return
	scene.call("_on_stage_action_requested")
	if not stack_controller.separation_complete or booster.flight_phase != "BOOSTBACK":
		push_error("Main-app stage separation must release the Ship and hand the booster to boostback.")
		quit(1)
		return
	if vehicle.get_running_engine_count() != 6:
		push_error("Ship engines must remain running after hot-stage separation.")
		quit(1)
		return
	# Separation hands Ship to autopilot. Explicitly return to MANUAL before
	# testing a pilot-commanded single-engine shutdown.
	vehicle.set_control_mode("MANUAL")
	vehicle.set_engine_running(0,false)
	if vehicle.get_running_engine_count() != 5:
		push_error("Individual Ship engine shutdown did not update engine state.")
		quit(1)
		return

	var world_store := scene.get("world_store") as WorldStore
	if world_store == null or world_store.list_slots().size() != 4 or hud.world_slot_labels.size() != 4:
		push_error("The runtime main menu must expose exactly four independent World slots.")
		quit(1)
		return
	await scene.call("_on_world_selected",0)
	# World selection can rebuild the booster node. Never retain a reference
	# to the previously freed booster across a World transition.
	booster = scene.get("booster") as SuperHeavyVehicle
	if booster == null:
		push_error("World 1 failed to restore its Super Heavy vehicle node.")
		quit(1)
		return
	vehicle.freeze = true
	booster.freeze = true
	vehicle.global_position = Vector3(15.0,325.0,-8.0)
	vehicle.linear_velocity = Vector3.ZERO
	scene.call("_save_active_world","world_isolation_smoke")
	scene.call("_exit_to_menu")
	await scene.call("_on_world_selected",1)
	if absf(vehicle.global_position.x+120.0) > 0.1 or vehicle.global_position.y < 90.0 or scene.get("booster") == null:
		push_error("A new World must start at its own default launch pad, not inherit the previous World vehicle.")
		quit(1)
		return
	if hud.launch_site_selector == null or hud.launch_site_selector.item_count != 9:
		push_error("Flight planner must expose all nine launch facility profiles.")
		quit(1)
		return
	for facility in FacilityRegistry.all_facilities():
		var facility_id := str(facility.get("id",""))
		# Exercise all facility registries/controllers without rebuilding the
		# full procedural booster stack nine times inside this smoke test.
		if not await scene.call("_set_launch_site",facility_id,false):
			push_error("Facility selection failed for %s." % facility_id)
			quit(1)
			return
		var active: MechazillaOperations = scene.get("mechazilla")
		var facility_position: Vector3 = facility.get("position",Vector3.ZERO)
		var site_group := str(facility.get("site_group","STARBASE"))
		var expected_origin := Vector3(10000.0,0.0,0.0) if site_group == "KENNEDY" else Vector3.ZERO
		expected_origin += facility_position
		var expected_ocean_center := facility_position + Vector3(1800.0,0.0,1800.0)
		if ocean_visual.position.distance_to(expected_ocean_center+Vector3(0.0,0.015,0.0)) > 0.1 or ocean_contact.position.distance_to(expected_ocean_center+Vector3(0.0,-0.25,0.0)) > 0.1:
			push_error("Offshore splashdown zone must follow the selected facility's local launch origin.")
			quit(1)
			return
		if active == null or active.site_id != facility_id:
			push_error("Selected facility %s did not receive its own active controller." % facility_id)
			quit(1)
			return
		if active.launch_enabled != bool(facility.get("launch_enabled",false)) or active.catch_enabled != bool(facility.get("catch_enabled",false)) or active.has_olm != bool(facility.get("has_olm",false)):
			push_error("Facility %s capability flags do not match the registry." % facility_id)
			quit(1)
			return
		if not is_equal_approx(active.tower_height_m,float(facility.get("tower_height_m",0.0))) or not is_equal_approx(active.catch_height_m,float(facility.get("catch_height_m",0.0))):
			push_error("Facility %s dimensions were not applied to its controller." % facility_id)
			quit(1)
			return
		if vehicle.launch_site_origin.distance_to(expected_origin) > 0.1 or active.global_position.distance_to(expected_origin) > 0.1:
			push_error("Facility %s controller and vehicle origin are not aligned." % facility_id)
			quit(1)
			return
		if facility_id != "KENNEDY" and facility_id != "STARBASE":
			var prototype: Node3D = scene.get("starbase_scenery").get_node(facility_id)
			var envelope := prototype.get_node("LaunchComplexCollisionEnvelope") as StaticBody3D
			if envelope == null or envelope.collision_layer != 0:
				push_error("Active prototype %s must disable its coarse envelope while its detailed controller is active." % facility_id)
				quit(1)
				return
			for child in prototype.get_children():
				if str(child.name).begins_with("TowerLeg") and child.visible:
					push_error("Active prototype %s still shows a duplicate static tower leg." % facility_id)
					quit(1)
					return
	vehicle.landing_destination_id = "OCEAN_SPLASHDOWN"
	scene.call("_restore_destination_target")
	if vehicle.target_position.distance_to(vehicle.launch_site_origin+Vector3(1800.0,0.0,1800.0)) > 0.1:
		push_error("Offshore splashdown target must be offset from the active facility's own launch origin.")
		quit(1)
		return
	vehicle.landing_destination_id = "LAUNCH_SITE"
	scene.call("_restore_destination_target")
	if not await scene.call("_set_launch_site","CATCH_TOWER_WEST",false):
		push_error("Catch-only facility must remain selectable.")
		quit(1)
		return
	var catch_facility: MechazillaOperations = scene.get("mechazilla")
	if catch_facility.launch_enabled or not catch_facility.catch_enabled or catch_facility.begin_countdown() or catch_facility.command("PREPARE"):
		push_error("Catch-only facility must support recovery while rejecting launch servicing and countdown.")
		quit(1)
		return
	await scene.call("_on_flight_plan_requested",{"type":"SUBORBITAL","launch_site_id":"CATCH_TOWER_WEST","destination_id":"LAUNCH_SITE"})
	scene.call("_on_launch_requested")
	if vehicle.autopilot_phase != "IDLE" or scene.get("mechazilla").site_id != "CATCH_TOWER_WEST":
		push_error("Recovery-only facilities must reject both flight-plan launch and direct launch requests.")
		quit(1)
		return
	if not await scene.call("_set_launch_site","KENNEDY",false) or not scene.get("kennedy_scenery").visible or absf(scene.get("site_root").position.x-10000.0) > 0.1:
		push_error("Kennedy selection must move the active site and reveal the VAB/SLS scenery.")
		quit(1)
		return
	if not await scene.call("_set_launch_site","OLM_COMPLEX_NORTH",true):
		push_error("Secondary OLM must remain selectable after Kennedy operations.")
		quit(1)
		return
	scene.call("_save_active_world","secondary_facility_persistence")
	scene.call("_exit_to_menu")
	await scene.call("_on_world_selected",0)
	var world1_restore_error := vehicle.global_position.distance_to(Vector3(15.0,325.0,-8.0))
	if scene.get("launch_site_id") != "STARBASE" or scene.get("kennedy_scenery").visible or world1_restore_error > 0.1 or not vehicle.freeze or not booster.freeze:
		push_error("Loading World 1 must restore its own Starbase location, vehicle position and frozen physics state; site=%s observed=%s expected=(15.000, 325.000, -8.000) error=%.3f ship_frozen=%s booster_frozen=%s Kennedy_visible=%s." % [str(scene.get("launch_site_id")),str(vehicle.global_position),world1_restore_error,str(vehicle.freeze),str(booster.freeze),str(scene.get("kennedy_scenery").visible)])
		quit(1)
		return
	scene.call("_exit_to_menu")
	await scene.call("_on_world_selected",1)
	booster = scene.get("booster") as SuperHeavyVehicle
	if booster == null:
		push_error("World 2 failed to restore its Super Heavy vehicle node.")
		quit(1)
		return
	var expected_world2_ship_position := Vector3(-1100.0,booster.global_position.y+booster.visual_overall_height+22.5,180.0)
	if scene.get("launch_site_id") != "OLM_COMPLEX_NORTH" or scene.get("kennedy_scenery").visible or vehicle.global_position.distance_to(expected_world2_ship_position) > 0.15:
		push_error("World 2 must independently restore its secondary OLM facility selection and seated Ship position; observed=%s expected=%s." % [str(vehicle.global_position),str(expected_world2_ship_position)])
		quit(1)
		return
	scene.call("_on_world_reset_requested",0)
	scene.call("_on_world_reset_requested",1)

	print("PASS: main scene, four Worlds, independent vehicle restore, V3 envelope, four flaps, six engines, thrust and variable-mass smoke test.")
	quit(0)
