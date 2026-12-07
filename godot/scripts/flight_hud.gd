extends CanvasLayer
class_name FlightHud

const LaunchFacilityRegistry = preload("res://scripts/launch_facility_registry.gd")
const ResearchCatalog = preload("res://scripts/research_vehicle_catalog.gd")
const HistoricalFlightCatalog = preload("res://scripts/historical_flight_catalog.gd")

signal throttle_changed(value: float)
signal attitude_changed(pitch: float,yaw: float,roll: float)
signal control_mode_changed(mode: String)
signal engine_shutdown_requested
signal engine_toggle_requested(index: int)
signal auto_test_flight_requested
signal atmosphere_settings_changed(settings: Dictionary)
signal render_quality_changed(quality: String)
signal reset_flight_requested
signal fire_suppression_requested
signal save_debug_log_requested
signal pause_requested
signal resume_requested
signal exit_to_menu_requested
signal camera_mode_changed(mode: String)
signal enter_flight_deck_requested
signal ui_action(action: String, detail: String)
signal throttle_override_reset_requested
signal time_warp_changed(scale: float)
signal time_warp_event_requested(event_name: String)
signal flight_plan_requested(plan: Dictionary)
signal world_selected(slot_index: int)
signal world_reset_requested(slot_index: int)
signal mechazilla_command_requested(command_name: String)
signal stage_action_requested
signal diagnostics_refresh_requested
signal diagnostics_action_requested(issue_id: String, action: String)
signal diagnostics_filter_changed(severity: String, status: String)

var telemetry_label: Label
var vehicle_status_label: Label
var vehicle_profile_selector: OptionButton
var failure_scenario_selector: OptionButton
var vehicle_profile_info_label: Label
var failure_scenario_info_label: Label
var plan_altitude_label: Label
var fire_suppression_button: Button
var stage_action_button: Button
var flight_history_window: Window
var historical_flight_selector: OptionButton
var historical_flight_info_label: Label
var throttle_slider: HSlider
var pitch_slider: HSlider
var yaw_slider: HSlider
var roll_slider: HSlider
var mode_selector: OptionButton
var engine_buttons: Array[Button] = []
var engine_cutoff_button: Button
var autopilot_status_label: Label
var atmosphere_window: Window
var atmosphere_sliders: Dictionary = {}
var render_quality_selector: OptionButton
var pause_overlay: Control
var pause_status_label: Label
var camera_selector: OptionButton
var main_menu_overlay: Control
var controls_panel: PanelContainer
var ship_settings_button: Button
var throttle_auto_button: Button
var time_warp_window: Window
var plan_flight_window: Window
var plan_type_selector: OptionButton
var launch_site_selector: OptionButton
var destination_selector: OptionButton
var facility_status_label: Label
var plan_altitude_slider: HSlider
var plan_inclination_slider: HSlider
var warp_scale_selector: OptionButton
var warp_event_selector: OptionButton
var credits_window: Window
var world_slot_labels: Array[Label] = []
var world_slot_buttons: Array[Button] = []
var world_reset_buttons: Array[Button] = []
var world_reset_confirmation: ConfirmationDialog
var operations_window: Window
var pending_world_reset_slot := -1
var attitude_pad: PanelContainer
var held_attitude: Dictionary = {}
var pilot_ui_visible := false
var diagnostics_window: Window
var diagnostics_text: TextEdit
var diagnostics_status_label: Label
var diagnostics_report := "No diagnostic report is available yet."
var diagnostics_issue_id_input: LineEdit
var diagnostics_severity_filter: OptionButton
var diagnostics_status_filter: OptionButton


func set_diagnostics_report(report: String, summary: Dictionary) -> void:
	diagnostics_report = report
	var counts: Dictionary = summary.get("counts",{})
	var open_count := int(summary.get("open_issues",0))
	var highest := str(summary.get("highest_open_severity","NONE"))
	if diagnostics_status_label != null:
		diagnostics_status_label.text = "WORLD %s  |  %d ACTIVE  |  %s" % [str(summary.get("world_id","—")),open_count,highest]
		if highest == "CRITICAL":
			diagnostics_status_label.add_theme_color_override("font_color",Color(1.0,0.28,0.22))
		elif highest == "ERROR":
			diagnostics_status_label.add_theme_color_override("font_color",Color(1.0,0.58,0.24))
		else:
			diagnostics_status_label.add_theme_color_override("font_color",Color(0.62,0.82,0.92))
	if diagnostics_text != null and is_instance_valid(diagnostics_text):
		diagnostics_text.text = diagnostics_report


func _open_diagnostics_window() -> void:
	diagnostics_refresh_requested.emit()
	if diagnostics_window == null or not is_instance_valid(diagnostics_window):
		diagnostics_window = Window.new()
		diagnostics_window.title = "FLIGHT DIAGNOSTICS"
		var available_size := get_viewport().get_visible_rect().size
		diagnostics_window.size = Vector2i(maxi(320,mini(760,int(available_size.x)-24)),maxi(300,mini(620,int(available_size.y)-48)))
		diagnostics_window.min_size = Vector2i(mini(480,diagnostics_window.size.x),mini(360,diagnostics_window.size.y))
		diagnostics_window.transient = true
		add_child(diagnostics_window)
		var layout := VBoxContainer.new()
		layout.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		layout.add_theme_constant_override("separation",8)
		diagnostics_window.add_child(layout)
		diagnostics_status_label = Label.new()
		diagnostics_status_label.text = "Loading diagnostic status..."
		diagnostics_status_label.add_theme_font_size_override("font_size",14)
		layout.add_child(diagnostics_status_label)
		diagnostics_text = TextEdit.new()
		diagnostics_text.editable = false
		diagnostics_text.size_flags_vertical = Control.SIZE_EXPAND_FILL
		diagnostics_text.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
		diagnostics_text.add_theme_font_size_override("font_size",13)
		layout.add_child(diagnostics_text)
		var filters := HBoxContainer.new()
		layout.add_child(filters)
		diagnostics_severity_filter = OptionButton.new()
		for filter_name in ["ALL", "INFO", "WARNING", "ERROR", "CRITICAL"]:
			diagnostics_severity_filter.add_item(filter_name)
		diagnostics_severity_filter.item_selected.connect(func(_index: int): _emit_diagnostics_filter())
		filters.add_child(diagnostics_severity_filter)
		diagnostics_status_filter = OptionButton.new()
		for filter_name in ["ALL", "OPEN", "ACKNOWLEDGED", "RESOLVED"]:
			diagnostics_status_filter.add_item(filter_name)
		diagnostics_status_filter.item_selected.connect(func(_index: int): _emit_diagnostics_filter())
		filters.add_child(diagnostics_status_filter)
		var issue_actions := HBoxContainer.new()
		layout.add_child(issue_actions)
		diagnostics_issue_id_input = LineEdit.new()
		diagnostics_issue_id_input.placeholder_text = "Issue ID (e.g. FD-000001)"
		diagnostics_issue_id_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		issue_actions.add_child(diagnostics_issue_id_input)
		var acknowledge_button := Button.new()
		acknowledge_button.text = "ACKNOWLEDGE"
		acknowledge_button.pressed.connect(func(): diagnostics_action_requested.emit(diagnostics_issue_id_input.text.strip_edges(), "ACKNOWLEDGE"))
		issue_actions.add_child(acknowledge_button)
		var resolve_button := Button.new()
		resolve_button.text = "RESOLVE"
		resolve_button.pressed.connect(func(): diagnostics_action_requested.emit(diagnostics_issue_id_input.text.strip_edges(), "RESOLVE"))
		issue_actions.add_child(resolve_button)
		var actions := HBoxContainer.new()
		layout.add_child(actions)
		var copy_button := Button.new()
		copy_button.text = "COPY REPORT"
		copy_button.pressed.connect(func(): DisplayServer.clipboard_set(diagnostics_report))
		actions.add_child(copy_button)
		var refresh_button := Button.new()
		refresh_button.text = "REFRESH"
		refresh_button.pressed.connect(func(): diagnostics_refresh_requested.emit())
		actions.add_child(refresh_button)
		var close_button := Button.new()
		close_button.text = "CLOSE"
		close_button.pressed.connect(func(): diagnostics_window.hide())
		actions.add_child(close_button)
	set_diagnostics_report(diagnostics_report,{"world_id":"—","open_issues":0,"highest_open_severity":"NONE","counts":{}})
	diagnostics_window.popup_centered()


func _emit_diagnostics_filter() -> void:
	if diagnostics_severity_filter == null or diagnostics_status_filter == null:
		return
	diagnostics_filter_changed.emit(diagnostics_severity_filter.get_item_text(diagnostics_severity_filter.selected), diagnostics_status_filter.get_item_text(diagnostics_status_filter.selected))


func _ready() -> void:
	var root := Control.new()
	root.process_mode = Node.PROCESS_MODE_ALWAYS
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(root)
	var panel := PanelContainer.new()
	panel.position = Vector2(14,14)
	panel.custom_minimum_size = Vector2(820,235)
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color(0.035,0.045,0.055,0.94)
	panel_style.border_color = Color(0.26,0.31,0.35,0.95)
	panel_style.set_border_width_all(1)
	panel_style.set_corner_radius_all(8)
	panel_style.content_margin_left = 12.0
	panel_style.content_margin_right = 12.0
	panel_style.content_margin_top = 10.0
	panel_style.content_margin_bottom = 10.0
	panel.add_theme_stylebox_override("panel",panel_style)
	root.add_child(panel)
	var box := VBoxContainer.new()
	panel.add_child(box)
	var title_row := HBoxContainer.new()
	box.add_child(title_row)
	var title := Label.new()
	title.text = "STARSHIP FLIGHT TEST  /  TELEMETRY"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_color_override("font_color",Color(1.0,0.59,0.25))
	title.add_theme_font_size_override("font_size",15)
	title_row.add_child(title)
	var diagnostics_button := Button.new()
	diagnostics_button.text = "DIAGNOSTICS"
	diagnostics_button.custom_minimum_size = Vector2(112,38)
	diagnostics_button.tooltip_text = "Open structured fault history and recommended corrective actions"
	diagnostics_button.pressed.connect(_open_diagnostics_window)
	title_row.add_child(diagnostics_button)
	var pilot_ui_button := Button.new()
	pilot_ui_button.text = "PILOT UI"
	pilot_ui_button.custom_minimum_size = Vector2(82,38)
	pilot_ui_button.pressed.connect(func():
		pilot_ui_visible = not pilot_ui_visible
		controls_panel.visible = pilot_ui_visible
		if attitude_pad != null:
			attitude_pad.visible = pilot_ui_visible
		pilot_ui_button.text = "HIDE UI" if pilot_ui_visible else "PILOT UI")
	title_row.add_child(pilot_ui_button)
	var time_button := Button.new()
	time_button.text = "TIME"
	time_button.custom_minimum_size = Vector2(64,38)
	time_button.tooltip_text = "Cycle dawn, noon, sunset, night"
	time_button.pressed.connect(func(): ui_action.emit("TIME_OF_DAY_CYCLE","manual_cycle"))
	title_row.add_child(time_button)
	camera_selector = OptionButton.new()
	camera_selector.custom_minimum_size = Vector2(142,38)
	for camera_mode in ["ORBITAL","CINEMATIC","FLAP CAM","ENGINE CAM","TOWER CAM"]:
		camera_selector.add_item(camera_mode)
	camera_selector.item_selected.connect(func(i:int):
		var modes := ["ORBITAL","CINEMATIC","FLAP CAM","ENGINE CAM","TOWER CAM"]
		camera_mode_changed.emit(modes[i])
		ui_action.emit("CAMERA_MODE",modes[i]))
	title_row.add_child(camera_selector)
	var facility_button := Button.new()
	facility_button.text = "MECHAZILLA OPS"
	facility_button.custom_minimum_size = Vector2(116,38)
	facility_button.pressed.connect(_open_operations)
	title_row.add_child(facility_button)
	var warp_button := Button.new()
	warp_button.text = "TIME WARP"
	warp_button.custom_minimum_size = Vector2(100,38)
	warp_button.pressed.connect(_open_time_warp)
	title_row.add_child(warp_button)
	ship_settings_button = Button.new()
	ship_settings_button.text = "SHIP SETTINGS"
	ship_settings_button.custom_minimum_size = Vector2(116,38)
	title_row.add_child(ship_settings_button)
	ship_settings_button.pressed.connect(_toggle_ship_settings)
	var pause_button := Button.new()
	pause_button.text = "Ⅱ  PAUSE"
	pause_button.custom_minimum_size = Vector2(92,38)
	pause_button.pressed.connect(func(): ui_action.emit("PAUSE_MENU","opened"); pause_requested.emit())
	title_row.add_child(pause_button)
	stage_action_button = Button.new()
	stage_action_button.text = "ARM HOT STAGE"
	stage_action_button.custom_minimum_size = Vector2(132,38)
	stage_action_button.visible = false
	stage_action_button.pressed.connect(func(): stage_action_requested.emit())
	title_row.add_child(stage_action_button)
	telemetry_label = Label.new()
	telemetry_label.add_theme_font_size_override("font_size",13)
	telemetry_label.text = "ALT 0 m  |  VERT 0 m/s\nFUEL 100%  |  MASS 570 t"
	box.add_child(telemetry_label)
	vehicle_status_label = Label.new()
	vehicle_status_label.text = "VEHICLE / STARSHIP V3 · 52.1 m × 9.0 m · DIMENSIONS DOCUMENTED"
	vehicle_status_label.add_theme_font_size_override("font_size",12)
	vehicle_status_label.add_theme_color_override("font_color",Color(0.72,0.82,0.88))
	box.add_child(vehicle_status_label)
	fire_suppression_button = Button.new()
	fire_suppression_button.text = "SUPPRESS POST-LANDING FIRE"
	fire_suppression_button.custom_minimum_size.y = 34
	fire_suppression_button.visible = false
	fire_suppression_button.pressed.connect(func(): fire_suppression_requested.emit())
	box.add_child(fire_suppression_button)
	facility_status_label = Label.new()
	facility_status_label.text = "MECHAZILLA  /  STANDBY"
	facility_status_label.add_theme_font_size_override("font_size",12)
	facility_status_label.add_theme_color_override("font_color",Color(0.85,0.78,0.62))
	box.add_child(facility_status_label)
	controls_panel = PanelContainer.new()
	var controls := controls_panel
	controls.anchor_left = 0.68
	controls.anchor_right = 1.0
	controls.anchor_top = 0.14
	controls.anchor_bottom = 1.0
	controls.offset_left = 0.0
	controls.offset_right = -14.0
	controls.offset_top = 0.0
	controls.offset_bottom = -14.0
	controls.visible = false
	root.add_child(controls)
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var controls_style := StyleBoxFlat.new()
	controls_style.bg_color = Color(0.035,0.045,0.055,0.97)
	controls_style.border_color = Color(0.26,0.31,0.35,0.95)
	controls_style.set_border_width_all(1)
	controls_style.set_corner_radius_all(8)
	controls.add_theme_stylebox_override("panel",controls_style)
	controls.add_child(scroll)
	var content := VBoxContainer.new()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(content)
	var mode_row := HBoxContainer.new()
	content.add_child(mode_row)
	var mode_label := Label.new()
	mode_label.text = "FLIGHT MODE"
	mode_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mode_row.add_child(mode_label)
	mode_selector = OptionButton.new()
	for mode in ["MANUAL","AUTOPILOT"]: mode_selector.add_item(mode)
	mode_selector.item_selected.connect(func(i:int): control_mode_changed.emit(["MANUAL","AUTOPILOT"][i]))
	mode_row.add_child(mode_selector)
	var auto := Button.new()
	auto.text = "LAUNCH SELECTED FLIGHT PLAN"
	auto.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	auto.custom_minimum_size.y = 58
	auto.add_theme_color_override("font_color",Color(1.0,0.96,0.91))
	auto.add_theme_font_size_override("font_size",16)
	auto.pressed.connect(func(): auto_test_flight_requested.emit())
	content.add_child(auto)
	var plan_button := Button.new()
	plan_button.text = "PLAN FLIGHT  /  SUBORBITAL OR ORBITAL"
	plan_button.custom_minimum_size.y = 42
	plan_button.pressed.connect(_open_plan_flight)
	content.add_child(plan_button)
	var history_button := Button.new()
	history_button.text = "FLIGHT HISTORY / 20 RESEARCH REFERENCES"
	history_button.custom_minimum_size.y = 40
	history_button.pressed.connect(_open_flight_history)
	content.add_child(history_button)
	var auto_hint := Label.new()
	auto_hint.text = "Plan the trajectory, then launch under manual or autopilot control."
	auto_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	auto_hint.add_theme_color_override("font_color",Color(0.68,0.74,0.78))
	content.add_child(auto_hint)
	autopilot_status_label = Label.new()
	autopilot_status_label.text = "AUTOPILOT / STANDBY"
	autopilot_status_label.add_theme_color_override("font_color",Color(1.0,0.59,0.25))
	content.add_child(autopilot_status_label)
	var env := Button.new()
	env.text = "ATMOSPHERE / WIND SETTINGS"
	env.custom_minimum_size.y = 40
	env.pressed.connect(_open_atmosphere)
	content.add_child(env)
	var weather_label := Label.new()
	weather_label.text = "WORLD WEATHER"
	content.add_child(weather_label)
	var weather_selector := OptionButton.new()
	for weather_name in ["CLEAR","CLOUDY","OVERCAST","FOG","STORM"]:
		weather_selector.add_item(weather_name)
	weather_selector.item_selected.connect(func(index:int):
		var presets := ["CLEAR","CLOUDY","OVERCAST","FOG","STORM"]
		ui_action.emit("WEATHER_PRESET",presets[index]))
	content.add_child(weather_selector)
	var cycle_button := Button.new()
	cycle_button.text = "TOGGLE AUTOMATIC DAY / NIGHT"
	cycle_button.custom_minimum_size.y = 38
	cycle_button.pressed.connect(func(): ui_action.emit("DAY_CYCLE_TOGGLE","user_toggle"))
	content.add_child(cycle_button)
	_build_atmosphere_window()
	throttle_slider = _add_slider(content,"THROTTLE  /  PILOT OVERRIDE",0.0,1.0,0.0)
	throttle_slider.value_changed.connect(func(v:float): throttle_changed.emit(v))
	throttle_auto_button = Button.new()
	throttle_auto_button.text = "RETURN TO AUTOPILOT THROTTLE"
	throttle_auto_button.visible = false
	throttle_auto_button.pressed.connect(func(): throttle_override_reset_requested.emit(); ui_action.emit("THROTTLE_OVERRIDE_RESET","guidance throttle restored"))
	content.add_child(throttle_auto_button)
	var pilot_label := Label.new()
	pilot_label.text = "ATTITUDE  /  ON-SCREEN BUTTONS"
	pilot_label.add_theme_color_override("font_color",Color(0.88,0.90,0.92))
	content.add_child(pilot_label)
	var pilot_hint := Label.new()
	pilot_hint.text = "Hold the directional buttons to command pitch, yaw and roll. Release to centre the input."
	pilot_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	pilot_hint.add_theme_color_override("font_color",Color(0.68,0.74,0.78))
	content.add_child(pilot_hint)
	var engine_label := Label.new()
	engine_label.text = "ENGINE MANUAL OVERRIDE  /  SL 1–3  ·  VAC 4–6"
	content.add_child(engine_label)
	var engine_row := HBoxContainer.new()
	content.add_child(engine_row)
	for i in range(6):
		var b := Button.new()
		b.text = "E%d ON" % (i+1)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size.y = 38
		var idx := i
		b.pressed.connect(func(): engine_toggle_requested.emit(idx))
		engine_row.add_child(b)
		engine_buttons.append(b)
	engine_cutoff_button = Button.new()
	engine_cutoff_button.text = "MASTER ENGINE CUTOFF"
	engine_cutoff_button.custom_minimum_size.y = 42
	engine_cutoff_button.pressed.connect(func(): engine_shutdown_requested.emit())
	content.add_child(engine_cutoff_button)
	var reset := Button.new()
	reset.text = "RESET / SPAWN"
	reset.custom_minimum_size.y = 40
	reset.pressed.connect(func(): ui_action.emit("RESET_FLIGHT","reset requested"); reset_flight_requested.emit())
	content.add_child(reset)
	_build_attitude_pad(root)
	_build_pause_menu(root)
	_build_main_menu(root)
	_build_time_warp_window()
	_build_operations_window()
	_build_plan_flight_window()
	_build_flight_history_window()
	_build_credits_window()


func _build_attitude_pad(root: Control) -> void:
	attitude_pad = PanelContainer.new()
	attitude_pad.name = "TouchAttitudePad"
	attitude_pad.anchor_left = 0.02
	attitude_pad.anchor_right = 0.30
	attitude_pad.anchor_top = 0.64
	attitude_pad.anchor_bottom = 0.98
	attitude_pad.offset_left = 0.0
	attitude_pad.offset_right = 0.0
	attitude_pad.offset_top = 0.0
	attitude_pad.offset_bottom = 0.0
	attitude_pad.visible = false
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.025,0.035,0.045,0.78)
	style.border_color = Color(0.34,0.40,0.44,0.8)
	style.set_border_width_all(1)
	style.set_corner_radius_all(10)
	style.content_margin_left = 8.0
	style.content_margin_right = 8.0
	style.content_margin_top = 8.0
	style.content_margin_bottom = 8.0
	attitude_pad.add_theme_stylebox_override("panel",style)
	root.add_child(attitude_pad)
	var grid := GridContainer.new()
	grid.columns = 3
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation",6)
	grid.add_theme_constant_override("v_separation",6)
	attitude_pad.add_child(grid)
	_add_attitude_hold_button(grid,"PITCH +","pitch",1.0)
	_add_attitude_hold_button(grid,"YAW LEFT","yaw",-1.0)
	_add_attitude_hold_button(grid,"ROLL LEFT","roll",-1.0)
	_add_attitude_hold_button(grid,"PITCH −","pitch",-1.0)
	_add_attitude_hold_button(grid,"YAW RIGHT","yaw",1.0)
	_add_attitude_hold_button(grid,"ROLL RIGHT","roll",1.0)

func _add_attitude_hold_button(parent: GridContainer, label_text: String, axis: String, value: float) -> void:
	var button := Button.new()
	button.text = label_text
	button.custom_minimum_size = Vector2(82.0,54.0)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.size_flags_vertical = Control.SIZE_EXPAND_FILL
	button.add_theme_font_size_override("font_size",13)
	var key := axis + (".positive" if value > 0.0 else ".negative")
	button.button_down.connect(func():
		held_attitude[key] = true
		_emit_held_attitude())
	button.button_up.connect(func():
		held_attitude.erase(key)
		_emit_held_attitude())
	parent.add_child(button)

func _emit_held_attitude() -> void:
	var pitch := float(held_attitude.get("pitch.positive",false))-float(held_attitude.get("pitch.negative",false))
	var yaw := float(held_attitude.get("yaw.positive",false))-float(held_attitude.get("yaw.negative",false))
	var roll := float(held_attitude.get("roll.positive",false))-float(held_attitude.get("roll.negative",false))
	attitude_changed.emit(pitch,yaw,roll)

func show_debug_log_copied() -> void:
	if autopilot_status_label != null:
		autopilot_status_label.text = "FLIGHT DEBUG LOG COPIED TO CLIPBOARD"


func show_debug_log_saved(message: String) -> void:
	if pause_status_label != null:
		pause_status_label.text = "DEBUG LOG: " + message
	if autopilot_status_label != null:
		autopilot_status_label.text = "DEBUG LOG SAVED / " + message


func show_debug_log_error(message: String) -> void:
	if pause_status_label != null:
		pause_status_label.text = "DEBUG LOG ERROR: " + message
	if autopilot_status_label != null:
		autopilot_status_label.text = "DEBUG LOG ERROR / " + message


func show_pause_menu() -> void:
	if pause_overlay != null:
		pause_overlay.visible = true


func hide_pause_menu() -> void:
	if pause_overlay != null:
		pause_overlay.visible = false


func _build_main_menu(root: Control) -> void:
	main_menu_overlay = Control.new()
	main_menu_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	main_menu_overlay.visible = false
	main_menu_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	root.add_child(main_menu_overlay)
	var shade := ColorRect.new()
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.color = Color(0.005,0.01,0.02,0.88)
	main_menu_overlay.add_child(shade)
	world_reset_confirmation = ConfirmationDialog.new()
	world_reset_confirmation.title = "RESET WORLD"
	world_reset_confirmation.dialog_text = "This replaces the selected World and removes its previous recovery backup. Continue?"
	world_reset_confirmation.confirmed.connect(func():
		if pending_world_reset_slot >= 0:
			world_reset_requested.emit(pending_world_reset_slot)
		pending_world_reset_slot = -1)
	main_menu_overlay.add_child(world_reset_confirmation)
	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.position = Vector2(-310,-260)
	panel.custom_minimum_size = Vector2(620,520)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.035,0.045,0.055,0.99)
	style.border_color = Color(0.92,0.40,0.08,0.95)
	style.set_border_width_all(2)
	style.set_corner_radius_all(10)
	style.content_margin_left = 26.0
	style.content_margin_right = 26.0
	style.content_margin_top = 24.0
	style.content_margin_bottom = 24.0
	panel.add_theme_stylebox_override("panel",style)
	main_menu_overlay.add_child(panel)
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation",12)
	panel.add_child(stack)
	var heading := Label.new()
	heading.text = "STARSHIP FLIGHT SIMULATOR"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_font_size_override("font_size",24)
	heading.add_theme_color_override("font_color",Color(1.0,0.59,0.25))
	stack.add_child(heading)
	var subtitle := Label.new()
	subtitle.text = "SANDBOX NETWORK  /  SELECT ONE OF FOUR WORLDS"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_color_override("font_color",Color(0.68,0.74,0.78))
	stack.add_child(subtitle)
	world_slot_labels.clear()
	world_slot_buttons.clear()
	world_reset_buttons.clear()
	for slot_index in range(4):
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation",10)
		var slot_label := Label.new()
		slot_label.custom_minimum_size.x = 245.0
		slot_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		slot_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		row.add_child(slot_label)
		var load_button := Button.new()
		load_button.custom_minimum_size = Vector2(130,48)
		var captured_slot := slot_index
		load_button.pressed.connect(func(): world_selected.emit(captured_slot))
		row.add_child(load_button)
		var reset_button := Button.new()
		reset_button.text = "RESET"
		reset_button.custom_minimum_size = Vector2(92,48)
		reset_button.pressed.connect(func():
			pending_world_reset_slot = captured_slot
			world_reset_confirmation.popup_centered())
		row.add_child(reset_button)
		stack.add_child(row)
		world_slot_labels.append(slot_label)
		world_slot_buttons.append(load_button)
		world_reset_buttons.append(reset_button)
	var footer := Label.new()
	footer.text = "Each World has its own persistent vehicles, facilities, damage, inventory and simulation state."
	footer.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	footer.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	footer.add_theme_color_override("font_color",Color(0.68,0.74,0.78))
	stack.add_child(footer)


func set_world_slots(slots: Array) -> void:
	for slot_index in range(mini(4,slots.size())):
		var slot: Dictionary = slots[slot_index]
		var exists := bool(slot.get("exists",false))
		var valid := bool(slot.get("valid",false))
		var display_name := str(slot.get("display_name","World %d" % (slot_index+1)))
		world_slot_labels[slot_index].text = "WORLD %d  /  %s" % [slot_index+1,display_name]
		if not exists:
			world_slot_labels[slot_index].text += "  •  EMPTY"
			world_slot_buttons[slot_index].text = "CREATE WORLD"
			world_slot_buttons[slot_index].disabled = false
		elif valid:
			world_slot_labels[slot_index].text += "  •  SAVED"
			world_slot_buttons[slot_index].text = "LOAD WORLD"
			world_slot_buttons[slot_index].disabled = false
		else:
			world_slot_labels[slot_index].text += "  •  CORRUPT"
			world_slot_buttons[slot_index].text = "UNAVAILABLE"
			world_slot_buttons[slot_index].disabled = true
		world_reset_buttons[slot_index].disabled = not exists

func show_main_menu() -> void:
	if main_menu_overlay != null:
		main_menu_overlay.visible = true


func hide_main_menu() -> void:
	if main_menu_overlay != null:
		main_menu_overlay.visible = false


func _build_pause_menu(root: Control) -> void:
	pause_overlay = Control.new()
	pause_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	pause_overlay.visible = false
	pause_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	root.add_child(pause_overlay)
	var shade := ColorRect.new()
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.color = Color(0.005,0.01,0.02,0.78)
	pause_overlay.add_child(shade)
	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.position = Vector2(-210,-245)
	panel.custom_minimum_size = Vector2(420,490)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.035,0.045,0.055,0.99)
	style.border_color = Color(0.92,0.40,0.08,0.95)
	style.set_border_width_all(2)
	style.set_corner_radius_all(10)
	style.content_margin_left = 22.0
	style.content_margin_right = 22.0
	style.content_margin_top = 22.0
	style.content_margin_bottom = 22.0
	panel.add_theme_stylebox_override("panel",style)
	pause_overlay.add_child(panel)
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation",12)
	panel.add_child(stack)
	var heading := Label.new()
	heading.text = "FLIGHT PAUSED"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_font_size_override("font_size",22)
	heading.add_theme_color_override("font_color",Color(1.0,0.59,0.25))
	stack.add_child(heading)
	pause_status_label = Label.new()
	pause_status_label.text = "SIMULATION STATE PRESERVED"
	pause_status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pause_status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	stack.add_child(pause_status_label)
	var resume := Button.new()
	resume.text = "RESUME GAME"
	resume.custom_minimum_size.y = 52
	resume.pressed.connect(func(): ui_action.emit("RESUME_GAME","resume requested"); hide_pause_menu(); resume_requested.emit())
	stack.add_child(resume)
	var settings := Button.new()
	settings.text = "SETTINGS"
	settings.custom_minimum_size.y = 48
	settings.pressed.connect(func(): ui_action.emit("SETTINGS","atmosphere and wind settings"); _open_atmosphere())
	stack.add_child(settings)
	var credits := Button.new()
	credits.text = "CREDITS / ASSET LICENCES"
	credits.custom_minimum_size.y = 44
	credits.pressed.connect(func(): ui_action.emit("CREDITS","asset attribution opened"); credits_window.popup_centered())
	stack.add_child(credits)
	var debug := Button.new()
	debug.text = "OPEN DEBUG LOG FOLDER"
	debug.custom_minimum_size.y = 48
	debug.pressed.connect(func(): ui_action.emit("DEBUG_EXPORT","save and open debug folder"); save_debug_log_requested.emit())
	stack.add_child(debug)
	var menu := Button.new()
	menu.text = "EXIT TO MENU"
	menu.custom_minimum_size.y = 48
	menu.pressed.connect(func(): ui_action.emit("EXIT_TO_MENU","return to flight test menu"); hide_pause_menu(); exit_to_menu_requested.emit())
	stack.add_child(menu)


func _build_atmosphere_window() -> void:
	atmosphere_window = Window.new()
	atmosphere_window.title = "ENVIRONMENT / RENDER SETTINGS"
	atmosphere_window.size = Vector2i(560,520)
	atmosphere_window.min_size = Vector2i(440,390)
	add_child(atmosphere_window)
	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left",16)
	margin.add_theme_constant_override("margin_right",16)
	margin.add_theme_constant_override("margin_top",12)
	margin.add_theme_constant_override("margin_bottom",12)
	atmosphere_window.add_child(margin)
	var content := VBoxContainer.new()
	margin.add_child(content)
	_add_environment_slider(content,"SEA-LEVEL DENSITY","sea_level_density_kg_m3",0.2,2.0,1.225,0.025)
	_add_environment_slider(content,"SCALE HEIGHT","scale_height_m",3000,16000,8500,100)
	_add_environment_slider(content,"GRAVITY","gravity_m_s2",1,15,9.81,0.1)
	_add_environment_slider(content,"WIND SPEED","wind_speed_m_s",0,40,0,0.5)
	_add_environment_slider(content,"WIND DIRECTION","wind_direction_degrees",0,359,0,1)
	var quality_label := Label.new()
	quality_label.text = "RENDER QUALITY"
	content.add_child(quality_label)
	render_quality_selector = OptionButton.new()
	render_quality_selector.add_item("MOBILE BALANCED")
	render_quality_selector.add_item("HIGH DETAIL")
	render_quality_selector.item_selected.connect(func(i:int):
		render_quality_changed.emit("HIGH" if i == 1 else "BALANCED")
		ui_action.emit("RENDER_QUALITY","HIGH" if i == 1 else "BALANCED"))
	content.add_child(render_quality_selector)
	var quality_hint := Label.new()
	quality_hint.text = "High Detail enables screen-space ambient occlusion and longer shadow range."
	quality_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	content.add_child(quality_hint)
	var close := Button.new()
	close.text = "CLOSE"
	close.pressed.connect(atmosphere_window.hide)
	content.add_child(close)

func _add_environment_slider(parent: VBoxContainer,title_text:String,key:String,minimum:float,maximum:float,initial:float,step:float) -> void:
	var label := Label.new()
	label.text = title_text
	parent.add_child(label)
	var slider := HSlider.new()
	slider.min_value = minimum
	slider.max_value = maximum
	slider.step = step
	slider.value = initial
	slider.custom_minimum_size.y = 30
	parent.add_child(slider)
	atmosphere_sliders[key] = slider
	slider.value_changed.connect(func(_v:float): _emit_environment())

func set_launch_site_id(site_id: String) -> void:
	if launch_site_selector == null:
		return
	for index in range(launch_site_selector.item_count):
		if str(launch_site_selector.get_item_metadata(index)) == site_id:
			launch_site_selector.select(index)
			return
	launch_site_selector.select(0)


func set_camera_mode(mode: String) -> void:
	if camera_selector == null:
		return
	var modes := ["ORBITAL","CINEMATIC","FLAP CAM","ENGINE CAM","TOWER CAM"]
	var index := modes.find(mode)
	if index >= 0:
		camera_selector.select(index)


func set_render_quality(quality: String) -> void:
	if render_quality_selector != null:
		render_quality_selector.select(1 if quality == "HIGH" else 0)


func _open_atmosphere() -> void:
	atmosphere_window.popup_centered()

func _emit_environment() -> void:
	var settings := {}
	for key in atmosphere_sliders: settings[key] = atmosphere_sliders[key].value
	atmosphere_settings_changed.emit(settings)

func set_atmosphere_settings(settings:Dictionary) -> void:
	for key in atmosphere_sliders:
		if settings.has(key): atmosphere_sliders[key].set_value_no_signal(float(settings[key]))
	_emit_environment()

func _add_slider(parent:VBoxContainer,title_text:String,minimum:float,maximum:float,initial:float) -> HSlider:
	var row := HBoxContainer.new()
	parent.add_child(row)
	var label := Label.new()
	label.text = title_text
	label.custom_minimum_size.x = 95
	row.add_child(label)
	var slider := HSlider.new()
	slider.min_value = minimum
	slider.max_value = maximum
	slider.step = 0.01
	slider.value = initial
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slider.custom_minimum_size.y = 46
	row.add_child(slider)
	return slider

func _add_axis(parent:HBoxContainer,title_text:String) -> HSlider:
	var col := VBoxContainer.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(col)
	var label := Label.new()
	label.text = title_text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(label)
	var slider := HSlider.new()
	slider.min_value = -1
	slider.max_value = 1
	slider.step = 0.01
	slider.custom_minimum_size.y = 48
	col.add_child(slider)
	return slider

func _emit_axes(_v:float=0.0) -> void:
	attitude_changed.emit(pitch_slider.value,yaw_slider.value,roll_slider.value)

func _toggle_ship_settings() -> void:
	if controls_panel == null:
		return
	controls_panel.visible = not controls_panel.visible
	ship_settings_button.text = "CLOSE SETTINGS" if controls_panel.visible else "SHIP SETTINGS"
	ui_action.emit("SHIP_SETTINGS", "opened" if controls_panel.visible else "closed")


func _build_time_warp_window() -> void:
	time_warp_window = Window.new()
	time_warp_window.title = "TIME WARP / EVENT TARGET"
	time_warp_window.size = Vector2i(460,300)
	time_warp_window.min_size = Vector2i(420,280)
	add_child(time_warp_window)
	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left",18)
	margin.add_theme_constant_override("margin_right",18)
	margin.add_theme_constant_override("margin_top",16)
	margin.add_theme_constant_override("margin_bottom",16)
	time_warp_window.add_child(margin)
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation",10)
	margin.add_child(stack)
	var scale_label := Label.new()
	scale_label.text = "SIMULATION SPEED"
	stack.add_child(scale_label)
	warp_scale_selector = OptionButton.new()
	for label in ["1× REAL TIME","2×","5×","10× MAX"]:
		warp_scale_selector.add_item(label)
	warp_scale_selector.select(0)
	warp_scale_selector.item_selected.connect(func(i:int): time_warp_changed.emit([1.0,2.0,5.0,10.0][i]))
	stack.add_child(warp_scale_selector)
	var event_label := Label.new()
	event_label.text = "FAST-FORWARD TO EVENT"
	stack.add_child(event_label)
	warp_event_selector = OptionButton.new()
	for event_name in ["MECO","ORBIT INSERTION","FULL ORBIT","REENTRY","FLIP","LANDING","MECHAZILLA CATCH"]:
		warp_event_selector.add_item(event_name)
	stack.add_child(warp_event_selector)
	var warp_button := Button.new()
	warp_button.text = "WARP TO SELECTED EVENT"
	warp_button.custom_minimum_size.y = 48
	warp_button.pressed.connect(func(): time_warp_event_requested.emit(warp_event_selector.get_item_text(warp_event_selector.selected)))
	stack.add_child(warp_button)
	var close := Button.new()
	close.text = "CLOSE"
	close.pressed.connect(time_warp_window.hide)
	stack.add_child(close)


func _build_credits_window() -> void:
	credits_window = Window.new()
	credits_window.title = "CREDITS / THIRD-PARTY ASSETS"
	credits_window.size = Vector2i(620,380)
	credits_window.min_size = Vector2i(500,320)
	add_child(credits_window)
	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left",20)
	margin.add_theme_constant_override("margin_right",20)
	margin.add_theme_constant_override("margin_top",18)
	margin.add_theme_constant_override("margin_bottom",18)
	credits_window.add_child(margin)
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation",12)
	margin.add_child(stack)
	var attribution := Label.new()
	attribution.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	attribution.text = "STARSHIP V3 MODEL: “SpaceX Starship Block 3” by Clarence365, licensed under Creative Commons Attribution 4.0 (CC BY 4.0). Original source: https://sketchfab.com/3d-models/spacex-starship-block-3-6f6c6f88a3eb4b4d822fdca66733fbb2. Retrieved through haskaomni/blueprint (https://github.com/haskaomni/blueprint) and simplified for mobile using gltf-transform 4.5.1. The imported source contains a separate Ship and Super Heavy subtree; its Booster model has 13 Raptor positions, not the complete 33-engine arrangement, so the solo-Ship scene hides that Booster subtree. The separate Super Heavy visual uses original procedural 33-nozzle, ring-course, skirt, interstage and grid-fin geometry based on public research. Ship weld/course overlays and early-prototype weathering are procedural reconstructions, not SpaceX CAD. KSP Starship Expansion Project and Project StarCraft were used only as visual references; no KSP mod meshes or textures are copied. Simulator-controlled plumes, gimbal movement, flap aerodynamics and flight-control systems are original simulator implementations. Not affiliated with or endorsed by SpaceX."
	stack.add_child(attribution)
	var close := Button.new()
	close.text = "CLOSE"
	close.pressed.connect(credits_window.hide)
	stack.add_child(close)


func _open_time_warp() -> void:
	time_warp_window.popup_centered()


func _build_operations_window() -> void:
	operations_window = Window.new()
	operations_window.title = "MECHAZILLA / FACILITY OPERATIONS"
	operations_window.size = Vector2i(480,360)
	operations_window.min_size = Vector2i(420,320)
	add_child(operations_window)
	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left",18)
	margin.add_theme_constant_override("margin_right",18)
	margin.add_theme_constant_override("margin_top",16)
	margin.add_theme_constant_override("margin_bottom",16)
	operations_window.add_child(margin)
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation",10)
	margin.add_child(stack)
	var description := Label.new()
	description.text = "Operate the launch mount, quick-disconnect service boom, countdown and recovery arms. Interlocks prevent launch preparation during flight."
	description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	stack.add_child(description)
	for item in [{"label":"PREPARE / SERVICE VEHICLE","command":"PREPARE"},{"label":"START 10 SECOND COUNTDOWN","command":"COUNTDOWN"},{"label":"ABORT / SAFE FACILITY","command":"ABORT"},{"label":"OPEN ARMS (LANDING ONLY)","command":"ARMS_OPEN"},{"label":"RESET FACILITY STATE","command":"RESET"}]:
		var button := Button.new()
		button.text = item.label
		button.custom_minimum_size.y = 42
		var command_name: String = item.command
		button.pressed.connect(func(): mechazilla_command_requested.emit(command_name))
		stack.add_child(button)
	var close := Button.new()
	close.text = "CLOSE"
	close.pressed.connect(operations_window.hide)
	stack.add_child(close)

func _open_operations() -> void:
	operations_window.popup_centered()

func _build_flight_history_window() -> void:
	flight_history_window = Window.new()
	flight_history_window.title = "STARSHIP FLIGHT HISTORY / RESEARCH REFERENCE"
	flight_history_window.size = Vector2i(680,680)
	flight_history_window.min_size = Vector2i(480,420)
	add_child(flight_history_window)
	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left",18)
	margin.add_theme_constant_override("margin_right",18)
	margin.add_theme_constant_override("margin_top",16)
	margin.add_theme_constant_override("margin_bottom",16)
	flight_history_window.add_child(margin)
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation",10)
	margin.add_child(stack)
	var title := Label.new()
	title.text = "SOURCE-ORDERED FLIGHT EVENTS  /  NO FABRICATED TIMECODES"
	title.add_theme_color_override("font_color",Color(1.0,0.59,0.25))
	stack.add_child(title)
	historical_flight_selector = OptionButton.new()
	for record in HistoricalFlightCatalog.get_records():
		if not record is Dictionary:
			continue
		historical_flight_selector.add_item(str(record.get("id","Flight")))
		historical_flight_selector.set_item_metadata(historical_flight_selector.item_count-1,str(record.get("id","")))
	historical_flight_selector.item_selected.connect(_update_historical_flight_info)
	stack.add_child(historical_flight_selector)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	stack.add_child(scroll)
	historical_flight_info_label = Label.new()
	historical_flight_info_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	historical_flight_info_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	historical_flight_info_label.add_theme_color_override("font_color",Color(0.83,0.87,0.89))
	scroll.add_child(historical_flight_info_label)
	if historical_flight_selector.item_count > 0:
		historical_flight_selector.select(0)
		_update_historical_flight_info(0)
	var close := Button.new()
	close.text = "CLOSE"
	close.pressed.connect(flight_history_window.hide)
	stack.add_child(close)


func _update_historical_flight_info(index: int) -> void:
	if historical_flight_selector == null or historical_flight_info_label == null:
		return
	var record_id := str(historical_flight_selector.get_item_metadata(index))
	var record := HistoricalFlightCatalog.get_record(record_id)
	historical_flight_info_label.text = HistoricalFlightCatalog.get_record_display(record)


func _open_flight_history() -> void:
	if flight_history_window != null:
		flight_history_window.popup_centered_ratio(0.9)


func _build_plan_flight_window() -> void:
	plan_flight_window = Window.new()
	plan_flight_window.title = "FLIGHT PLAN"
	plan_flight_window.size = Vector2i(620,720)
	plan_flight_window.min_size = Vector2i(500,560)
	add_child(plan_flight_window)
	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left",18)
	margin.add_theme_constant_override("margin_right",18)
	margin.add_theme_constant_override("margin_top",16)
	margin.add_theme_constant_override("margin_bottom",16)
	plan_flight_window.add_child(margin)
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation",10)
	margin.add_child(stack)
	var vehicle_label := Label.new()
	vehicle_label.text = "VEHICLE CONFIGURATION  /  HISTORICAL ARTICLE OR GENERATION"
	stack.add_child(vehicle_label)
	vehicle_profile_selector = OptionButton.new()
	var profiles := ResearchCatalog.get_profiles()
	var default_profile_index := 0
	for profile in profiles:
		if not profile is Dictionary:
			continue
		vehicle_profile_selector.add_item(str(profile.get("name","Vehicle")))
		vehicle_profile_selector.set_item_metadata(vehicle_profile_selector.item_count-1,str(profile.get("id","")))
		if str(profile.get("id","")) == "v3_ship":
			default_profile_index = vehicle_profile_selector.item_count-1
	vehicle_profile_selector.select(default_profile_index)
	vehicle_profile_selector.item_selected.connect(_update_selected_profile_info)
	stack.add_child(vehicle_profile_selector)
	vehicle_profile_info_label = Label.new()
	vehicle_profile_info_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vehicle_profile_info_label.custom_minimum_size.y = 100
	vehicle_profile_info_label.add_theme_color_override("font_color",Color(0.72,0.80,0.84))
	stack.add_child(vehicle_profile_info_label)
	_update_selected_profile_info(default_profile_index)
	var failure_label := Label.new()
	failure_label.text = "OPTIONAL FAILURE CHALLENGE  /  OFF BY DEFAULT"
	stack.add_child(failure_label)
	failure_scenario_selector = OptionButton.new()
	for scenario in ResearchCatalog.get_failure_scenarios():
		if not scenario is Dictionary:
			continue
		failure_scenario_selector.add_item(str(scenario.get("name","Failure scenario")))
		failure_scenario_selector.set_item_metadata(failure_scenario_selector.item_count-1,str(scenario.get("id","none")))
	failure_scenario_selector.select(0)
	stack.add_child(failure_scenario_selector)
	failure_scenario_info_label = Label.new()
	failure_scenario_info_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	failure_scenario_info_label.add_theme_color_override("font_color",Color(0.72,0.80,0.84))
	stack.add_child(failure_scenario_info_label)
	failure_scenario_selector.item_selected.connect(_update_selected_failure_info)
	_update_selected_failure_info(0)
	var kind_label := Label.new()
	kind_label.text = "AUTOPILOT TRAJECTORY"
	stack.add_child(kind_label)
	plan_type_selector = OptionButton.new()
	plan_type_selector.add_item("SUBORBITAL TEST / 6 km")
	plan_type_selector.add_item("HIGH-ALTITUDE LANDING PRACTICE / 10–12.5 km")
	plan_type_selector.add_item("ORBITAL INSERTION / COAST")
	plan_type_selector.item_selected.connect(func(i:int):
		if i == 2:
			plan_altitude_slider.min_value = 80000.0
			plan_altitude_slider.max_value = 200000.0
			plan_altitude_slider.value = 150000.0
			plan_altitude_label.text = "TARGET ALTITUDE: 150.0 km"
		elif i == 1:
			plan_altitude_slider.min_value = 8000.0
			plan_altitude_slider.max_value = 15000.0
			plan_altitude_slider.value = 10000.0
			plan_altitude_label.text = "TARGET ALTITUDE: 10.0 km"
		else:
			plan_altitude_slider.min_value = 6000.0
			plan_altitude_slider.max_value = 50000.0
			plan_altitude_slider.value = 6000.0
			plan_altitude_label.text = "TARGET ALTITUDE: 6.0 km")
	stack.add_child(plan_type_selector)
	var site_label := Label.new()
	site_label.text = "ACTIVE LAUNCH FACILITY  /  PRINCESS HOUSE IS DESTINATION ONLY"
	stack.add_child(site_label)
	launch_site_selector = OptionButton.new()
	for facility in LaunchFacilityRegistry.all_facilities():
		launch_site_selector.add_item(str(facility.get("label",facility.get("id","FACILITY"))))
		launch_site_selector.set_item_metadata(launch_site_selector.item_count-1,str(facility.get("id","STARBASE")))
	launch_site_selector.select(0)
	stack.add_child(launch_site_selector)
	var destination_label := Label.new()
	destination_label.text = "LANDING DESTINATION"
	stack.add_child(destination_label)
	destination_selector = OptionButton.new()
	destination_selector.add_item("RETURN TO SELECTED LAUNCH SITE")
	destination_selector.add_item("PRINCESS HOUSE / SCUNTHORPE — LANDING ONLY")
	destination_selector.add_item("OFFSHORE / OCEAN SPLASHDOWN")
	stack.add_child(destination_selector)
	plan_altitude_label = Label.new()
	plan_altitude_label.text = "TARGET ALTITUDE: 6 km"
	stack.add_child(plan_altitude_label)
	plan_altitude_slider = HSlider.new()
	plan_altitude_slider.min_value = 6000.0
	plan_altitude_slider.max_value = 50000.0
	plan_altitude_slider.step = 500.0
	plan_altitude_slider.value = 6000.0
	plan_altitude_slider.value_changed.connect(func(v:float): plan_altitude_label.text = "TARGET ALTITUDE: %.1f km" % (v/1000.0))
	stack.add_child(plan_altitude_slider)
	var inclination_label := Label.new()
	inclination_label.text = "ORBITAL INCLINATION: 28.5°"
	stack.add_child(inclination_label)
	plan_inclination_slider = HSlider.new()
	plan_inclination_slider.min_value = 0.0
	plan_inclination_slider.max_value = 90.0
	plan_inclination_slider.step = 0.5
	plan_inclination_slider.value = 28.5
	plan_inclination_slider.value_changed.connect(func(v:float): inclination_label.text = "ORBITAL INCLINATION: %.1f°" % v)
	stack.add_child(plan_inclination_slider)
	var hint := Label.new()
	hint.text = "Orbital mode uses an experimental Earth-centred gravity and tangential insertion model. It is not a validated launch vehicle trajectory."
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	stack.add_child(hint)
	var start := Button.new()
	start.text = "APPLY PLAN + LAUNCH"
	start.custom_minimum_size.y = 48
	start.pressed.connect(func():
		flight_plan_requested.emit({"type":"ORBITAL" if plan_type_selector.selected == 2 else "SUBORBITAL","target_altitude_m":plan_altitude_slider.value,"inclination_degrees":plan_inclination_slider.value,"launch_site_id":str(launch_site_selector.get_item_metadata(launch_site_selector.selected)),"destination_id":"PRINCESS_HOUSE" if destination_selector.selected == 1 else ("OCEAN_SPLASHDOWN" if destination_selector.selected == 2 else "LAUNCH_SITE"),"vehicle_profile_id":str(vehicle_profile_selector.get_item_metadata(vehicle_profile_selector.selected)),"failure_scenario_id":str(failure_scenario_selector.get_item_metadata(failure_scenario_selector.selected))})
		plan_flight_window.hide())
	stack.add_child(start)
	var close := Button.new()
	close.text = "CANCEL"
	close.pressed.connect(plan_flight_window.hide)
	stack.add_child(close)


func _update_selected_profile_info(index: int) -> void:
	if vehicle_profile_selector == null or vehicle_profile_info_label == null:
		return
	var profile_id := str(vehicle_profile_selector.get_item_metadata(index))
	var profile := ResearchCatalog.get_profile(profile_id)
	if profile.is_empty():
		vehicle_profile_info_label.text = "Research profile unavailable."
		return
	vehicle_profile_info_label.text = ResearchCatalog.get_profile_display(profile) + "\n" + str(profile.get("handling_summary","")) + "\n" + str(profile.get("notes",""))
	# Keep the recovery destination and starting trajectory aligned with the selected vehicle.
	if profile_id in ["v1_ship","v2_ship"]:
		if destination_selector != null:
			destination_selector.select(2)
		if plan_type_selector != null and plan_altitude_slider != null:
			plan_type_selector.select(2)
			plan_altitude_slider.min_value = 80000.0
			plan_altitude_slider.max_value = 200000.0
			plan_altitude_slider.value = 150000.0
			if plan_altitude_label != null:
				plan_altitude_label.text = "TARGET ALTITUDE: 150.0 km"
	elif profile_id.begins_with("sn"):
		if destination_selector != null:
			destination_selector.select(0)
		if plan_type_selector != null and plan_altitude_slider != null:
			plan_type_selector.select(1)
			plan_altitude_slider.min_value = 8000.0
			plan_altitude_slider.max_value = 15000.0
			var historical_altitude := 12500.0 if profile_id == "sn8" else 10000.0
			plan_altitude_slider.value = historical_altitude
			if plan_altitude_label != null:
				plan_altitude_label.text = "TARGET ALTITUDE: %.1f km" % (historical_altitude/1000.0)
	elif profile_id == "v3_ship" and plan_type_selector != null and plan_altitude_slider != null and plan_type_selector.selected == 1:
		plan_type_selector.select(0)
		plan_altitude_slider.min_value = 6000.0
		plan_altitude_slider.max_value = 50000.0
		plan_altitude_slider.value = 6000.0
		if plan_altitude_label != null:
			plan_altitude_label.text = "TARGET ALTITUDE: 6.0 km"


func _update_selected_failure_info(index: int) -> void:
	if failure_scenario_selector == null or failure_scenario_info_label == null:
		return
	var scenario_id := str(failure_scenario_selector.get_item_metadata(index))
	var scenario := ResearchCatalog.get_failure_scenario(scenario_id)
	if scenario.is_empty():
		failure_scenario_info_label.text = "Failure scenario unavailable."
		return
	var reference_value: Variant = scenario.get("reference")
	var reference_text := "No historical reference" if reference_value == null else str(reference_value)
	failure_scenario_info_label.text = "%s · %s\n%s" % [
		reference_text,
		str(scenario.get("evidence_class","UNKNOWN")),
		str(scenario.get("handling_note",""))
	]


func set_vehicle_profile_info(profile: Dictionary) -> void:
	if profile.is_empty():
		return
	var profile_id := str(profile.get("id",""))
	if vehicle_profile_selector != null:
		for index in range(vehicle_profile_selector.item_count):
			if str(vehicle_profile_selector.get_item_metadata(index)) == profile_id:
				vehicle_profile_selector.select(index)
				_update_selected_profile_info(index)
				break
	var profile_engine_count := int(profile.get("engine_count",6))
	for engine_index in range(engine_buttons.size()):
		engine_buttons[engine_index].disabled = engine_index >= profile_engine_count
	if vehicle_status_label != null:
		var height_value: Variant = profile.get("height_m")
		var diameter_value: Variant = profile.get("diameter_m")
		var height_text := "UNKNOWN HEIGHT" if height_value == null else "%.1f m" % float(height_value)
		var diameter_text := "UNKNOWN DIAMETER" if diameter_value == null else "%.1f m" % float(diameter_value)
		vehicle_status_label.text = "VEHICLE / %s · %s × %s · %s DIMENSIONS" % [
			str(profile.get("name","UNKNOWN")),height_text,diameter_text,str(profile.get("dimension_evidence","UNKNOWN"))
		]


func _open_plan_flight() -> void:
	plan_flight_window.popup_centered()


func set_stage_control_state(state: String) -> void:
	if stage_action_button == null:
		return
	match state:
		"ARM":
			stage_action_button.visible = true
			stage_action_button.disabled = false
			stage_action_button.text = "ARM HOT STAGE"
		"WAIT":
			stage_action_button.visible = true
			stage_action_button.disabled = true
			stage_action_button.text = "VERIFYING HOT STAGE"
		"SEPARATE":
			stage_action_button.visible = true
			stage_action_button.disabled = false
			stage_action_button.text = "SEPARATE STAGES"
		"FAILED":
			stage_action_button.visible = true
			stage_action_button.disabled = true
			stage_action_button.text = "HOT STAGE FAULT"
		_:
			stage_action_button.visible = false
			stage_action_button.disabled = true


func update_telemetry(data:Dictionary) -> void:
	if telemetry_label == null: return
	var fuel_time_s := float(data.get("fuel_time_to_empty_s",-1.0))
	var fuel_time_text := "N/A" if fuel_time_s < 0.0 else "%.0f s" % fuel_time_s
	telemetry_label.text = "ALT  %5.0f m  |  SPEED %5.1f m/s\nVERT %+5.1f m/s  |  MACH %.2f\nFUEL %6.0f kg  (%3.0f%%)  |  MASS %.0f t\nDRY MASS SHARE  %.2f  |  T/W %.2f\nTHROTTLE %3.0f%%  |  THRUST %.2f MN\nENGINES %d ACTIVE  |  Q %.1f kPa  (MAX %.1f)\nPLAN %s  |  TARGET %.0f km\nLANDING ERROR %.1f m  |  FUEL RESERVE %2.0f%% / %2.0f%%\nFUEL MARGIN %.0f kg  |  %s  |  BURN TIME %s\nATM %.3f kg/m³  |  DRAG DECEL %.1f m/s²" % [
		float(data.get("altitude_m",0)),float(data.get("speed_m_s",0)),float(data.get("vertical_speed_m_s",0)),
		float(data.get("mach",0)),float(data.get("fuel_kg",0)),float(data.get("fuel_fraction",0))*100,
		float(data.get("mass_kg",0))/1000.0,float(data.get("dry_mass_kg",0))/maxf(float(data.get("mass_kg",1)),1),
		float(data.get("thrust_to_weight",0)),float(data.get("throttle",0))*100,float(data.get("thrust_n",0))/1000000,
		int(data.get("engines",0)),float(data.get("dynamic_pressure_kpa",0)),float(data.get("max_q_kpa",0)),
		str(data.get("flight_plan_type","SUBORBITAL")),float(data.get("flight_plan_target_altitude_m",6000.0))/1000.0,float(data.get("target_error_m",0)),
		float(data.get("landing_fuel_target_fraction",0.18))*100,float(data.get("landing_fuel_floor_fraction",0.15))*100,
		float(data.get("fuel_reserve_margin_kg",0.0)),str(data.get("fuel_reserve_status","UNKNOWN")),fuel_time_text,
		float(data.get("air_density_kg_m3",0.0)),float(data.get("drag_deceleration_m_s2",0.0))
	]
	if data.has("booster_phase"):
		telemetry_label.text += "\nSUPER HEAVY %s  |  ALT %.0f m  |  SPEED %.1f m/s  |  FUEL %.0f t  |  THRUST %.1f MN" % [str(data.get("booster_phase","PAD")),float(data.get("booster_altitude_m",0.0)),float(data.get("booster_speed_m_s",0.0)),float(data.get("booster_fuel_kg",0.0))/1000.0,float(data.get("booster_thrust_n",0.0))/1000000.0]
		telemetry_label.text += "\nHOT STAGE RING  /  %s  |  %.0f K  (PEAK %.0f K)  |  DAMAGE %.1f%%" % [str(data.get("booster_ring_state","UNAVAILABLE")),float(data.get("booster_ring_temperature_k",0.0)),float(data.get("booster_ring_peak_temperature_k",0.0)),float(data.get("booster_ring_damage_fraction",0.0))*100.0]
	var phase_text := str(data.get("autopilot_phase","IDLE"))
	if str(data.get("fuel_reserve_status","")) == "LOW":
		phase_text += "  /  LOW FUEL RESERVE"
	if int(data.get("world_slot",0)) > 0:
		phase_text += "  /  WORLD %d · %s" % [int(data.get("world_slot",0)),str(data.get("world_name",""))]
	phase_text += "  /  %s" % str(data.get("facility_label",data.get("launch_site_id","STARBASE")))
	phase_text += "  /  V3 EXTERIOR" if bool(data.get("external_model_loaded",false)) else "  /  PROCEDURAL FALLBACK"
	phase_text += "  /  RAPTOR 3 MESH" if bool(data.get("external_raptor_loaded",false)) else "  /  PROCEDURAL RAPTORS"
	phase_text += "  /  LANDING GEAR" if bool(data.get("landing_gear_enabled",false)) else ""
	if bool(data.get("post_landing_fire_pending",false)):
		phase_text += "  /  FIRE WATCH"
	if bool(data.get("post_landing_fire_active",false)):
		phase_text += "  /  POST-LANDING FIRE"
	if bool(data.get("post_landing_fire_suppressed",false)):
		phase_text += "  /  FIRE SUPPRESSED"
	var ocean_outcome := str(data.get("ocean_recovery_outcome","NOT_ATTEMPTED"))
	if ocean_outcome != "NOT_ATTEMPTED":
		phase_text += "  /  OCEAN %s · DAMAGE %.0f%%" % [ocean_outcome.replace("_"," "),float(data.get("ocean_damage_fraction",0.0))*100.0]
		if str(data.get("autopilot_phase","")) == "SPLASHDOWN":
			phase_text += "  /  FLOATING %.0f s" % float(data.get("ocean_floating_elapsed_s",0.0))
	if fire_suppression_button != null:
		fire_suppression_button.visible = bool(data.get("post_landing_fire_active",false))
	if str(data.get("flight_plan_type","SUBORBITAL")) == "ORBITAL":
		phase_text += "  /  ORBITAL %.0f km" % (float(data.get("altitude_m",0.0))/1000.0)
		if bool(data.get("orbital_insertion_complete",false)):
			phase_text += "  /  PERIOD %.1f min" % (float(data.get("orbital_period_s",0.0))/60.0)
	if bool(data.get("engine_out_triggered",false)):
		phase_text += "  /  ENGINE OUT E%d" % (int(data.get("engine_out_index",-1)) + 1)
	if bool(data.get("rcs_active",false)):
		phase_text += "  /  RCS CONTROL"
	var game_hour := float(data.get("day_time_hours",12.0))
	var time_text := "%02d:%02d" % [int(floor(game_hour)),mini(59,int(floor(fposmod(game_hour,1.0)*60.0)))]
	phase_text += "  /  %s %s" % [str(data.get("weather_preset","CLEAR")),time_text]
	phase_text += "  /  TPS %.0f K" % float(data.get("tps_surface_temperature_k",290.0))
	autopilot_status_label.text = "%s / %s" % [str(data.get("mode","MANUAL")),phase_text]
	var facility: Dictionary = data.get("mechazilla_status",{})
	if facility_status_label != null and not facility.is_empty():
		var operation_capability := "LAUNCH + RECOVERY" if bool(facility.get("launch_enabled",false)) and bool(facility.get("catch_enabled",false)) else ("RECOVERY ONLY" if bool(facility.get("catch_enabled",false)) else "LAUNCH ONLY")
		var mount_type := "OLM" if bool(facility.get("has_olm",false)) else "NO OLM"
		facility_status_label.text = "MECHAZILLA  /  %s  /  %s  /  %s  /  CARRIAGE %.1f m  /  ARMS %d%%  /  CATCH %s" % [
			str(facility.get("state","STANDBY")),operation_capability,mount_type,
			float(facility.get("carriage_height_m",0.0)),
			int(float(facility.get("arm_extension",0.0))*100.0),
			"LOCKED" if bool(facility.get("catch_locked",false)) else "ARMED"
		]
	var auto := str(data.get("mode","MANUAL")) == "AUTOPILOT"
	mode_selector.select(1 if auto else 0)
	throttle_slider.set_value_no_signal(float(data.get("throttle",0.0)))
	throttle_slider.editable = true
	throttle_auto_button.visible = auto
	throttle_auto_button.disabled = not bool(data.get("pilot_throttle_override",false))
	throttle_auto_button.text = "RETURN TO AUTOPILOT THROTTLE" if bool(data.get("pilot_throttle_override",false)) else "AUTOPILOT THROTTLE ACTIVE"
	for button in engine_buttons:
		button.disabled = auto
	engine_cutoff_button.disabled = auto
	var states:Array = data.get("engine_states",[])
	for i in range(mini(engine_buttons.size(),states.size())):
		engine_buttons[i].text = "E%d %s" % [i+1,"ON" if bool(states[i]) else "OFF"]
