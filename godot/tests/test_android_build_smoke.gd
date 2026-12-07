extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var packed := load("res://scenes/main.tscn") as PackedScene
	if packed == null:
		push_error("Android build smoke: main scene failed to load.")
		quit(1)
		return
	var scene := packed.instantiate()
	if scene == null:
		push_error("Android build smoke: main scene failed to instantiate.")
		quit(1)
		return
	root.add_child(scene)
	await process_frame
	await physics_frame
	var required := ["vehicle", "booster", "stack_controller", "hud", "world_store"]
	for property_name in required:
		if scene.get(property_name) == null:
			push_error("Android build smoke: required runtime component is missing: " + property_name)
			scene.queue_free()
			quit(1)
			return
	if scene.get_node_or_null("ActiveLaunchSite") == null:
		push_error("Android build smoke: active launch site did not instantiate.")
		scene.queue_free()
		quit(1)
		return
	print("ANDROID_BUILD_SMOKE_PASS main scene instantiated; Ship, Super Heavy, stack controller, HUD, four-World store and launch site are present.")
	scene.queue_free()
	await process_frame
	quit(0)
