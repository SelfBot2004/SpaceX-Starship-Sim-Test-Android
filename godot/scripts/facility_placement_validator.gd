extends RefCounted
class_name FacilityPlacementValidator

# Validates a proposed sandbox placement; it does not create geometry or certify real-world construction.
static func validate(candidate: Dictionary, site_limits: Dictionary = {}) -> Array[String]:
	var errors: Array[String] = []
	if str(candidate.get("id", "")).strip_edges().is_empty():
		errors.append("Facility placement requires an id.")
	var position: Variant = candidate.get("position_m", Vector3.ZERO)
	if not position is Vector3 or not position.is_finite():
		errors.append("Facility placement requires a finite Vector3 position_m.")
	var footprint: Variant = candidate.get("footprint_m", Vector2.ZERO)
	if not footprint is Vector2 or footprint.x <= 0.0 or footprint.y <= 0.0:
		errors.append("Facility footprint_m must contain positive width and length.")
	var slope := float(candidate.get("terrain_slope_deg", 0.0))
	var maximum_slope := float(site_limits.get("maximum_slope_deg", 5.0))
	if slope < 0.0 or slope > maximum_slope:
		errors.append("Terrain slope %.2f degrees exceeds placement limit %.2f degrees." % [slope, maximum_slope])
	var clearance := float(candidate.get("clearance_m", 0.0))
	var required_clearance := float(site_limits.get("minimum_clearance_m", 0.0))
	if clearance < required_clearance:
		errors.append("Facility clearance %.2f m is below required %.2f m." % [clearance, required_clearance])
	var bounds: Variant = site_limits.get("bounds_m", Vector4(-INF, INF, -INF, INF))
	if bounds is Vector4 and position is Vector3:
		if position.x < bounds.x or position.x > bounds.y or position.z < bounds.z or position.z > bounds.w:
			errors.append("Facility placement lies outside the configured site bounds.")
	return errors
