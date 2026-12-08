extends SceneTree

const Registry = preload("res://simulation/content_registry.gd")
const Simulator = preload("res://simulation/flight_simulator.gd")
var failures: Array[String] = []

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var registry = Registry.new()
	registry.load_all(false)
	_check(registry.packs.has("base"), "Base content pack loads")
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
	_check(registry.mission_profile_ids_for_configuration("base.starship_super_heavy", "base.starbase_pad_1").size() == registry.mission_profiles.size(), "Only compatible mission profiles are exposed for the selected rocket and pad")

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
	var in_flight_simulator = Simulator.new()
	in_flight_simulator.vehicle.simulation_time_s = 1.0
	_check(not in_flight_simulator.configure_content(rocket, pad, str(profile.id), profile.features, pack_versions), "Rocket configuration is locked after simulation time advances")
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
