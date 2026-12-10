class_name VehicleStack
extends RefCounted

const StageDefinition = preload("res://simulation/vehicle_stage.gd")
const Contracts = preload("res://simulation/simulation_contracts.gd")
## Ordered, data-driven stack with independent stage engines and explicit separation events.

const SCHEMA_VERSION := 1
var stages: Array[StageDefinition] = []
var active_stage_index := 0
var events: Array[Dictionary] = []
var hot_staging_armed := false

func _init() -> void:
	if stages.is_empty():
		var booster := StageDefinition.new()
		booster.stage_id = "super_heavy"
		booster.display_name = "Super Heavy"
		# DLR V1 reusable model: 311 t dry, 3,300 t propellant.
		# Engine performance uses the 33-engine Raptor 2 V1 model; estimates are
		# attributed in data/vehicle_catalog/assembly_sources.json.
		booster.dry_mass_kg = 311000.0
		booster.propellant_mass_kg = 3300000.0
		booster.thrust_n = 70059000.0
		booster.thrust_sea_level_n = 70059000.0
		booster.thrust_vacuum_n = 74580000.0
		booster.specific_impulse_s = 347.0
		booster.specific_impulse_sea_level_s = 326.0
		booster.engine_count = 33
		var ship := StageDefinition.new()
		ship.stage_id = "starship"
		ship.display_name = "Starship"
		ship.dry_mass_kg = 118000.0
		ship.propellant_mass_kg = 1200000.0
		ship.thrust_n = 15000000.0
		ship.specific_impulse_s = 359.0
		ship.engine_count = 6
		stages = [booster, ship]

func total_mass_kg() -> float:
	var total := 0.0
	for stage in stages:
		total += stage.total_mass_kg()
	return total

func active_stage() -> VehicleStage:
	if active_stage_index < 0 or active_stage_index >= stages.size():
		return null
	return stages[active_stage_index]

func ignite_active_stage(throttle_command: float = 1.0) -> bool:
	var stage := active_stage()
	if stage == null or not stage.attached or stage.propellant_mass_kg <= 0.0:
		return false
	if stage.engines_ignited or stage.engine_ignition_count > 0:
		return false
	stage.engines_ignited = true
	stage.engine_ignition_count = 1
	stage.throttle = clampf(throttle_command, 0.0, 1.0)
	events.append({"event": "ENGINE_IGNITION", "stage_id": stage.stage_id, "throttle": stage.throttle})
	return true

func shutdown_active_stage() -> bool:
	var stage := active_stage()
	if stage == null or not stage.attached or not stage.engines_ignited:
		return false
	stage.engines_ignited = false
	stage.throttle = 0.0
	events.append({"event": "ENGINE_SHUTDOWN", "stage_id": stage.stage_id})
	return true

## Planned engine-group cutoffs change thrust/propellant flow without recording a failure.
func cutoff_active_stage_engines(engine_indices: Array[int], event_id: String = "") -> bool:
	var stage := active_stage()
	if stage == null or not stage.attached or not stage.engines_ignited or engine_indices.is_empty():
		return false
	var unique_indices: Array[int] = []
	for engine_index in engine_indices:
		if engine_index < 0 or engine_index >= stage.engine_count:
			return false
		if unique_indices.has(engine_index) or stage.failed_engine_indices.has(engine_index) or stage.cutoff_engine_indices.has(engine_index):
			return false
		unique_indices.append(engine_index)
	for engine_index in unique_indices:
		if not stage.cutoff_engine(engine_index):
			return false
	events.append({
		"event": "ENGINE_GROUP_CUTOFF",
		"stage_id": stage.stage_id,
		"engine_indices": unique_indices.duplicate(),
		"active_engine_count": stage.active_engine_count(),
		"event_id": event_id
	})
	return true

func restart_active_stage(throttle_command: float = 1.0) -> bool:
	var stage := active_stage()
	if stage == null or not stage.attached or stage.engines_ignited:
		return false
	if not stage.engine_restart_capable or stage.engine_restart_count >= stage.max_engine_restarts:
		return false
	if stage.engine_count <= 0 or stage.propellant_mass_kg <= 0.0 or stage.failed_engine_indices.size() >= stage.engine_count:
		return false
	# A planned engine-group cutoff is a commanded shutdown, not an engine failure.
	# A restartable stage must restore those engines while preserving failed-engine
	# state; otherwise an S-IVB relight is recorded but produces zero thrust.
	var reactivated_cutoff_indices: Array[int] = stage.cutoff_engine_indices.duplicate()
	stage.cutoff_engine_indices.clear()
	stage.engine_restart_count += 1
	stage.engine_ignition_count += 1
	stage.engines_ignited = true
	stage.throttle = clampf(throttle_command, 0.0, 1.0)
	events.append({
		"event": "ENGINE_RESTART",
		"stage_id": stage.stage_id,
		"restart_count": stage.engine_restart_count,
		"reactivated_cutoff_engine_indices": reactivated_cutoff_indices,
		"active_engine_count": stage.active_engine_count(),
		"throttle": stage.throttle
	})
	return true

func arm_hot_staging() -> bool:
	if active_stage_index + 1 >= stages.size():
		return false
	var upper := stages[active_stage_index + 1]
	if not upper.attached or upper.propellant_mass_kg <= 0.0 or upper.engines_ignited or upper.engine_ignition_count > 0:
		return false
	upper.engines_ignited = true
	upper.engine_ignition_count = maxi(1, upper.engine_ignition_count)
	upper.throttle = 0.0
	hot_staging_armed = true
	events.append({"event": "UPPER_STAGE_PREIGNITION", "stage_id": upper.stage_id})
	return true

func separate_active_stage(separation_impulse_m_s: float = 2.0) -> bool:
	var lower := active_stage()
	if lower == null or active_stage_index + 1 >= stages.size():
		return false
	if hot_staging_armed and not stages[active_stage_index + 1].engines_ignited:
		return false
	lower.attached = false
	lower.engines_ignited = false
	lower.throttle = 0.0
	active_stage_index += 1
	var upper := active_stage()
	events.append({
		"event": "HOT_STAGE_SEPARATION" if hot_staging_armed else "STAGE_SEPARATION",
		"separated_stage": lower.stage_id,
		"active_stage": upper.stage_id,
		"separation_impulse_m_s": maxf(0.0, separation_impulse_m_s)
	})
	hot_staging_armed = false
	return true

func to_dict() -> Dictionary:
	var stage_data: Array[Dictionary] = []
	for stage in stages:
		stage_data.append(stage.to_dict())
	return {
		"schema_version": SCHEMA_VERSION,
		"active_stage_index": active_stage_index,
		"stages": stage_data,
		"events": events.duplicate(true),
		"hot_staging_armed": hot_staging_armed
	}

func from_dict(data: Dictionary) -> bool:
	if int(data.get("schema_version", 0)) != SCHEMA_VERSION:
		return false
	var source: Array = data.get("stages", [])
	if source.is_empty():
		return false
	var rebuilt: Array[StageDefinition] = []
	var seen_stage_ids: Array[String] = []
	for item in source:
		var validation := Contracts.validate_stage_definition(item)
		if not bool(validation.valid):
			return false
		var stage_id := str(item.stage_id)
		if seen_stage_ids.has(stage_id):
			return false
		seen_stage_ids.append(stage_id)
		rebuilt.append(VehicleStage.from_dict(item))
	var index := int(data.get("active_stage_index", 0))
	if index < 0 or index >= rebuilt.size():
		return false
	stages = rebuilt
	active_stage_index = index
	events.clear()
	var saved_events: Array = data.get("events", [])
	for event in saved_events:
		if event is Dictionary:
			events.append(event.duplicate(true))
	hot_staging_armed = bool(data.get("hot_staging_armed", false))
	return true
