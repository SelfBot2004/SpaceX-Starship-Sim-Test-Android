extends RefCounted
class_name TelemetryRecorder

var capacity: int = 20000
var _samples: Array[Dictionary] = []
var _next_sequence: int = 0

func configure(max_samples: int) -> void:
	capacity = maxi(max_samples, 1)
	while _samples.size() > capacity:
		_samples.pop_front()

func record(simulation_time_s: float, channel: String, values: Dictionary, source: String = "simulation") -> void:
	if channel.strip_edges().is_empty():
		return
	var sample := {
		"sequence": _next_sequence,
		"time_s": maxf(simulation_time_s, 0.0),
		"channel": channel,
		"source": source,
		"values": values.duplicate(true)
	}
	_next_sequence += 1
	_samples.append(sample)
	while _samples.size() > capacity:
		_samples.pop_front()

func record_event(simulation_time_s: float, event_id: String, details: Dictionary = {}) -> void:
	record(simulation_time_s, "event", {"event_id": event_id, "details": details}, "event_bus")

func snapshot() -> Array[Dictionary]:
	var copy: Array[Dictionary] = []
	for sample in _samples:
		copy.append(sample.duplicate(true))
	return copy

func samples_for_channel(channel: String) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for sample in _samples:
		if str(sample.get("channel", "")) == channel:
			result.append(sample.duplicate(true))
	return result

func clear() -> void:
	_samples.clear()
	_next_sequence = 0
