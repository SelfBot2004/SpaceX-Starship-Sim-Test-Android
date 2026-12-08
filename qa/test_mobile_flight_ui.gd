extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var failures: Array[String] = []
	var packed := load("res://scenes/flight.tscn") as PackedScene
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
	var viewport_size: Vector2 = root.get_viewport_rect().size
	var camera_button := root.get_node_or_null("FlightControls/FlightControlLayout/UtilityRow/CameraMode") as Button
	if camera_button == null:
		failures.append("Camera framing selector is missing from the flight utility row")
	else:
		root.call("_on_cycle_camera_mode")
		if camera_button.text != "CAM CLOSE" or int(root.get("camera_mode_index")) != 1:
			failures.append("Camera selector did not switch to CLOSE framing")
		root.call("_on_cycle_camera_mode")
		if camera_button.text != "CAM WIDE" or int(root.get("camera_mode_index")) != 2:
			failures.append("Camera selector did not switch to WIDE framing")
		root.call("_on_cycle_camera_mode")
		if camera_button.text != "CAM AUTO" or int(root.get("camera_mode_index")) != 0:
			failures.append("Camera selector did not return to AUTO framing")
	var action := root.get_node_or_null("FlightControls/FlightControlLayout/ContextAction") as Button
	if action == null or action.text != "IGNITE ENGINES":
		failures.append("Contextual action button did not initialise to IGNITE ENGINES")
	root.call("_on_ignite")
	if action != null and action.text != "ENGAGE AUTOPILOT":
		failures.append("Contextual action offered stage separation prematurely on the launch pad")
	var simulator = root.get("simulator")
	var throttle_control := root.get("throttle_control") as HSlider
	if throttle_control == null:
		failures.append("Hidden throttle command model is missing")
	else:
		throttle_control.value = 0.2
	root.call("_on_toggle_autopilot")
	root.call("_process", 1.0 / 60.0)
	if not bool(root.get("autopilot_enabled")) or simulator.autopilot.mode == 0:
		failures.append("Standalone autopilot disengaged immediately after its first simulation step")
	root.call("_on_manual_control_changed", 0.5)
	if not simulator.manual_override or simulator.autopilot.mode != 0:
		failures.append("Manual thumb input did not suspend standalone autopilot")
	if throttle_control != null and not is_equal_approx(throttle_control.value, simulator.stack.active_stage().throttle):
		failures.append("Manual joystick takeover did not preserve the autopilot's current engine throttle")
	if throttle_control != null:
		throttle_control.value = 0.2
	root.call("_on_toggle_autopilot")
	root.call("_on_toggle_autopilot")
	if throttle_control != null and not is_equal_approx(throttle_control.value, simulator.stack.active_stage().throttle):
		failures.append("Turning guidance off did not preserve the current engine throttle")
	simulator.vehicle.position_m.y = 60000.0
	var booster_stage = simulator.stack.active_stage()
	booster_stage.engines_ignited = false
	booster_stage.throttle = 0.0
	simulator.vehicle.powered = false
	root.call("_refresh_context_action")
	if action != null and action.text != "SEPARATE STAGE":
		failures.append("Contextual action did not expose stage separation at ascent altitude with engines cut off")
	var dock := root.get_node_or_null("FlightControls") as Control
	if dock == null:
		failures.append("Bottom flight-control dock is missing")
	else:
		var dock_rect := dock.get_global_rect()
		print("MOBILE_DOCK_GEOMETRY viewport=%s rect=%s bottom_gap=%s parent_size=%s offsets=(%s,%s)" % [viewport_size, dock_rect, viewport_size.y - (dock_rect.position.y + dock_rect.size.y), dock.get_parent().size, dock.offset_top, dock.offset_bottom])
		if dock_rect.size.y < 300.0:
			failures.append("Bottom dock is too short for its touch controls")
		if dock_rect.position.y + dock_rect.size.y > viewport_size.y - 20.0:
			failures.append("Bottom dock overlaps the reserved Android navigation margin")
	var action_rect := action.get_global_rect() if action != null else Rect2()
	if action == null or action_rect.size.y < 48.0 or action_rect.size.x < viewport_size.x * 0.75:
		failures.append("Primary contextual action is too small to remain clearly visible and tappable")
	var throttle_up := root.get("throttle_up_button") as Button
	var throttle_down := root.get("throttle_down_button") as Button
	if throttle_up == null or throttle_down == null or throttle_up.size.x < 56.0 or throttle_up.size.y < 56.0 or throttle_down.size.x < 56.0 or throttle_down.size.y < 56.0:
		failures.append("Right-thumb throttle buttons are smaller than the mobile acceptance minimum")
	var joystick := root.get_node_or_null("FlightControls/FlightControlLayout/ThumbControls/SteeringColumn/SteeringJoystick")
	if joystick == null or not joystick.has_signal("steering_changed"):
		failures.append("Two-axis steering joystick or signal is missing")
	else:
		if joystick.size.x < 120.0 or joystick.size.y < 120.0:
			failures.append("Left-thumb joystick target is smaller than the mobile acceptance minimum")
		joystick.call("_update_stick", joystick.size * 0.5 + Vector2(0.0, -24.0))
		var pitch_control := root.get("pitch_control") as HSlider
		if pitch_control == null or pitch_control.value <= 0.0:
			failures.append("Upward joystick movement did not command positive pitch")
	root.call("_on_context_action")
	var upper_stage = simulator.stack.active_stage()
	if upper_stage == null or upper_stage.stage_id != "starship":
		failures.append("Context action failed to hand off to the Starship upper stage")
	elif upper_stage.engines_ignited:
		failures.append("Normal staging unexpectedly ignited the upper stage")
	if throttle_control == null or not is_equal_approx(throttle_control.value, 0.0):
		failures.append("Throttle command was not reset for an unignited upper stage")
	if action != null and action.text != "IGNITE ENGINES":
		failures.append("Context action did not request explicit upper-stage ignition")
	root.call("_on_ignite")
	if action != null and action.text != "START BOOSTER RETURN":
		failures.append("Context action did not expose booster return after upper-stage ignition")
	root.call("_on_booster_return")
	if not simulator.booster_recovery_active:
		failures.append("Booster return did not engage")
	simulator.vehicle.position_m.y = 120000.0
	root.call("_refresh_context_action")
	if action != null and action.text != "ENGAGE SHIP ENTRY":
		failures.append("Context action did not expose ship entry at entry-interface altitude")
	root.call("_on_ship_entry")
	var entry_stage = simulator.stack.active_stage()
	entry_stage.engines_ignited = false
	entry_stage.throttle = 0.0
	simulator.vehicle.powered = false
	var entry_propellant_before: float = entry_stage.propellant_mass_kg
	entry_stage.propellant_mass_kg = 0.0
	root.call("_refresh_context_action")
	if action != null and action.text != "NO PROPELLANT — ENTRY BURN UNAVAILABLE":
		failures.append("Entry guidance did not clearly report an unavailable burn when the ship has no propellant")
	entry_stage.propellant_mass_kg = entry_propellant_before
	simulator.vehicle.velocity_m_s = Vector2(7800.0, 0.0)
	root.call("_refresh_context_action")
	if action != null and action.text != "IGNITE DEORBIT BURN":
		failures.append("Entry guidance did not request explicit ignition when a deorbit burn is required")
	root.call("_on_context_action")
	if not entry_stage.engines_ignited or not simulator.entry_guidance_active:
		failures.append("Deorbit ignition did not start engines while preserving entry guidance")
	if root.get("throttle_readout").text != "AUTO":
		failures.append("Deorbit guidance did not mark the throttle readout as automatic")
	entry_stage.engines_ignited = false
	entry_stage.throttle = 0.0
	simulator.vehicle.powered = false
	simulator.vehicle.position_m.y = 1000.0
	simulator.vehicle.velocity_m_s = Vector2(0.0, -100.0)
	root.call("_refresh_context_action")
	if action != null and action.text != "IGNITE LANDING BURN":
		failures.append("Entry guidance did not request explicit ignition for the landing burn")
	root.call("_on_context_action")
	if not entry_stage.engines_ignited or not simulator.entry_guidance_active:
		failures.append("Landing-burn ignition did not preserve entry guidance")
	if root.get("throttle_readout").text != "AUTO":
		failures.append("Landing guidance did not mark the throttle readout as automatic")
	entry_stage.engines_ignited = false
	entry_stage.throttle = 0.0
	simulator.vehicle.powered = false
	simulator.vehicle.position_m.y = 80.0
	simulator.vehicle.velocity_m_s = Vector2.ZERO
	root.call("_refresh_context_action")
	if action != null and action.text != "ATTEMPT SHIP CATCH":
		failures.append("Ship catch action did not appear near the tower catch envelope")
	simulator.vehicle.position_m.y = 50.0
	simulator.vehicle.velocity_m_s = Vector2.ZERO
	root.call("_on_context_action")
	if not simulator.ship_caught:
		failures.append("Context action failed to accept a valid ship tower catch with ship engines shut down")
	if simulator.entry_guidance_active or simulator.landing_guidance_active or simulator.orbital_guidance_active or simulator.plan_running or simulator.autopilot.mode != 0:
		failures.append("Accepted ship catch did not terminate ship guidance and its flight plan")
	if entry_stage.engines_ignited:
		failures.append("Entry catch action incorrectly re-ignited the ship engines")
	if not simulator.booster_recovery_active:
		failures.append("Ship catch or guidance handoff incorrectly stopped independent booster recovery")
	if action != null and action.text != "SHIP CAUGHT — BOOSTER RETURN ACTIVE":
		failures.append("Main action did not retain independent booster recovery after ship catch")
	var post_catch_simulator = load("res://simulation/flight_simulator.gd").new()
	if not post_catch_simulator.ignite_active_stage(1.0) or not post_catch_simulator.separate_stage():
		failures.append("Post-catch booster recovery test could not create a detached booster")
	post_catch_simulator.vehicle.position_m = Vector2(0.0, 50.0)
	post_catch_simulator.vehicle.velocity_m_s = Vector2.ZERO
	post_catch_simulator.attempt_ship_tower_catch()
	root.set("simulator", post_catch_simulator)
	root.get_node("FlightView").set("simulator", post_catch_simulator)
	root.set("autopilot_enabled", false)
	root.call("_refresh_context_action")
	if action != null and action.text != "START BOOSTER RETURN":
		failures.append("Main action did not offer booster return after the ship was caught first")
	root.call("_on_context_action")
	if not post_catch_simulator.booster_recovery_active:
		failures.append("Main contextual action could not start booster recovery after ship catch")
	var thrustless_post_catch = load("res://simulation/flight_simulator.gd").new()
	if not thrustless_post_catch.ignite_active_stage(1.0) or not thrustless_post_catch.separate_stage():
		failures.append("Thrustless booster UI test could not create a detached booster")
	else:
		thrustless_post_catch.booster_body.thrust_vacuum_n = 0.0
		thrustless_post_catch.vehicle.position_m = Vector2(0.0, 50.0)
		thrustless_post_catch.vehicle.velocity_m_s = Vector2.ZERO
		thrustless_post_catch.attempt_ship_tower_catch()
		root.set("simulator", thrustless_post_catch)
		root.get_node("FlightView").set("simulator", thrustless_post_catch)
		root.call("_refresh_context_action")
		if action != null and action.text != "SHIP CAUGHT — BOOSTER RETURN FAILED":
			failures.append("Main action incorrectly offered booster return with zero available thrust")
	if root.get_node("AdvancedPanel").visible:
		failures.append("Advanced panel should be hidden during normal flight")
	if root.get_node_or_null("ReturnToMenuConfirmation") is not ConfirmationDialog:
		failures.append("Return-to-menu confirmation dialog is missing")
	elif not str(root.get_node("ReturnToMenuConfirmation").dialog_text).contains("Unsaved flight progress"):
		failures.append("Return-to-menu dialog does not warn about losing unsaved flight progress")
	var hot_simulator = load("res://simulation/flight_simulator.gd").new()
	if not hot_simulator.ignite_active_stage(1.0) or not hot_simulator.arm_hot_staging():
		failures.append("Hot-staging setup could not pre-ignite the upper stage")
	root.set("simulator", hot_simulator)
	root.get_node("FlightView").set("simulator", hot_simulator)
	root.set("autopilot_enabled", false)
	throttle_control.value = 1.0
	root.call("_on_separate")
	var hot_upper = hot_simulator.stack.active_stage()
	if hot_upper == null or not hot_upper.engines_ignited:
		failures.append("Hot-stage separation did not preserve upper-stage pre-ignition")
	if hot_upper != null and (not is_equal_approx(hot_upper.throttle, 0.0) or not is_equal_approx(throttle_control.value, 0.0)):
		failures.append("Hot-stage handoff inherited the booster throttle instead of the upper-stage zero-throttle state")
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
