extends RigidBody3D
class_name SuperHeavyVehicle

const STANDARD_GRAVITY_M_S2: float = 9.80665
const VALID_PHASES: Array[String] = ["PAD", "ASCENT", "STAGING", "BOOSTBACK", "ENTRY", "LANDING", "SECURED", "FAILED"]

var vehicle_id: String = "super_heavy_001"
var configuration_id: String = ""
var dry_mass_kg: float = 0.0
var propellant_capacity_kg: float = 0.0
var propellant_remaining_kg: float = 0.0
var throttle_command: float = 0.0
var control_mode: String = "AUTOPILOT"
var flight_phase: String = "PAD"
var configured: bool = false
var engine_states: Array[Dictionary] = []
var last_propulsion_result: Dictionary = {}
var mission_id: String = ""
var recovery_target_id: String = ""


func configure(configuration: Dictionary) -> bool:
	var requested_id := str(configuration.get("id", "")).strip_edges()
	var requested_dry_mass := float(configuration.get("dry_mass_kg", 0.0))
	var requested_propellant := float(configuration.get("propellant_capacity_kg", 0.0))
	var requested_engines: Variant = configuration.get("engines", [])
	if requested_id.is_empty() or not is_finite(requested_dry_mass) or requested_dry_mass <= 0.0:
		return false
	if not is_finite(requested_propellant) or requested_propellant <= 0.0 or not requested_engines is Array or requested_engines.is_empty():
		return false

	var validated_engines: Array[Dictionary] = []
	var seen_ids: Dictionary = {}
	for item in requested_engines:
		if not item is Dictionary:
			return false
		var engine_id := str(item.get("id", "")).strip_edges()
		var thrust := float(item.get("max_thrust_n", 0.0))
		var isp := float(item.get("specific_impulse_s", 0.0))
		var position := _vector_from_value(item.get("position_m", Vector3.ZERO))
		if engine_id.is_empty() or seen_ids.has(engine_id) or not is_finite(thrust) or thrust <= 0.0:
			return false
		if not is_finite(isp) or isp <= 0.0 or not position.is_finite():
			return false
		seen_ids[engine_id] = true
		validated_engines.append({
			"id": engine_id,
			"max_thrust_n": thrust,
			"specific_impulse_s": isp,
			"position_m": position,
			"running": false
		})

	configuration_id = requested_id
	vehicle_id = str(configuration.get("vehicle_id", "super_heavy_001"))
	dry_mass_kg = requested_dry_mass
	propellant_capacity_kg = requested_propellant
	propellant_remaining_kg = requested_propellant
	engine_states = validated_engines
	mission_id = str(configuration.get("mission_id", ""))
	recovery_target_id = str(configuration.get("recovery_target_id", ""))
	mass = dry_mass_kg + propellant_remaining_kg
	flight_phase = "PAD"
	throttle_command = 0.0
	configured = true
	return true


func set_throttle(value: float) -> void:
	throttle_command = clampf(value, 0.0, 1.0)


func set_control_mode(mode: String) -> bool:
	if mode not in ["MANUAL", "AUTOPILOT"]:
		return false
	control_mode = mode
	return true


func set_engine_running(engine_id: String, running: bool) -> bool:
	if not configured or flight_phase in ["SECURED", "FAILED"] or (running and propellant_remaining_kg <= 0.0):
		return false
	for index in range(engine_states.size()):
		if str(engine_states[index]["id"]) == engine_id:
			engine_states[index]["running"] = running
			return true
	return false


func set_flight_phase(next_phase: String) -> bool:
	if next_phase not in VALID_PHASES:
		return false
	var allowed: Dictionary = {
		"PAD": ["ASCENT", "FAILED"],
		"ASCENT": ["STAGING", "BOOSTBACK", "FAILED"],
		"STAGING": ["BOOSTBACK", "ENTRY", "FAILED"],
		"BOOSTBACK": ["ENTRY", "LANDING", "FAILED"],
		"ENTRY": ["LANDING", "FAILED"],
		"LANDING": ["SECURED", "FAILED"],
		"SECURED": [],
		"FAILED": []
	}
	if not allowed.get(flight_phase, []).has(next_phase):
		return false
	flight_phase = next_phase
	return true


# Deterministic propulsion step shared by live physics and headless regression tests.
# Engine performance is supplied by the selected configuration; no universal Raptor values are assumed.
func simulate_propulsion_step(delta_s: float, apply_to_body: bool = true) -> Dictionary:
	if not configured or not is_finite(delta_s) or delta_s <= 0.0:
		return {"valid": false, "reason": "invalid_configuration_or_delta"}
	var requested_flow := 0.0
	var requested_thrust := 0.0
	var active_count := 0
	var active_engines: Array[Dictionary] = []
	for engine in engine_states:
		if not bool(engine.get("running", false)):
			continue
		var thrust := float(engine["max_thrust_n"]) * throttle_command
		if thrust <= 0.0:
			continue
		var flow := thrust / (float(engine["specific_impulse_s"]) * STANDARD_GRAVITY_M_S2)
		requested_flow += flow
		requested_thrust += thrust
		active_count += 1
		active_engines.append({"position_m": engine["position_m"], "thrust_n": thrust})

	var requested_mass := requested_flow * delta_s
	var delivery_fraction := 1.0
	if requested_mass > propellant_remaining_kg and requested_mass > 0.0:
		delivery_fraction = propellant_remaining_kg / requested_mass
	var consumed := minf(requested_mass, propellant_remaining_kg)
	var delivered_thrust := requested_thrust * delivery_fraction
	var delivered_flow := requested_flow * delivery_fraction
	propellant_remaining_kg = maxf(propellant_remaining_kg - consumed, 0.0)
	mass = dry_mass_kg + propellant_remaining_kg

	if apply_to_body and delivered_thrust > 0.0:
		for engine in active_engines:
			var engine_thrust := float(engine["thrust_n"]) * delivery_fraction
			var local_position: Vector3 = engine["position_m"]
			apply_force(global_basis * Vector3.UP * engine_thrust, global_basis * local_position)

	if propellant_remaining_kg <= 0.0:
		for index in range(engine_states.size()):
			engine_states[index]["running"] = false
			active_count = 0

	last_propulsion_result = {
		"valid": true,
		"thrust_n": delivered_thrust,
		"propellant_flow_kg_s": delivered_flow,
		"propellant_consumed_kg": consumed,
		"propellant_remaining_kg": propellant_remaining_kg,
		"mass_kg": mass,
		"active_engine_count": active_count,
		"fuel_limited": delivery_fraction < 1.0,
		"delivery_fraction": delivery_fraction
	}
	return last_propulsion_result.duplicate(true)


func get_persistent_state() -> Dictionary:
	return {
		"vehicle_id": vehicle_id,
		"configuration_id": configuration_id,
		"mission_id": mission_id,
		"recovery_target_id": recovery_target_id,
		"position_m": [global_position.x, global_position.y, global_position.z],
		"rotation_rad": [global_rotation.x, global_rotation.y, global_rotation.z],
		"linear_velocity_m_s": [linear_velocity.x, linear_velocity.y, linear_velocity.z],
		"angular_velocity_rad_s": [angular_velocity.x, angular_velocity.y, angular_velocity.z],
		"dry_mass_kg": dry_mass_kg,
		"propellant_capacity_kg": propellant_capacity_kg,
		"propellant_remaining_kg": propellant_remaining_kg,
		"throttle_command": throttle_command,
		"control_mode": control_mode,
		"flight_phase": flight_phase,
		"engine_states": engine_states.duplicate(true)
	}


func apply_persistent_state(state: Dictionary) -> bool:
	if not configured or str(state.get("configuration_id", "")) != configuration_id:
		return false
	var remaining := float(state.get("propellant_remaining_kg", -1.0))
	if not is_finite(remaining) or remaining < 0.0 or remaining > propellant_capacity_kg:
		return false
	var saved_engines: Variant = state.get("engine_states", [])
	if not saved_engines is Array or saved_engines.size() != engine_states.size():
		return false
	var saved_by_id: Dictionary = {}
	for item in saved_engines:
		if not item is Dictionary:
			return false
		saved_by_id[str(item.get("id", ""))] = bool(item.get("running", false))
	for index in range(engine_states.size()):
		var engine_id := str(engine_states[index]["id"])
		if not saved_by_id.has(engine_id):
			return false
		engine_states[index]["running"] = bool(saved_by_id[engine_id])
	propellant_remaining_kg = remaining
	mass = dry_mass_kg + propellant_remaining_kg
	throttle_command = clampf(float(state.get("throttle_command", 0.0)), 0.0, 1.0)
	control_mode = str(state.get("control_mode", "AUTOPILOT"))
	if control_mode not in ["MANUAL", "AUTOPILOT"]:
		return false
	var phase := str(state.get("flight_phase", "PAD"))
	if phase not in VALID_PHASES:
		return false
	flight_phase = phase
	mission_id = str(state.get("mission_id", ""))
	recovery_target_id = str(state.get("recovery_target_id", ""))
	_apply_vector_state(state, "position_m", "global_position")
	_apply_vector_state(state, "linear_velocity_m_s", "linear_velocity")
	_apply_vector_state(state, "angular_velocity_rad_s", "angular_velocity")
	var rotation_data: Variant = state.get("rotation_rad", [])
	if rotation_data is Array and rotation_data.size() >= 3:
		global_rotation = Vector3(float(rotation_data[0]), float(rotation_data[1]), float(rotation_data[2]))
	return true


func _apply_vector_state(state: Dictionary, key: String, property_name: String) -> void:
	var values: Variant = state.get(key, [])
	if not values is Array or values.size() < 3:
		return
	var vector := Vector3(float(values[0]), float(values[1]), float(values[2]))
	if not vector.is_finite():
		return
	if property_name == "global_position":
		global_position = vector
	elif property_name == "linear_velocity":
		linear_velocity = vector
	elif property_name == "angular_velocity":
		angular_velocity = vector


func _vector_from_value(value: Variant) -> Vector3:
	if value is Vector3:
		return value
	if value is Array and value.size() >= 3:
		return Vector3(float(value[0]), float(value[1]), float(value[2]))
	return Vector3.ZERO


func _physics_process(delta: float) -> void:
	if configured and flight_phase not in ["SECURED", "FAILED"]:
		simulate_propulsion_step(delta, true)
