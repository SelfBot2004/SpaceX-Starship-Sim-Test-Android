extends RefCounted
class_name MissionPlanValidator

static func validate(plan: Dictionary, vehicle: Dictionary, facility: Dictionary, payloads: Array = []) -> Array[String]:
	var errors: Array[String] = []
	if plan.is_empty():
		errors.append("Mission plan is empty.")
	if str(vehicle.get("id", "")).is_empty():
		errors.append("A vehicle configuration must be selected.")
	if str(facility.get("id", "")).is_empty():
		errors.append("A launch or recovery facility must be selected.")
	var vehicle_family := str(vehicle.get("family", ""))
	var supported_families: Array = facility.get("supported_vehicle_families", [])
	if not supported_families.is_empty() and not supported_families.has(vehicle_family):
		errors.append("Selected facility does not declare support for vehicle family '%s'." % vehicle_family)
	var route := str(plan.get("route_type", ""))
	if route.is_empty():
		errors.append("A route_type is required.")
	var recovery_type := str(plan.get("recovery_type", ""))
	var supported_recoveries: Array = vehicle.get("supported_recovery_types", [])
	if not recovery_type.is_empty() and not supported_recoveries.is_empty() and not supported_recoveries.has(recovery_type):
		errors.append("Selected vehicle does not declare support for recovery type '%s'." % recovery_type)
	for payload in payloads:
		if not payload is Dictionary:
			errors.append("Every payload manifest entry must be an object.")
			continue
		if str(payload.get("id", "")).is_empty():
			errors.append("A payload is missing its id.")
		if float(payload.get("mass_kg", -1.0)) < 0.0:
			errors.append("Payload '%s' has an invalid mass." % str(payload.get("id", "unknown")))
	return errors

static func is_valid(plan: Dictionary, vehicle: Dictionary, facility: Dictionary, payloads: Array = []) -> bool:
	return validate(plan, vehicle, facility, payloads).is_empty()
