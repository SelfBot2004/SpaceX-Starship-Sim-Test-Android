class_name ContentRegistry
extends RefCounted
## Data-only content pack registry. Packs add definitions; they never execute code.
## Invalid packs are isolated and skipped without preventing other packs from loading.

const API_VERSION := 1
const VehicleCatalogModel = preload("res://simulation/vehicle_catalog.gd")
const BASE_PACK_PATH := "res://data/content_packs/base/manifest.json"
const SATURN_PACK_PATH := "res://data/content_packs/saturn/manifest.json"
const MODS_DIRECTORY := "user://mods"

var packs: Dictionary = {}
var rockets: Dictionary = {}
var launchpads: Dictionary = {}
var features: Dictionary = {}
var mission_profiles: Dictionary = {}
var disabled_packs: Array[Dictionary] = []
var load_errors: Array[String] = []
var vehicle_catalog = VehicleCatalogModel.new()

func load_all(include_user_mods: bool = true) -> Dictionary:
	packs.clear()
	rockets.clear()
	launchpads.clear()
	features.clear()
	mission_profiles.clear()
	disabled_packs.clear()
	load_errors.clear()
	_load_pack_file(BASE_PACK_PATH, true)
	_load_pack_file(SATURN_PACK_PATH, false)
	if not vehicle_catalog.load_from_file():
		load_errors.append("Vehicle catalog: " + vehicle_catalog.load_error)
	elif not vehicle_catalog.load_stack_presets():
		load_errors.append("Vehicle stack presets: " + vehicle_catalog.load_error)
	if include_user_mods:
		_load_user_mods()
	return {"loaded_packs": packs.keys(), "loaded_vehicle_families": vehicle_catalog.family_ids(), "disabled_packs": disabled_packs.duplicate(true), "errors": load_errors.duplicate()}

func _load_user_mods() -> void:
	var directory := DirAccess.open(MODS_DIRECTORY)
	if directory == null:
		return
	var folders := directory.get_directories()
	folders.sort()
	var pending_paths: Array[String] = []
	var pending_ids: Dictionary = {}
	for folder in folders:
		var path := MODS_DIRECTORY.path_join(folder).path_join("manifest.json")
		if not FileAccess.file_exists(path):
			continue
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
		if parsed is Dictionary:
			var pack_id := str(parsed.get("pack_id", ""))
			if not pack_id.is_empty():
				pending_paths.append(path)
				pending_ids[pack_id] = path
		else:
			_disable_pack(folder, "Manifest is not a valid JSON object")
	while not pending_paths.is_empty():
		var progressed := false
		for path in pending_paths.duplicate():
			var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
			var pack_id: String = str(parsed.get("pack_id", path)) if parsed is Dictionary else path
			var missing_dependency := ""
			var waiting_for_dependency := false
			if parsed is Dictionary:
				for dependency in parsed.get("dependencies", []):
					var dependency_id := str(dependency)
					if packs.has(dependency_id):
						continue
					if pending_ids.has(dependency_id):
						waiting_for_dependency = true
					else:
						missing_dependency = dependency_id
						break
			if not missing_dependency.is_empty():
				_disable_pack(pack_id, "Missing dependency: " + missing_dependency)
				pending_paths.erase(path)
				pending_ids.erase(pack_id)
				progressed = true
			elif not waiting_for_dependency:
				_load_pack_file(path, false)
				pending_paths.erase(path)
				pending_ids.erase(pack_id)
				progressed = true
		if not progressed:
			for path in pending_paths:
				var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
				var pack_id := str(parsed.get("pack_id", path)) if parsed is Dictionary else path
				_disable_pack(pack_id, "Dependency cycle or unresolved dependency")
			break

func _load_pack_file(path: String, required: bool) -> void:
	if not FileAccess.file_exists(path):
		if required:
			load_errors.append("Required base content manifest missing: " + path)
		return
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not parsed is Dictionary:
		_disable_pack(path, "Manifest is not a JSON object")
		return
	var manifest: Dictionary = parsed
	var validation := _validate_manifest(manifest)
	if not bool(validation.valid):
		_disable_pack(str(manifest.get("pack_id", path)), str(validation.reason))
		return
	var pack_id := str(manifest.pack_id)
	if packs.has(pack_id):
		_disable_pack(pack_id, "Duplicate pack ID")
		return
	for dependency in manifest.get("dependencies", []):
		if not packs.has(str(dependency)):
			_disable_pack(pack_id, "Missing dependency: " + str(dependency))
			return
	for conflict in manifest.get("conflicts", []):
		if packs.has(str(conflict)):
			_disable_pack(pack_id, "Conflicts with loaded pack: " + str(conflict))
			return
	var staged_rockets: Dictionary = {}
	var staged_pads: Dictionary = {}
	var staged_features: Dictionary = {}
	var staged_profiles: Dictionary = {}
	for entry in manifest.get("rockets", []):
		var item: Dictionary = entry.duplicate(true)
		item["pack_id"] = pack_id
		item["pack_version"] = str(manifest.get("version", "0.0.0"))
		staged_rockets[str(item.id)] = item
	for entry in manifest.get("launchpads", []):
		var item: Dictionary = entry.duplicate(true)
		item["pack_id"] = pack_id
		item["pack_version"] = str(manifest.get("version", "0.0.0"))
		staged_pads[str(item.id)] = item
	for entry in manifest.get("features", []):
		var item: Dictionary = entry.duplicate(true)
		item["pack_id"] = pack_id
		item["pack_version"] = str(manifest.get("version", "0.0.0"))
		staged_features[str(item.id)] = item
	for entry in manifest.get("mission_profiles", []):
		var item: Dictionary = entry.duplicate(true)
		item["pack_id"] = pack_id
		item["pack_version"] = str(manifest.get("version", "0.0.0"))
		staged_profiles[str(item.id)] = item
	for rocket_id in staged_rockets:
		var rocket: Dictionary = staged_rockets[rocket_id]
		for pad_id in rocket.get("compatible_launchpads", []):
			var pad_id_text := str(pad_id)
			if not staged_pads.has(pad_id_text) and not launchpads.has(pad_id_text):
				_disable_pack(pack_id, "Rocket references missing launchpad: " + pad_id_text)
				return
			var target_pad: Dictionary = staged_pads.get(pad_id_text, launchpads.get(pad_id_text, {}))
			if not target_pad.get("compatible_rocket_ids", []).has(rocket_id):
				_disable_pack(pack_id, "Rocket/pad compatibility is not reciprocal: " + rocket_id + " / " + pad_id_text)
				return
		for feature_id in rocket.get("default_features", []):
			if not staged_features.has(str(feature_id)) and not features.has(str(feature_id)):
				_disable_pack(pack_id, "Rocket references missing feature: " + str(feature_id))
				return
	for pad_id in staged_pads:
		for rocket_id in staged_pads[pad_id].get("compatible_rocket_ids", []):
			if not staged_rockets.has(str(rocket_id)) and not rockets.has(str(rocket_id)):
				_disable_pack(pack_id, "Launchpad references missing rocket: " + str(rocket_id))
				return
	for feature_id in staged_features:
		var feature: Dictionary = staged_features[feature_id]
		for related_id in feature.get("requires", []) + feature.get("conflicts", []):
			if not staged_features.has(str(related_id)) and not features.has(str(related_id)):
				_disable_pack(pack_id, "Feature references missing feature: " + str(related_id))
				return
	for profile_id in staged_profiles:
		var profile: Dictionary = staged_profiles[profile_id]
		for feature_id in profile.get("features", []):
			if not staged_features.has(str(feature_id)) and not features.has(str(feature_id)):
				_disable_pack(pack_id, "Mission profile references missing feature: " + str(feature_id))
				return
		for rocket_id in profile.get("compatible_rocket_ids", []):
			if not staged_rockets.has(str(rocket_id)) and not rockets.has(str(rocket_id)):
				_disable_pack(pack_id, "Mission profile references missing rocket: " + str(rocket_id))
				return
		for pad_id in profile.get("compatible_launchpads", []):
			if not staged_pads.has(str(pad_id)) and not launchpads.has(str(pad_id)):
				_disable_pack(pack_id, "Mission profile references missing launchpad: " + str(pad_id))
				return
	for content_id in staged_rockets:
		if rockets.has(content_id):
			_disable_pack(pack_id, "Rocket ID collision: " + content_id)
			return
	for content_id in staged_pads:
		if launchpads.has(content_id):
			_disable_pack(pack_id, "Launchpad ID collision: " + content_id)
			return
	for content_id in staged_features:
		if features.has(content_id):
			_disable_pack(pack_id, "Feature ID collision: " + content_id)
			return
	for content_id in staged_profiles:
		if mission_profiles.has(content_id):
			_disable_pack(pack_id, "Mission profile ID collision: " + content_id)
			return
	rockets.merge(staged_rockets, true)
	launchpads.merge(staged_pads, true)
	features.merge(staged_features, true)
	mission_profiles.merge(staged_profiles, true)
	packs[pack_id] = {"display_name": str(manifest.get("display_name", pack_id)), "version": str(manifest.get("version", "0.0.0")), "path": path, "dependencies": manifest.get("dependencies", []).duplicate()}

func _validate_manifest(manifest: Dictionary) -> Dictionary:
	if int(manifest.get("schema_version", 0)) != 1 or int(manifest.get("api_version", 0)) != API_VERSION:
		return {"valid": false, "reason": "Unsupported manifest or content API version"}
	var pack_id := str(manifest.get("pack_id", ""))
	if pack_id.is_empty() or not pack_id.is_valid_identifier():
		return {"valid": false, "reason": "Invalid pack_id"}
	for forbidden_key in ["scripts", "autoloads", "native_libraries", "scene_overrides", "gdscript"]:
		if not manifest.has(forbidden_key):
			continue
		var forbidden_value: Variant = manifest[forbidden_key]
		var empty_array: bool = forbidden_value is Array and forbidden_value.is_empty()
		var empty_dictionary: bool = forbidden_value is Dictionary and forbidden_value.is_empty()
		if not empty_array and not empty_dictionary:
			return {"valid": false, "reason": "Executable extension field is not supported: " + forbidden_key}
	for collection in ["rockets", "launchpads", "features", "mission_profiles", "dependencies", "conflicts"]:
		if not manifest.get(collection, []) is Array:
			return {"valid": false, "reason": "Expected array: " + collection}
	var limits := {"rockets": 64, "launchpads": 64, "features": 128, "mission_profiles": 64, "dependencies": 32, "conflicts": 32}
	for collection in limits:
		if manifest.get(collection, []).size() > int(limits[collection]):
			return {"valid": false, "reason": "Content limit exceeded: " + collection}
	var local_ids: Array[String] = []
	for collection in ["rockets", "launchpads", "features", "mission_profiles"]:
		for entry in manifest.get(collection, []):
			if not entry is Dictionary:
				return {"valid": false, "reason": "Invalid entry in " + collection}
			var content_id := str(entry.get("id", ""))
			if content_id.is_empty() or not content_id.begins_with(pack_id + "."):
				return {"valid": false, "reason": "Content IDs must be namespaced under " + pack_id}
			if local_ids.has(content_id):
				return {"valid": false, "reason": "Duplicate content ID: " + content_id}
			local_ids.append(content_id)
	for rocket in manifest.get("rockets", []):
		if not rocket.get("stages", []) is Array or rocket.stages.is_empty() or rocket.stages.size() > 16:
			return {"valid": false, "reason": "Rocket requires between 1 and 16 stages"}
		if not rocket.get("compatible_launchpads", []) is Array or not rocket.get("default_features", []) is Array:
			return {"valid": false, "reason": "Rocket is missing compatible launchpad or feature arrays"}
		var stage_ids: Array[String] = []
		for stage in rocket.stages:
			if not stage is Dictionary or str(stage.get("stage_id", "")).is_empty():
				return {"valid": false, "reason": "Rocket contains an invalid stage definition"}
			if stage_ids.has(str(stage.stage_id)):
				return {"valid": false, "reason": "Rocket contains duplicate stage IDs"}
			stage_ids.append(str(stage.stage_id))
			for field in ["dry_mass_kg", "propellant_mass_kg", "thrust_n", "specific_impulse_s", "engine_count"]:
				if not stage.has(field) or not (stage[field] is int or stage[field] is float) or not is_finite(float(stage[field])) or float(stage[field]) < 0.0:
					return {"valid": false, "reason": "Rocket stage missing or has invalid " + field}
			if int(stage.engine_count) <= 0:
				return {"valid": false, "reason": "Rocket stage engine_count must be positive"}
	for pad in manifest.get("launchpads", []):
		if not pad.has("compatible_rocket_ids") or not pad.compatible_rocket_ids is Array or not pad.has("tower_id"):
			return {"valid": false, "reason": "Launchpad is missing compatibility or tower data"}
		var spawn: Variant = pad.get("spawn_position_m", [0.0, 0.0])
		if not spawn is Array or spawn.size() != 2:
			return {"valid": false, "reason": "Launchpad spawn_position_m must contain two coordinates"}
		for coordinate in spawn:
			if not (coordinate is int or coordinate is float) or not is_finite(float(coordinate)):
				return {"valid": false, "reason": "Launchpad spawn coordinates must be finite numbers"}
	for feature in manifest.get("features", []):
		if not feature.has("requires") or not feature.requires is Array or not feature.has("conflicts") or not feature.conflicts is Array:
			return {"valid": false, "reason": "Feature is missing dependency/conflict arrays"}
	for profile in manifest.get("mission_profiles", []):
		if not profile.get("features", []) is Array or not profile.get("compatible_rocket_ids", []) is Array or not profile.get("compatible_launchpads", []) is Array:
			return {"valid": false, "reason": "Mission profile feature and compatibility fields must be arrays"}
	return {"valid": true, "reason": ""}

func _disable_pack(pack_id: String, reason: String) -> void:
	disabled_packs.append({"pack_id": pack_id, "reason": reason})
	load_errors.append("Disabled content pack %s: %s" % [pack_id, reason])

func resolve_vehicle_variant_runtime(variant_id: String) -> Dictionary:
	var assembly := vehicle_catalog.resolve_variant(variant_id)
	if not bool(assembly.get("valid", false)):
		return {"valid": false, "reason": str(assembly.get("reason", "Unknown vehicle variant"))}
	var readiness := vehicle_catalog.runtime_readiness(variant_id)
	return {"valid": bool(readiness.get("ready", false)), "assembly": assembly, "runtime": readiness, "reason": "" if bool(readiness.get("ready", false)) else "Vehicle variant is not runtime-ready: " + str(readiness.get("missing", []))}

func rocket_ids() -> Array[String]:
	var ids: Array[String] = []
	for key in rockets.keys():
		ids.append(str(key))
	ids.sort()
	return ids

func launchpad_ids_for_rocket(rocket_id: String) -> Array[String]:
	var ids: Array[String] = []
	if not rockets.has(rocket_id):
		return ids
	var allowed: Array = rockets[rocket_id].get("compatible_launchpads", [])
	for key in launchpads:
		if allowed.has(key) and launchpads[key].get("compatible_rocket_ids", []).has(rocket_id):
			ids.append(str(key))
	ids.sort()
	return ids

func feature_ids_for_configuration(rocket_id: String, launchpad_id: String) -> Array[String]:
	var ids: Array[String] = []
	if not rockets.has(rocket_id) or not launchpads.has(launchpad_id):
		return ids
	for key in features:
		var feature: Dictionary = features[key]
		var rocket_filter: Array = feature.get("compatible_rocket_ids", [])
		var pad_filter: Array = feature.get("compatible_launchpads", [])
		if (rocket_filter.is_empty() or rocket_filter.has(rocket_id)) and (pad_filter.is_empty() or pad_filter.has(launchpad_id)):
			ids.append(str(key))
	ids.sort()
	return ids

func validate_configuration(rocket_id: String, launchpad_id: String, selected_features: Array) -> Dictionary:
	if not rockets.has(rocket_id):
		return {"valid": false, "reason": "Unknown rocket"}
	if not launchpads.has(launchpad_id):
		return {"valid": false, "reason": "Unknown launchpad"}
	if not launchpad_ids_for_rocket(rocket_id).has(launchpad_id):
		return {"valid": false, "reason": "Rocket is incompatible with selected launchpad"}
	var compatible := feature_ids_for_configuration(rocket_id, launchpad_id)
	var selected: Array[String] = []
	for feature_id in selected_features:
		var id := str(feature_id)
		if not compatible.has(id):
			return {"valid": false, "reason": "Feature is unavailable for this rocket/pad: " + id}
		if selected.has(id):
			return {"valid": false, "reason": "Duplicate feature: " + id}
		selected.append(id)
	for feature_id in selected:
		var feature: Dictionary = features[feature_id]
		for required in feature.get("requires", []):
			if not selected.has(str(required)):
				return {"valid": false, "reason": "Feature %s requires %s" % [feature_id, required]}
		for conflict in feature.get("conflicts", []):
			if selected.has(str(conflict)):
				return {"valid": false, "reason": "Conflicting features: %s and %s" % [feature_id, conflict]}
	return {"valid": true, "reason": ""}

func default_features_for_rocket(rocket_id: String) -> Array[String]:
	var result: Array[String] = []
	if rockets.has(rocket_id):
		for feature_id in rockets[rocket_id].get("default_features", []):
			result.append(str(feature_id))
	return result

func mission_profile_ids_for_configuration(rocket_id: String, launchpad_id: String) -> Array[String]:
	var ids: Array[String] = []
	var compatible_features := feature_ids_for_configuration(rocket_id, launchpad_id)
	for profile_id in mission_profiles:
		var profile: Dictionary = mission_profiles[profile_id]
		var rocket_filter: Array = profile.get("compatible_rocket_ids", [])
		var pad_filter: Array = profile.get("compatible_launchpads", [])
		if not rocket_filter.is_empty() and not rocket_filter.has(rocket_id):
			continue
		if not pad_filter.is_empty() and not pad_filter.has(launchpad_id):
			continue
		var supported := true
		for feature_id in profile.get("features", []):
			if not compatible_features.has(str(feature_id)):
				supported = false
				break
		if not supported:
			continue
		var validation := validate_configuration(rocket_id, launchpad_id, profile.get("features", []))
		if bool(validation.get("valid", false)):
			ids.append(str(profile_id))
	ids.sort()
	return ids

func pack_versions_for_definitions(definitions: Array) -> Dictionary:
	var versions: Dictionary = {}
	var pending: Array[String] = []
	for definition in definitions:
		if definition is Dictionary:
			var pack_id := str(definition.get("pack_id", ""))
			if not pack_id.is_empty() and not pending.has(pack_id):
				pending.append(pack_id)
	while not pending.is_empty():
		var pack_id: String = pending.pop_front()
		if versions.has(pack_id) or not packs.has(pack_id):
			continue
		var pack: Dictionary = packs[pack_id]
		versions[pack_id] = str(pack.get("version", "0.0.0"))
		for dependency in pack.get("dependencies", []):
			var dependency_id := str(dependency)
			if not versions.has(dependency_id) and not pending.has(dependency_id):
				pending.append(dependency_id)
	return versions

func mission_profile_ids() -> Array[String]:
	var ids: Array[String] = []
	for key in mission_profiles:
		ids.append(str(key))
	ids.sort()
	return ids

func resolve_vehicle_variant(variant_id: String) -> Dictionary:
	return vehicle_catalog.resolve_variant(variant_id)

func vehicle_family_ids() -> Array[String]:
	return vehicle_catalog.family_ids()

func resolve_vehicle_stack(stack_id: String) -> Dictionary:
	return vehicle_catalog.resolve_stack_preset(stack_id)
