extends CanvasLayer
class_name AsterionNavigation

signal flight_requested
signal resume_flight_requested
signal automated_flight_requested
signal return_to_hangar_requested
signal planned_flight_requested(plan: Dictionary, automated: bool)
signal build_configuration_changed(engine_count: int, propellant_fraction: float)
signal planar_demo_requested
const PlanModel = preload("res://scripts/flight_plan_model.gd")
const TrajectoryView = preload("res://scripts/flight_trajectory_view.gd")

const DESTINATIONS := ["HANGAR", "BUILD", "MISSION", "PLANNER", "MAP", "REVIEW"]
const THEME := preload("res://scripts/asterion_theme.gd")

var root: Control
var content: VBoxContainer
var page_title: Label
var page_subtitle: Label
var nav_buttons: Dictionary = {}
var flight_exit_button: Button
var current_page := "HANGAR"
var vehicle_config: Dictionary = {}
var telemetry: Dictionary = {}
var mission_result: Dictionary = {}
var mission_state := "NOT STARTED"
var selected_vehicle := "Flight Test Vehicle"
var selected_engine_count := 6
var selected_propellant_fraction := 1.0
var selected_target_altitude := 180.0
var advanced_planning := false
var planar_runtime_mode := false


func _ready() -> void:
	_build_shell()
	show_page("HANGAR")


func _build_shell() -> void:
	root = Control.new()
	root.name = "AsterionAppShell"
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(root)

	var backdrop := ColorRect.new()
	backdrop.color = Color("#10151B")
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(backdrop)

	var outer := MarginContainer.new()
	outer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	outer.add_theme_constant_override("margin_left", 20)
	outer.add_theme_constant_override("margin_right", 20)
	outer.add_theme_constant_override("margin_top", 18)
	outer.add_theme_constant_override("margin_bottom", 18)
	root.add_child(outer)

	var shell := HBoxContainer.new()
	shell.add_theme_constant_override("separation", 16)
	outer.add_child(shell)

	var sidebar := PanelContainer.new()
	sidebar.custom_minimum_size.x = 218.0
	sidebar.add_theme_stylebox_override("panel", THEME.panel_style())
	shell.add_child(sidebar)
	var side_content := VBoxContainer.new()
	side_content.add_theme_constant_override("separation", 9)
	sidebar.add_child(side_content)

	var brand := Label.new()
	brand.text = "ASTERION"
	brand.add_theme_font_size_override("font_size", 24)
	brand.add_theme_color_override("font_color", THEME.TITANIUM)
	side_content.add_child(brand)
	var descriptor := Label.new()
	descriptor.text = "FLIGHT OPERATIONS"
	descriptor.add_theme_font_size_override("font_size", 10)
	descriptor.add_theme_color_override("font_color", THEME.INDUSTRIAL)
	side_content.add_child(descriptor)
	var divider := HSeparator.new()
	side_content.add_child(divider)

	for destination in DESTINATIONS:
		var button := Button.new()
		button.text = destination
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		THEME.style_button(button)
		button.pressed.connect(_on_destination_pressed.bind(destination))
		side_content.add_child(button)
		nav_buttons[destination] = button

	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	side_content.add_child(spacer)
	var footer := Label.new()
	footer.text = "GODOT PROTOTYPE  /  0.2"
	footer.add_theme_font_size_override("font_size", 10)
	footer.add_theme_color_override("font_color", THEME.INDUSTRIAL)
	side_content.add_child(footer)

	var page := PanelContainer.new()
	page.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	page.add_theme_stylebox_override("panel", THEME.panel_style())
	shell.add_child(page)
	var page_margin := MarginContainer.new()
	page_margin.add_theme_constant_override("margin_left", 20)
	page_margin.add_theme_constant_override("margin_right", 20)
	page_margin.add_theme_constant_override("margin_top", 16)
	page_margin.add_theme_constant_override("margin_bottom", 16)
	page.add_child(page_margin)

	var page_column := VBoxContainer.new()
	page_column.add_theme_constant_override("separation", 10)
	page_margin.add_child(page_column)
	page_title = Label.new()
	page_title.add_theme_font_size_override("font_size", 26)
	page_title.add_theme_color_override("font_color", THEME.TITANIUM)
	page_column.add_child(page_title)
	page_subtitle = Label.new()
	page_subtitle.add_theme_font_size_override("font_size", 13)
	page_subtitle.add_theme_color_override("font_color", THEME.MUTED)
	page_column.add_child(page_subtitle)
	var line := HSeparator.new()
	page_column.add_child(line)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	page_column.add_child(scroll)
	content = VBoxContainer.new()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 12)
	scroll.add_child(content)

	flight_exit_button = Button.new()
	flight_exit_button.text = "ASTERION  /  RETURN"
	flight_exit_button.anchor_left = 1.0
	flight_exit_button.anchor_right = 1.0
	flight_exit_button.offset_left = -220.0
	flight_exit_button.offset_right = -18.0
	flight_exit_button.offset_top = 18.0
	flight_exit_button.offset_bottom = 66.0
	THEME.style_button(flight_exit_button)
	flight_exit_button.pressed.connect(_on_return_from_flight)
	add_child(flight_exit_button)
	flight_exit_button.visible = false


func _on_destination_pressed(destination: String) -> void:
	show_page(destination)


func show_page(destination: String) -> void:
	if destination not in DESTINATIONS:
		return
	current_page = destination
	root.visible = true
	flight_exit_button.visible = false
	for key in nav_buttons:
		THEME.style_button(nav_buttons[key], key == destination)
	for child in content.get_children():
		child.queue_free()
	match destination:
		"HANGAR":
			_build_hangar()
		"BUILD":
			_build_build()
		"MISSION":
			_build_mission()
		"PLANNER":
			_build_planner()
		"MAP":
			_build_map()
		"REVIEW":
			_build_review()


func _enter_flight(automated: bool) -> void:
	root.visible = false
	flight_exit_button.visible = true
	if automated:
		automated_flight_requested.emit()
	else:
		flight_requested.emit()


func _resume_flight() -> void:
	root.visible = false
	flight_exit_button.visible = true
	resume_flight_requested.emit()


func _on_return_from_flight() -> void:
	return_to_hangar_requested.emit()
	show_page("HANGAR")


func set_vehicle_data(config: Dictionary, current_telemetry: Dictionary) -> void:
	vehicle_config = config.duplicate(true)
	telemetry = current_telemetry.duplicate(true)


func set_mission_result(result: Dictionary, state: String) -> void:
	mission_result = result.duplicate(true)
	mission_state = state


func _add_heading(text_value: String) -> void:
	var label := Label.new()
	label.text = text_value
	label.add_theme_font_size_override("font_size", 17)
	label.add_theme_color_override("font_color", THEME.TITANIUM)
	content.add_child(label)


func _add_body(text_value: String, color: Color = THEME.MUTED) -> void:
	var label := Label.new()
	label.text = text_value
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size", 14)
	label.add_theme_color_override("font_color", color)
	content.add_child(label)


func _add_action(label_text: String, callback: Callable, enabled: bool = true) -> Button:
	var button := Button.new()
	button.text = label_text
	button.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	THEME.style_button(button)
	button.disabled = not enabled
	button.pressed.connect(callback)
	content.add_child(button)
	return button


func _add_metric(label_text: String, value_text: String) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	content.add_child(row)
	var label := Label.new()
	label.text = label_text
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.add_theme_color_override("font_color", THEME.MUTED)
	row.add_child(label)
	var value := Label.new()
	value.text = value_text
	value.add_theme_color_override("font_color", THEME.TITANIUM)
	value.add_theme_font_size_override("font_size", 15)
	row.add_child(value)


func _build_hangar() -> void:
	page_title.text = "Hangar"
	page_subtitle.text = "Select a vehicle and continue into configuration or mission setup."
	_add_heading("ACTIVE VEHICLE")
	_add_body(str(vehicle_config.get("display_name", selected_vehicle)), THEME.TITANIUM)
	var dimensions: Dictionary = vehicle_config.get("dimensions_m", {})
	var engines: Dictionary = vehicle_config.get("engines", {})
	_add_metric("Vehicle class", "Vertical flight-test prototype")
	_add_metric("Height / diameter", "%.1f m / %.1f m" % [float(dimensions.get("height", 50.0)), float(dimensions.get("diameter", 9.0))])
	_add_metric("Engine cluster", "%d installed" % int(engines.get("count", 6)))
	_add_metric("Vehicle status", "Prototype / gameplay-tuned")
	_add_body("This build currently contains one selectable test vehicle. Saved craft variants and a full vehicle catalogue are not yet implemented.")
	_add_action("CONTINUE TO BUILD", func() -> void: show_page("BUILD"))
	_add_action("MISSION SETUP", func() -> void: show_page("MISSION"))
	_add_heading("FIRST FLIGHT")
	_add_body("Start with the supplied test vehicle. " + ("The current 2D flight runtime supports manual throttle and pitch control plus a tested vertical ascent, hold and powered-descent profile." if planar_runtime_mode else "Use Manual for direct control, Assist for rate damping, or the experimental 3D automated profile to exercise ascent, hold and landing."))
	_add_action("OPEN FLIGHT PLANNER", func() -> void: show_page("PLANNER"))
	_add_action("OPEN 2D FLIGHT TEST", func() -> void: planar_demo_requested.emit())


func _build_build() -> void:
	page_title.text = "Build"
	page_subtitle.text = "Vehicle configuration and readiness inspection."
	_add_heading("CONFIGURATION SUMMARY")
	var dimensions: Dictionary = vehicle_config.get("dimensions_m", {})
	var engines: Dictionary = vehicle_config.get("engines", {})
	var aero: Dictionary = vehicle_config.get("aerodynamics", {})
	_add_metric("Configuration", str(vehicle_config.get("config_id", "Unavailable")))
	_add_metric("Height", "%.1f m" % float(dimensions.get("height", 0.0)))
	_add_metric("Diameter", "%.1f m" % float(dimensions.get("diameter", 0.0)))
	_add_metric("Dry mass", "%.0f t" % (float(vehicle_config.get("dry_mass_kg", 0.0)) / 1000.0))
	_add_metric("Propellant", "%.0f t" % (float(vehicle_config.get("propellant_mass_kg", 0.0)) / 1000.0))
	_add_metric("Engines", str(engines.get("count", 0)))
	_add_metric("Thrust per engine", "%.2f MN" % (float(engines.get("thrust_per_engine_n", 0.0)) / 1000000.0))
	_add_metric("Drag coefficient", "%.2f" % float(aero.get("drag_coefficient", 0.0)))
	var valid := _validate_configuration(vehicle_config).is_empty()
	_add_heading("READINESS")
	if valid:
		_add_body("Configuration data passed basic structural checks. Values remain prototype tuning placeholders.", THEME.SUCCESS)
	else:
		_add_body("Configuration has missing or invalid required fields: " + ", ".join(_validate_configuration(vehicle_config)), THEME.ERROR)
	_add_body("Part placement, stage editor, attachment rules, undo/redo and saved craft variants require the full construction system and are not represented as working controls here.")
	_add_heading("MENU-DRIVEN CONFIGURATION")
	_add_body("Select engine configuration and propellant load. No drag-and-drop construction is used.")
	var engine_option := OptionButton.new()
	engine_option.add_item("3 engines — reduced thrust", 3)
	engine_option.add_item("6 engines — full cluster", 6)
	engine_option.select(1 if selected_engine_count >= 6 else 0)
	content.add_child(engine_option)
	engine_option.item_selected.connect(func(index: int) -> void: selected_engine_count = int(engine_option.get_item_id(index)))
	var fuel_option := OptionButton.new()
	fuel_option.add_item("50% propellant")
	fuel_option.add_item("75% propellant")
	fuel_option.add_item("100% propellant")
	fuel_option.select(2 if selected_propellant_fraction >= 0.99 else (1 if selected_propellant_fraction >= 0.74 else 0))
	content.add_child(fuel_option)
	fuel_option.item_selected.connect(func(index: int) -> void: selected_propellant_fraction = [0.5, 0.75, 1.0][index])
	_add_action("APPLY CONFIGURATION", func() -> void: build_configuration_changed.emit(selected_engine_count, selected_propellant_fraction))
	_add_action("CONTINUE TO MISSION", func() -> void: show_page("MISSION"), valid)


func _validate_configuration(config: Dictionary) -> Array[String]:
	var issues: Array[String] = []
	if str(config.get("config_id", "")).is_empty():
		issues.append("configuration ID")
	if float(config.get("dry_mass_kg", 0.0)) <= 0.0:
		issues.append("dry mass")
	if float(config.get("propellant_mass_kg", 0.0)) <= 0.0:
		issues.append("propellant capacity")
	var engines: Dictionary = config.get("engines", {})
	if int(engines.get("count", 0)) <= 0 or float(engines.get("thrust_per_engine_n", 0.0)) <= 0.0:
		issues.append("engine cluster")
	var dimensions: Dictionary = config.get("dimensions_m", {})
	if float(dimensions.get("height", 0.0)) <= 0.0 or float(dimensions.get("diameter", 0.0)) <= 0.0:
		issues.append("vehicle dimensions")
	return issues


func _build_mission() -> void:
	page_title.text = "Mission"
	page_subtitle.text = "Choose a supported test objective before entering the simulation."
	_add_heading("VERTICAL FLIGHT TEST")
	_add_metric("Objective", "Ascent → hold → powered landing")
	_add_metric("Launch site", "Prototype test pad")
	_add_metric("Recovery", "Vertical touchdown")
	_add_metric("Mission state", mission_state)
	_add_body("The current prototype supports " + ("manual planar throttle and pitch control plus a vertical automated profile. Orbital insertion, payload deployment and multi-stage missions remain unavailable." if planar_runtime_mode else "a vertical automated test profile and manual/assisted flight. Orbital insertion, payload deployment and multi-stage mission planning are not yet available."))
	_add_action("OPEN FLIGHT PLANNER", func() -> void: show_page("PLANNER"), not vehicle_config.is_empty())
	

func _build_planner() -> void:
	page_title.text = "Flight Planner"
	page_subtitle.text = "Configure and validate the mission before launch."
	_add_heading("MISSION CONFIGURATION")
	var launch_site := OptionButton.new()
	launch_site.add_item("Prototype test pad — AVAILABLE")
	launch_site.add_item("Boca Chica launch complex — NOT IMPLEMENTED")
	launch_site.set_item_disabled(1, true)
	launch_site.add_item("Kennedy Space Center — NOT IMPLEMENTED")
	launch_site.set_item_disabled(2, true)
	content.add_child(launch_site)
	var destination := OptionButton.new()
	destination.add_item("Local vertical test range — AVAILABLE")
	destination.add_item("Low Earth orbit — NOT IMPLEMENTED")
	destination.set_item_disabled(1, true)
	destination.add_item("Lunar transfer — NOT IMPLEMENTED")
	destination.set_item_disabled(2, true)
	destination.add_item("Mars transfer — NOT IMPLEMENTED")
	destination.set_item_disabled(3, true)
	content.add_child(destination)
	_add_metric("Vehicle", str(vehicle_config.get("display_name", selected_vehicle)))
	var altitude := OptionButton.new()
	altitude.add_item("120 m")
	altitude.add_item("180 m")
	altitude.add_item("240 m")
	altitude.select(0 if selected_target_altitude < 150.0 else (1 if selected_target_altitude < 210.0 else 2))
	content.add_child(altitude)
	altitude.item_selected.connect(func(index: int) -> void:
		selected_target_altitude = [120.0, 180.0, 240.0][index]
		show_page("PLANNER")
	)
	_add_action("ADVANCED ENGINEERING: " + ("ON" if advanced_planning else "OFF"), func() -> void:
		advanced_planning = not advanced_planning
		show_page("PLANNER")
	)
	var plan := PlanModel.build_plan(vehicle_config, selected_target_altitude, selected_engine_count, selected_propellant_fraction, "Stable")
	_add_heading("TRAJECTORY PREVIEW")
	var trajectory_view := TrajectoryView.new()
	trajectory_view.custom_minimum_size = Vector2(320.0, 190.0)
	trajectory_view.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	trajectory_view.set_plan(plan)
	content.add_child(trajectory_view)
	_add_body("SOURCE: " + str(plan.get("trajectory_source", "Unspecified")) + (" — no orbital insertion or lateral guidance." if bool(plan.get("trajectory_propagated", false)) else " — incomplete prediction; launch blocked."))
	_add_heading("FLIGHT SEQUENCE")
	_add_metric("01 · Launch", "Vertical ascent")
	_add_metric("02 · Hold", "Three-second altitude hold")
	_add_metric("03 · Recovery", "Powered vertical touchdown")
	_add_heading("STAGE PLAN")
	for stage in plan.get("stages", []):
		_add_metric("Stage %d" % int(stage.get("stage_number", 1)), str(stage.get("name", "Vehicle")))
		_add_metric("Role / engines", "%s / %d" % [str(stage.get("role", "Stage")), int(stage.get("engine_count", 0))])
		_add_metric("Separation", "Planned" if bool(stage.get("separation_planned", false)) else "Not planned")
	_add_heading("MISSION PHASES")
	for phase in plan.get("mission_phases", []):
		_add_metric(str(phase.get("id", "PHASE")).to_upper(), str(phase.get("label", "Unspecified")))
	_add_metric("Stage count", str(plan.get("stage_count", 1)))
	_add_heading("PERFORMANCE")
	_add_metric("Launch mass", "%.1f t" % (float(plan.initial_mass_kg) / 1000.0))
	_add_metric("Liftoff TWR", "%.2f" % float(plan.twr))
	_add_metric("Predicted peak altitude", "%.1f m" % float(plan.get("predicted_peak_altitude_m", 0.0)))
	_add_metric("Predicted flight duration", "%.1f s" % float(plan.get("predicted_flight_duration_s", 0.0)))
	_add_metric("Predicted touchdown speed", "%.2f m/s" % float(plan.get("predicted_touchdown_speed_m_s", 0.0)))
	_add_metric("Propellant at touchdown", "%.1f kg" % float(plan.get("predicted_propellant_remaining_kg", 0.0)))
	if advanced_planning:
		_add_metric("Ideal delta-v estimate", "%.0f m/s" % float(plan.ideal_delta_v_m_s))
		_add_metric("Full-thrust burn estimate", "%.1f s" % float(plan.estimated_full_thrust_burn_s))
		_add_body("Idealised engineering estimates using prototype placeholder data.")
	_add_body("This is a numerically propagated planar vertical test profile, not an orbital trajectory or lateral-guidance prediction.")
	var ready := PlanModel.plan_is_launchable(plan)
	_add_body("READINESS: " + str(plan.readiness), THEME.SUCCESS if ready else THEME.ERROR)
	for issue in plan.issues:
		_add_body("• " + issue, THEME.ERROR)
	_add_action("LAUNCH WITH AUTOPILOT", func() -> void: _launch_planned_mission(true, plan), ready)
	_add_action("LAUNCH WITH MANUAL CONTROL", func() -> void: _launch_planned_mission(false, plan), ready)

func _launch_planned_mission(automated: bool, plan: Dictionary) -> void:
	build_configuration_changed.emit(int(plan.get("engine_count", selected_engine_count)), float(plan.get("propellant_fraction", selected_propellant_fraction)))
	planned_flight_requested.emit(plan, automated)
	root.visible = false
	flight_exit_button.visible = true

func _build_map() -> void:
	page_title.text = "Map"
	page_subtitle.text = "Live local flight-state overview. Orbital mapping is not yet available."
	_add_heading("CURRENT VEHICLE STATE")
	_add_metric("Altitude", "%.1f m" % float(telemetry.get("altitude_m", 0.0)))
	_add_metric("Vertical speed", "%+.2f m/s" % float(telemetry.get("vertical_speed_m_s", 0.0)))
	_add_metric("Ground-relative speed", "%.2f m/s" % float(telemetry.get("speed_m_s", 0.0)))
	_add_metric("Autopilot phase", str(telemetry.get("autopilot_phase", "IDLE")))
	_add_metric("Control mode", str(telemetry.get("mode", "MANUAL")))
	_add_body("The current scene is a local vertical test range. There is no world map, orbital propagation or target-orbit layer in this prototype.")
	_add_action("RETURN TO FLIGHT", func() -> void: _resume_flight())


func _build_review() -> void:
	page_title.text = "Review"
	page_subtitle.text = "Mission outcome and available telemetry."
	_add_heading("LATEST FLIGHT")
	_add_metric("Result", mission_state)
	if mission_result.is_empty():
		_add_body("No flight review has been recorded yet. Complete or leave a flight to capture the current state.")
	else:
		_add_metric("Altitude", "%.1f m" % float(mission_result.get("altitude_m", 0.0)))
		_add_metric("Speed", "%.2f m/s" % float(mission_result.get("speed_m_s", 0.0)))
		_add_metric("Vertical speed", "%+.2f m/s" % float(mission_result.get("vertical_speed_m_s", 0.0)))
		_add_metric("Propellant remaining", "%.0f kg" % float(mission_result.get("fuel_kg", 0.0)))
		_add_metric("Engine count", str(mission_result.get("engines", 0)))
	_add_body("Trajectory plots, event timeline, replay and engineering-grade flight reconstruction are not implemented in this prototype.")
	_add_action("BACK TO HANGAR", func() -> void: show_page("HANGAR"))
