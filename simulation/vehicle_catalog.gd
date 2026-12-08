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
