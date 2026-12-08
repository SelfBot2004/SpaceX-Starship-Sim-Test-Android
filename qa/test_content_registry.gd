extends SceneTree

const Registry = preload("res://simulation/content_registry.gd")
const Simulator = preload("res://simulation/flight_simulator.gd")
var failures: Array[String] = []

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var registry = Registry.new()
	print("CONTENT_REGISTRY_PROGRESS: loading packs and vehicle catalog")
	registry.load_all(false)
	print("CONTENT_REGISTRY_PROGRESS: packs and vehicle catalog loaded")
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
	_check(saturn_profile.features.has("base.feature.flight_plan") and saturn_profile.features.has("base.feature.orbital_guidance"), "Saturn V Apollo profile enables flight planning and orbital guidance")
	_check(saturn_simulator.flight_plan.plan_id == "saturn.apollo16_lunar_mission" and saturn_simulator.flight_plan.steps.size() == 16, "Saturn V automatically loads the 16-step Apollo 16 parking-orbit and translunar-injection mission plan")
	_check(str(saturn_simulator.flight_plan.steps[10].get("action", "")) == "COAST" and is_equal_approx(float(saturn_simulator.flight_plan.steps[10].get("duration_s", 0.0)), 9217.0), "Apollo 16 plan includes the researched S-IVB parking-orbit coast")
	_check(str(saturn_simulator.flight_plan.steps[11].get("action", "")) == "RESTART_ACTIVE_STAGE" and is_equal_approx(float(saturn_simulator.flight_plan.steps[12].get("target_horizontal_speed_m_s", 0.0)), 10850.0), "Apollo 16 plan restarts S-IVB for its prograde translunar-injection target")
	_check(saturn_simulator.start_plan() and saturn_simulator.current_step_index == 1 and saturn_simulator.stack.active_stage().engines_ignited, "Apollo 16 plan starts by igniting the S-IC and engaging the vertical ascent sequence")
	print("CONTENT_REGISTRY_PROGRESS: Apollo 16 plan started")
	saturn_simulator.vehicle.position_m.y = 1500.0
	saturn_simulator._advance_plan_if_complete()
	_check(saturn_simulator.current_step_index == 2, "Apollo 16 plan advances from vertical ascent into the S-IC gravity turn")
	saturn_simulator.vehicle.position_m.y = 61000.0
	saturn_simulator._advance_plan_if_complete()
	_check(saturn_simulator.stack.active_stage_index == 1 and saturn_simulator.stack.active_stage().engines_ignited, "Apollo 16 plan separates S-IC and ignites S-II")
	saturn_simulator.vehicle.position_m.y = 185000.0
	saturn_simulator._advance_plan_if_complete()
	_check(saturn_simulator.stack.active_stage_index == 2 and saturn_simulator.stack.active_stage().engines_ignited, "Apollo 16 plan performs the second separation and ignites S-IVB");

	_check(is_equal_approx(saturn_simulator.stack.stages[0].height_m, 42.1) and saturn_simulator.stack.stages[2].attached_component_dimensions.size() == 1, "Saturn V visual geometry survives conversion into VehicleStage runtime objects")
	var saturn_restored = Simulator.new()
	_check(saturn_restored.from_dict(saturn_simulator.to_dict()) and is_equal_approx(saturn_restored.stack.stages[0].height_m, 42.1), "Saturn V geometry metadata persists across flight snapshots")
	print("CONTENT_REGISTRY_PROGRESS: Saturn assembly, staging and save/restore complete")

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

	print("CONTENT_REGISTRY_PROGRESS: checking Neutron readiness gate")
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
	print("CONTENT_REGISTRY_PROGRESS: checking synthetic catalogue runtime")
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
	print("CONTENT_REGISTRY_PROGRESS: checking base Starship content save/restore")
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

	print("CONTENT_REGISTRY_PROGRESS: checking feature-gated core ascent profile")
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
