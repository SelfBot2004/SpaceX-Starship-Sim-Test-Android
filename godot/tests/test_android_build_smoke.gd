extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var packed := load("res://scenes/main.tscn") as PackedScene
	if packed == null:
		_fail("Main scene failed to load.")
		return
	var scene := packed.instantiate()
	if scene == null:
		_fail("Main scene failed to instantiate.")
		return
	root.add_child(scene)

	# main.gd performs asynchronous setup while it creates the two-stage stack.
	# Wait for the actual runtime components instead of sampling one frame too early.
	var ready := false
	for frame in range(120):
		await process_frame
		await physics_frame
		if scene.get("vehicle") != null and scene.get("booster") != null and scene.get("stack_controller") != null and scene.get("hud") != null and scene.get("world_store") != null:
			ready = true
			break
	if not ready:
		_fail("Main scene did not finish creating Ship, Super Heavy, stack controller, HUD and World store within 120 frames.")
		scene.queue_free()
		return

	var vehicle := scene.get("vehicle") as FlightVehicle
	var booster := scene.get("booster") as SuperHeavyVehicle
	var stack := scene.get("stack_controller") as TwoStageStackController
	var hud := scene.get("hud") as FlightHud
	var worlds := scene.get("world_store") as WorldStore
	if vehicle == null or booster == null or stack == null or hud == null or worlds == null:
		_fail("One or more required runtime components have an invalid type.")
		scene.queue_free()
		return
	if not is_instance_valid(stack.interstage_joint):
		_fail("The Ship/Super Heavy interstage joint is not active.")
		scene.queue_free()
		return
	if scene.get_node_or_null("ActiveLaunchSite/LaunchMount") == null or scene.get("mechazilla") == null:
		_fail("The active launch facility or Mechazilla controller is missing.")
		scene.queue_free()
		return
	if worlds.list_slots().size() != 4 or hud.world_slot_labels.size() != 4:
		_fail("The runtime must expose four independent Worlds.")
		scene.queue_free()
		return
	if vehicle.nozzle_nodes.size() != 6 or vehicle.engine_running.size() != 6:
		_fail("The Ship must expose six configured Raptor engines.")
		scene.queue_free()
		return

	# Exercise a real main-app launch, not only a helper function.
	var initial_booster_y := booster.global_position.y
	var initial_booster_fuel := booster.propellant_remaining_kg
	scene.call("_on_launch_requested")
	for frame in range(180):
		await physics_frame
	var thrust_n := float(stack.last_shared_ascent_result.get("thrust_n", 0.0))
	if thrust_n <= 0.0:
		_fail("Main-app launch did not produce Super Heavy thrust.")
	elif booster.propellant_remaining_kg >= initial_booster_fuel:
		_fail("Super Heavy propellant was not consumed during powered ascent.")
	elif booster.global_position.y <= initial_booster_y + 0.1:
		_fail("The coupled two-stage stack did not lift clear of the launch mount.")
	elif absf(vehicle.linear_velocity.y - booster.linear_velocity.y) >= 0.15:
		_fail("Ship and Super Heavy velocities diverged while the interstage joint was locked.")
	else:
		print("ANDROID_BUILD_SMOKE_PASS scene_ready=true;worlds=4;ship_engines=6;interstage_joint=true;main_app_ascent=true;thrust_n=%.0f;booster_fuel_consumed=true;stack_velocity_coupled=true" % thrust_n)
		scene.queue_free()
		quit(0)
		return
	scene.queue_free()
	quit(1)

func _fail(message: String) -> void:
	push_error("ANDROID_BUILD_SMOKE_FAIL " + message)
	quit(1)
