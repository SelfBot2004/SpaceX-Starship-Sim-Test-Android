extends RefCounted
class_name PayloadManifest

static func validate(entries: Array, maximum_mass_kg: float = INF) -> Array[String]:
	var errors: Array[String] = []
	var seen: Dictionary = {}
	var total_mass := 0.0
	for index in range(entries.size()):
		var item: Variant = entries[index]
		if not item is Dictionary:
			errors.append("Payload entry %d must be an object." % index)
			continue
		var payload_id := str(item.get("id", "")).strip_edges()
		if payload_id.is_empty():
			errors.append("Payload entry %d is missing an id." % index)
		elif seen.has(payload_id):
			errors.append("Duplicate payload id '%s'." % payload_id)
		else:
			seen[payload_id] = true
		var mass := float(item.get("mass_kg", -1.0))
		if not is_finite(mass) or mass < 0.0:
			errors.append("Payload '%s' has an invalid mass." % payload_id)
		else:
			total_mass += mass
		if item.has("dimensions_m"):
			var dimensions: Variant = item["dimensions_m"]
			if not dimensions is Vector3 or dimensions.x <= 0.0 or dimensions.y <= 0.0 or dimensions.z <= 0.0:
				errors.append("Payload '%s' has invalid dimensions_m." % payload_id)
	if total_mass > maximum_mass_kg:
		errors.append("Payload mass %.2f kg exceeds declared limit %.2f kg." % [total_mass, maximum_mass_kg])
	return errors

static func total_mass_kg(entries: Array) -> float:
	var total := 0.0
	for item in entries:
		if item is Dictionary:
			total += maxf(float(item.get("mass_kg", 0.0)), 0.0)
	return total
