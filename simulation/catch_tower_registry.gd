class_name CatchTowerRegistry
extends RefCounted
## Two independent Starbase towers. Either tower can receive either vehicle stage.
## Catch envelopes are simplified 2D gameplay constraints, not a structural load solver.

const TOWER_1 := "tower_1_pad_1"
const TOWER_2 := "tower_2_pad_2"

var towers: Dictionary = {}

func _init() -> void:
	towers = {
		TOWER_1: {
			"tower_id": TOWER_1,
			"pad_id": "pad_1",
			"generation": "historic_tower_1",
			"catch_ship": true,
			"catch_super_heavy": true,
			"target_downrange_m": 0.0,
			"catch_altitude_m": 50.0,
			"max_horizontal_error_m": 8.0,
			"max_vertical_error_m": 7.0,
			"max_speed_m_s": 2.0,
			"max_attitude_rad": deg_to_rad(5.0),
			"available": true
		},
		TOWER_2: {
			"tower_id": TOWER_2,
			"pad_id": "pad_2",
			"generation": "current_tower_2",
			"catch_ship": true,
			"catch_super_heavy": true,
			"target_downrange_m": 0.0,
			"catch_altitude_m": 50.0,
			"max_horizontal_error_m": 8.0,
			"max_vertical_error_m": 7.0,
			"max_speed_m_s": 2.0,
			"max_attitude_rad": deg_to_rad(5.0),
			"available": true
		}
	}

func tower_ids() -> Array[String]:
	return [TOWER_1, TOWER_2]

func supports(tower_id: String, vehicle_type: String) -> bool:
	if not towers.has(tower_id):
		return false
	var tower: Dictionary = towers[tower_id]
	if not bool(tower.get("available", false)):
		return false
	match vehicle_type:
		"ship":
			return bool(tower.get("catch_ship", false))
		"super_heavy":
			return bool(tower.get("catch_super_heavy", false))
		_:
			return false

func set_target_downrange(tower_id: String, downrange_m: float) -> bool:
	if not towers.has(tower_id) or not is_finite(downrange_m):
		return false
	towers[tower_id]["target_downrange_m"] = downrange_m
	return true

func set_available(tower_id: String, available: bool) -> bool:
	if not towers.has(tower_id):
		return false
	towers[tower_id]["available"] = available
	return true

func evaluate_catch(tower_id: String, vehicle_type: String, position_m: Vector2, velocity_m_s: Vector2, attitude_rad: float) -> Dictionary:
	if not towers.has(tower_id):
		return _rejected("UNKNOWN_TOWER")
	if not supports(tower_id, vehicle_type):
		return _rejected("VEHICLE_OR_TOWER_UNAVAILABLE")
	var tower: Dictionary = towers[tower_id]
	var horizontal_error := position_m.x - float(tower["target_downrange_m"])
	var vertical_error := position_m.y - float(tower["catch_altitude_m"])
	var speed := velocity_m_s.length()
	var reasons: Array[String] = []
	if absf(horizontal_error) > float(tower["max_horizontal_error_m"]):
		reasons.append("HORIZONTAL_MISALIGNMENT")
	if absf(vertical_error) > float(tower["max_vertical_error_m"]):
		reasons.append("CATCH_HEIGHT_MISMATCH")
	if speed > float(tower["max_speed_m_s"]):
		reasons.append("RELATIVE_SPEED_TOO_HIGH")
	if absf(wrapf(attitude_rad, -PI, PI)) > float(tower["max_attitude_rad"]):
		reasons.append("ATTITUDE_OUT_OF_LIMIT")
	return {
		"accepted": reasons.is_empty(),
		"tower_id": tower_id,
		"vehicle_type": vehicle_type,
		"horizontal_error_m": horizontal_error,
		"vertical_error_m": vertical_error,
		"relative_speed_m_s": speed,
		"reasons": reasons
	}

func _rejected(reason: String) -> Dictionary:
	return {"accepted": false, "tower_id": "", "vehicle_type": "", "reasons": [reason]}

func to_dict() -> Dictionary:
	return {"schema_version": 1, "towers": towers.duplicate(true)}

func from_dict(data: Dictionary) -> bool:
	if int(data.get("schema_version", 0)) != 1:
		return false
	var incoming: Variant = data.get("towers", {})
	if not incoming is Dictionary:
		return false
	for tower_id in [TOWER_1, TOWER_2]:
		if not incoming.has(tower_id) or not incoming[tower_id] is Dictionary:
			return false
		var entry: Dictionary = incoming[tower_id]
		for key in ["catch_ship", "catch_super_heavy", "available"]:
			if typeof(entry.get(key)) != TYPE_BOOL:
				return false
		for key in ["target_downrange_m", "catch_altitude_m", "max_horizontal_error_m", "max_vertical_error_m", "max_speed_m_s", "max_attitude_rad"]:
			if not entry.has(key) or not is_finite(float(entry[key])):
				return false
		if float(entry["max_horizontal_error_m"]) < 0.0 or float(entry["max_vertical_error_m"]) < 0.0 or float(entry["max_speed_m_s"]) < 0.0 or float(entry["max_attitude_rad"]) < 0.0:
			return false
	towers = incoming.duplicate(true)
	return true
