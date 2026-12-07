extends Node
class_name TwoStageStackController

signal stages_connected(ship: RigidBody3D, booster: SuperHeavyVehicle)
signal stages_separated(ship: RigidBody3D, booster: SuperHeavyVehicle, impulse_ns: float)

var ship_body: RigidBody3D
var booster_body: SuperHeavyVehicle
var interstage_joint: Generic6DOFJoint3D
var separation_complete: bool = false
var separation_event: Dictionary = {}


func connect_stages(ship: RigidBody3D, booster: SuperHeavyVehicle) -> bool:
	if ship == null or booster == null or ship == booster:
		return false
	if not is_instance_valid(ship) or not is_instance_valid(booster):
		return false
	if not ship.is_inside_tree() or not booster.is_inside_tree():
		return false
	if ship.get_parent() != booster.get_parent():
		return false
	if interstage_joint != null and is_instance_valid(interstage_joint):
		return false
	if separation_complete:
		return false

	ship_body = ship
	booster_body = booster
	var joint := Generic6DOFJoint3D.new()
	joint.name = "ShipBoosterInterstageJoint"
	joint.exclude_nodes_from_collision = true
	ship.get_parent().add_child(joint)
	joint.global_transform = Transform3D(ship.global_basis, (ship.global_position + booster.global_position) * 0.5)
	joint.node_a = joint.get_path_to(ship)
	joint.node_b = joint.get_path_to(booster)
	for axis in ["x", "y", "z"]:
		joint.set("linear_limit_%s/enabled" % axis, true)
		joint.set("linear_limit_%s/lower_distance" % axis, 0.0)
		joint.set("linear_limit_%s/upper_distance" % axis, 0.0)
		joint.set("angular_limit_%s/enabled" % axis, true)
		joint.set("angular_limit_%s/lower_angle" % axis, 0.0)
		joint.set("angular_limit_%s/upper_angle" % axis, 0.0)
	interstage_joint = joint
	stages_connected.emit(ship_body, booster_body)
	return true


func separate_stages(separation_impulse_ns: float, ship_axis_local: Vector3 = Vector3.UP) -> Dictionary:
	if separation_complete or not is_finite(separation_impulse_ns) or separation_impulse_ns <= 0.0:
		return {"ok": false, "reason": "invalid_or_repeated_separation"}
	if not is_instance_valid(ship_body) or not is_instance_valid(booster_body):
		return {"ok": false, "reason": "stage_body_missing"}
	if interstage_joint == null or not is_instance_valid(interstage_joint):
		return {"ok": false, "reason": "interstage_joint_missing"}
	if not booster_body.configured or booster_body.flight_phase != "STAGING":
		return {"ok": false, "reason": "booster_not_in_staging_phase"}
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

	separation_complete = true
	var expected_momentum_after: Vector3 = ship_body.linear_velocity * ship_mass + booster_body.linear_velocity * booster_mass
	separation_event = {
		"ok": true,
		"impulse_ns": separation_impulse_ns,
		"axis_world": axis_world,
		"ship_mass_kg": ship_mass,
		"booster_mass_kg": booster_mass,
		"ship_velocity_expected_m_s": expected_ship_velocity,
		"booster_velocity_expected_m_s": expected_booster_velocity,
		"momentum_before_kg_m_s": momentum_before,
		"momentum_after_expected_kg_m_s": expected_momentum_after,
		"momentum_error_kg_m_s": (expected_momentum_after - momentum_before).length(),
		"momentum_validation": "equal_and_opposite_central_impulses_analytical",
		"event": "STAGE_SEPARATION"
	}
	stages_separated.emit(ship_body, booster_body, separation_impulse_ns)
	return separation_event.duplicate(true)


func get_persistent_state() -> Dictionary:
	return {
		"separation_complete": separation_complete,
		"separation_event": separation_event.duplicate(true),
		"ship_vehicle_id": ship_body.get_instance_id() if is_instance_valid(ship_body) else 0,
		"booster_vehicle_id": booster_body.vehicle_id if is_instance_valid(booster_body) else ""
	}
