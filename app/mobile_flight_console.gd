extends "res://app/bootstrap.gd"
## Portrait-first two-thumb console. The base bootstrap retains simulation and QA actions.

const MobileJoystickScript = preload("res://app/mobile_joystick.gd")

var joystick
var throttle_readout: Label
var throttle_up_button: Button
var throttle_down_button: Button
var main_action_button: Button
var advanced_panel: PanelContainer
var throttle_direction := 0.0
var camera_mode_index := 0
var camera_mode_button: Button
var menu_confirm_dialog: ConfirmationDialog
var guidance_button: Button

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		throttle_direction = 0.0
		fixed_step_accumulator = 0.0
		if joystick != null:
			joystick.call("_reset_stick", true)
		if pitch_control != null:
			pitch_control.value = 0.0
		if roll_control != null:
			roll_control.value = 0.0
		if what == NOTIFICATION_APPLICATION_PAUSED and not simulation_paused:
			_on_toggle_pause()
	super._notification(what)

func _build_playable_console() -> void:
	var old_center := get_node_or_null("Center")
	if old_center != null:
		remove_child(old_center)
		old_center.queue_free()
	flight_view = Control.new()
	flight_view.name = "FlightView"
	flight_view.set_script(FlightViewScript)
	flight_view.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	flight_view.set("simulator", simulator)
	add_child(flight_view)

	# Hidden model controls preserve the existing simulation input contract.
	throttle_control = _make_hidden_slider(0.0, 1.0, 0.0)
	pitch_control = _make_hidden_slider(-90.0, 90.0, 0.0)
	gimbal_control = _make_hidden_slider(-5.0, 5.0, 0.0)
	roll_control = _make_hidden_slider(-1.0, 1.0, 0.0)

	_build_hud()
	_build_flight_dock()
	_build_advanced_panel()
	_layout_mobile_ui()
	_refresh_context_action()

func _make_hidden_slider(minimum: float, maximum: float, initial: float) -> HSlider:
	var slider := HSlider.new()
	slider.min_value = minimum
	slider.max_value = maximum
	slider.value = initial
	slider.visible = false
	add_child(slider)
	return slider

func _build_hud() -> void:
	var panel := PanelContainer.new()
	panel.name = "TelemetryPanel"
	panel.add_theme_stylebox_override("panel", _panel_style(0.94))
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 2)
	panel.add_child(box)
	var heading := Label.new()
	heading.text = "ASTERION  /  FLIGHT TEST"
	heading.add_theme_font_size_override("font_size", 15)
	heading.add_theme_color_override("font_color", Color(0.91, 0.93, 0.95))
	box.add_child(heading)
	telemetry_label = Label.new()
	telemetry_label.text = "T+ 0.0s   ALT 0m   SPEED 0m/s"
	telemetry_label.add_theme_font_size_override("font_size", 13)
	telemetry_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(telemetry_label)
	orbit_label = Label.new()
	orbit_label.text = "ORBIT: NOT ESTABLISHED"
	orbit_label.add_theme_font_size_override("font_size", 11)
	box.add_child(orbit_label)
	status_label = Label.new()
	status_label.text = "PAD READY — IGNITE ENGINES"
	status_label.add_theme_font_size_override("font_size", 11)
	status_label.add_theme_color_override("font_color", Color(0.78, 0.82, 0.86))
	status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(status_label)

func _build_flight_dock() -> void:
	var dock := PanelContainer.new()
	dock.name = "FlightControls"
	dock.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	dock.offset_left = 10
	dock.offset_top = -292
	dock.offset_right = -10
	dock.offset_bottom = -18
	dock.add_theme_stylebox_override("panel", _panel_style(0.97))
	add_child(dock)
	var layout := VBoxContainer.new()
	layout.name = "FlightControlLayout"
	layout.add_theme_constant_override("separation", 7)
	dock.add_child(layout)

	main_action_button = Button.new()
	main_action_button.name = "ContextAction"
	main_action_button.text = "IGNITE ENGINES"
	main_action_button.custom_minimum_size = Vector2(0, 54)
	main_action_button.add_theme_font_size_override("font_size", 18)
	_style_button(main_action_button, true)
	main_action_button.pressed.connect(_on_context_action)
	layout.add_child(main_action_button)

	var thumb_row := HBoxContainer.new()
	thumb_row.name = "ThumbControls"
	thumb_row.add_theme_constant_override("separation", 12)
	thumb_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	layout.add_child(thumb_row)

	var steering_column := VBoxContainer.new()
	steering_column.name = "SteeringColumn"
	steering_column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	steering_column.size_flags_stretch_ratio = 1.0
	steering_column.alignment = BoxContainer.ALIGNMENT_CENTER
	thumb_row.add_child(steering_column)
	var steering_label := Label.new()
	steering_label.text = "PITCH + ROLL  /  LEFT THUMB"
	steering_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	steering_label.add_theme_font_size_override("font_size", 10)
	steering_column.add_child(steering_label)
	joystick = Control.new()
	joystick.name = "SteeringJoystick"
	joystick.set_script(MobileJoystickScript)
	joystick.custom_minimum_size = Vector2(136, 136)
	joystick.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	joystick.steering_changed.connect(_on_joystick_changed)
	steering_column.add_child(joystick)

	var throttle_column := VBoxContainer.new()
	throttle_column.name = "ThrottleColumn"
	throttle_column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	throttle_column.size_flags_stretch_ratio = 1.0
	throttle_column.alignment = BoxContainer.ALIGNMENT_CENTER
	thumb_row.add_child(throttle_column)
	var throttle_title := Label.new()
	throttle_title.text = "THROTTLE  /  RIGHT THUMB"
	throttle_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	throttle_title.add_theme_font_size_override("font_size", 10)
	throttle_column.add_child(throttle_title)
	throttle_readout = Label.new()
	throttle_readout.text = "0%"
	throttle_readout.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	throttle_readout.add_theme_font_size_override("font_size", 22)
	throttle_column.add_child(throttle_readout)
	var throttle_buttons := HBoxContainer.new()
	throttle_buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	throttle_buttons.add_theme_constant_override("separation", 10)
	throttle_column.add_child(throttle_buttons)
	throttle_down_button = Button.new()
	throttle_down_button.text = "−"
	throttle_down_button.custom_minimum_size = Vector2(62, 62)
	throttle_down_button.add_theme_font_size_override("font_size", 28)
	_style_button(throttle_down_button)
	throttle_down_button.button_down.connect(func() -> void: throttle_direction = -1.0)
	throttle_down_button.button_up.connect(func() -> void: throttle_direction = 0.0)
	throttle_buttons.add_child(throttle_down_button)
	throttle_up_button = Button.new()
	throttle_up_button.text = "+"
	throttle_up_button.custom_minimum_size = Vector2(62, 62)
	throttle_up_button.add_theme_font_size_override("font_size", 28)
	_style_button(throttle_up_button)
	throttle_up_button.button_down.connect(func() -> void: throttle_direction = 1.0)
	throttle_up_button.button_up.connect(func() -> void: throttle_direction = 0.0)
	throttle_buttons.add_child(throttle_up_button)
	var hold_hint := Label.new()
	hold_hint.text = "HOLD TO ADJUST"
	hold_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hold_hint.add_theme_font_size_override("font_size", 10)
	throttle_column.add_child(hold_hint)

	var utility_row := HBoxContainer.new()
	utility_row.name = "UtilityRow"
	utility_row.add_theme_constant_override("separation", 6)
	layout.add_child(utility_row)
	pause_button = _utility_button(utility_row, "PAUSE", _on_toggle_pause)
	guidance_button = _utility_button(utility_row, "GUIDANCE", _on_toggle_autopilot)
	time_warp_button = _utility_button(utility_row, "TIME 1X", _on_cycle_time_warp)
	camera_mode_button = _utility_button(utility_row, "CAM AUTO", _on_cycle_camera_mode)
	camera_mode_button.name = "CameraMode"
	camera_mode_button.custom_minimum_size.x = 76
	var more_button := _utility_button(utility_row, "MORE", _toggle_advanced_panel)
	more_button.custom_minimum_size.x = 62

func _utility_button(parent: Container, caption: String, callback: Callable) -> Button:
	var button := Button.new()
	button.text = caption
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.custom_minimum_size = Vector2(0, 42)
	button.add_theme_font_size_override("font_size", 11)
	_style_button(button)
	button.pressed.connect(callback)
	parent.add_child(button)
	return button

func _build_advanced_panel() -> void:
	advanced_panel = PanelContainer.new()
	advanced_panel.name = "AdvancedPanel"
	advanced_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	advanced_panel.offset_left = 12
	advanced_panel.offset_top = 116
	advanced_panel.offset_right = -12
	advanced_panel.offset_bottom = -318
	advanced_panel.add_theme_stylebox_override("panel", _panel_style(0.99))
	advanced_panel.visible = false
	add_child(advanced_panel)
	var outer := VBoxContainer.new()
	outer.add_theme_constant_override("separation", 6)
	advanced_panel.add_child(outer)
	var heading_row := HBoxContainer.new()
	outer.add_child(heading_row)
	var heading := Label.new()
	heading.text = "FLIGHT SETUP  /  ADVANCED CONTROLS"
	heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	heading.add_theme_font_size_override("font_size", 14)
	heading_row.add_child(heading)
	var close_button := Button.new()
	close_button.text = "CLOSE"
	_style_button(close_button)
	close_button.pressed.connect(_toggle_advanced_panel)
	heading_row.add_child(close_button)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	outer.add_child(scroll)
	var controls := VBoxContainer.new()
	controls.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	controls.add_theme_constant_override("separation", 7)
	scroll.add_child(controls)

	var vehicle_row := HFlowContainer.new()
	controls.add_child(vehicle_row)
	rocket_input = OptionButton.new()
	rocket_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vehicle_row.add_child(rocket_input)
	launchpad_input = OptionButton.new()
	launchpad_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vehicle_row.add_child(launchpad_input)
	mission_profile_input = OptionButton.new()
	mission_profile_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vehicle_row.add_child(mission_profile_input)
	_populate_content_selectors()
	rocket_input.item_selected.connect(_on_rocket_selected)
	launchpad_input.item_selected.connect(_on_launchpad_selected)
	mission_profile_input.item_selected.connect(_on_mission_profile_selected)
	_apply_selected_configuration()

	var advanced_actions := HFlowContainer.new()
	controls.add_child(advanced_actions)
	engine_button = _add_button(advanced_actions, "IGNITE", _on_ignite)
	_add_button(advanced_actions, "HOT STAGE", _on_hot_stage)
	_add_button(advanced_actions, "SEPARATE", _on_separate)
	_add_button(advanced_actions, "FLIGHT PLAN", _on_start_flight_plan)
	_add_button(advanced_actions, "SHIP ENTRY", _on_ship_entry)
	_add_button(advanced_actions, "BOOSTER RETURN", _on_booster_return)
	_add_button(advanced_actions, "SHIP CATCH", _on_ship_tower_catch)
	_add_button(advanced_actions, "BOOSTER CATCH", _on_booster_tower_catch)
	_add_button(advanced_actions, "ENGINE OUT", _on_engine_out)
	_add_button(advanced_actions, "SAVE FLIGHT", _on_save_flight)
	_add_button(advanced_actions, "LOAD FLIGHT", _on_load_flight)
	_add_button(advanced_actions, "RESET", _on_reset)

	var tower_row := HFlowContainer.new()
	controls.add_child(tower_row)
	ship_tower_input = OptionButton.new()
	ship_tower_input.add_item("PAD 1 / TOWER 1")
	ship_tower_input.add_item("PAD 2 / TOWER 2")
	ship_tower_input.select(1)
	ship_tower_input.item_selected.connect(_on_ship_tower_selected)
	tower_row.add_child(ship_tower_input)
	booster_tower_input = OptionButton.new()
	booster_tower_input.add_item("PAD 1 / TOWER 1")
	booster_tower_input.add_item("PAD 2 / TOWER 2")
	booster_tower_input.select(1)
	booster_tower_input.item_selected.connect(_on_booster_tower_selected)
	tower_row.add_child(booster_tower_input)
	_sync_tower_selection_controls()

	var scenario_row := HFlowContainer.new()
	controls.add_child(scenario_row)
	test_scenario_input = OptionButton.new()
	test_scenario_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for scenario in test_scenario_registry.scenario_list():
		test_scenario_input.add_item(str(scenario.get("title", scenario.get("id", "Scenario"))))
		test_scenario_input.set_item_metadata(test_scenario_input.item_count - 1, str(scenario.get("id", "")))
	if test_scenario_input.item_count > 0:
		test_scenario_input.select(0)
	test_scenario_input.item_selected.connect(_on_test_scenario_selected)
	scenario_row.add_child(test_scenario_input)
	_add_button(scenario_row, "LOAD QA", _on_load_test_scenario)
	_add_button(scenario_row, "RESET QA", _on_reset_test_scenario)

	var plan_editor := VBoxContainer.new()
	controls.add_child(plan_editor)
	var plan_row := HFlowContainer.new()
	plan_editor.add_child(plan_row)
	plan_step_input = SpinBox.new()
	plan_step_input.min_value = 1
	plan_step_input.max_value = maxi(1, simulator.flight_plan.steps.size())
	plan_step_input.step = 1
	plan_step_input.value = 1
	plan_step_input.custom_minimum_size = Vector2(72, 0)
	plan_row.add_child(plan_step_input)
	plan_action_input = OptionButton.new()
	for action in FlightPlanModel.SUPPORTED_ACTIONS:
		plan_action_input.add_item(str(action))
	plan_action_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	plan_row.add_child(plan_action_input)
	plan_step_input.value_changed.connect(_on_plan_step_selected)
	var plan_edit_row := HFlowContainer.new()
	plan_editor.add_child(plan_edit_row)
	plan_altitude_input = SpinBox.new()
	plan_altitude_input.min_value = 0
	plan_altitude_input.max_value = 2000000
	plan_altitude_input.step = 1000
	plan_altitude_input.value = 1500
	plan_altitude_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	plan_edit_row.add_child(plan_altitude_input)
	_add_button(plan_edit_row, "APPLY", _on_apply_plan_step)
	_add_button(plan_edit_row, "SAVE PLAN", _on_save_plan)
	_add_button(plan_edit_row, "LOAD PLAN", _on_load_plan)
	_on_plan_step_selected(plan_step_input.value)

	var fine_controls := HFlowContainer.new()
	controls.add_child(fine_controls)
	gimbal_control = _add_slider(fine_controls, "GIMBAL", -5.0, 5.0, 0.0, "°")
	roll_control = _add_slider(fine_controls, "AXIAL ROLL", -1.0, 1.0, 0.0, " rate")
	gimbal_control.value_changed.connect(_on_gimbal_changed)
	roll_control.value_changed.connect(_on_manual_control_changed)
	_add_button(controls, "RESET FLIGHT", _on_reset)
	_add_button(controls, "RETURN TO MAIN MENU", _on_return_to_main_menu)

	menu_confirm_dialog = ConfirmationDialog.new()
	menu_confirm_dialog.name = "ReturnToMenuConfirmation"
	menu_confirm_dialog.title = "Return to Main Menu"
	menu_confirm_dialog.dialog_text = "Return to the main menu? Unsaved flight progress will be lost."
	menu_confirm_dialog.confirmed.connect(_confirm_return_to_main_menu)
	add_child(menu_confirm_dialog)

func _panel_style(alpha: float = 0.96) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.063, 0.082, 0.106, alpha)
	style.border_color = Color(0.40, 0.45, 0.50, 0.8)
	style.set_border_width_all(1)
	style.set_corner_radius_all(12)
	style.set_content_margin_all(10)
	return style

func _style_button(button: Button, primary: bool = false) -> void:
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0.32, 0.36, 0.40, 0.98) if primary else Color(0.13, 0.16, 0.20, 0.98)
	normal.border_color = Color(0.72, 0.76, 0.80, 0.85)
	normal.set_border_width_all(1)
	normal.set_corner_radius_all(10)
	normal.set_content_margin_all(8)
	var pressed := normal.duplicate() as StyleBoxFlat
	pressed.bg_color = Color(0.43, 0.47, 0.51, 1.0)
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", normal)
	button.add_theme_stylebox_override("pressed", pressed)
	button.add_theme_color_override("font_color", Color(0.91, 0.93, 0.95))
	button.add_theme_color_override("font_hover_color", Color(1.0, 1.0, 1.0))
	button.add_theme_color_override("font_pressed_color", Color(1.0, 1.0, 1.0))

func _layout_mobile_ui() -> void:
	var viewport_size := get_viewport_rect().size
	if viewport_size.x <= 0.0 or viewport_size.y <= 0.0:
		return
	var side := 12.0 if viewport_size.x >= 600.0 else 8.0
	var top := 28.0
	# Reserve a wider Android gesture/navigation inset beneath the thumb dock.
	var bottom := 52.0
	var hud := get_node_or_null("TelemetryPanel") as PanelContainer
	var dock := get_node_or_null("FlightControls") as PanelContainer
	var hud_height := 110.0 if viewport_size.x < 600.0 else 92.0
	var dock_height := clampf(viewport_size.y * 0.255, 310.0, 326.0)
	if dock != null:
		# Container children can impose a minimum height larger than the nominal
		# responsive target. Measure that minimum before anchoring to the safe area.
		dock_height = maxf(dock_height, dock.get_combined_minimum_size().y)
	if hud != null:
		hud.position = Vector2(side, top)
		hud.size = Vector2(viewport_size.x - side * 2.0, hud_height)
	if dock != null:
		dock.offset_left = side
		dock.offset_top = -dock_height - bottom
		dock.offset_right = -side
		dock.offset_bottom = -bottom
	if advanced_panel != null:
		advanced_panel.offset_left = side
		advanced_panel.offset_top = top + hud_height + 8.0
		advanced_panel.offset_right = -side
		advanced_panel.offset_bottom = -dock_height - bottom - 8.0

func _process(delta: float) -> void:
	if throttle_direction != 0.0 and not simulation_paused:
		var old_value := throttle_control.value
		throttle_control.value = clampf(old_value + throttle_direction * delta * 0.55, 0.0, 1.0)
		if not is_equal_approx(old_value, throttle_control.value):
			_on_throttle_manual_control_changed(throttle_control.value)
			throttle_readout.text = "%d%%" % roundi(throttle_control.value * 100.0)
	super._process(delta)
	_refresh_context_action()
	_sync_throttle_readout()

func _sync_throttle_readout() -> void:
	if simulator == null or throttle_readout == null:
		return
	if simulator.ship_caught:
		throttle_readout.text = "0%"
		return
	var active = simulator.stack.active_stage()
	if active == null:
		throttle_readout.text = "0%"
		return
	var guidance_owns_throttle: bool = autopilot_enabled or simulator.plan_running or simulator.entry_guidance_active or simulator.landing_guidance_active or simulator.orbital_guidance_active
	if guidance_owns_throttle:
		throttle_readout.text = "%d%% AUTO" % roundi(active.throttle * 100.0)
	else:
		throttle_readout.text = "%d%%" % roundi(throttle_control.value * 100.0)

func _on_joystick_changed(value: Vector2) -> void:
	pitch_control.value = clampf(-value.y * 85.0, -85.0, 85.0)
	roll_control.value = clampf(value.x, -1.0, 1.0)
	_on_manual_control_changed(pitch_control.value)

func _refresh_context_action() -> void:
	if main_action_button == null or simulator == null:
		return
	var active = simulator.stack.active_stage()
	if simulator.ship_caught:
		if simulator.booster_caught or simulator.booster_body == null:
			main_action_button.text = "MISSION COMPLETE"
			main_action_button.disabled = true
		elif simulator.booster_recovery_active:
			main_action_button.text = "SHIP CAUGHT — BOOSTER RETURN ACTIVE"
			main_action_button.disabled = true
		elif simulator.has_feature("base.feature.booster_recovery") and simulator.booster_body.powered and simulator.booster_body.thrust_vacuum_n > 0.0001 and simulator.booster_body.propellant_kg > 0.0001:
			main_action_button.text = "START BOOSTER RETURN"
			main_action_button.disabled = false
		elif not simulator.has_feature("base.feature.booster_recovery"):
			main_action_button.text = "SHIP CAUGHT — BOOSTER RECOVERY NOT INCLUDED"
			main_action_button.disabled = true
		else:
			main_action_button.text = "SHIP CAUGHT — BOOSTER RETURN FAILED"
			main_action_button.disabled = true
	elif active == null:
		main_action_button.text = "FLIGHT COMPLETE"
		main_action_button.disabled = true
	elif simulator.entry_guidance_active:
		if simulator.vehicle.position_m.y <= 80.0 and simulator.has_feature("base.feature.tower_catch"):
			main_action_button.text = "ATTEMPT SHIP CATCH"
			main_action_button.disabled = false
		elif active.propellant_mass_kg <= 0.0001:
			main_action_button.text = "NO PROPELLANT — ENTRY BURN UNAVAILABLE"
			main_action_button.disabled = true
		elif active.active_engine_count() <= 0:
			main_action_button.text = "NO WORKING ENGINES — ENTRY BURN UNAVAILABLE"
			main_action_button.disabled = true
		elif not active.engines_ignited:
			var entry_command: Dictionary = simulator.entry_guidance_command_preview()
			if bool(entry_command.get("deorbit_burn_required", false)):
				main_action_button.text = "IGNITE DEORBIT BURN"
				main_action_button.disabled = false
			elif bool(entry_command.get("landing_burn_required", false)):
				main_action_button.text = "IGNITE LANDING BURN"
				main_action_button.disabled = false
			else:
				main_action_button.text = "ENTRY GUIDANCE ACTIVE"
				main_action_button.disabled = true
		else:
			main_action_button.text = "ENTRY GUIDANCE ACTIVE"
			main_action_button.disabled = true
	elif active.propellant_mass_kg <= 0.0001 and simulator.stack.active_stage_index + 1 >= simulator.stack.stages.size():
		main_action_button.text = "OUT OF PROPELLANT"
		main_action_button.disabled = true
	elif active.active_engine_count() <= 0 and simulator.stack.active_stage_index + 1 >= simulator.stack.stages.size():
		main_action_button.text = "NO WORKING ENGINES"
		main_action_button.disabled = true
	elif simulator.stack.active_stage_index + 1 < simulator.stack.stages.size() and (active.propellant_mass_kg <= 0.0001 or active.active_engine_count() <= 0 or simulator.vehicle.position_m.y > 50000.0):
		main_action_button.text = "SEPARATE STAGE"
		main_action_button.disabled = false
	elif not active.engines_ignited:
		main_action_button.text = "IGNITE ENGINES"
		main_action_button.disabled = false
	elif simulator.booster_body != null and simulator.has_feature("base.feature.booster_recovery") and not simulator.booster_recovery_active and not simulator.booster_caught and simulator.booster_body.powered and simulator.booster_body.propellant_kg > 0.0001:
		main_action_button.text = "START BOOSTER RETURN"
		main_action_button.disabled = false
	elif autopilot_enabled or simulator.plan_running or simulator.landing_guidance_active or simulator.orbital_guidance_active:
		main_action_button.text = "GUIDANCE ACTIVE"
		main_action_button.disabled = true
	elif simulator.vehicle.position_m.y >= 100000.0 and simulator.stack.active_stage_index == simulator.stack.stages.size() - 1:
		main_action_button.text = "ENGAGE SHIP ENTRY"
		main_action_button.disabled = false
	else:
		main_action_button.text = "ENGAGE AUTOPILOT"
		main_action_button.disabled = false
	if guidance_button != null:
		var guidance_active: bool = autopilot_enabled or simulator.plan_running or simulator.entry_guidance_active or simulator.landing_guidance_active or simulator.orbital_guidance_active
		guidance_button.text = "GUIDANCE ON" if guidance_active else "GUIDANCE OFF"

func _on_context_action() -> void:
	if simulator == null:
		return
	if simulator.ship_caught:
		if simulator.booster_body != null and simulator.has_feature("base.feature.booster_recovery") and not simulator.booster_caught and not simulator.booster_recovery_active and simulator.booster_body.powered and simulator.booster_body.propellant_kg > 0.0001:
			_on_booster_return()
		_refresh_context_action()
		return
	var active = simulator.stack.active_stage()
	if active == null:
		return
	if simulator.entry_guidance_active:
		if simulator.vehicle.position_m.y <= 80.0 and simulator.has_feature("base.feature.tower_catch"):
			_on_ship_tower_catch()
		elif not active.engines_ignited and active.propellant_mass_kg > 0.0001 and active.active_engine_count() > 0:
			var entry_command: Dictionary = simulator.entry_guidance_command_preview()
			if bool(entry_command.get("deorbit_burn_required", false)) or bool(entry_command.get("landing_burn_required", false)):
				_on_ignite()
		_refresh_context_action()
		return
	if active.propellant_mass_kg <= 0.0001 and simulator.stack.active_stage_index + 1 >= simulator.stack.stages.size():
		return
	elif active.active_engine_count() <= 0 and simulator.stack.active_stage_index + 1 >= simulator.stack.stages.size():
		return
	elif simulator.stack.active_stage_index + 1 < simulator.stack.stages.size() and (active.propellant_mass_kg <= 0.0001 or active.active_engine_count() <= 0 or simulator.vehicle.position_m.y > 50000.0):
		_on_separate()
	elif not active.engines_ignited:
		_on_ignite()
	elif simulator.booster_body != null and not simulator.booster_recovery_active and not simulator.booster_caught and simulator.booster_body.powered and simulator.booster_body.propellant_kg > 0.0001:
		_on_booster_return()
	elif simulator.vehicle.position_m.y >= 100000.0 and simulator.stack.active_stage_index == simulator.stack.stages.size() - 1 and not simulator.entry_guidance_active and not simulator.orbital_guidance_active and not simulator.landing_guidance_active and not autopilot_enabled:
		_on_ship_entry()
	elif not autopilot_enabled and not simulator.plan_running and not simulator.entry_guidance_active and not simulator.landing_guidance_active and not simulator.orbital_guidance_active:
		_on_toggle_autopilot()
	_refresh_context_action()

func _toggle_advanced_panel() -> void:
	if advanced_panel != null:
		advanced_panel.visible = not advanced_panel.visible
		if advanced_panel.visible:
			throttle_direction = 0.0

func _on_toggle_autopilot() -> void:
	if simulator == null or not simulator.has_feature("base.feature.autopilot"):
		status_label.text = "AUTOPILOT NOT INCLUDED IN THIS LOADOUT"
		return
	var guidance_active: bool = autopilot_enabled or simulator.plan_running or simulator.entry_guidance_active or simulator.landing_guidance_active or simulator.orbital_guidance_active
	if guidance_active:
		var active = simulator.stack.active_stage()
		if active != null:
			throttle_control.value = active.throttle
			throttle_readout.text = "%d%%" % roundi(active.throttle * 100.0)
		simulator.stop_plan()
		simulator.set_manual_override(false)
		autopilot_enabled = false
		status_label.text = "SHIP GUIDANCE DISENGAGED — MANUAL FLIGHT CONTROL"
	else:
		simulator.set_manual_override(false)
		autopilot_enabled = true
		var active = simulator.stack.active_stage()
		var initial_throttle: float = active.throttle if active != null and active.engines_ignited else 0.0
		simulator.autopilot.engage(FlightAutopilot.Mode.GRAVITY_TURN, 80000.0, initial_throttle)
		status_label.text = "GRAVITY TURN AUTOPILOT ENGAGED"
	_refresh_context_action()

func _on_manual_control_changed(_value: float) -> void:
	_suspend_ship_guidance_for_manual_input(true)

func _on_throttle_manual_control_changed(_value: float) -> void:
	_suspend_ship_guidance_for_manual_input(false)

func _suspend_ship_guidance_for_manual_input(preserve_current_throttle: bool) -> void:
	if simulator == null:
		return
	var guidance_active: bool = bool(autopilot_enabled) or bool(simulator.plan_running) or bool(simulator.entry_guidance_active) or bool(simulator.landing_guidance_active) or bool(simulator.orbital_guidance_active)
	if not guidance_active:
		return
	if preserve_current_throttle and is_zero_approx(throttle_direction):
		var active = simulator.stack.active_stage()
		if active != null:
			throttle_control.value = active.throttle
			throttle_readout.text = "%d%%" % roundi(active.throttle * 100.0)
	autopilot_enabled = false
	simulator.stop_plan()
	simulator.set_manual_override(true)
	status_label.text = "MANUAL OVERRIDE — SHIP GUIDANCE SUSPENDED"

func _on_toggle_pause() -> void:
	if not simulation_paused:
		fixed_step_accumulator = 0.0
	super._on_toggle_pause()
	throttle_direction = 0.0

func _on_cycle_time_warp() -> void:
	super._on_cycle_time_warp()

func _on_cycle_camera_mode() -> void:
	camera_mode_index = posmod(camera_mode_index + 1, 3)
	if flight_view != null and flight_view.has_method("set_camera_mode"):
		flight_view.call("set_camera_mode", camera_mode_index)
	if camera_mode_button != null:
		camera_mode_button.text = ["CAM AUTO", "CAM CLOSE", "CAM WIDE"][camera_mode_index]

func _on_return_to_main_menu() -> void:
	if menu_confirm_dialog != null:
		menu_confirm_dialog.popup_centered()

func _confirm_return_to_main_menu() -> void:
	if simulator != null:
		simulator.stop_plan()
	var error := get_tree().change_scene_to_file("res://scenes/main.tscn")
	if error != OK:
		status_label.text = "MAIN MENU LOAD FAILED — " + error_string(error)
		push_error("Unable to return to Asterion main menu: " + error_string(error))

func _on_reset() -> void:
	throttle_direction = 0.0
	super._on_reset()
	throttle_readout.text = "0%"
	_refresh_context_action()

func _on_ignite() -> void:
	throttle_direction = 0.0
	super._on_ignite()
	var active = simulator.stack.active_stage()
	if active != null and active.engines_ignited:
		if simulator.entry_guidance_active:
			throttle_readout.text = "AUTO"
		else:
			throttle_control.value = 1.0
			throttle_readout.text = "100%"
	_refresh_context_action()

func _on_separate() -> void:
	var previous_stage_index: int = simulator.stack.active_stage_index if simulator != null else -1
	super._on_separate()
	if simulator != null and simulator.stack.active_stage_index > previous_stage_index:
		var new_active = simulator.stack.active_stage()
		if new_active != null:
			throttle_direction = 0.0
			throttle_control.value = new_active.throttle
			throttle_readout.text = "%d%%" % roundi(new_active.throttle * 100.0)
	_refresh_context_action()

func _on_load_test_scenario() -> void:
	super._on_load_test_scenario()
	_sync_mobile_flight_controls()

func _on_reset_test_scenario() -> void:
	super._on_reset_test_scenario()
	_sync_mobile_flight_controls()

func _sync_mobile_flight_controls() -> void:
	if simulator == null:
		return
	throttle_direction = 0.0
	var active = simulator.stack.active_stage()
	var restored_throttle: float = active.throttle if active != null else 0.0
	throttle_control.value = restored_throttle
	throttle_readout.text = "%d%%" % roundi(restored_throttle * 100.0)
	autopilot_enabled = simulator.plan_running or simulator.autopilot.mode != FlightAutopilot.Mode.OFF
	_refresh_context_action()

func _on_load_flight() -> void:
	super._on_load_flight()
	throttle_direction = 0.0
	var active = simulator.stack.active_stage()
	var restored_throttle: float = active.throttle if active != null else 0.0
	throttle_control.value = restored_throttle
	throttle_readout.text = "%d%%" % roundi(restored_throttle * 100.0)
	autopilot_enabled = simulator.plan_running or simulator.autopilot.mode != FlightAutopilot.Mode.OFF
	_refresh_context_action()
