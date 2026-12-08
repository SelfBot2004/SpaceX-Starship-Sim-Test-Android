extends SceneTree

const Catalog = preload("res://simulation/flight_profile_catalog.gd")
var failures: Array[String] = []

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var catalog = Catalog.new()
	_check(catalog.family_ids().has("starship"), "Starship family exists")
	_check(catalog.family_ids().has("saturn") and catalog.family_ids().has("falcon"), "Historic and modern rocket families are represented")
	_check(catalog.plan_ids_for_family("starship").has("ship_recovery"), "Starship exposes a ship recovery profile")
	_check(catalog.plan_ids_for_family("falcon").has("orbital_recovery"), "Falcon exposes an orbital recovery profile")
	_check(not catalog.resolve("starship", "base.starship_super_heavy", "orbital_recovery").valid, "A Falcon plan cannot be assigned to Starship")
	_check(not catalog.resolve("falcon", "base.starship_super_heavy", "orbital_recovery").valid, "A Starship variant cannot be assigned to Falcon")
	_check(not catalog.resolve("saturn", "saturn.v", "lunar_injection").valid, "Unimplemented vehicle families cannot be launched from reference-only plans")
	var starship = catalog.resolve("starship", "base.starship_super_heavy", "full_mission")
	_check(starship.valid, "Registered Starship variant resolves its own prototype plan")
	_check(starship.family_id == "starship" and starship.variant_id == "base.starship_super_heavy", "Resolved plan retains exact family and variant binding")
	_check(starship.phases.has("hot_staging") and starship.phases.has("ship_entry") and starship.phases.has("booster_recovery"), "Starship plan includes its vehicle-specific mission phases")
	_check(not catalog.resolve("unknown_family", "unknown_variant", "anything").valid, "Unknown family is rejected")
	if failures.is_empty():
		print("FLIGHT PROFILE CATALOG TESTS PASSED")
		quit(0)
		return
	for failure in failures:
		push_error(failure)
	quit(1)

func _check(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
