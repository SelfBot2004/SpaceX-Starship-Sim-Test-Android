extends RigidBody3D
class_name FlightVehicle

const FlightModel = preload("res://scripts/flight_model.gd")

var config: Dictionary = {}
var throttle_command: float = 0.0
var pitch_command: float = 0.0
var yaw_command: float = 0.0
var roll_command: float = 0.0
var control_mode: String = "MANUAL"
var engines_enabled: bool = true
var engine_positions: Array[Vector2] = []
var plume_nodes: Array[MeshInstance3D] = []
var nozzle_nodes: Array[MeshInstance3D] = []
var current_thrust_n: float = 0.0


func _ready() -> void:
	_load_configuration()
	mass = float(config.get("mass_kg", 1200000.0))
	linear_damp = 0.0
	angular_damp = 0.15
	gravity_scale = 1.0
	_build_vehicle_visuals()


func _load_configuration() -> void:
	var file := FileAccess.open("res://config/prototype_ship.json", FileAccess.READ)
	if file == null:
		push_error("Prototype vehicle configuration could not be opened.")
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if parsed is Dictionary:
		config = parsed
	else:
		push_error("Prototype vehicle configuration is invalid JSON.")


func _physics_process(_delta: float) -> void:
	var aero: Dictionary = config.get("aerodynamics", {})
	var engines: Dictionary = config.get("engines", {})
	var control: Dictionary = config.get("attitude_control", {})

	var altitude_m := maxf(global_position.y - 25.0, 0.0)
	var speed_m_s := linear_velocity.length()
	if speed_m_s > 0.01:
		var drag_n := FlightModel.drag_magnitude(
			speed_m_s,
			altitude_m,
			float(aero.get("drag_coefficient", 0.5)),
			float(aero.get("reference_area_m2", 63.6)),
			float(aero.get("sea_level_density_kg_m3", 1.225)),
			float(aero.get("scale_height_m", 8500.0))
		)
		apply_central_force(-linear_velocity.normalized() * drag_n)

	var active_engine_count := nozzle_nodes.size() if engines_enabled else 0
	current_thrust_n = FlightModel.total_thrust(
		active_engine_count,
		float(engines.get("thrust_per_engine_n", 0.0)),
		throttle_command
	)
	if current_thrust_n > 0.0:
		apply_central_force(global_basis.y * current_thrust_n)

	_apply_attitude_control(control)
	_update_engine_effects()


func _apply_attitude_control(control: Dictionary) -> void:
	var maximum_torque := float(control.get("maximum_torque_nm", 180000000.0))
	var assist_rate := float(control.get("assist_rate_rad_s", 0.2))
	var assist_gain := float(control.get("assist_gain", 2.0))

	var pitch_axis := global_basis.x
	var yaw_axis := global_basis.z
	var roll_axis := global_basis.y

	if control_mode == "MANUAL":
		var torque := pitch_axis * pitch_command + yaw_axis * yaw_command + roll_axis * roll_command
		apply_torque(torque * maximum_torque)
	elif control_mode == "ASSIST":
		var pitch_rate := angular_velocity.dot(pitch_axis)
		var yaw_rate := angular_velocity.dot(yaw_axis)
		var roll_rate := angular_velocity.dot(roll_axis)
		var pitch_output := clampf((pitch_command * assist_rate - pitch_rate) * assist_gain, -1.0, 1.0)
		var yaw_output := clampf((yaw_command * assist_rate - yaw_rate) * assist_gain, -1.0, 1.0)
		var roll_output := clampf((roll_command * assist_rate - roll_rate) * assist_gain, -1.0, 1.0)
		apply_torque((pitch_axis * pitch_output + yaw_axis * yaw_output + roll_axis * roll_output) * maximum_torque)
	else:
		var hold_torque := FlightModel.vertical_hold_torque(
			global_basis.y,
			angular_velocity,
			float(control.get("vertical_hold_gain", 45000000.0)),
			float(control.get("angular_damping", 90000000.0))
		)
		apply_torque(hold_torque)


func set_throttle(value: float) -> void:
	throttle_command = clampf(value, 0.0, 1.0)


func set_attitude_commands(pitch: float, yaw: float, roll: float) -> void:
	pitch_command = clampf(pitch, -1.0, 1.0)
	yaw_command = clampf(yaw, -1.0, 1.0)
	roll_command = clampf(roll, -1.0, 1.0)


func set_control_mode(mode: String) -> void:
	if mode in ["MANUAL", "ASSIST", "AUTOPILOT"]:
		control_mode = mode


func shutdown_all_engines() -> void:
	engines_enabled = false
	throttle_command = 0.0
	current_thrust_n = 0.0


func _build_vehicle_visuals() -> void:
	var hull_material := StandardMaterial3D.new()
	hull_material.albedo_color = Color(0.68, 0.72, 0.76)
	hull_material.metallic = 0.72
	hull_material.roughness = 0.28

	var hull := MeshInstance3D.new()
	var hull_mesh := CylinderMesh.new()
	hull_mesh.top_radius = 4.5
	hull_mesh.bottom_radius = 4.5
	hull_mesh.height = 44.0
	hull.mesh = hull_mesh
	hull.position.y = 0.0
	hull.material_override = hull_material
	add_child(hull)

	var nose := MeshInstance3D.new()
	var nose_mesh := CylinderMesh.new()
	nose_mesh.top_radius = 0.0
	nose_mesh.bottom_radius = 4.5
	nose_mesh.height = 6.0
	nose.mesh = nose_mesh
	nose.position.y = 25.0
	nose.material_override = hull_material
	add_child(nose)

	var dark_material := StandardMaterial3D.new()
	dark_material.albedo_color = Color(0.13, 0.15, 0.17)
	dark_material.metallic = 0.35
	dark_material.roughness = 0.62
	for side in [-1.0, 1.0]:
		var flap := MeshInstance3D.new()
		var flap_mesh := BoxMesh.new()
		flap_mesh.size = Vector3(0.65, 7.0, 8.0)
		flap.mesh = flap_mesh
		flap.position = Vector3(side * 4.3, -13.0, 0.0)
		flap.material_override = dark_material
		add_child(flap)

	var engines: Dictionary = config.get("engines", {})
	var positions: Array = engines.get("positions_m", [])
	for index in range(positions.size()):
		var position_data: Dictionary = positions[index]
		var local_position := Vector3(
			float(position_data.get("x", 0.0)),
			-22.5,
			float(position_data.get("z", 0.0))
		)
		engine_positions.append(Vector2(local_position.x, local_position.z))

		var nozzle := MeshInstance3D.new()
		var nozzle_mesh := CylinderMesh.new()
		nozzle_mesh.top_radius = 0.55
		nozzle_mesh.bottom_radius = 0.82
		nozzle_mesh.height = 2.0
		nozzle.mesh = nozzle_mesh
		nozzle.position = local_position
		nozzle.material_override = dark_material
		add_child(nozzle)
		nozzle_nodes.append(nozzle)

		var plume := MeshInstance3D.new()
		var plume_mesh := CylinderMesh.new()
		plume_mesh.top_radius = 0.06
		plume_mesh.bottom_radius = 0.95
		plume_mesh.height = 12.0
		plume.mesh = plume_mesh
		plume.position = local_position + Vector3(0.0, -7.0, 0.0)
		var plume_material := StandardMaterial3D.new()
		plume_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		plume_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		plume_material.albedo_color = Color(1.0, 0.36, 0.08, 0.78)
		plume_material.emission_enabled = true
		plume_material.emission = Color(1.0, 0.19, 0.025)
		plume_material.emission_energy_multiplier = 2.2
		plume.material_override = plume_material
		plume.visible = false
		add_child(plume)
		plume_nodes.append(plume)


func _update_engine_effects() -> void:
	var visible_plume := engines_enabled and throttle_command > 0.025
	for plume in plume_nodes:
		plume.visible = visible_plume
		if visible_plume:
			plume.scale = Vector3(1.0, maxf(throttle_command, 0.08), 1.0)


func telemetry() -> Dictionary:
	var altitude_m := maxf(global_position.y - 25.0, 0.0)
	return {
		"altitude_m": altitude_m,
		"speed_m_s": linear_velocity.length(),
		"vertical_speed_m_s": linear_velocity.y,
		"throttle": throttle_command,
		"thrust_n": current_thrust_n,
		"engines": nozzle_nodes.size() if engines_enabled else 0,
		"mode": control_mode,
		"mass_kg": mass
	}
