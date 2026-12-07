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
var aerodynamic_surfaces: Array[Dictionary] = []
var last_aerodynamic_result: Dictionary = {}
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
		var start_rate := float(item.get("start_spool_rate_per_s",0.0))
		var shutdown_rate := float(item.get("shutdown_spool_rate_per_s",start_rate))
		if engine_id.is_empty() or seen_ids.has(engine_id) or not is_finite(thrust) or thrust <= 0.0:
			return false
		if not is_finite(isp) or isp <= 0.0 or not position.is_finite():
			return false
		if not is_finite(start_rate) or start_rate < 0.0 or not is_finite(shutdown_rate) or shutdown_rate < 0.0:
			return false
		seen_ids[engine_id] = true
		validated_engines.append({
			"id": engine_id,
			"max_thrust_n": thrust,
			"specific_impulse_s": isp,
			"position_m": position,
			"running": false,
			"target_running": false,
			"spool_fraction": 0.0,
			"start_spool_rate_per_s": start_rate,
			"shutdown_spool_rate_per_s": shutdown_rate,
			"failed": false,
			"failure_reason": ""
		})

	var validated_surfaces: Array[Dictionary] = []
	var surface_ids: Dictionary = {}
	var requested_surfaces: Variant = configuration.get("aerodynamic_surfaces", [])
	if not requested_surfaces is Array:
		return false
	for item in requested_surfaces:
		if not item is Dictionary:
			return false
		var surface_id := str(item.get("id", "")).strip_edges()
		var area := float(item.get("area_m2", 0.0))
		var drag_coefficient := float(item.get("drag_coefficient", 0.0))
		var lift_slope := float(item.get("lift_coefficient_per_rad", 0.0))
		var control_limit := float(item.get("control_limit_rad", 0.0))
		var actuator_rate := float(item.get("actuator_rate_rad_s",0.0))
		var position := _vector_from_value(item.get("position_m", Vector3.ZERO))
		var normal := _vector_from_value(item.get("normal_local", Vector3.RIGHT))
		if surface_id.is_empty() or surface_ids.has(surface_id):
			return false
		if not is_finite(area) or area <= 0.0 or not is_finite(drag_coefficient) or drag_coefficient < 0.0:
			return false
		if not is_finite(lift_slope) or lift_slope < 0.0 or not is_finite(control_limit) or control_limit <= 0.0:
			return false
		if not is_finite(actuator_rate) or actuator_rate < 0.0:
			return false
		if not position.is_finite() or not normal.is_finite() or normal.length_squared() < 0.000001:
			return false
		surface_ids[surface_id] = true
		validated_surfaces.append({
			"id": surface_id,
			"area_m2": area,
			"drag_coefficient": drag_coefficient,
			"lift_coefficient_per_rad": lift_slope,
			"control_limit_rad": control_limit,
			"actuator_rate_rad_s": actuator_rate,
			"position_m": position,
			"normal_local": normal.normalized(),
			"command_rad": 0.0,
			"target_command_rad": 0.0
		})

	configuration_id = requested_id
	vehicle_id = str(configuration.get("vehicle_id", "super_heavy_001"))
	dry_mass_kg = requested_dry_mass
	propellant_capacity_kg = requested_propellant
	propellant_remaining_kg = requested_propellant
	engine_states = validated_engines
	aerodynamic_surfaces = validated_surfaces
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
			if running and bool(engine_states[index].get("failed",false)):
				return false
			engine_states[index]["target_running"] = running
			return true
	return false


func set_engine_failed(engine_id: String, reason: String) -> bool:
	if not configured or reason.strip_edges().is_empty():
		return false
	for index in range(engine_states.size()):
		if str(engine_states[index]["id"]) == engine_id:
			engine_states[index]["failed"] = true
			engine_states[index]["failure_reason"] = reason.strip_edges()
			engine_states[index]["target_running"] = false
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
	for index in range(engine_states.size()):
		var engine: Dictionary = engine_states[index]
		var current_spool := clampf(float(engine.get("spool_fraction",0.0)),0.0,1.0)
		var target_spool := 1.0 if bool(engine.get("target_running",false)) and not bool(engine.get("failed",false)) else 0.0
		var spool_rate := float(engine.get("start_spool_rate_per_s",0.0)) if target_spool > current_spool else float(engine.get("shutdown_spool_rate_per_s",0.0))
		var next_spool: float
		var average_spool: float
		if spool_rate <= 0.0:
			next_spool = target_spool
			average_spool = target_spool
		else:
			next_spool = move_toward(current_spool,target_spool,spool_rate*delta_s)
			average_spool = (current_spool + next_spool) * 0.5
		engine["spool_fraction"] = next_spool
		engine["running"] = next_spool > 0.0001
		engine_states[index] = engine
		var thrust := float(engine["max_thrust_n"]) * throttle_command * average_spool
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
			engine_states[index]["target_running"] = false
			engine_states[index]["spool_fraction"] = 0.0
			active_count = 0

	var spool_fractions: Array[float] = []
	for engine in engine_states:
		spool_fractions.append(float(engine.get("spool_fraction",0.0)))
	last_propulsion_result = {
		"valid": true,
		"thrust_n": delivered_thrust,
		"propellant_flow_kg_s": delivered_flow,
		"propellant_consumed_kg": consumed,
		"propellant_remaining_kg": propellant_remaining_kg,
		"mass_kg": mass,
		"active_engine_count": active_count,
		"engine_spool_fractions": spool_fractions,
		"fuel_limited": delivery_fraction < 1.0,
		"delivery_fraction": delivery_fraction
	}
	return last_propulsion_result.duplicate(true)


func set_aerodynamic_surface_command(surface_id: String, command_rad: float) -> bool:
	if not is_finite(command_rad) or flight_phase in ["SECURED", "FAILED"]:
		return false
	for index in range(aerodynamic_surfaces.size()):
		if str(aerodynamic_surfaces[index]["id"]) == surface_id:
			aerodynamic_surfaces[index]["target_command_rad"] = clampf(command_rad, -float(aerodynamic_surfaces[index]["control_limit_rad"]), float(aerodynamic_surfaces[index]["control_limit_rad"]))
			return true
	return false


# Coefficient-based grid-fin / aerodynamic-surface model.
# Relative airflow is vehicle velocity minus local wind; coefficients and geometry are configuration inputs.
func simulate_aerodynamic_step(relative_air_velocity_world: Vector3, density_kg_m3: float, apply_to_body: bool = true, delta_s: float = 0.016666667) -> Dictionary:
	if not configured or not relative_air_velocity_world.is_finite() or not is_finite(density_kg_m3) or density_kg_m3 < 0.0 or not is_finite(delta_s) or delta_s <= 0.0:
		return {"valid": false, "reason": "invalid_aerodynamic_inputs"}
	var speed := relative_air_velocity_world.length()
	var dynamic_pressure := 0.5 * density_kg_m3 * speed * speed
	var total_force := Vector3.ZERO
	var total_torque := Vector3.ZERO
	var surface_results: Array[Dictionary] = []
	if speed > 0.0001 and dynamic_pressure > 0.0:
		var flow_direction := relative_air_velocity_world / speed
		for index in range(aerodynamic_surfaces.size()):
			var surface: Dictionary = aerodynamic_surfaces[index]
			var current_command := float(surface.get("command_rad",0.0))
			var target_command := float(surface.get("target_command_rad",current_command))
			var actuator_rate := float(surface.get("actuator_rate_rad_s",0.0))
			var next_command := target_command if actuator_rate <= 0.0 else move_toward(current_command,target_command,actuator_rate*delta_s)
			var average_command := target_command if actuator_rate <= 0.0 else (current_command + next_command) * 0.5
			surface["command_rad"] = next_command
			aerodynamic_surfaces[index] = surface
			var area := float(surface["area_m2"])
			var drag := dynamic_pressure * area * float(surface["drag_coefficient"])
			var command := average_command
			var lift_coefficient := float(surface["lift_coefficient_per_rad"]) * command
			var normal_local: Vector3 = surface["normal_local"]
			var normal_world := (global_basis * normal_local).normalized()
			var lift_direction := normal_world - flow_direction * normal_world.dot(flow_direction)
			var lift_force := Vector3.ZERO
			if lift_direction.length_squared() > 0.000001:
				lift_force = lift_direction.normalized() * dynamic_pressure * area * lift_coefficient
			var drag_force := -flow_direction * drag
			var force := drag_force + lift_force
			var local_position: Vector3 = surface["position_m"]
			var lever_arm: Vector3 = global_basis * local_position
			var torque := lever_arm.cross(force)
			total_force += force
			total_torque += torque
			surface_results.append({
				"id": surface["id"],
				"dynamic_pressure_pa": dynamic_pressure,
				"drag_force_n": drag_force,
				"lift_force_n": lift_force,
				"net_force_n": force,
				"torque_nm": torque,
				"command_rad": next_command,
				"target_command_rad": target_command,
				"average_command_rad": average_command
			})
			if apply_to_body and force.length_squared() > 0.0:
				apply_force(force, lever_arm)
	last_aerodynamic_result = {
		"valid": true,
		"dynamic_pressure_pa": dynamic_pressure,
		"relative_air_speed_m_s": speed,
		"total_force_n": total_force,
		"total_torque_nm": total_torque,
		"surfaces": surface_results
	}
	return last_aerodynamic_result.duplicate(true)


func get_persistent_state() -> Dictionary:
	var saved_engines: Array[Dictionary] = []
	for engine in engine_states:
		var saved_engine := engine.duplicate(true)
		var engine_position: Vector3 = engine["position_m"]
		saved_engine["position_m"] = [engine_position.x, engine_position.y, engine_position.z]
		saved_engines.append(saved_engine)
	var saved_surfaces: Array[Dictionary] = []
	for surface in aerodynamic_surfaces:
		var saved_surface := surface.duplicate(true)
		var surface_position: Vector3 = surface["position_m"]
		var surface_normal: Vector3 = surface["normal_local"]
		saved_surface["position_m"] = [surface_position.x, surface_position.y, surface_position.z]
		saved_surface["normal_local"] = [surface_normal.x, surface_normal.y, surface_normal.z]
		saved_surfaces.append(saved_surface)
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
		"engine_states": saved_engines,
		"aerodynamic_surfaces": saved_surfaces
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
		saved_by_id[str(item.get("id", ""))] = item
	for index in range(engine_states.size()):
		var engine_id := str(engine_states[index]["id"])
		if not saved_by_id.has(engine_id):
			return false
		var saved_engine: Dictionary = saved_by_id[engine_id]
		var spool := float(saved_engine.get("spool_fraction",1.0 if bool(saved_engine.get("running",false)) else 0.0))
		if not is_finite(spool) or spool < 0.0 or spool > 1.0:
			return false
		engine_states[index]["spool_fraction"] = spool
		engine_states[index]["running"] = spool > 0.0001
		engine_states[index]["target_running"] = bool(saved_engine.get("target_running",saved_engine.get("running",false)))
		engine_states[index]["failed"] = bool(saved_engine.get("failed",false))
		engine_states[index]["failure_reason"] = str(saved_engine.get("failure_reason",""))
		if bool(engine_states[index]["failed"]):
			engine_states[index]["target_running"] = false
	var saved_surfaces: Variant = state.get("aerodynamic_surfaces", [])
	if not saved_surfaces is Array or saved_surfaces.size() != aerodynamic_surfaces.size():
		return false
	var saved_commands: Dictionary = {}
	for item in saved_surfaces:
		if not item is Dictionary:
			return false
		saved_commands[str(item.get("id", ""))] = item
	for index in range(aerodynamic_surfaces.size()):
		var surface_id := str(aerodynamic_surfaces[index]["id"])
		if not saved_commands.has(surface_id):
			return false
		var saved_surface: Dictionary = saved_commands[surface_id]
		var current_command := float(saved_surface.get("command_rad",0.0))
		var target_command := float(saved_surface.get("target_command_rad",current_command))
		if not is_finite(current_command) or not is_finite(target_command):
			return false
		var limit := float(aerodynamic_surfaces[index]["control_limit_rad"])
		aerodynamic_surfaces[index]["command_rad"] = clampf(current_command,-limit,limit)
		aerodynamic_surfaces[index]["target_command_rad"] = clampf(target_command,-limit,limit)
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
