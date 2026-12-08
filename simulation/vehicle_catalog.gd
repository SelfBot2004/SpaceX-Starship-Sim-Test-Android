class_name VehicleCatalog
extends RefCounted
## Resolves immutable family base assemblies into variant-specific vehicle definitions.

var families: Dictionary = {}
var variants: Dictionary = {}
var components: Dictionary = {}
var stack_presets: Dictionary = {}
var load_error := ""

func load_from_file(path: String = "res://data/vehicle_catalog/vehicle_families.json") -> bool:
	if not FileAccess.file_exists(path):
		load_error = "Vehicle family catalog is missing: " + path
		return false
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not parsed is Dictionary:
		load_error = "Vehicle family catalog is not a JSON object"
		return false
	return load_data(parsed)

func load_stack_presets(path: String = "res://data/vehicle_catalog/stack_presets.json") -> bool:
	stack_presets.clear()
	if not FileAccess.file_exists(path):
		load_error = "Vehicle stack preset file is missing: " + path
		return false
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not parsed is Dictionary or not parsed.get("stack_presets", []) is Array:
		load_error = "Vehicle stack preset file is invalid"
		return false
	for preset in parsed.get("stack_presets", []):
		if not preset is Dictionary:
			load_error = "Invalid vehicle stack preset"
			return false
		var stack_id := str(preset.get("stack_id", ""))
		var ship_id := str(preset.get("ship_variant_id", ""))
		var booster_id := str(preset.get("booster_variant_id", ""))
		if stack_id.is_empty() or stack_presets.has(stack_id) or not variants.has(ship_id) or not variants.has(booster_id):
			load_error = "Stack preset has duplicate ID or unresolved vehicle variant: " + stack_id
			return false
		if str(variants[ship_id].get("content_type", "")) != "spacecraft_stage" or str(variants[booster_id].get("content_type", "")) != "booster":
			load_error = "Stack preset must reference a ship and a booster: " + stack_id
			return false
		stack_presets[stack_id] = preset.duplicate(true)
	return true

func resolve_stack_preset(stack_id: String) -> Dictionary:
	if not stack_presets.has(stack_id):
		return {"valid": false, "reason": "Unknown vehicle stack preset: " + stack_id}
	var preset: Dictionary = stack_presets[stack_id]
	var ship := resolve_variant(str(preset.get("ship_variant_id", "")))
	var booster := resolve_variant(str(preset.get("booster_variant_id", "")))
	if not bool(ship.get("valid", false)) or not bool(booster.get("valid", false)):
		return {"valid": false, "reason": "Stack preset references an invalid vehicle variant"}
	return {"valid": true, "stack_id": stack_id, "display_name": str(preset.get("display_name", stack_id)), "historical_status": str(preset.get("historical_status", "")), "hot_stage_interface": str(preset.get("hot_stage_interface", "")), "ship": ship, "booster": booster}

func load_data(data: Dictionary) -> bool:
	families.clear()
	variants.clear()
	components.clear()
	load_error = ""
	if int(data.get("schema_version", 0)) != 1:
		load_error = "Unsupported vehicle catalog schema"
		return false
	for component_entry in data.get("components", []):
		if not component_entry is Dictionary:
			load_error = "Invalid component definition"
			return false
		var component_id := str(component_entry.get("component_id", ""))
		if component_id.is_empty() or components.has(component_id):
			load_error = "Missing or duplicate component ID"
			return false
		components[component_id] = component_entry.duplicate(true)
	for component_id in components:
		var engine_component_id := str(components[component_id].get("engine_component_id", ""))
		if not engine_component_id.is_empty() and not components.has(engine_component_id):
			load_error = "Component references missing engine definition: " + engine_component_id
			return false
	for family_entry in data.get("families", []):
		if not family_entry is Dictionary:
			load_error = "Invalid vehicle family definition"
			return false
		var family_id := str(family_entry.get("family_id", ""))
		if family_id.is_empty() or families.has(family_id):
			load_error = "Missing or duplicate family ID"
			return false
		families[family_id] = family_entry.duplicate(true)
		for variant_entry in family_entry.get("variants", []):
			if not variant_entry is Dictionary:
				load_error = "Invalid vehicle variant in family " + family_id
				return false
			var variant_id := str(variant_entry.get("variant_id", ""))
			if variant_id.is_empty() or variants.has(variant_id):
				load_error = "Missing or duplicate variant ID"
				return false
			var variant_data: Dictionary = variant_entry.duplicate(true)
			variant_data["family_id"] = family_id
			variants[variant_id] = variant_data
	for variant_id in variants:
		var parent_value: Variant = variants[variant_id].get("inherits", null)
		var parent_id := "" if parent_value == null else str(parent_value)
		if not parent_id.is_empty() and not variants.has(parent_id):
			load_error = "Variant inherits missing parent: " + parent_id
			return false
		if not parent_id.is_empty() and str(variants[parent_id].get("family_id", "")) != str(variants[variant_id].get("family_id", "")):
			load_error = "Variant cannot inherit from another vehicle family"
			return false
	for variant_id in variants:
		var result := _resolve_variant(str(variant_id), [])
		if not bool(result.get("valid", false)):
			load_error = str(result.get("reason", "Variant resolution failed"))
			return false
	return true

func resolve_variant(variant_id: String) -> Dictionary:
	if not variants.has(variant_id):
		return {"valid": false, "reason": "Unknown vehicle variant: " + variant_id}
	return _resolve_variant(variant_id, [])

func _resolve_variant(variant_id: String, resolving: Array[String]) -> Dictionary:
	if resolving.has(variant_id):
		return {"valid": false, "reason": "Vehicle variant inheritance cycle: " + variant_id}
	if not variants.has(variant_id):
		return {"valid": false, "reason": "Unknown vehicle variant: " + variant_id}
	var variant: Dictionary = variants[variant_id]
	var parent_value: Variant = variant.get("inherits", null)
	var parent_id := "" if parent_value == null else str(parent_value)
	var resolved: Dictionary = {
		"valid": true,
		"family_id": str(variant.get("family_id", "")),
		"variant_id": variant_id,
		"display_name": str(variant.get("display_name", variant_id)),
		"assembly": {},
		"component_instances": [],
		"assembly_base_id": str(variant.get("assembly_base", "")),
		"assembly_status": str(variant.get("assembly_status", "NOT_ASSEMBLED"))
	}
	if not parent_id.is_empty():
		var next_resolving := resolving.duplicate()
		next_resolving.append(variant_id)
		var parent_result := _resolve_variant(parent_id, next_resolving)
		if not bool(parent_result.get("valid", false)):
			return parent_result
		resolved["assembly"] = parent_result.get("assembly", {}).duplicate(true)
		resolved["component_instances"] = parent_result.get("component_instances", []).duplicate(true)
		if str(resolved.get("assembly_base_id", "")).is_empty():
			resolved["assembly_base_id"] = str(parent_result.get("assembly_base_id", ""))
		if str(resolved.get("assembly_status", "NOT_ASSEMBLED")) == "NOT_ASSEMBLED":
			resolved["assembly_status"] = str(parent_result.get("assembly_status", "NOT_ASSEMBLED"))
	var patch: Variant = variant.get("variant_patch", {})
	if not patch is Dictionary:
		return {"valid": false, "reason": "Variant patch must be an object: " + variant_id}
	resolved["assembly"] = _deep_merge(resolved["assembly"], patch)
	var explicit_instances: Variant = variant.get("component_instances", [])
	if explicit_instances is Array and not explicit_instances.is_empty():
		resolved["component_instances"] = explicit_instances.duplicate(true)
	var operations: Variant = variant.get("component_instance_operations", [])
	if not operations is Array:
		return {"valid": false, "reason": "Component instance operations must be an array"}
	for operation in operations:
		if not operation is Dictionary:
			return {"valid": false, "reason": "Invalid component instance operation"}
		var op := str(operation.get("op", ""))
		var component_id := str(operation.get("component_id", ""))
		match op:
			"set_count":
				if not _has_component(component_id):
					return {"valid": false, "reason": "Variant references missing component: " + component_id}
				var count := int(operation.get("count", 0))
				if count <= 0:
					return {"valid": false, "reason": "Component instance count must be positive"}
				var found := false
				for instance in resolved["component_instances"]:
					if str(instance.get("component_id", "")) == component_id:
						instance["count"] = count
						found = true
				if not found:
					return {"valid": false, "reason": "Cannot patch count for absent component: " + component_id}
			"add":
				if not _has_component(component_id):
					return {"valid": false, "reason": "Variant references missing component: " + component_id}
				var add_count := int(operation.get("count", 1))
				if add_count <= 0:
					return {"valid": false, "reason": "Component instance count must be positive"}
				resolved["component_instances"].append({"component_id": component_id, "count": add_count, "placement": operation.get("placement", {})})
			"remove":
				var removed := false
				for index in range(resolved["component_instances"].size() - 1, -1, -1):
					if str(resolved["component_instances"][index].get("component_id", "")) == component_id:
						resolved["component_instances"].remove_at(index)
						removed = true
				if not removed:
					return {"valid": false, "reason": "Cannot remove absent component: " + component_id}
			_:
				return {"valid": false, "reason": "Unsupported component instance operation: " + op}
	for instance in resolved["component_instances"]:
		if not instance is Dictionary or not _has_component(str(instance.get("component_id", ""))):
			return {"valid": false, "reason": "Resolved assembly references an unknown component"}
		if int(instance.get("count", 0)) <= 0:
			return {"valid": false, "reason": "Resolved component count must be positive"}
	return resolved

## Produces an explicit runtime-readiness report. Missing physical values are never guessed.
## Produces an explicit runtime-readiness report. Published mass fields may be
## combined arithmetically; missing performance values are never guessed.
func runtime_readiness(variant_id: String) -> Dictionary:
	var resolved := resolve_variant(variant_id)
	if not bool(resolved.get("valid", false)):
		return {"ready": false, "variant_id": variant_id, "missing": [str(resolved.get("reason", "Variant resolution failed"))], "stages": []}
	var missing: Array[String] = []
	var runtime_stages: Array[Dictionary] = []
	var stage_index_by_component: Dictionary = {}
	var instances: Array = resolved.get("component_instances", [])
	for instance in instances:
		var component_id := str(instance.get("component_id", ""))
		var component: Dictionary = components.get(component_id, {})
		var component_type := str(component.get("component_type", "")).to_lower()
		var count := int(instance.get("count", 0))
		if ["spacecraft", "spacecraft_payload", "payload"].has(component_type):
			var payload_mass: Variant = component.get("mass_kg", component.get("dry_mass_kg", null))
			if count <= 0 or payload_mass == null or not is_finite(float(payload_mass)) or float(payload_mass) <= 0.0:
				missing.append("%s: payload mass_kg or instance count is invalid" % component_id)
				continue
			runtime_stages.append({
				"stage_id": component_id,
				"display_name": str(component.get("display_name", component_id)),
				"instance_count": count,
				"dry_mass_kg": float(payload_mass) * count,
				"propellant_mass_kg": 0.0,
				"thrust_n": 0.0,
				"thrust_sea_level_n": 0.0,
				"thrust_vacuum_n": 0.0,
				"specific_impulse_s": 0.0,
				"specific_impulse_sea_level_s": 0.0,
				"engine_count": 0,
				"stage_role": "payload",
				"source_component_id": component_id,
				"mass_reference_condition": str(component.get("mass_reference_condition", "unspecified")),
				"height_m": float(component.get("height_m", 0.0)),
				"diameter_m": float(component.get("diameter_m", 0.0))
			})
			continue
		if not ["stage", "spacecraft_stage", "booster", "booster_stage", "reusable_booster", "strap_on_booster", "orbital_transfer_stage"].has(component_type):
			continue
		var dry_mass: Variant = component.get("dry_mass_kg", null)
		var propellant_mass: Variant = component.get("propellant_mass_kg", null)
		var derived_propellant := false
		if propellant_mass == null and component.has("fuelled_mass_kg") and dry_mass != null:
			var fuelled_mass := float(component.get("fuelled_mass_kg", 0.0))
			var dry_value := float(dry_mass)
			if is_finite(fuelled_mass) and is_finite(dry_value) and fuelled_mass > dry_value and dry_value >= 0.0:
				propellant_mass = fuelled_mass - dry_value
				derived_propellant = true
		var engine_count := int(component.get("engine_count", 0))
		var engine_id := str(component.get("engine_component_id", ""))
		var engine: Dictionary = components.get(engine_id, {})
		var isp: Variant = component.get("specific_impulse_s", engine.get("specific_impulse_s", null))
		var isp_sea_level: Variant = component.get("specific_impulse_sea_level_s", engine.get("specific_impulse_sea_level_s", null))
		var thrust_sea_level: Variant = component.get("thrust_sea_level_n", null)
		var thrust_vacuum: Variant = component.get("thrust_vacuum_n", null)
		var thrust: Variant = component.get("thrust_n", null)
		if thrust == null:
			thrust = thrust_vacuum if thrust_vacuum != null else thrust_sea_level
		var thrust_condition := str(component.get("thrust_reference_condition", ""))
		if component.has("thrust_reference_n") and ["sea_level", "vacuum"].has(thrust_condition):
			if thrust == null:
				thrust = component.get("thrust_reference_n", null)
			if thrust_condition == "sea_level" and thrust_sea_level == null:
				thrust_sea_level = component.get("thrust_reference_n", null)
			elif thrust_condition == "vacuum" and thrust_vacuum == null:
				thrust_vacuum = component.get("thrust_reference_n", null)
		if thrust == null and not engine.is_empty():
			var engine_thrust: Variant = engine.get("thrust_sea_level_n", engine.get("thrust_vacuum_n", null))
			if engine_thrust != null and engine_count > 0:
				thrust = float(engine_thrust) * float(engine_count)
		var prefix := "%s (%s)" % [str(component.get("display_name", component_id)), component_id]
		if count <= 0:
			missing.append(prefix + ": instance count must be positive")
		if dry_mass == null or not is_finite(float(dry_mass)) or float(dry_mass) <= 0.0:
			missing.append(prefix + ": positive dry_mass_kg is unknown")
		if propellant_mass == null or not is_finite(float(propellant_mass)) or float(propellant_mass) <= 0.0:
			missing.append(prefix + ": positive propellant mass is unknown")
		if isp == null or not is_finite(float(isp)) or float(isp) <= 0.0:
			missing.append(prefix + ": positive specific_impulse_s is unknown")
		if thrust == null or not is_finite(float(thrust)) or float(thrust) <= 0.0:
			missing.append(prefix + ": positive stage thrust is unavailable")
		if engine_count <= 0:
			missing.append(prefix + ": engine_count is unknown or zero")
		if engine_id.is_empty() or not components.has(engine_id):
			missing.append(prefix + ": a valid engine definition is required")
		if component.has("thrust_reference_n") and not ["sea_level", "vacuum"].has(thrust_condition):
			missing.append(prefix + ": thrust_reference_condition must identify sea_level or vacuum")
		if dry_mass != null and propellant_mass != null and isp != null and thrust != null and count > 0 and engine_count > 0 and not engine_id.is_empty() and components.has(engine_id):
			var stage_entry := {
				"stage_id": component_id,
				"display_name": str(component.get("display_name", component_id)),
				"stage_role": "booster" if ["booster", "booster_stage", "reusable_booster", "strap_on_booster"].has(component_type) else "propulsive",
				"instance_count": count,
				"height_m": float(component.get("height_m", 0.0)),
				"diameter_m": float(component.get("diameter_m", 0.0)),
				"dry_mass_kg": float(dry_mass) * count,
				"propellant_mass_kg": float(propellant_mass) * count,
				"thrust_n": float(thrust) * count,
				"thrust_sea_level_n": float(thrust_sea_level) * count if thrust_sea_level != null else 0.0,
				"thrust_vacuum_n": float(thrust_vacuum) * count if thrust_vacuum != null else 0.0,
				"specific_impulse_s": float(isp),
				"specific_impulse_sea_level_s": float(isp_sea_level) if isp_sea_level != null else 0.0,
				"engine_count": engine_count * count,
				"sea_level_engine_count": int(component.get("sea_level_engine_count", 0)) * count,
				"vacuum_engine_count": int(component.get("vacuum_engine_count", 0)) * count,
				"engine_restart_capable": bool(component.get("engine_restart_capable", engine.get("restart_capable", false))),
				"max_engine_restarts": int(component.get("max_engine_restarts", engine.get("max_restarts", 0))),
				"engine_component_id": engine_id,
				"thrust_reference_condition": thrust_condition,
				"source_component_id": component_id,
				"mass_evidence": str(component.get("mass_evidence", component.get("evidence", "UNSPECIFIED"))),
				"mass_estimate_basis": str(component.get("mass_estimate_basis", "")),
				"performance_note": str(engine.get("performance_note", "")),
				"derived_fields": ["propellant_mass_kg=fuelled_mass_kg-dry_mass_kg"] if derived_propellant else []
			}
			stage_index_by_component[component_id] = runtime_stages.size()
			runtime_stages.append(stage_entry)
	# Explicitly attached non-propulsive hardware contributes to the host stage's dry mass.
	for instance in instances:
		var component_id := str(instance.get("component_id", ""))
		var component: Dictionary = components.get(component_id, {})
		var host_id := str(component.get("attached_to_component_id", ""))
		if host_id.is_empty():
			continue
		var count := int(instance.get("count", 0))
		var attached_mass: Variant = component.get("dry_mass_kg", null)
		if not stage_index_by_component.has(host_id):
			missing.append("%s: attached host stage is not present in this assembly" % component_id)
			continue
		if count <= 0 or attached_mass == null or not is_finite(float(attached_mass)) or float(attached_mass) <= 0.0:
			missing.append("%s: attached dry mass or instance count is invalid" % component_id)
			continue
		var host_index := int(stage_index_by_component[host_id])
		runtime_stages[host_index]["dry_mass_kg"] = float(runtime_stages[host_index]["dry_mass_kg"]) + float(attached_mass) * count
		runtime_stages[host_index].set("attached_component_ids", runtime_stages[host_index].get("attached_component_ids", []) + [component_id])
		var attached_height := float(component.get("height_m", 0.0))
		var attached_diameter := float(component.get("diameter_m", 0.0))
		if attached_height > 0.0 and attached_diameter > 0.0:
			var attached_dimensions: Array = runtime_stages[host_index].get("attached_component_dimensions", [])
			attached_dimensions.append({
				"component_id": component_id,
				"height_m": attached_height,
				"diameter_m": attached_diameter,
				"position": str(component.get("stack_attachment_position", "unspecified"))
			})
			runtime_stages[host_index]["attached_component_dimensions"] = attached_dimensions
	if runtime_stages.is_empty():
		missing.append("No complete propulsion stage components are available")
	return {
		"ready": missing.is_empty(),
		"variant_id": variant_id,
		"family_id": str(resolved.get("family_id", "")),
		"assembly_status": str(resolved.get("assembly_status", "NOT_ASSEMBLED")),
		"missing": missing,
		"stages": runtime_stages if missing.is_empty() else []
	}

func _has_component(component_id: String) -> bool:
	return components.has(component_id)

func _deep_merge(base: Dictionary, patch: Dictionary) -> Dictionary:
	var result: Dictionary = base.duplicate(true)
	for key in patch:
		if patch[key] is Dictionary and result.get(key) is Dictionary:
			result[key] = _deep_merge(result[key], patch[key])
		else:
			result[key] = patch[key].duplicate(true) if patch[key] is Dictionary or patch[key] is Array else patch[key]
	return result

func family_ids() -> Array[String]:
	var ids: Array[String] = []
	for family_id in families:
		ids.append(str(family_id))
	ids.sort()
	return ids

func variant_ids_for_family(family_id: String) -> Array[String]:
	var ids: Array[String] = []
	if not families.has(family_id):
		return ids
	for variant in families[family_id].get("variants", []):
		ids.append(str(variant.get("variant_id", "")))
	return ids
