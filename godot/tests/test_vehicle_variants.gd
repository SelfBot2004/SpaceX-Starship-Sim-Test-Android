extends SceneTree

const VehicleScene = preload("res://scenes/flight_vehicle.tscn")
const VariantCatalog = preload("res://scripts/vehicle_variant_catalog.gd")

var failures: Array[String] = []

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var catalog := VariantCatalog.load_catalog()
	var variants: Array = catalog.get("variants", [])
	_expect(variants.size() == 41, "Expected all 41 non-Starship variants.")
	var seen := {}
	for item in variants:
		var identifier := str(item.get("id", ""))
		_expect(not identifier.is_empty() and not seen.has(identifier), "Variant IDs must be non-empty and unique.")
		seen[identifier] = true
		_expect(not item.get("research", {}).is_empty(), "Each variant must carry its own research provenance: " + identifier)
		_expect(not item.get("stages", []).is_empty(), "Each variant must have its own stage/module roster: " + identifier)
		_expect(item.get("flight_profiles", []).size() == item.get("flight_types", []).size(), "Every supported flight type must have its own autopilot profile: " + identifier)

	var saturn := VariantCatalog.load_variant("saturn_v_apollo")
	_expect(saturn.get("stages", []).size() == 3, "Saturn V must retain S-IC, S-II and S-IVB.")
	_expect(not bool(saturn.get("stages", [])[0].get("landing_guidance", false)), "Saturn V S-IC must not receive landing guidance.")
	var falcon := VariantCatalog.load_variant("falcon9_block5")
	_expect(falcon.get("stages", []).size() == 2, "Falcon 9 Block 5 must retain two stages.")
	_expect(bool(falcon.get("stages", [])[0].get("landing_guidance", false)), "Falcon 9 Block 5 first stage must support recovery guidance.")
	_expect(not bool(falcon.get("stages", [])[1].get("landing_guidance", false)), "Falcon 9 second stage must not receive landing guidance.")
	var heavy := VariantCatalog.load_variant("falcon_heavy_block5")
	_expect(int(heavy.get("primary_stage_engine_count", 0)) == 27, "Falcon Heavy must have 27 first-stage engines.")
	var heavy_core_count := 0
	for stage in heavy.get("stages", []):
		if int(stage.get("stage_order", -1)) == 0: heavy_core_count += 1
	_expect(heavy_core_count == 3, "Falcon Heavy must retain three independent core modules.")
	var soyuz := VariantCatalog.load_variant("soyuz_2_1b")
	_expect(int(soyuz.get("primary_stage_engine_count", 0)) == 5, "Soyuz 2.1b must ignite four strap-ons and one central core.")
	var has_rd0124 := false
	for stage in soyuz.get("stages", []):
		if str(stage.get("engine", "")) == "RD-0124": has_rd0124 = true
	_expect(has_rd0124, "Soyuz 2.1b must use its own RD-0124 third-stage data.")
	var new_shepard := VariantCatalog.load_variant("new_shepard_crew")
	var has_capsule := false
	for stage in new_shepard.get("stages", []):
		if bool(stage.get("separate_body", false)) and str(stage.get("recovery_guidance", "")) == "CAPSULE_PARACHUTE": has_capsule = true
	_expect(has_capsule, "New Shepard capsule parachute return must be separate from booster landing.")
	var titan := VariantCatalog.load_variant("titan_ii_missile")
	_expect(titan.get("flight_types", []).has("BALLISTIC_TEST"), "Titan II missile must expose ballistic test.")
	_expect(not titan.get("flight_types", []).has("ORBITAL_INSERTION"), "Titan II missile must not expose orbital insertion.")
	var titan_ballistic: Dictionary = {}
	for profile in titan.get("flight_profiles", []):
		if str(profile.get("flight_type_id", "")) == "BALLISTIC_TEST": titan_ballistic = profile
	_expect(titan_ballistic.get("autopilot_modes", []).has("BALLISTIC_GUIDANCE"), "Titan II ballistic mission must expose ballistic guidance.")
	_expect(not titan_ballistic.get("autopilot_modes", []).has("BOOSTER_RECOVERY"), "Titan II ballistic mission must not expose booster landing guidance.")
	var haste := VariantCatalog.load_variant("haste")
	_expect(not haste.get("flight_types", []).has("ORBITAL_INSERTION"), "HASTE must not expose orbital insertion.")
	_expect(str(haste.get("flight_profiles", [])[0].get("trajectory_class", "")) == "SUBORBITAL", "HASTE must use a suborbital trajectory profile.")
	var ng9 := VariantCatalog.load_variant("new_glenn_9x4")
	_expect(str(ng9.get("variant_status", "")) == "announced_future_configuration", "New Glenn 9x4 must remain announced, not flown.")
	_expect(not bool(ng9.get("stages", [])[0].get("landing_guidance", false)), "New Glenn 9x4 must not claim operational landing guidance.")
	for profile in ng9.get("flight_profiles", []):
		_expect(not profile.get("autopilot_modes", []).has("BOOSTER_RECOVERY"), "Announced New Glenn 9x4 must not expose operational booster landing autopilot.")
	var neutron := VariantCatalog.load_variant("neutron_revision_c_2025")
	_expect(neutron.get("stages", [])[0].get("thrust_each_n") == null, "Unpublished Archimedes thrust must remain unknown.")

	var vehicle := VehicleScene.instantiate() as FlightVehicle
	vehicle.set_meta("selected_variant_id", "saturn_v_apollo")
	root.add_child(vehicle)
	await process_frame
	await physics_frame
	_expect(vehicle.selected_variant_id == "saturn_v_apollo", "Runtime must load the selected variant before constructing visuals.")
	_expect(vehicle.engine_running.size() == 5, "Saturn V must construct five S-IC engines.")
	_expect(not vehicle._variant_landing_allowed(), "Expendable Saturn V must reject landing guidance.")
	_expect(vehicle.variant_config.get("stages", [])[0].get("dry_mass_kg") == 130641, "Saturn V S-IC must retain published stage dry mass.")
	_expect(vehicle.variant_config.get("stages", [])[0].get("usable_propellant_kg") == 2114639, "Saturn V S-IC must retain published usable propellant mass.")
	vehicle.start_planned_flight({"vehicle_variant_id":"saturn_v_apollo","flight_type":"ORBITAL_INSERTION","autopilot_mode":"ASCENT_AND_STAGING","target_altitude_m":150000.0})
	vehicle.global_position.y = 6025.0
	vehicle._update_variant_flight(0.02,9.81,float(vehicle.config.engines.thrust_per_engine_n))
	_expect(vehicle.autopilot_phase == "STAGE_SEPARATION", "Ascent must enter stage separation at the transition.")
	vehicle._update_variant_flight(1.1,9.81,float(vehicle.config.engines.thrust_per_engine_n))
	_expect(vehicle.active_stage_id == "S-II" and vehicle.active_stage_order == 1, "Saturn V must switch guidance from S-IC to S-II.")
	_expect(not vehicle._variant_landing_allowed(), "Upper stage must not inherit first-stage landing guidance.")
	vehicle.start_planned_flight({"vehicle_variant_id":"falcon9_block5","flight_type":"BOOSTER_RECOVERY","autopilot_mode":"BOOSTER_RECOVERY","target_altitude_m":6000.0})
	_expect(vehicle.selected_variant_id == "falcon9_block5", "Planner must select exact Falcon 9 block.")
	_expect(vehicle.engine_running.size() == 9, "Falcon 9 Block 5 must load nine first-stage engines.")
	_expect(vehicle._variant_landing_allowed(), "Falcon 9 Block 5 recovery guidance must be enabled on first stage.")
	vehicle.start_planned_flight({"vehicle_variant_id":"falcon9_block5","flight_type":"BOOSTER_RECOVERY","autopilot_mode":"STARSHIP_FULL","target_altitude_m":6000.0})
	_expect(vehicle.selected_autopilot_mode == "ASCENT_AND_STAGING" or vehicle.selected_autopilot_mode == "BOOSTER_RECOVERY", "Unsupported autopilot must be replaced by a mode valid for the selected variant mission.")
	_expect(vehicle._variant_landing_allowed(), "Validated Falcon 9 recovery profile must retain first-stage landing guidance.")
	vehicle.active_stage_order = 1
	_expect(not vehicle._variant_landing_allowed(), "Falcon 9 upper stage must not inherit booster recovery guidance.")
	vehicle.start_planned_flight({"vehicle_variant_id":"falcon_heavy_block5","flight_type":"SIDE_BOOSTER_RECOVERY","autopilot_mode":"MULTI_CORE_RECOVERY","target_altitude_m":6000.0})
	_expect(vehicle.engine_running.size() == 18, "Falcon Heavy side-booster recovery profile must use only the two side cores.")
	_expect(vehicle._variant_landing_allowed(), "Side booster recovery must enable guidance for side cores.")
	vehicle.start_planned_flight({"vehicle_variant_id":"falcon_heavy_block5","flight_type":"CENTRE_CORE_RECOVERY","autopilot_mode":"MULTI_CORE_RECOVERY","target_altitude_m":6000.0})
	_expect(vehicle.engine_running.size() == 9, "Falcon Heavy centre-core recovery profile must use only the centre core.")
	_expect(vehicle._variant_landing_allowed(), "Centre-core recovery must enable guidance for the centre core only.")
	vehicle.queue_free()
	if failures.is_empty():
		print("PASS: variant research catalogue, stage-specific guidance, mission restrictions and stage sequence.")
		quit(0)
	else:
		for failure in failures: push_error(failure)
		quit(1)

func _expect(condition: bool, message: String) -> void:
	if not condition: failures.append(message)
