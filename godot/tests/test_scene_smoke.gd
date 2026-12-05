extends SceneTree

func _initialize() -> void:
	call_deferred("_run_smoke_test")


func _run_smoke_test() -> void:
	var packed := load("res://scenes/main.tscn") as PackedScene
	if packed == null:
		push_error("Main scene could not be loaded.")
		quit(1)
		return

	var scene := packed.instantiate()
	root.add_child(scene)
	await process_frame
	await physics_frame

	var vehicle := scene.get("vehicle") as FlightVehicle
	var hud := scene.get("hud") as FlightHud
	if vehicle == null:
		push_error("Main scene did not create a FlightVehicle.")
		quit(1)
		return
	if hud == null:
		push_error("Main scene did not create a FlightHud.")
		quit(1)
		return
	if vehicle.nozzle_nodes.size() != 6:
		push_error("Prototype vehicle should create six configured engine nozzles.")
		quit(1)
		return
	if vehicle.engine_running.size() != 6:
		push_error("Prototype engine state array should contain six engines.")
		quit(1)
		return

	var initial_mass := vehicle.mass
	vehicle.set_throttle(1.0)
	await physics_frame
	if vehicle.current_thrust_n <= 0.0:
		push_error("Throttle command did not produce thrust.")
		quit(1)
		return
	if vehicle.propellant_remaining_kg >= 450000.0:
		push_error("Propellant did not decrease during powered operation.")
		quit(1)
		return
	if vehicle.mass >= initial_mass:
		push_error("Vehicle mass did not decrease as propellant was consumed.")
		quit(1)
		return

	var launch_start_y := vehicle.global_position.y
	for frame in range(180):
		await physics_frame
	if vehicle.global_position.y <= launch_start_y + 0.1:
		push_error("Powered 3D physics test did not lift the vehicle clear of the pad.")
		quit(1)
		return

	vehicle.set_engine_running(0, false)
	if vehicle.get_running_engine_count() != 5:
		push_error("Individual engine shutdown did not update engine state.")
		quit(1)
		return

	print("PASS: main scene, HUD, vehicle, six engines, thrust and variable-mass smoke test.")
	quit(0)
