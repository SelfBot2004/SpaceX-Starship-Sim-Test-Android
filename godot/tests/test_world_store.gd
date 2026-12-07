extends SceneTree

const WorldStoreScript = preload("res://scripts/world_store.gd")


func _initialize() -> void:
	call_deferred("_run_tests")


func _run_tests() -> void:
	var store = WorldStoreScript.new()
	for slot in range(WorldStoreScript.WORLD_COUNT):
		store.delete_world(slot)

	var slots: Array = store.list_slots()
	_expect(slots.size() == 4, "World store must expose exactly four slots.")
	_expect(not store.create_world(4), "A fifth World slot must be rejected.")
	_expect(store.load_world(-1).is_empty(), "Invalid World indices must not load data.")

	_expect(store.create_world(0, "Test World A"), "World 1 should be creatable.")
	_expect(store.create_world(1, "Test World B"), "World 2 should be creatable.")
	_expect(not store.create_world(0, "Duplicate"), "Creating an existing World must not overwrite it.")

	var world_a: Dictionary = store.load_world(0)
	var world_b: Dictionary = store.load_world(1)
	_expect(world_a.get("display_name") == "Test World A", "World 1 name must persist.")
	_expect(world_b.get("display_name") == "Test World B", "World 2 name must persist.")
	_expect(world_a.get("world_id") != world_b.get("world_id"), "Each World must have an independent identity.")
	_expect(int(world_a.get("schema_version", 0)) == 2, "New Worlds must use schema version 2.")

	var inventory: Dictionary = world_a.get("propellant_inventories", {})
	inventory["starbase_lox_kg"] = 123456.0
	world_a["propellant_inventories"] = inventory
	world_a["vehicle_state"] = {"propellant_remaining_kg":321000.0,"autopilot_phase":"ASCENT","position_m":[-120.0,2500.0,0.0]}
	world_a["sandbox_settings"] = {"launch_site_id":"KENNEDY","camera_mode":"ORBITAL"}
	_expect(store.upsert_vehicle(world_a, {"vehicle_id":"ship_001","vehicle_type":"STARSHIP","variant":"V3","state":world_a["vehicle_state"]}), "Vehicle record should be inserted.")
	_expect(store.upsert_vehicle(world_a, {"vehicle_id":"ship_001","vehicle_type":"STARSHIP","variant":"V3","state":{"autopilot_phase":"LANDED"}}), "Vehicle record should update by stable id.")
	_expect(world_a["vehicles"].size() == 1 and world_a["vehicles"][0]["state"]["autopilot_phase"] == "LANDED", "Vehicle upsert must not create duplicates.")
	_expect(store.upsert_orbital_object(world_a, {"id":"sat_001","object_type":"SATELLITE","mass_kg":500.0}), "Orbital object should persist in World state.")
	_expect(store.upsert_payload(world_a, {"id":"payload_001","mass_kg":250.0}), "Payload record should persist in World state.")
	_expect(store.upsert_mission(world_a, {"mission_id":"mission_001","status":"PLANNED"}), "Mission record should persist in World state.")
	_expect(store.save_world(0, world_a), "World 1 update should save.")
	world_b = store.load_world(1)
	_expect(world_b.get("propellant_inventories", {}).is_empty(), "World 1 changes must not leak into World 2.")
	_expect(world_b.get("vehicle_state", {}).is_empty(), "World 1 vehicle flight state must not leak into World 2.")
	_expect(world_b.get("orbital_objects", []).is_empty(), "World 1 orbital objects must not leak into World 2.")
	_expect(str(world_b.get("sandbox_settings",{}).get("launch_site_id","STARBASE")) == "STARBASE", "World 1 launch-site selection must not leak into World 2.")

	var world_a_updated: Dictionary = store.load_world(0)
	_expect(is_equal_approx(float(world_a_updated.get("propellant_inventories", {}).get("starbase_lox_kg", 0.0)), 123456.0), "World 1 inventory must round-trip.")
	_expect(is_equal_approx(float(world_a_updated.get("vehicle_state", {}).get("propellant_remaining_kg",0.0)),321000.0), "World 1 vehicle state must round-trip independently.")
	_expect(world_a_updated["vehicles"].size() == 1, "Vehicle collection must round-trip.")
	_expect(world_a_updated["orbital_objects"].size() == 1, "Orbital object collection must round-trip.")
	_expect(world_a_updated["payloads"].size() == 1 and world_a_updated["missions"].size() == 1, "Payload and mission collections must round-trip.")
	_expect(store.remove_record(world_a_updated, "orbital_objects", "id", "sat_001"), "An orbital object should be removable by stable id.")
	_expect(world_a_updated["orbital_objects"].is_empty(), "Removing an orbital object should not affect other collections.")

	# Verify an actual version-1 envelope migrates without losing its legacy Ship state.
	var legacy_payload := {
		"schema_version":1,"slot_index":2,"world_id":"legacy_world_3","display_name":"Legacy World",
		"vehicle_state":{"autopilot_phase":"ASCENT","propellant_remaining_kg":222000.0},
		"simulation_time_s":90.0
	}
	var legacy_json := JSON.stringify(legacy_payload, "", true, true)
	var hash_context := HashingContext.new()
	hash_context.start(HashingContext.HASH_SHA256)
	hash_context.update(legacy_json.to_utf8_buffer())
	var legacy_envelope := {"schema_version":1,"checksum_sha256":hash_context.finish().hex_encode(),"payload_json":legacy_json}
	var legacy_file := FileAccess.open("user://worlds/world_03.json", FileAccess.WRITE)
	legacy_file.store_string(JSON.stringify(legacy_envelope))
	legacy_file.close()
	var migrated: Dictionary = store.load_world(2)
	_expect(int(migrated.get("schema_version", 0)) == 2, "Version-1 World should migrate in memory to schema version 2.")
	_expect(migrated.get("vehicles", []).size() == 1, "Legacy Ship state should migrate into the vehicle collection.")
	_expect(migrated.get("vehicles", [])[0].get("state", {}).get("autopilot_phase") == "ASCENT", "Legacy Ship flight state must survive migration.")
	_expect(store.save_world(2, migrated), "Migrated World should save in the new schema.")

	var duplicate_world := world_a_updated.duplicate(true)
	duplicate_world["payloads"].append({"id":"payload_001","mass_kg":5.0})
	_expect(not store.save_world(0, duplicate_world), "Duplicate persistent payload IDs must be rejected.")

	# Corrupt the newest primary snapshot. Loading must recover only this slot's previous valid backup.
	var primary_path := "user://worlds/world_01.json"
	var primary_file := FileAccess.open(primary_path, FileAccess.READ)
	var primary_envelope: Dictionary = JSON.parse_string(primary_file.get_as_text())
	primary_file.close()
	primary_envelope["checksum_sha256"] = "intentionally_corrupted_checksum"
	var corrupt := FileAccess.open(primary_path, FileAccess.WRITE)
	corrupt.store_string(JSON.stringify(primary_envelope))
	corrupt.close()
	var recovered: Dictionary = store.load_world(0)
	_expect(recovered.get("display_name") == "Test World A", "Corruption recovery should use the previous valid snapshot from the same World.")
	_expect(store.reset_world(0,"Reset World A"), "An explicit World reset should create a clean new slot.")
	var reset_world: Dictionary = store.load_world(0)
	_expect(reset_world.get("display_name") == "Reset World A" and reset_world.get("vehicle_state",{}).is_empty(), "A reset World must not retain the previous vehicle state.")
	_expect(not FileAccess.file_exists(primary_path+".bak"), "A deliberate reset must remove the old recoverable backup.")

	slots = store.list_slots()
	_expect(slots.size() == 4, "World count must remain exactly four after writes.")
	_expect(store.delete_world(0), "World 1 should be deletable.")
	_expect(store.load_world(0).is_empty(), "Deleted World 1 should no longer load.")
	_expect(store.load_world(1).get("display_name") == "Test World B", "Deleting World 1 must not affect World 2.")

	for slot in range(WorldStoreScript.WORLD_COUNT):
		store.delete_world(slot)

	if failures.is_empty():
		print("PASS: four-slot schema-v2 World persistence, v1 migration, record CRUD, isolation and checksum recovery.")
		quit(0)
	else:
		for failure in failures:
			push_error(failure)
		quit(1)


var failures: Array[String] = []


func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
