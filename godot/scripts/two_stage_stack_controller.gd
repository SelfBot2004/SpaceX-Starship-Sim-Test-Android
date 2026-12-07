extends Node
class_name TwoStageStackController

signal stages_connected(ship: RigidBody3D, booster: SuperHeavyVehicle)
signal stages_separated(ship: RigidBody3D, booster: SuperHeavyVehicle, impulse_ns: float)

var ship_body: RigidBody3D
var booster_body: SuperHeavyVehicle
var interstage_joint: Generic6DOFJoint3D
var separation_complete: bool = false
var separation_event: Dictionary = {}
var ship_vehicle_id: String = ""
var stack_id: String = ""
var hot_staging_armed := false
var ship_ignition_registered := false
var shared_ascent_elapsed_s := 0.0
var last_shared_ascent_result: Dictionary = {}


# The engine solver advances the booster once; Godot integrates both rigid bodies
# and the locked interstage joint transfers thrust into the complete stack.
# Gravity remains native per-body physics and is never added by this controller.
func _physics_process(delta: float) -> void:
	if separation_complete or not is_instance_valid(ship_body) or not is_instance_valid(booster_body):
		return
	if not booster_body.stack_attached or booster_body.flight_phase != "ASCENT":
		return
	ship_body.sleeping = false
	booster_body.sleeping = false
	# The propulsion solver advances the booster engines/fuel once. For a
	# perfectly constrained stack, the resultant external thrust accelerates the
	# combined mass. Distribute that one impulse by rigid-body mass fraction so
	# both stages receive the same Δv without relying on a huge joint reaction.
	last_shared_ascent_result = booster_body.simulate_propulsion_step(delta, true)
	if bool(last_shared_ascent_result.get("valid", false)):
		var total_stack_mass := ship_body.mass + booster_body.mass
		var stack_center_of_mass_world := (ship_body.global_position * ship_body.mass + booster_body.global_position * booster_body.mass) / maxf(total_stack_mass, 0.001)
		var booster_offset_from_stack_com := booster_body.global_position - stack_center_of_mass_world
		var wrench := calculate_shared_stack_wrench(
			last_shared_ascent_result.get("thrust_force_world_n", Vector3.ZERO),
			last_shared_ascent_result.get("thrust_torque_world_nm", Vector3.ZERO),
			delta,
			ship_body.mass,
			booster_body.mass,
			booster_offset_from_stack_com
		)
		if bool(wrench.get("valid", false)):
			var ship_impulse: Vector3 = wrench["ship_linear_impulse_ns"]
			var booster_impulse: Vector3 = wrench["booster_linear_impulse_ns"]
			var ship_torque_impulse: Vector3 = wrench["ship_angular_impulse_nms"]
			var booster_torque_impulse: Vector3 = wrench["booster_angular_impulse_nms"]
			last_shared_ascent_result["stack_attached"] = booster_body.stack_attached
			var total_linear_impulse: Vector3 = wrench["total_linear_impulse_ns"]
			var total_angular_impulse: Vector3 = wrench["total_angular_impulse_nms"]
			last_shared_ascent_result["total_impulse_ns"] = total_linear_impulse.length()
			last_shared_ascent_result["ship_impulse_ns"] = ship_impulse.length()
			last_shared_ascent_result["booster_impulse_ns"] = booster_impulse.length()
			last_shared_ascent_result["total_torque_impulse_nms"] = total_angular_impulse.length()
			last_shared_ascent_result["ship_torque_impulse_nms"] = ship_torque_impulse.length()
			last_shared_ascent_result["booster_torque_impulse_nms"] = booster_torque_impulse.length()
			last_shared_ascent_result["ship_body_mass_kg"] = ship_body.mass
			last_shared_ascent_result["booster_body_mass_kg"] = booster_body.mass
			ship_body.apply_central_impulse(ship_impulse)
			booster_body.apply_central_impulse(booster_impulse)
			# The engine solver reports the resultant torque about the booster
			# reference point. Apply the same external angular impulse to the
			# coupled stack, split by mass so the two rigid bodies receive one
			# conserved stack-level torque while the locked joint enforces alignment.
			if ship_torque_impulse.length_squared() > 0.0:
				ship_body.apply_torque_impulse(ship_torque_impulse)
			if booster_torque_impulse.length_squared() > 0.0:
				booster_body.apply_torque_impulse(booster_torque_impulse)
		shared_ascent_elapsed_s += delta
		last_shared_ascent_result["elapsed_s"] = shared_ascent_elapsed_s
		last_shared_ascent_result["ship_mass_kg"] = ship_body.mass
		last_shared_ascent_result["booster_mass_kg"] = booster_body.mass
		last_shared_ascent_result["combined_mass_kg"] = ship_body.mass + booster_body.mass
		last_shared_ascent_result["integration"] = "godot_rigidbody_joint_shared_stack;gravity_once_per_body;booster_wrench_once"


# Convert the booster engine resultant into one conserved stack-level wrench.
# Linear and angular impulses are each applied exactly once in aggregate;
# mass-fraction partitioning avoids an unbalanced impulse at the interstage.
func calculate_shared_stack_wrench(force_world_n: Vector3, torque_world_nm: Vector3, delta_s: float, ship_mass_kg: float, booster_mass_kg: float, booster_offset_from_stack_com_world: Vector3 = Vector3.ZERO) -> Dictionary:
	if not force_world_n.is_finite() or not torque_world_nm.is_finite() or not booster_offset_from_stack_com_world.is_finite():
		return {"valid":false,"reason":"non_finite_wrench"}
	if not is_finite(delta_s) or delta_s <= 0.0:
		return {"valid":false,"reason":"invalid_delta"}
	if not is_finite(ship_mass_kg) or not is_finite(booster_mass_kg) or ship_mass_kg <= 0.0 or booster_mass_kg <= 0.0:
		return {"valid":false,"reason":"invalid_stage_mass"}
	var total_mass := ship_mass_kg + booster_mass_kg
	var ship_fraction := ship_mass_kg / total_mass
	var booster_fraction := booster_mass_kg / total_mass
	var total_linear_impulse := force_world_n * delta_s
	# Translate the engine torque from the booster COM to the combined-stack COM:
	# tau_stack = tau_booster + (r_booster - r_stack_com) x F.
	var torque_about_stack_com := torque_world_nm + booster_offset_from_stack_com_world.cross(force_world_n)
	var total_angular_impulse := torque_about_stack_com * delta_s
	var ship_linear_impulse := total_linear_impulse * ship_fraction
	var booster_linear_impulse := total_linear_impulse * booster_fraction
	var ship_angular_impulse := total_angular_impulse * ship_fraction
	var booster_angular_impulse := total_angular_impulse * booster_fraction
	return {
		"valid":true,
		"total_linear_impulse_ns":total_linear_impulse,
		"ship_linear_impulse_ns":ship_linear_impulse,
		"booster_linear_impulse_ns":booster_linear_impulse,
		"total_angular_impulse_nms":total_angular_impulse,
		"torque_about_stack_com_nm":torque_about_stack_com,
		"ship_angular_impulse_nms":ship_angular_impulse,
		"booster_angular_impulse_nms":booster_angular_impulse,
		"ship_mass_fraction":ship_fraction,
		"booster_mass_fraction":booster_fraction
	}


func connect_stages(ship: RigidBody3D, booster: SuperHeavyVehicle, stable_ship_id: String = "ship_001", stable_stack_id: String = "stack_001") -> bool:
	if ship == null or booster == null or ship == booster:
		return false
	if not is_instance_valid(ship) or not is_instance_valid(booster):
		return false
	if not ship.is_inside_tree() or not booster.is_inside_tree():
		return false
	if ship.get_parent() != booster.get_parent():
		return false
	if stable_ship_id.strip_edges().is_empty() or stable_stack_id.strip_edges().is_empty():
		return false
	if booster.vehicle_id.strip_edges().is_empty() or stable_ship_id == booster.vehicle_id:
		return false
	if interstage_joint != null and is_instance_valid(interstage_joint):
		return false
	if separation_complete:
		return false

	ship_body = ship
	booster_body = booster
	ship_body.sleeping = false
	booster_body.sleeping = false
	ship_body.can_sleep = false
	booster_body.can_sleep = false
	shared_ascent_elapsed_s = 0.0
	last_shared_ascent_result = {}
	booster_body.set_stack_attached(true)
	ship_vehicle_id = stable_ship_id
	stack_id = stable_stack_id
	var joint := Generic6DOFJoint3D.new()
	joint.name = "ShipBoosterInterstageJoint"
	joint.exclude_nodes_from_collision = true
	# Configure the joint's body paths and pivot before it enters the scene tree.
	# Adding it first creates a live, unbound PhysicsServer joint; binding bodies
	# afterwards can leave stale local frames and produce a huge first-step impulse.
	joint.node_a = NodePath("../" + ship.name)
	joint.node_b = NodePath("../" + booster.name)
	var interface_position := booster.global_position + booster.global_basis * Vector3(0.0,booster.visual_overall_height,0.0)
	joint.global_transform = Transform3D(ship.global_basis,interface_position)
	for axis in ["x", "y", "z"]:
		joint.set("linear_limit_%s/enabled" % axis, true)
		joint.set("linear_limit_%s/lower_distance" % axis, -0.001)
		joint.set("linear_limit_%s/upper_distance" % axis, 0.001)
		joint.set("angular_limit_%s/enabled" % axis, true)
		joint.set("angular_limit_%s/lower_angle" % axis, -0.001)
		joint.set("angular_limit_%s/upper_angle" % axis, 0.001)
	ship.get_parent().add_child(joint)
	interstage_joint = joint
	stages_connected.emit(ship_body, booster_body)
	hot_staging_armed = false
	ship_ignition_registered = false
	return true


func begin_hot_staging() -> bool:
	if not is_instance_valid(booster_body) or separation_complete or not booster_body.hot_staging_required:
		return false
	hot_staging_armed = booster_body.arm_hot_staging()
	return hot_staging_armed


func register_ship_ignition(engine_count: int, thrust_fraction: float) -> bool:
	if not hot_staging_armed or ship_ignition_registered or not is_instance_valid(booster_body):
		return false
	ship_ignition_registered = booster_body.register_ship_hot_stage_ignition(engine_count,thrust_fraction)
	return ship_ignition_registered


func update_hot_staging_exposure(heat_flux_w_m2: float, dynamic_pressure_pa: float, axial_load_n: float, delta_s: float) -> Dictionary:
	if not is_instance_valid(booster_body) or not hot_staging_armed:
		return {"valid":false,"reason":"hot_staging_not_armed"}
	return booster_body.step_hot_staging_ring(heat_flux_w_m2,dynamic_pressure_pa,axial_load_n,delta_s)


func separate_stages(separation_impulse_ns: float, ship_axis_local: Vector3 = Vector3.UP) -> Dictionary:
	if separation_complete or not is_finite(separation_impulse_ns) or separation_impulse_ns <= 0.0:
		return {"ok": false, "reason": "invalid_or_repeated_separation"}
	if not is_instance_valid(ship_body) or not is_instance_valid(booster_body):
		return {"ok": false, "reason": "stage_body_missing"}
	if interstage_joint == null or not is_instance_valid(interstage_joint):
		return {"ok": false, "reason": "interstage_joint_missing"}
	if not booster_body.configured or booster_body.flight_phase != "STAGING":
		return {"ok": false, "reason": "booster_not_in_staging_phase"}
	if booster_body.hot_staging_required and (not hot_staging_armed or not ship_ignition_registered or not booster_body.hot_staging_ring.is_separation_ready()):
		return {"ok":false,"reason":"hot_staging_ignition_or_ring_interlock_not_satisfied"}
	if ship_body.mass <= 0.0 or booster_body.mass <= 0.0:
		return {"ok": false, "reason": "invalid_stage_mass"}
	if ship_axis_local.length_squared() < 0.000001 or not ship_axis_local.is_finite():
		return {"ok": false, "reason": "invalid_separation_axis"}

	var axis_world := (ship_body.global_basis * ship_axis_local.normalized()).normalized()
	var ship_mass := ship_body.mass
	var booster_mass := booster_body.mass
	var ship_velocity_before := ship_body.linear_velocity
	var booster_velocity_before := booster_body.linear_velocity
	var momentum_before: Vector3 = ship_velocity_before * ship_mass + booster_velocity_before * booster_mass
	var joint_to_remove := interstage_joint
	interstage_joint = null
	joint_to_remove.free()

	# Apply the exact central-impulse velocity increments Δv = J / m.
	# This avoids a one-frame delay in RigidBody impulse reporting and introduces no torque.
	var expected_ship_velocity := ship_velocity_before + axis_world * separation_impulse_ns / ship_mass
	var expected_booster_velocity := booster_velocity_before - axis_world * separation_impulse_ns / booster_mass
	ship_body.linear_velocity = expected_ship_velocity
	booster_body.linear_velocity = expected_booster_velocity
	if not booster_body.set_flight_phase("BOOSTBACK"):
		return {"ok": false, "reason": "booster_phase_transition_rejected"}
	if booster_body.hot_staging_required and not booster_body.hot_staging_ring.complete_stage_separation():
		return {"ok":false,"reason":"hot_staging_ring_separation_transition_rejected"}
	booster_body.set_stack_attached(false)
	ship_body.can_sleep = true
	booster_body.can_sleep = true

	separation_complete = true
	var expected_momentum_after: Vector3 = ship_body.linear_velocity * ship_mass + booster_body.linear_velocity * booster_mass
	separation_event = {
		"ok": true,
		"impulse_ns": separation_impulse_ns,
		"axis_world": _vector_to_array(axis_world),
		"ship_mass_kg": ship_mass,
		"booster_mass_kg": booster_mass,
		"ship_velocity_expected_m_s": _vector_to_array(expected_ship_velocity),
		"booster_velocity_expected_m_s": _vector_to_array(expected_booster_velocity),
		"momentum_before_kg_m_s": _vector_to_array(momentum_before),
		"momentum_after_expected_kg_m_s": _vector_to_array(expected_momentum_after),
		"momentum_error_kg_m_s": (expected_momentum_after - momentum_before).length(),
		"momentum_validation": "equal_and_opposite_central_impulses_analytical",
		"hot_staging_ring_state":booster_body.hot_staging_ring.ring_state if is_instance_valid(booster_body.hot_staging_ring) else "UNAVAILABLE",
		"hot_staging_ring_design":booster_body.hot_staging_ring.design_id if is_instance_valid(booster_body.hot_staging_ring) else "UNAVAILABLE",
		"event": "STAGE_SEPARATION"
	}
	stages_separated.emit(ship_body, booster_body, separation_impulse_ns)
	return separation_event.duplicate(true)


func get_persistent_state() -> Dictionary:
	return {
		"stack_id": stack_id,
		"separation_complete": separation_complete,
		"separation_event": separation_event.duplicate(true),
		"ship_vehicle_id": ship_vehicle_id,
		"booster_vehicle_id": booster_body.vehicle_id if is_instance_valid(booster_body) else "",
		"hot_staging_armed":hot_staging_armed,
		"ship_ignition_registered":ship_ignition_registered
	}


func restore_persistent_state(state: Dictionary, ship: RigidBody3D, booster: SuperHeavyVehicle) -> bool:
	if ship == null or booster == null or not is_instance_valid(ship) or not is_instance_valid(booster):
		return false
	var saved_ship_id := str(state.get("ship_vehicle_id", "")).strip_edges()
	var saved_booster_id := str(state.get("booster_vehicle_id", "")).strip_edges()
	var saved_stack_id := str(state.get("stack_id", "")).strip_edges()
	if saved_ship_id.is_empty() or saved_booster_id.is_empty() or saved_stack_id.is_empty():
		return false
	if saved_booster_id != booster.vehicle_id or not booster.configured:
		return false
	var was_separated := bool(state.get("separation_complete", false))
	var saved_event: Variant = state.get("separation_event", {})
	if was_separated and (not saved_event is Dictionary or str(saved_event.get("event", "")) != "STAGE_SEPARATION"):
		return false
	if interstage_joint != null and is_instance_valid(interstage_joint):
		interstage_joint.free()
	interstage_joint = null
	ship_body = ship
	booster_body = booster
	ship_vehicle_id = saved_ship_id
	stack_id = saved_stack_id
	separation_complete = was_separated
	booster_body.set_stack_attached(not was_separated)
	hot_staging_armed = bool(state.get("hot_staging_armed",false))
	ship_ignition_registered = bool(state.get("ship_ignition_registered",false))
	separation_event = saved_event.duplicate(true) if saved_event is Dictionary else {}
	if not was_separated:
		return connect_stages(ship, booster, saved_ship_id, saved_stack_id)
	return true


func write_to_world(world: Dictionary, world_store: Variant) -> bool:
	if not is_instance_valid(ship_body) or not is_instance_valid(booster_body):
		return false
	if world_store == null or not world_store.has_method("upsert_vehicle") or not world_store.has_method("validate_world"):
		return false
	if ship_vehicle_id.is_empty() or stack_id.is_empty() or booster_body.vehicle_id.is_empty():
		return false

	var candidate := world.duplicate(true)
	var stage_status := "SEPARATED" if separation_complete else "STACKED"
	var stack_state := get_persistent_state()
	var ship_state := {
		"position_m": _vector_to_array(ship_body.global_position),
		"rotation_rad": [ship_body.global_rotation.x, ship_body.global_rotation.y, ship_body.global_rotation.z],
		"linear_velocity_m_s": _vector_to_array(ship_body.linear_velocity),
		"angular_velocity_rad_s": _vector_to_array(ship_body.angular_velocity),
		"mass_kg": ship_body.mass,
		"stack_id": stack_id,
		"stage_role": "SHIP",
		"stage_status": stage_status
	}
	var ship_record := {
		"vehicle_id": ship_vehicle_id,
		"vehicle_type": "STARSHIP",
		"stack_id": stack_id,
		"stage_role": "SHIP",
		"stage_status": stage_status,
		"state": ship_state,
		"stack_state": stack_state
	}
	var booster_record := {
		"vehicle_id": booster_body.vehicle_id,
		"vehicle_type": "SUPER_HEAVY",
		"stack_id": stack_id,
		"stage_role": "BOOSTER",
		"stage_status": stage_status,
		"state": booster_body.get_persistent_state(),
		"stack_state": stack_state
	}
	if not world_store.upsert_vehicle(candidate, ship_record) or not world_store.upsert_vehicle(candidate, booster_record):
		return false
	var history: Variant = candidate.get("continuity_event_history", [])
	if not history is Array:
		return false
	if separation_complete:
		var event_id := stack_id + "_stage_separation"
		var found := false
		for index in range(history.size()):
			if history[index] is Dictionary and str(history[index].get("event_id", "")) == event_id:
				history[index] = {"event_id": event_id, "stack_id": stack_id, "event": separation_event.duplicate(true)}
				found = true
				break
		if not found:
			history.append({"event_id": event_id, "stack_id": stack_id, "event": separation_event.duplicate(true)})
		candidate["continuity_event_history"] = history
	if not str(world_store.validate_world(candidate)).is_empty():
		return false
	world.clear()
	world.merge(candidate, true)
	return true


func _vector_to_array(value: Vector3) -> Array[float]:
	return [value.x, value.y, value.z]
