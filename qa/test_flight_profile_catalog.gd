extends SceneTree

const Catalog = preload("res://simulation/flight_profile_catalog.gd")
const VehicleCatalogModel = preload("res://simulation/vehicle_catalog.gd")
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
	var apollo16_lunar = catalog.resolve("saturn", "saturn.saturn_v", "lunar_injection")
	_check(bool(apollo16_lunar.get("valid", false)) and apollo16_lunar.get("phases", []).has("tli"), "Saturn V Apollo 16 lunar-injection profile resolves as an executable staged mission")
	_check(apollo16_lunar.get("phases", []).has("parking_orbit_coast") and apollo16_lunar.get("phases", []).has("s_ivb_restart") and apollo16_lunar.get("phases", []).has("spacecraft_separation"), "Apollo mission profile preserves the parking-orbit coast, S-IVB restart and spacecraft separation phases")
	var saturn_earth_orbit = catalog.resolve("saturn", "saturn.saturn_v", "earth_orbit_test")
	_check(bool(saturn_earth_orbit.get("valid", false)) and saturn_earth_orbit.get("phases", []).has("s_ivb_ignition"), "Saturn V exposes its implemented staged Earth-orbit test profile")
	_check(bool(catalog.resolve("saturn", "saturn.saturn_v", "lunar_injection").get("valid", false)), "Apollo lunar injection is now available through the Saturn V family-bound profile")
	var vehicle_catalog = VehicleCatalogModel.new()
	_check(vehicle_catalog.load_from_file(), "Vehicle catalogue loads for flight-profile compatibility validation")
	for family_id in vehicle_catalog.family_ids():
		_check(catalog.FAMILIES.has(family_id), "Flight profile catalogue includes vehicle family %s" % family_id)
		for variant_id in vehicle_catalog.variant_ids_for_family(family_id):
			_check(catalog.FAMILIES[family_id].get("variants", []).has(variant_id), "Family %s binds exact vehicle variant %s" % [family_id, variant_id])
	_check(catalog.FAMILIES["neutron"].get("variants", []).has("neutron.revision_c_2025"), "Neutron 2025 design has an exact family-bound profile identity")
	var neutron_reference = catalog.resolve("neutron", "neutron.revision_c_2025", "reusable_orbital")
	_check(not bool(neutron_reference.get("valid", true)) and str(neutron_reference.get("reason", "")).contains("reference-only"), "Neutron flight plan remains non-executable until its vehicle dynamics are implemented")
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
