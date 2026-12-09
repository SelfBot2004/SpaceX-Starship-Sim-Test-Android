extends SceneTree

const Registry = preload("res://simulation/content_registry.gd")
const Simulator = preload("res://simulation/flight_simulator.gd")
const FlightStateProbe = preload("res://simulation/flight_state.gd")
var failures: Array[String] = []

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var registry = Registry.new()
	registry.load_all(false)
	_check(registry.packs.has("base"), "Base content pack loads")
	_check(registry.packs.has("saturn"), "Built-in Saturn V content pack loads after the base pack")
	var test_pad: Dictionary = registry.launchpads["base.starbase_pad_1"]
	var test_profile: Dictionary = registry.mission_profiles["base.profile.full_mission"]
	var test_pack_versions: Dictionary = registry.pack_versions_for_definitions([test_pad, test_profile])
	var saturn_pads: Array[String] = registry.launchpad_ids_for_rocket("saturn.apollo16_reference")
	_check(saturn_pads.has("saturn.kennedy_lc39a"), "Saturn V reference rocket is paired with Kennedy LC-39A")
	_check(registry.validate_configuration("saturn.apollo16_reference", "saturn.kennedy_lc39a", []).valid, "Apollo 16 Saturn V launch configuration validates")
	var saturn_runtime: Dictionary = registry.resolve_vehicle_variant_runtime("saturn.saturn_v")
	_check(bool(saturn_runtime.get("valid", false)) and saturn_runtime.get("runtime", {}).get("stages", []).size() == 4, "Saturn V catalogue assembly resolves all propulsion stages and Apollo payload")
	var saturn_pad: Dictionary = registry.launchpads["saturn.kennedy_lc39a"]
	var saturn_profile: Dictionary = registry.mission_profiles["saturn.apollo16_lunar_mission"]
	var saturn_pack_versions: Dictionary = registry.pack_versions_for_definitions([saturn_pad, saturn_profile])
	var saturn_simulator = Simulator.new()
	_check(saturn_simulator.configure_catalog_content("saturn.saturn_v", saturn_runtime.get("runtime", {}), saturn_pad, str(saturn_profile.id), saturn_profile.features, saturn_pack_versions), "Saturn V configures its researched assembly at Kennedy LC-39A")
	_check(saturn_simulator.selected_launchpad_id == "saturn.kennedy_lc39a" and saturn_simulator.stack.stages.size() == 4, "Saturn V live stack retains its Kennedy launch site and Apollo payload")
	var sic_runtime_stage = saturn_simulator.stack.stages[0]
	_check(is_equal_approx(sic_runtime_stage.thrust_sea_level_n, 34356850.0), "S-IC runtime uses exact Apollo 16 liftoff thrust at sea level")
	_check(is_equal_approx(sic_runtime_stage.thrust_vacuum_n, 40576160.0), "S-IC runtime uses the Apollo 16 center-engine-cutoff thrust endpoint separately")
	_check(is_equal_approx(sic_runtime_stage.specific_impulse_sea_level_s, 265.4) and is_equal_approx(sic_runtime_stage.specific_impulse_s, 304.1), "F-1 runtime keeps sea-level and vacuum specific impulse conditions separate")
	var s_ic_gravity_step: Dictionary = {}
	var s_ii_partial_step: Dictionary = {}
	var parking_orbit_step: Dictionary = {}
	var parking_orbit_coast_step: Dictionary = {}
	var tli_step: Dictionary = {}
	var post_tli_coast_step: Dictionary = {}
	for plan_step in saturn_simulator.flight_plan.steps:
		match str(plan_step.get("id", "")):
			"s_ic_gravity_turn":
				s_ic_gravity_step = plan_step
			"s_ii_ascent":
				s_ii_partial_step = plan_step
			"parking_orbit_insertion":
				parking_orbit_step = plan_step
			"parking_orbit_coast":
				parking_orbit_coast_step = plan_step
			"trans_lunar_injection":
				tli_step = plan_step
			"post_tli_coast_to_spacecraft_ejection":
				post_tli_coast_step = plan_step
	_check(is_equal_approx(float(s_ic_gravity_step.get("target_altitude_m", 0.0)), 69094.0) and is_equal_approx(float(s_ic_gravity_step.get("target_horizontal_speed_m_s", 0.0)), 2784.0) and is_equal_approx(float(s_ic_gravity_step.get("minimum_duration_s", 0.0)), 129.5), "Apollo 16 S-IC separation waits for published altitude, velocity and burn-time conditions")
	_check(str(s_ii_partial_step.get("action", "")) == "ORBITAL_INSERTION" and is_equal_approx(float(s_ii_partial_step.get("target_altitude_m", 0.0)), 174161.0) and is_equal_approx(float(s_ii_partial_step.get("target_horizontal_speed_m_s", 0.0)), 6980.0) and is_equal_approx(float(s_ii_partial_step.get("altitude_gain", 0.0)), 0.0025) and not bool(s_ii_partial_step.get("prograde_transfer", true)), "Apollo 16 S-II plan uses partial orbital insertion before S-IVB circularisation")
	_check(is_equal_approx(float(parking_orbit_step.get("target_altitude_m", 0.0)), 172914.0), "Apollo 16 parking orbit uses the published insertion altitude")
	_check(is_equal_approx(float(parking_orbit_coast_step.get("duration_s", 0.0)), 8500.29), "Apollo 16 parking-orbit coast is measured from orbit insertion to TLI ignition")
	_check(is_equal_approx(float(tli_step.get("target_horizontal_speed_m_s", 0.0)), 10840.0), "Apollo 16 TLI target reflects the published translunar injection velocity")
	_check(is_equal_approx(float(post_tli_coast_step.get("duration_s", 0.0)), 4796.68), "Apollo 16 spacecraft ejection follows the published post-TLI mission timeline")
	var sic_thrust_probe = FlightStateProbe.new()
	sic_thrust_probe.dry_mass_kg = 100000.0
	sic_thrust_probe.propellant_kg = 1000000.0
	sic_thrust_probe.thrust_sea_level_n = sic_runtime_stage.thrust_sea_level_n
	sic_thrust_probe.thrust_vacuum_n = sic_runtime_stage.thrust_vacuum_n
	sic_thrust_probe.specific_impulse_sea_level_s = sic_runtime_stage.specific_impulse_sea_level_s
	sic_thrust_probe.specific_impulse_s = sic_runtime_stage.specific_impulse_s
	sic_thrust_probe.step(0.1, 1.0, 0.0, Vector2.ZERO, -1.0, 0.0, 0.0)
	_check(is_equal_approx(sic_thrust_probe.last_effective_thrust_n, sic_runtime_stage.thrust_sea_level_n), "S-IC propulsion model uses liftoff thrust at sea-level density")
	sic_thrust_probe.position_m.y = 68400.0
	sic_thrust_probe.step(0.1, 1.0, 0.0, Vector2.ZERO, -1.0, 0.0, 0.0)
	_check(absf(sic_thrust_probe.last_effective_thrust_n - sic_runtime_stage.thrust_vacuum_n) < 10000.0, "S-IC propulsion model approaches the SA-511 center-engine-cutoff thrust endpoint at altitude")
	_check(saturn_profile.features.has("base.feature.flight_plan") and saturn_profile.features.has("base.feature.orbital_guidance"), "Saturn V Apollo profile enables flight planning and orbital guidance")
	_check(saturn_simulator.flight_plan.plan_id == "saturn.apollo16_lunar_mission" and saturn_simulator.flight_plan.steps.size() == 16, "Saturn V automatically loads the 16-step Apollo 16 parking-orbit and translunar-injection mission plan")
	var parking_orbit_plan_step: Dictionary = saturn_simulator.flight_plan.steps[8]
	var first_burn_cutoff_events: Array = parking_orbit_plan_step.get("engine_cutoff_events", [])
	_check(first_burn_cutoff_events.size() == 1 and is_equal_approx(float(first_burn_cutoff_events[0].get("mission_elapsed_s", 0.0)), 706.21), "Apollo 16 S-IVB first burn cutoff uses the NASA 706.21 s event")
	_check(is_equal_approx(float(parking_orbit_plan_step.get("velocity_tolerance_m_s", 0.0)), 2.0) and is_equal_approx(float(parking_orbit_plan_step.get("vertical_speed_tolerance_m_s", 0.0)), 2.0), "Apollo 16 parking orbit requires a coast-stable insertion state")
	_check(str(saturn_simulator.flight_plan.steps[9].get("id", "")) == "parking_orbit_event_coast" and is_equal_approx(float(saturn_simulator.flight_plan.steps[9].get("duration_s", 0.0)), 10.0), "Apollo 16 preserves the ten-second cutoff-to-orbit-insertion interval")
	var tli_cutoff_events: Array = saturn_simulator.flight_plan.steps[12].get("engine_cutoff_events", [])
	_check(tli_cutoff_events.size() == 1 and is_equal_approx(float(tli_cutoff_events[0].get("mission_elapsed_s", 0.0)), 9558.42), "Apollo 16 TLI cutoff uses the NASA 9558.42 s event")
	_check(str(saturn_simulator.flight_plan.steps[10].get("action", "")) == "COAST" and is_equal_approx(float(saturn_simulator.flight_plan.steps[10].get("duration_s", 0.0)), 8500.29) and is_equal_approx(float(saturn_simulator.flight_plan.steps[10].get("time_scale", 0.0)), 200.0), "Apollo 16 plan includes the researched S-IVB parking-orbit coast")
	_check(str(saturn_simulator.flight_plan.steps[11].get("action", "")) == "RESTART_ACTIVE_STAGE" and is_equal_approx(float(saturn_simulator.flight_plan.steps[12].get("target_horizontal_speed_m_s", 0.0)), 10840.0), "Apollo 16 plan restarts S-IVB for its prograde translunar-injection target")
	_check(saturn_simulator.start_plan() and saturn_simulator.current_step_index == 1 and saturn_simulator.stack.active_stage().engines_ignited, "Apollo 16 plan starts by igniting the S-IC and engaging the vertical ascent sequence")
	# The timed cutoff/staging sequence is exercised by the integrated mission below.
	# Do not jump altitude directly: Apollo stage events are mission-time gated.

	_check(is_equal_approx(saturn_simulator.stack.stages[0].height_m, 42.1) and saturn_simulator.stack.stages[2].attached_component_dimensions.size() == 1, "Saturn V visual geometry survives conversion into VehicleStage runtime objects")
	var saturn_restored = Simulator.new()
	_check(saturn_restored.from_dict(saturn_simulator.to_dict()) and is_equal_approx(saturn_restored.stack.stages[0].height_m, 42.1), "Saturn V geometry metadata persists across flight snapshots")
 
	var saturn_mission_simulator = Simulator.new()
	_check(saturn_mission_simulator.configure_catalog_content("saturn.saturn_v", saturn_runtime.get("runtime", {}), saturn_pad, str(saturn_profile.id), saturn_profile.features, saturn_pack_versions), "Fresh Saturn V simulator loads the Apollo 16 mission profile")
	_check(saturn_mission_simulator.start_plan(), "Apollo 16 end-to-end mission plan starts")
	var saturn_mission_trace: Array[Dictionary] = []
	var last_saturn_mission_step := -1
	for tick in range(30000):
		saturn_mission_simulator.step(0.1)
		if saturn_mission_simulator.current_step_index != last_saturn_mission_step:
			var active_saturn_stage = saturn_mission_simulator.stack.active_stage()
			var step_id := ""
			if saturn_mission_simulator.current_step_index < saturn_mission_simulator.flight_plan.steps.size():
				step_id = str(saturn_mission_simulator.flight_plan.steps[saturn_mission_simulator.current_step_index].get("id", ""))
			saturn_mission_trace.append({
				"time_s": saturn_mission_simulator.vehicle.simulation_time_s,
				"step_index": saturn_mission_simulator.current_step_index,
				"step_id": step_id,
				"altitude_m": saturn_mission_simulator.vehicle.position_m.y,
				"horizontal_speed_m_s": saturn_mission_simulator.vehicle.velocity_m_s.x,
				"vertical_speed_m_s": saturn_mission_simulator.vehicle.velocity_m_s.y,
				"active_stage_id": active_saturn_stage.stage_id if active_saturn_stage != null else "NONE",
				"active_stage_propellant_kg": active_saturn_stage.propellant_mass_kg if active_saturn_stage != null else 0.0
			})
			last_saturn_mission_step = saturn_mission_simulator.current_step_index
		if not saturn_mission_simulator.plan_error.is_empty():
			break
		if not saturn_mission_simulator.plan_running:
			break
		var active_stage_for_fuel_check = saturn_mission_simulator.stack.active_stage()
		if active_stage_for_fuel_check != null and active_stage_for_fuel_check.engines_ignited and active_stage_for_fuel_check.propellant_mass_kg <= 0.0:
			saturn_mission_simulator._advance_plan_if_complete()
			if saturn_mission_simulator.current_step_index == last_saturn_mission_step:
				break
	var saturn_event_names: Array[String] = []
	var saw_sic_separation := false
	var saw_sii_separation := false
	var saw_sivb_separation := false
	var saw_sivb_restart := false
	var saw_parking_orbit_coast := false
	var saw_super_heavy_ground_contact := false
	var completed_orbital_insertions := 0
	for saturn_event in saturn_mission_simulator.stack.events:
		var event_name := str(saturn_event.get("event", ""))
		saturn_event_names.append(event_name)
		if event_name == "STAGE_SEPARATION":
			var separated_stage_id := str(saturn_event.get("separated_stage", ""))
			saw_sic_separation = saw_sic_separation or separated_stage_id == "stage.saturn_v.s_ic"
			saw_sii_separation = saw_sii_separation or separated_stage_id == "stage.saturn_v.s_ii"
			saw_sivb_separation = saw_sivb_separation or separated_stage_id == "stage.saturn_v.s_ivb"
		if event_name == "ENGINE_RESTART" and str(saturn_event.get("stage_id", "")) == "stage.saturn_v.s_ivb":
			saw_sivb_restart = true
		if event_name == "COAST_COMPLETE":
			saw_parking_orbit_coast = true
		if event_name == "SUPER_HEAVY_GROUND_CONTACT_BEFORE_CATCH":
			saw_super_heavy_ground_contact = true
		if event_name == "ORBITAL_INSERTION_COMPLETE":
			completed_orbital_insertions += 1
	var final_saturn_stage = saturn_mission_simulator.stack.active_stage()
	var saturn_payload_active: bool = saturn_mission_simulator.stack.active_stage_index == 3 and final_saturn_stage != null and final_saturn_stage.stage_role == "payload"
	var saturn_mission_complete: bool = not saturn_mission_simulator.plan_running and saturn_mission_simulator.plan_error.is_empty() and saturn_mission_simulator.current_step_index == saturn_mission_simulator.flight_plan.steps.size() - 1
	var saturn_mission_report := {
		"mission_complete": saturn_mission_complete,
		"current_step_index": saturn_mission_simulator.current_step_index,
		"step_count": saturn_mission_simulator.flight_plan.steps.size(),
		"plan_error": saturn_mission_simulator.plan_error,
		"simulation_time_s": saturn_mission_simulator.vehicle.simulation_time_s,
		"altitude_m": saturn_mission_simulator.vehicle.position_m.y,
		"velocity_m_s": [saturn_mission_simulator.vehicle.velocity_m_s.x, saturn_mission_simulator.vehicle.velocity_m_s.y],
		"active_stage_id": final_saturn_stage.stage_id if final_saturn_stage != null else "NONE",
		"active_stage_propellant_kg": final_saturn_stage.propellant_mass_kg if final_saturn_stage != null else 0.0,
		"active_stage_thrust_vacuum_n": final_saturn_stage.available_thrust_n() if final_saturn_stage != null else 0.0,
		"plan_running": saturn_mission_simulator.plan_running,
		"orbital_guidance_active": saturn_mission_simulator.orbital_guidance_active,
		"payload_active": saturn_payload_active,
		"s_ivb_restart_count": saturn_mission_simulator.stack.stages[2].engine_restart_count,
		"saw_sic_separation": saw_sic_separation,
		"saw_sii_separation": saw_sii_separation,
		"saw_sivb_separation": saw_sivb_separation,
		"saw_sivb_restart": saw_sivb_restart,
		"saw_parking_orbit_coast": saw_parking_orbit_coast,
		"orbital_insertions_completed": completed_orbital_insertions,
		"events": saturn_event_names,
		"trace": saturn_mission_trace
	}
	print("SATURN_V_APOLLO16_MISSION_REPORT=" + JSON.stringify(saturn_mission_report))
	_check(saw_sic_separation and saw_sii_separation and saw_sivb_separation, "Apollo 16 mission executes all three Saturn V stage separations")
	_check(saw_parking_orbit_coast and completed_orbital_insertions >= 3, "Apollo 16 mission completes S-II insertion, parking orbit insertion, coast and TLI")
	_check(absf(saturn_mission_simulator.vehicle.simulation_time_s - 14355.1) < 30.0, "Apollo 16 mission reaches the published CSM/LM ejection time after TLI")
	_check(not saw_super_heavy_ground_contact, "Expendable Saturn stages are not misclassified as Super Heavy recovery failures")
	_check(saw_sivb_restart and saturn_mission_simulator.stack.stages[2].engine_restart_count == 1, "Apollo 16 mission performs one valid S-IVB restart for TLI")
	_check(saturn_payload_active, "Apollo 16 mission separates the spacecraft payload from S-IVB")
	_check(saturn_mission_complete, "Apollo 16 Saturn V mission reaches its final cutoff with no plan error")


	_check(registry.rocket_ids().has("base.starship_super_heavy"), "Base Starship/Super Heavy rocket is registered")
	var pads: Array[String] = registry.launchpad_ids_for_rocket("base.starship_super_heavy")
	_check(pads.has("base.starbase_pad_1") and pads.has("base.starbase_pad_2"), "Both Starbase pads are compatible with the base rocket")
	var defaults: Array[String] = registry.default_features_for_rocket("base.starship_super_heavy")
	_check(registry.validate_configuration("base.starship_super_heavy", "base.starbase_pad_1", defaults).valid, "Default mission features validate on Pad 1")
	_check(registry.validate_configuration("base.starship_super_heavy", "base.starbase_pad_2", defaults).valid, "Default mission features validate on Pad 2")
	_check(not registry.validate_configuration("missing.rocket", "base.starbase_pad_1", []).valid, "Unknown rocket is rejected")
	_check(not registry.validate_configuration("base.starship_super_heavy", "missing.pad", []).valid, "Unknown launchpad is rejected")
	var missing_dependency := defaults.duplicate()
	missing_dependency.erase("base.feature.autopilot")
	_check(not registry.validate_configuration("base.starship_super_heavy", "base.starbase_pad_1", missing_dependency).valid, "Feature dependency prevents an invalid configuration")
	_check(registry.feature_ids_for_configuration("base.starship_super_heavy", "base.starbase_pad_1").size() == registry.features.size(), "Compatible feature catalog is exposed to the flight planner")
	_check(registry.mission_profile_ids_for_configuration("base.starship_super_heavy", "base.starbase_pad_1").has("base.profile.full_mission") and not registry.mission_profile_ids_for_configuration("base.starship_super_heavy", "base.starbase_pad_1").has("saturn.apollo16_lunar_mission"), "Only compatible mission profiles are exposed for the selected rocket and pad")

	var neutron_runtime: Dictionary = registry.resolve_vehicle_variant_runtime("neutron.revision_c_2025")
	_check(not bool(neutron_runtime.get("valid", true)), "Neutron catalogue selection is blocked from simulation while physical stage data is incomplete")
	_check(str(neutron_runtime.get("reason", "")).contains("dry_mass_kg"), "Registry explains the exact missing Neutron runtime data")
	var synthetic_runtime := {
		"ready": true,
		"variant_id": "test.complete_vehicle",
		"stages": [{
			"stage_id": "test.complete_stage",
			"display_name": "Complete Test Stage",
			"dry_mass_kg": 1000.0,
			"propellant_mass_kg": 5000.0,
			"thrust_n": 100000.0,
			"specific_impulse_s": 300.0,
			"engine_count": 1
		}]
	}
	var catalog_simulator = Simulator.new()
	_check(catalog_simulator.configure_catalog_content("test.complete_vehicle", synthetic_runtime, test_pad, str(test_profile.id), test_profile.features, test_pack_versions), "Simulator builds a real stage stack from a complete catalogue runtime report")
	_check(catalog_simulator.selected_vehicle_variant_id == "test.complete_vehicle" and catalog_simulator.stack.stages.size() == 1, "Catalogue vehicle identity and assembled stage persist in simulator state")
	var catalog_restored = Simulator.new()
	_check(catalog_restored.from_dict(catalog_simulator.to_dict()) and catalog_restored.selected_vehicle_variant_id == "test.complete_vehicle", "Catalogue vehicle variant identity survives save/load")
	_check(not Simulator.new().configure_catalog_content("neutron.revision_c_2025", {"ready": false, "variant_id": "neutron.revision_c_2025", "stages": []}, test_pad, str(test_profile.id), test_profile.features, test_pack_versions), "Simulator rejects incomplete catalogue runtime reports");

	var bad_manifest: Dictionary = {"schema_version": 1, "api_version": 1, "pack_id": "unsafe", "scripts": ["res://evil.gd"], "rockets": [], "launchpads": [], "features": [], "mission_profiles": []}
	_check(not registry._validate_manifest(bad_manifest).valid, "Executable scripts are rejected from content packs")
	var bad_namespace: Dictionary = {"schema_version": 1, "api_version": 1, "pack_id": "thirdparty", "rockets": [{"id": "base.injected"}], "launchpads": [], "features": [], "mission_profiles": []}
	_check(not registry._validate_manifest(bad_namespace).valid, "Pack IDs must be namespaced to prevent content collisions")
	var simulator = Simulator.new()
	var rocket: Dictionary = registry.rockets["base.starship_super_heavy"]
	var pad: Dictionary = registry.launchpads["base.starbase_pad_1"]
	var profile: Dictionary = registry.mission_profiles["base.profile.full_mission"]
	var pack_versions: Dictionary = registry.pack_versions_for_definitions([rocket, pad, profile])
	_check(pack_versions.get("base", "") == "1.0.0", "Selected content definitions resolve their pack versions")
	_check(simulator.configure_content(rocket, pad, str(profile.id), profile.features, pack_versions), "Flight simulator accepts a validated rocket/pad/feature loadout")
	_check(simulator.stack.stages.size() == 2, "Selected rocket stage stack is instantiated from pack data")
	_check(simulator.selected_launchpad_id == "base.starbase_pad_1", "Selected launchpad is stored in the simulator")
	_check(simulator.selected_ship_tower_id == "tower_1_pad_1" and simulator.selected_booster_tower_id == "tower_1_pad_1", "Selected launchpad sets the initial catch tower target")
	var restored = Simulator.new()
	_check(restored.from_dict(simulator.to_dict()), "Content loadout survives flight snapshot save/load")
	_check(restored.selected_rocket_id == "base.starship_super_heavy" and restored.selected_launchpad_id == "base.starbase_pad_1", "Rocket and launchpad IDs persist across save/load")
	_check(restored.selected_content_pack_versions.get("base", "") == "1.0.0", "Selected content pack version provenance persists across save/load")
	_check(restored.has_feature("base.feature.tower_catch"), "Selected mission feature set persists across save/load")

	var ascent_simulator = Simulator.new()
	var ascent_profile: Dictionary = registry.mission_profiles["base.profile.core_ascent"]
	var ascent_features: Array = ascent_profile.features.duplicate()
	ascent_features.append("base.feature.flight_plan")
	_check(ascent_simulator.configure_content(rocket, pad, str(ascent_profile.id), ascent_features, pack_versions), "Core ascent feature profile can be selected with the flight-plan interface enabled")
	_check(not ascent_simulator.start_plan(), "Flight plan requiring disabled orbital/recovery modules is rejected")
	_check(ascent_simulator.plan_error.contains("requires"), "Rejected plan explains the missing module")
	_check(not ascent_simulator.fail_active_engine(0), "Disabled engine-failure module cannot inject a failure")
	if failures.is_empty():
		print("CONTENT REGISTRY TESTS PASSED")
		quit(0)
		return
	for failure in failures:
		push_error(failure)
	quit(1)

func _check(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
