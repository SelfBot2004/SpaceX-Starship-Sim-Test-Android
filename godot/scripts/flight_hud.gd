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

var telemetry_label: Label
var throttle_slider: HSlider
var pitch_slider: HSlider
var yaw_slider: HSlider
var roll_slider: HSlider
var mode_selector: OptionButton
var engine_buttons: Array[Button] = []
var autopilot_status_label: Label
var atmosphere_window: Window
var atmosphere_sliders: Dictionary = {}
var atmosphere_value_labels: Dictionary = {}


func _ready() -> void:
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(root)

	var telemetry_panel := PanelContainer.new()
	telemetry_panel.position = Vector2(18.0, 18.0)
	telemetry_panel.custom_minimum_size = Vector2(310.0, 150.0)
	root.add_child(telemetry_panel)

	var telemetry_box := VBoxContainer.new()
	telemetry_panel.add_child(telemetry_box)
	var title := Label.new()
	title.text = "FLIGHT TEST  /  LIVE TELEMETRY"
	title.add_theme_color_override("font_color", Color(1.0, 0.59, 0.25))
	title.add_theme_font_size_override("font_size", 15)
	telemetry_box.add_child(title)

	telemetry_label = Label.new()
	telemetry_label.text = "ALT  0 m\nSPEED  0 m/s\nTHROTTLE  0%\nENGINES  6 / 6"
	telemetry_label.add_theme_font_size_override("font_size", 14)
	telemetry_box.add_child(telemetry_label)

	var controls_panel := PanelContainer.new()
	controls_panel.anchor_left = 0.0
	controls_panel.anchor_right = 1.0
	controls_panel.anchor_top = 1.0
	controls_panel.anchor_bottom = 1.0
	controls_panel.offset_left = 18.0
	controls_panel.offset_right = -18.0
	controls_panel.offset_top = -350.0
	controls_panel.offset_bottom = -18.0
	root.add_child(controls_panel)

	var controls_scroll := ScrollContainer.new()
	controls_scroll.custom_minimum_size = Vector2(0.0, 315.0)
	controls_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	controls_panel.add_child(controls_scroll)
	var controls_box := VBoxContainer.new()
	controls_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	controls_scroll.add_child(controls_box)

	var mode_row := HBoxContainer.new()
	controls_box.add_child(mode_row)
	var mode_label := Label.new()
	mode_label.text = "FLIGHT CONTROL"
	mode_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mode_row.add_child(mode_label)

	mode_selector = OptionButton.new()
	mode_selector.add_item("MANUAL")
	mode_selector.add_item("ASSIST")
	mode_selector.add_item("AUTOPILOT")
	mode_selector.item_selected.connect(_on_mode_selected)
	mode_row.add_child(mode_selector)

	var autopilot_row := HBoxContainer.new()
	controls_box.add_child(autopilot_row)
	var auto_flight := Button.new()
	auto_flight.text = "AUTO TEST FLIGHT"
	auto_flight.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	auto_flight.custom_minimum_size.y = 42.0
	auto_flight.pressed.connect(func() -> void: auto_test_flight_requested.emit())
	autopilot_row.add_child(auto_flight)
	var auto_land := Button.new()
	auto_land.text = "AUTO LAND"
	auto_land.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	auto_land.custom_minimum_size.y = 42.0
	auto_land.pressed.connect(func() -> void: auto_landing_requested.emit())
	autopilot_row.add_child(auto_land)

	autopilot_status_label = Label.new()
	autopilot_status_label.text = "AUTOPILOT  /  STANDBY"
	autopilot_status_label.add_theme_color_override("font_color", Color(1.0, 0.59, 0.25))
	controls_box.add_child(autopilot_status_label)

	var environment_button := Button.new()
	environment_button.text = "ATMOSPHERE / ENVIRONMENT SETTINGS"
	environment_button.custom_minimum_size.y = 40.0
	environment_button.pressed.connect(_open_atmosphere_window)
	controls_box.add_child(environment_button)
	_build_atmosphere_window()

	throttle_slider = _add_slider(controls_box, "THROTTLE", 0.0, 1.0, 0.0, 0.01)
	throttle_slider.value_changed.connect(func(value: float) -> void: throttle_changed.emit(value))

	var attitude_row := HBoxContainer.new()
	controls_box.add_child(attitude_row)
	pitch_slider = _add_compact_slider(attitude_row, "PITCH")
	yaw_slider = _add_compact_slider(attitude_row, "YAW")
	roll_slider = _add_compact_slider(attitude_row, "ROLL")

	pitch_slider.value_changed.connect(_emit_attitude)
	yaw_slider.value_changed.connect(_emit_attitude)
	roll_slider.value_changed.connect(_emit_attitude)

	var engine_title := Label.new()
	engine_title.text = "ENGINE CLUSTER  /  SELECT ENGINE"
	controls_box.add_child(engine_title)
	var engine_row := HBoxContainer.new()
	controls_box.add_child(engine_row)
	for index in range(6):
		var engine_button := Button.new()
		engine_button.text = "E%d  ON" % (index + 1)
		engine_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		engine_button.custom_minimum_size = Vector2(0.0, 40.0)
		var engine_index := index
		engine_button.pressed.connect(func() -> void: engine_toggle_requested.emit(engine_index))
		engine_row.add_child(engine_button)
		engine_buttons.append(engine_button)

	var cutoff := Button.new()
	cutoff.text = "SHUT DOWN ALL ENGINES"
	cutoff.custom_minimum_size = Vector2(0.0, 42.0)
	cutoff.pressed.connect(func() -> void: engine_shutdown_requested.emit())
	controls_box.add_child(cutoff)

	var reset_button := Button.new()
	reset_button.text = "RESET TEST VEHICLE"
	reset_button.custom_minimum_size = Vector2(0.0, 38.0)
	reset_button.pressed.connect(func() -> void: reset_flight_requested.emit())
	controls_box.add_child(reset_button)



func _build_atmosphere_window() -> void:
	atmosphere_window = Window.new()
	atmosphere_window.title = "ATMOSPHERE / ENVIRONMENT"
	atmosphere_window.size = Vector2i(560, 470)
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
	content.add_theme_constant_override("separation", 10)
	margin.add_child(content)

	var description := Label.new()
	description.text = "GAMEPLAY ENVIRONMENT PARAMETERS  /  APPLY LIVE"
	description.add_theme_color_override("font_color", Color(1.0, 0.59, 0.25))
	content.add_child(description)

	_add_atmosphere_slider(content, "SEA-LEVEL AIR DENSITY", "sea_level_density_kg_m3", 0.2, 2.0, 1.225, 0.025, "kg/m³")
	_add_atmosphere_slider(content, "ATMOSPHERIC SCALE HEIGHT", "scale_height_m", 3000.0, 16000.0, 8500.0, 100.0, "m")
	_add_atmosphere_slider(content, "SURFACE GRAVITY", "gravity_m_s2", 1.0, 15.0, 9.81, 0.1, "m/s²")
	_add_atmosphere_slider(content, "WIND SPEED", "wind_speed_m_s", 0.0, 40.0, 0.0, 0.5, "m/s")
	_add_atmosphere_slider(content, "WIND DIRECTION", "wind_direction_degrees", 0.0, 359.0, 0.0, 1.0, "°")

	var note := Label.new()
	note.text = "These are simplified sandbox settings, not a full weather or real-atmosphere model."
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	content.add_child(note)

	var close_button := Button.new()
	close_button.text = "CLOSE"
	close_button.pressed.connect(atmosphere_window.hide)
	content.add_child(close_button)


func _add_atmosphere_slider(parent: VBoxContainer, title: String, key: String, minimum: float, maximum: float, initial: float, step: float, unit: String) -> void:
	var heading := HBoxContainer.new()
	parent.add_child(heading)
	var label := Label.new()
	label.text = title
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	heading.add_child(label)
	var value_label := Label.new()
	value_label.text = "%.2f %s" % [initial, unit]
	heading.add_child(value_label)
	var slider := HSlider.new()
	slider.min_value = minimum
	slider.max_value = maximum
	slider.step = step
	slider.value = initial
	slider.custom_minimum_size.y = 28.0
	parent.add_child(slider)
	atmosphere_sliders[key] = slider
	atmosphere_value_labels[key] = {"label": value_label, "unit": unit}
	slider.value_changed.connect(func(value: float) -> void:
		value_label.text = ("%.0f %s" % [value, unit]) if step >= 1.0 else ("%.2f %s" % [value, unit])
		_emit_atmosphere_settings()
	)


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
	_emit_atmosphere_settings()


func _add_slider(parent: VBoxContainer, label_text: String, minimum: float, maximum: float, initial: float, step: float) -> HSlider:
	var row := HBoxContainer.new()
	parent.add_child(row)
	var label := Label.new()
	label.text = label_text
	label.custom_minimum_size.x = 105.0
	row.add_child(label)
	var slider := HSlider.new()
	slider.min_value = minimum
	slider.max_value = maximum
	slider.step = step
	slider.value = initial
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slider.custom_minimum_size.y = 28.0
	row.add_child(slider)
	return slider


func _add_compact_slider(parent: HBoxContainer, label_text: String) -> HSlider:
	var column := VBoxContainer.new()
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(column)
	var label := Label.new()
	label.text = label_text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(label)
	var slider := HSlider.new()
	slider.min_value = -1.0
	slider.max_value = 1.0
	slider.step = 0.01
	slider.value = 0.0
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slider.custom_minimum_size.y = 34.0
	column.add_child(slider)
	return slider


func _emit_attitude(_value: float = 0.0) -> void:
	attitude_changed.emit(pitch_slider.value, yaw_slider.value, roll_slider.value)


func _on_mode_selected(index: int) -> void:
	var modes := ["MANUAL", "ASSIST", "AUTOPILOT"]
	control_mode_changed.emit(modes[index])


func update_telemetry(data: Dictionary) -> void:
	if telemetry_label == null:
		return
	telemetry_label.text = "ALT  %7.0f m\nSPEED  %6.1f m/s\nVERT  %+6.1f m/s\nTHROTTLE  %3.0f%%\nTHRUST  %.2f MN\nFUEL  %6.0f kg  (%3.0f%%)\nENGINES  %d / 6\nMODE  %s\nAIR  %.3f kg/m³  |  g %.2f m/s²" % [
		float(data.get("altitude_m", 0.0)),
		float(data.get("speed_m_s", 0.0)),
		float(data.get("vertical_speed_m_s", 0.0)),
		float(data.get("throttle", 0.0)) * 100.0,
		float(data.get("thrust_n", 0.0)) / 1000000.0,
		float(data.get("fuel_kg", 0.0)),
		float(data.get("fuel_fraction", 0.0)) * 100.0,
		int(data.get("engines", 0)),
		str(data.get("mode", "MANUAL")),
		float(data.get("air_density_kg_m3", 0.0)),
		float(data.get("gravity_m_s2", 9.81))
	]
	if autopilot_status_label != null:
		autopilot_status_label.text = "AUTOPILOT  /  %s" % str(data.get("autopilot_phase", "IDLE"))
	var automatic := str(data.get("mode", "MANUAL")) == "AUTOPILOT"
	throttle_slider.editable = not automatic
	pitch_slider.editable = not automatic
	yaw_slider.editable = not automatic
	roll_slider.editable = not automatic
	var states: Array = data.get("engine_states", [])
	for index in range(mini(engine_buttons.size(), states.size())):
		engine_buttons[index].text = "E%d  %s" % [index + 1, "ON" if bool(states[index]) else "OFF"]
		engine_buttons[index].disabled = float(data.get("fuel_kg", 0.0)) <= 0.0 and not bool(states[index])
