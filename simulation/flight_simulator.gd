class_name FlightSimulator
extends RefCounted
## Fixed-step coordinator for active ship/stack and detached booster bodies.

const StackModel = preload("res://simulation/vehicle_stack.gd")
const StageDefinition = preload("res://simulation/vehicle_stage.gd")
const FlightBody = preload("res://simulation/flight_state.gd")
const AutopilotModel = preload("res://simulation/autopilot.gd")
const FlightPlanModel = preload("res://simulation/flight_plan.gd")
const LandingGuidanceModel = preload("res://simulation/landing_guidance.gd")
const OrbitalGuidanceModel = preload("res://simulation/orbital_guidance.gd")
const BoosterRecoveryModel = preload("res://simulation/booster_recovery_guidance.gd")
const EntryGuidanceModel = preload("res://simulation/entry_guidance.gd")
const CatchTowerRegistryModel = preload("res://simulation/catch_tower_registry.gd")
const FlightEnvironmentModel = preload("res://simulation/flight_environment.gd")
const FlightRecorderModel = preload("res://simulation/flight_data_recorder.gd")

var vehicle := FlightBody.new()
var booster_body: FlightBody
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
var ship_caught := false
var selected_rocket_id := "base.starship_super_heavy"
var selected_launchpad_id := "base.starbase_pad_2"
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
var plan_running := false
var plan_error := ""
var manual_override := false
## Booster guidance is independent from the ship's manual-control override.
var booster_manual_override := false
var booster_separated := false
var telemetry_history: Array[Dictionary] = []
var max_history_samples := 1800
var last_recorded_stack_event_index := 0
var flight_environment = FlightEnvironmentModel.new()
var flight_recorder = FlightRecorderModel.new()

func _init() -> void:
	_set_default_features()
	_sync_vehicle_from_stack()
	flight_recorder.begin_session("flight-%d" % Time.get_ticks_usec())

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
	booster_body = null
	booster_separated = false
	booster_caught = false
	ship_caught = false
	booster_catch_ready = false
	plan_running = false
	plan_error = ""
	current_step_index = 0
	flight_plan = FlightPlanModel.new()
	manual_override = false
	booster_manual_override = false
	telemetry_history.clear()
	last_recorded_stack_event_index = 0
	autopilot.disengage()
	landing_guidance = LandingGuidanceModel.new()
	landing_guidance_active = false
	orbital_guidance = OrbitalGuidanceModel.new()
	orbital_guidance_active = false
	booster_recovery = BoosterRecoveryModel.new()
	booster_recovery_active = false
	entry_guidance = EntryGuidanceModel.new()
	entry_guidance_active = false
	selected_rocket_id = str(rocket_definition.get("id", ""))
	selected_launchpad_id = str(launchpad_definition.get("id", ""))
	selected_mission_profile_id = profile_id
	selected_content_pack_versions = pack_versions.duplicate(true)
	enabled_features.clear()
	for feature_id in feature_ids:
		enabled_features[str(feature_id)] = true
	selected_ship_tower_id = CatchTowerRegistryModel.TOWER_2
	selected_booster_tower_id = CatchTowerRegistryModel.TOWER_2
	var tower_id := str(launchpad_definition.get("tower_id", CatchTowerRegistryModel.TOWER_2))
	if catch_towers.supports(tower_id, "ship"):
		selected_ship_tower_id = tower_id
	if catch_towers.supports(tower_id, "super_heavy"):
		selected_booster_tower_id = tower_id
	set_ship_catch_tower(selected_ship_tower_id)
	set_booster_catch_tower(selected_booster_tower_id)
	flight_recorder.begin_session("flight-%d" % Time.get_ticks_usec())
	_sync_vehicle_from_stack()
	return true

func has_feature(feature_id: String) -> bool:
	return bool(enabled_features.get(feature_id, false))

func configure_stage_stack(new_stack = null) -> void:
	stack = new_stack if new_stack != null else StackModel.new()
	vehicle = FlightBody.new()
	booster_separated = false
	booster_body = null
	booster_caught = false
	ship_caught = false
	booster_catch_ready = false
	manual_override = false
	booster_manual_override = false
	plan_running = false
	plan_error = ""
	current_step_index = 0
	flight_plan = FlightPlanModel.new()
	autopilot.disengage()
	landing_guidance = LandingGuidanceModel.new()
	landing_guidance_active = false
	orbital_guidance = OrbitalGuidanceModel.new()
	orbital_guidance_active = false
	booster_recovery = BoosterRecoveryModel.new()
	booster_recovery_active = false
	set_booster_catch_tower(selected_booster_tower_id)
	entry_guidance = EntryGuidanceModel.new()
	entry_guidance_active = false
	telemetry_history.clear()
	last_recorded_stack_event_index = 0
	flight_recorder.begin_session("flight-%d" % Time.get_ticks_usec())
	_sync_vehicle_from_stack()

func ignite_active_stage(throttle_command: float = 1.0) -> bool:
	var success: bool = stack.ignite_active_stage(throttle_command)
	if success:
		_sync_vehicle_from_stack()
		if autopilot.mode != AutopilotModel.Mode.OFF:
			var active = stack.active_stage()
			autopilot.previous_throttle = active.throttle if active != null else 0.0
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
	return has_feature("base.feature.hot_staging") and stack.arm_hot_staging()

func separate_stage(separation_impulse_m_s: float = 2.0) -> bool:
	var lower: StageDefinition = stack.active_stage()
	if lower == null or stack.active_stage_index + 1 >= stack.stages.size():
		return false
	var booster_mass := lower.total_mass_kg()
	var ship_mass := 0.0
	for index in range(stack.active_stage_index + 1, stack.stages.size()):
		ship_mass += stack.stages[index].total_mass_kg()
	if booster_mass <= 0.0 or ship_mass <= 0.0:
		return false
	var combined_mass := booster_mass + ship_mass
	var pre_separation_velocity := vehicle.velocity_m_s
	var relative_impulse := maxf(0.0, separation_impulse_m_s)
	var separation_direction := Vector2(-sin(vehicle.attitude_rad), -cos(vehicle.attitude_rad))
	var detached := FlightBody.new()
	detached.dry_mass_kg = lower.dry_mass_kg
	detached.propellant_kg = lower.propellant_mass_kg
	detached.thrust_vacuum_n = lower.available_thrust_n()
	detached.specific_impulse_s = lower.specific_impulse_s
	detached.position_m = vehicle.position_m
	detached.velocity_m_s = pre_separation_velocity + separation_direction * relative_impulse * (ship_mass / combined_mass)
	detached.attitude_rad = vehicle.attitude_rad
	detached.angular_velocity_rad_s = vehicle.angular_velocity_rad_s
	detached.body_length_m = 70.0
	detached.reference_area_m2 = 100.0
	if not stack.separate_active_stage(separation_impulse_m_s):
		return false
	vehicle.velocity_m_s = pre_separation_velocity - separation_direction * relative_impulse * (booster_mass / combined_mass)
	booster_body = detached
	booster_separated = true
	_sync_vehicle_from_stack()
	return true

func start_plan(plan: FlightPlanModel = null) -> bool:
	if plan != null:
		flight_plan = plan
	if not has_feature("base.feature.flight_plan"):
		plan_error = "Flight plans are not enabled in this mission loadout"
		return false
	var first_enabled_action := ""
	for step in flight_plan.steps:
		if not bool(step.get("enabled", true)):
			continue
		var action := str(step.get("action", ""))
		if first_enabled_action.is_empty():
			first_enabled_action = action
		var required_feature := _required_feature_for_action(action)
		if not required_feature.is_empty() and not has_feature(required_feature):
			plan_error = "Plan action %s requires %s" % [action, required_feature]
			return false
	if flight_plan.steps.is_empty() or first_enabled_action.is_empty():
		plan_error = "Flight plan contains no enabled steps"
		return false
	var active_stage = stack.active_stage()
	if active_stage != null and not active_stage.engines_ignited and first_enabled_action not in ["IGNITE_ACTIVE_STAGE", "BOOSTER_RECOVERY", "BOOSTER_RECOVERY_START", "CUTOFF", "LANDING_GUIDANCE_OFF"]:
		plan_error = "Ignite the active stage before starting a powered guidance plan"
		return false
	current_step_index = 0
	plan_running = true
	plan_error = ""
	manual_override = false
	landing_guidance_active = false
	orbital_guidance_active = false
	entry_guidance_active = false
	autopilot.disengage()
	_apply_current_step()
	return plan_running

func stop_plan() -> void:
	plan_running = false
	autopilot.disengage()
	landing_guidance_active = false
	orbital_guidance_active = false
	entry_guidance_active = false
	vehicle.attitude_rate_limit_rad_s = 0.45

func engage_entry_guidance() -> void:
	if not has_feature("base.feature.ship_entry"):
		return
	entry_guidance.reset()
	stack.events.append({"event": "ENTRY_GUIDANCE_ENGAGED"})
	entry_guidance_active = true
	landing_guidance_active = false
	orbital_guidance_active = false
	autopilot.disengage()

func disengage_entry_guidance() -> void:
	entry_guidance_active = false
	vehicle.attitude_rate_limit_rad_s = 0.45

func entry_guidance_command_preview() -> Dictionary:
	if not entry_guidance_active:
		return {}
	return entry_guidance.compute(vehicle.position_m.y, vehicle.velocity_m_s, vehicle.attitude_rad)

func engage_landing_guidance() -> void:
	if not has_feature("base.feature.ship_landing"):
		return
	landing_guidance.reset()
	landing_guidance_active = true
	orbital_guidance_active = false
	entry_guidance_active = false
	autopilot.disengage()

func disengage_landing_guidance() -> void:
	landing_guidance_active = false

func engage_orbital_guidance(target_altitude_m: float) -> void:
	if not has_feature("base.feature.orbital_guidance"):
		return
	orbital_guidance.configure(target_altitude_m)
	stack.events.append({"event": "ORBITAL_GUIDANCE_ENGAGED", "target_altitude_m": target_altitude_m})
	orbital_guidance_active = true
	landing_guidance_active = false
	entry_guidance_active = false
	autopilot.disengage()

func engage_booster_recovery(target_downrange_m: float = 0.0) -> bool:
	if not has_feature("base.feature.booster_recovery") or booster_body == null or booster_caught:
		return false
	if not booster_body.powered or booster_body.thrust_vacuum_n <= 0.0001 or booster_body.propellant_kg <= 0.0001:
		return false
	booster_recovery.reset(target_downrange_m)
	booster_manual_override = false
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
	var tower: Dictionary = catch_towers.towers[tower_id]
	selected_booster_tower_id = tower_id
	booster_recovery.target_downrange_m = float(tower.get("target_downrange_m", 0.0))
	booster_recovery.catch_altitude_m = float(tower.get("catch_altitude_m", 50.0))
	booster_recovery.catch_radius_m = float(tower.get("max_horizontal_error_m", 8.0))
	booster_recovery.catch_height_tolerance_m = float(tower.get("max_vertical_error_m", 7.0))
	booster_recovery.catch_speed_m_s = float(tower.get("max_speed_m_s", 2.0))
	return true

func set_ship_catch_tower(tower_id: String) -> bool:
	if not catch_towers.supports(tower_id, "ship"):
		return false
	selected_ship_tower_id = tower_id
	return true

func attempt_ship_tower_catch(tower_id: String = "") -> Dictionary:
	if not has_feature("base.feature.tower_catch"):
		return {"accepted": false, "reasons": ["TOWER_CATCH_FEATURE_DISABLED"]}
	if ship_caught:
		return {"accepted": false, "reasons": ["SHIP_ALREADY_CAUGHT"]}
	var target_tower := tower_id if not tower_id.is_empty() else selected_ship_tower_id
	var result: Dictionary = catch_towers.evaluate_catch(target_tower, "ship", vehicle.position_m, vehicle.velocity_m_s, vehicle.attitude_rad)
	if bool(result.get("accepted", false)) and not ship_caught:
		stop_plan()
		ship_caught = true
		vehicle.flight_phase = "CAUGHT"
		vehicle.powered = false
		vehicle.last_throttle_command = 0.0
		vehicle.last_gimbal_command_rad = 0.0
		vehicle.velocity_m_s = Vector2.ZERO
		vehicle.acceleration_m_s2 = Vector2.ZERO
		vehicle.angular_velocity_rad_s = 0.0
		vehicle.angular_acceleration_rad_s2 = 0.0
		vehicle.axial_roll_rate_rad_s = 0.0
		var caught_stage = stack.active_stage()
		if caught_stage != null:
			caught_stage.engines_ignited = false
			caught_stage.throttle = 0.0
		stack.events.append({"event": "SHIP_TOWER_CAUGHT", "tower_id": target_tower})
	return result

func attempt_booster_tower_catch(tower_id: String = "") -> Dictionary:
	if not has_feature("base.feature.tower_catch"):
		return {"accepted": false, "reasons": ["TOWER_CATCH_FEATURE_DISABLED"]}
	if booster_caught:
		return {"accepted": false, "reasons": ["BOOSTER_ALREADY_CAUGHT"]}
	var target_tower := tower_id if not tower_id.is_empty() else selected_booster_tower_id
	if booster_body == null:
		return {"accepted": false, "tower_id": target_tower, "reasons": ["BOOSTER_NOT_SEPARATED"]}
	var result: Dictionary = catch_towers.evaluate_catch(target_tower, "super_heavy", booster_body.position_m, booster_body.velocity_m_s, booster_body.attitude_rad)
	if bool(result.get("accepted", false)) and not booster_caught:
		booster_caught = true
		booster_body.flight_phase = "CAUGHT"
		booster_catch_ready = true
		booster_recovery_active = false
		booster_body.powered = false
		booster_body.last_throttle_command = 0.0
		booster_body.last_gimbal_command_rad = 0.0
		booster_body.velocity_m_s = Vector2.ZERO
		booster_body.acceleration_m_s2 = Vector2.ZERO
		booster_body.angular_velocity_rad_s = 0.0
		booster_body.angular_acceleration_rad_s2 = 0.0
		booster_body.axial_roll_rate_rad_s = 0.0
		stack.events.append({"event": "SUPER_HEAVY_TOWER_CAUGHT", "tower_id": target_tower})
	return result

func set_manual_override(enabled: bool) -> void:
	manual_override = enabled

func set_booster_manual_override(enabled: bool) -> void:
	booster_manual_override = enabled

func step(delta_time_s: float, manual_throttle: float = 0.0, manual_pitch_rad: float = 0.0, manual_roll_command: float = 0.0) -> Dictionary:
	var dt := clampf(delta_time_s, 0.0, 0.1)
	var environment_sample: Dictionary = flight_environment.sample_for_velocity(vehicle.position_m.y, vehicle.velocity_m_s)
	var environment_wind_data: Array = environment_sample.get("wind_m_s", [0.0, 0.0])
	var environment_wind := Vector2(float(environment_wind_data[0]), float(environment_wind_data[1]))
	var throttle := clampf(manual_throttle, 0.0, 1.0)
	var pitch := manual_pitch_rad
	if entry_guidance_active and not manual_override:
		var entry_command: Dictionary = entry_guidance.compute(vehicle.position_m.y, vehicle.velocity_m_s, vehicle.attitude_rad)
		pitch = float(entry_command.target_attitude_rad)
		vehicle.attitude_rate_limit_rad_s = float(entry_command.attitude_rate_limit_rad_s)
		if bool(entry_command.deorbit_burn_required):
			throttle = float(entry_command.throttle)
		if bool(entry_command.landing_burn_required):
			var ship_catch_target_m := 0.0
			if has_feature("base.feature.tower_catch") and catch_towers.towers.has(selected_ship_tower_id):
				ship_catch_target_m = float(catch_towers.towers[selected_ship_tower_id].get("catch_altitude_m", 50.0))
			var entry_landing_command: Dictionary = landing_guidance.compute(vehicle.position_m.y, vehicle.velocity_m_s.y, vehicle.total_mass_kg(), vehicle.thrust_vacuum_n, dt, vehicle.velocity_m_s.x, ship_catch_target_m)
			throttle = float(entry_landing_command.throttle)
			pitch = float(entry_landing_command.pitch_rad)
		if bool(entry_command.touchdown):
			stack.events.append({"event": "SHIP_TOUCHDOWN", "horizontal_speed_m_s": vehicle.velocity_m_s.x, "vertical_speed_m_s": vehicle.velocity_m_s.y})
			disengage_entry_guidance()
			disengage_landing_guidance()
	elif orbital_guidance_active and not manual_override:
		var orbital_command: Dictionary = orbital_guidance.compute(vehicle.position_m.y, vehicle.velocity_m_s.x, vehicle.velocity_m_s.y, vehicle.total_mass_kg(), vehicle.thrust_vacuum_n)
		throttle = float(orbital_command.throttle)
		pitch = float(orbital_command.pitch_rad)
	elif landing_guidance_active and not manual_override:
		var landing_command: Dictionary = landing_guidance.compute(vehicle.position_m.y, vehicle.velocity_m_s.y, vehicle.total_mass_kg(), vehicle.thrust_vacuum_n, dt, vehicle.velocity_m_s.x)
		throttle = float(landing_command.throttle)
		pitch = float(landing_command.pitch_rad)
	elif (autopilot.mode != AutopilotModel.Mode.OFF or plan_running) and (not plan_running or current_step_index < flight_plan.steps.size()):
		var guidance_telemetry := vehicle.telemetry()
		guidance_telemetry.merge(environment_sample, true)
		var commands: Dictionary = autopilot.compute_commands(guidance_telemetry, dt, manual_override)
		if commands.active:
			throttle = float(commands.throttle)
			pitch = float(commands.pitch_rad)
	if ship_caught:
		throttle = 0.0
		vehicle.powered = false
	else:
		_sync_active_stage_controls(throttle)
	var before_propellant := vehicle.propellant_kg
	var active_feed: StageDefinition = stack.active_stage()
	var feed_limit: float = active_feed.propellant_mass_kg if active_feed != null else 0.0
	var gimbal_command: float = active_feed.gimbal_angle_rad() if active_feed != null else 0.0
	var sample: Dictionary
	if ship_caught:
		vehicle.simulation_time_s += dt
		sample = vehicle.telemetry()
	else:
		sample = vehicle.step(dt, throttle, pitch, environment_wind, feed_limit, gimbal_command, manual_roll_command, environment_sample)
	var burned := maxf(0.0, before_propellant - vehicle.propellant_kg)
	var active = stack.active_stage()
	if active != null and active.attached:
		active.propellant_mass_kg = maxf(0.0, active.propellant_mass_kg - burned)
		if active.engines_ignited and active.propellant_mass_kg <= 0.0001:
			active.engines_ignited = false
			active.throttle = 0.0
			vehicle.powered = false
			vehicle.last_throttle_command = 0.0
			vehicle.last_gimbal_command_rad = 0.0
			stack.events.append({"event": "ENGINE_CUTOFF_PROPELLANT_DEPLETED", "stage_id": active.stage_id})
			if plan_running:
				_fail_current_plan_step("ENGINE_CUTOFF_PROPELLANT_DEPLETED", "Active stage propellant feed depleted before the current plan step completed")
		elif active.engines_ignited and active.active_engine_count() <= 0:
			active.engines_ignited = false
			active.throttle = 0.0
			vehicle.powered = false
			vehicle.last_throttle_command = 0.0
			vehicle.last_gimbal_command_rad = 0.0
			stack.events.append({"event": "ENGINE_CUTOFF_ALL_ENGINES_FAILED", "stage_id": active.stage_id})
			if plan_running:
				_fail_current_plan_step("ENGINE_CUTOFF_ALL_ENGINES_FAILED", "All active-stage engines have failed")
		sample["powered"] = vehicle.powered
		sample["throttle"] = vehicle.last_throttle_command
		sample["propellant_kg"] = vehicle.propellant_kg
		sample["mass_kg"] = vehicle.total_mass_kg()
	_advance_plan_if_complete()
	if landing_guidance_active and vehicle.position_m.y <= 0.5 and absf(vehicle.velocity_m_s.y) <= 2.0 and absf(vehicle.velocity_m_s.x) <= 2.0:
		disengage_landing_guidance()
		stop_plan()
	if booster_body != null:
		if booster_recovery_active and not booster_caught and (not booster_body.powered or booster_body.thrust_vacuum_n <= 0.0001 or booster_body.propellant_kg <= 0.0001):
			booster_recovery_active = false
			booster_catch_ready = false
			stack.events.append({"event": "BOOSTER_RECOVERY_ABORTED_NO_THRUST", "reason": "BOOSTER_PROPULSION_UNAVAILABLE"})
			if plan_running and current_step_index < flight_plan.steps.size() and str(flight_plan.steps[current_step_index].get("action", "")) == "BOOSTER_RECOVERY":
				_fail_current_plan_step("BOOSTER_RECOVERY_ABORTED_NO_THRUST", "Detached booster propulsion became unavailable before tower catch")
		var booster_throttle := 0.0
		var booster_pitch := booster_body.attitude_rad
		if booster_recovery_active and not booster_manual_override:
			var booster_command: Dictionary = booster_recovery.compute(booster_body.position_m, booster_body.velocity_m_s, booster_body.total_mass_kg(), booster_body.thrust_vacuum_n)
			booster_throttle = float(booster_command.throttle)
			booster_pitch = float(booster_command.pitch_rad)
			var guidance_catch_ready := bool(booster_command.catch_ready)
			booster_catch_ready = false
			sample["booster_recovery_phase"] = booster_command.phase
			if guidance_catch_ready:
				var catch_result := attempt_booster_tower_catch()
				booster_catch_ready = bool(catch_result.get("accepted", false))
				sample["booster_catch_tower"] = selected_booster_tower_id
				sample["booster_catch_reasons"] = catch_result.get("reasons", [])
		if not booster_caught:
			var booster_environment: Dictionary = flight_environment.sample_for_velocity(booster_body.position_m.y, booster_body.velocity_m_s)
			var booster_wind_data: Array = booster_environment.get("wind_m_s", [0.0, 0.0])
			var booster_wind := Vector2(float(booster_wind_data[0]), float(booster_wind_data[1]))
			booster_body.step(dt, booster_throttle, booster_pitch, booster_wind, -1.0, 0.0, 0.0, booster_environment)
	sample["environment"] = environment_sample.duplicate(true)
	sample["environment_profile_id"] = flight_environment.profile_id
	sample["guidance_mode"] = AutopilotModel.Mode.keys()[autopilot.mode] if autopilot.mode != AutopilotModel.Mode.OFF else ("ENTRY" if entry_guidance_active else ("ORBITAL" if orbital_guidance_active else ("LANDING" if landing_guidance_active else "OFF")))
	sample["manual_override"] = manual_override
	sample["autopilot_active"] = (autopilot.mode != AutopilotModel.Mode.OFF or landing_guidance_active or orbital_guidance_active or entry_guidance_active) and not manual_override
	sample["landing_guidance_active"] = landing_guidance_active
	sample["orbital_guidance_active"] = orbital_guidance_active
	sample["entry_guidance_active"] = entry_guidance_active
	sample["flight_plan_id"] = flight_plan.plan_id if plan_running else ""
	sample["flight_plan_error"] = plan_error
	sample["flight_plan_step"] = current_step_index
	sample["active_stage"] = active.stage_id if active != null else "NONE"
	sample["active_engine_count"] = active.active_engine_count() if active != null else 0
	sample["active_engine_failures"] = active.failed_engine_indices.size() if active != null else 0
	sample["active_stage_gimbal_rad"] = active.gimbal_angle_rad() if active != null else 0.0
	sample["engine_states"] = {
		"stage_id": active.stage_id if active != null else "NONE",
		"configured_engine_count": active.engine_count if active != null else 0,
		"active_engine_count": active.active_engine_count() if active != null else 0,
		"failed_engine_indices": active.failed_engine_indices.duplicate() if active != null else [],
		"ignited": active.engines_ignited if active != null else false
	}
	sample["control_commands"] = {
		"requested_throttle": throttle,
		"throttle": active.throttle if active != null else 0.0,
		"pitch_rad": pitch,
		"gimbal_rad": gimbal_command,
		"axial_roll_command": manual_roll_command
	}
	var new_event_codes: Array[String] = []
	for event_index in range(last_recorded_stack_event_index, stack.events.size()):
		var event_code := str(stack.events[event_index].get("event", "UNKNOWN"))
		new_event_codes.append(event_code)
		flight_recorder.mark_event(event_code, vehicle.simulation_time_s, stack.events[event_index])
	sample["event_codes"] = new_event_codes
	last_recorded_stack_event_index = stack.events.size()
	sample["stack_mass_kg"] = stack.total_mass_kg()
	sample["booster_separated"] = booster_separated
	sample["booster_recovery_active"] = booster_recovery_active
	sample["booster_catch_ready"] = booster_catch_ready
	sample["booster_caught"] = booster_caught
	sample["ship_caught"] = ship_caught
	sample["booster_catch_tower"] = selected_booster_tower_id
	sample["ship_catch_tower"] = selected_ship_tower_id
	if booster_body != null:
		sample["booster_altitude_m"] = booster_body.position_m.y
		sample["booster_speed_m_s"] = booster_body.velocity_m_s.length()
	telemetry_history.append(sample.duplicate(true))
	flight_recorder.record_step(dt, sample)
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
		vehicle.specific_impulse_s = maxf(1.0, active.specific_impulse_s)
		vehicle.powered = active.engines_ignited

func _sync_active_stage_controls(throttle: float) -> void:
	var active = stack.active_stage()
	if active == null:
		vehicle.powered = false
		return
	active.throttle = clampf(throttle, 0.0, 1.0) if active.engines_ignited else 0.0
	vehicle.thrust_vacuum_n = active.available_thrust_n()
	vehicle.specific_impulse_s = maxf(1.0, active.specific_impulse_s)
	vehicle.powered = active.engines_ignited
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

func _engage_ascent_autopilot(mode, target_altitude_m: float) -> void:
	var active = stack.active_stage()
	var initial_throttle: float = active.throttle if active != null and active.engines_ignited else 0.0
	autopilot.engage(mode, target_altitude_m, initial_throttle)

func _apply_current_step() -> void:
	if current_step_index >= flight_plan.steps.size():
		stop_plan()
		return
	var item: Dictionary = flight_plan.steps[current_step_index]
	if not bool(item.get("enabled", true)):
		current_step_index += 1
		_apply_current_step()
		return
	var action := str(item.get("action", ""))
	var target := float(item.get("target_altitude_m", 100000.0))
	match action:
		"AUTOPILOT_VERTICAL":
			_engage_ascent_autopilot(AutopilotModel.Mode.VERTICAL_ASCENT, target)
		"AUTOPILOT_GRAVITY_TURN":
			_engage_ascent_autopilot(AutopilotModel.Mode.GRAVITY_TURN, target)
		"AUTOPILOT_TARGET_ALTITUDE":
			_engage_ascent_autopilot(AutopilotModel.Mode.TARGET_ALTITUDE, target)
		"IGNITE_ACTIVE_STAGE":
			if ignite_active_stage(float(item.get("throttle", 1.0))):
				_advance_event_step()
			else:
				_fail_current_plan_step(action, "Active stage ignition was rejected")
		"ARM_HOT_STAGING":
			if arm_hot_staging():
				_advance_event_step()
			else:
				_fail_current_plan_step(action, "Upper stage could not be pre-ignited")
		"STAGE_SEPARATION":
			if separate_stage(float(item.get("separation_impulse_m_s", 2.0))):
				_advance_event_step()
			else:
				_fail_current_plan_step(action, "Stage separation conditions were not met")
		"ORBITAL_INSERTION":
			engage_orbital_guidance(target)
		"ENTRY_SEQUENCE":
			engage_entry_guidance()
		"BOOSTER_RECOVERY":
			if engage_booster_recovery(float(item.get("target_downrange_m", 0.0))):
				return
			_fail_current_plan_step(action, "No detached booster is available for recovery")
		"BOOSTER_RECOVERY_START":
			if engage_booster_recovery(float(item.get("target_downrange_m", 0.0))):
				_advance_event_step()
			else:
				_fail_current_plan_step(action, "No detached booster is available for recovery")
		"LANDING_BURN":
			engage_landing_guidance()
		"LANDING_GUIDANCE_OFF":
			disengage_landing_guidance()
			_advance_event_step()
		"CUTOFF":
			stack.events.append({"event": "ENGINE_CUTOFF", "stage_id": stack.active_stage().stage_id if stack.active_stage() != null else "NONE"})
			disengage_landing_guidance()
			autopilot.disengage()
			vehicle.powered = false
			var active = stack.active_stage()
			if active != null:
				active.engines_ignited = false
				active.throttle = 0.0
			vehicle.last_throttle_command = 0.0
			vehicle.last_gimbal_command_rad = 0.0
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
	entry_guidance_active = false
	vehicle.attitude_rate_limit_rad_s = 0.45

func _advance_plan_if_complete() -> void:
	if not plan_running:
		return
	if current_step_index >= flight_plan.steps.size():
		stop_plan()
		return
	var item: Dictionary = flight_plan.steps[current_step_index]
	if str(item.get("action", "")) == "ENTRY_SEQUENCE":
		if not entry_guidance_active:
			current_step_index += 1
			if current_step_index >= flight_plan.steps.size():
				stop_plan()
			else:
				_apply_current_step()
		return
	if str(item.get("action", "")) == "BOOSTER_RECOVERY":
		if booster_catch_ready:
			booster_recovery_active = false
			current_step_index += 1
			if current_step_index >= flight_plan.steps.size():
				stop_plan()
			else:
				_apply_current_step()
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
	if target >= 0.0 and vehicle.position_m.y >= target:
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
		"booster_separated": booster_separated,
		"flight_plan": flight_plan.to_dict(),
		"current_step_index": current_step_index,
		"plan_running": plan_running,
		"plan_error": plan_error,
		"manual_override": manual_override,
		"booster_manual_override": booster_manual_override,
		"autopilot_mode": int(autopilot.mode),
		"autopilot_target_altitude_m": autopilot.target_altitude_m,
		"autopilot_integral_error": autopilot.integral_error,
		"autopilot_previous_error": autopilot.previous_error,
		"autopilot_previous_throttle": autopilot.previous_throttle,
		"landing_guidance_active": landing_guidance_active,
		"orbital_guidance_active": orbital_guidance_active,
		"booster_recovery_active": booster_recovery_active,
		"booster_catch_ready": booster_catch_ready,
		"catch_towers": catch_towers.to_dict(),
		"selected_booster_tower_id": selected_booster_tower_id,
		"selected_ship_tower_id": selected_ship_tower_id,
		"booster_caught": booster_caught,
		"ship_caught": ship_caught,
		"selected_rocket_id": selected_rocket_id,
		"selected_launchpad_id": selected_launchpad_id,
		"selected_mission_profile_id": selected_mission_profile_id,
		"selected_content_pack_versions": selected_content_pack_versions.duplicate(true),
		"enabled_features": enabled_features.duplicate(true),
		"entry_guidance_active": entry_guidance_active,
		"orbital_target_altitude_m": orbital_guidance.target_altitude_m,
		"entry_guidance_phase": int(entry_guidance.phase),
		"booster_recovery_phase": int(booster_recovery.phase),
		"booster_recovery_target_downrange_m": booster_recovery.target_downrange_m,
		"landing_last_velocity_error": landing_guidance.last_velocity_error,
		"telemetry_history": telemetry_history.duplicate(true),
		"flight_environment": flight_environment.to_dict()
	}

func from_dict(data: Dictionary) -> bool:
	if int(data.get("schema_version", 0)) != 1:
		return false
	var vehicle_data: Variant = data.get("vehicle", {})
	var stack_data: Variant = data.get("stack", {})
	var plan_data: Variant = data.get("flight_plan", {})
	if not vehicle_data is Dictionary or not stack_data is Dictionary or not plan_data is Dictionary:
		return false
	var restored_stack = StackModel.new()
	if not restored_stack.from_dict(stack_data):
		return false
	var restored_vehicle = FlightBody.new()
	if not restored_vehicle.from_dict(vehicle_data):
		return false
	var restored_plan = FlightPlanModel.new()
	if not restored_plan.from_dict(plan_data):
		return false
	var restored_towers = CatchTowerRegistryModel.new()
	var tower_data: Variant = data.get("catch_towers", {})
	if tower_data is Dictionary and not tower_data.is_empty() and not restored_towers.from_dict(tower_data):
		return false
	var booster_data: Variant = data.get("booster_body", {})
	var restored_booster: FlightBody = null
	if booster_data is Dictionary and not booster_data.is_empty():
		restored_booster = FlightBody.new()
		if not restored_booster.from_dict(booster_data):
			return false
	var restored_environment := FlightEnvironmentModel.new()
	var environment_data: Variant = data.get("flight_environment", {})
	if environment_data is Dictionary and not environment_data.is_empty() and not restored_environment.from_dict(environment_data):
		return false
	var history_data: Variant = data.get("telemetry_history", [])
	if not history_data is Array:
		return false

	var saved_booster_separated := bool(data.get("booster_separated", restored_booster != null))
	var saved_booster_caught := bool(data.get("booster_caught", false))
	var saved_ship_caught := bool(data.get("ship_caught", false))
	var saved_booster_recovery_active := bool(data.get("booster_recovery_active", false))
	var saved_plan_running := bool(data.get("plan_running", false))
	var saved_manual_override := bool(data.get("manual_override", false))
	var saved_step_index := int(data.get("current_step_index", 0))
	if saved_booster_separated != (restored_booster != null):
		return false
	if saved_booster_separated != (restored_stack.active_stage_index > 0):
		return false
	if saved_booster_caught and not saved_booster_separated:
		return false
	if saved_booster_recovery_active and (restored_booster == null or saved_booster_caught):
		return false
	if saved_ship_caught and restored_stack.active_stage() == null:
		return false
	if saved_plan_running and (saved_step_index < 0 or saved_step_index >= restored_plan.steps.size()):
		return false

	var attached_dry_mass := 0.0
	var attached_propellant := 0.0
	for stage in restored_stack.stages:
		if stage.attached:
			attached_dry_mass += stage.dry_mass_kg
			attached_propellant += stage.propellant_mass_kg
	var expected_dry_mass := maxf(1.0, attached_dry_mass)
	var dry_mass_tolerance := maxf(0.1, expected_dry_mass * 0.000001)
	var propellant_tolerance := maxf(0.1, attached_propellant * 0.000001)
	if absf(restored_vehicle.dry_mass_kg - expected_dry_mass) > dry_mass_tolerance:
		return false
	if absf(restored_vehicle.propellant_kg - attached_propellant) > propellant_tolerance:
		return false

	var restored_ship_tower_id := str(data.get("selected_ship_tower_id", CatchTowerRegistryModel.TOWER_2))
	var restored_booster_tower_id := str(data.get("selected_booster_tower_id", CatchTowerRegistryModel.TOWER_2))
	if not restored_towers.supports(restored_ship_tower_id, "ship"):
		restored_ship_tower_id = CatchTowerRegistryModel.TOWER_2
	if not restored_towers.supports(restored_booster_tower_id, "super_heavy"):
		restored_booster_tower_id = CatchTowerRegistryModel.TOWER_2
	if not restored_towers.supports(restored_ship_tower_id, "ship") or not restored_towers.supports(restored_booster_tower_id, "super_heavy"):
		return false

	# All data has been validated. Commit the restored state only after this point.
	stack = restored_stack
	vehicle = restored_vehicle
	flight_plan = restored_plan
	booster_body = restored_booster
	booster_separated = saved_booster_separated
	catch_towers = restored_towers
	flight_environment = restored_environment
	landing_guidance = LandingGuidanceModel.new()
	orbital_guidance = OrbitalGuidanceModel.new()
	booster_recovery = BoosterRecoveryModel.new()
	entry_guidance = EntryGuidanceModel.new()
	selected_booster_tower_id = restored_booster_tower_id
	selected_ship_tower_id = restored_ship_tower_id
	set_booster_catch_tower(selected_booster_tower_id)
	set_ship_catch_tower(selected_ship_tower_id)
	booster_caught = saved_booster_caught
	ship_caught = saved_ship_caught
	selected_rocket_id = str(data.get("selected_rocket_id", "base.starship_super_heavy"))
	selected_launchpad_id = str(data.get("selected_launchpad_id", "base.starbase_pad_2"))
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
	current_step_index = clampi(saved_step_index, 0, flight_plan.steps.size())
	plan_running = saved_plan_running and not saved_manual_override
	plan_error = str(data.get("plan_error", ""))
	if saved_plan_running and saved_manual_override:
		plan_error = "Saved flight plan was stopped because manual override was active"
	manual_override = saved_manual_override
	booster_manual_override = bool(data.get("booster_manual_override", false))
	autopilot.mode = clampi(int(data.get("autopilot_mode", 0)), 0, AutopilotModel.Mode.size() - 1)
	autopilot.target_altitude_m = maxf(0.0, float(data.get("autopilot_target_altitude_m", 100000.0)))
	autopilot.integral_error = clampf(float(data.get("autopilot_integral_error", 0.0)), -0.8, 0.8)
	autopilot.previous_error = clampf(float(data.get("autopilot_previous_error", 0.0)), -2.0, 2.0)
	autopilot.previous_throttle = clampf(float(data.get("autopilot_previous_throttle", 0.0)), 0.0, 1.0)
	autopilot.last_guidance_mode = AutopilotModel.Mode.keys()[autopilot.mode]
	orbital_guidance.target_altitude_m = maxf(0.0, float(data.get("orbital_target_altitude_m", 200000.0)))
	entry_guidance.phase = clampi(int(data.get("entry_guidance_phase", 0)), 0, EntryGuidanceModel.Phase.size() - 1)
	booster_recovery.phase = clampi(int(data.get("booster_recovery_phase", 0)), 0, BoosterRecoveryModel.Phase.size() - 1)
	booster_recovery.target_downrange_m = float(data.get("booster_recovery_target_downrange_m", booster_recovery.target_downrange_m))
	landing_guidance.last_velocity_error = float(data.get("landing_last_velocity_error", 0.0))
	landing_guidance_active = bool(data.get("landing_guidance_active", false))
	orbital_guidance_active = bool(data.get("orbital_guidance_active", false))
	booster_recovery_active = saved_booster_recovery_active
	booster_catch_ready = bool(data.get("booster_catch_ready", false))
	entry_guidance_active = bool(data.get("entry_guidance_active", false))
	if manual_override:
		landing_guidance_active = false
		orbital_guidance_active = false
		entry_guidance_active = false
		autopilot.disengage()
	if not has_feature("base.feature.autopilot"):
		autopilot.disengage()
	if not has_feature("base.feature.ship_entry"):
		entry_guidance_active = false
	if not has_feature("base.feature.ship_landing"):
		landing_guidance_active = false
	if not has_feature("base.feature.orbital_guidance"):
		orbital_guidance_active = false
	if not has_feature("base.feature.booster_recovery"):
		booster_recovery_active = false
	if plan_running and (not has_feature("base.feature.flight_plan") or not has_feature("base.feature.autopilot")):
		plan_running = false
		plan_error = "Saved flight plan is not supported by the restored mission loadout"
	if plan_running:
		for plan_step in flight_plan.steps:
			if not bool(plan_step.get("enabled", true)):
				continue
			var required_feature := _required_feature_for_action(str(plan_step.get("action", "")))
			if not required_feature.is_empty() and not has_feature(required_feature):
				plan_running = false
				plan_error = "Saved flight plan requires disabled feature %s" % required_feature
				break
	if entry_guidance_active:
		landing_guidance_active = false
		orbital_guidance_active = false
		autopilot.disengage()
	elif orbital_guidance_active:
		landing_guidance_active = false
		autopilot.disengage()
	elif landing_guidance_active:
		autopilot.disengage()
	if ship_caught:
		vehicle.flight_phase = "CAUGHT"
		plan_running = false
		entry_guidance_active = false
		landing_guidance_active = false
		orbital_guidance_active = false
		autopilot.disengage()
		var captured_stage = stack.active_stage()
		if captured_stage != null:
			captured_stage.engines_ignited = false
			captured_stage.throttle = 0.0
		vehicle.powered = false
		vehicle.last_throttle_command = 0.0
		vehicle.last_gimbal_command_rad = 0.0
		vehicle.velocity_m_s = Vector2.ZERO
		vehicle.acceleration_m_s2 = Vector2.ZERO
		vehicle.angular_velocity_rad_s = 0.0
		vehicle.angular_acceleration_rad_s2 = 0.0
		vehicle.axial_roll_rate_rad_s = 0.0
	if booster_caught:
		booster_body.flight_phase = "CAUGHT"
		booster_recovery_active = false
		booster_manual_override = false
		booster_catch_ready = true
		booster_body.powered = false
		booster_body.last_throttle_command = 0.0
		booster_body.velocity_m_s = Vector2.ZERO
		booster_body.acceleration_m_s2 = Vector2.ZERO
		booster_body.angular_velocity_rad_s = 0.0
		booster_body.angular_acceleration_rad_s2 = 0.0
		booster_body.axial_roll_rate_rad_s = 0.0
	var active = stack.active_stage()
	if not ship_caught and active != null:
		if not active.engines_ignited or active.propellant_mass_kg <= 0.0001 or active.active_engine_count() <= 0:
			active.engines_ignited = false
			active.throttle = 0.0
			vehicle.powered = false
			vehicle.last_throttle_command = 0.0
		else:
			vehicle.powered = true
			vehicle.last_throttle_command = active.throttle
		vehicle.last_gimbal_command_rad = active.gimbal_angle_rad()
		vehicle.thrust_vacuum_n = active.available_thrust_n()
		vehicle.specific_impulse_s = maxf(1.0, active.specific_impulse_s)
	telemetry_history.clear()
	var history: Array = history_data
	var history_start := maxi(0, history.size() - max_history_samples)
	for sample in history.slice(history_start):
		if sample is Dictionary:
			telemetry_history.append(sample.duplicate(true))
	flight_recorder.begin_session("flight-load-%d" % Time.get_ticks_usec(), selected_mission_profile_id)
	flight_recorder.mark_event("FLIGHT_SNAPSHOT_LOADED", vehicle.simulation_time_s, {"rocket_id": selected_rocket_id, "launchpad_id": selected_launchpad_id})
	last_recorded_stack_event_index = stack.events.size()
	return true
