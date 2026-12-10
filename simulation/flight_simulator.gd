class_name FlightSimulator
extends RefCounted
## Fixed-step coordinator for active ship/stack and detached booster bodies.

const StackModel = preload("res://simulation/vehicle_stack.gd")
const FlightBody = preload("res://simulation/flight_state.gd")
const FlightModelRef = preload("res://simulation/flight_model.gd")
const AutopilotModel = preload("res://simulation/autopilot.gd")
const FlightPlanModel = preload("res://simulation/flight_plan.gd")
const LandingGuidanceModel = preload("res://simulation/landing_guidance.gd")
const OrbitalGuidanceModel = preload("res://simulation/orbital_guidance.gd")
const BoosterRecoveryModel = preload("res://simulation/booster_recovery_guidance.gd")
const EntryGuidanceModel = preload("res://simulation/entry_guidance.gd")
const CatchTowerRegistryModel = preload("res://simulation/catch_tower_registry.gd")

var last_restore_error := ""
var vehicle := FlightBody.new()
var booster_body: FlightBody
var booster_full_thrust_vacuum_n := 0.0
var booster_full_thrust_sea_level_n := 0.0
var booster_total_engine_count := 0
var booster_active_engine_count := 0
var booster_propellant_at_separation_kg := -1.0
## All detached stage bodies remain in flight; booster_body aliases the newest one for recovery guidance.
var detached_stage_bodies: Array[Dictionary] = []
var stack = StackModel.new()
var autopilot = AutopilotModel.new()
var flight_plan = FlightPlanModel.new()
var landing_guidance = LandingGuidanceModel.new()
var landing_guidance_active := false
var orbital_guidance = OrbitalGuidanceModel.new()
var orbital_guidance_active := false
var booster_recovery = BoosterRecoveryModel.new()
var booster_recovery_active := false
var booster_catch_ready := false
var catch_towers = CatchTowerRegistryModel.new()
var selected_booster_tower_id := CatchTowerRegistryModel.TOWER_2
var selected_ship_tower_id := CatchTowerRegistryModel.TOWER_2
var booster_caught := false
var booster_ground_contact_seen := false
var booster_impact_velocity_m_s := Vector2.ZERO
var booster_landing_start_altitude_m := 0.0
var booster_vertical_braking_distance_m := 0.0
var booster_horizontal_braking_distance_m := 0.0
var booster_attitude_alignment_error_rad := 0.0
var ship_caught := false
var selected_rocket_id := "base.starship_super_heavy"
var selected_vehicle_variant_id := ""
var selected_vehicle_stack_id := ""
var selected_ship_variant_id := ""
var selected_booster_variant_id := ""
var selected_hot_stage_interface := ""
var selected_launchpad_id := "base.starbase_pad_2"
var launch_site_latitude_deg := 0.0
var launch_site_rotation_enabled := false
var selected_mission_profile_id := "base.profile.full_mission"
var selected_content_pack_versions: Dictionary = {}
var enabled_features: Dictionary = {}
const DEFAULT_FEATURE_IDS := [
	"base.feature.autopilot", "base.feature.flight_plan", "base.feature.hot_staging",
	"base.feature.orbital_guidance", "base.feature.ship_entry", "base.feature.ship_landing",
	"base.feature.booster_recovery", "base.feature.tower_catch", "base.feature.engine_failures",
	"base.feature.axial_roll"
]
var entry_guidance = EntryGuidanceModel.new()
var entry_guidance_active := false
var current_step_index := 0
var current_step_started_at_s := 0.0
var processed_engine_cutoff_event_ids: Array[String] = []
var plan_running := false
var plan_error := ""
var manual_override := false
var autopilot_enabled := true
var booster_separated := false
var telemetry_history: Array[Dictionary] = []
var max_history_samples := 1800
var last_recorded_stack_event_index := 0

func _init() -> void:
	_set_default_features()
	_sync_vehicle_from_stack()

func _set_default_features() -> void:
	enabled_features.clear()
	for feature_id in DEFAULT_FEATURE_IDS:
		enabled_features[feature_id] = true

func configure_content(rocket_definition: Dictionary, launchpad_definition: Dictionary, profile_id: String, feature_ids: Array, pack_versions: Dictionary = {}) -> bool:
	if vehicle.simulation_time_s > 0.0 or vehicle.powered or booster_separated:
		return false
	var candidate_stack = StackModel.new()
	var candidate_data := {
		"schema_version": StackModel.SCHEMA_VERSION,
		"active_stage_index": 0,
		"stages": rocket_definition.get("stages", []),
		"events": [],
		"hot_staging_armed": false
	}
	if not candidate_stack.from_dict(candidate_data):
		return false
	var spawn: Array = launchpad_definition.get("spawn_position_m", [0.0, 0.0])
	if spawn.size() != 2 or not is_finite(float(spawn[0])) or not is_finite(float(spawn[1])):
		return false
	stack = candidate_stack
	vehicle = FlightBody.new()
	vehicle.position_m = Vector2(float(spawn[0]), float(spawn[1]))
	launch_site_rotation_enabled = launchpad_definition.has("latitude_deg")
	launch_site_latitude_deg = clampf(float(launchpad_definition.get("latitude_deg", 0.0)), -90.0, 90.0)
	# FlightState velocity is inertial; the local atmosphere co-rotates with Earth.
	# Seed the eastward inertial speed and subtract the same ambient speed for drag.
	if launch_site_rotation_enabled:
		vehicle.velocity_m_s.x = FlightModelRef.launch_site_rotation_speed_m_s(launch_site_latitude_deg, float(spawn[1]))
	booster_body = null
	booster_full_thrust_vacuum_n = 0.0
	booster_full_thrust_sea_level_n = 0.0
	booster_total_engine_count = 0
	booster_active_engine_count = 0
	booster_propellant_at_separation_kg = -1.0
	detached_stage_bodies.clear()
	booster_separated = false
	booster_caught = false
	booster_ground_contact_seen = false
	booster_impact_velocity_m_s = Vector2.ZERO
	booster_landing_start_altitude_m = 0.0
	booster_vertical_braking_distance_m = 0.0
	booster_horizontal_braking_distance_m = 0.0
	booster_attitude_alignment_error_rad = 0.0
	ship_caught = false
	booster_catch_ready = false
	plan_running = false
	current_step_index = 0
	processed_engine_cutoff_event_ids.clear()
	manual_override = false
	telemetry_history.clear()
	last_recorded_stack_event_index = 0
	autopilot = AutopilotModel.new()
	landing_guidance = LandingGuidanceModel.new()
	orbital_guidance = OrbitalGuidanceModel.new()
	booster_recovery = BoosterRecoveryModel.new()
	entry_guidance = EntryGuidanceModel.new()
	landing_guidance_active = false
	orbital_guidance_active = false
	booster_recovery_active = false
	entry_guidance_active = false
	selected_rocket_id = str(rocket_definition.get("id", ""))
	selected_vehicle_variant_id = ""
	selected_vehicle_stack_id = ""
	selected_ship_variant_id = ""
	selected_booster_variant_id = ""
	selected_hot_stage_interface = ""
	selected_launchpad_id = str(launchpad_definition.get("id", ""))
	selected_mission_profile_id = profile_id
	selected_content_pack_versions = pack_versions.duplicate(true)
	enabled_features.clear()
	for feature_id in feature_ids:
		enabled_features[str(feature_id)] = true
	var tower_id := str(launchpad_definition.get("tower_id", CatchTowerRegistryModel.TOWER_2))
	if catch_towers.supports(tower_id, "ship"):
		selected_ship_tower_id = tower_id
	if catch_towers.supports(tower_id, "super_heavy"):
		selected_booster_tower_id = tower_id
	last_recorded_stack_event_index = 0
	_sync_vehicle_from_stack()
	return true

func configure_catalog_content(variant_id: String, runtime_report: Dictionary, launchpad_definition: Dictionary, profile_id: String, feature_ids: Array, pack_versions: Dictionary = {}) -> bool:
	if not bool(runtime_report.get("ready", false)) or str(runtime_report.get("variant_id", "")) != variant_id:
		return false
	var stages: Array = runtime_report.get("stages", [])
	if stages.is_empty():
		return false
	var rocket_definition := {
		"id": "catalog." + variant_id,
		"display_name": variant_id,
		"stages": [],
		"compatible_launchpads": [str(launchpad_definition.get("id", ""))]
	}
	for stage_data in stages:
		if not stage_data is Dictionary:
			return false
		rocket_definition["stages"].append({
			"stage_id": str(stage_data.get("stage_id", "")),
			"display_name": str(stage_data.get("display_name", "")),
			"stage_role": str(stage_data.get("stage_role", "propulsive")),
			"height_m": float(stage_data.get("height_m", 0.0)),
			"diameter_m": float(stage_data.get("diameter_m", 0.0)),
			"attached_component_dimensions": stage_data.get("attached_component_dimensions", []),
			"dry_mass_kg": float(stage_data.get("dry_mass_kg", 0.0)),
			"propellant_mass_kg": float(stage_data.get("propellant_mass_kg", 0.0)),
			"thrust_n": float(stage_data.get("thrust_n", 0.0)),
			"thrust_sea_level_n": float(stage_data.get("thrust_sea_level_n", 0.0)),
			"thrust_vacuum_n": float(stage_data.get("thrust_vacuum_n", 0.0)),
			"specific_impulse_s": float(stage_data.get("specific_impulse_s", 0.0)),
			"specific_impulse_sea_level_s": float(stage_data.get("specific_impulse_sea_level_s", 0.0)),
			"engine_count": int(stage_data.get("engine_count", 0)),
			"sea_level_engine_count": int(stage_data.get("sea_level_engine_count", 0)),
			"vacuum_engine_count": int(stage_data.get("vacuum_engine_count", 0)),
			"engine_restart_capable": bool(stage_data.get("engine_restart_capable", false)),
			"max_engine_restarts": int(stage_data.get("max_engine_restarts", 0)),
			"attached": true,
			"engines_ignited": false,
			"throttle": 0.0
		})
	if not configure_content(rocket_definition, launchpad_definition, profile_id, feature_ids, pack_versions):
		return false
	selected_vehicle_variant_id = variant_id
	if variant_id == "saturn.saturn_v" and profile_id in ["saturn.apollo16_lunar_mission", "saturn.profile.apollo16_reference"]:
		flight_plan = FlightPlanModel.new()
		flight_plan.configure_saturn_v_apollo16_lunar_mission()
	return true


func configure_catalog_stack(stack_id: String, selected_variant_id: String, ship_variant_id: String, ship_runtime_report: Dictionary, booster_variant_id: String, booster_runtime_report: Dictionary, rocket_id: String, rocket_display_name: String, launchpad_definition: Dictionary, profile_id: String, feature_ids: Array, pack_versions: Dictionary = {}, hot_stage_interface: String = "") -> bool:
	if stack_id.is_empty() or selected_variant_id.is_empty():
		return false
	if str(ship_runtime_report.get("variant_id", "")) != ship_variant_id or not bool(ship_runtime_report.get("ready", false)):
		return false
	if str(booster_runtime_report.get("variant_id", "")) != booster_variant_id or not bool(booster_runtime_report.get("ready", false)):
		return false
	var booster_stages: Array = booster_runtime_report.get("stages", [])
	var ship_stages: Array = ship_runtime_report.get("stages", [])
	if booster_stages.is_empty() or ship_stages.is_empty():
		return false
	var rocket_definition := {
		"id": rocket_id,
		"display_name": rocket_display_name,
		"stages": [],
		"compatible_launchpads": [str(launchpad_definition.get("id", ""))]
	}
	for stage_data in booster_stages:
		if not stage_data is Dictionary:
			return false
		rocket_definition["stages"].append(_catalog_runtime_stage_to_definition(stage_data))
	for stage_data in ship_stages:
		if not stage_data is Dictionary:
			return false
		rocket_definition["stages"].append(_catalog_runtime_stage_to_definition(stage_data))
	if not configure_content(rocket_definition, launchpad_definition, profile_id, feature_ids, pack_versions):
		return false
	selected_vehicle_variant_id = selected_variant_id
	selected_vehicle_stack_id = stack_id
	selected_ship_variant_id = ship_variant_id
	selected_booster_variant_id = booster_variant_id
	selected_hot_stage_interface = hot_stage_interface
	return true

func _catalog_runtime_stage_to_definition(stage_data: Dictionary) -> Dictionary:
	return {
		"stage_id": str(stage_data.get("stage_id", "")),
		"display_name": str(stage_data.get("display_name", "")),
		"stage_role": str(stage_data.get("stage_role", "propulsive")),
		"height_m": float(stage_data.get("height_m", 0.0)),
		"diameter_m": float(stage_data.get("diameter_m", 0.0)),
		"attached_component_dimensions": stage_data.get("attached_component_dimensions", []),
		"dry_mass_kg": float(stage_data.get("dry_mass_kg", 0.0)),
		"propellant_mass_kg": float(stage_data.get("propellant_mass_kg", 0.0)),
		"thrust_n": float(stage_data.get("thrust_n", 0.0)),
		"thrust_sea_level_n": float(stage_data.get("thrust_sea_level_n", 0.0)),
		"thrust_vacuum_n": float(stage_data.get("thrust_vacuum_n", 0.0)),
		"specific_impulse_s": float(stage_data.get("specific_impulse_s", 0.0)),
		"specific_impulse_sea_level_s": float(stage_data.get("specific_impulse_sea_level_s", 0.0)),
		"engine_count": int(stage_data.get("engine_count", 0)),
		"sea_level_engine_count": int(stage_data.get("sea_level_engine_count", 0)),
		"vacuum_engine_count": int(stage_data.get("vacuum_engine_count", 0)),
		"engine_restart_capable": bool(stage_data.get("engine_restart_capable", false)),
		"max_engine_restarts": int(stage_data.get("max_engine_restarts", 0)),
		"attached": true,
		"engines_ignited": false,
		"throttle": 0.0
	}


func has_feature(feature_id: String) -> bool:
	return bool(enabled_features.get(feature_id, false))

func configure_stage_stack(new_stack = null) -> void:
	stack = new_stack if new_stack != null else StackModel.new()
	booster_separated = false
	booster_body = null
	detached_stage_bodies.clear()
	booster_caught = false
	booster_ground_contact_seen = false
	booster_impact_velocity_m_s = Vector2.ZERO
	booster_landing_start_altitude_m = 0.0
	booster_vertical_braking_distance_m = 0.0
	booster_horizontal_braking_distance_m = 0.0
	booster_attitude_alignment_error_rad = 0.0
	ship_caught = false
	booster_catch_ready = false
	last_recorded_stack_event_index = 0
	_sync_vehicle_from_stack()

func ignite_active_stage(throttle_command: float = 1.0) -> bool:
	var success: bool = stack.ignite_active_stage(throttle_command)
	if success:
		_sync_vehicle_from_stack()
	return success

func shutdown_active_stage() -> bool:
	var success: bool = stack.shutdown_active_stage()
	if success:
		_sync_vehicle_from_stack()
	return success

func restart_active_stage(throttle_command: float = 1.0) -> bool:
	var success: bool = stack.restart_active_stage(throttle_command)
	if success:
		_sync_vehicle_from_stack()
	return success

func command_active_stage_gimbal(angle_rad: float) -> bool:
	var active = stack.active_stage()
	if active == null or not active.attached:
		return false
	active.gimbal_command_rad = clampf(angle_rad, -absf(active.maximum_gimbal_angle_rad), absf(active.maximum_gimbal_angle_rad))
	stack.events.append({"event": "GIMBAL_COMMAND", "stage_id": active.stage_id, "angle_rad": active.gimbal_command_rad})
	return true

func fail_active_engine(engine_index: int) -> bool:
	if not has_feature("base.feature.engine_failures"):
		return false
	var active = stack.active_stage()
	if active == null or not active.fail_engine(engine_index):
		return false
	stack.events.append({"event": "ENGINE_FAILURE", "stage_id": active.stage_id, "engine_index": engine_index, "active_engine_count": active.active_engine_count()})
	_sync_vehicle_from_stack()
	return true

func restore_active_engine(engine_index: int) -> bool:
	var active = stack.active_stage()
	if active == null or not active.restore_engine(engine_index):
		return false
	stack.events.append({"event": "ENGINE_RESTORED", "stage_id": active.stage_id, "engine_index": engine_index, "active_engine_count": active.active_engine_count()})
	_sync_vehicle_from_stack()
	return true

func arm_hot_staging() -> bool:
	if not has_feature("base.feature.hot_staging") or not stack.arm_hot_staging():
		return false
	if not selected_hot_stage_interface.is_empty() and not stack.events.is_empty():
		stack.events[-1]["hot_stage_interface"] = selected_hot_stage_interface
	return true

func separate_stage(separation_impulse_m_s: float = 2.0) -> bool:
	var lower = stack.active_stage()
	if lower == null or stack.active_stage_index + 1 >= stack.stages.size():
		return false
	var booster_mass: float = float(lower.total_mass_kg())
	var ship_mass := 0.0
	for index in range(stack.active_stage_index + 1, stack.stages.size()):
		ship_mass += stack.stages[index].total_mass_kg()
	if booster_mass <= 0.0 or ship_mass <= 0.0:
		return false
	var combined_mass: float = booster_mass + ship_mass
	booster_full_thrust_vacuum_n = lower.available_thrust_n()
	booster_full_thrust_sea_level_n = lower.available_thrust_sea_level_n()
	booster_total_engine_count = lower.engine_count
	booster_active_engine_count = 0
	var pre_separation_velocity := vehicle.velocity_m_s
	var relative_impulse := maxf(0.0, separation_impulse_m_s)
	var separation_direction := Vector2(-sin(vehicle.attitude_rad), -cos(vehicle.attitude_rad))
	var detached := FlightBody.new()
	detached.dry_mass_kg = lower.dry_mass_kg
	detached.propellant_kg = lower.propellant_mass_kg
	detached.thrust_vacuum_n = lower.available_thrust_n()
	detached.thrust_sea_level_n = lower.available_thrust_sea_level_n()
	# Do not apply generic body lift as a substitute for Super Heavy grid fins.
	# Effective drag-only grid-fin proxy, estimated to reproduce the DLR V1 RTLS peak-deceleration envelope.
	# Lift and grid-fin steering remain disabled until dedicated control-surface forces are implemented.
	detached.reference_area_m2 = 80.0
	detached.drag_coefficient = 0.6
	detached.lift_slope_per_rad = 0.0
	detached.maximum_lift_coefficient = 0.0
	detached.aerodynamic_moment_coefficient = 0.0
	detached.specific_impulse_s = lower.specific_impulse_s
	detached.specific_impulse_sea_level_s = lower.specific_impulse_sea_level_s
	detached.position_m = vehicle.position_m
	detached.velocity_m_s = pre_separation_velocity + separation_direction * relative_impulse * (ship_mass / combined_mass)
	detached.attitude_rad = vehicle.attitude_rad
	detached.angular_velocity_rad_s = vehicle.angular_velocity_rad_s
	detached.body_length_m = lower.height_m if lower.height_m > 0.0 else 70.0
	var detached_diameter_m: float = lower.diameter_m if lower.diameter_m > 0.0 else 11.28379167
	detached.reference_area_m2 = PI * detached_diameter_m * detached_diameter_m * 0.25
	if not stack.separate_active_stage(separation_impulse_m_s):
		return false
	if not selected_hot_stage_interface.is_empty() and not stack.events.is_empty():
		stack.events[-1]["hot_stage_interface"] = selected_hot_stage_interface
	vehicle.velocity_m_s = pre_separation_velocity - separation_direction * relative_impulse * (booster_mass / combined_mass)
	booster_body = detached
	booster_propellant_at_separation_kg = detached.propellant_kg
	detached_stage_bodies.append({"stage_id": lower.stage_id, "body": detached})
	booster_separated = true
	_sync_vehicle_from_stack()
	return true

func start_plan(plan: FlightPlan = null) -> bool:
	if plan != null:
		flight_plan = plan
	if not has_feature("base.feature.flight_plan"):
		plan_error = "Flight plans are not enabled in this mission loadout"
		return false
	for step in flight_plan.steps:
		if not bool(step.get("enabled", true)):
			continue
		var required_feature := _required_feature_for_action(str(step.get("action", "")))
		if not required_feature.is_empty() and not has_feature(required_feature):
			plan_error = "Plan action %s requires %s" % [str(step.get("action", "")), required_feature]
			return false
	if flight_plan.steps.is_empty():
		return false
	current_step_index = 0
	current_step_started_at_s = vehicle.simulation_time_s
	processed_engine_cutoff_event_ids.clear()
	plan_running = true
	plan_error = ""
	manual_override = false
	landing_guidance_active = false
	orbital_guidance_active = false
	booster_recovery_active = false
	entry_guidance_active = false
	autopilot.disengage()
	vehicle.powered = true
	_apply_current_step()
	return plan_running

func stop_plan() -> void:
	plan_running = false
	autopilot.disengage()
	landing_guidance_active = false
	orbital_guidance_active = false
	booster_recovery_active = false
	booster_catch_ready = false
	entry_guidance_active = false
	vehicle.attitude_rate_limit_rad_s = 0.45

func engage_entry_guidance(step: Dictionary = {}) -> void:
	if not has_feature("base.feature.ship_entry"):
		return
	entry_guidance.reset()
	entry_guidance.configure_from_step(step)
	landing_guidance.reset()
	landing_guidance.configure_from_step(step)
	stack.events.append({"event": "ENTRY_GUIDANCE_ENGAGED", "profile": step.duplicate(true)})
	entry_guidance_active = true
	landing_guidance_active = false
	orbital_guidance_active = false
	autopilot.disengage()

func disengage_entry_guidance() -> void:
	entry_guidance_active = false
	vehicle.attitude_rate_limit_rad_s = 0.45

func engage_landing_guidance(step: Dictionary = {}) -> void:
	if not has_feature("base.feature.ship_landing"):
		return
	landing_guidance.reset()
	landing_guidance.configure_from_step(step)
	landing_guidance_active = true
	orbital_guidance_active = false
	autopilot.disengage()

func disengage_landing_guidance() -> void:
	landing_guidance_active = false

func engage_orbital_guidance(target_altitude_m: float, step: Dictionary = {}) -> void:
	if not has_feature("base.feature.orbital_guidance"):
		return
	if step.is_empty():
		orbital_guidance.configure(target_altitude_m)
	else:
		var orbital_step := step.duplicate(true)
		orbital_step["target_altitude_m"] = target_altitude_m
		orbital_guidance.configure_from_step(orbital_step)
	stack.events.append({"event": "ORBITAL_GUIDANCE_ENGAGED", "target_altitude_m": target_altitude_m, "profile": step.duplicate(true)})
	orbital_guidance_active = true
	landing_guidance_active = false
	autopilot.disengage()

func engage_booster_recovery(target_downrange_m: float = 0.0, step: Dictionary = {}) -> bool:
	if not has_feature("base.feature.booster_recovery") or booster_body == null:
		return false
	if step.is_empty():
		booster_recovery.reset(target_downrange_m)
	else:
		var recovery_step := step.duplicate(true)
		recovery_step["target_downrange_m"] = target_downrange_m
		booster_recovery.configure_from_step(recovery_step)
	booster_recovery_active = true
	booster_catch_ready = false
	stack.events.append({"event": "BOOSTER_RECOVERY_ENGAGED", "target_downrange_m": target_downrange_m})
	return true

func disengage_booster_recovery() -> void:
	booster_recovery_active = false
	booster_catch_ready = false

func set_booster_catch_tower(tower_id: String) -> bool:
	if not catch_towers.supports(tower_id, "super_heavy"):
		return false
	selected_booster_tower_id = tower_id
	booster_recovery.target_downrange_m = float(catch_towers.towers[tower_id]["target_downrange_m"])
	return true

func set_ship_catch_tower(tower_id: String) -> bool:
	if not catch_towers.supports(tower_id, "ship"):
		return false
	selected_ship_tower_id = tower_id
	return true

func attempt_ship_tower_catch(tower_id: String = "") -> Dictionary:
	if not has_feature("base.feature.tower_catch"):
		return {"accepted": false, "reasons": ["TOWER_CATCH_FEATURE_DISABLED"]}
	var target_tower := tower_id if not tower_id.is_empty() else selected_ship_tower_id
	var result: Dictionary = catch_towers.evaluate_catch(target_tower, "ship", vehicle.position_m, vehicle.velocity_m_s, vehicle.attitude_rad)
	if bool(result.get("accepted", false)) and not ship_caught:
		ship_caught = true
		vehicle.powered = false
		vehicle.velocity_m_s = Vector2.ZERO
		stack.events.append({"event": "SHIP_TOWER_CAUGHT", "tower_id": target_tower})
	return result

func attempt_booster_tower_catch(tower_id: String = "") -> Dictionary:
	if not has_feature("base.feature.tower_catch"):
		return {"accepted": false, "reasons": ["TOWER_CATCH_FEATURE_DISABLED"]}
	var target_tower := tower_id if not tower_id.is_empty() else selected_booster_tower_id
	if booster_body == null:
		return {"accepted": false, "tower_id": target_tower, "reasons": ["BOOSTER_NOT_SEPARATED"]}
	var result: Dictionary = catch_towers.evaluate_catch(target_tower, "super_heavy", booster_body.position_m, booster_body.velocity_m_s, booster_body.attitude_rad)
	if bool(result.get("accepted", false)) and not booster_caught:
		booster_caught = true
		booster_catch_ready = true
		booster_recovery_active = false
		booster_body.powered = false
		booster_body.velocity_m_s = Vector2.ZERO
		stack.events.append({"event": "SUPER_HEAVY_TOWER_CAUGHT", "tower_id": target_tower})
	return result

func set_manual_override(enabled: bool) -> void:
	manual_override = enabled

func set_autopilot_enabled(enabled: bool) -> void:
	autopilot_enabled = enabled
	stack.events.append({"event": "AUTOPILOT_ENABLED" if enabled else "AUTOPILOT_DISABLED"})

func step(delta_time_s: float, manual_throttle: float = 0.0, manual_pitch_rad: float = 0.0, manual_roll_command: float = 0.0, manual_input: Dictionary = {}) -> Dictionary:
	var dt := clampf(delta_time_s, 0.0, 0.1)
	var atmosphere_wind_m_s := _atmosphere_wind_at_altitude(vehicle.position_m.y)
	var simulation_substeps := 1
	if plan_running and current_step_index < flight_plan.steps.size() and str(flight_plan.steps[current_step_index].get("action", "")) == "COAST":
		var coast_step: Dictionary = flight_plan.steps[current_step_index]
		var coast_scale := clampi(roundi(float(coast_step.get("time_scale", 1.0))), 1, 200)
		var coast_duration := maxf(0.0, float(coast_step.get("duration_s", 0.0)))
		var coast_elapsed := maxf(0.0, vehicle.simulation_time_s - current_step_started_at_s)
		var coast_remaining := maxf(0.0, coast_duration - coast_elapsed)
		simulation_substeps = coast_scale
		# Preserve the configured stable substep count while shortening the final
		# coast frame so accelerated time does not overshoot the sourced event.
		if coast_remaining > 0.0 and simulation_substeps > 0:
			dt = minf(dt, coast_remaining / float(simulation_substeps))
	var suppress_manual_throttle := false
	if plan_running and current_step_index < flight_plan.steps.size():
		var timed_step: Dictionary = flight_plan.steps[current_step_index]
		var timed_action := str(timed_step.get("action", ""))
		var ignition_not_before := float(timed_step.get("not_before_mission_elapsed_s", -1.0))
		suppress_manual_throttle = (timed_action == "IGNITE_ACTIVE_STAGE" or timed_action == "RESTART_ACTIVE_STAGE") and ignition_not_before >= 0.0 and vehicle.simulation_time_s + 0.0001 < ignition_not_before
	var throttle := 0.0 if suppress_manual_throttle else clampf(manual_throttle, 0.0, 1.0)
	var pitch := manual_pitch_rad
	if autopilot_enabled and entry_guidance_active and not manual_override:
		var entry_command: Dictionary = entry_guidance.compute(vehicle.position_m.y, vehicle.velocity_m_s, vehicle.attitude_rad)
		pitch = float(entry_command.target_attitude_rad)
		vehicle.attitude_rate_limit_rad_s = float(entry_command.attitude_rate_limit_rad_s)
		if bool(entry_command.deorbit_burn_required):
			throttle = float(entry_command.throttle)
		if bool(entry_command.landing_burn_required):
			var entry_landing_command: Dictionary = landing_guidance.compute(vehicle.position_m.y, vehicle.velocity_m_s.y, vehicle.total_mass_kg(), vehicle.thrust_vacuum_n, dt, vehicle.velocity_m_s.x)
			throttle = float(entry_landing_command.throttle)
			pitch = float(entry_landing_command.pitch_rad)
		if bool(entry_command.touchdown):
			stack.events.append({"event": "SHIP_TOUCHDOWN", "horizontal_speed_m_s": vehicle.velocity_m_s.x, "vertical_speed_m_s": vehicle.velocity_m_s.y})
			disengage_entry_guidance()
			disengage_landing_guidance()
	elif autopilot_enabled and orbital_guidance_active and not manual_override:
		var orbital_command: Dictionary = orbital_guidance.compute(vehicle.position_m.y, vehicle.velocity_m_s.x, vehicle.velocity_m_s.y, vehicle.total_mass_kg(), vehicle.thrust_vacuum_n)
		throttle = float(orbital_command.throttle)
		pitch = float(orbital_command.pitch_rad)
	elif autopilot_enabled and landing_guidance_active and not manual_override:
		var landing_command: Dictionary = landing_guidance.compute(vehicle.position_m.y, vehicle.velocity_m_s.y, vehicle.total_mass_kg(), vehicle.thrust_vacuum_n, dt, vehicle.velocity_m_s.x)
		throttle = float(landing_command.throttle)
		pitch = float(landing_command.pitch_rad)
	elif autopilot_enabled and autopilot.mode != AutopilotModel.Mode.OFF:
		var commands: Dictionary = autopilot.compute_commands(vehicle.telemetry(), dt, manual_override)
		if commands.active:
			throttle = float(commands.throttle)
			pitch = float(commands.pitch_rad)
	# Manual pilot inputs are mixed into the active guidance output per axis.
	# They never cancel the flight plan or disengage the guidance controller.
	if bool(manual_input.get("throttle_active", false)):
		throttle = clampf(float(manual_input.get("throttle", throttle)), 0.0, 1.0)
	if bool(manual_input.get("pitch_trim_active", false)):
		pitch += float(manual_input.get("pitch_trim_rad", 0.0))
	pitch = clampf(pitch, -PI, PI)
	if ship_caught:
		throttle = 0.0
		vehicle.powered = false
	else:
		_sync_active_stage_controls(throttle)
	var before_propellant := vehicle.propellant_kg
	var active_feed = stack.active_stage()
	var feed_limit: float = float(active_feed.propellant_mass_kg) if active_feed != null else 0.0
	var gimbal_command: float = float(active_feed.gimbal_angle_rad()) if active_feed != null else 0.0
	var sample: Dictionary
	if ship_caught:
		sample = vehicle.telemetry()
	else:
		for substep in range(simulation_substeps):
			sample = vehicle.step(dt, throttle, pitch, atmosphere_wind_m_s, feed_limit, gimbal_command, manual_roll_command)
	var burned := maxf(0.0, before_propellant - vehicle.propellant_kg)
	var active = stack.active_stage()
	if active != null and active.attached:
		active.propellant_mass_kg = maxf(0.0, active.propellant_mass_kg - burned)
		_sync_attached_mass_only()
	_process_timed_engine_cutoff_events()
	_advance_plan_if_complete()
	if landing_guidance_active and vehicle.position_m.y <= 0.5 and absf(vehicle.velocity_m_s.y) <= 2.0 and absf(vehicle.velocity_m_s.x) <= 2.0:
		disengage_landing_guidance()
		stop_plan()
	# Older discarded stages continue on independent ballistic trajectories.
	for detached_index in range(maxi(0, detached_stage_bodies.size() - 1)):
		var detached_record: Dictionary = detached_stage_bodies[detached_index]
		var older_body = detached_record.get("body")
		if older_body != null:
			for substep in range(simulation_substeps):
				older_body.step(dt, 0.0, older_body.attitude_rad, _atmosphere_wind_at_altitude(older_body.position_m.y), -1.0, 0.0, 0.0)
	if booster_body != null:
		var booster_throttle := 0.0
		var booster_pitch := booster_body.attitude_rad
		booster_active_engine_count = 0
		if autopilot_enabled and booster_recovery_active and not manual_override and not booster_ground_contact_seen:
			var booster_altitude := maxf(0.0, booster_body.position_m.y)
			# Give guidance the available 13-engine cluster thrust to calculate its
			# braking window. The cluster is only commanded in powered recovery phases.
			var compute_engine_count := mini(13, maxi(0, booster_total_engine_count))
			var compute_thrust_fraction := float(compute_engine_count) / float(maxi(1, booster_total_engine_count))
			var compute_thrust := minf(booster_full_thrust_vacuum_n, booster_full_thrust_sea_level_n) * compute_thrust_fraction
			var recovery_budget_isp := booster_body.specific_impulse_s
			if booster_body.specific_impulse_sea_level_s > 0.0:
				recovery_budget_isp = minf(recovery_budget_isp, booster_body.specific_impulse_sea_level_s)
			var booster_command: Dictionary = booster_recovery.compute(booster_body.position_m, booster_body.velocity_m_s, booster_body.total_mass_kg(), compute_thrust, booster_body.attitude_rad, booster_body.attitude_rate_limit_rad_s, booster_body.dry_mass_kg, booster_body.propellant_kg, recovery_budget_isp, compute_engine_count, booster_body.drag_coefficient, booster_body.reference_area_m2)
			booster_landing_start_altitude_m = float(booster_command.get("landing_start_altitude_m", 0.0))
			booster_vertical_braking_distance_m = float(booster_command.get("vertical_braking_distance_m", 0.0))
			booster_horizontal_braking_distance_m = float(booster_command.get("horizontal_braking_distance_m", 0.0))
			booster_attitude_alignment_error_rad = float(booster_command.get("attitude_alignment_error_rad", 0.0))
			booster_pitch = float(booster_command.pitch_rad)
			var recovery_phase := str(booster_command.phase)
			var requested_engine_count := 13 if recovery_phase == "BOOSTBACK" or recovery_phase == "LANDING" or recovery_phase == "TERMINAL" else 0
			booster_active_engine_count = mini(requested_engine_count, maxi(0, booster_total_engine_count)) if booster_body.propellant_kg > 0.0 else 0
			var active_thrust_fraction := float(booster_active_engine_count) / float(maxi(1, booster_total_engine_count))
			booster_body.thrust_vacuum_n = booster_full_thrust_vacuum_n * active_thrust_fraction
			booster_body.thrust_sea_level_n = booster_full_thrust_sea_level_n * active_thrust_fraction
			booster_throttle = float(booster_command.throttle) if booster_active_engine_count > 0 else 0.0
			var guidance_catch_ready := bool(booster_command.catch_ready)
			booster_catch_ready = false
			sample["booster_recovery_phase"] = booster_command.phase
			sample["booster_active_engine_count"] = booster_active_engine_count
			sample["booster_max_aerodynamic_deceleration_m_s2"] = booster_body.max_aerodynamic_deceleration_m_s2
			sample["booster_propellant_at_separation_kg"] = booster_propellant_at_separation_kg
			sample["booster_throttle_command"] = booster_throttle
			sample["booster_fuel_budget"] = booster_command.get("fuel_budget", {})
			sample["booster_fuel_budget_status"] = str(booster_command.get("fuel_budget", {}).get("status", "UNAVAILABLE"))
			sample["booster_ballistic_forecast"] = booster_command.get("ballistic_forecast", {})
			sample["booster_trajectory_fuel_budget"] = booster_command.get("trajectory_fuel_budget", {})
			if guidance_catch_ready:
				var catch_result := attempt_booster_tower_catch()
				booster_catch_ready = bool(catch_result.get("accepted", false))
				sample["booster_catch_tower"] = selected_booster_tower_id
				sample["booster_catch_reasons"] = catch_result.get("reasons", [])
		else:
			booster_body.thrust_vacuum_n = 0.0
			booster_body.thrust_sea_level_n = 0.0
		if not booster_caught and not booster_ground_contact_seen:
			for substep in range(simulation_substeps):
				var previous_position := booster_body.position_m
				var previous_velocity := booster_body.velocity_m_s
				booster_body.step(dt, booster_throttle, booster_pitch, _atmosphere_wind_at_altitude(booster_body.position_m.y), -1.0, 0.0, 0.0)
				if booster_recovery_active and previous_position.y > 0.0 and booster_body.position_m.y <= 0.0:
					booster_ground_contact_seen = true
					booster_impact_velocity_m_s = previous_velocity + booster_body.acceleration_m_s2 * dt
					booster_body.velocity_m_s = Vector2.ZERO
					booster_body.powered = false
					booster_recovery_active = false
					booster_active_engine_count = 0
					stack.events.append({
						"event": "SUPER_HEAVY_GROUND_CONTACT_BEFORE_CATCH",
						"position_m": [booster_body.position_m.x, booster_body.position_m.y],
						"impact_velocity_m_s": [booster_impact_velocity_m_s.x, booster_impact_velocity_m_s.y],
						"propellant_kg": booster_body.propellant_kg
					})
					break
	sample["autopilot_active"] = autopilot_enabled and (autopilot.mode != AutopilotModel.Mode.OFF or landing_guidance_active or orbital_guidance_active or entry_guidance_active or booster_recovery_active) and not manual_override
	sample["autopilot_enabled"] = autopilot_enabled
	sample["manual_control_active"] = bool(manual_input.get("throttle_active", false)) or bool(manual_input.get("pitch_trim_active", false)) or bool(manual_input.get("gimbal_active", false)) or absf(manual_roll_command) > 0.0001
	sample["manual_throttle_active"] = bool(manual_input.get("throttle_active", false))
	sample["manual_pitch_trim_active"] = bool(manual_input.get("pitch_trim_active", false))
	sample["manual_gimbal_active"] = bool(manual_input.get("gimbal_active", false))
	sample["manual_pitch_trim_rad"] = float(manual_input.get("pitch_trim_rad", 0.0))
	sample["guidance_manual_mixing"] = "AXIS_PRIORITY_WITH_PITCH_TRIM"
	sample["landing_guidance_active"] = landing_guidance_active
	sample["orbital_guidance_active"] = orbital_guidance_active
	sample["entry_guidance_active"] = entry_guidance_active
	sample["flight_plan_id"] = flight_plan.plan_id if plan_running else ""
	sample["flight_plan_error"] = plan_error
	sample["flight_plan_step"] = current_step_index
	sample["active_stage"] = active.stage_id if active != null else "NONE"
	sample["active_engine_count"] = active.active_engine_count() if active != null else 0
	sample["active_engine_failures"] = active.failed_engine_indices.size() if active != null else 0
	sample["active_engine_cutoffs"] = active.cutoff_engine_indices.size() if active != null else 0
	sample["active_stage_gimbal_rad"] = active.gimbal_angle_rad() if active != null else 0.0
	sample["engine_states"] = {
		"stage_id": active.stage_id if active != null else "NONE",
		"configured_engine_count": active.engine_count if active != null else 0,
		"active_engine_count": active.active_engine_count() if active != null else 0,
		"failed_engine_indices": active.failed_engine_indices.duplicate() if active != null else [],
		"cutoff_engine_indices": active.cutoff_engine_indices.duplicate() if active != null else [],
		"ignited": active.engines_ignited if active != null else false
	}
	sample["control_commands"] = {
		"throttle": throttle,
		"pitch_rad": pitch,
		"gimbal_rad": gimbal_command,
		"axial_roll_command": manual_roll_command
	}
	var new_event_codes: Array[String] = []
	for event_index in range(last_recorded_stack_event_index, stack.events.size()):
		new_event_codes.append(str(stack.events[event_index].get("event", "UNKNOWN")))
	sample["event_codes"] = new_event_codes
	last_recorded_stack_event_index = stack.events.size()
	sample["stack_mass_kg"] = stack.total_mass_kg()
	sample["booster_separated"] = booster_separated
	sample["booster_recovery_active"] = booster_recovery_active
	sample["booster_active_engine_count"] = booster_active_engine_count
	sample["booster_catch_ready"] = booster_catch_ready
	sample["booster_caught"] = booster_caught
	sample["booster_ground_contact"] = booster_ground_contact_seen
	sample["booster_impact_velocity_m_s"] = [booster_impact_velocity_m_s.x, booster_impact_velocity_m_s.y]
	sample["booster_landing_start_altitude_m"] = booster_landing_start_altitude_m
	sample["booster_vertical_braking_distance_m"] = booster_vertical_braking_distance_m
	sample["booster_horizontal_braking_distance_m"] = booster_horizontal_braking_distance_m
	sample["booster_attitude_alignment_error_rad"] = booster_attitude_alignment_error_rad
	sample["ship_caught"] = ship_caught
	sample["booster_catch_tower"] = selected_booster_tower_id
	sample["ship_catch_tower"] = selected_ship_tower_id
	if booster_body != null:
		sample["booster_altitude_m"] = booster_body.position_m.y
		sample["booster_speed_m_s"] = booster_body.velocity_m_s.length()
	telemetry_history.append(sample.duplicate(true))
	if telemetry_history.size() > max_history_samples:
		telemetry_history.pop_front()
	return sample

func _required_feature_for_action(action: String) -> String:
	match action:
		"AUTOPILOT_VERTICAL", "AUTOPILOT_GRAVITY_TURN", "AUTOPILOT_TARGET_ALTITUDE":
			return "base.feature.autopilot"
		"ARM_HOT_STAGING":
			return "base.feature.hot_staging"
		"ORBITAL_INSERTION":
			return "base.feature.orbital_guidance"
		"ENTRY_SEQUENCE":
			return "base.feature.ship_entry"
		"BOOSTER_RECOVERY", "BOOSTER_RECOVERY_START":
			return "base.feature.booster_recovery"
		"LANDING_BURN":
			return "base.feature.ship_landing"
	return ""

func _atmosphere_wind_at_altitude(altitude_m: float) -> Vector2:
	if not launch_site_rotation_enabled:
		return Vector2.ZERO
	return Vector2(FlightModelRef.launch_site_rotation_speed_m_s(launch_site_latitude_deg, altitude_m), 0.0)

func _sync_vehicle_from_stack() -> void:
	var dry_total := 0.0
	var propellant_total := 0.0
	for stage in stack.stages:
		if stage.attached:
			dry_total += stage.dry_mass_kg
			propellant_total += stage.propellant_mass_kg
	vehicle.dry_mass_kg = maxf(1.0, dry_total)
	vehicle.propellant_kg = propellant_total
	var active = stack.active_stage()
	if active != null:
		vehicle.thrust_vacuum_n = active.available_thrust_n()
		vehicle.thrust_sea_level_n = active.available_thrust_sea_level_n()
		vehicle.specific_impulse_s = maxf(1.0, active.specific_impulse_s)
		vehicle.specific_impulse_sea_level_s = maxf(0.0, active.specific_impulse_sea_level_s)
		vehicle.powered = active.engines_ignited

func _sync_active_stage_controls(throttle: float) -> void:
	var active = stack.active_stage()
	if active == null:
		vehicle.powered = false
		return
	var has_propellant: bool = active.engine_count > 0 and active.propellant_mass_kg > 0.0
	var restart_available: bool = not active.engines_ignited and active.engine_restart_capable and active.engine_restart_count < active.max_engine_restarts and active.failed_engine_indices.size() < active.engine_count
	var can_request_thrust: bool = has_propellant and (active.available_thrust_n() > 0.0 or restart_available)
	var requested_throttle := clampf(throttle, 0.0, 1.0) if can_request_thrust else 0.0
	if requested_throttle > 0.0 and not active.engines_ignited:
		if active.engine_ignition_count == 0:
			if not ignite_active_stage(requested_throttle):
				requested_throttle = 0.0
		elif restart_available:
			# Route manual relights through the same lifecycle path as mission-plan
			# restarts so planned engine cutoffs are cleared and failed engines persist.
			if not restart_active_stage(requested_throttle):
				requested_throttle = 0.0
		else:
			requested_throttle = 0.0
	active = stack.active_stage()
	if active == null:
		vehicle.powered = false
		return
	var can_thrust: bool = active.engine_count > 0 and active.propellant_mass_kg > 0.0 and active.available_thrust_n() > 0.0
	active.throttle = requested_throttle if can_thrust and active.engines_ignited else 0.0
	vehicle.thrust_vacuum_n = active.available_thrust_n()
	vehicle.thrust_sea_level_n = active.available_thrust_sea_level_n()
	vehicle.specific_impulse_s = maxf(1.0, active.specific_impulse_s)
	vehicle.specific_impulse_sea_level_s = maxf(0.0, active.specific_impulse_sea_level_s)
	vehicle.powered = can_thrust and active.engines_ignited
	_sync_attached_mass_only()

func _sync_attached_mass_only() -> void:
	var dry_total := 0.0
	var propellant_total := 0.0
	for stage in stack.stages:
		if stage.attached:
			dry_total += stage.dry_mass_kg
			propellant_total += stage.propellant_mass_kg
	vehicle.dry_mass_kg = maxf(1.0, dry_total)
	vehicle.propellant_kg = propellant_total

func _apply_current_step() -> void:
	current_step_started_at_s = vehicle.simulation_time_s
	if current_step_index >= flight_plan.steps.size():
		stop_plan()
		return
	var item: Dictionary = flight_plan.steps[current_step_index]
	if not bool(item.get("enabled", true)):
		current_step_index += 1
		_apply_current_step()
		return
	var not_before_mission_elapsed_s := float(item.get("not_before_mission_elapsed_s", -1.0))
	if not_before_mission_elapsed_s >= 0.0 and vehicle.simulation_time_s + 0.0001 < not_before_mission_elapsed_s:
		var waiting_action := str(item.get("action", ""))
		if waiting_action == "IGNITE_ACTIVE_STAGE" or waiting_action == "RESTART_ACTIVE_STAGE":
			autopilot.disengage()
			manual_override = false
			landing_guidance_active = false
			orbital_guidance_active = false
			entry_guidance_active = false
			vehicle.powered = false
			var waiting_stage = stack.active_stage()
			if waiting_stage != null:
				waiting_stage.engines_ignited = false
				waiting_stage.throttle = 0.0
		return
	var action := str(item.get("action", ""))
	var target := float(item.get("target_altitude_m", 100000.0))
	match action:
		"AUTOPILOT_VERTICAL":
			autopilot.configure_from_step(AutopilotModel.Mode.VERTICAL_ASCENT, item)
		"AUTOPILOT_GRAVITY_TURN":
			autopilot.configure_from_step(AutopilotModel.Mode.GRAVITY_TURN, item)
		"AUTOPILOT_TARGET_ALTITUDE":
			autopilot.configure_from_step(AutopilotModel.Mode.TARGET_ALTITUDE, item)
		"IGNITE_ACTIVE_STAGE":
			if ignite_active_stage(float(item.get("throttle", 1.0))):
				_advance_event_step()
			else:
				_fail_current_plan_step(action, "Active stage ignition was rejected")
		"SHUTDOWN_ACTIVE_STAGE":
			if shutdown_active_stage():
				_advance_event_step()
			else:
				_fail_current_plan_step(action, "Active stage shutdown was rejected")
		"RESTART_ACTIVE_STAGE":
			if restart_active_stage(float(item.get("throttle", 1.0))):
				_advance_event_step()
			else:
				_fail_current_plan_step(action, "Active stage restart was rejected or its restart limit was reached")
		"COAST":
			autopilot.disengage()
			orbital_guidance_active = false
			landing_guidance_active = false
			vehicle.powered = false
			var coast_stage = stack.active_stage()
			if coast_stage != null:
				coast_stage.engines_ignited = false
				coast_stage.throttle = 0.0
			stack.events.append({"event": "COAST_STARTED", "duration_s": float(item.get("duration_s", 0.0)), "time_scale": float(item.get("time_scale", 1.0))})
		"ARM_HOT_STAGING":
			if booster_separated:
				_advance_event_step()
			elif arm_hot_staging():
				_advance_event_step()
			else:
				_fail_current_plan_step(action, "Upper stage could not be pre-ignited")
		"STAGE_SEPARATION":
			if separate_stage(float(item.get("separation_impulse_m_s", 2.0))):
				_advance_event_step()
			else:
				_fail_current_plan_step(action, "Stage separation conditions were not met")
		"ORBITAL_INSERTION":
			engage_orbital_guidance(target, item)
		"ENTRY_SEQUENCE":
			engage_entry_guidance(item)
		"BOOSTER_RECOVERY":
			if booster_caught:
				_advance_event_step()
			elif not booster_recovery_active:
				engage_booster_recovery(float(item.get("target_downrange_m", 0.0)), item)
		"BOOSTER_RECOVERY_START":
			if engage_booster_recovery(float(item.get("target_downrange_m", 0.0)), item):
				_advance_event_step()
			else:
				_fail_current_plan_step(action, "No detached booster is available for recovery")
		"LANDING_BURN":
			engage_landing_guidance(item)
		"LANDING_GUIDANCE_OFF":
			disengage_landing_guidance()
			_advance_event_step()
		"CUTOFF":
			stack.events.append({"event": "ENGINE_CUTOFF", "stage_id": stack.active_stage().stage_id if stack.active_stage() != null else "NONE"})
			disengage_landing_guidance()
			autopilot.disengage()
			vehicle.powered = false
			var active = stack.active_stage()
			if active != null and active.engines_ignited:
				shutdown_active_stage()
			plan_running = false
			landing_guidance_active = false
			orbital_guidance_active = false
			entry_guidance_active = false
			vehicle.attitude_rate_limit_rad_s = 0.45
		_:
			_fail_current_plan_step(action, "Unsupported flight-plan action")

func _fail_current_plan_step(action: String, reason: String) -> void:
	plan_error = "%s: %s" % [action, reason]
	stack.events.append({
		"event": "FLIGHT_PLAN_STEP_FAILED",
		"step_index": current_step_index,
		"action": action,
		"reason": reason
	})
	plan_running = false
	autopilot.disengage()
	landing_guidance_active = false
	orbital_guidance_active = false
	booster_recovery_active = false
	entry_guidance_active = false
	vehicle.attitude_rate_limit_rad_s = 0.45

func _process_timed_engine_cutoff_events() -> void:
	if not plan_running:
		return
	for step_index in range(mini(current_step_index + 1, flight_plan.steps.size())):
		var plan_step: Dictionary = flight_plan.steps[step_index]
		var scheduled_events: Variant = plan_step.get("engine_cutoff_events", [])
		if not scheduled_events is Array:
			continue
		for scheduled_event in scheduled_events:
			if not scheduled_event is Dictionary:
				continue
			var event_id := str(scheduled_event.get("event_id", ""))
			if event_id.is_empty() or processed_engine_cutoff_event_ids.has(event_id):
				continue
			if vehicle.simulation_time_s + 0.0001 < float(scheduled_event.get("mission_elapsed_s", 0.0)):
				continue
			var active_stage = stack.active_stage()
			var expected_stage_id := str(scheduled_event.get("stage_id", ""))
			if active_stage == null or active_stage.stage_id != expected_stage_id:
				_fail_current_plan_step("ENGINE_GROUP_CUTOFF", "Scheduled event %s expected active stage %s" % [event_id, expected_stage_id])
				return
			var source_indices: Variant = scheduled_event.get("engine_indices", [])
			var engine_indices: Array[int] = []
			for source_index in source_indices:
				engine_indices.append(int(source_index))
			if not stack.cutoff_active_stage_engines(engine_indices, event_id):
				_fail_current_plan_step("ENGINE_GROUP_CUTOFF", "Scheduled engine cutoff was rejected: " + event_id)
				return
			processed_engine_cutoff_event_ids.append(event_id)
	var current_step: Dictionary = flight_plan.steps[current_step_index]
	var current_step_cutoff_events: Variant = current_step.get("engine_cutoff_events", [])
	if current_step_cutoff_events is Array and not current_step_cutoff_events.is_empty():
		var all_current_cutoffs_processed := true
		for current_cutoff_event in current_step_cutoff_events:
			if not current_cutoff_event is Dictionary or not processed_engine_cutoff_event_ids.has(str(current_cutoff_event.get("event_id", ""))):
				all_current_cutoffs_processed = false
				break
		if all_current_cutoffs_processed and str(current_step.get("action", "")) in ["AUTOPILOT_GRAVITY_TURN", "ORBITAL_INSERTION"]:
			stack.events.append({
				"event": "PLAN_STEP_COMPLETE_ENGINE_CUTOFF_EVENTS",
				"step_id": str(current_step.get("id", "")),
				"mission_elapsed_s": vehicle.simulation_time_s
			})
			autopilot.disengage()
			landing_guidance_active = false
			orbital_guidance_active = false
			entry_guidance_active = false
			_advance_event_step()

func _advance_plan_if_complete() -> void:
	if not plan_running:
		return
	if current_step_index >= flight_plan.steps.size():
		stop_plan()
		return
	var item: Dictionary = flight_plan.steps[current_step_index]
	var not_before_mission_elapsed_s := float(item.get("not_before_mission_elapsed_s", -1.0))
	if not_before_mission_elapsed_s >= 0.0:
		if vehicle.simulation_time_s + 0.0001 < not_before_mission_elapsed_s:
			return
		if current_step_started_at_s + 0.0001 < not_before_mission_elapsed_s:
			_apply_current_step()
			return
	if str(item.get("action", "")) == "COAST":
		var coast_duration := maxf(0.0, float(item.get("duration_s", 0.0)))
		if vehicle.simulation_time_s - current_step_started_at_s + 0.0001 >= coast_duration:
			stack.events.append({"event": "COAST_COMPLETE", "elapsed_s": vehicle.simulation_time_s - current_step_started_at_s})
			_advance_event_step()
		return
	if str(item.get("action", "")) == "ENTRY_SEQUENCE":
		if not entry_guidance_active:
			current_step_index += 1
			if current_step_index >= flight_plan.steps.size():
				stop_plan()
			else:
				_apply_current_step()
		return
	if str(item.get("action", "")) == "BOOSTER_RECOVERY":
		if booster_caught or booster_catch_ready:
			booster_recovery_active = false
			current_step_index += 1
			if current_step_index >= flight_plan.steps.size():
				stop_plan()
			else:
				_apply_current_step()
		elif booster_ground_contact_seen:
			_fail_current_plan_step("BOOSTER_RECOVERY", "Super Heavy contacted the ground before an accepted tower catch")
		return
	if str(item.get("action", "")) == "ORBITAL_INSERTION":
		var orbital_state: Dictionary = orbital_guidance.compute(vehicle.position_m.y, vehicle.velocity_m_s.x, vehicle.velocity_m_s.y, vehicle.total_mass_kg(), vehicle.thrust_vacuum_n)
		if bool(orbital_state.complete):
			stack.events.append({"event": "ORBITAL_INSERTION_COMPLETE", "altitude_m": vehicle.position_m.y, "horizontal_speed_m_s": vehicle.velocity_m_s.x})
			orbital_guidance_active = false
			current_step_index += 1
			if current_step_index >= flight_plan.steps.size():
				stop_plan()
			else:
				_apply_current_step()
		return
	var target := float(item.get("target_altitude_m", -1.0))
	var minimum_duration := maxf(0.0, float(item.get("minimum_duration_s", 0.0)))
	var elapsed_in_step := maxf(0.0, vehicle.simulation_time_s - current_step_started_at_s)
	var target_horizontal_speed := float(item.get("target_horizontal_speed_m_s", -1.0))
	var altitude_reached := target < 0.0 or vehicle.position_m.y >= target
	var horizontal_speed_reached := target_horizontal_speed < 0.0 or absf(vehicle.velocity_m_s.x) >= target_horizontal_speed
	var duration_reached := elapsed_in_step >= minimum_duration
	if altitude_reached and horizontal_speed_reached and duration_reached:
		current_step_index += 1
		if current_step_index >= flight_plan.steps.size():
			stop_plan()
		else:
			_apply_current_step()

func _advance_event_step() -> void:
	current_step_index += 1
	if current_step_index >= flight_plan.steps.size():
		stop_plan()
	else:
		_apply_current_step()

func to_dict() -> Dictionary:
	return {
		"schema_version": 1,
		"vehicle": vehicle.to_dict(),
		"stack": stack.to_dict(),
		"booster_body": booster_body.to_dict() if booster_body != null else {},
		"booster_full_thrust_vacuum_n": booster_full_thrust_vacuum_n,
		"booster_full_thrust_sea_level_n": booster_full_thrust_sea_level_n,
		"booster_total_engine_count": booster_total_engine_count,
		"booster_active_engine_count": booster_active_engine_count,
		"booster_propellant_at_separation_kg": booster_propellant_at_separation_kg,
		"detached_stage_bodies": _detached_stage_bodies_to_dict(),
		"booster_separated": booster_separated,
		"flight_plan": flight_plan.to_dict(),
		"current_step_index": current_step_index,
		"current_step_started_at_s": current_step_started_at_s,
		"processed_engine_cutoff_event_ids": processed_engine_cutoff_event_ids.duplicate(),
		"plan_running": plan_running,
		"plan_error": plan_error,
		"manual_override": manual_override,
		"autopilot_enabled": autopilot_enabled,
		"autopilot_mode": int(autopilot.mode),
		"autopilot_target_altitude_m": autopilot.target_altitude_m,
		"autopilot_target_pitch_rad": autopilot.target_pitch_rad,
		"autopilot_max_throttle": autopilot.max_throttle,
		"autopilot_gravity_turn_exponent": autopilot.gravity_turn_exponent,
		"autopilot_max_pitch_rate_rad_s": autopilot.max_pitch_rate_rad_s,
		"landing_guidance_active": landing_guidance_active,
		"orbital_guidance_active": orbital_guidance_active,
		"booster_recovery_active": booster_recovery_active,
		"booster_catch_ready": booster_catch_ready,
		"catch_towers": catch_towers.to_dict(),
		"selected_booster_tower_id": selected_booster_tower_id,
		"selected_ship_tower_id": selected_ship_tower_id,
		"booster_caught": booster_caught,
		"booster_ground_contact_seen": booster_ground_contact_seen,
		"booster_impact_velocity_m_s": [booster_impact_velocity_m_s.x, booster_impact_velocity_m_s.y],
		"ship_caught": ship_caught,
		"selected_rocket_id": selected_rocket_id,
		"selected_vehicle_variant_id": selected_vehicle_variant_id,
		"selected_vehicle_stack_id": selected_vehicle_stack_id,
		"selected_ship_variant_id": selected_ship_variant_id,
		"selected_booster_variant_id": selected_booster_variant_id,
		"selected_hot_stage_interface": selected_hot_stage_interface,
		"selected_launchpad_id": selected_launchpad_id,
		"launch_site_latitude_deg": launch_site_latitude_deg,
		"launch_site_rotation_enabled": launch_site_rotation_enabled,
		"selected_mission_profile_id": selected_mission_profile_id,
		"selected_content_pack_versions": selected_content_pack_versions.duplicate(true),
		"enabled_features": enabled_features.duplicate(true),
		"entry_guidance_active": entry_guidance_active,
		"orbital_target_altitude_m": orbital_guidance.target_altitude_m,
		"entry_guidance_phase": int(entry_guidance.phase),
		"entry_deorbit_complete": entry_guidance.deorbit_complete,
		"booster_recovery_phase": int(booster_recovery.phase),
		"booster_recovery_target_downrange_m": booster_recovery.target_downrange_m,
		"landing_last_velocity_error": landing_guidance.last_velocity_error,
		"entry_guidance_config": entry_guidance.configuration_data(),
		"landing_guidance_config": landing_guidance.configuration_data(),
		"orbital_guidance_config": orbital_guidance.configuration_data(),
		"booster_recovery_config": booster_recovery.configuration_data(),
		"telemetry_history": telemetry_history.duplicate(true)
	}


func _detached_stage_bodies_to_dict() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for record in detached_stage_bodies:
		var detached = record.get("body")
		if detached == null:
			continue
		result.append({"stage_id": str(record.get("stage_id", "detached_stage")), "body": detached.to_dict()})
	return result

func from_dict(data: Dictionary) -> bool:
	last_restore_error = ""
	if int(data.get("schema_version", 0)) != 1:
		return _restore_failure("Unsupported simulator snapshot schema version.")
	var vehicle_data: Variant = data.get("vehicle", {})
	var stack_data: Variant = data.get("stack", {})
	var plan_data: Variant = data.get("flight_plan", {})
	if not vehicle_data is Dictionary or not stack_data is Dictionary or not plan_data is Dictionary:
		return _restore_failure("Snapshot is missing vehicle, stack or flight-plan dictionaries.")
	var restored_stack = StackModel.new()
	if not restored_stack.from_dict(stack_data):
		return _restore_failure("Vehicle stack snapshot failed validation.")
	var restored_vehicle = FlightBody.new()
	if not restored_vehicle.from_dict(vehicle_data):
		return _restore_failure("Active vehicle body snapshot failed validation.")
	var restored_plan = FlightPlanModel.new()
	if not restored_plan.from_dict(plan_data):
		return _restore_failure("Flight plan snapshot failed validation.")
	var restored_towers = CatchTowerRegistryModel.new()
	var tower_data: Variant = data.get("catch_towers", {})
	if tower_data is Dictionary and not tower_data.is_empty() and not restored_towers.from_dict(tower_data):
		return _restore_failure("Catch tower registry snapshot failed validation.")
	var booster_data: Variant = data.get("booster_body", {})
	var restored_booster: FlightBody = null
	if booster_data is Dictionary and not booster_data.is_empty():
		restored_booster = FlightBody.new()
		if not restored_booster.from_dict(booster_data):
			return _restore_failure("Booster body snapshot failed validation.")
	var restored_detached: Array[Dictionary] = []
	var detached_data: Variant = data.get("detached_stage_bodies", [])
	if detached_data is Array:
		for detached_item in detached_data:
			if not detached_item is Dictionary or not detached_item.get("body", {}) is Dictionary:
				return _restore_failure("Detached-stage snapshot entry is malformed.")
			var detached_state: Dictionary = detached_item.get("body", {})
			if detached_state.is_empty():
				return _restore_failure("Detached-stage body snapshot is empty.")
			var detached_body := FlightBody.new()
			if not detached_body.from_dict(detached_state):
				return _restore_failure("Detached-stage body snapshot failed validation.")
			restored_detached.append({"stage_id": str(detached_item.get("stage_id", "detached_stage")), "body": detached_body})
	if not restored_detached.is_empty():
		restored_booster = restored_detached.back().get("body")
	elif restored_booster != null:
		restored_detached.append({"stage_id": "detached_stage", "body": restored_booster})
	stack = restored_stack
	catch_towers = restored_towers
	selected_booster_tower_id = str(data.get("selected_booster_tower_id", CatchTowerRegistryModel.TOWER_2))
	selected_ship_tower_id = str(data.get("selected_ship_tower_id", CatchTowerRegistryModel.TOWER_2))
	if not catch_towers.towers.has(selected_booster_tower_id):
		selected_booster_tower_id = CatchTowerRegistryModel.TOWER_2
	if not catch_towers.towers.has(selected_ship_tower_id):
		selected_ship_tower_id = CatchTowerRegistryModel.TOWER_2
	booster_caught = bool(data.get("booster_caught", false))
	booster_ground_contact_seen = bool(data.get("booster_ground_contact_seen", false))
	var impact_velocity_data: Array = data.get("booster_impact_velocity_m_s", [0.0, 0.0])
	if impact_velocity_data.size() == 2:
		booster_impact_velocity_m_s = Vector2(float(impact_velocity_data[0]), float(impact_velocity_data[1]))
	else:
		booster_impact_velocity_m_s = Vector2.ZERO
	ship_caught = bool(data.get("ship_caught", false))
	selected_rocket_id = str(data.get("selected_rocket_id", "base.starship_super_heavy"))
	selected_vehicle_variant_id = str(data.get("selected_vehicle_variant_id", ""))
	selected_vehicle_stack_id = str(data.get("selected_vehicle_stack_id", ""))
	selected_ship_variant_id = str(data.get("selected_ship_variant_id", ""))
	selected_booster_variant_id = str(data.get("selected_booster_variant_id", ""))
	selected_hot_stage_interface = str(data.get("selected_hot_stage_interface", ""))
	selected_launchpad_id = str(data.get("selected_launchpad_id", "base.starbase_pad_2"))
	launch_site_latitude_deg = clampf(float(data.get("launch_site_latitude_deg", 0.0)), -90.0, 90.0)
	launch_site_rotation_enabled = bool(data.get("launch_site_rotation_enabled", false))
	selected_mission_profile_id = str(data.get("selected_mission_profile_id", "base.profile.full_mission"))
	selected_content_pack_versions = data.get("selected_content_pack_versions", {}).duplicate(true) if data.get("selected_content_pack_versions", {}) is Dictionary else {}
	enabled_features.clear()
	var saved_features: Variant = data.get("enabled_features", null)
	if saved_features is Dictionary:
		for feature_id in saved_features:
			if bool(saved_features[feature_id]):
				enabled_features[str(feature_id)] = true
	else:
		_set_default_features()
	vehicle = restored_vehicle
	flight_plan = restored_plan
	booster_body = restored_booster
	booster_full_thrust_vacuum_n = float(data.get("booster_full_thrust_vacuum_n", booster_body.thrust_vacuum_n if booster_body != null else 0.0))
	booster_full_thrust_sea_level_n = float(data.get("booster_full_thrust_sea_level_n", booster_body.thrust_sea_level_n if booster_body != null else 0.0))
	booster_total_engine_count = int(data.get("booster_total_engine_count", 33 if booster_body != null else 0))
	booster_active_engine_count = int(data.get("booster_active_engine_count", 0))
	booster_propellant_at_separation_kg = float(data.get("booster_propellant_at_separation_kg", -1.0))
	detached_stage_bodies = restored_detached
	booster_separated = bool(data.get("booster_separated", booster_body != null))
	current_step_index = clampi(int(data.get("current_step_index", 0)), 0, maxi(0, flight_plan.steps.size()))
	current_step_started_at_s = maxf(0.0, float(data.get("current_step_started_at_s", vehicle.simulation_time_s)))
	processed_engine_cutoff_event_ids.clear()
	var saved_cutoff_events: Variant = data.get("processed_engine_cutoff_event_ids", [])
	if saved_cutoff_events is Array:
		for saved_event_id in saved_cutoff_events:
			processed_engine_cutoff_event_ids.append(str(saved_event_id))
	plan_running = bool(data.get("plan_running", false))
	plan_error = str(data.get("plan_error", ""))
	manual_override = bool(data.get("manual_override", false))
	autopilot_enabled = bool(data.get("autopilot_enabled", true))
	autopilot.mode = clampi(int(data.get("autopilot_mode", 0)), 0, AutopilotModel.Mode.size() - 1)
	autopilot.target_altitude_m = maxf(0.0, float(data.get("autopilot_target_altitude_m", 100000.0)))
	autopilot.target_pitch_rad = clampf(float(data.get("autopilot_target_pitch_rad", deg_to_rad(85.0))), -PI, PI)
	autopilot.max_throttle = clampf(float(data.get("autopilot_max_throttle", 1.0)), 0.0, 1.0)
	autopilot.gravity_turn_exponent = clampf(float(data.get("autopilot_gravity_turn_exponent", 1.0)), 0.25, 4.0)
	autopilot.max_pitch_rate_rad_s = clampf(float(data.get("autopilot_max_pitch_rate_rad_s", 0.08)), 0.01, 0.5)
	landing_guidance_active = bool(data.get("landing_guidance_active", false))
	orbital_guidance_active = bool(data.get("orbital_guidance_active", false))
	booster_recovery_active = bool(data.get("booster_recovery_active", false))
	booster_catch_ready = bool(data.get("booster_catch_ready", false))
	entry_guidance_active = bool(data.get("entry_guidance_active", false))
	var entry_config: Variant = data.get("entry_guidance_config", {})
	if entry_config is Dictionary:
		entry_guidance.configure_from_step(entry_config)
	var landing_config: Variant = data.get("landing_guidance_config", {})
	if landing_config is Dictionary:
		landing_guidance.configure_from_step(landing_config)
	var orbital_config: Variant = data.get("orbital_guidance_config", {})
	if orbital_config is Dictionary:
		orbital_guidance.configure_from_step(orbital_config)
	var booster_config: Variant = data.get("booster_recovery_config", {})
	if booster_config is Dictionary:
		booster_recovery.configure_from_step(booster_config)
	orbital_guidance.target_altitude_m = maxf(0.0, float(data.get("orbital_target_altitude_m", orbital_guidance.target_altitude_m)))
	entry_guidance.phase = clampi(int(data.get("entry_guidance_phase", 0)), 0, EntryGuidanceModel.Phase.size() - 1)
	entry_guidance.deorbit_complete = bool(data.get("entry_deorbit_complete", false))
	booster_recovery.phase = clampi(int(data.get("booster_recovery_phase", 0)), 0, BoosterRecoveryModel.Phase.size() - 1)
	booster_recovery.target_downrange_m = float(data.get("booster_recovery_target_downrange_m", 0.0))
	landing_guidance.last_velocity_error = float(data.get("landing_last_velocity_error", 0.0))
	telemetry_history.clear()
	var history: Array = data.get("telemetry_history", [])
	var history_start := maxi(0, history.size() - max_history_samples)
	for sample in history.slice(history_start):
		if sample is Dictionary:
			telemetry_history.append(sample.duplicate(true))
	last_recorded_stack_event_index = stack.events.size()
	return true


func _restore_failure(reason: String) -> bool:
	last_restore_error = reason
	return false
