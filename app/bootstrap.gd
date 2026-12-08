extends Control

const APP_VERSION := "0.2.0"
const FlightSimulator = preload("res://simulation/flight_simulator.gd")
const FlightAutopilot = preload("res://simulation/autopilot.gd")
const FlightPlanModel = preload("res://simulation/flight_plan.gd")
const FlightViewScript = preload("res://app/flight_view.gd")
const ContentRegistryModel = preload("res://simulation/content_registry.gd")
const TestScenarioRegistryModel = preload("res://simulation/test_scenario_registry.gd")

var simulator
var content_registry = ContentRegistryModel.new()
var rocket_input: OptionButton
var launchpad_input: OptionButton
var mission_profile_input: OptionButton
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
const FIXED_SIMULATION_STEP_S := 1.0 / 60.0
const MAX_SIMULATION_STEPS_PER_FRAME := 20
var last_sample: Dictionary = {}
var test_scenario_registry = TestScenarioRegistryModel.new()
var test_scenario_input: OptionButton
var active_test_scenario_id := ""

func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED and is_node_ready():
		_layout_mobile_ui()

func _ready() -> void:
	var content_report: Dictionary = content_registry.load_all(true)
	Diagnostics.info("content", "Content registry loaded", {"loaded_packs": content_report.get("loaded_packs", [])})
	for disabled_pack in content_registry.disabled_packs:
		Diagnostics.warning("content", "Content pack disabled", disabled_pack)
	for content_error in content_registry.load_errors:
		Diagnostics.warning("content", "Content loading issue", {"message": content_error})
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
	var requested_simulation_time := minf(delta, 0.1) * time_warp_levels[time_warp_index]
	var maximum_backlog := FIXED_SIMULATION_STEP_S * float(MAX_SIMULATION_STEPS_PER_FRAME)
	fixed_step_accumulator = minf(fixed_step_accumulator + requested_simulation_time, maximum_backlog)
	var steps_this_frame := 0
	while fixed_step_accumulator >= FIXED_SIMULATION_STEP_S and steps_this_frame < MAX_SIMULATION_STEPS_PER_FRAME:
		var sample: Dictionary
		if autopilot_enabled:
			sample = simulator.step(FIXED_SIMULATION_STEP_S)
		else:
			sample = simulator.step(FIXED_SIMULATION_STEP_S, throttle_control.value, deg_to_rad(pitch_control.value), roll_control.value if simulator.has_feature("base.feature.axial_roll") else 0.0)
		fixed_step_accumulator -= FIXED_SIMULATION_STEP_S
		steps_this_frame += 1
		last_sample = sample
		_update_telemetry(sample)
		var event_codes: Array = sample.get("event_codes", [])
		if autopilot_enabled and not simulator.plan_running and simulator.autopilot.mode == FlightAutopilot.Mode.OFF:
			autopilot_enabled = false
			if not simulator.plan_error.is_empty():
				status_label.text = "FLIGHT PLAN FAILED — %s" % simulator.plan_error
			elif simulator.vehicle.position_m.y <= 0.5:
				status_label.text = "SHIP TOUCHDOWN — BOOSTER RETURN CONTINUES" if simulator.booster_recovery_active else "MISSION COMPLETE"
			else:
				status_label.text = "FLIGHT PLAN STOPPED"
		if simulator.booster_catch_ready:
			status_label.text = "SUPER HEAVY CAUGHT AT %s" % ("PAD 1 / TOWER 1" if simulator.selected_booster_tower_id == "tower_1_pad_1" else "PAD 2 / TOWER 2")
		elif event_codes.has("BOOSTER_RECOVERY_ABORTED_NO_THRUST"):
			status_label.text = "FLIGHT PLAN FAILED — %s" % simulator.plan_error if not simulator.plan_error.is_empty() else "BOOSTER RETURN ABORTED — PROPULSION UNAVAILABLE"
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
	title.text = "ASTERION  /  FLIGHT TEST"
	title.add_theme_font_size_override("font_size", 18)
	top_box.add_child(title)
	telemetry_label = Label.new()
	telemetry_label.text = "T+ 0.0s  ALT 0m  SPEED 0m/s"
	telemetry_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	top_box.add_child(telemetry_label)
	orbit_label = Label.new()
	orbit_label.text = "ORBIT: NOT ESTABLISHED"
	orbit_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	orbit_label.add_theme_font_size_override("font_size", 12)
	top_box.add_child(orbit_label)
	status_label = Label.new()
	status_label.text = "PAD READY — IGNITE ENGINES TO BEGIN"
	status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	status_label.add_theme_color_override("font_color", Color(0.45, 0.86, 0.73))
	top_box.add_child(status_label)

	var control_panel := PanelContainer.new()
	control_panel.name = "FlightControls"
	control_panel.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	control_panel.offset_left = 12
	control_panel.offset_top = -438
	control_panel.offset_right = -12
	control_panel.offset_bottom = -10
	add_child(control_panel)
	var controls_scroll := ScrollContainer.new()
	controls_scroll.name = "ControlsScroll"
	controls_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	controls_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	control_panel.add_child(controls_scroll)
	var controls := VBoxContainer.new()
	controls.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	controls.add_theme_constant_override("separation", 5)
	controls_scroll.add_child(controls)

	var planner_title := Label.new()
	planner_title.text = "FLIGHT PLANNER  /  CONTENT LOADOUT"
	planner_title.add_theme_font_size_override("font_size", 13)
	controls.add_child(planner_title)
	var vehicle_pad_row := HFlowContainer.new()
	vehicle_pad_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	controls.add_child(vehicle_pad_row)
	var rocket_label := Label.new()
	rocket_label.text = "ROCKET"
	vehicle_pad_row.add_child(rocket_label)
	rocket_input = OptionButton.new()
	rocket_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vehicle_pad_row.add_child(rocket_input)
	var pad_label := Label.new()
	pad_label.text = "LAUNCH PAD"
	vehicle_pad_row.add_child(pad_label)
	launchpad_input = OptionButton.new()
	launchpad_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vehicle_pad_row.add_child(launchpad_input)
	var profile_row := HFlowContainer.new()
	profile_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	controls.add_child(profile_row)
	var profile_label := Label.new()
	profile_label.text = "MISSION FEATURES"
	profile_row.add_child(profile_label)
	mission_profile_input = OptionButton.new()
	mission_profile_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	profile_row.add_child(mission_profile_input)
	_populate_content_selectors()
	rocket_input.item_selected.connect(_on_rocket_selected)
	launchpad_input.item_selected.connect(_on_launchpad_selected)
	mission_profile_input.item_selected.connect(_on_mission_profile_selected)
	_apply_selected_configuration()

	var slider_row := HFlowContainer.new()
	slider_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	controls.add_child(slider_row)
	throttle_control = _add_slider(slider_row, "THROTTLE", 0.0, 1.0, 0.0, "%")
	pitch_control = _add_slider(slider_row, "PITCH", -90.0, 90.0, 0.0, "°")
	gimbal_control = _add_slider(slider_row, "GIMBAL", -5.0, 5.0, 0.0, "°")
	roll_control = _add_slider(slider_row, "AXIAL ROLL", -1.0, 1.0, 0.0, " rate")
	roll_control.value_changed.connect(_on_manual_control_changed)
	gimbal_control.value_changed.connect(_on_gimbal_changed)
	throttle_control.value_changed.connect(_on_manual_control_changed)
	pitch_control.value_changed.connect(_on_manual_control_changed)

	var primary_actions := HFlowContainer.new()
	primary_actions.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	controls.add_child(primary_actions)
	engine_button = _add_button(primary_actions, "IGNITE", _on_ignite)
	_add_button(primary_actions, "FLIGHT PLAN", _on_start_flight_plan)
	_add_button(primary_actions, "AUTOPILOT", _on_toggle_autopilot)
	_add_button(primary_actions, "HOT STAGE", _on_hot_stage)
	_add_button(primary_actions, "SEPARATE", _on_separate)
	time_warp_button = _add_button(primary_actions, "TIME 1X", _on_cycle_time_warp)
	pause_button = _add_button(primary_actions, "PAUSE", _on_toggle_pause)

	var test_scenario_row := HFlowContainer.new()
	test_scenario_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	controls.add_child(test_scenario_row)
	var test_scenario_label := Label.new()
	test_scenario_label.text = "QA TEST SCENARIOS"
	test_scenario_row.add_child(test_scenario_label)
	test_scenario_input = OptionButton.new()
	test_scenario_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for scenario in test_scenario_registry.scenario_list():
		test_scenario_input.add_item(str(scenario.get("title", scenario.get("id", "Scenario"))))
		test_scenario_input.set_item_metadata(test_scenario_input.item_count - 1, str(scenario.get("id", "")))
	test_scenario_input.item_selected.connect(_on_test_scenario_selected)
	if test_scenario_input.item_count > 0:
		test_scenario_input.select(0)
	test_scenario_row.add_child(test_scenario_input)
	_add_button(test_scenario_row, "LOAD SCENARIO", _on_load_test_scenario)
	_add_button(test_scenario_row, "RESET SCENARIO", _on_reset_test_scenario)

	var recovery_actions := HFlowContainer.new()
	recovery_actions.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	controls.add_child(recovery_actions)
	_add_button(recovery_actions, "SHIP ENTRY", _on_ship_entry)
	_add_button(recovery_actions, "BOOSTER RETURN", _on_booster_return)
	_add_button(recovery_actions, "ATTEMPT BOOSTER CATCH", _on_booster_tower_catch)
	_add_button(recovery_actions, "ENGINE OUT", _on_engine_out)
	_add_button(recovery_actions, "SAVE FLIGHT", _on_save_flight)
	_add_button(recovery_actions, "LOAD FLIGHT", _on_load_flight)
	_add_button(recovery_actions, "RESET", _on_reset)

	var tower_selection_row := HFlowContainer.new()
	tower_selection_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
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
	_sync_tower_selection_controls()
	var ship_catch_actions := HFlowContainer.new()
	ship_catch_actions.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	controls.add_child(ship_catch_actions)
	_add_button(ship_catch_actions, "ATTEMPT SHIP TOWER CATCH", _on_ship_tower_catch)

	var plan_editor := VBoxContainer.new()
	plan_editor.add_theme_constant_override("separation", 3)
	controls.add_child(plan_editor)
	var plan_selection_row := HFlowContainer.new()
	plan_selection_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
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

	var plan_edit_row := HFlowContainer.new()
	plan_edit_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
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
	note.text = "TOUCH CONTROLS: adjust throttle, pitch, gimbal and roll. Use FLIGHT PLAN for the automated test sequence. Roll is visual-only; flight physics remain planar. Recovery and tower catches are experimental."
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note.add_theme_font_size_override("font_size", 11)
	note.add_theme_color_override("font_color", Color(0.62, 0.7, 0.76))
	controls.add_child(note)
	_layout_mobile_ui()

func _layout_mobile_ui() -> void:
	var telemetry_panel := get_node_or_null("TelemetryPanel") as PanelContainer
	var controls_panel := get_node_or_null("FlightControls") as PanelContainer
	if telemetry_panel == null or controls_panel == null:
		return
	var viewport_size := get_viewport_rect().size
	if viewport_size.x <= 0.0 or viewport_size.y <= 0.0:
		return
	var side_margin := 10.0 if viewport_size.x < 600.0 else 12.0
	telemetry_panel.position = Vector2(side_margin, side_margin)
	telemetry_panel.size = Vector2(maxf(220.0, viewport_size.x - side_margin * 2.0), 88.0)
	var panel_height := clampf(viewport_size.y * 0.58, 190.0, 438.0)
	controls_panel.offset_left = side_margin
	controls_panel.offset_top = -panel_height - side_margin
	controls_panel.offset_right = -side_margin
	controls_panel.offset_bottom = -side_margin


func _populate_content_selectors() -> void:
	rocket_input.clear()
	for rocket_id in content_registry.rocket_ids():
		rocket_input.add_item(str(content_registry.rockets[rocket_id].get("display_name", rocket_id)))
		rocket_input.set_item_metadata(rocket_input.item_count - 1, rocket_id)
	if rocket_input.item_count > 0:
		rocket_input.select(0)
	_populate_launchpad_selector()
	_populate_mission_profile_selector()

func _populate_launchpad_selector() -> void:
	if rocket_input.item_count <= 0:
		return
	var rocket_id := str(rocket_input.get_item_metadata(rocket_input.selected))
	launchpad_input.clear()
	for pad_id in content_registry.launchpad_ids_for_rocket(rocket_id):
		launchpad_input.add_item(str(content_registry.launchpads[pad_id].get("display_name", pad_id)))
		launchpad_input.set_item_metadata(launchpad_input.item_count - 1, pad_id)
	if launchpad_input.item_count > 0:
		launchpad_input.select(0)

func _populate_mission_profile_selector() -> void:
	mission_profile_input.clear()
	var rocket_id := _selected_content_id(rocket_input)
	var pad_id := _selected_content_id(launchpad_input)
	for profile_id in content_registry.mission_profile_ids_for_configuration(rocket_id, pad_id):
		mission_profile_input.add_item(str(content_registry.mission_profiles[profile_id].get("display_name", profile_id)))
		mission_profile_input.set_item_metadata(mission_profile_input.item_count - 1, profile_id)
	for index in range(mission_profile_input.item_count):
		if str(mission_profile_input.get_item_metadata(index)) == "base.profile.full_mission":
			mission_profile_input.select(index)
			return
	if mission_profile_input.item_count > 0:
		mission_profile_input.select(0)

func _selected_content_id(control: OptionButton) -> String:
	if control == null or control.item_count <= 0 or control.selected < 0:
		return ""
	return str(control.get_item_metadata(control.selected))

func _apply_selected_configuration() -> bool:
	var rocket_id := _selected_content_id(rocket_input)
	var pad_id := _selected_content_id(launchpad_input)
	var profile_id := _selected_content_id(mission_profile_input)
	if not content_registry.rockets.has(rocket_id) or not content_registry.launchpads.has(pad_id) or not content_registry.mission_profiles.has(profile_id):
		status_label.text = "FLIGHT CONFIGURATION UNAVAILABLE"
		return false
	var rocket: Dictionary = content_registry.rockets[rocket_id]
	var pad: Dictionary = content_registry.launchpads[pad_id]
	var profile: Dictionary = content_registry.mission_profiles[profile_id]
	var selected_features: Array = profile.get("features", [])
	var validation: Dictionary = content_registry.validate_configuration(rocket_id, pad_id, selected_features)
	if not bool(validation.get("valid", false)):
		_sync_content_selectors()
		status_label.text = "LOADOUT REJECTED — %s" % str(validation.get("reason", "Invalid configuration"))
		return false
	var pack_versions: Dictionary = content_registry.pack_versions_for_definitions([rocket, pad, profile])
	if not simulator.configure_content(rocket, pad, profile_id, selected_features, pack_versions):
		_sync_content_selectors()
		status_label.text = "LOADOUT CAN ONLY CHANGE BEFORE FLIGHT"
		return false
	flight_view.set("simulator", simulator)
	_sync_tower_selection_controls()
	status_label.text = "READY — %s / %s" % [rocket.get("display_name", rocket_id), pad.get("display_name", pad_id)]
	return true

func _on_rocket_selected(_index: int) -> void:
	_populate_launchpad_selector()
	_populate_mission_profile_selector()
	_apply_selected_configuration()

func _on_launchpad_selected(_index: int) -> void:
	_populate_mission_profile_selector()
	_apply_selected_configuration()

func _on_mission_profile_selected(_index: int) -> void:
	_apply_selected_configuration()

func _sync_content_selectors() -> bool:
	for pack_id in simulator.selected_content_pack_versions:
		if not content_registry.packs.has(str(pack_id)):
			return false
		var installed_version := str(content_registry.packs[str(pack_id)].get("version", "0.0.0"))
		if installed_version != str(simulator.selected_content_pack_versions[pack_id]):
			return false
	var rocket_found := false
	for index in range(rocket_input.item_count):
		if str(rocket_input.get_item_metadata(index)) == simulator.selected_rocket_id:
			rocket_input.select(index)
			rocket_found = true
			break
	if not rocket_found:
		return false
	_populate_launchpad_selector()
	var pad_found := false
	for index in range(launchpad_input.item_count):
		if str(launchpad_input.get_item_metadata(index)) == simulator.selected_launchpad_id:
			launchpad_input.select(index)
			pad_found = true
			break
	if not pad_found:
		return false
	_populate_mission_profile_selector()
	var profile_found := false
	for index in range(mission_profile_input.item_count):
		if str(mission_profile_input.get_item_metadata(index)) == simulator.selected_mission_profile_id:
			mission_profile_input.select(index)
			profile_found = true
			break
	return profile_found

func _add_slider(parent: Container, caption: String, minimum: float, maximum: float, initial: float, suffix: String) -> HSlider:
	var group := VBoxContainer.new()
	group.custom_minimum_size = Vector2(145, 0)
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

func _add_button(parent: Container, caption: String, callback: Callable) -> Button:
	var button := Button.new()
	button.text = caption
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.custom_minimum_size = Vector2(112, 44)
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
	if not simulator.has_feature("base.feature.flight_plan"):
		status_label.text = "FLIGHT PLANS NOT INCLUDED IN THIS LOADOUT"
		return
	var plan: FlightPlan = simulator.flight_plan
	if simulator.start_plan(plan):
		autopilot_enabled = true
		status_label.text = "FLIGHT PLAN RUNNING — %s" % plan.display_name
	else:
		autopilot_enabled = false
		status_label.text = "FLIGHT PLAN FAILED — %s" % simulator.plan_error if not simulator.plan_error.is_empty() else "FLIGHT PLAN COULD NOT START"

func _on_toggle_autopilot() -> void:
	if not simulator.has_feature("base.feature.autopilot"):
		status_label.text = "AUTOPILOT NOT INCLUDED IN THIS LOADOUT"
		return
	autopilot_enabled = not autopilot_enabled
	if autopilot_enabled:
		simulator.set_manual_override(false)
		var active = simulator.stack.active_stage()
		var initial_throttle: float = active.throttle if active != null and active.engines_ignited else 0.0
		simulator.autopilot.engage(FlightAutopilot.Mode.GRAVITY_TURN, 80000.0, initial_throttle)
		status_label.text = "GRAVITY TURN AUTOPILOT ENGAGED"
	else:
		simulator.autopilot.disengage()
		simulator.plan_running = false
		status_label.text = "MANUAL FLIGHT CONTROL"

func _on_hot_stage() -> void:
	if not simulator.has_feature("base.feature.hot_staging"):
		status_label.text = "HOT STAGING NOT INCLUDED IN THIS LOADOUT"
		return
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
	if not simulator.has_feature("base.feature.ship_entry"):
		status_label.text = "SHIP ENTRY GUIDANCE NOT INCLUDED IN THIS LOADOUT"
		return
	simulator.stop_plan()
	simulator.set_manual_override(false)
	simulator.engage_entry_guidance()
	autopilot_enabled = false
	status_label.text = "SHIP ENTRY GUIDANCE ACTIVE — EXPERIMENTAL"

func _on_booster_return() -> void:
	if not simulator.has_feature("base.feature.booster_recovery"):
		status_label.text = "BOOSTER RECOVERY NOT INCLUDED IN THIS LOADOUT"
		return
	simulator.set_manual_override(false)
	if simulator.engage_booster_recovery(0.0):
		status_label.text = "BOOSTER RETURN GUIDANCE ACTIVE — EXPERIMENTAL"
	elif simulator.booster_body == null:
		status_label.text = "NO DETACHED BOOSTER AVAILABLE"
	elif simulator.booster_caught:
		status_label.text = "BOOSTER ALREADY CAUGHT"
	else:
		status_label.text = "BOOSTER RETURN UNAVAILABLE — NO PROPULSION"

func _on_booster_tower_catch() -> void:
	if not simulator.has_feature("base.feature.tower_catch"):
		status_label.text = "TOWER CATCH NOT INCLUDED IN THIS LOADOUT"
		return
	var result: Dictionary = simulator.attempt_booster_tower_catch()
	if bool(result.get("accepted", false)):
		status_label.text = "SUPER HEAVY CAUGHT AT %s" % ("PAD 1 / TOWER 1" if simulator.selected_booster_tower_id == "tower_1_pad_1" else "PAD 2 / TOWER 2")
	else:
		status_label.text = "BOOSTER CATCH REJECTED — %s" % str(result.get("reasons", []))

func _on_test_scenario_selected(_index: int) -> void:
	if test_scenario_input == null or test_scenario_input.selected < 0:
		return
	var scenario_id := str(test_scenario_input.get_item_metadata(test_scenario_input.selected))
	var definition: Dictionary = test_scenario_registry.get_scenario(scenario_id)
	status_label.text = "QA SCENARIO SELECTED — %s — PRESS LOAD SCENARIO" % str(definition.get("title", scenario_id))

func _on_load_test_scenario() -> void:
	if test_scenario_input == null or test_scenario_input.selected < 0:
		status_label.text = "SELECT A QA SCENARIO FIRST"
		return
	var scenario_id := str(test_scenario_input.get_item_metadata(test_scenario_input.selected))
	_apply_test_scenario(scenario_id)

func _on_reset_test_scenario() -> void:
	if active_test_scenario_id.is_empty():
		status_label.text = "NO ACTIVE QA SCENARIO TO RESET"
		return
	_apply_test_scenario(active_test_scenario_id)

func _apply_test_scenario(scenario_id: String) -> void:
	var snapshot: Dictionary = test_scenario_registry.build_snapshot(scenario_id)
	if snapshot.is_empty() or not test_scenario_registry.validate_snapshot(snapshot):
		status_label.text = "QA SCENARIO COULD NOT BE BUILT OR VALIDATED"
		return
	var restored = FlightSimulator.new()
	if not restored.from_dict(snapshot.state):
		status_label.text = "QA SCENARIO STATE COULD NOT BE RESTORED"
		return
	simulator = restored
	flight_view.set("simulator", simulator)
	active_test_scenario_id = scenario_id
	autopilot_enabled = simulator.plan_running or simulator.autopilot.mode != FlightAutopilot.Mode.OFF
	fixed_step_accumulator = 0.0
	time_warp_index = 0
	simulation_paused = false
	if throttle_control != null:
		throttle_control.set_block_signals(true)
		throttle_control.value = 0.0
		throttle_control.set_block_signals(false)
	if pitch_control != null:
		pitch_control.set_block_signals(true)
		pitch_control.value = rad_to_deg(simulator.vehicle.attitude_rad)
		pitch_control.set_block_signals(false)
	if gimbal_control != null:
		gimbal_control.set_block_signals(true)
		gimbal_control.value = 0.0
		gimbal_control.set_block_signals(false)
	if roll_control != null:
		roll_control.set_block_signals(true)
		roll_control.value = 0.0
		roll_control.set_block_signals(false)
	if time_warp_button != null:
		time_warp_button.text = "TIME 1X"
	if pause_button != null:
		pause_button.text = "PAUSE"
	if engine_button != null:
		var active_stage = simulator.stack.active_stage()
		engine_button.text = "ENGINES LIVE" if active_stage != null and active_stage.engines_ignited else "IGNITE"
	_sync_tower_selection_controls()
	last_sample = simulator.vehicle.telemetry()
	_update_telemetry(last_sample)
	status_label.text = "QA SCENARIO LOADED — %s — RESET RETURNS TO THIS STATE" % str(snapshot.get("title", scenario_id))

func _on_ship_tower_catch() -> void:
	if not simulator.has_feature("base.feature.tower_catch"):
		status_label.text = "TOWER CATCH NOT INCLUDED IN THIS LOADOUT"
		return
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
	if not simulator.has_feature("base.feature.engine_failures"):
		status_label.text = "ENGINE FAILURE SYSTEM NOT INCLUDED IN THIS LOADOUT"
		return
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
	file.store_string(JSON.stringify(simulator.to_dict(), "\t"))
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
	var content_available := _sync_content_selectors()
	_sync_tower_selection_controls()
	autopilot_enabled = simulator.plan_running or simulator.autopilot.mode != FlightAutopilot.Mode.OFF
	status_label.text = "FLIGHT SNAPSHOT RESTORED" if content_available else "SNAPSHOT RESTORED — REQUIRED CONTENT PACK MISSING; SIMULATION STATE PRESERVED"
	_update_telemetry(simulator.vehicle.telemetry())


func _on_reset() -> void:
	simulator = FlightSimulator.new()
	flight_view.set("simulator", simulator)
	_apply_selected_configuration()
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
