class_name VehicleStage
extends RefCounted
## Data-only stage definition. All values are SI units; defaults are prototype tuning.

var stage_id := "stage"
var display_name := "Stage"
var stage_role := "propulsive"
var height_m := 0.0
var diameter_m := 0.0
var attached_component_dimensions: Array[Dictionary] = []
var dry_mass_kg := 100000.0
var propellant_mass_kg := 100000.0
var thrust_n := 0.0
var thrust_sea_level_n := 0.0
var thrust_vacuum_n := 0.0
var specific_impulse_s := 330.0
var specific_impulse_sea_level_s := 0.0
var engine_count := 1
var sea_level_engine_count := 0
var vacuum_engine_count := 0
var attached := true
var engines_ignited := false
var engine_restart_capable := false
var engine_ignition_count := 0
var engine_restart_count := 0
var max_engine_restarts := 0
var throttle := 0.0
var failed_engine_indices: Array[int] = []
## Planned cutoffs are distinct from engine failures and persist with the stage.
var cutoff_engine_indices: Array[int] = []
var maximum_gimbal_angle_rad := deg_to_rad(5.0)
var gimbal_command_rad := 0.0

func active_engine_count() -> int:
	var inactive_indices: Array[int] = failed_engine_indices.duplicate()
	for engine_index in cutoff_engine_indices:
		if not inactive_indices.has(engine_index):
			inactive_indices.append(engine_index)
	return maxi(0, engine_count - inactive_indices.size())

func cutoff_engine(engine_index: int) -> bool:
	if engine_index < 0 or engine_index >= engine_count:
		return false
	if failed_engine_indices.has(engine_index) or cutoff_engine_indices.has(engine_index):
		return false
	cutoff_engine_indices.append(engine_index)
	cutoff_engine_indices.sort()
	return true

func available_thrust_n() -> float:
	if engine_count <= 0:
		return 0.0
	return maxf(0.0, thrust_vacuum_n if thrust_vacuum_n > 0.0 else thrust_n) * float(active_engine_count()) / float(engine_count)

func available_thrust_sea_level_n() -> float:
	var reference := thrust_sea_level_n if thrust_sea_level_n > 0.0 else (thrust_vacuum_n if thrust_vacuum_n > 0.0 else thrust_n)
	if engine_count <= 0:
		return 0.0
	return maxf(0.0, reference) * float(active_engine_count()) / float(engine_count)

func gimbal_angle_rad() -> float:
	return clampf(gimbal_command_rad, -absf(maximum_gimbal_angle_rad), absf(maximum_gimbal_angle_rad))

func fail_engine(engine_index: int) -> bool:
	if engine_index < 0 or engine_index >= engine_count or failed_engine_indices.has(engine_index):
		return false
	failed_engine_indices.append(engine_index)
	failed_engine_indices.sort()
	return true

func restore_engine(engine_index: int) -> bool:
	var index := failed_engine_indices.find(engine_index)
	if index < 0:
		return false
	failed_engine_indices.remove_at(index)
	return true

func total_mass_kg() -> float:
	return dry_mass_kg + propellant_mass_kg if attached else 0.0

func current_thrust_n() -> float:
	if not attached or not engines_ignited:
		return 0.0
	return available_thrust_n() * clampf(throttle, 0.0, 1.0)

func to_dict() -> Dictionary:
	return {
		"stage_id": stage_id, "display_name": display_name, "stage_role": stage_role,
		"height_m": height_m, "diameter_m": diameter_m,
		"attached_component_dimensions": attached_component_dimensions.duplicate(true),
		"dry_mass_kg": dry_mass_kg, "propellant_mass_kg": propellant_mass_kg,
		"thrust_n": thrust_n, "thrust_sea_level_n": thrust_sea_level_n, "thrust_vacuum_n": thrust_vacuum_n,
		"specific_impulse_s": specific_impulse_s, "specific_impulse_sea_level_s": specific_impulse_sea_level_s,
		"engine_count": engine_count, "sea_level_engine_count": sea_level_engine_count, "vacuum_engine_count": vacuum_engine_count, "attached": attached,
		"engines_ignited": engines_ignited, "engine_restart_capable": engine_restart_capable,
		"engine_ignition_count": engine_ignition_count, "engine_restart_count": engine_restart_count, "max_engine_restarts": max_engine_restarts,
		"throttle": throttle,
		"failed_engine_indices": failed_engine_indices.duplicate(),
		"cutoff_engine_indices": cutoff_engine_indices.duplicate(),
		"maximum_gimbal_angle_rad": maximum_gimbal_angle_rad,
		"gimbal_command_rad": gimbal_command_rad
	}

static func from_dict(data: Dictionary) -> VehicleStage:
	var stage := VehicleStage.new()
	stage.stage_id = str(data.get("stage_id", "stage"))
	stage.display_name = str(data.get("display_name", stage.stage_id))
	stage.stage_role = str(data.get("stage_role", "propulsive"))
	stage.height_m = maxf(0.0, float(data.get("height_m", 0.0)))
	stage.diameter_m = maxf(0.0, float(data.get("diameter_m", 0.0)))
	var attached_dimensions: Variant = data.get("attached_component_dimensions", [])
	stage.attached_component_dimensions.clear()
	if attached_dimensions is Array:
		for attached_component in attached_dimensions:
			if attached_component is Dictionary:
				stage.attached_component_dimensions.append(attached_component.duplicate(true))
	stage.dry_mass_kg = maxf(0.0, float(data.get("dry_mass_kg", 0.0)))
	stage.propellant_mass_kg = maxf(0.0, float(data.get("propellant_mass_kg", 0.0)))
	stage.thrust_n = maxf(0.0, float(data.get("thrust_n", 0.0)))
	stage.thrust_sea_level_n = maxf(0.0, float(data.get("thrust_sea_level_n", 0.0)))
	stage.thrust_vacuum_n = maxf(0.0, float(data.get("thrust_vacuum_n", 0.0)))
	stage.specific_impulse_s = maxf(0.0, float(data.get("specific_impulse_s", 0.0)))
	stage.specific_impulse_sea_level_s = maxf(0.0, float(data.get("specific_impulse_sea_level_s", 0.0)))
	stage.engine_count = maxi(0, int(data.get("engine_count", 0)))
	stage.sea_level_engine_count = maxi(0, int(data.get("sea_level_engine_count", 0)))
	stage.vacuum_engine_count = maxi(0, int(data.get("vacuum_engine_count", 0)))
	stage.attached = bool(data.get("attached", true))
	stage.engines_ignited = bool(data.get("engines_ignited", false))
	stage.engine_restart_capable = bool(data.get("engine_restart_capable", false))
	stage.engine_ignition_count = maxi(0, int(data.get("engine_ignition_count", 1 if stage.engines_ignited else 0)))
	stage.engine_restart_count = maxi(0, int(data.get("engine_restart_count", 0)))
	stage.max_engine_restarts = maxi(0, int(data.get("max_engine_restarts", 0)))
	stage.throttle = clampf(float(data.get("throttle", 0.0)), 0.0, 1.0)
	stage.maximum_gimbal_angle_rad = clampf(float(data.get("maximum_gimbal_angle_rad", deg_to_rad(5.0))), 0.0, deg_to_rad(15.0))
	stage.gimbal_command_rad = clampf(float(data.get("gimbal_command_rad", 0.0)), -stage.maximum_gimbal_angle_rad, stage.maximum_gimbal_angle_rad)
	var failed: Array = data.get("failed_engine_indices", [])
	for engine_index in failed:
		stage.fail_engine(int(engine_index))
	var cut_off: Array = data.get("cutoff_engine_indices", [])
	for engine_index in cut_off:
		stage.cutoff_engine(int(engine_index))
	return stage
