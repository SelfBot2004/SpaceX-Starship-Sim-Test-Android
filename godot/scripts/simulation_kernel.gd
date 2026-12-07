extends Node
class_name SimulationKernel

signal simulation_tick(simulation_time_s: float, delta_s: float)
signal simulation_event(simulation_time_s: float, event_id: String, details: Dictionary)

var clock: SimulationClock
var entities: WorldEntityRegistry
var telemetry: TelemetryRecorder
var component_condition: ComponentConditionStore
var active_world_id: String = ""
var running: bool = false

func _ready() -> void:
	clock = SimulationClock.new()
	entities = WorldEntityRegistry.new()
	telemetry = TelemetryRecorder.new()
	component_condition = ComponentConditionStore.new()
	set_physics_process(true)

func bind_world(world_id: String, saved_time_s: float = 0.0) -> bool:
	if world_id.strip_edges().is_empty():
		return false
	active_world_id = world_id
	entities.bind_world(world_id)
	clock.set_simulation_time(saved_time_s)
	running = false
	return true

func start_simulation() -> void:
	running = not active_world_id.is_empty()
	clock.paused = not running

func pause_simulation() -> void:
	running = false
	clock.paused = true

func set_time_acceleration(multiplier: float) -> void:
	clock.set_time_scale(multiplier)

func record_event(event_id: String, details: Dictionary = {}) -> void:
	if active_world_id.is_empty() or event_id.strip_edges().is_empty():
		return
	telemetry.record_event(clock.simulation_time_s, event_id, details)
	simulation_event.emit(clock.simulation_time_s, event_id, details.duplicate(true))

func _physics_process(real_delta_s: float) -> void:
	if not running or clock == null:
		return
	for step_s in clock.advance_frame(real_delta_s):
		simulation_tick.emit(clock.simulation_time_s, step_s)

func export_runtime_metadata() -> Dictionary:
	return {
		"world_id": active_world_id,
		"simulation_time_s": clock.simulation_time_s,
		"time_scale": clock.time_scale,
		"running": running,
		"entity_count": entities.list_entities().size(),
		"telemetry_sample_count": telemetry.snapshot().size()
	}
