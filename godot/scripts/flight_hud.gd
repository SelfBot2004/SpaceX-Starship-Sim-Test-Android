extends CanvasLayer
class_name FlightHud

signal throttle_changed(value: float)
signal attitude_changed(pitch: float, yaw: float, roll: float)
signal control_mode_changed(mode: String)
signal engine_shutdown_requested
signal engine_toggle_requested(index: int)
signal auto_test_flight_requested
signal auto_landing_requested
signal atmosphere_settings_changed(settings: Dictionary)
signal reset_flight_requested
signal pause_requested

const COLOR_PANEL := Color("#10151B")
const COLOR_PANEL_ALT := Color("#18212A")
const COLOR_TEXT := Color("#E7EBEF")
const COLOR_MUTED := Color("#AEB7C0")
const COLOR_DIM := Color("#65717D")
const COLOR_BORDER := Color("#46515B")

var telemetry_label: Label
var flight_status_label: Label
var throttle_slider: HSlider
var throttle_readout_label: Label
var pitch_slider: HSlider
var yaw_slider: HSlider
var roll_slider: HSlider
var mode_selector: OptionButton
var engine_buttons: Array[Button] = []
var autopilot_status_label: Label
var advanced_telemetry_label: Label
var advanced_panel: PanelContainer
var advanced_toggle_button: Button
var pause_button: Button
var atmosphere_window: Window
var atmosphere_sliders: Dictionary = {}
var atmosphere_value_labels: Dictionary = {}


func _ready() -> void:
	_build_interface()
	_build_atmosphere_window()


func _build_interface() -> void:
	var root := Control.new()
	root.name = "HudRoot"
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(root)
	_build_telemetry_panel(root)
	_build_flight_dock(root)
	_build_advanced_panel(root)


func _build_telemetry_panel(root: Control) -> void:
	var panel := PanelContainer.new()
	panel.name = "FlightTelemetry"
	panel.position = Vector2(16.0, 16.0)
	panel.custom_minimum_size = Vector2(430.0, 92.0)
	panel.add_theme_stylebox_override("panel", _panel_style(0.94))
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(panel)

	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 3)
	panel.add_child(content)
	var title := _make_label("ASTERION  /  FLIGHT TELEMETRY", 12, COLOR_MUTED)
	content.add_child(title)

	telemetry_label = _make_label("ALT  0 m  SPD  0.0 m/s  V/S  +0.0 m/s\nFUEL  100%  THR  0%  ENG  6 / 6", 14, COLOR_TEXT)
	telemetry_label.name = "TelemetryValues"
	content.add_child(telemetry_label)

	flight_status_label = _make_label("MANUAL CONTROL  /  READY", 11, COLOR_DIM)
	flight_status_label.name = "FlightStatus"
	content.add_child(flight_status_label)


func _build_flight_dock(root: Control) -> void:
	var dock := PanelContainer.new()
	dock.name = "FlightControlDock"
	dock.anchor_left = 0.0
	dock.anchor_right = 1.0
	dock.anchor_top = 1.0
	dock.anchor_bottom = 1.0
	dock.offset_left = 16.0
	dock.offset_right = -16.0
	dock.offset_top = -164.0
	dock.offset_bottom = -14.0
	dock.add_theme_stylebox_override("panel", _panel_style(0.97))
	root.add_child(dock)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 10)
	margin.add_theme_constant_override("margin_right", 10)
	margin.add_theme_constant_override("margin_top", 8)
	margin.add_theme_constant_override("margin_bottom", 8)
	dock.add_child(margin)

	var row := HBoxContainer.new()
	row.name = "PrimaryFlightControls"
	row.add_theme_constant_override("separation", 12)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	margin.add_child(row)

	var throttle_group := VBoxContainer.new()
	throttle_group.custom_minimum_size.x = 210.0
	throttle_group.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(throttle_group)
	var throttle_heading := HBoxContainer.new()
	throttle_group.add_child(throttle_heading)
	var throttle_title := _make_label("THROTTLE", 11, COLOR_MUTED)
	throttle_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	throttle_heading.add_child(throttle_title)
	throttle_readout_label = _make_label("0%", 13, COLOR_TEXT)
	throttle_heading.add_child(throttle_readout_label)
	throttle_slider = HSlider.new()
	throttle_slider.name = "ThrottleControl"
	throttle_slider.min_value = 0.0
	throttle_slider.max_value = 1.0
	throttle_slider.step = 0.01
	throttle_slider.custom_minimum_size.y = 48.0
	throttle_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	throttle_slider.value_changed.connect(_on_throttle_changed)
	throttle_group.add_child(throttle_slider)

	pitch_slider = _add_attitude_control(row, "PITCH")
	yaw_slider = _add_attitude_control(row, "YAW")
	roll_slider = _add_attitude_control(row, "ROLL")

	var mode_group := VBoxContainer.new()
	mode_group.custom_minimum_size.x = 150.0
	row.add_child(mode_group)
	mode_group.add_child(_make_label("FLIGHT MODE", 11, COLOR_MUTED))
	mode_selector = OptionButton.new()
	mode_selector.name = "FlightMode"
	mode_selector.add_item("MANUAL")
	mode_selector.add_item("ASSIST")
	mode_selector.add_item("AUTOPILOT")
	mode_selector.custom_minimum_size = Vector2(145.0, 48.0)
	mode_selector.add_theme_font_size_override("font_size", 12)
	mode_selector.item_selected.connect(_on_mode_selected)
	mode_group.add_child(mode_selector)

	var more_group := VBoxContainer.new()
	more_group.custom_minimum_size.x = 138.0
	row.add_child(more_group)
	more_group.add_child(_make_label("SYSTEMS", 11, COLOR_MUTED))
	advanced_toggle_button = Button.new()
	advanced_toggle_button.name = "AdvancedControlsButton"
	advanced_toggle_button.text = "MORE / SYSTEMS"
	advanced_toggle_button.custom_minimum_size = Vector2(132.0, 48.0)
	_style_button(advanced_toggle_button)
	advanced_toggle_button.pressed.connect(_toggle_advanced_panel)
	more_group.add_child(advanced_toggle_button)

	var pause_group := VBoxContainer.new()
	pause_group.custom_minimum_size.x = 92.0
	row.add_child(pause_group)
	pause_group.add_child(_make_label("SESSION", 11, COLOR_MUTED))
	pause_button = Button.new()
	pause_button.name = "PauseFlightButton"
	pause_button.text = "PAUSE"
	pause_button.custom_minimum_size = Vector2(88.0, 48.0)
	_style_button(pause_button)
	pause_button.pressed.connect(func() -> void: pause_requested.emit())
	pause_group.add_child(pause_button)


func _add_attitude_control(parent: HBoxContainer, label_text: String) -> HSlider:
	var group := VBoxContainer.new()
	group.custom_minimum_size.x = 112.0
	group.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(group)
	group.add_child(_make_label(label_text, 11, COLOR_MUTED))
	var slider := HSlider.new()
	slider.min_value = -1.0
	slider.max_value = 1.0
	slider.step = 0.01
	slider.custom_minimum_size.y = 48.0
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slider.value_changed.connect(_emit_attitude)
	group.add_child(slider)
	return slider


func _build_advanced_panel(root: Control) -> void:
	advanced_panel = PanelContainer.new()
	advanced_panel.name = "AdvancedSystemsPanel"
	advanced_panel.anchor_left = 1.0
	advanced_panel.anchor_right = 1.0
	advanced_panel.anchor_top = 0.0
	advanced_panel.anchor_bottom = 1.0
	advanced_panel.offset_left = -326.0
	advanced_panel.offset_right = -16.0
	advanced_panel.offset_top = 116.0
	advanced_panel.offset_bottom = -184.0
	advanced_panel.add_theme_stylebox_override("panel", _panel_style(0.98))
	advanced_panel.visible = false
	root.add_child(advanced_panel)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 10)
	margin.add_theme_constant_override("margin_right", 10)
	margin.add_theme_constant_override("margin_top", 10)
	margin.add_theme_constant_override("margin_bottom", 10)
	advanced_panel.add_child(margin)

	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 8)
	margin.add_child(content)
	var heading := HBoxContainer.new()
	content.add_child(heading)
	var heading_label := _make_label("FLIGHT SYSTEMS", 13, COLOR_TEXT)
	heading_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	heading.add_child(heading_label)
	var close_button := Button.new()
	close_button.text = "CLOSE"
	close_button.custom_minimum_size = Vector2(72.0, 48.0)
	_style_button(close_button)
	close_button.pressed.connect(_toggle_advanced_panel)
	heading.add_child(close_button)

	var scroll := ScrollContainer.new()
	scroll.name = "AdvancedSystemsScroll"
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	content.add_child(scroll)
	var controls := VBoxContainer.new()
	controls.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	controls.add_theme_constant_override("separation", 7)
	scroll.add_child(controls)

	controls.add_child(_make_label("AUTOMATION", 11, COLOR_MUTED))
	var autopilot_row := HBoxContainer.new()
	controls.add_child(autopilot_row)
	var auto_flight := Button.new()
	auto_flight.text = "AUTO TEST"
	auto_flight.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	auto_flight.custom_minimum_size.y = 48.0
	_style_button(auto_flight)
	auto_flight.pressed.connect(func() -> void: auto_test_flight_requested.emit())
	autopilot_row.add_child(auto_flight)
	var auto_land := Button.new()
	auto_land.text = "AUTO LAND"
	auto_land.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	auto_land.custom_minimum_size.y = 46.0
	_style_button(auto_land)
	auto_land.pressed.connect(func() -> void: auto_landing_requested.emit())
	autopilot_row.add_child(auto_land)

	autopilot_status_label = _make_label("AUTOPILOT / STANDBY", 11, COLOR_MUTED)
	controls.add_child(autopilot_status_label)
	controls.add_child(_make_label("ENGINEERING TELEMETRY", 11, COLOR_MUTED))
	advanced_telemetry_label = _make_label("THRUST  0.00 MN   MASS  0 t\nFUEL  0 kg   AIR  0.000 kg/m³\nGRAVITY  9.81 m/s²", 11, COLOR_TEXT)
	advanced_telemetry_label.name = "AdvancedTelemetryValues"
	controls.add_child(advanced_telemetry_label)
	var environment_button := Button.new()
	environment_button.text = "ENVIRONMENT SETTINGS"
	environment_button.custom_minimum_size.y = 48.0
	_style_button(environment_button)
	environment_button.pressed.connect(_open_atmosphere_window)
	controls.add_child(environment_button)

	controls.add_child(_make_label("ENGINE CLUSTER", 11, COLOR_MUTED))
	var engine_grid := GridContainer.new()
	engine_grid.columns = 3
	engine_grid.add_theme_constant_override("h_separation", 6)
	engine_grid.add_theme_constant_override("v_separation", 6)
	controls.add_child(engine_grid)
	for index in range(6):
		var engine_button := Button.new()
		engine_button.text = "E%d  ON" % (index + 1)
		engine_button.custom_minimum_size = Vector2(0.0, 44.0)
		engine_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_style_button(engine_button)
		var engine_index := index
		engine_button.pressed.connect(func() -> void: engine_toggle_requested.emit(engine_index))
		engine_grid.add_child(engine_button)
		engine_buttons.append(engine_button)

	var cutoff := Button.new()
	cutoff.text = "SHUT DOWN ALL ENGINES"
	cutoff.custom_minimum_size.y = 46.0
	_style_button(cutoff)
	cutoff.pressed.connect(func() -> void: engine_shutdown_requested.emit())
	controls.add_child(cutoff)
	var reset_button := Button.new()
	reset_button.text = "RESET TEST VEHICLE"
	reset_button.custom_minimum_size.y = 44.0
	_style_button(reset_button)
	reset_button.pressed.connect(func() -> void: reset_flight_requested.emit())
	controls.add_child(reset_button)


func _build_atmosphere_window() -> void:
	atmosphere_window = Window.new()
	atmosphere_window.title = "ENVIRONMENT SETTINGS"
	atmosphere_window.size = Vector2i(520, 470)
	atmosphere_window.min_size = Vector2i(460, 420)
	atmosphere_window.unresizable = false
	add_child(atmosphere_window)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 18)
	margin.add_theme_constant_override("margin_right", 18)
	margin.add_theme_constant_override("margin_top", 14)
	margin.add_theme_constant_override("margin_bottom", 14)
	atmosphere_window.add_child(margin)
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 9)
	margin.add_child(content)
	content.add_child(_make_label("SANDBOX PARAMETERS / LIVE APPLY", 12, COLOR_MUTED))
	_add_atmosphere_slider(content, "SEA-LEVEL AIR DENSITY", "sea_level_density_kg_m3", 0.2, 2.0, 1.225, 0.025, "kg/m³")
	_add_atmosphere_slider(content, "ATMOSPHERIC SCALE HEIGHT", "scale_height_m", 3000.0, 16000.0, 8500.0, 100.0, "m")
	_add_atmosphere_slider(content, "SURFACE GRAVITY", "gravity_m_s2", 1.0, 15.0, 9.81, 0.1, "m/s²")
	_add_atmosphere_slider(content, "WIND SPEED", "wind_speed_m_s", 0.0, 40.0, 0.0, 0.5, "m/s")
	_add_atmosphere_slider(content, "WIND DIRECTION", "wind_direction_degrees", 0.0, 359.0, 0.0, 1.0, "°")
	var note := _make_label("Simplified sandbox parameters; not a complete weather or real-atmosphere model.", 10, COLOR_MUTED)
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	content.add_child(note)
	var close_button := Button.new()
	close_button.text = "CLOSE"
	close_button.custom_minimum_size.y = 44.0
	_style_button(close_button)
	close_button.pressed.connect(atmosphere_window.hide)
	content.add_child(close_button)


func _add_atmosphere_slider(parent: VBoxContainer, title: String, key: String, minimum: float, maximum: float, initial: float, step: float, unit: String) -> void:
	var heading := HBoxContainer.new()
	parent.add_child(heading)
	var label := _make_label(title, 10, COLOR_MUTED)
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	heading.add_child(label)
	var value_label := _make_label("%.2f %s" % [initial, unit], 11, COLOR_TEXT)
	heading.add_child(value_label)
	var slider := HSlider.new()
	slider.min_value = minimum
	slider.max_value = maximum
	slider.step = step
	slider.value = initial
	slider.custom_minimum_size.y = 40.0
	parent.add_child(slider)
	atmosphere_sliders[key] = slider
	atmosphere_value_labels[key] = {"label": value_label, "unit": unit, "step": step}
	slider.value_changed.connect(func(value: float) -> void:
		value_label.text = ("%.0f %s" % [value, unit]) if step >= 1.0 else ("%.2f %s" % [value, unit])
		_emit_atmosphere_settings()
	)


func _make_label(value: String, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = value
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	return label


func _panel_style(alpha: float) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(COLOR_PANEL.r, COLOR_PANEL.g, COLOR_PANEL.b, alpha)
	style.border_color = Color(COLOR_BORDER.r, COLOR_BORDER.g, COLOR_BORDER.b, 0.9)
	style.set_border_width_all(1)
	style.set_corner_radius_all(9)
	style.set_content_margin_all(10)
	return style


func _style_button(button: Button) -> void:
	var normal := StyleBoxFlat.new()
	normal.bg_color = COLOR_PANEL_ALT
	normal.border_color = COLOR_BORDER
	normal.set_border_width_all(1)
	normal.set_corner_radius_all(7)
	normal.set_content_margin_all(8)
	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = Color("#26323D")
	var pressed := normal.duplicate() as StyleBoxFlat
	pressed.bg_color = Color("#34424F")
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", pressed)
	button.add_theme_color_override("font_color", COLOR_TEXT)
	button.add_theme_color_override("font_hover_color", COLOR_TEXT)
	button.add_theme_color_override("font_pressed_color", COLOR_TEXT)
	button.add_theme_font_size_override("font_size", 11)


func _on_throttle_changed(value: float) -> void:
	if throttle_readout_label != null:
		throttle_readout_label.text = "%d%%" % roundi(value * 100.0)
	throttle_changed.emit(value)


func _toggle_advanced_panel() -> void:
	advanced_panel.visible = not advanced_panel.visible
	advanced_toggle_button.text = "CLOSE SYSTEMS" if advanced_panel.visible else "MORE / SYSTEMS"


func _open_atmosphere_window() -> void:
	atmosphere_window.popup_centered()


func _emit_atmosphere_settings() -> void:
	var settings: Dictionary = {}
	for key in atmosphere_sliders:
		settings[key] = atmosphere_sliders[key].value
	atmosphere_settings_changed.emit(settings)


func set_atmosphere_settings(settings: Dictionary) -> void:
	for key in atmosphere_sliders:
		if settings.has(key):
			atmosphere_sliders[key].set_value_no_signal(float(settings[key]))
			var value_data: Dictionary = atmosphere_value_labels[key]
			var step := float(value_data.get("step", 0.0))
			var unit := str(value_data.get("unit", ""))
			var value_label := value_data.get("label") as Label
			if value_label != null:
				value_label.text = ("%.0f %s" % [atmosphere_sliders[key].value, unit]) if step >= 1.0 else ("%.2f %s" % [atmosphere_sliders[key].value, unit])
	_emit_atmosphere_settings()


func _emit_attitude(_value: float = 0.0) -> void:
	attitude_changed.emit(pitch_slider.value, yaw_slider.value, roll_slider.value)


func _on_mode_selected(index: int) -> void:
	var modes := ["MANUAL", "ASSIST", "AUTOPILOT"]
	if index >= 0 and index < modes.size():
		control_mode_changed.emit(modes[index])


func update_telemetry(data: Dictionary) -> void:
	if telemetry_label == null:
		return
	var altitude := float(data.get("altitude_m", 0.0))
	var speed := float(data.get("speed_m_s", 0.0))
	var vertical_speed := float(data.get("vertical_speed_m_s", 0.0))
	var throttle := float(data.get("throttle", 0.0))
	var fuel_fraction := float(data.get("fuel_fraction", 0.0))
	var engines := int(data.get("engines", 0))
	var thrust_mn := float(data.get("thrust_n", 0.0)) / 1000000.0
	var fuel_kg := float(data.get("fuel_kg", 0.0))
	var mass_tonnes := float(data.get("mass_kg", 0.0)) / 1000.0
	var air_density := float(data.get("air_density_kg_m3", 0.0))
	var gravity := float(data.get("gravity_m_s2", 9.81))
	telemetry_label.text = "ALT  %.0f m  SPD  %.1f m/s  V/S  %+.1f m/s\nFUEL  %.0f%%  THR  %.0f%%  ENG  %d / %d" % [
		altitude, speed, vertical_speed, fuel_fraction * 100.0, throttle * 100.0,
		engines, engine_buttons.size()
	]
	if advanced_telemetry_label != null:
		advanced_telemetry_label.text = "THRUST  %.2f MN   MASS  %.0f t\nFUEL  %.0f kg   AIR  %.3f kg/m³\nGRAVITY  %.2f m/s²" % [thrust_mn, mass_tonnes, fuel_kg, air_density, gravity]
	throttle_slider.set_value_no_signal(throttle)
	throttle_readout_label.text = "%d%%" % roundi(throttle * 100.0)

	var mode := str(data.get("mode", "MANUAL"))
	var mode_index := ["MANUAL", "ASSIST", "AUTOPILOT"].find(mode)
	if mode_index >= 0 and mode_selector.selected != mode_index:
		mode_selector.select(mode_index)
	var autopilot_phase := str(data.get("autopilot_phase", "IDLE"))
	if autopilot_status_label != null:
		autopilot_status_label.text = "AUTOPILOT  /  %s" % autopilot_phase
	if flight_status_label != null:
		var status := "MANUAL CONTROL"
		if mode == "ASSIST":
			status = "STABILITY ASSIST ACTIVE"
		elif mode == "AUTOPILOT":
			status = "AUTOPILOT  /  " + autopilot_phase
		flight_status_label.text = status

	var automatic := mode == "AUTOPILOT"
	throttle_slider.editable = not automatic
	pitch_slider.editable = not automatic
	yaw_slider.editable = not automatic
	roll_slider.editable = not automatic

	var states: Array = data.get("engine_states", [])
	for index in range(mini(engine_buttons.size(), states.size())):
		var running := bool(states[index])
		engine_buttons[index].text = "E%d  %s" % [index + 1, "ON" if running else "OFF"]
		engine_buttons[index].disabled = float(data.get("fuel_kg", 0.0)) <= 0.0 and not running


func set_pause_state(paused: bool) -> void:
	if pause_button != null:
		pause_button.text = "RESUME" if paused else "PAUSE"
