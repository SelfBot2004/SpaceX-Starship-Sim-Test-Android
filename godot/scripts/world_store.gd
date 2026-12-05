extends RefCounted
class_name WorldStore

const WORLD_COUNT: int = 4
const SCHEMA_VERSION: int = 1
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
	var world := _default_world(slot_index, display_name)
	return save_world(slot_index, world)


func reset_world(slot_index: int, display_name: String = "") -> bool:
	if not _valid_slot(slot_index):
		return false
	var world := _default_world(slot_index, display_name)
	if not save_world(slot_index, world):
		return false
	# A deliberate reset must not leave the old World as a recoverable backup.
	var backup_path := _backup_path(slot_index)
	if FileAccess.file_exists(backup_path):
		var remove_error := DirAccess.remove_absolute(ProjectSettings.globalize_path(backup_path))
		if remove_error != OK:
			push_warning("Could not remove reset World backup: %s" % error_string(remove_error))
	return true


func save_world(slot_index: int, world: Dictionary) -> bool:
	if not _valid_slot(slot_index) or world.is_empty():
		return false
	var payload := world.duplicate(true)
	payload["schema_version"] = SCHEMA_VERSION
	payload["slot_index"] = slot_index
	if not payload.has("world_id") or str(payload["world_id"]).is_empty():
		return false
	if not payload.has("display_name"):
		payload["display_name"] = "World %d" % (slot_index + 1)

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

	# Recovery is restricted to the same slot's last-known-good backup.
	var backup := _read_world_path(_backup_path(slot_index))
	if bool(backup.get("ok", false)):
		return backup["world"]
	return {}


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
		var backup_error := DirAccess.rename_absolute(
			ProjectSettings.globalize_path(target),
			ProjectSettings.globalize_path(backup)
		)
		if backup_error != OK:
			DirAccess.remove_absolute(ProjectSettings.globalize_path(temporary))
			push_error("Could not preserve previous World snapshot.")
			return false

	var commit_error := DirAccess.rename_absolute(
		ProjectSettings.globalize_path(temporary),
		ProjectSettings.globalize_path(target)
	)
	if commit_error != OK:
		if FileAccess.file_exists(backup):
			DirAccess.rename_absolute(
				ProjectSettings.globalize_path(backup),
				ProjectSettings.globalize_path(target)
			)
		push_error("Could not commit new World snapshot: %s" % error_string(commit_error))
		return false

	# Keep one previous valid snapshot as same-World corruption recovery.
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
	if int(envelope.get("schema_version", -1)) != SCHEMA_VERSION:
		return {"ok": false, "error": "unsupported_schema"}
	if str(envelope.get("checksum_sha256", "")) != _checksum_text(payload_json):
		return {"ok": false, "error": "checksum_mismatch"}
	var payload: Variant = JSON.parse_string(payload_json)
	if not payload is Dictionary:
		return {"ok": false, "error": "invalid_payload"}
	return {"ok": true, "world": payload}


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
