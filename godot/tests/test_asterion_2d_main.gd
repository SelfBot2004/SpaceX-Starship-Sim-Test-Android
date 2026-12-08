extends SceneTree

const MainScene = preload("res://scenes/asterion_2d_main.tscn")

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var scene: Node = MainScene.instantiate()
	root.add_child(scene)
	await process_frame
	if not scene is Node2D:
		push_error("Asterion's configured main scene must be a 2D root.")
		quit(1)
		return
	if scene.find_children("*", "Node3D", true, false).size() > 0:
		push_error("The new Asterion main scene must not instantiate 3D world nodes.")
		quit(1)
		return
	var navigation = scene.get("navigation")
	if navigation == null or not bool(navigation.get("planar_runtime_mode")):
		push_error("Asterion main scene must create the navigation shell in planar runtime mode.")
		quit(1)
		return
	var config: Dictionary = scene.get("vehicle_config")
	if config.is_empty():
		push_error("Asterion main scene must provide a valid data-driven test vehicle configuration.")
		quit(1)
		return
	navigation.call("show_page", "PLANNER")
	if str(navigation.get("current_page")) != "PLANNER":
		push_error("The Flight Planner must be reachable from the 2D main scene.")
		quit(1)
		return
	scene.call("_open_planar_demo")
	await process_frame
	if scene.get("planar_demo") == null or bool(navigation.get("visible")):
		push_error("The Hangar must open the side-on planar flight scene.")
		quit(1)
		return
	scene.call("_close_planar_demo")
	await process_frame
	if scene.get("planar_demo") != null or not bool(navigation.get("visible")):
		push_error("Returning from planar flight must restore the Hangar.")
		quit(1)
		return
	print("PASS: Asterion 2D main scene, planner navigation and planar flight handoff.")
	quit(0)
