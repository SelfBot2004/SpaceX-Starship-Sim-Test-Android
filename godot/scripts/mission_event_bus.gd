extends RefCounted
class_name MissionEventBus

signal event_published(event: Dictionary)

var world_id: String = ""
var _sequence: int = 0
var _history: Array[Dictionary] = []
var history_limit: int = 5000

func bind_world(new_world_id: String) -> bool:
	if new_world_id.strip_edges().is_empty():
		return false
	if world_id != new_world_id:
		world_id = new_world_id
		_sequence = 0
		_history.clear()
	return true

func publish(event_id: String, simulation_time_s: float, details: Dictionary = {}, severity: String = "INFO") -> Dictionary:
	if world_id.is_empty() or event_id.strip_edges().is_empty():
		return {}
	var event := {
		"world_id": world_id,
		"sequence": _sequence,
		"event_id": event_id,
		"time_s": maxf(simulation_time_s, 0.0),
		"severity": severity,
		"details": details.duplicate(true)
	}
	_sequence += 1
	_history.append(event)
	while _history.size() > maxi(history_limit, 1):
		_history.pop_front()
	event_published.emit(event.duplicate(true))
	return event.duplicate(true)

func history() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for event in _history:
		result.append(event.duplicate(true))
	return result
