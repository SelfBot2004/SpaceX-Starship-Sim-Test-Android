extends SceneTree

const DemoScene = preload("res://scenes/planar_flight_demo.tscn")

func _initialize() -> void:
	var scene: Node = DemoScene.instantiate()
	root.add_child(scene)
	await process_frame
	if not scene is Node2D:
		push_error("Planar flight demo root must be Node2D.")
		quit(1)
		return
	if scene.get("flight_state") == null:
		push_error("Planar flight scene must create authoritative flight state.")
		quit(1)
	var state = scene.get("flight_state")
	var initial_position: Vector2 = state.position_m
	scene.set("camera_offset", Vector2(120.0, -45.0))
	scene.call("_update_camera_follow", 1.0 / 60.0)
	if not state.position_m.is_equal_approx(initial_position):
		push_error("Camera offset and altitude tracking must not alter simulation state.")
		quit(1)
	scene.set("engine_enabled", true)
	scene.set("throttle", 0.85)
	for _i in range(120):
		scene.call("_simulation_step", 1.0 / 60.0)
	if state.position_m.y <= 0.0:
		push_error("Powered planar test vehicle should gain altitude.")
		quit(1)
		return
	scene._reset_flight()
	scene.set("engine_enabled", true)
	scene.set("throttle", 0.85)
	scene.set("attitude_command", 0.6)
	for _i in range(90):
		scene.call("_simulation_step", 1.0 / 60.0)
	if state.attitude_rad <= 0.0 or state.velocity_m_s.x <= 0.0:
		push_error("Manual pitch command must change physical attitude and downrange velocity.")
		quit(1)
		return
	var state_before_camera: Vector2 = state.position_m
	scene.call("_update_camera_follow", 1.0 / 60.0)
	if not state.position_m.is_equal_approx(state_before_camera):
		push_error("Two-axis camera tracking must not modify physical trajectory.")
		quit(1)
	scene.call("set_flap_commands", 24.0, -18.0, -28.0, 16.0)
	scene.call("_update_vehicle_presentation", 1.0 / 60.0)
	var flap_angles: Array = scene.call("get_flap_angles_degrees")
	if flap_angles.size() != 4 or absf(float(flap_angles[0])) <= 0.01:
		push_error("Four independent Starship flap surfaces must animate from commanded positions.")
		quit(1)
		return
	for _i in range(120):
		scene.call("_update_vehicle_presentation", 1.0 / 60.0)
	flap_angles = scene.call("get_flap_angles_degrees")
	if absf(float(flap_angles[0]) - 24.0) > 0.2 or absf(float(flap_angles[2]) + 28.0) > 0.2:
		push_error("Flap animation must converge smoothly to commanded deflections.")
		quit(1)
		return
	var flicker := float(scene.get("plume_flicker"))
	if flicker < 0.72 or flicker > 1.08:
		push_error("Procedural engine plume flicker must remain inside its bounded visual envelope.")
		quit(1)
		return
	scene._reset_flight()
	if bool(scene.get("engine_enabled")) or state.position_m.length() > 0.001:
		push_error("Planar flight reset must restore the idle state.")
		quit(1)
	print("PASS: planar flight scene, camera isolation, powered ascent, four-flap animation, plume flicker and reset.")
	quit(0)
