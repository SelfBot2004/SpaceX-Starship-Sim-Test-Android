extends RefCounted
class_name PayloadDeploymentController

const PayloadManifestScript = preload("res://scripts/payload_manifest.gd")

const EARTH_MEAN_RADIUS_M := 6371000.0

const STATE_STORED := "STORED"
const STATE_ARMED := "ARMED"
const STATE_DEPLOYED := "DEPLOYED"

var world_id := ""
var minimum_release_altitude_m := 80000.0
var minimum_release_speed_m_s := 1000.0
var _payloads: Dictionary = {}

func bind_world(new_world_id: String) -> bool:
	if new_world_id.strip_edges().is_empty():
		return false
	if world_id != new_world_id:
		world_id = new_world_id
		_payloads.clear()
	return true

func load_manifest(entries: Array, maximum_mass_kg: float = INF) -> Array[String]:
	var errors := PayloadManifestScript.validate(entries, maximum_mass_kg)
	if not errors.is_empty():
		return errors
	if world_id.is_empty():
		errors.append("Bind a persistent World before loading payloads.")
		return errors
	_payloads.clear()
	for entry in entries:
		var payload: Dictionary = entry.duplicate(true)
		payload["state"] = STATE_STORED
		payload["world_id"] = world_id
		_payloads[str(payload.id)] = payload
	return errors

func arm_payload(payload_id: String, host_altitude_m: float, host_speed_m_s: float) -> bool:
	if not _payloads.has(payload_id) or not is_finite(host_altitude_m) or not is_finite(host_speed_m_s):
		return false
	var payload: Dictionary = _payloads[payload_id]
	if str(payload.get("world_id", "")) != world_id or str(payload.get("state", "")) != STATE_STORED:
		return false
	if host_altitude_m < minimum_release_altitude_m or host_speed_m_s < minimum_release_speed_m_s:
		return false
	payload["state"] = STATE_ARMED
	payload["armed_altitude_m"] = host_altitude_m
	_payloads[payload_id] = payload
	return true

func deploy_payload(payload_id: String, host_position_m: Vector3, host_velocity_m_s: Vector3, separation_velocity_world_m_s: Vector3 = Vector3.ZERO) -> Dictionary:
	if not _payloads.has(payload_id) or not host_position_m.is_finite() or not host_velocity_m_s.is_finite() or not separation_velocity_world_m_s.is_finite():
		return {}
	var payload: Dictionary = _payloads[payload_id]
	if str(payload.get("world_id", "")) != world_id or str(payload.get("state", "")) != STATE_ARMED:
		return {}
	var deployment := {
		"id": payload_id,
		"world_id": world_id,
		"mass_kg": float(payload.get("mass_kg", 0.0)),
		"position_m": host_position_m,
		"velocity_m_s": host_velocity_m_s + separation_velocity_world_m_s,
		"separation_velocity_world_m_s": separation_velocity_world_m_s,
		"deployment_altitude_m": maxf(host_position_m.length() - EARTH_MEAN_RADIUS_M, 0.0),
		"state": STATE_DEPLOYED
	}
	payload["state"] = STATE_DEPLOYED
	payload["deployment"] = deployment.duplicate(true)
	_payloads[payload_id] = payload
	return deployment.duplicate(true)

func get_payload(payload_id: String) -> Dictionary:
	if not _payloads.has(payload_id):
		return {}
	return _payloads[payload_id].duplicate(true)

func list_payloads() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for payload in _payloads.values():
		result.append(payload.duplicate(true))
	return result

func snapshot() -> Dictionary:
	return {"world_id": world_id, "payloads": _payloads.duplicate(true)}

func restore(state: Dictionary) -> bool:
	var saved_world := str(state.get("world_id", ""))
	var saved_payloads: Variant = state.get("payloads", {})
	if saved_world.is_empty() or not saved_payloads is Dictionary:
		return false
	for payload_id in saved_payloads:
		var payload: Variant = saved_payloads[payload_id]
		if not payload is Dictionary or str(payload.get("id", "")) != str(payload_id) or str(payload.get("world_id", "")) != saved_world:
			return false
		if str(payload.get("state", "")) not in [STATE_STORED, STATE_ARMED, STATE_DEPLOYED]:
			return false
	world_id = saved_world
	_payloads = saved_payloads.duplicate(true)
	return true
