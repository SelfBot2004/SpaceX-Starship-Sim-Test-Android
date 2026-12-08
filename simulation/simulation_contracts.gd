class_name SimulationContracts
extends RefCounted
## Shared, versioned data contracts for deterministic simulation and QA records.
## All physical quantities use SI units. Coordinates are local tangent/radial metres.

const SCHEMA_VERSION := 1
const COORDINATE_FRAME := "LOCAL_TANGENT_RADIAL"
const UNITS := "SI"

static func validate_simulation_state(data: Variant) -> Dictionary:
	if not data is Dictionary:
		return _failure("Simulation state must be a Dictionary")
	if int(data.get("schema_version", 0)) != SCHEMA_VERSION:
		return _failure("Unsupported simulation-state schema_version")
	for key in ["simulation_time_s", "position_m", "velocity_m_s", "attitude_rad"]:
		if not data.has(key):
			return _failure("Simulation state missing required field: " + key)
	if not _finite_number(data.simulation_time_s) or float(data.simulation_time_s) < 0.0:
		return _failure("simulation_time_s must be finite and non-negative")
	if not _finite_vector(data.position_m) or not _finite_vector(data.velocity_m_s):
		return _failure("Position and velocity must be finite two-component vectors")
	if not _finite_number(data.attitude_rad):
		return _failure("attitude_rad must be finite")
	return _success()

static func validate_stage_definition(data: Variant) -> Dictionary:
	if not data is Dictionary:
		return _failure("Stage definition must be a Dictionary")
	for key in ["stage_id", "dry_mass_kg", "propellant_mass_kg", "thrust_n", "specific_impulse_s", "engine_count"]:
		if not data.has(key):
			return _failure("Stage definition missing required field: " + key)
	if str(data.stage_id).strip_edges().is_empty():
		return _failure("stage_id cannot be empty")
	for key in ["dry_mass_kg", "propellant_mass_kg", "thrust_n", "specific_impulse_s"]:
		if not _finite_number(data[key]) or float(data[key]) < 0.0:
			return _failure(key + " must be finite and non-negative")
	if int(data.engine_count) < 0:
		return _failure("engine_count must be non-negative")
	var sea_level_engines := int(data.get("sea_level_engine_count", 0))
	var vacuum_engines := int(data.get("vacuum_engine_count", 0))
	if sea_level_engines < 0 or vacuum_engines < 0 or sea_level_engines + vacuum_engines > int(data.engine_count):
		return _failure("Sea-level and vacuum engine counts must be non-negative and cannot exceed engine_count")
	if float(data.specific_impulse_s) <= 0.0 and float(data.thrust_n) > 0.0:
		return _failure("A thrust-producing stage requires positive specific impulse")
	return _success()

static func validate_vehicle_definition(data: Variant) -> Dictionary:
	if not data is Dictionary:
		return _failure("Vehicle definition must be a Dictionary")
	if int(data.get("schema_version", 0)) != SCHEMA_VERSION:
		return _failure("Unsupported vehicle-definition schema_version")
	for key in ["vehicle_id", "display_name", "stages"]:
		if not data.has(key):
			return _failure("Vehicle definition missing required field: " + key)
	if str(data.vehicle_id).strip_edges().is_empty() or str(data.display_name).strip_edges().is_empty():
		return _failure("Vehicle identity fields cannot be empty")
	if not data.stages is Array or data.stages.is_empty():
		return _failure("Vehicle must contain at least one stage")
	var seen_ids: Array[String] = []
	for stage_data in data.stages:
		var result := validate_stage_definition(stage_data)
		if not bool(result.valid):
			return result
		var stage_id := str(stage_data.stage_id)
		if seen_ids.has(stage_id):
			return _failure("Duplicate stage_id: " + stage_id)
		seen_ids.append(stage_id)
	return _success()

static func validate_scenario_definition(data: Variant) -> Dictionary:
	if not data is Dictionary:
		return _failure("Scenario definition must be a Dictionary")
	if int(data.get("schema_version", 0)) != SCHEMA_VERSION:
		return _failure("Unsupported scenario schema_version")
	for key in ["scenario_id", "vehicle_id", "seed", "initial_altitude_m"]:
		if not data.has(key):
			return _failure("Scenario definition missing required field: " + key)
	if str(data.scenario_id).strip_edges().is_empty() or str(data.vehicle_id).strip_edges().is_empty():
		return _failure("Scenario identity fields cannot be empty")
	if not _finite_number(data.initial_altitude_m) or float(data.initial_altitude_m) < 0.0:
		return _failure("initial_altitude_m must be finite and non-negative")
	return _success()

static func validate_flight_event(data: Variant) -> Dictionary:
	if not data is Dictionary:
		return _failure("Flight event must be a Dictionary")
	for key in ["event_code", "simulation_time_s", "severity"]:
		if not data.has(key):
			return _failure("Flight event missing required field: " + key)
	if str(data.event_code).strip_edges().is_empty():
		return _failure("event_code cannot be empty")
	if not _finite_number(data.simulation_time_s) or float(data.simulation_time_s) < 0.0:
		return _failure("Flight event time must be finite and non-negative")
	if not ["INFO", "WARNING", "ERROR", "CRITICAL"].has(str(data.severity)):
		return _failure("Flight event severity is invalid")
	return _success()

static func _finite_vector(value: Variant) -> bool:
	if value is Vector2:
		return is_finite(value.x) and is_finite(value.y)
	if value is Array and value.size() == 2:
		return _finite_number(value[0]) and _finite_number(value[1])
	return false

static func _finite_number(value: Variant) -> bool:
	return (value is int or value is float) and is_finite(float(value))

static func _success() -> Dictionary:
	return {"valid": true, "error": ""}

static func _failure(message: String) -> Dictionary:
	return {"valid": false, "error": message}
