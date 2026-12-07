extends SceneTree

const Registry = preload("res://simulation/content_registry.gd")
var failures: Array[String] = []

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var registry = Registry.new()
	var result: Dictionary = registry.load_all(false)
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
