extends SceneTree

const VehicleCatalogModel = preload("res://simulation/vehicle_catalog.gd")

var failures: Array[String] = []

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var catalog = VehicleCatalogModel.new()
	_check(catalog.load_from_file(), "Vehicle family catalog loads and validates")
	_check(catalog.family_ids().size() == 19, "Catalog contains all 19 planned vehicle families")
	var total_variants := 0
	for family_id in catalog.family_ids():
		total_variants += catalog.variant_ids_for_family(family_id).size()
	_check(total_variants == 51, "Catalog contains all 51 planned vehicle variants")
	_check(not catalog.family_ids().has("space_shuttle"), "Space Shuttle remains excluded")
	var sample_data := {
		"schema_version": 1,
		"components": [
			{"component_id": "engine.common", "component_type": "engine"},
			{"component_id": "tank.common", "component_type": "tank"},
			{"component_id": "booster.common", "component_type": "booster"}
		],
		"families": [{
			"family_id": "test",
			"variants": [
				{
					"variant_id": "test.base",
					"display_name": "Test Base",
					"inherits": null,
					"variant_patch": {"stages": [{"stage_id": "core", "propellant_kg": 100.0}], "metadata": {"generation": 1}},
					"component_instances": [{"component_id": "engine.common", "count": 1}, {"component_id": "tank.common", "count": 1}, {"component_id": "booster.common", "count": 1}]
				},
				{
					"variant_id": "test.heavy",
					"display_name": "Test Heavy",
					"inherits": "test.base",
					"variant_patch": {"metadata": {"generation": 2}},
					"component_instance_operations": [{"op": "set_count", "component_id": "engine.common", "count": 3}, {"op": "add", "component_id": "tank.common", "count": 1}, {"op": "set_count", "component_id": "booster.common", "count": 2}]
				}
			]
		}]
	}
	var patch_catalog = VehicleCatalogModel.new()
	_check(patch_catalog.load_data(sample_data), "Catalog accepts valid component-backed family data")
	var resolved: Dictionary = patch_catalog.resolve_variant("test.heavy")
	_check(bool(resolved.get("valid", false)), "Variant resolves through its family base model")
	_check(int(resolved.get("assembly", {}).get("metadata", {}).get("generation", 0)) == 2, "Variant patch overrides only the changed base field")
	_check(float(resolved.get("assembly", {}).get("stages", [])[0].get("propellant_kg", 0.0)) == 100.0, "Unchanged base-stage data is inherited")
	var instances: Array = resolved.get("component_instances", [])
	_check(int(instances[0].get("count", 0)) == 3, "Repeated engines use one component definition with a higher instance count")
	_check(instances.size() == 4, "Variant can add repeated shared component instances")
	_check(int(instances[2].get("count", 0)) == 2, "Heavy vehicle duplicates the same booster component instead of copying its model")
	var cycle_data := sample_data.duplicate(true)
	cycle_data["families"][0]["variants"][0]["inherits"] = "test.heavy"
	_check(not VehicleCatalogModel.new().load_data(cycle_data), "Catalog rejects cyclic variant inheritance")
	if failures.is_empty():
		print("VEHICLE_CATALOG_TESTS_PASS")
		quit(0)
	else:
		for failure in failures:
			push_error(failure)
		print("VEHICLE_CATALOG_TESTS_FAIL count=%d" % failures.size())
		quit(1)

func _check(condition: bool, description: String) -> void:
	if condition:
		print("PASS: " + description)
	else:
		failures.append(description)
