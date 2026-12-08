extends Node3D

const VehicleScene = preload("res://scenes/flight_vehicle.tscn")
const HudScene = preload("res://scripts/flight_hud.gd")
const NavigationScene = preload("res://scripts/asterion_navigation.gd")
const PlanarDemoScene = preload("res://scenes/planar_flight_demo.tscn")

var vehicle: FlightVehicle
var camera: Camera3D
var scene_environment: Environment
var hud: FlightHud
var navigation: AsterionNavigation
var planar_demo: Node
var vehicle_was_frozen_before_planar_demo := false
var review_recorded := false
var flight_paused := false
var shutdown_confirmation: ConfirmationDialog
var engine_confirmation: ConfirmationDialog
var pending_engine_index: int = -1
var telemetry_accumulator: float = 0.0


func _ready() -> void:
	_build_environment()
	vehicle = VehicleScene.instantiate() as FlightVehicle
	vehicle.position = Vector3(0.0, 25.2, 0.0)
	add_child(vehicle)
	_build_camera()
	_build_hud()
	_build_navigation()


func _process(delta: float) -> void:
	if vehicle == null:
		return
	var target_position := vehicle.global_position + Vector3(0.0, 28.0, 92.0)
	camera.global_position = camera.global_position.lerp(target_position, 1.0 - exp(-2.8 * delta))
	camera.look_at(vehicle.global_position + Vector3(0.0, 12.0, 0.0), Vector3.UP)

	telemetry_accumulator += delta
	if telemetry_accumulator >= 0.12:
		telemetry_accumulator = 0.0
		var current_telemetry := vehicle.telemetry()
		hud.update_telemetry(current_telemetry)
		navigation.set_vehicle_data(vehicle.config, current_telemetry)
		if vehicle.touchdown_detected and not review_recorded:
			review_recorded = true
			navigation.set_mission_result(current_telemetry, "LANDED")


func _build_environment() -> void:
	var world := WorldEnvironment.new()
	var environment := Environment.new()
	scene_environment = environment
	environment.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_material := ProceduralSkyMaterial.new()
	sky_material.sky_top_color = Color(0.035, 0.075, 0.13)
	sky_material.sky_horizon_color = Color(0.43, 0.55, 0.66)
	sky_material.ground_bottom_color = Color(0.055, 0.065, 0.075)
	sky_material.ground_horizon_color = Color(0.28, 0.32, 0.36)
	sky.sky_material = sky_material
	environment.sky = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.55, 0.62, 0.72)
	environment.ambient_light_energy = 0.55
	world.environment = environment
	add_child(world)

	var sunlight := DirectionalLight3D.new()
	sunlight.rotation_degrees = Vector3(-48.0, -32.0, 0.0)
	sunlight.light_energy = 1.15
	sunlight.shadow_enabled = true
	add_child(sunlight)

	var ground_body := StaticBody3D.new()
	ground_body.name = "Ground"
	var ground_shape := CollisionShape3D.new()
	ground_shape.shape = WorldBoundaryShape3D.new()
	ground_body.add_child(ground_shape)
	add_child(ground_body)

	var ground := MeshInstance3D.new()
	var ground_mesh := PlaneMesh.new()
	ground_mesh.size = Vector2(5000.0, 5000.0)
	ground.mesh = ground_mesh
	var ground_material := StandardMaterial3D.new()
	ground_material.albedo_color = Color(0.12, 0.15, 0.16)
	ground_material.roughness = 0.95
	ground.material_override = ground_material
	ground.position.y = -0.05
	add_child(ground)

	var pad := MeshInstance3D.new()
	var pad_mesh := CylinderMesh.new()
	pad_mesh.top_radius = 15.0
	pad_mesh.bottom_radius = 15.0
	pad_mesh.height = 0.5
	pad.mesh = pad_mesh
	pad.position.y = -0.25
	var pad_material := StandardMaterial3D.new()
	pad_material.albedo_color = Color(0.22, 0.24, 0.26)
	pad_material.metallic = 0.25
	pad_material.roughness = 0.72
	pad.material_override = pad_material
	add_child(pad)


func _build_camera() -> void:
	camera = Camera3D.new()
	camera.position = Vector3(0.0, 53.0, 92.0)
	camera.fov = 55.0
	camera.current = true
	add_child(camera)
	camera.look_at(Vector3(0.0, 25.0, 0.0), Vector3.UP)


func _build_hud() -> void:
	hud = HudScene.new() as FlightHud
	add_child(hud)
	hud.throttle_changed.connect(vehicle.set_throttle)
	hud.attitude_changed.connect(vehicle.set_attitude_commands)
	hud.control_mode_changed.connect(vehicle.set_control_mode)
	hud.engine_shutdown_requested.connect(_confirm_engine_shutdown)
	hud.auto_test_flight_requested.connect(_start_auto_test_flight)
	hud.auto_landing_requested.connect(_start_auto_landing)
	hud.atmosphere_settings_changed.connect(_apply_atmosphere_settings)
	hud.reset_flight_requested.connect(_reset_test_flight)
	hud.set_atmosphere_settings(vehicle.atmosphere_settings)
	hud.engine_toggle_requested.connect(_confirm_engine_toggle)
	hud.visible = false
	hud.pause_requested.connect(_toggle_flight_pause)

	shutdown_confirmation = ConfirmationDialog.new()
	shutdown_confirmation.title = "Engine shutdown"
	shutdown_confirmation.dialog_text = "Shut down all running engines? The vehicle will lose powered thrust."
	shutdown_confirmation.confirmed.connect(vehicle.shutdown_all_engines)
	add_child(shutdown_confirmation)

	engine_confirmation = ConfirmationDialog.new()
	engine_confirmation.title = "Engine control"
	engine_confirmation.confirmed.connect(_apply_engine_toggle)
	add_child(engine_confirmation)


func _build_navigation() -> void:
	navigation = NavigationScene.new() as AsterionNavigation
	add_child(navigation)
	navigation.flight_requested.connect(_enter_manual_flight)
	navigation.resume_flight_requested.connect(_resume_flight)
	navigation.automated_flight_requested.connect(_start_auto_test_flight)
	navigation.planned_flight_requested.connect(_start_planned_flight)
	navigation.build_configuration_changed.connect(vehicle.apply_build_configuration)
	navigation.return_to_hangar_requested.connect(_leave_flight)
	navigation.planar_demo_requested.connect(_open_planar_demo)
	navigation.set_vehicle_data(vehicle.config, vehicle.telemetry())


func _enter_manual_flight() -> void:
	Engine.time_scale = 1.0
	flight_paused = false
	hud.set_pause_state(false)
	review_recorded = false
	navigation.set_mission_result({}, "IN PROGRESS")
	hud.visible = true


func _resume_flight() -> void:
	hud.visible = true


func _toggle_flight_pause() -> void:
	flight_paused = not flight_paused
	Engine.time_scale = 0.0 if flight_paused else 1.0
	hud.set_pause_state(flight_paused)


func _leave_flight() -> void:
	Engine.time_scale = 1.0
	flight_paused = false
	hud.set_pause_state(false)
	var result := vehicle.telemetry()
	var status := "LANDED" if vehicle.touchdown_detected else "IN PROGRESS / EXITED"
	navigation.set_mission_result(result, status)
	review_recorded = vehicle.touchdown_detected
	hud.visible = false


func _confirm_engine_shutdown() -> void:
	shutdown_confirmation.popup_centered()


func _confirm_engine_toggle(index: int) -> void:
	pending_engine_index = index
	var next_state := not vehicle.is_engine_running(index)
	engine_confirmation.dialog_text = ("Restart" if next_state else "Shut down") + " engine %d?" % (index + 1)
	if next_state and vehicle.propellant_remaining_kg <= 0.0:
		engine_confirmation.dialog_text = "No propellant remains. Engine restart is unavailable."
		engine_confirmation.get_ok_button().disabled = true
	else:
		engine_confirmation.get_ok_button().disabled = false
	engine_confirmation.popup_centered()


func _apply_engine_toggle() -> void:
	if pending_engine_index >= 0:
		vehicle.set_engine_running(pending_engine_index, not vehicle.is_engine_running(pending_engine_index))
	pending_engine_index = -1


func _start_auto_test_flight() -> void:
	Engine.time_scale = 1.0
	flight_paused = false
	hud.set_pause_state(false)
	review_recorded = false
	hud.visible = true
	navigation.set_mission_result({}, "RUNNING AUTOMATED PROFILE")
	vehicle.reset_flight_test()
	vehicle.start_automated_test_flight()

func _start_planned_flight(plan: Dictionary, automated: bool) -> void:
	Engine.time_scale = 1.0
	flight_paused = false
	hud.set_pause_state(false)
	review_recorded = false
	vehicle.reset_flight_test()
	vehicle.set_autopilot_target_altitude(float(plan.get("target_altitude_m", 180.0)))
	hud.visible = true
	navigation.set_mission_result({}, "PLANNED FLIGHT IN PROGRESS")
	if automated:
		vehicle.start_automated_test_flight(float(plan.get("target_altitude_m", 180.0)))
	else:
		vehicle.set_control_mode("MANUAL")

func _start_auto_landing() -> void:
	vehicle.request_automated_landing()


func _reset_test_flight() -> void:
	vehicle.reset_flight_test()


func _apply_atmosphere_settings(settings: Dictionary) -> void:
	vehicle.set_atmosphere_settings(settings)
	var density := float(settings.get("sea_level_density_kg_m3", 1.225))
	if scene_environment != null:
		scene_environment.fog_enabled = density > 0.4
		scene_environment.fog_density = clampf((density - 0.4) * 0.00035, 0.0, 0.00055)


func _open_planar_demo() -> void:
	if planar_demo != null:
		return
	Engine.time_scale = 1.0
	vehicle_was_frozen_before_planar_demo = vehicle.freeze
	vehicle.freeze = true
	hud.visible = false
	navigation.visible = false
	planar_demo = PlanarDemoScene.instantiate()
	planar_demo.connect("exit_requested", _close_planar_demo)
	get_tree().root.add_child(planar_demo)


func _close_planar_demo() -> void:
	if planar_demo != null:
		planar_demo.queue_free()
		planar_demo = null
	vehicle.freeze = vehicle_was_frozen_before_planar_demo
	navigation.visible = true
	navigation.show_page("HANGAR")
