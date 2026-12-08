extends SceneTree

const VehicleScene = preload("res://scenes/flight_vehicle.tscn")
const VariantCatalog = preload("res://scripts/vehicle_variant_catalog.gd")

var failures: Array[String] = []

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var catalog := VariantCatalog.load_catalog()
	_expect(catalog.get("variants", []).size() == 41, "All 41 researched non-Starship variants must be registered.")
	var saturn := VariantCatalog.load_variant("saturn_v_apollo")
	_expect(saturn.get("stages", []).size() == 3, "Saturn V must retain its three distinct propulsion stages.")
	_expect(not bool(saturn.get("stages", [])[0].get("landing_guidance", false)), "Saturn V S-IC must not receive landing guidance.")
	var falcon := VariantCatalog.load_variant("falcon9_block5")
	_expect(falcon.get("stages", []).size() == 2, "Falcon 9 Block 5 must retain separate first and second stages.")
	_expect(bool(falcon.get("stages", [])[0].get("landing_guidance", false)), "Falcon 9 Block 5 first stage must support mission-selected recovery guidance.")
	_expect(not bool(falcon.get("stages", [])[1].get("landing_guidance", false)), "Falcon 9 second stage must not receive booster landing guidance.")
	var heavy := VariantCatalog.load_variant("falcon_heavy_block5")
	_expect(heavy.get("primary_stage_engine_count") == 27, "Falcon Heavy must model 27 first-stage engines across three cores.")
	_expect(heavy.get("stages", []).filter(func(stage): return int(stage.get("stage_order", -1)) == 0).size() == 3, "Falcon Heavy side and centre cores must be distinct stage modules.")
	var soyuz := VariantCatalog.load_variant("soyuz_2_1b")
	_expect(soyuz.get("primary_stage_engine_count") == 5, "Soyuz 2.1b must ignite four strap-on boosters and one central core together.")
	_expect(soyuz.get("stages", []).any(func(stage): return stage.get("engine") == "RD-0124"), "Soyuz 2.1b must use its own RD-0124 third-stage data.")
	var new_shepard := VariantCatalog.load_variant("new_shepard_crew")
	_expect(new_shepard.get("stages", []).any(func(stage): return bool(stage.get("separate_body", false)) and stage.get("recovery_guidance") == "CAPSULE_PARACHUTE"), "New Shepard capsule parachute return must be a separate body/controller from booster landing.")
	var titan := VariantCatalog.load_variant("titan_ii_missile")
	_expect(titan.get("flight_types", []).has("BALLISTIC_TEST"), "Titan II missile must expose ballistic test flight type.")
	_expect(not titan.get("flight_types", []).has("ORBITAL_INSERTION"), "Titan II missile must not expose orbital insertion.")
	var haste := VariantCatalog.load_variant("haste")
	_expect(not haste.get("flight_types", []).has("ORBITAL_INSERTION"), "HASTE must not expose orbital insertion.")
	var ng9 := VariantCatalog.load_variant("new_glenn_9x4")
	_expect(ng9.get("variant_status") == "announced_future_configuration", "New Glenn 9x4 must remain an announced configuration.")
	_expect(not bool(ng9.get("stages", [])[0].get("landing_guidance", false)), "Unflown New Glenn 9x4 recovery design must not be presented as operational landing guidance.")
	var neutron := VariantCatalog.load_variant("neutron_revision_c_2025")
	_expect(neutron.get("stages", [])[0].get("thrust_each_n") == null, "Unpublished Archimedes thrust must remain unknown rather than fabricated.")

	var vehicle := VehicleScene.instantiate() as FlightVehicle
	vehicle.set_meta("selected_variant_id", "saturn_v_apollo")
	root.add_child(vehicle)
	await process_frame
	await physics_frame
	_expect(vehicle.selected_variant_id == "saturn_v_apollo", "Vehicle must load the selected variant before constructing its model.")
	_expect(vehicle.engine_running.size() == 5, "Saturn V visual/engine roster must use five S-IC engines.")
	_expect(not vehicle._variant_landing_allowed(), "Expendable Saturn V must reject landing guidance.")
	vehicle.start_planned_flight({"vehicle_variant_id":"saturn_v_apollo","flight_type":"ORBITAL_INSERTION","autopilot_mode":"ASCENT_AND_STAGING","target_altitude_m":150000.0})
	vehicle.global_position.y = 6025.0
	vehicle._update_variant_flight(0.02,9.81,vehicle.config.engines.thrust_per_engine_n)
	_expect(vehicle.autopilot_phase == "STAGE_SEPARATION", "Orbital ascent must insert a stage-separation guidance event at the stage transition.")
	vehicle._update_variant_flight(1.1,9.81,vehicle.config.engines.thrust_per_engine_n)
	_expect(vehicle.active_stage_id == "S-II" and vehicle.active_stage_order == 1, "Saturn V guidance must switch from S-IC to S-II after stage separation.")
	_expect(not vehicle._variant_landing_allowed(), "Upper stage must not inherit first-stage landing guidance.")
	vehicle.start_planned_flight({"vehicle_variant_id":"falcon9_block5","flight_type":"BOOSTER_RECOVERY","autopilot_mode":"BOOSTER_RECOVERY","target_altitude_m":6000.0})
	_expect(vehicle.selected_variant_id == "falcon9_block5", "Flight planner must switch the runtime to the exact Falcon 9 block.")
	_expect(vehicle.engine_running.size() == 9, "Falcon 9 Block 5 must load its nine-engine first-stage roster.")
	_expect(vehicle._variant_landing_allowed(), "Falcon 9 Block 5 recovery guidance must be enabled for its first stage.")
	vehicle.active_stage_order = 1
	_expect(not vehicle._variant_landing_allowed(), "Falcon 9 upper stage must not inherit booster recovery guidance.")
	vehicle.start_planned_flight({"vehicle_variant_id":"saturn_v_apollo","flight_type":"LUNAR_INJECTION","autopilot_mode":"ASCENT_AND_STAGING","target_altitude_m":150000.0})
	_expect(not vehicle._variant_landing_allowed(), "Switching back to Saturn V must remove the Falcon booster landing controller.")
	vehicle.queue_free()
	if failures.is_empty():
		print("PASS: 41 variant records, per-variant stage rosters, mission compatibility and stage-gated recovery guidance.")
		quit(0)
	else:
		for failure in failures: push_error(failure)
		quit(1)

func _expect(condition: bool, message: String) -> void:
	if not condition: failures.append(message)
