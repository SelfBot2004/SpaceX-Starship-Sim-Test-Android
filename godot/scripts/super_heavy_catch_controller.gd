extends Node3D
class_name SuperHeavyCatchController

signal catch_contact_registered(booster: SuperHeavyVehicle, side: String)
signal booster_captured(booster: SuperHeavyVehicle, event: Dictionary)
signal catch_failed(booster: SuperHeavyVehicle, reason: String)

var target_position := Vector3.ZERO
var target_yaw_rad := 0.0
var sensor_height_m := 51.0
var sensor_separation_m := 10.0
var max_horizontal_error_m := 1.5
var max_vertical_error_m := 2.0
var max_relative_speed_m_s := 2.0
var max_tilt_rad := deg_to_rad(8.0)
var max_catch_load_n := 1.5e8
var gravity_m_s2 := 9.81
var contact_timeout_s := 0.5
var pending_contact_elapsed_s := 0.0
var contact_state := "UNCONFIGURED"
var contacted_booster_id := 0
var contacted_vehicle_id := ""
var pending_booster: SuperHeavyVehicle
var left_contact := false
var right_contact := false
var last_failure_reason := ""
var capture_event: Dictionary = {}
var left_sensor: Area3D
var right_sensor: Area3D


func configure(parent: Node3D, catch_position: Vector3, catch_yaw_rad: float = 0.0, sensor_height: float = 51.0, sensor_separation: float = 10.0) -> bool:
	if parent == null or not is_instance_valid(parent) or not parent.is_inside_tree():
		return false
	if not catch_position.is_finite() or not is_finite(catch_yaw_rad) or not is_finite(sensor_height) or not is_finite(sensor_separation):
		return false
	if sensor_height < 1.0 or sensor_separation < 4.0 or sensor_separation > 20.0:
		return false
	if get_parent() == null:
		parent.add_child(self)
	target_position = catch_position
	target_yaw_rad = catch_yaw_rad
	sensor_height_m = sensor_height
	sensor_separation_m = sensor_separation
	global_position = catch_position
	global_rotation.y = catch_yaw_rad
	_build_contact_sensors()
	contact_state = "READY"
	return true


func _build_contact_sensors() -> void:
	for child in get_children():
		child.queue_free()
	left_sensor = _make_sensor("LeftGridFinCatchSensor",-sensor_separation_m*0.5,"LEFT")
	right_sensor = _make_sensor("RightGridFinCatchSensor",sensor_separation_m*0.5,"RIGHT")
	add_child(left_sensor)
	add_child(right_sensor)


func _make_sensor(sensor_name: String, x_offset: float, side: String) -> Area3D:
	var sensor := Area3D.new()
	sensor.name = sensor_name
	sensor.position = Vector3(x_offset,sensor_height_m,0.0)
	sensor.monitoring = true
	sensor.monitorable = true
	sensor.collision_layer = 0
	sensor.collision_mask = 1
	var shape_node := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(1.5,3.0,3.0)
	shape_node.shape = shape
	sensor.add_child(shape_node)
	sensor.body_entered.connect(_on_sensor_body_entered.bind(side))
	return sensor


func arm() -> bool:
	if contact_state not in ["READY","RESET"] or not is_instance_valid(left_sensor) or not is_instance_valid(right_sensor):
		return false
	left_contact = false
	right_contact = false
	contacted_booster_id = 0
	contacted_vehicle_id = ""
	pending_booster = null
	pending_contact_elapsed_s = 0.0
	last_failure_reason = ""
	capture_event.clear()
	contact_state = "ARMED"
	return true


func _on_sensor_body_entered(body: Node3D, side: String) -> void:
	if body is SuperHeavyVehicle:
		register_contact(side,body as SuperHeavyVehicle)


func register_contact(side: String, booster: SuperHeavyVehicle) -> bool:
	if contact_state not in ["ARMED","CONTACT_PENDING"] or side not in ["LEFT","RIGHT"]:
		return false
	if booster == null or not is_instance_valid(booster) or booster.flight_phase != "LANDING":
		return false
	if not _is_within_capture_envelope(booster):
		_fail(booster,"outside_capture_envelope")
		return false
	var instance_id := booster.get_instance_id()
	if contacted_booster_id != 0 and contacted_booster_id != instance_id:
		_fail(booster,"contacts_from_different_boosters")
		return false
	contacted_booster_id = instance_id
	contacted_vehicle_id = booster.vehicle_id
	pending_booster = booster
	if side == "LEFT":
		left_contact = true
	else:
		right_contact = true
	pending_contact_elapsed_s = 0.0
	contact_state = "CAPTURED" if left_contact and right_contact else "CONTACT_PENDING"
	catch_contact_registered.emit(booster,side)
	if contact_state == "CAPTURED":
		return _complete_capture(booster)
	return true


func _is_within_capture_envelope(booster: SuperHeavyVehicle) -> bool:
	var offset := booster.global_position-target_position
	var horizontal_error := Vector2(offset.x,offset.z).length()
	var vertical_error := absf(offset.y)
	var relative_speed := booster.linear_velocity.length()
	var upright_error := booster.global_basis.y.angle_to(Vector3.UP)
	var yaw_error := absf(wrapf(booster.global_rotation.y-target_yaw_rad,-PI,PI))
	return horizontal_error <= max_horizontal_error_m and vertical_error <= max_vertical_error_m and relative_speed <= max_relative_speed_m_s and upright_error <= max_tilt_rad and yaw_error <= deg_to_rad(12.0)


func _complete_capture(booster: SuperHeavyVehicle) -> bool:
	var vertical_speed := absf(booster.linear_velocity.y)
	var estimated_load := booster.mass*(gravity_m_s2+vertical_speed/0.25)
	if estimated_load > max_catch_load_n:
		_fail(booster,"catch_load_limit_exceeded")
		return false
	var position_before := booster.global_position
	var velocity_before := booster.linear_velocity
	booster.set_stack_attached(false)
	booster.set_throttle(0.0)
	booster.shutdown_all_engines()
	if not booster.set_flight_phase("SECURED"):
		_fail(booster,"booster_phase_transition_rejected")
		return false
	capture_event = {
		"event":"SUPER_HEAVY_CAUGHT",
		"vehicle_id":booster.vehicle_id,
		"left_contact":left_contact,
		"right_contact":right_contact,
		"mass_kg":booster.mass,
		"estimated_catch_load_n":estimated_load,
		"position_m":[position_before.x,position_before.y,position_before.z],
		"velocity_m_s":[velocity_before.x,velocity_before.y,velocity_before.z],
		"contact_model":"two_independent_area_sensor_contacts",
		"teleport_or_velocity_zeroing":false
	}
	contact_state = "CAPTURED"
	booster.recovery_outcome = "CAUGHT"
	booster.recovery_event = capture_event.duplicate(true)
	booster_captured.emit(booster,capture_event.duplicate(true))
	return true


func _fail(booster: SuperHeavyVehicle, reason: String) -> void:
	last_failure_reason = reason
	contact_state = "MISSED"
	if is_instance_valid(booster):
		booster.recovery_outcome = "MISSED_CATCH"
		booster.recovery_event = {"event":"SUPER_HEAVY_CATCH_MISSED","vehicle_id":booster.vehicle_id,"reason":reason}
	catch_failed.emit(booster,reason)


func _process(delta: float) -> void:
	if contact_state != "CONTACT_PENDING":
		return
	pending_contact_elapsed_s += maxf(delta,0.0)
	if pending_contact_elapsed_s >= contact_timeout_s:
		contact_state = "MISSED"
		last_failure_reason = "second_contact_timeout"
		catch_failed.emit(pending_booster,last_failure_reason)


func reset() -> void:
	left_contact = false
	right_contact = false
	contacted_booster_id = 0
	pending_contact_elapsed_s = 0.0
	last_failure_reason = ""
	capture_event.clear()
	contact_state = "RESET"


func restore_persistent_state(state: Dictionary, booster: SuperHeavyVehicle) -> bool:
	if booster == null or not is_instance_valid(booster):
		return false
	var saved_state := str(state.get("contact_state","UNCONFIGURED"))
	var target: Variant = state.get("target_position_m",[])
	if saved_state not in ["READY","ARMED","CONTACT_PENDING","CAPTURED","MISSED","RESET"] or not target is Array or target.size() < 3:
		return false
	var restored_target := Vector3(float(target[0]),float(target[1]),float(target[2]))
	if not restored_target.is_finite() or str(state.get("contacted_vehicle_id","")) not in ["",booster.vehicle_id]:
		return false
	var saved_event: Variant = state.get("capture_event",{})
	if saved_state == "CAPTURED":
		if not saved_event is Dictionary or str(saved_event.get("event","")) != "SUPER_HEAVY_CAUGHT" or booster.flight_phase != "SECURED":
			return false
	target_position = restored_target
	target_yaw_rad = float(state.get("target_yaw_rad",0.0))
	left_contact = bool(state.get("left_contact",false))
	right_contact = bool(state.get("right_contact",false))
	contacted_vehicle_id = str(state.get("contacted_vehicle_id",""))
	pending_booster = booster
	contacted_booster_id = booster.get_instance_id() if not contacted_vehicle_id.is_empty() else 0
	pending_contact_elapsed_s = maxf(float(state.get("pending_contact_elapsed_s",0.0)),0.0)
	last_failure_reason = str(state.get("last_failure_reason",""))
	capture_event = saved_event.duplicate(true) if saved_event is Dictionary else {}
	contact_state = saved_state
	return true


func get_persistent_state() -> Dictionary:
	return {
		"contact_state":contact_state,
		"target_position_m":[target_position.x,target_position.y,target_position.z],
		"target_yaw_rad":target_yaw_rad,
		"left_contact":left_contact,
		"right_contact":right_contact,
		"contacted_vehicle_id":contacted_vehicle_id,
		"pending_contact_elapsed_s":pending_contact_elapsed_s,
		"last_failure_reason":last_failure_reason,
		"capture_event":capture_event.duplicate(true)
	}
