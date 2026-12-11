class_name FlightPlan
extends RefCounted
## Versioned, editable sequence of flight objectives. No execution logic lives here.

const SCHEMA_VERSION := 1
const MAX_STEPS := 64
const SUPPORTED_ACTIONS := [
	"AUTOPILOT_VERTICAL",
	"AUTOPILOT_GRAVITY_TURN",
	"AUTOPILOT_TARGET_ALTITUDE",
	"IGNITE_ACTIVE_STAGE",
	"SHUTDOWN_ACTIVE_STAGE",
	"RESTART_ACTIVE_STAGE",
	"COAST",
	"ARM_HOT_STAGING",
	"STAGE_SEPARATION",
	"ORBITAL_INSERTION",
	"ENTRY_SEQUENCE",
	"BOOSTER_RECOVERY",
	"BOOSTER_RECOVERY_START",
	"LANDING_BURN",
	"LANDING_GUIDANCE_OFF",
	"CUTOFF"
]
var plan_id := "starship_launch_orbit_return"
var display_name := "Starship launch, orbit and return"
var steps: Array[Dictionary] = []

func _init() -> void:
	if steps.is_empty():
		steps = [
			{"id": "liftoff", "phase": "ASCENT", "action": "AUTOPILOT_VERTICAL", "target_altitude_m": 1500.0, "enabled": true},
			{"id": "gravity_turn", "phase": "ASCENT", "action": "AUTOPILOT_GRAVITY_TURN", "target_altitude_m": 68000.0, "enabled": true},
			{"id": "upper_stage_preignition", "phase": "STAGING", "action": "ARM_HOT_STAGING", "enabled": true},
			{"id": "stage_separation", "phase": "STAGING", "action": "STAGE_SEPARATION", "separation_impulse_m_s": 2.0, "enabled": true},
			{"id": "booster_return_start", "phase": "RECOVERY", "action": "BOOSTER_RECOVERY_START", "target_downrange_m": 0.0, "enabled": true},
			{"id": "orbit_insert", "phase": "ORBITAL", "action": "ORBITAL_INSERTION", "target_altitude_m": 200000.0, "enabled": true},
			{"id": "ship_return", "phase": "ENTRY", "action": "ENTRY_SEQUENCE", "enabled": true},
			{"id": "booster_catch", "phase": "RECOVERY", "action": "BOOSTER_RECOVERY", "target_downrange_m": 0.0, "enabled": true},
			{"id": "engine_cutoff", "phase": "LANDING", "action": "CUTOFF", "enabled": true}
		]


func configure_saturn_v_earth_orbit_test() -> void:
	plan_id = "saturn.saturn_v_earth_orbit_test"
	display_name = "Saturn V — staged ascent and Earth orbit insertion"
	steps = [
		{"id": "sic_ignition", "phase": "PRELAUNCH", "action": "IGNITE_ACTIVE_STAGE", "throttle": 1.0, "enabled": true},
		{"id": "vertical_ascent", "phase": "S_IC_ASCENT", "action": "AUTOPILOT_VERTICAL", "target_altitude_m": 1500.0, "enabled": true},
		{"id": "s_ic_gravity_turn", "phase": "S_IC_ASCENT", "action": "AUTOPILOT_GRAVITY_TURN", "target_altitude_m": 69094.0, "target_horizontal_speed_m_s": 2784.0, "minimum_duration_s": 129.5, "target_pitch_rad": 1.4835, "gravity_turn_exponent": 1.0, "enabled": true},
		{"id": "s_ic_separation", "phase": "S_IC_SEPARATION", "action": "STAGE_SEPARATION", "separation_impulse_m_s": 2.0, "enabled": true},
		{"id": "s_ii_ignition", "phase": "S_II_ASCENT", "action": "IGNITE_ACTIVE_STAGE", "throttle": 1.0, "enabled": true},
		{"id": "s_ii_ascent", "phase": "S_II_ASCENT", "action": "ORBITAL_INSERTION", "target_altitude_m": 174161.0, "target_horizontal_speed_m_s": 6980.0, "prograde_transfer": false, "velocity_gain": 0.035, "altitude_gain": 0.0005, "vertical_velocity_gain": 0.08, "enabled": true},
		{"id": "s_ii_separation", "phase": "S_II_SEPARATION", "action": "STAGE_SEPARATION", "separation_impulse_m_s": 2.0, "enabled": true},
		{"id": "s_ivb_ignition", "phase": "S_IVB_INSERTION", "action": "IGNITE_ACTIVE_STAGE", "throttle": 1.0, "enabled": true},
		{"id": "orbital_insertion", "phase": "S_IVB_INSERTION", "action": "ORBITAL_INSERTION", "target_altitude_m": 185000.0, "enabled": true},
		{"id": "s_ivb_cutoff", "phase": "ORBITAL", "action": "CUTOFF", "enabled": true}
	]


func configure_saturn_v_apollo16_lunar_mission() -> void:
	plan_id = "saturn.apollo16_lunar_mission"
	display_name = "Apollo 16 — Saturn V launch, parking orbit and translunar injection"
	steps = [
		{"id": "sic_ignition", "phase": "PRELAUNCH", "action": "IGNITE_ACTIVE_STAGE", "throttle": 1.0, "enabled": true},
		{"id": "vertical_ascent", "phase": "S_IC_ASCENT", "action": "AUTOPILOT_VERTICAL", "target_altitude_m": 1500.0, "enabled": true},
		{"id": "s_ic_gravity_turn", "phase": "S_IC_ASCENT", "action": "AUTOPILOT_GRAVITY_TURN", "target_altitude_m": 69094.0, "target_horizontal_speed_m_s": 2784.0, "minimum_duration_s": 129.5, "target_pitch_rad": 1.4835, "gravity_turn_exponent": 0.5, "engine_cutoff_events": [
			{"event_id": "apollo16.s_ic.center_engine_cutoff", "source_id": "nasa_apollo16_timeline", "mission_elapsed_s": 137.85, "stage_id": "stage.saturn_v.s_ic", "engine_indices": [0]},
			{"event_id": "apollo16.s_ic.outboard_engine_cutoff", "source_id": "nasa_apollo16_timeline", "mission_elapsed_s": 161.78, "stage_id": "stage.saturn_v.s_ic", "engine_indices": [1, 2, 3, 4]}
		], "enabled": true},
		{"id": "s_ic_separation", "phase": "S_IC_SEPARATION", "action": "STAGE_SEPARATION", "separation_impulse_m_s": 2.0, "not_before_mission_elapsed_s": 163.5, "enabled": true},
		{"id": "s_ii_ignition", "phase": "S_II_ASCENT", "action": "IGNITE_ACTIVE_STAGE", "throttle": 1.0, "not_before_mission_elapsed_s": 165.2, "enabled": true},
		{"id": "s_ii_ascent", "phase": "S_II_ASCENT", "action": "ORBITAL_INSERTION", "target_altitude_m": 174161.0, "target_horizontal_speed_m_s": 6980.0, "prograde_transfer": false, "velocity_gain": 0.035, "altitude_gain": 0.02, "vertical_velocity_gain": 0.08, "engine_cutoff_events": [
			{"event_id": "apollo16.s_ii.center_engine_cutoff", "source_id": "nasa_apollo16_timeline", "mission_elapsed_s": 461.77, "stage_id": "stage.saturn_v.s_ii", "engine_indices": [0]},
			{"event_id": "apollo16.s_ii.outboard_engine_cutoff", "source_id": "nasa_apollo16_timeline", "mission_elapsed_s": 559.54, "stage_id": "stage.saturn_v.s_ii", "engine_indices": [1, 2, 3, 4]}
		], "enabled": true},
		{"id": "s_ii_separation", "phase": "S_II_SEPARATION", "action": "STAGE_SEPARATION", "separation_impulse_m_s": 2.0, "not_before_mission_elapsed_s": 560.5, "enabled": true},
		{"id": "s_ivb_first_ignition", "phase": "S_IVB_INSERTION", "action": "IGNITE_ACTIVE_STAGE", "throttle": 1.0, "not_before_mission_elapsed_s": 563.6, "enabled": true},
		{"id": "parking_orbit_insertion", "phase": "PARKING_ORBIT", "action": "ORBITAL_INSERTION", "target_altitude_m": 172914.0, "velocity_tolerance_m_s": 2.0, "vertical_speed_tolerance_m_s": 2.0, "engine_cutoff_events": [
			{"event_id": "apollo16.s_ivb.first_burn_cutoff", "source_id": "nasa_apollo16_timeline", "mission_elapsed_s": 706.21, "stage_id": "stage.saturn_v.s_ivb", "engine_indices": [0]}
		], "enabled": true},
		{"id": "parking_orbit_event_coast", "phase": "PARKING_ORBIT", "action": "COAST", "duration_s": 10.0, "time_scale": 1.0, "enabled": true},
		{"id": "parking_orbit_coast", "phase": "PARKING_ORBIT_COAST", "action": "COAST", "duration_s": 8500.29, "time_scale": 200.0, "enabled": true},
		{"id": "s_ivb_tli_restart", "phase": "TRANS_LUNAR_INJECTION", "action": "RESTART_ACTIVE_STAGE", "throttle": 1.0, "not_before_mission_elapsed_s": 9216.5, "enabled": true},
		{"id": "trans_lunar_injection", "phase": "TRANS_LUNAR_INJECTION", "action": "ORBITAL_INSERTION", "target_altitude_m": 172914.0, "target_horizontal_speed_m_s": 10840.0, "velocity_gain": 0.035, "altitude_gain": 0.000015, "vertical_velocity_gain": 0.08, "velocity_tolerance_m_s": 2.0, "engine_cutoff_events": [
			{"event_id": "apollo16.s_ivb.tli_cutoff", "source_id": "nasa_apollo16_timeline", "mission_elapsed_s": 9558.42, "stage_id": "stage.saturn_v.s_ivb", "engine_indices": [0]}
		], "enabled": true},
		{"id": "post_tli_coast_to_spacecraft_ejection", "phase": "POST_TLI_COAST", "action": "COAST", "duration_s": 4796.68, "time_scale": 200.0, "description": "Abstract the CSM transposition and docking sequence; hold to the published CSM/LM ejection event.", "enabled": true},
		{"id": "spacecraft_separation", "phase": "SPACECRAFT_SEPARATION", "action": "STAGE_SEPARATION", "separation_impulse_m_s": 1.0, "not_before_mission_elapsed_s": 14355.1, "enabled": true},
		{"id": "mission_complete", "phase": "MISSION_COMPLETE", "action": "CUTOFF", "enabled": true}
	]


func add_step(step: Dictionary) -> bool:
	if steps.size() >= MAX_STEPS or not _valid_step(step):
		return false
	var new_id := str(step.get("id", ""))
	for existing in steps:
		if str(existing.get("id", "")) == new_id:
			return false
	steps.append(step.duplicate(true))
	return true

func update_step(index: int, changes: Dictionary) -> bool:
	if index < 0 or index >= steps.size():
		return false
	var updated := steps[index].duplicate(true)
	for key in changes:
		updated[key] = changes[key]
	if not _valid_step(updated):
		return false
	var updated_id := str(updated.get("id", ""))
	for existing_index in range(steps.size()):
		if existing_index != index and str(steps[existing_index].get("id", "")) == updated_id:
			return false
	steps[index] = updated
	return true

func remove_step(index: int) -> bool:
	if index < 0 or index >= steps.size():
		return false
	steps.remove_at(index)
	return true

func to_dict() -> Dictionary:
	return {"schema_version": SCHEMA_VERSION, "plan_id": plan_id, "display_name": display_name, "steps": steps.duplicate(true)}

func to_json() -> String:
	return JSON.stringify(to_dict(), "\t")

func from_dict(data: Dictionary) -> bool:
	if int(data.get("schema_version", 0)) != SCHEMA_VERSION:
		return false
	var candidate_data: Variant = data.get("steps", [])
	if not candidate_data is Array or candidate_data.size() > MAX_STEPS:
		return false
	var candidate: Array = candidate_data
	var seen_ids: Array[String] = []
	var decoded_steps: Array[Dictionary] = []
	for item in candidate:
		if not item is Dictionary:
			return false
		var decoded: Dictionary = item.duplicate(true)
		_normalize_json_event_indices(decoded)
		if not _valid_step(decoded):
			return false
		var item_id := str(decoded.get("id", ""))
		if seen_ids.has(item_id):
			return false
		seen_ids.append(item_id)
		decoded_steps.append(decoded)
	plan_id = str(data.get("plan_id", "custom_plan"))
	display_name = str(data.get("display_name", "Custom flight plan"))
	steps = decoded_steps
	return true

func _normalize_json_event_indices(step: Dictionary) -> void:
	# Godot decodes JSON numbers as floats. Accept only exact nonnegative
	# integer representations; keep the strict validator for all other inputs.
	var events: Variant = step.get("engine_cutoff_events", [])
	if not events is Array:
		return
	for event in events:
		if not event is Dictionary:
			continue
		var indices: Variant = event.get("engine_indices", [])
		if not indices is Array:
			continue
		for index in range(indices.size()):
			var value: Variant = indices[index]
			if value is float and is_finite(value) and value >= 0.0 and value <= 9007199254740991.0 and floorf(value) == value:
				indices[index] = int(value)

func save_to_file(path: String) -> Error:
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		return FileAccess.get_open_error()
	file.store_string(to_json())
	return file.get_error()

func load_from_file(path: String) -> bool:
	if not FileAccess.file_exists(path):
		return false
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	return parsed is Dictionary and from_dict(parsed)

func _valid_step(step: Dictionary) -> bool:
	var cutoff_events: Variant = step.get("engine_cutoff_events", [])
	if not cutoff_events is Array or cutoff_events.size() > 16:
		return false
	var seen_cutoff_event_ids: Array[String] = []
	for cutoff_event in cutoff_events:
		if not cutoff_event is Dictionary:
			return false
		var cutoff_id := str(cutoff_event.get("event_id", ""))
		var cutoff_stage_id := str(cutoff_event.get("stage_id", ""))
		var cutoff_time := float(cutoff_event.get("mission_elapsed_s", -1.0))
		var cutoff_indices: Variant = cutoff_event.get("engine_indices", [])
		if cutoff_id.is_empty() or cutoff_stage_id.is_empty() or seen_cutoff_event_ids.has(cutoff_id):
			return false
		if not is_finite(cutoff_time) or cutoff_time < 0.0 or not cutoff_indices is Array or cutoff_indices.is_empty() or cutoff_indices.size() > 16:
			return false
		var seen_engine_indices: Array[int] = []
		for engine_index in cutoff_indices:
			if not (engine_index is int) or int(engine_index) < 0 or seen_engine_indices.has(int(engine_index)):
				return false
			seen_engine_indices.append(int(engine_index))
		seen_cutoff_event_ids.append(cutoff_id)
	var step_id := str(step.get("id", ""))
	var action := str(step.get("action", ""))
	var target_altitude := float(step.get("target_altitude_m", 0.0))
	if step_id.is_empty() or not SUPPORTED_ACTIONS.has(action):
		return false
	if not is_finite(target_altitude) or target_altitude < 0.0:
		return false
	if action == "ORBITAL_INSERTION" and (target_altitude < 80000.0 or target_altitude > 2000000.0):
		return false
	if step.has("not_before_mission_elapsed_s"):
		var not_before := float(step.get("not_before_mission_elapsed_s", -1.0))
		if not is_finite(not_before) or not_before < 0.0 or not_before > 20000.0:
			return false
	if step.has("throttle"):
		var throttle := float(step.get("throttle", 0.0))
		if not is_finite(throttle) or throttle < 0.0 or throttle > 1.0:
			return false
	if step.has("separation_impulse_m_s"):
		var impulse := float(step.get("separation_impulse_m_s", 0.0))
		if not is_finite(impulse) or impulse < 0.0:
			return false
	if step.has("target_downrange_m") and not is_finite(float(step.get("target_downrange_m", 0.0))):
		return false
	if step.has("duration_s") and (not is_finite(float(step.get("duration_s", 0.0))) or float(step.get("duration_s", 0.0)) < 0.0 or float(step.get("duration_s", 0.0)) > 20000.0):
		return false
	if step.has("time_scale") and (not is_finite(float(step.get("time_scale", 1.0))) or float(step.get("time_scale", 1.0)) < 1.0 or float(step.get("time_scale", 1.0)) > 200.0):
		return false
	if step.has("prograde_transfer") and typeof(step.get("prograde_transfer")) != TYPE_BOOL:
		return false
	if step.has("target_horizontal_speed_m_s"):
		var target_speed_value := float(step.get("target_horizontal_speed_m_s", 0.0))
		var is_prograde_transfer := str(step.get("action", "")) == "ORBITAL_INSERTION" and bool(step.get("prograde_transfer", target_speed_value > 0.0))
		var minimum_target_speed := 7000.0 if is_prograde_transfer else 0.0
		if not is_finite(target_speed_value) or target_speed_value < minimum_target_speed or target_speed_value > 12000.0:
			return false
	if step.has("minimum_duration_s"):
		var minimum_duration := float(step.get("minimum_duration_s", 0.0))
		if not is_finite(minimum_duration) or minimum_duration < 0.0 or minimum_duration > 2000.0:
			return false
	if step.has("target_pitch_rad"):
		var pitch_target := float(step.get("target_pitch_rad", 0.0))
		if not is_finite(pitch_target) or pitch_target < -PI or pitch_target > PI:
			return false
	if step.has("max_throttle"):
		var throttle_limit := float(step.get("max_throttle", 1.0))
		if not is_finite(throttle_limit) or throttle_limit < 0.0 or throttle_limit > 1.0:
			return false
	if step.has("gravity_turn_exponent"):
		var turn_exponent := float(step.get("gravity_turn_exponent", 1.0))
		if not is_finite(turn_exponent) or turn_exponent < 0.25 or turn_exponent > 4.0:
			return false
	# Packed Vector2 coordinates round limits to single precision. Keep the
	# same declared limits as ordinary scalar floats used by saved values.
	var guidance_ranges := {
		"entry_interface_altitude_m": [70000.0, 130000.0],
		"max_pitch_rate_rad_s": [0.01, 0.5],
		"flip_start_altitude_m": [1000.0, 10000.0],
		"landing_burn_altitude_m": [500.0, 5000.0],
		"target_bellyflop_aoa_rad": [deg_to_rad(20.0), deg_to_rad(80.0)],
		"flip_rate_limit_rad_s": [0.1, 3.0],
		"deorbit_speed_fraction": [0.8, 1.0],
		"target_vertical_speed_m_s": [-10.0, -0.1],
		"maximum_sink_speed_m_s": [5.0, 120.0],
		"braking_acceleration_m_s2": [2.0, 30.0],
		"proportional_gain": [0.05, 2.0],
		"derivative_gain": [0.0, 1.0],
		"horizontal_gain": [0.0, 0.5],
		"maximum_lateral_acceleration_m_s2": [0.5, 20.0],
		"velocity_gain": [0.001, 0.2],
		"altitude_gain": [0.000001, 0.02],
		"transfer_velocity_gain": [0.0001, 0.002],
		"vertical_velocity_gain": [0.01, 1.0],
		"velocity_tolerance_m_s": [1.0, 200.0],
		"vertical_speed_tolerance_m_s": [1.0, 100.0],
		"catch_altitude_m": [10.0, 100.0],
		"catch_radius_m": [1.0, 50.0],
		"catch_speed_m_s": [0.2, 5.0]
	}
	for guidance_key in guidance_ranges:
		if not step.has(guidance_key):
			continue
		var guidance_value := float(step[guidance_key])
		var guidance_range: Array = guidance_ranges[guidance_key]
		if not is_finite(guidance_value) or guidance_value < float(guidance_range[0]) or guidance_value > float(guidance_range[1]):
			return false
	return true
