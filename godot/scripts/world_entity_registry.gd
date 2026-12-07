extends RefCounted
class_name WorldEntityRegistry

var world_id: String = ""
var _entities: Dictionary = {}

func bind_world(new_world_id: String) -> bool:
	if new_world_id.strip_edges().is_empty():
		return false
	if world_id != new_world_id:
		_entities.clear()
		world_id = new_world_id
	return true

func register_entity(entity: Dictionary) -> bool:
	var entity_id := str(entity.get("entity_id", "")).strip_edges()
	if world_id.is_empty() or entity_id.is_empty() or _entities.has(entity_id):
		return false
	var copy := entity.duplicate(true)
	copy["entity_id"] = entity_id
	copy["world_id"] = world_id
	_entities[entity_id] = copy
	return true

func get_entity(entity_id: String) -> Dictionary:
	if not _entities.has(entity_id):
		return {}
	var entity: Dictionary = _entities[entity_id]
	return entity.duplicate(true)

func update_entity(entity_id: String, patch: Dictionary) -> bool:
	if not _entities.has(entity_id) or patch.has("entity_id") or patch.has("world_id"):
		return false
	var entity: Dictionary = _entities[entity_id]
	for key in patch:
		entity[key] = patch[key]
	_entities[entity_id] = entity
	return true

func remove_entity(entity_id: String) -> bool:
	if not _entities.has(entity_id):
		return false
	_entities.erase(entity_id)
	return true

func list_entities(entity_type: String = "") -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for entity_id in _entities:
		var entity: Dictionary = _entities[entity_id]
		if entity_type.is_empty() or str(entity.get("entity_type", "")) == entity_type:
			result.append(entity.duplicate(true))
	return result

func clear() -> void:
	_entities.clear()
