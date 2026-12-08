extends SceneTree

const DemoScene = preload("res://scenes/planar_flight_demo.tscn")

func _initialize() -> void:
	var scene := DemoScene.instantiate()
	root.add_child(scene)
	await process_frame
	if not scene is Node2D:
		push_error("Planar flight demo root must be Node2D.")
		quit(1)
		return
	if scene.flight_state == null:
		push_error("Planar flight scene must create authoritative flight state.")
		quit(1)
	var initial_position: Vector2 = scene.flight_state.position_m
	scene.camera_offset = Vector2(120.0, -45.0)
	if not scene.flight_state.position_m.is_equal_approx(initial_position):
		push_error("Changing presentation camera offset must not alter simulation state.")
		quit(1)
	scene.engine_enabled = true
	scene.throttle = 0.85
	for _i in range(120):
		scene._simulation_step(1.0 / 60.0)
	if scene.flight_state.position_m.y <= 0.0:
		push_error("Powered planar test vehicle should gain altitude.")
		quit(1)
		return
	scene._reset_flight()
	if scene.engine_enabled or scene.flight_state.position_m.length() > 0.001:
		push_error("Planar flight reset must restore the idle state.")
		quit(1)
	print("PASS: planar flight scene, presentation isolation, powered ascent and reset.")
	quit(0)
