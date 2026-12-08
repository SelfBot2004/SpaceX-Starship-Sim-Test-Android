extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var failures: Array[String] = []
	var packed := load("res://scenes/main.tscn") as PackedScene
	if packed == null:
		push_error("Main scene could not be loaded")
		quit(1)
		return
	var root := packed.instantiate()
	get_root().add_child(root)
	await process_frame
	for node_path in ["FlightView", "TelemetryPanel", "FlightControls", "AdvancedPanel"]:
		if root.get_node_or_null(node_path) == null:
			failures.append("Missing expected UI node: %s" % node_path)
	var action := root.get_node_or_null("FlightControls/ContextAction") as Button
	if action == null or action.text != "IGNITE ENGINES":
		failures.append("Contextual action button did not initialise to IGNITE ENGINES")
	root.call("_on_ignite")
	if action != null and action.text != "ENGAGE AUTOPILOT":
		failures.append("Contextual action offered stage separation prematurely on the launch pad")
	var simulator = root.get("simulator")
	simulator.vehicle.position_m.y = 60000.0
	root.call("_refresh_context_action")
	if action != null and action.text != "SEPARATE STAGE":
		failures.append("Contextual action did not expose stage separation at ascent altitude")
	var joystick := root.get_node_or_null("FlightControls/SteeringJoystick")
	if joystick == null or not joystick.has_signal("steering_changed"):
		failures.append("Two-axis steering joystick or signal is missing")
	else:
		joystick.call("_update_stick", joystick.size * 0.5 + Vector2(0.0, -24.0))
		var pitch_control := root.get("pitch_control") as HSlider
		if pitch_control == null or pitch_control.value <= 0.0:
			failures.append("Upward joystick movement did not command positive pitch")
	if root.get_node("AdvancedPanel").visible:
		failures.append("Advanced panel should be hidden during normal flight")
	var config := ConfigFile.new()
	if config.load("res://project.godot") != OK or int(config.get_value("display", "window/handheld/orientation", -1)) != 1:
		failures.append("Project is not configured for portrait orientation")
	root.queue_free()
	if failures.is_empty():
		print("PASS: mobile two-thumb flight UI smoke test")
		quit(0)
	else:
		for failure in failures:
			push_error(failure)
		quit(1)
