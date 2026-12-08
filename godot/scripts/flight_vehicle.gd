extends RigidBody3D
class_name FlightVehicle

const FlightModel = preload("res://scripts/flight_model.gd")

var config: Dictionary = {}
var throttle_command: float = 0.0
var pitch_command: float = 0.0
var yaw_command: float = 0.0
var roll_command: float = 0.0
var control_mode: String = "MANUAL"
var engine_running: Array[bool] = []
var engine_positions: Array[Vector3] = []
var plume_nodes: Array[MeshInstance3D] = []
var nozzle_nodes: Array[MeshInstance3D] = []
var current_thrust_n: float = 0.0
var dry_mass_kg: float = 700000.0
var propellant_remaining_kg: float = 500000.0
var atmosphere_settings: Dictionary = {
	"sea_level_density_kg_m3": 1.225,
	"scale_height_m": 8500.0,
	"gravity_m_s2": 9.81,
	"wind_speed_m_s": 0.0,
	"wind_direction_degrees": 0.0
}
var autopilot_phase: String = "IDLE"
var autopilot_target_altitude_m: float = 180.0
var autopilot_hold_timer_s: float = 0.0
var autopilot_elapsed_s: float = 0.0
var touchdown_detected: bool = false
var configured_engine_count: int = 6
var configured_propellant_fraction: float = 1.0


func _ready() -> void:
	_load_configuration()
	dry_mass_kg = float(config.get("dry_mass_kg", 700000.0))
	configured_engine_count = int(config.get("engines", {}).get("count", 6))
	configured_propellant_fraction = 1.0
	propellant_remaining_kg = float(config.get("propellant_mass_kg", 500000.0))
	mass = dry_mass_kg + propellant_remaining_kg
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


func _physics_process(delta: float) -> void:
	var aero: Dictionary = config.get("aerodynamics", {})
	var engines: Dictionary = config.get("engines", {})
	var control: Dictionary = config.get("attitude_control", {})

	var altitude_m := get_altitude_m()
	var gravity_m_s2 := float(atmosphere_settings.get("gravity_m_s2", 9.81))
	gravity_scale = gravity_m_s2 / 9.81
	var wind_velocity := FlightModel.atmospheric_wind_velocity(
		float(atmosphere_settings.get("wind_speed_m_s", 0.0)),
		float(atmosphere_settings.get("wind_direction_degrees", 0.0))
	)
	var air_relative_velocity := linear_velocity - wind_velocity
	var air_relative_speed := air_relative_velocity.length()
	if air_relative_speed > 0.01:
		var drag_n := FlightModel.drag_magnitude(
			air_relative_speed,
			altitude_m,
			float(aero.get("drag_coefficient", 0.5)),
			float(aero.get("reference_area_m2", 63.6)),
			float(atmosphere_settings.get("sea_level_density_kg_m3", 1.225)),
			float(atmosphere_settings.get("scale_height_m", 8500.0))
		)
		apply_central_force(-air_relative_velocity.normalized() * drag_n)

	var running_count := get_running_engine_count()
	if control_mode == "AUTOPILOT" and autopilot_phase in ["ASCENT", "HOLD", "LANDING"]:
		_update_automated_flight(delta, gravity_m_s2, running_count, float(engines.get("thrust_per_engine_n", 0.0)))
	var thrust_per_engine := float(engines.get("thrust_per_engine_n", 0.0)) * throttle_command
	var requested_thrust := float(running_count) * thrust_per_engine
	var specific_impulse := float(config.get("specific_impulse_s", 330.0))
	var requested_mass_flow := FlightModel.mass_flow_rate(requested_thrust, specific_impulse)
	var requested_propellant := requested_mass_flow * maxf(delta, 0.0)
	var burn_fraction := 1.0
	if requested_propellant > propellant_remaining_kg and requested_propellant > 0.0:
		burn_fraction = propellant_remaining_kg / requested_propellant

	current_thrust_n = requested_thrust * burn_fraction
	var actual_thrust_per_engine := thrust_per_engine * burn_fraction
	for index in range(engine_running.size()):
		if not engine_running[index] or actual_thrust_per_engine <= 0.0:
			continue
		var local_offset := engine_positions[index]
		var world_offset := global_basis * local_offset
		apply_force(global_basis.y * actual_thrust_per_engine, world_offset)

	propellant_remaining_kg = maxf(propellant_remaining_kg - minf(requested_propellant, propellant_remaining_kg), 0.0)
	mass = dry_mass_kg + propellant_remaining_kg
	if propellant_remaining_kg <= 0.0:
		for index in range(engine_running.size()):
			engine_running[index] = false
		current_thrust_n = 0.0

	_apply_attitude_control(control)
	_update_engine_effects()
	_update_autopilot_touchdown()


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


func get_running_engine_count() -> int:
	var count := 0
	for running in engine_running:
		if running:
			count += 1
	return count


func is_engine_running(index: int) -> bool:
	return index >= 0 and index < engine_running.size() and engine_running[index]


func set_engine_running(index: int, running: bool) -> bool:
	if index < 0 or index >= engine_running.size():
		return false
	if running and propellant_remaining_kg <= 0.0:
		return false
	engine_running[index] = running
	return true


func shutdown_all_engines() -> void:
	for index in range(engine_running.size()):
		engine_running[index] = false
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
	hull_mesh.radial_segments = 24
	hull.mesh = hull_mesh
	hull.position.y = 0.0
	hull.material_override = hull_material
	add_child(hull)

	var nose := MeshInstance3D.new()
	var nose_mesh := CylinderMesh.new()
	nose_mesh.top_radius = 0.0
	nose_mesh.bottom_radius = 4.5
	nose_mesh.height = 6.0
	nose_mesh.radial_segments = 24
	nose.mesh = nose_mesh
	nose.position.y = 25.0
	nose.material_override = hull_material
	add_child(nose)

	var dark_material := StandardMaterial3D.new()
	dark_material.albedo_color = Color(0.13, 0.15, 0.17)
	dark_material.metallic = 0.35
	dark_material.roughness = 0.62
	# Dark lower heat-shield / engine-skirt band.
	var heatshield := MeshInstance3D.new()
	var heatshield_mesh := CylinderMesh.new()
	heatshield_mesh.top_radius = 4.48
	heatshield_mesh.bottom_radius = 4.48
	heatshield_mesh.height = 8.0
	heatshield_mesh.radial_segments = 24
	heatshield.mesh = heatshield_mesh
	heatshield.position.y = -18.0
	heatshield.material_override = dark_material
	add_child(heatshield)

	# Four simplified aerodynamic flaps; geometry is intentionally a gameplay placeholder.
	for side in [-1.0, 1.0]:
		var side_flap := MeshInstance3D.new()
		var side_mesh := BoxMesh.new()
		side_mesh.size = Vector3(0.65, 7.0, 8.0)
		side_flap.mesh = side_mesh
		side_flap.position = Vector3(side * 4.3, -13.0, 0.0)
		side_flap.material_override = dark_material
		add_child(side_flap)

		var fore_aft_flap := MeshInstance3D.new()
		var fore_aft_mesh := BoxMesh.new()
		fore_aft_mesh.size = Vector3(0.65, 7.0, 8.0)
		fore_aft_flap.mesh = fore_aft_mesh
		fore_aft_flap.position = Vector3(0.0, -13.0, side * 4.3)
		fore_aft_flap.rotation_degrees.y = 90.0
		fore_aft_flap.material_override = dark_material
		add_child(fore_aft_flap)

	# Subtle circumferential tank-section seams.
	for seam_height in [-10.0, 0.0, 10.0]:
		var seam := MeshInstance3D.new()
		var seam_mesh := TorusMesh.new()
		seam_mesh.inner_radius = 4.43
		seam_mesh.outer_radius = 4.5
		seam_mesh.ring_segments = 24
		seam.mesh = seam_mesh
		seam.position.y = seam_height
		seam.rotation_degrees.x = 90.0
		seam.material_override = dark_material
		add_child(seam)

	var engines: Dictionary = config.get("engines", {})
	var positions: Array = engines.get("positions_m", [])
	for index in range(positions.size()):
		var position_data: Dictionary = positions[index]
		var local_position := Vector3(
			float(position_data.get("x", 0.0)),
			-22.5,
			float(position_data.get("z", 0.0))
		)
		engine_positions.append(local_position)
		engine_running.append(index < configured_engine_count)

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
	for index in range(plume_nodes.size()):
		var visible_plume := engine_running[index] and throttle_command > 0.025
		plume_nodes[index].visible = visible_plume
		if visible_plume:
			plume_nodes[index].scale = Vector3(1.0, maxf(throttle_command, 0.08), 1.0)



func get_altitude_m() -> float:
	return maxf(global_position.y - 25.0, 0.0)


func set_atmosphere_settings(settings: Dictionary) -> void:
	atmosphere_settings["sea_level_density_kg_m3"] = clampf(float(settings.get("sea_level_density_kg_m3", atmosphere_settings["sea_level_density_kg_m3"])), 0.2, 2.0)
	atmosphere_settings["scale_height_m"] = clampf(float(settings.get("scale_height_m", atmosphere_settings["scale_height_m"])), 3000.0, 16000.0)
	atmosphere_settings["gravity_m_s2"] = clampf(float(settings.get("gravity_m_s2", atmosphere_settings["gravity_m_s2"])), 1.0, 15.0)
	atmosphere_settings["wind_speed_m_s"] = clampf(float(settings.get("wind_speed_m_s", atmosphere_settings["wind_speed_m_s"])), 0.0, 40.0)
	atmosphere_settings["wind_direction_degrees"] = fposmod(float(settings.get("wind_direction_degrees", atmosphere_settings["wind_direction_degrees"])), 360.0)


func apply_build_configuration(engine_count: int, propellant_fraction: float) -> void:
	configured_engine_count = clampi(engine_count, 1, maxi(engine_positions.size(), 1))
	configured_propellant_fraction = clampf(propellant_fraction, 0.5, 1.0)
	reset_flight_test()

func set_autopilot_target_altitude(altitude_m: float) -> void:
	autopilot_target_altitude_m = clampf(altitude_m, 60.0, 300.0)
func start_automated_test_flight(target_altitude_m: float = 180.0) -> void:
	set_autopilot_target_altitude(target_altitude_m)
	if get_running_engine_count() <= 0 or propellant_remaining_kg <= 0.0:
		autopilot_phase = "NO THRUST"
		return
	autopilot_phase = "ASCENT"
	autopilot_hold_timer_s = 0.0
	autopilot_elapsed_s = 0.0
	touchdown_detected = false
	control_mode = "AUTOPILOT"
	pitch_command = 0.0
	yaw_command = 0.0
	roll_command = 0.0


func request_automated_landing() -> void:
	if get_altitude_m() <= 0.25 and absf(linear_velocity.y) < 0.5:
		autopilot_phase = "LANDED"
		touchdown_detected = true
		throttle_command = 0.0
		return
	if get_running_engine_count() <= 0 or propellant_remaining_kg <= 0.0:
		autopilot_phase = "NO THRUST"
		return
	control_mode = "AUTOPILOT"
	autopilot_phase = "LANDING"
	touchdown_detected = false


func _update_automated_flight(delta: float, gravity_m_s2: float, running_count: int, thrust_per_engine_n: float) -> void:
	if running_count <= 0 or propellant_remaining_kg <= 0.0:
		autopilot_phase = "NO THRUST"
		throttle_command = 0.0
		return

	autopilot_elapsed_s += delta
	var altitude := get_altitude_m()
	var vertical_speed := linear_velocity.y
	var desired_vertical_speed := 0.0
	var desired_acceleration := 0.0

	match autopilot_phase:
		"ASCENT":
			desired_vertical_speed = clampf((autopilot_target_altitude_m - altitude) * 0.22, 0.0, 28.0)
			desired_acceleration = clampf((desired_vertical_speed - vertical_speed) * 0.45, -2.5, 2.5)
			if altitude >= autopilot_target_altitude_m:
				autopilot_phase = "HOLD"
				autopilot_hold_timer_s = 0.0
		"HOLD":
			desired_vertical_speed = clampf((autopilot_target_altitude_m - altitude) * 0.35, -3.0, 3.0)
			desired_acceleration = clampf((desired_vertical_speed - vertical_speed) * 0.7, -3.0, 3.0)
			autopilot_hold_timer_s += delta
			if autopilot_hold_timer_s >= 3.0:
				autopilot_phase = "LANDING"
		"LANDING":
			desired_vertical_speed = FlightModel.landing_descent_speed(altitude, 6.0, 0.8, 100.0)
			desired_acceleration = clampf((desired_vertical_speed - vertical_speed) * 0.8, -4.0, 4.0)
		_:
			return

	var available_thrust := float(running_count) * thrust_per_engine_n
	throttle_command = FlightModel.vertical_controller_throttle(
		mass,
		gravity_m_s2,
		desired_acceleration,
		available_thrust
	)


func _update_autopilot_touchdown() -> void:
	if autopilot_phase != "LANDING":
		return
	if get_altitude_m() <= 0.25 and absf(linear_velocity.y) <= 1.6:
		autopilot_phase = "LANDED"
		touchdown_detected = true
		throttle_command = 0.0
		linear_velocity.y = 0.0
		angular_velocity = Vector3.ZERO
		sleeping = true


func reset_flight_test() -> void:
	linear_velocity = Vector3.ZERO
	angular_velocity = Vector3.ZERO
	global_position = Vector3(0.0, 25.2, 0.0)
	global_rotation = Vector3.ZERO
	sleeping = false
	dry_mass_kg = float(config.get("dry_mass_kg", 700000.0))
	propellant_remaining_kg = float(config.get("propellant_mass_kg", 500000.0)) * configured_propellant_fraction
	mass = dry_mass_kg + propellant_remaining_kg
	for index in range(engine_running.size()):
		engine_running[index] = index < configured_engine_count
	throttle_command = 0.0
	autopilot_phase = "IDLE"
	autopilot_hold_timer_s = 0.0
	autopilot_elapsed_s = 0.0
	touchdown_detected = false
	control_mode = "MANUAL"


func telemetry() -> Dictionary:
	var altitude_m := maxf(global_position.y - 25.0, 0.0)
	var initial_propellant := float(config.get("propellant_mass_kg", 500000.0))
	return {
		"altitude_m": altitude_m,
		"speed_m_s": linear_velocity.length(),
		"vertical_speed_m_s": linear_velocity.y,
		"throttle": throttle_command,
		"thrust_n": current_thrust_n,
		"engines": get_running_engine_count(),
		"engine_states": engine_running.duplicate(),
		"fuel_kg": propellant_remaining_kg,
		"fuel_fraction": propellant_remaining_kg / maxf(initial_propellant, 0.001),
		"mode": control_mode,
		"autopilot_phase": autopilot_phase,
		"touchdown": touchdown_detected,
		"gravity_m_s2": float(atmosphere_settings.get("gravity_m_s2", 9.81)),
		"air_density_kg_m3": FlightModel.air_density(altitude_m, float(atmosphere_settings.get("sea_level_density_kg_m3", 1.225)), float(atmosphere_settings.get("scale_height_m", 8500.0))),
		"mass_kg": mass
	}
