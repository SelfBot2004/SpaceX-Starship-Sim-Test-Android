class_name FlightPlan
extends RefCounted
## Versioned, editable sequence of flight objectives. No execution logic lives here.

const SCHEMA_VERSION := 1
const MAX_STEPS := 64
const SUPPORTED_ACTIONS := [
	"AUTOPILOT_VERTICAL",
	"AUTOPILOT_GRAVITY_TURN",
	"AUTOPILOT_TARGET_ALTITUDE",
	"IGNITE_ACTIVE_STAGE",
	"ARM_HOT_STAGING",
	"STAGE_SEPARATION",
	"ORBITAL_INSERTION",
	"ENTRY_SEQUENCE",
	"BOOSTER_RECOVERY",
	"BOOSTER_RECOVERY_START",
	"LANDING_BURN",
	"LANDING_GUIDANCE_OFF",
	"CUTOFF"
]
var plan_id := "starship_launch_orbit_return"
var display_name := "Starship launch, orbit and return"
var steps: Array[Dictionary] = []

func _init() -> void:
	if steps.is_empty():
		steps = [
			{"id": "liftoff", "phase": "ASCENT", "action": "AUTOPILOT_VERTICAL", "target_altitude_m": 1500.0, "enabled": true},
			{"id": "gravity_turn", "phase": "ASCENT", "action": "AUTOPILOT_GRAVITY_TURN", "target_altitude_m": 80000.0, "enabled": true},
			{"id": "upper_stage_preignition", "phase": "STAGING", "action": "ARM_HOT_STAGING", "enabled": true},
			{"id": "stage_separation", "phase": "STAGING", "action": "STAGE_SEPARATION", "separation_impulse_m_s": 2.0, "enabled": true},
			{"id": "booster_return_start", "phase": "RECOVERY", "action": "BOOSTER_RECOVERY_START", "target_downrange_m": 0.0, "enabled": true},
			{"id": "orbit_insert", "phase": "ORBITAL", "action": "ORBITAL_INSERTION", "target_altitude_m": 200000.0, "enabled": true},
			{"id": "ship_return", "phase": "ENTRY", "action": "ENTRY_SEQUENCE", "enabled": true},
			{"id": "engine_cutoff", "phase": "LANDING", "action": "CUTOFF", "enabled": true}
		]

func add_step(step: Dictionary) -> bool:
	if steps.size() >= MAX_STEPS or not _valid_step(step):
		return false
	var new_id := str(step.get("id", ""))
	for existing in steps:
		if str(existing.get("id", "")) == new_id:
			return false
	steps.append(step.duplicate(true))
	return true

func update_step(index: int, changes: Dictionary) -> bool:
	if index < 0 or index >= steps.size():
		return false
	var updated := steps[index].duplicate(true)
	for key in changes:
		updated[key] = changes[key]
	if not _valid_step(updated):
		return false
	var updated_id := str(updated.get("id", ""))
	for existing_index in range(steps.size()):
		if existing_index != index and str(steps[existing_index].get("id", "")) == updated_id:
			return false
	steps[index] = updated
	return true

func remove_step(index: int) -> bool:
	if index < 0 or index >= steps.size():
		return false
	steps.remove_at(index)
	return true

func to_dict() -> Dictionary:
	return {"schema_version": SCHEMA_VERSION, "plan_id": plan_id, "display_name": display_name, "steps": steps.duplicate(true)}

func to_json() -> String:
	return JSON.stringify(to_dict(), "\t")

func from_dict(data: Dictionary) -> bool:
	if int(data.get("schema_version", 0)) != SCHEMA_VERSION:
		return false
	var candidate_data: Variant = data.get("steps", [])
	if not candidate_data is Array or candidate_data.size() > MAX_STEPS:
		return false
	var candidate: Array = candidate_data
	var seen_ids: Array[String] = []
	for item in candidate:
		if not item is Dictionary or not _valid_step(item):
			return false
		var item_id := str(item.get("id", ""))
		if seen_ids.has(item_id):
			return false
		seen_ids.append(item_id)
	plan_id = str(data.get("plan_id", "custom_plan"))
	display_name = str(data.get("display_name", "Custom flight plan"))
	steps.clear()
	for item in candidate:
		steps.append(item.duplicate(true))
	return true

func save_to_file(path: String) -> Error:
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		return FileAccess.get_open_error()
	file.store_string(to_json())
	return file.get_error()

func load_from_file(path: String) -> bool:
	if not FileAccess.file_exists(path):
		return false
	var parsed := JSON.parse_string(FileAccess.get_file_as_string(path))
	return parsed is Dictionary and from_dict(parsed)

func _valid_step(step: Dictionary) -> bool:
	var step_id := str(step.get("id", ""))
	var action := str(step.get("action", ""))
	var target_altitude := float(step.get("target_altitude_m", 0.0))
	if step_id.is_empty() or not SUPPORTED_ACTIONS.has(action):
		return false
	if not is_finite(target_altitude) or target_altitude < 0.0:
		return false
	if step.has("throttle"):
		var throttle := float(step.get("throttle", 0.0))
		if not is_finite(throttle) or throttle < 0.0 or throttle > 1.0:
			return false
	if step.has("separation_impulse_m_s"):
		var impulse := float(step.get("separation_impulse_m_s", 0.0))
		if not is_finite(impulse) or impulse < 0.0:
			return false
	if step.has("target_downrange_m") and not is_finite(float(step.get("target_downrange_m", 0.0))):
		return false
	if step.has("target_pitch_rad"):
		var pitch_target := float(step.get("target_pitch_rad", 0.0))
		if not is_finite(pitch_target) or pitch_target < -PI or pitch_target > PI:
			return false
	if step.has("max_throttle"):
		var throttle_limit := float(step.get("max_throttle", 1.0))
		if not is_finite(throttle_limit) or throttle_limit < 0.0 or throttle_limit > 1.0:
			return false
	if step.has("gravity_turn_exponent"):
		var turn_exponent := float(step.get("gravity_turn_exponent", 1.0))
		if not is_finite(turn_exponent) or turn_exponent < 0.25 or turn_exponent > 4.0:
			return false
	return true
