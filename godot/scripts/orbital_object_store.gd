extends RefCounted
class_name OrbitalObjectStore

var world_id: String = ""
var _objects: Dictionary = {}

func bind_world(new_world_id: String) -> bool:
	if new_world_id.strip_edges().is_empty():
		return false
	if world_id != new_world_id:
		world_id = new_world_id
		_objects.clear()
	return true

func add_object(object_state: Dictionary) -> bool:
	var object_id := str(object_state.get("id", "")).strip_edges()
	if world_id.is_empty() or object_id.is_empty() or _objects.has(object_id):
		return false
	var position: Variant = object_state.get("position_m", Vector3.ZERO)
	var velocity: Variant = object_state.get("velocity_m_s", Vector3.ZERO)
	if not position is Vector3 or not velocity is Vector3 or position.length() <= 1.0:
		return false
	var saved := object_state.duplicate(true)
	saved["world_id"] = world_id
	_objects[object_id] = saved
	return true

func update_state(object_id: String, position_m: Vector3, velocity_m_s: Vector3) -> bool:
	if not _objects.has(object_id) or position_m.length() <= 1.0:
		return false
	var state: Dictionary = _objects[object_id]
	state["position_m"] = position_m
	state["velocity_m_s"] = velocity_m_s
	_objects[object_id] = state
	return true

func get_object(object_id: String) -> Dictionary:
	var state: Dictionary = _objects.get(object_id, {})
	return state.duplicate(true)

func list_objects() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for key in _objects:
		var state: Dictionary = _objects[key]
		result.append(state.duplicate(true))
	return result
