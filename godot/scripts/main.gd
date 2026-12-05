extends Node3D

const VehicleScene = preload("res://scenes/flight_vehicle.tscn")
const HudScene = preload("res://scripts/flight_hud.gd")
var vehicle: FlightVehicle
var camera: Camera3D
var scene_environment: Environment
var hud: FlightHud
var telemetry_accumulator := 0.0

func _ready() -> void:
	_build_environment()
	vehicle = VehicleScene.instantiate() as FlightVehicle
	vehicle.position = Vector3(0.0,25.2,0.0)
	add_child(vehicle)
	_build_camera()
	_build_hud()

func _process(delta: float) -> void:
	if vehicle == null: return
	var target := vehicle.global_position + Vector3(0.0,30.0,105.0)
	camera.global_position = camera.global_position.lerp(target,1.0-exp(-2.0*delta))
	camera.look_at(vehicle.global_position+Vector3(0.0,8.0,0.0),Vector3.UP)
	telemetry_accumulator += delta
	if telemetry_accumulator >= 0.12:
		telemetry_accumulator = 0.0
		hud.update_telemetry(vehicle.telemetry())

func _build_environment() -> void:
	var world := WorldEnvironment.new()
	var env := Environment.new()
	scene_environment = env
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sm := ProceduralSkyMaterial.new()
	sm.sky_top_color = Color(0.035,0.075,0.13)
	sm.sky_horizon_color = Color(0.43,0.55,0.66)
	sm.ground_bottom_color = Color(0.055,0.065,0.075)
	sm.ground_horizon_color = Color(0.28,0.32,0.36)
	sky.sky_material = sm
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.55,0.62,0.72)
	env.ambient_light_energy = 0.6
	world.environment = env
	add_child(world)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48.0,-32.0,0.0)
	sun.light_energy = 1.2
	sun.shadow_enabled = true
	add_child(sun)
	var ground_body := StaticBody3D.new()
	var ground_shape := CollisionShape3D.new()
	ground_shape.shape = WorldBoundaryShape3D.new()
	ground_body.add_child(ground_shape)
	add_child(ground_body)
	var ground := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(6000.0,6000.0)
	ground.mesh = plane
	var gm := StandardMaterial3D.new()
	gm.albedo_color = Color(0.15,0.17,0.18)
	gm.roughness = 0.96
	ground.material_override = gm
	ground.position.y = -0.1
	add_child(ground)
	var pad := MeshInstance3D.new()
	var pad_mesh := CylinderMesh.new()
	pad_mesh.top_radius = 20.0
	pad_mesh.bottom_radius = 20.0
	pad_mesh.height = 0.35
	pad.mesh = pad_mesh
	pad.position.y = -0.2
	var pm := StandardMaterial3D.new()
	pm.albedo_color = Color(0.22,0.24,0.26)
	pm.metallic = 0.2
	pm.roughness = 0.75
	pad.material_override = pm
	add_child(pad)
	# High-contrast landing bullseye / spawn-point detector.
	for radius in [12.0,8.0,4.0]:
		var ring := MeshInstance3D.new()
		var rm := TorusMesh.new()
		rm.inner_radius = radius-0.12
		rm.outer_radius = radius+0.12
		rm.ring_segments = 48
		ring.mesh = rm
		ring.rotation.x = PI/2.0
		ring.position.y = 0.12
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(1.0,0.38,0.08)
		mat.emission_enabled = true
		mat.emission = Color(1.0,0.18,0.02)
		mat.emission_energy_multiplier = 0.8
		ring.material_override = mat
		add_child(ring)
	var cross_mat := StandardMaterial3D.new()
	cross_mat.albedo_color = Color(0.92,0.92,0.92)
	for axis in [Vector3(1.0,0.0,0.0),Vector3(0.0,0.0,1.0)]:
		var line := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = Vector3(16.0,0.08,0.18) if axis.x > 0.0 else Vector3(0.18,0.08,16.0)
		line.mesh = box
		line.position.y = 0.13
		line.material_override = cross_mat
		add_child(line)

func _build_camera() -> void:
	camera = Camera3D.new()
	camera.position = Vector3(0.0,55.0,105.0)
	camera.fov = 58.0
	camera.current = true
	add_child(camera)
	camera.look_at(Vector3(0.0,25.0,0.0),Vector3.UP)

func _build_hud() -> void:
	hud = HudScene.new() as FlightHud
	add_child(hud)
	hud.throttle_changed.connect(vehicle.set_throttle)
	hud.attitude_changed.connect(vehicle.set_attitude_commands)
	hud.control_mode_changed.connect(vehicle.set_control_mode)
	hud.engine_shutdown_requested.connect(vehicle.shutdown_all_engines)
	hud.auto_test_flight_requested.connect(vehicle.start_automated_test_flight)
	hud.auto_landing_requested.connect(vehicle.request_automated_landing)
	hud.atmosphere_settings_changed.connect(_apply_atmosphere_settings)
	hud.reset_flight_requested.connect(vehicle.reset_flight_test)
	hud.engine_toggle_requested.connect(_toggle_engine)
	hud.set_atmosphere_settings(vehicle.atmosphere_settings)

func _toggle_engine(index: int) -> void:
	vehicle.set_engine_running(index,not vehicle.is_engine_running(index))

func _apply_atmosphere_settings(settings: Dictionary) -> void:
	vehicle.set_atmosphere_settings(settings)
	var density := float(settings.get("sea_level_density_kg_m3",1.225))
	scene_environment.fog_enabled = density > 0.4
	scene_environment.fog_density = clampf((density-0.4)*0.00035,0.0,0.00055)
