extends SceneTree

const VehicleScene = preload("res://scenes/flight_vehicle.tscn")
const VariantCatalog = preload("res://scripts/vehicle_variant_catalog.gd")
const SequenceCatalog = preload("res://scripts/flight_sequence_catalog.gd")

var failures: Array[String] = []

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var catalog: Dictionary = VariantCatalog.load_catalog()
	var variants: Array = catalog.get("variants", [])
	_expect(variants.size() == 41, "Expected all 41 non-Starship variants.")
	var sequence_count := 0
	var seen := {}
	for item in variants:
		var identifier := str(item.get("id", ""))
		_expect(not identifier.is_empty() and not seen.has(identifier), "Variant IDs must be non-empty and unique.")
		seen[identifier] = true
		_expect(not item.get("research", {}).is_empty(), "Each variant must carry its own research provenance: " + identifier)
		_expect(not item.get("stages", []).is_empty(), "Each variant must have its own stage/module roster: " + identifier)
		_expect(item.get("flight_profiles", []).size() == item.get("flight_types", []).size(), "Every supported flight type must have its own autopilot profile: " + identifier)
		for flight_profile in item.get("flight_profiles", []):
			var sequence_id := identifier + ":" + str(flight_profile.get("flight_type_id", ""))
			var sequence: Dictionary = SequenceCatalog.load_variant_profile(identifier,str(flight_profile.get("flight_type_id","")))
			_expect(not sequence.is_empty(), "Every flight plan must resolve its own sequence profile: " + sequence_id)
			_expect(not sequence.get("sequence_template",{}).is_empty(), "Every flight plan must resolve a sequence template: " + sequence_id)
			sequence_count += 1
	_expect(sequence_count == 70, "Expected 70 non-Starship variant-bound mission profiles.")

	var starship_sequence: Dictionary = SequenceCatalog.load_variant_profile("starship_v3_solo_bellyflop_test","STARSHIP_HOP")
	_expect(starship_sequence.get("sequence_template",{}).get("maneuvers",[]).has("bellyflop_reorientation"), "Starship must have a dedicated bellyflop profile.")
	var saturn_sequence: Dictionary = SequenceCatalog.load_variant_profile("saturn_v_apollo","ORBITAL_INSERTION")
	_expect(not saturn_sequence.get("sequence_template",{}).get("maneuvers",[]).has("bellyflop_reorientation"), "Saturn V must not inherit Starship bellyflop behaviours.")
	_expect(saturn_sequence.get("sequence_template",{}).get("telemetry_samples",[]).size() == 18, "Saturn V Apollo 11 profile must retain published ascent telemetry samples.")
	_expect(saturn_sequence.get("sequence_template",{}).get("stage_transitions",[]).size() == 2, "Saturn V Apollo profile must carry both sourced stage transition gates.")
	var falcon_sequence: Dictionary = SequenceCatalog.load_variant_profile("falcon9_block5","BOOSTER_RECOVERY").get("sequence_template",{})
	_expect(falcon_sequence.get("maneuvers",[]).has("cold_gas_flip"), "Falcon 9 recovery profile must include its distinct booster flip.")
	_expect(falcon_sequence.get("maneuvers",[]).has("entry_burn"), "Falcon 9 recovery profile must include its entry burn.")
	var electron_sequence: Dictionary = SequenceCatalog.load_variant_profile("electron_recovery","EXPERIMENTAL_BOOSTER_RECOVERY").get("sequence_template",{})
	_expect(electron_sequence.get("maneuvers",[]).has("drogue_parachute"), "Electron recovery must use parachutes, not powered landing guidance.")
	var new_shepard_sequence: Dictionary = SequenceCatalog.load_variant_profile("new_shepard_crew","CREWED_SUBORBITAL")
	_expect(new_shepard_sequence.get("target_altitude_m") == 100000, "New Shepard crew profile must target the published 100 km Karman-line milestone.")
	var new_shepard_booster_sequence: Dictionary = SequenceCatalog.load_variant_profile("new_shepard_crew","BOOSTER_RECOVERY").get("sequence_template",{})
	_expect(new_shepard_booster_sequence.get("maneuvers",[]).has("vertical_powered_landing"), "New Shepard booster recovery must use vertical powered landing, not Falcon-style boostback.")
	var saturn: Dictionary = VariantCatalog.load_variant("saturn_v_apollo")
	_expect(saturn.get("stages", []).size() == 3, "Saturn V must retain S-IC, S-II and S-IVB.")
	_expect(not bool(saturn.get("stages", [])[0].get("landing_guidance", false)), "Saturn V S-IC must not receive landing guidance.")
	var falcon: Dictionary = VariantCatalog.load_variant("falcon9_block5")
	_expect(falcon.get("stages", []).size() == 2, "Falcon 9 Block 5 must retain two stages.")
	_expect(bool(falcon.get("stages", [])[0].get("landing_guidance", false)), "Falcon 9 Block 5 first stage must support recovery guidance.")
	_expect(not bool(falcon.get("stages", [])[1].get("landing_guidance", false)), "Falcon 9 second stage must not receive landing guidance.")
	var heavy: Dictionary = VariantCatalog.load_variant("falcon_heavy_block5")
	_expect(int(heavy.get("primary_stage_engine_count", 0)) == 27, "Falcon Heavy must have 27 first-stage engines.")
	var heavy_core_count := 0
	for stage in heavy.get("stages", []):
		if int(stage.get("stage_order", -1)) == 0: heavy_core_count += 1
	_expect(heavy_core_count == 3, "Falcon Heavy must retain three independent core modules.")
	var soyuz: Dictionary = VariantCatalog.load_variant("soyuz_2_1b")
	_expect(int(soyuz.get("primary_stage_engine_count", 0)) == 5, "Soyuz 2.1b must ignite four strap-ons and one central core.")
	var has_rd0124 := false
	for stage in soyuz.get("stages", []):
		if str(stage.get("engine", "")) == "RD-0124": has_rd0124 = true
	_expect(has_rd0124, "Soyuz 2.1b must use its own RD-0124 third-stage data.")
	var new_shepard: Dictionary = VariantCatalog.load_variant("new_shepard_crew")
	var has_capsule := false
	for stage in new_shepard.get("stages", []):
		if bool(stage.get("separate_body", false)) and str(stage.get("recovery_guidance", "")) == "CAPSULE_PARACHUTE": has_capsule = true
	_expect(has_capsule, "New Shepard capsule parachute return must be separate from booster landing.")
	var n1_test: Dictionary = VariantCatalog.load_variant("n1_3l")
	_expect(n1_test.get("flight_types",[]).has("HISTORICAL_TEST_FLIGHT"), "N1 flown test articles must use historical test profiles, not nominal orbital insertion.")
	_expect(not n1_test.get("flight_types",[]).has("ORBITAL_INSERTION"), "N1 test articles must not claim a successful orbital insertion.")
	var n1_profile: Dictionary = SequenceCatalog.load_variant_profile("n1_3l","HISTORICAL_TEST_FLIGHT")
	_expect(n1_profile.get("sequence_template",{}).get("evidence_level","") == "HISTORICAL_FLIGHT_HISTORY_NO_SUCCESSFUL_ORBITAL_TELEMETRY", "N1 historical test profile must explicitly record the lack of successful orbital telemetry.")
	var falcon_v11_profile: Dictionary = SequenceCatalog.load_variant_profile("falcon9_v1_1","BOOSTER_RECOVERY_TEST").get("sequence_template",{})
	_expect(falcon_v11_profile.get("evidence_level","") == "PUBLISHED_MISSION_TIMELINE_PLUS_FAMILY_RECOVERY_PROCEDURE", "Falcon 9 v1.1 recovery tests must not inherit Block 5 operational timing.")
	var photon_profile: Dictionary = SequenceCatalog.load_variant_profile("electron_photon","INTERPLANETARY_SPACECRAFT").get("sequence_template",{})
	_expect(photon_profile.get("maneuvers",[]).has("Photon_RCS_and_orbit_control"), "Electron Photon missions must use spacecraft-bus operations after separation.")
	var titan: Dictionary = VariantCatalog.load_variant("titan_ii_missile")
	_expect(titan.get("flight_types", []).has("BALLISTIC_TEST"), "Titan II missile must expose ballistic test.")
	_expect(not titan.get("flight_types", []).has("ORBITAL_INSERTION"), "Titan II missile must not expose orbital insertion.")
	var titan_ballistic: Dictionary = {}
	for profile in titan.get("flight_profiles", []):
		if str(profile.get("flight_type_id", "")) == "BALLISTIC_TEST": titan_ballistic = profile
	_expect(titan_ballistic.get("autopilot_modes", []).has("BALLISTIC_GUIDANCE"), "Titan II ballistic mission must expose ballistic guidance.")
	_expect(not titan_ballistic.get("autopilot_modes", []).has("BOOSTER_RECOVERY"), "Titan II ballistic mission must not expose booster landing guidance.")
	var haste: Dictionary = VariantCatalog.load_variant("haste")
	_expect(not haste.get("flight_types", []).has("ORBITAL_INSERTION"), "HASTE must not expose orbital insertion.")
	_expect(str(haste.get("flight_profiles", [])[0].get("trajectory_class", "")) == "SUBORBITAL", "HASTE must use a suborbital trajectory profile.")
	var ng9: Dictionary = VariantCatalog.load_variant("new_glenn_9x4")
	_expect(str(ng9.get("variant_status", "")) == "announced_future_configuration", "New Glenn 9x4 must remain announced, not flown.")
	_expect(not bool(ng9.get("stages", [])[0].get("landing_guidance", false)), "New Glenn 9x4 must not claim operational landing guidance.")
	for profile in ng9.get("flight_profiles", []):
		_expect(not profile.get("autopilot_modes", []).has("BOOSTER_RECOVERY"), "Announced New Glenn 9x4 must not expose operational booster landing autopilot.")
	var neutron: Dictionary = VariantCatalog.load_variant("neutron_revision_c_2025")
	_expect(neutron.get("stages", [])[0].get("thrust_each_n") == null, "Unpublished Archimedes thrust must remain unknown.")

	var vehicle := VehicleScene.instantiate() as FlightVehicle
	vehicle.set_meta("selected_variant_id", "saturn_v_apollo")
	root.add_child(vehicle)
	await process_frame
	await physics_frame
	_expect(vehicle.selected_variant_id == "saturn_v_apollo", "Runtime must load the selected variant before constructing visuals.")
	_expect(vehicle.engine_running.size() == 5, "Saturn V must construct five S-IC engines.")
	_expect(vehicle.active_stage_mass_accounting, "Apollo 11 Saturn V must enable sourced stage mass accounting.")
	_expect(is_equal_approx(vehicle.active_stage_dry_mass_kg,131036.0), "Apollo 11 S-IC separation dry/interstage mass must use postflight data.")
	_expect(is_equal_approx(vehicle.active_stage_propellant_remaining_kg,2147271.81), "Apollo 11 S-IC must start with its own stage propellant load.")
	_expect(vehicle._current_thrust_per_engine_n(50000.0) > vehicle._current_thrust_per_engine_n(0.0), "F-1 thrust must transition from sea-level to vacuum rating with altitude.")
	_expect(not vehicle._variant_landing_allowed(), "Expendable Saturn V must reject landing guidance.")
	_expect(vehicle.variant_config.get("stages", [])[0].get("dry_mass_kg") == 130422, "Saturn V S-IC must retain published stage dry mass.")
	_expect(vehicle.variant_config.get("stages", [])[0].get("usable_propellant_kg") == 2147271.81, "Saturn V S-IC must retain published usable propellant mass.")
	vehicle.start_planned_flight({"vehicle_variant_id":"saturn_v_apollo","flight_type":"ORBITAL_INSERTION","autopilot_mode":"ASCENT_AND_STAGING","target_altitude_m":150000.0})
	vehicle.global_position.y = 66765.0
	vehicle.mission_elapsed_s = 162.3
	vehicle._update_variant_flight(0.02,9.81,float(vehicle.config.engines.thrust_per_engine_n))
	_expect(vehicle.autopilot_phase == "STAGE_SEPARATION", "Ascent must enter stage separation at the transition.")
	vehicle.mission_elapsed_s = 166.2
	vehicle._update_variant_flight(1.1,9.81,float(vehicle.config.engines.thrust_per_engine_n))
	_expect(vehicle.active_stage_id == "S-II" and vehicle.active_stage_order == 1, "Saturn V must switch guidance from S-IC to S-II.")
	_expect(is_equal_approx(vehicle.dry_mass_kg,108999.0), "Apollo 11 S-IC and small interstage dry mass must be discarded at separation.")
	_expect(vehicle.active_stage_mass_accounting and is_equal_approx(vehicle.active_stage_dry_mass_kg,36250.2), "Apollo 11 S-II mass accounting must load its own stage dry mass.")
	vehicle.mission_elapsed_s = 192.3
	vehicle._advance_profile_events()
	_expect(is_equal_approx(vehicle.dry_mass_kg,105819.0), "Apollo 11 S-II aft interstage dry mass must be jettisoned at the second-plane separation event.")
	_expect(is_equal_approx(vehicle.propellant_remaining_kg,550524.59), "Apollo 11 S-II interstage propellant must be removed separately from stage propellant.")
	_expect(not vehicle._variant_landing_allowed(), "Upper stage must not inherit first-stage landing guidance.")
	vehicle.start_planned_flight({"vehicle_variant_id":"saturn_v_apollo","flight_type":"ORBITAL_INSERTION","autopilot_mode":"ASCENT_AND_STAGING","target_altitude_m":191000.0})
	vehicle.mission_elapsed_s = 135.2
	vehicle._advance_profile_events()
	_expect(not vehicle.engine_running[0] and vehicle.engine_running[1] and vehicle.engine_running[4], "Apollo 11 S-IC centre engine must cut off before its four outboard engines.")
	vehicle.mission_elapsed_s = 161.63
	vehicle._advance_profile_events()
	_expect(vehicle.get_running_engine_count() == 0, "Apollo 11 S-IC outboard engines must cut off at their own telemetry event.")
	_expect(vehicle.mach_1_reached and vehicle.max_q_reached, "Apollo 11 Mach 1 and maximum-Q telemetry events must be recorded.")
	vehicle.start_planned_flight({"vehicle_variant_id":"falcon9_block5","flight_type":"BOOSTER_RECOVERY","autopilot_mode":"BOOSTER_RECOVERY","target_altitude_m":80000.0})
	vehicle.mission_elapsed_s = 142.0
	vehicle._advance_profile_events()
	_expect(vehicle.autopilot_phase == "FLIP", "Falcon 9 Block 5 must execute its timed booster flip event.")
	vehicle.mission_elapsed_s = 152.0
	vehicle._advance_profile_events()
	_expect(vehicle.autopilot_phase == "BOOSTBACK" and vehicle.get_running_engine_count() > 0, "Falcon 9 Block 5 must start boostback at the mission event time.")
	vehicle.mission_elapsed_s = 206.0
	vehicle._advance_profile_events()
	_expect(vehicle.autopilot_phase == "ENTRY" and vehicle.get_running_engine_count() == 0, "Falcon 9 Block 5 must cut off boostback before entry guidance.");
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
	vehicle.start_planned_flight({"vehicle_variant_id":"new_shepard_crew","flight_type":"CREWED_SUBORBITAL","autopilot_mode":"ASCENT_AND_STAGING","target_altitude_m":100000.0})
	_expect(vehicle.selected_autopilot_mode == "ASCENT_AND_STAGING", "New Shepard full crew mission must begin with ascent guidance, not parachute descent.")
	_expect(vehicle.autopilot_phase == "ASCENT", "New Shepard crew mission must start from liftoff ascent.")
	vehicle._execute_profile_event({"action":"CAPSULE_SEPARATION"})
	_expect(vehicle.capsule_separated and vehicle.autopilot_phase == "BOOSTER_COAST", "New Shepard capsule separation must start booster coast without applying capsule parachutes to the booster.")
	vehicle._execute_profile_event({"action":"CAPSULE_PARACHUTE"})
	_expect(vehicle.capsule_parachute_deployed and vehicle.autopilot_phase == "BOOSTER_COAST", "New Shepard capsule parachute deployment must remain separate from booster guidance.")
	vehicle._execute_profile_event({"action":"CAPSULE_LANDED"})
	_expect(vehicle.capsule_landed and vehicle.autopilot_phase == "BOOSTER_COAST", "Capsule touchdown must not mark the booster as landed.")
	vehicle.start_planned_flight({"vehicle_variant_id":"new_shepard_crew","flight_type":"BOOSTER_RECOVERY","autopilot_mode":"BOOSTER_RECOVERY","target_altitude_m":100000.0})
	_expect(vehicle._variant_landing_allowed(), "New Shepard booster recovery must use its powered-landing-capable booster stage.")
	_expect(vehicle.active_flight_sequence_template.get("maneuvers",[]).has("vertical_powered_landing"), "New Shepard recovery must load its own family-specific sequence.")
	vehicle.start_planned_flight({"vehicle_variant_id":"n1_3l","flight_type":"HISTORICAL_TEST_FLIGHT","target_altitude_m":6000.0})
	_expect(vehicle.selected_autopilot_mode == "KORD_ENGINE_MONITORING", "N1 historical test profile must default to KORD engine-cluster monitoring.")
	_expect(vehicle.engine_running.size() == 30, "N1 Block A test profile must configure its thirty-engine cluster.")
	vehicle.queue_free()
	if failures.is_empty():
		print("PASS: variant research catalogue, stage-specific guidance, mission restrictions and stage sequence.")
		quit(0)
	else:
		for failure in failures: push_error(failure)
		quit(1)

func _expect(condition: bool, message: String) -> void:
	if not condition: failures.append(message)
