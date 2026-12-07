extends Control

const APP_VERSION := "0.2.0"
const FlightSimulator = preload("res://simulation/flight_simulator.gd")
const FlightAutopilot = preload("res://simulation/autopilot.gd")
const FlightPlanModel = preload("res://simulation/flight_plan.gd")
const FlightViewScript = preload("res://app/flight_view.gd")

var simulator
var flight_view: Control
var throttle_control: HSlider
var pitch_control: HSlider
var gimbal_control: HSlider
var roll_control: HSlider
var telemetry_label: Label
var orbit_label: Label
var status_label: Label
var engine_button: Button
var autopilot_enabled := false
var plan_step_input: SpinBox
var plan_altitude_input: SpinBox
var plan_action_input: OptionButton
var ship_tower_input: OptionButton
var booster_tower_input: OptionButton
var time_warp_button: Button
var pause_button: Button
var simulation_paused := false
var time_warp_levels: Array[float] = [1.0, 2.0, 5.0, 10.0]
var time_warp_index := 0
var fixed_step_accumulator := 0.0
var last_sample: Dictionary = {}

func _ready() -> void:
	simulator = FlightSimulator.new()
	Diagnostics.info("app", "Application bootstrap completed", {
		"app_version": APP_VERSION,
		"engine_version": Engine.get_version_info().string
	})
	_build_playable_console()
	_update_telemetry(simulator.vehicle.telemetry())

func _process(delta: float) -> void:
	if simulator == null or simulation_paused:
		return
	fixed_step_accumulator += minf(delta, 0.1) * time_warp_levels[time_warp_index]
	while fixed_step_accumulator >= 1.0 / 60.0:
		var sample: Dictionary
		if autopilot_enabled:
			sample = simulator.step(1.0 / 60.0)
		else:
			sample = simulator.step(1.0 / 60.0, throttle_control.value, deg_to_rad(pitch_control.value), roll_control.value)
		fixed_step_accumulator -= 1.0 / 60.0
		last_sample = sample
		_update_telemetry(sample)
		if autopilot_enabled and not simulator.plan_running:
			autopilot_enabled = false
			if not simulator.plan_error.is_empty():
				status_label.text = "FLIGHT PLAN FAILED — %s" % simulator.plan_error
			elif simulator.vehicle.position_m.y <= 0.5:
				status_label.text = "SHIP TOUCHDOWN — BOOSTER RETURN CONTINUES" if simulator.booster_recovery_active else "MISSION COMPLETE"
			else:
				status_label.text = "FLIGHT PLAN STOPPED"
		if simulator.booster_catch_ready:
			status_label.text = "SUPER HEAVY CAUGHT AT %s" % ("PAD 1 / TOWER 1" if simulator.selected_booster_tower_id == "tower_1_pad_1" else "PAD 2 / TOWER 2")
	if flight_view != null:
		flight_view.queue_redraw()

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

	var top_panel := PanelContainer.new()
	top_panel.name = "TelemetryPanel"
	top_panel.position = Vector2(12, 12)
	top_panel.size = Vector2(600, 88)
	add_child(top_panel)
	var top_box := VBoxContainer.new()
	top_panel.add_child(top_box)
	var title := Label.new()
	title.text = "STARSHIP FLIGHT SANDBOX  /  FLIGHT TEST"
	title.add_theme_font_size_override("font_size", 18)
	top_box.add_child(title)
	telemetry_label = Label.new()
	telemetry_label.text = "T+ 0.0s  ALT 0m  SPEED 0m/s"
	top_box.add_child(telemetry_label)
	orbit_label = Label.new()
	orbit_label.text = "ORBIT: NOT ESTABLISHED"
	orbit_label.add_theme_font_size_override("font_size", 12)
	top_box.add_child(orbit_label)
	status_label = Label.new()
	status_label.text = "PAD READY — IGNITE ENGINES TO BEGIN"
	status_label.add_theme_color_override("font_color", Color(0.45, 0.86, 0.73))
	top_box.add_child(status_label)

	var control_panel := PanelContainer.new()
	control_panel.name = "FlightControls"
	control_panel.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	control_panel.offset_left = 12
	control_panel.offset_top = -358
	control_panel.offset_right = -12
	control_panel.offset_bottom = -10
	add_child(control_panel)
	var controls := VBoxContainer.new()
	controls.add_theme_constant_override("separation", 5)
	control_panel.add_child(controls)

	var slider_row := HBoxContainer.new()
	controls.add_child(slider_row)
	throttle_control = _add_slider(slider_row, "THROTTLE", 0.0, 1.0, 0.0, "%")
	pitch_control = _add_slider(slider_row, "PITCH", -90.0, 90.0, 0.0, "°")
	gimbal_control = _add_slider(slider_row, "GIMBAL", -5.0, 5.0, 0.0, "°")
	roll_control = _add_slider(slider_row, "AXIAL ROLL", -1.0, 1.0, 0.0, " rate")
	roll_control.value_changed.connect(_on_manual_control_changed)
	gimbal_control.value_changed.connect(_on_gimbal_changed)
	throttle_control.value_changed.connect(_on_manual_control_changed)
	pitch_control.value_changed.connect(_on_manual_control_changed)

	var primary_actions := HBoxContainer.new()
	controls.add_child(primary_actions)
	engine_button = _add_button(primary_actions, "IGNITE", _on_ignite)
	_add_button(primary_actions, "FLIGHT PLAN", _on_start_flight_plan)
	_add_button(primary_actions, "AUTOPILOT", _on_toggle_autopilot)
	_add_button(primary_actions, "HOT STAGE", _on_hot_stage)
	_add_button(primary_actions, "SEPARATE", _on_separate)
	time_warp_button = _add_button(primary_actions, "TIME 1X", _on_cycle_time_warp)
	pause_button = _add_button(primary_actions, "PAUSE", _on_toggle_pause)

	var recovery_actions := HBoxContainer.new()
	controls.add_child(recovery_actions)
	_add_button(recovery_actions, "SHIP ENTRY", _on_ship_entry)
	_add_button(recovery_actions, "BOOSTER RETURN", _on_booster_return)
	_add_button(recovery_actions, "ENGINE OUT", _on_engine_out)
	_add_button(recovery_actions, "SAVE FLIGHT", _on_save_flight)
	_add_button(recovery_actions, "LOAD FLIGHT", _on_load_flight)
	_add_button(recovery_actions, "RESET", _on_reset)

	var tower_selection_row := HBoxContainer.new()
	controls.add_child(tower_selection_row)
	var ship_tower_label := Label.new()
	ship_tower_label.text = "SHIP CATCH TOWER"
	tower_selection_row.add_child(ship_tower_label)
	ship_tower_input = OptionButton.new()
	ship_tower_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ship_tower_input.add_item("PAD 1 / TOWER 1")
	ship_tower_input.add_item("PAD 2 / TOWER 2")
	ship_tower_input.select(1)
	ship_tower_input.item_selected.connect(_on_ship_tower_selected)
	tower_selection_row.add_child(ship_tower_input)
	var booster_tower_label := Label.new()
	booster_tower_label.text = "BOOSTER"
	tower_selection_row.add_child(booster_tower_label)
	booster_tower_input = OptionButton.new()
	booster_tower_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	booster_tower_input.add_item("PAD 1 / TOWER 1")
	booster_tower_input.add_item("PAD 2 / TOWER 2")
	booster_tower_input.select(1)
	booster_tower_input.item_selected.connect(_on_booster_tower_selected)
	tower_selection_row.add_child(booster_tower_input)
	var ship_catch_actions := HBoxContainer.new()
	controls.add_child(ship_catch_actions)
	_add_button(ship_catch_actions, "ATTEMPT SHIP TOWER CATCH", _on_ship_tower_catch)

	var plan_editor := VBoxContainer.new()
	plan_editor.add_theme_constant_override("separation", 3)
	controls.add_child(plan_editor)
	var plan_selection_row := HBoxContainer.new()
	plan_editor.add_child(plan_selection_row)
	var step_label := Label.new()
	step_label.text = "PLAN STEP"
	plan_selection_row.add_child(step_label)
	plan_step_input = SpinBox.new()
	plan_step_input.min_value = 1
	plan_step_input.max_value = maxi(1, simulator.flight_plan.steps.size())
	plan_step_input.step = 1
	plan_step_input.value = 1
	plan_step_input.custom_minimum_size = Vector2(76, 0)
	plan_selection_row.add_child(plan_step_input)
	var action_label := Label.new()
	action_label.text = "ACTION"
	plan_selection_row.add_child(action_label)
	plan_action_input = OptionButton.new()
	plan_action_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for action in FlightPlanModel.SUPPORTED_ACTIONS:
		plan_action_input.add_item(str(action))
	plan_selection_row.add_child(plan_action_input)
	plan_step_input.value_changed.connect(_on_plan_step_selected)

	var plan_edit_row := HBoxContainer.new()
	plan_editor.add_child(plan_edit_row)
	var target_label := Label.new()
	target_label.text = "TARGET ALT (m)"
	plan_edit_row.add_child(target_label)
	plan_altitude_input = SpinBox.new()
	plan_altitude_input.min_value = 0
	plan_altitude_input.max_value = 2000000
	plan_altitude_input.step = 1000
	plan_altitude_input.value = 1500
	plan_altitude_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	plan_edit_row.add_child(plan_altitude_input)
	_add_button(plan_edit_row, "APPLY", _on_apply_plan_step)
	_add_button(plan_edit_row, "SAVE", _on_save_plan)
	_add_button(plan_edit_row, "LOAD", _on_load_plan)
	_on_plan_step_selected(plan_step_input.value)

	var note := Label.new()
	note.text = "Manual: throttle / pitch / gimbal / axial roll. Roll changes the ship sprite only; flight physics remain planar. Flight plan: automated ascent, hot staging and orbital-guidance prototype. Ship and booster return towers are independently selectable (Pad 1 or Pad 2); catch physics remains experimental."
	note.add_theme_font_size_override("font_size", 11)
	note.add_theme_color_override("font_color", Color(0.62, 0.7, 0.76))
	controls.add_child(note)

func _add_slider(parent: HBoxContainer, caption: String, minimum: float, maximum: float, initial: float, suffix: String) -> HSlider:
	var group := VBoxContainer.new()
	group.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(group)
	var label := Label.new()
	label.text = caption + "  " + ("%.0f" % (initial * 100.0) if caption == "THROTTLE" else str(initial)) + suffix
	group.add_child(label)
	var slider := HSlider.new()
	slider.min_value = minimum
	slider.max_value = maximum
	slider.step = 0.01 if maximum <= 1.0 else 0.5
	slider.value = initial
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	group.add_child(slider)
	slider.value_changed.connect(func(value: float) -> void:
		label.text = caption + "  " + ("%.0f" % (value * 100.0) if caption == "THROTTLE" else ("%.1f" % value)) + suffix
	)
	return slider

func _add_button(parent: HBoxContainer, caption: String, callback: Callable) -> Button:
	var button := Button.new()
	button.text = caption
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.custom_minimum_size = Vector2(0, 42)
	button.pressed.connect(callback)
	parent.add_child(button)
	return button

func _on_ignite() -> void:
	if simulator.ignite_active_stage(1.0):
		status_label.text = "ENGINE IGNITION — %s" % simulator.stack.active_stage().display_name
		engine_button.text = "ENGINES LIVE"
	else:
		status_label.text = "IGNITION UNAVAILABLE — CHECK ACTIVE STAGE"

func _on_start_flight_plan() -> void:
	var plan := simulator.flight_plan
	if simulator.start_plan(plan):
		autopilot_enabled = true
		status_label.text = "FLIGHT PLAN RUNNING — %s" % plan.display_name
	else:
		autopilot_enabled = false
		status_label.text = "FLIGHT PLAN FAILED — %s" % simulator.plan_error if not simulator.plan_error.is_empty() else "FLIGHT PLAN COULD NOT START"

func _on_toggle_autopilot() -> void:
	autopilot_enabled = not autopilot_enabled
	if autopilot_enabled:
		simulator.set_manual_override(false)
		simulator.autopilot.engage(FlightAutopilot.Mode.GRAVITY_TURN, 80000.0)
		status_label.text = "GRAVITY TURN AUTOPILOT ENGAGED"
	else:
		simulator.autopilot.disengage()
		simulator.plan_running = false
		status_label.text = "MANUAL FLIGHT CONTROL"

func _on_hot_stage() -> void:
	if simulator.arm_hot_staging():
		status_label.text = "UPPER STAGE PRE-IGNITION ARMED — SEPARATE WHEN READY"
	else:
		status_label.text = "HOT STAGING UNAVAILABLE"

func _on_separate() -> void:
	if simulator.separate_stage(2.0):
		autopilot_enabled = false
		simulator.stop_plan()
		simulator.set_manual_override(true)
		status_label.text = "STAGE SEPARATION — %s ACTIVE" % simulator.stack.active_stage().display_name
		engine_button.text = "SHIP ENGINE"
	else:
		status_label.text = "STAGE SEPARATION UNAVAILABLE"

func _on_toggle_pause() -> void:
	simulation_paused = not simulation_paused
	pause_button.text = "RESUME" if simulation_paused else "PAUSE"
	status_label.text = "SIMULATION PAUSED" if simulation_paused else "SIMULATION RESUMED"

func _on_cycle_time_warp() -> void:
	time_warp_index = (time_warp_index + 1) % time_warp_levels.size()
	time_warp_button.text = "TIME %sX" % str(time_warp_levels[time_warp_index])

func _on_manual_control_changed(_value: float) -> void:
	if autopilot_enabled or simulator.plan_running or simulator.entry_guidance_active or simulator.landing_guidance_active or simulator.orbital_guidance_active:
		autopilot_enabled = false
		simulator.set_manual_override(true)
		status_label.text = "MANUAL OVERRIDE — GUIDANCE SUSPENDED"

func _on_gimbal_changed(value: float) -> void:
	if simulator != null:
		simulator.command_active_stage_gimbal(deg_to_rad(value))

func _on_plan_step_selected(value: float) -> void:
	var index := int(value) - 1
	if index < 0 or index >= simulator.flight_plan.steps.size():
		return
	var step: Dictionary = simulator.flight_plan.steps[index]
	plan_altitude_input.value = float(step.get("target_altitude_m", 0.0))
	var action := str(step.get("action", ""))
	var action_index := FlightPlanModel.SUPPORTED_ACTIONS.find(action)
	if action_index >= 0:
		plan_action_input.select(action_index)

func _on_apply_plan_step() -> void:
	var index := int(plan_step_input.value) - 1
	var selected_action := plan_action_input.get_item_text(plan_action_input.selected)
	var changes := {
		"target_altitude_m": plan_altitude_input.value,
		"action": selected_action
	}
	if simulator.flight_plan.update_step(index, changes):
		status_label.text = "FLIGHT PLAN STEP %d UPDATED" % (index + 1)
	else:
		status_label.text = "INVALID FLIGHT PLAN STEP"

func _on_save_plan() -> void:
	var result: Error = simulator.flight_plan.save_to_file("user://flight_plan.json")
	status_label.text = "FLIGHT PLAN SAVED" if result == OK else "PLAN SAVE FAILED"

func _on_load_plan() -> void:
	if simulator.flight_plan.load_from_file("user://flight_plan.json"):
		plan_step_input.max_value = maxi(1, simulator.flight_plan.steps.size())
		plan_step_input.value = 1
		_on_plan_step_selected(plan_step_input.value)
		status_label.text = "FLIGHT PLAN LOADED"
	else:
		status_label.text = "NO VALID SAVED FLIGHT PLAN"

func _on_ship_entry() -> void:
	simulator.set_manual_override(false)
	simulator.engage_entry_guidance()
	autopilot_enabled = false
	status_label.text = "SHIP ENTRY GUIDANCE ACTIVE — EXPERIMENTAL"

func _on_booster_return() -> void:
	simulator.set_manual_override(false)
	if simulator.engage_booster_recovery(0.0):
		status_label.text = "BOOSTER RETURN GUIDANCE ACTIVE — EXPERIMENTAL"
	else:
		status_label.text = "NO DETACHED BOOSTER AVAILABLE"

func _on_ship_tower_catch() -> void:
	var result: Dictionary = simulator.attempt_ship_tower_catch()
	if bool(result.get("accepted", false)):
		status_label.text = "SHIP CAUGHT AT %s" % ("PAD 1 / TOWER 1" if simulator.selected_ship_tower_id == "tower_1_pad_1" else "PAD 2 / TOWER 2")
	else:
		var reasons: Array = result.get("reasons", [])
		status_label.text = "SHIP CATCH REJECTED — %s" % str(reasons)

func _on_ship_tower_selected(index: int) -> void:
	var tower_id := "tower_1_pad_1" if index == 0 else "tower_2_pad_2"
	if simulator.set_ship_catch_tower(tower_id):
		status_label.text = "SHIP RETURN TARGET: %s" % ("PAD 1 / TOWER 1" if index == 0 else "PAD 2 / TOWER 2")

func _on_booster_tower_selected(index: int) -> void:
	var tower_id := "tower_1_pad_1" if index == 0 else "tower_2_pad_2"
	if simulator.set_booster_catch_tower(tower_id):
		status_label.text = "BOOSTER RETURN TARGET: %s" % ("PAD 1 / TOWER 1" if index == 0 else "PAD 2 / TOWER 2")

func _sync_tower_selection_controls() -> void:
	if ship_tower_input != null:
		ship_tower_input.select(0 if simulator.selected_ship_tower_id == "tower_1_pad_1" else 1)
	if booster_tower_input != null:
		booster_tower_input.select(0 if simulator.selected_booster_tower_id == "tower_1_pad_1" else 1)

func _on_engine_out() -> void:
	var active = simulator.stack.active_stage()
	if active == null:
		return
	for index in range(active.engine_count):
		if not active.failed_engine_indices.has(index):
			if simulator.fail_active_engine(index):
				status_label.text = "ENGINE %d FAILURE INJECTED" % (index + 1)
				return
	status_label.text = "NO HEALTHY ENGINE LEFT TO FAIL"

func _on_save_flight() -> void:
	var file := FileAccess.open("user://flight_snapshot.json", FileAccess.WRITE)
	if file == null:
		status_label.text = "SAVE FAILED: %s" % error_string(FileAccess.get_open_error())
		return
	file.store_string(JSON.stringify(simulator.to_dict(), "\\t"))
	var result := file.get_error()
	file.close()
	status_label.text = "FLIGHT SNAPSHOT SAVED" if result == OK else "SAVE FAILED"

func _on_load_flight() -> void:
	if not FileAccess.file_exists("user://flight_snapshot.json"):
		status_label.text = "NO SAVED FLIGHT SNAPSHOT"
		return
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string("user://flight_snapshot.json"))
	if not parsed is Dictionary:
		status_label.text = "SAVED FLIGHT FILE IS INVALID"
		return
	var restored := FlightSimulator.new()
	if not restored.from_dict(parsed):
		status_label.text = "FLIGHT SNAPSHOT COULD NOT BE RESTORED"
		return
	simulator = restored
	flight_view.set("simulator", simulator)
	_sync_tower_selection_controls()
	autopilot_enabled = simulator.plan_running or simulator.autopilot.mode != FlightAutopilot.Mode.OFF
	status_label.text = "FLIGHT SNAPSHOT RESTORED"
	_update_telemetry(simulator.vehicle.telemetry())


func _on_reset() -> void:
	simulator = FlightSimulator.new()
	flight_view.set("simulator", simulator)
	_sync_tower_selection_controls()
	autopilot_enabled = false
	throttle_control.value = 0.0
	pitch_control.value = 0.0
	gimbal_control.value = 0.0
	roll_control.value = 0.0
	time_warp_index = 0
	time_warp_button.text = "TIME 1X"
	simulation_paused = false
	pause_button.text = "PAUSE"
	engine_button.text = "IGNITE"
	status_label.text = "PAD READY — IGNITE ENGINES TO BEGIN"
	_update_telemetry(simulator.vehicle.telemetry())

func _update_telemetry(sample: Dictionary) -> void:
	if telemetry_label == null:
		return
	var stage_name := str(sample.get("active_stage", "SUPER HEAVY"))
	var fuel_tonnes := float(sample.get("propellant_kg", 0.0)) / 1000.0
	telemetry_label.text = "T+ %.1fs   ALT %.0f m   SPEED %.0f m/s   FUEL %.0f t   Q %.1f kPa   STAGE %s" % [
		float(sample.get("time_s", 0.0)),
		float(sample.get("altitude_m", 0.0)),
		float(sample.get("speed_m_s", 0.0)),
		fuel_tonnes,
		float(sample.get("dynamic_pressure_pa", 0.0)) / 1000.0,
		stage_name.to_upper()
	]
	var apsides: Dictionary = sample.get("orbital_apsides", {})
	if bool(apsides.get("valid", false)):
		orbit_label.text = "APO %.0f km   PERI %.0f km   ECC %.4f" % [
			float(apsides.get("apoapsis_altitude_m", 0.0)) / 1000.0,
			float(apsides.get("periapsis_altitude_m", 0.0)) / 1000.0,
			float(apsides.get("eccentricity", 0.0))
		]
	else:
		orbit_label.text = "ORBIT: NOT ESTABLISHED"
