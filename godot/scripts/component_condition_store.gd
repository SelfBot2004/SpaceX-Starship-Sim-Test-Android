extends RefCounted
class_name ComponentConditionStore

var _condition: Dictionary = {}

func register_component(component_id: String, initial_health: float = 1.0) -> bool:
	var key := component_id.strip_edges()
	if key.is_empty() or _condition.has(key):
		return false
	_condition[key] = clampf(initial_health, 0.0, 1.0)
	return true

func health(component_id: String) -> float:
	return float(_condition.get(component_id, -1.0))

# Damage is applied only from an explicit simulation event; this class does not invent random failures.
func apply_damage(component_id: String, damage_fraction: float) -> bool:
	if not _condition.has(component_id) or damage_fraction < 0.0:
		return false
	_condition[component_id] = clampf(float(_condition[component_id]) - damage_fraction, 0.0, 1.0)
	return true

func repair(component_id: String, restored_fraction: float) -> bool:
	if not _condition.has(component_id) or restored_fraction < 0.0:
		return false
	_condition[component_id] = clampf(float(_condition[component_id]) + restored_fraction, 0.0, 1.0)
	return true

func is_serviceable(component_id: String, minimum_health: float = 0.8) -> bool:
	return health(component_id) >= clampf(minimum_health, 0.0, 1.0)

func export_state() -> Dictionary:
	return _condition.duplicate(true)

func import_state(state: Dictionary) -> void:
	_condition.clear()
	for key in state:
		if state[key] is int or state[key] is float:
			_condition[str(key)] = clampf(float(state[key]), 0.0, 1.0)
