extends RefCounted
class_name WorldStore

const WORLD_COUNT: int = 4
const SCHEMA_VERSION: int = 2
const LEGACY_SCHEMA_VERSION: int = 1
const WORLD_DIRECTORY: String = "user://worlds"


func list_slots() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for slot_index in range(WORLD_COUNT):
		var path := _world_path(slot_index)
		var primary_exists := FileAccess.file_exists(path)
		var backup_exists := FileAccess.file_exists(_backup_path(slot_index))
		var loaded := _read_world_path(path) if primary_exists else {"ok": false}
		if not bool(loaded.get("ok", false)) and backup_exists:
			loaded = _read_world_path(_backup_path(slot_index))
		var exists := primary_exists or backup_exists
		var world: Dictionary = loaded.get("world", {})
		result.append({
			"slot_index": slot_index,
			"display_name": str(world.get("display_name", "World %d" % (slot_index + 1))),
			"exists": exists,
			"valid": bool(loaded.get("ok", false)),
			"world_id": str(world.get("world_id", ""))
		})
	return result


func create_world(slot_index: int, display_name: String = "") -> bool:
	if not _valid_slot(slot_index) or FileAccess.file_exists(_world_path(slot_index)):
		return false
	return save_world(slot_index, _default_world(slot_index, display_name))


func reset_world(slot_index: int, display_name: String = "") -> bool:
	if not _valid_slot(slot_index):
		return false
	if not save_world(slot_index, _default_world(slot_index, display_name)):
		return false
	var backup_path := _backup_path(slot_index)
	if FileAccess.file_exists(backup_path):
		var remove_error := DirAccess.remove_absolute(ProjectSettings.globalize_path(backup_path))
		if remove_error != OK:
			push_warning("Could not remove reset World backup: %s" % error_string(remove_error))
	return true


func save_world(slot_index: int, world: Dictionary) -> bool:
	if not _valid_slot(slot_index) or world.is_empty():
		return false
	var payload := _migrate_world_payload(world, int(world.get("schema_version", LEGACY_SCHEMA_VERSION)))
	payload["schema_version"] = SCHEMA_VERSION
	payload["slot_index"] = slot_index
	if not payload.has("world_id") or str(payload["world_id"]).is_empty():
		return false
	if not payload.has("display_name"):
		payload["display_name"] = "World %d" % (slot_index + 1)
	var validation_error := validate_world(payload)
	if not validation_error.is_empty():
		push_warning("World save rejected: %s" % validation_error)
		return false

	var payload_json := JSON.stringify(payload, "", true, true)
	var envelope := {
		"schema_version": SCHEMA_VERSION,
		"checksum_sha256": _checksum_text(payload_json),
		"payload_json": payload_json
	}
	return _write_atomic(slot_index, JSON.stringify(envelope, "\t"))


func load_world(slot_index: int) -> Dictionary:
	if not _valid_slot(slot_index):
		return {}
	var primary := _read_world_path(_world_path(slot_index))
	if bool(primary.get("ok", false)):
		return primary["world"]
	var backup := _read_world_path(_backup_path(slot_index))
	if bool(backup.get("ok", false)):
		return backup["world"]
	return {}


# Record helpers keep stable IDs unique inside each World and preserve unrelated records.
func upsert_vehicle(world: Dictionary, record: Dictionary) -> bool:
	return _upsert_record(world, "vehicles", "vehicle_id", record)


func upsert_orbital_object(world: Dictionary, record: Dictionary) -> bool:
	return _upsert_record(world, "orbital_objects", "id", record)


func upsert_payload(world: Dictionary, record: Dictionary) -> bool:
	return _upsert_record(world, "payloads", "id", record)


func upsert_mission(world: Dictionary, record: Dictionary) -> bool:
	return _upsert_record(world, "missions", "mission_id", record)


func remove_record(world: Dictionary, collection_name: String, id_field: String, record_id: String) -> bool:
	if not world.has(collection_name) or not world[collection_name] is Array:
		return false
	var records: Array = world[collection_name]
	for index in range(records.size()):
		var item: Variant = records[index]
		if item is Dictionary and str(item.get(id_field, "")) == record_id:
			records.remove_at(index)
			world[collection_name] = records
			return true
	return false


func _upsert_record(world: Dictionary, collection_name: String, id_field: String, record: Dictionary) -> bool:
	var record_id := str(record.get(id_field, "")).strip_edges()
	if record_id.is_empty():
		return false
	var records: Variant = world.get(collection_name, [])
	if not records is Array:
		return false
	var replacement := record.duplicate(true)
	for index in range(records.size()):
		var existing: Variant = records[index]
		if existing is Dictionary and str(existing.get(id_field, "")) == record_id:
			records[index] = replacement
			world[collection_name] = records
			return true
	records.append(replacement)
	world[collection_name] = records
	return true


func validate_world(world: Dictionary) -> String:
	if str(world.get("world_id", "")).strip_edges().is_empty():
		return "world_id is required."
	if not world.get("vehicles", []) is Array:
		return "vehicles must be an array."
	if not world.get("orbital_objects", []) is Array:
		return "orbital_objects must be an array."
	if not world.get("payloads", []) is Array:
		return "payloads must be an array."
	if not world.get("missions", []) is Array:
		return "missions must be an array."
	for spec in [
		{"collection": "vehicles", "field": "vehicle_id"},
		{"collection": "orbital_objects", "field": "id"},
		{"collection": "payloads", "field": "id"},
		{"collection": "missions", "field": "mission_id"}
	]:
		var seen: Dictionary = {}
		for record in world.get(spec["collection"], []):
			if not record is Dictionary:
				return "%s contains a non-object record." % spec["collection"]
			var record_id := str(record.get(spec["field"], "")).strip_edges()
			if record_id.is_empty():
				return "%s contains a record without %s." % [spec["collection"], spec["field"]]
			if seen.has(record_id):
				return "%s contains duplicate id '%s'." % [spec["collection"], record_id]
			seen[record_id] = true
	return ""


func _migrate_world_payload(source: Dictionary, source_version: int) -> Dictionary:
	var payload := source.duplicate(true)
	if source_version < LEGACY_SCHEMA_VERSION or source_version > SCHEMA_VERSION:
		return {}
	# Schema 1 already stored the active Ship separately. Preserve it as a vehicle record.
	for key in [
		"facilities", "component_condition", "propellant_inventories", "damage",
		"environment_settings", "weather", "sandbox_settings"
	]:
		if not payload.has(key):
			payload[key] = {}
	for key in [
		"vehicles", "barges_and_mobile_assets", "locations", "orbital_objects",
		"depots", "payloads", "missions", "inspections", "repairs",
		"continuity_event_history"
	]:
		if not payload.has(key):
			payload[key] = []
	if not payload.has("vehicles") or not payload["vehicles"] is Array:
		payload["vehicles"] = []
	if payload["vehicles"].is_empty():
		var legacy_state: Variant = payload.get("vehicle_state", {})
		if legacy_state is Dictionary and not legacy_state.is_empty():
			payload["vehicles"].append({
				"vehicle_id": "ship_001",
				"vehicle_type": "STARSHIP",
				"variant": "V3",
				"state": legacy_state.duplicate(true),
				"migration_source": "legacy_vehicle_state"
			})
	payload["schema_version"] = SCHEMA_VERSION
	return payload


func delete_world(slot_index: int) -> bool:
	if not _valid_slot(slot_index):
		return false
	var success := true
	for path in [_world_path(slot_index), _backup_path(slot_index), _temporary_path(slot_index)]:
		if FileAccess.file_exists(path):
			var error := DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
			if error != OK:
				success = false
	return success


func _default_world(slot_index: int, display_name: String) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	var resolved_name := display_name.strip_edges()
	if resolved_name.is_empty():
		resolved_name = "World %d" % (slot_index + 1)
	return {
		"schema_version": SCHEMA_VERSION,
		"slot_index": slot_index,
		"world_id": "world_%d_%d_%d" % [slot_index + 1, int(Time.get_unix_time_from_system()), rng.randi()],
		"display_name": resolved_name,
		"simulation_time_s": 0.0,
		"time_acceleration": 1.0,
		"random_seed": rng.randi(),
		"facilities": {},
		"pads_and_towers": {},
		"vehicles": [],
		"vehicle_configurations": [],
		"component_condition": {},
		"barges_and_mobile_assets": [],
		"locations": [],
		"propellant_inventories": {},
		"orbital_objects": [],
		"depots": [],
		"payloads": [],
		"missions": [],
		"active_mission": null,
		"mission_phase": "SANDBOX",
		"weather": {},
		"environment_settings": {},
		"damage": {},
		"inspections": [],
		"repairs": [],
		"sandbox_settings": {},
		"continuity_event_history": []
	}


func _write_atomic(slot_index: int, contents: String) -> bool:
	var directory := ProjectSettings.globalize_path(WORLD_DIRECTORY)
	var make_directory_error := DirAccess.make_dir_recursive_absolute(directory)
	if make_directory_error != OK and make_directory_error != ERR_ALREADY_EXISTS:
		push_error("Could not create World save directory: %s" % error_string(make_directory_error))
		return false

	var temporary := _temporary_path(slot_index)
	var target := _world_path(slot_index)
	var backup := _backup_path(slot_index)
	var file := FileAccess.open(temporary, FileAccess.WRITE)
	if file == null:
		push_error("Could not open temporary World save: %s" % FileAccess.get_open_error())
		return false
	file.store_string(contents)
	file.flush()
	var write_error := file.get_error()
	file.close()
	if write_error != OK:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(temporary))
		return false

	var verification := _read_world_path(temporary)
	if not bool(verification.get("ok", false)):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(temporary))
		push_error("Temporary World save failed checksum/readback verification.")
		return false

	if FileAccess.file_exists(target):
		if FileAccess.file_exists(backup):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(backup))
		var backup_error := DirAccess.rename_absolute(ProjectSettings.globalize_path(target), ProjectSettings.globalize_path(backup))
		if backup_error != OK:
			DirAccess.remove_absolute(ProjectSettings.globalize_path(temporary))
			push_error("Could not preserve previous World snapshot.")
			return false

	var commit_error := DirAccess.rename_absolute(ProjectSettings.globalize_path(temporary), ProjectSettings.globalize_path(target))
	if commit_error != OK:
		if FileAccess.file_exists(backup):
			DirAccess.rename_absolute(ProjectSettings.globalize_path(backup), ProjectSettings.globalize_path(target))
		push_error("Could not commit new World snapshot: %s" % error_string(commit_error))
		return false
	return true


func _read_world_path(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {"ok": false, "error": "missing"}
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {"ok": false, "error": "open_failed"}
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if not parsed is Dictionary:
		return {"ok": false, "error": "invalid_json"}
	var envelope: Dictionary = parsed
	var payload_json: Variant = envelope.get("payload_json")
	if not payload_json is String:
		return {"ok": false, "error": "missing_payload"}
	var envelope_version := int(envelope.get("schema_version", -1))
	if envelope_version not in [LEGACY_SCHEMA_VERSION, SCHEMA_VERSION]:
		return {"ok": false, "error": "unsupported_schema"}
	if str(envelope.get("checksum_sha256", "")) != _checksum_text(payload_json):
		return {"ok": false, "error": "checksum_mismatch"}
	var payload: Variant = JSON.parse_string(payload_json)
	if not payload is Dictionary:
		return {"ok": false, "error": "invalid_payload"}
	var migrated := _migrate_world_payload(payload, envelope_version)
	if migrated.is_empty():
		return {"ok": false, "error": "migration_failed"}
	var validation_error := validate_world(migrated)
	if not validation_error.is_empty():
		return {"ok": false, "error": "invalid_world:" + validation_error}
	return {"ok": true, "world": migrated, "migrated_from": envelope_version}


func _checksum_text(contents: String) -> String:
	var context := HashingContext.new()
	context.start(HashingContext.HASH_SHA256)
	context.update(contents.to_utf8_buffer())
	return context.finish().hex_encode()


func _valid_slot(slot_index: int) -> bool:
	return slot_index >= 0 and slot_index < WORLD_COUNT


func _world_path(slot_index: int) -> String:
	return WORLD_DIRECTORY + "/world_%02d.json" % (slot_index + 1)


func _backup_path(slot_index: int) -> String:
	return _world_path(slot_index) + ".bak"


func _temporary_path(slot_index: int) -> String:
	return _world_path(slot_index) + ".tmp"
