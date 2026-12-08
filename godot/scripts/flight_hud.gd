extends CanvasLayer
class_name FlightHud

const VehicleVariantCatalog = preload("res://scripts/vehicle_variant_catalog.gd")
const FlightSequenceCatalog = preload("res://scripts/flight_sequence_catalog.gd")

signal throttle_changed(value: float)
signal attitude_changed(pitch: float,yaw: float,roll: float)
signal control_mode_changed(mode: String)
signal engine_shutdown_requested
signal engine_toggle_requested(index: int)
signal auto_test_flight_requested
signal atmosphere_settings_changed(settings: Dictionary)
signal render_quality_changed(quality: String)
signal reset_flight_requested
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

var telemetry_label: Label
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
var plan_vehicle_selector: OptionButton
var plan_autopilot_selector: OptionButton
var plan_profile_summary: Label
var vehicle_catalog: Dictionary = {}
var plan_vehicle_ids: Array[String] = []
var plan_flight_type_ids: Array[String] = []
var plan_autopilot_ids: Array[String] = []
var launch_site_selector: OptionButton
var plan_altitude_slider: HSlider
var plan_inclination_slider: HSlider
var warp_scale_selector: OptionButton
var warp_event_selector: OptionButton
var credits_window: Window
var world_slot_labels: Array[Label] = []
var world_slot_buttons: Array[Button] = []
var world_reset_buttons: Array[Button] = []
var world_reset_confirmation: ConfirmationDialog
var pending_world_reset_slot := -1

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
	camera_selector = OptionButton.new()
	camera_selector.custom_minimum_size = Vector2(142,38)
	for camera_mode in ["ORBITAL","CINEMATIC","FLAP CAM","ENGINE CAM","TOWER CAM"]:
		camera_selector.add_item(camera_mode)
	camera_selector.item_selected.connect(func(i:int):
		var modes := ["ORBITAL","CINEMATIC","FLAP CAM","ENGINE CAM","TOWER CAM"]
		camera_mode_changed.emit(modes[i])
		ui_action.emit("CAMERA_MODE",modes[i]))
	title_row.add_child(camera_selector)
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
	telemetry_label = Label.new()
	telemetry_label.add_theme_font_size_override("font_size",13)
	telemetry_label.text = "ALT 0 m  |  VERT 0 m/s\nFUEL 100%  |  MASS 570 t"
	box.add_child(telemetry_label)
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
	_build_atmosphere_window()
	throttle_slider = _add_slider(content,"THROTTLE  /  PILOT OVERRIDE",0.0,1.0,0.0)
	throttle_slider.value_changed.connect(func(v:float): throttle_changed.emit(v))
	throttle_auto_button = Button.new()
	throttle_auto_button.text = "RETURN TO AUTOPILOT THROTTLE"
	throttle_auto_button.visible = false
	throttle_auto_button.pressed.connect(func(): throttle_override_reset_requested.emit(); ui_action.emit("THROTTLE_OVERRIDE_RESET","guidance throttle restored"))
	content.add_child(throttle_auto_button)
	var pilot_label := Label.new()
	pilot_label.text = "PILOT ATTITUDE INPUTS  /  ACTIVE IN BOTH MODES"
	pilot_label.add_theme_color_override("font_color",Color(0.88,0.90,0.92))
	content.add_child(pilot_label)
	var axes := HBoxContainer.new()
	content.add_child(axes)
	pitch_slider = _add_axis(axes,"PITCH")
	yaw_slider = _add_axis(axes,"YAW")
	roll_slider = _add_axis(axes,"ROLL")
	pitch_slider.value_changed.connect(_emit_axes)
	yaw_slider.value_changed.connect(_emit_axes)
	roll_slider.value_changed.connect(_emit_axes)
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
	_build_pause_menu(root)
	_build_main_menu(root)
	_build_time_warp_window()
	_build_plan_flight_window()
	_build_credits_window()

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
	if launch_site_selector != null:
		launch_site_selector.select(1 if site_id == "KENNEDY" else 0)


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
	attribution.text = "Starship Block 3 exterior model: “SpaceX Starship Block 3” by Clarence365, licensed under Creative Commons Attribution 4.0 (CC BY 4.0). Source model: https://sketchfab.com/3d-models/spacex-starship-block-3-6f6c6f88a3eb4b4d822fdca66733fbb2. Retrieved through haskaomni/blueprint (https://github.com/haskaomni/blueprint). This project simplifies geometry and textures for mobile, hides the Super Heavy and flap mesh groups in the solo-Ship flight scene, and retains the detailed Ship Raptor 3 mesh group. Simulator-controlled plumes, gimbal movement, flap aerodynamics and flight-control systems are original simulator implementations. Not affiliated with or endorsed by SpaceX."
	stack.add_child(attribution)
	var close := Button.new()
	close.text = "CLOSE"
	close.pressed.connect(credits_window.hide)
	stack.add_child(close)


func _open_time_warp() -> void:
	time_warp_window.popup_centered()


func _build_plan_flight_window() -> void:
	plan_flight_window = Window.new()
	plan_flight_window.title = "FLIGHT PLANNER"
	plan_flight_window.size = Vector2i(560,620)
	plan_flight_window.min_size = Vector2i(500,540)
	add_child(plan_flight_window)
	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left",18)
	margin.add_theme_constant_override("margin_right",18)
	margin.add_theme_constant_override("margin_top",16)
	margin.add_theme_constant_override("margin_bottom",16)
	plan_flight_window.add_child(margin)
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation",8)
	margin.add_child(stack)
	var vehicle_label := Label.new()
	vehicle_label.text = "ROCKET / EXACT VARIANT"
	stack.add_child(vehicle_label)
	plan_vehicle_selector = OptionButton.new()
	plan_vehicle_selector.item_selected.connect(func(_i:int): _refresh_variant_plan_options())
	stack.add_child(plan_vehicle_selector)
	var kind_label := Label.new()
	kind_label.text = "FLIGHT TYPE"
	stack.add_child(kind_label)
	plan_type_selector = OptionButton.new()
	plan_type_selector.item_selected.connect(func(_i:int): _on_plan_flight_type_changed())
	stack.add_child(plan_type_selector)
	var mode_label := Label.new()
	mode_label.text = "AUTOPILOT / GUIDANCE MODE"
	stack.add_child(mode_label)
	plan_autopilot_selector = OptionButton.new()
	stack.add_child(plan_autopilot_selector)
	plan_profile_summary = Label.new()
	plan_profile_summary.custom_minimum_size.y = 156.0
	plan_profile_summary.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	plan_profile_summary.add_theme_color_override("font_color",Color(0.76,0.82,0.86))
	stack.add_child(plan_profile_summary)
	var site_label := Label.new()
	site_label.text = "LAUNCH / RECOVERY SITE"
	stack.add_child(site_label)
	launch_site_selector = OptionButton.new()
	launch_site_selector.add_item("STARBASE / BOCA CHICA, TEXAS")
	launch_site_selector.add_item("KENNEDY SPACE CENTER / CAPE CANAVERAL")
	stack.add_child(launch_site_selector)
	var altitude_label := Label.new()
	altitude_label.text = "TARGET ALTITUDE: 6 km"
	stack.add_child(altitude_label)
	plan_altitude_slider = HSlider.new()
	plan_altitude_slider.min_value = 6000.0
	plan_altitude_slider.max_value = 120000.0
	plan_altitude_slider.step = 1000.0
	plan_altitude_slider.value = 6000.0
	plan_altitude_slider.value_changed.connect(func(v:float): altitude_label.text = "TARGET ALTITUDE: %.0f km" % (v/1000.0))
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
	hint.text = "Guidance options are filtered by the selected variant. Expendable stages are not assigned landing guidance. Research values and game-tuned calibration remain separate."
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	stack.add_child(hint)
	var start := Button.new()
	start.text = "APPLY PLAN + LAUNCH"
	start.custom_minimum_size.y = 48
	start.pressed.connect(func():
		var variant_id := plan_vehicle_ids[plan_vehicle_selector.selected] if plan_vehicle_ids.size() > plan_vehicle_selector.selected else "starship_v3_solo_bellyflop_test"
		var flight_type := plan_flight_type_ids[plan_type_selector.selected] if plan_flight_type_ids.size() > plan_type_selector.selected else "STARSHIP_HOP"
		var autopilot_mode := plan_autopilot_ids[plan_autopilot_selector.selected] if plan_autopilot_ids.size() > plan_autopilot_selector.selected else "STARSHIP_FULL"
		flight_plan_requested.emit({"vehicle_variant_id":variant_id,"flight_type":flight_type,"autopilot_mode":autopilot_mode,"type":"ORBITAL" if _is_orbital_flight_type(flight_type) else "SUBORBITAL","target_altitude_m":plan_altitude_slider.value,"inclination_degrees":plan_inclination_slider.value,"launch_site_id":"KENNEDY" if launch_site_selector.selected == 1 else "STARBASE"})
		plan_flight_window.hide())
	stack.add_child(start)
	var close := Button.new()
	close.text = "CANCEL"
	close.pressed.connect(plan_flight_window.hide)
	stack.add_child(close)
	_populate_plan_vehicle_selector()
	_refresh_variant_plan_options()


func set_vehicle_catalog(catalog: Dictionary) -> void:
	vehicle_catalog = catalog
	if plan_vehicle_selector != null:
		_populate_plan_vehicle_selector()
		_refresh_variant_plan_options()


func _populate_plan_vehicle_selector() -> void:
	if plan_vehicle_selector == null: return
	plan_vehicle_selector.clear()
	plan_vehicle_ids.clear()
	plan_vehicle_ids.append("starship_v3_solo_bellyflop_test")
	plan_vehicle_selector.add_item("Starship V3 — current test configuration")
	for variant in vehicle_catalog.get("variants", []):
		plan_vehicle_ids.append(str(variant.get("id", "")))
		plan_vehicle_selector.add_item("%s  ·  %s" % [str(variant.get("name", variant.get("id", ""))), str(variant.get("status", ""))])
	plan_vehicle_selector.select(0)


func _refresh_variant_plan_options() -> void:
	if plan_type_selector == null or plan_autopilot_selector == null: return
	var id := plan_vehicle_ids[plan_vehicle_selector.selected] if plan_vehicle_ids.size() > plan_vehicle_selector.selected else "starship_v3_solo_bellyflop_test"
	var flight_types: Array = []
	var autopilots: Array = []
	if id == "starship_v3_solo_bellyflop_test":
		flight_types = ["STARSHIP_HOP","ORBITAL_INSERTION"]
		autopilots = ["STARSHIP_FULL","ORBITAL_INSERTION"]
	else:
		for variant in vehicle_catalog.get("variants", []):
			if str(variant.get("id", "")) == id:
				flight_types = variant.get("flight_types", [])
				autopilots = variant.get("autopilot_modes", [])
				break
	plan_type_selector.clear()
	plan_flight_type_ids.clear()
	for flight_type in flight_types:
		var flight_id := str(flight_type)
		plan_flight_type_ids.append(flight_id)
		plan_type_selector.add_item(VehicleVariantCatalog.display_label(flight_id, "flight"))
	if plan_type_selector.item_count > 0: plan_type_selector.select(0)
	_refresh_plan_autopilot_options()
	_on_plan_flight_type_changed()
	_update_plan_profile_summary()


func _refresh_plan_autopilot_options() -> void:
	if plan_type_selector == null or plan_autopilot_selector == null or plan_flight_type_ids.size() <= plan_type_selector.selected: return
	var flight_id := plan_flight_type_ids[plan_type_selector.selected]
	var selected_variant := plan_vehicle_ids[plan_vehicle_selector.selected] if plan_vehicle_ids.size() > plan_vehicle_selector.selected else "starship_v3_solo_bellyflop_test"
	var available: Array = []
	if selected_variant == "starship_v3_solo_bellyflop_test":
		available = ["STARSHIP_FULL","ORBITAL_INSERTION"] if _is_orbital_flight_type(flight_id) else ["STARSHIP_FULL"]
	else:
		for variant in vehicle_catalog.get("variants", []):
			if str(variant.get("id", "")) != selected_variant: continue
			for profile in variant.get("flight_profiles", []):
				if str(profile.get("flight_type_id", "")) == flight_id:
					available = profile.get("autopilot_modes", [])
					break
			break
	plan_autopilot_selector.clear()
	plan_autopilot_ids.clear()
	for mode in available:
		var mode_id := str(mode)
		plan_autopilot_ids.append(mode_id)
		plan_autopilot_selector.add_item(VehicleVariantCatalog.display_label(mode_id, "autopilot"))
	if plan_autopilot_selector.item_count > 0: plan_autopilot_selector.select(0)
	_update_plan_profile_summary()


func _is_orbital_flight_type(identifier: String) -> bool:
	return identifier.contains("ORBITAL") or identifier.contains("LUNAR") or identifier.contains("FREGAT") or identifier.contains("MULTI_PLANE") or identifier.contains("INTERPLANETARY") or identifier.contains("HOSTED")


func _on_plan_flight_type_changed() -> void:
	if plan_type_selector == null or plan_flight_type_ids.size() <= plan_type_selector.selected: return
	_refresh_plan_autopilot_options()
	_update_plan_profile_summary()
	var orbital := _is_orbital_flight_type(plan_flight_type_ids[plan_type_selector.selected])
	plan_altitude_slider.min_value = 80000.0 if orbital else 6000.0
	plan_altitude_slider.max_value = 200000.0 if orbital else 120000.0
	var vehicle_id := plan_vehicle_ids[plan_vehicle_selector.selected] if plan_vehicle_ids.size() > plan_vehicle_selector.selected else "starship_v3_solo_bellyflop_test"
	var flight_id := plan_flight_type_ids[plan_type_selector.selected]
	var profile := FlightSequenceCatalog.load_variant_profile(vehicle_id,flight_id)
	var profile_altitude := 0.0
	var raw_profile_altitude: Variant = profile.get("target_altitude_m",null)
	if raw_profile_altitude == null: raw_profile_altitude = profile.get("simulation_default_target_altitude_m",null)
	if typeof(raw_profile_altitude) == TYPE_FLOAT or typeof(raw_profile_altitude) == TYPE_INT: profile_altitude = float(raw_profile_altitude)
	plan_altitude_slider.value = clampf(profile_altitude,plan_altitude_slider.min_value,plan_altitude_slider.max_value) if profile_altitude > 0.0 else (150000.0 if orbital else 6000.0)


func _update_plan_profile_summary() -> void:
	if plan_profile_summary == null or plan_type_selector == null: return
	var vehicle_id := plan_vehicle_ids[plan_vehicle_selector.selected] if plan_vehicle_ids.size() > plan_vehicle_selector.selected else "starship_v3_solo_bellyflop_test"
	var flight_id := plan_flight_type_ids[plan_type_selector.selected] if plan_flight_type_ids.size() > plan_type_selector.selected else "STARSHIP_HOP"
	var profile := FlightSequenceCatalog.load_variant_profile(vehicle_id,flight_id)
	var template: Dictionary = profile.get("sequence_template",{})
	if template.is_empty():
		plan_profile_summary.text = "NO RESEARCHED SEQUENCE PROFILE / AUTOPILOT WILL USE GENERAL GUIDANCE"
		return
	var events: Array = template.get("events",[])
	var event_lines: Array[String] = []
	for event in events:
		if event_lines.size() >= 5: break
		var label := str(event.get("event","FLIGHT EVENT")).replace("_"," ")
		if event.has("t_plus_s") and event.get("t_plus_s") != null:
			var seconds := int(event.get("t_plus_s",0))
			label = "T+%02d:%02d  %s" % [int(seconds/60),seconds%60,label]
		event_lines.append(label)
	var reference := str(template.get("reference_mission","Family procedure profile"))
	var quality := str(profile.get("evidence_level","PROCEDURE_ONLY")).replace("_"," ")
	var manoeuvres: Array = template.get("maneuvers",[])
	var summary := "REFERENCE: %s  |  EVIDENCE: %s\n" % [reference,quality]
	var stage_names := PackedStringArray()
	for stage_name in profile.get("stage_sequence",[]): stage_names.append(str(stage_name))
	summary += "STAGES: %s\n" % ", ".join(stage_names)
	summary += "SEQUENCE: %s" % "  →  ".join(event_lines)
	if manoeuvres.size() > 0:
		var manoeuvre_names := PackedStringArray()
		for manoeuvre in manoeuvres.slice(0,4): manoeuvre_names.append(str(manoeuvre).replace("_"," "))
		summary += "\nVEHICLE-SPECIFIC: " + ", ".join(manoeuvre_names)
	var telemetry: Array = template.get("telemetry_samples",[])
	var telemetry_lines := PackedStringArray()
	for sample in telemetry:
		if telemetry_lines.size() >= 2: break
		if sample.get("altitude_m",null) == null: continue
		var time_text := ""
		if sample.get("t_plus_s",null) != null:
			var sample_time := int(sample.get("t_plus_s",0))
			time_text = "T+%02d:%02d " % [int(sample_time/60),sample_time%60]
		var line := time_text + "%.1f km" % (float(sample.get("altitude_m",0.0))/1000.0)
		if sample.get("space_fixed_velocity_m_s",null) != null: line += " / %.2f km/s" % (float(sample.get("space_fixed_velocity_m_s",0.0))/1000.0)
		if sample.get("dynamic_pressure_pa",null) != null: line += " / Q %.1f kPa" % (float(sample.get("dynamic_pressure_pa",0.0))/1000.0)
		telemetry_lines.append(line)
	if not telemetry_lines.is_empty(): summary += "\nTELEMETRY: " + "  |  ".join(telemetry_lines)
	var target_note := str(profile.get("target_altitude_note",template.get("target_altitude_note","")))
	var target_altitude_value: Variant = profile.get("target_altitude_m",null)
	if target_altitude_value == null: target_altitude_value = profile.get("simulation_default_target_altitude_m",null)
	if target_altitude_value != null:
		var target_label := "REFERENCE TARGET" if profile.get("target_altitude_m",null) != null else "SIM DEFAULT"
		summary += "\n%s: %.1f km" % [target_label,float(target_altitude_value)/1000.0]
		if not target_note.is_empty(): summary += " — " + target_note
	var mass_points: Array = template.get("mass_checkpoints",[])
	if not mass_points.is_empty():
		var ignition_mass := float(mass_points[0].get("total_vehicle_mass_kg",0.0))/1000.0
		var separation_mass := 0.0
		for mass_point in mass_points:
			if str(mass_point.get("event","")).contains("S_IC_S_II_SEPARATION"):
				separation_mass = float(mass_point.get("post_separation_upper_stack_mass_kg",0.0))/1000.0
				break
		if separation_mass > 0.0: summary += "\nMASS: %.1f t at ignition → %.1f t after S-IC separation" % [ignition_mass,separation_mass]
	plan_profile_summary.text = summary


func _open_plan_flight() -> void:
	plan_flight_window.popup_centered()


func update_telemetry(data:Dictionary) -> void:
	if telemetry_label == null: return
	telemetry_label.text = "ALT  %5.0f m  |  SPEED %5.1f m/s\nVERT %+5.1f m/s  |  MACH %.2f\nFUEL %6.0f kg  (%3.0f%%)  |  MASS %.0f t\nDRY MASS SHARE  %.2f  |  T/W %.2f\nTHROTTLE %3.0f%%  |  THRUST %.2f MN\nENGINES %d ACTIVE  |  Q %.1f kPa  (MAX %.1f)\nPLAN %s  |  TARGET %.0f km\nLANDING ERROR %.1f m  |  FUEL RESERVE %2.0f%% / %2.0f%%\nATM %.3f kg/m³  |  DRAG DECEL %.1f m/s²" % [
		float(data.get("altitude_m",0)),float(data.get("speed_m_s",0)),float(data.get("vertical_speed_m_s",0)),
		float(data.get("mach",0)),float(data.get("fuel_kg",0)),float(data.get("fuel_fraction",0))*100,
		float(data.get("mass_kg",0))/1000.0,float(data.get("dry_mass_kg",0))/maxf(float(data.get("mass_kg",1)),1),
		float(data.get("thrust_to_weight",0)),float(data.get("throttle",0))*100,float(data.get("thrust_n",0))/1000000,
		int(data.get("engines",0)),float(data.get("dynamic_pressure_kpa",0)),float(data.get("max_q_kpa",0)),
		str(data.get("flight_plan_type","SUBORBITAL")),float(data.get("flight_plan_target_altitude_m",6000.0))/1000.0,float(data.get("target_error_m",0)),
		float(data.get("landing_fuel_target_fraction",0.18))*100,float(data.get("landing_fuel_floor_fraction",0.15))*100,
		float(data.get("air_density_kg_m3",0.0)),float(data.get("drag_deceleration_m_s2",0.0))
	]
	var phase_text := str(data.get("autopilot_phase","IDLE"))
	if int(data.get("world_slot",0)) > 0:
		phase_text += "  /  WORLD %d · %s" % [int(data.get("world_slot",0)),str(data.get("world_name",""))]
	phase_text += "  /  KENNEDY" if str(data.get("launch_site_id","STARBASE")) == "KENNEDY" else "  /  STARBASE"
	var family := str(data.get("vehicle_family","starship"))
	if family == "starship":
		phase_text += "  /  V3 EXTERIOR" if bool(data.get("external_model_loaded",false)) else "  /  PROCEDURAL FALLBACK"
		phase_text += "  /  RAPTOR 3 MESH" if bool(data.get("external_raptor_loaded",false)) else "  /  PROCEDURAL RAPTORS"
	else:
		phase_text += "  /  " + str(data.get("vehicle_variant_name",data.get("vehicle_variant_id","VEHICLE")))
		phase_text += "  /  STAGE " + str(data.get("active_stage_id",""))
	if family == "saturn":
		phase_text += "  /  LVDC " + str(data.get("saturn_guidance_mode",""))
		if bool(data.get("mach_1_reached",false)): phase_text += "  /  MACH 1"
		if bool(data.get("max_q_reached",false)): phase_text += "  /  MAX-Q"
	if bool(data.get("capsule_separated",false)):
		phase_text += "  /  CAPSULE SEPARATED"
		if bool(data.get("capsule_parachute_deployed",false)): phase_text += " / CAPSULE PARACHUTE"
		if bool(data.get("capsule_landed",false)): phase_text += " / CAPSULE LANDED"
	if str(data.get("flight_plan_type","SUBORBITAL")) == "ORBITAL":
		phase_text += "  /  ORBITAL %.0f km" % (float(data.get("altitude_m",0.0))/1000.0)
		if bool(data.get("orbital_insertion_complete",false)):
			phase_text += "  /  PERIOD %.1f min" % (float(data.get("orbital_period_s",0.0))/60.0)
	if bool(data.get("engine_out_triggered",false)):
		phase_text += "  /  ENGINE OUT E%d" % (int(data.get("engine_out_index",-1)) + 1)
	if bool(data.get("rcs_active",false)):
		phase_text += "  /  RCS CONTROL"
	autopilot_status_label.text = "%s / %s" % [str(data.get("mode","MANUAL")),phase_text]
	var auto := str(data.get("mode","MANUAL")) == "AUTOPILOT"
	mode_selector.select(1 if auto else 0)
	throttle_slider.set_value_no_signal(float(data.get("throttle",0.0)))
	pitch_slider.set_value_no_signal(float(data.get("pilot_pitch_input",0.0)))
	yaw_slider.set_value_no_signal(float(data.get("pilot_yaw_input",0.0)))
	roll_slider.set_value_no_signal(float(data.get("pilot_roll_input",0.0)))
	throttle_slider.editable = true
	throttle_auto_button.visible = auto
	throttle_auto_button.disabled = not bool(data.get("pilot_throttle_override",false))
	throttle_auto_button.text = "RETURN TO AUTOPILOT THROTTLE" if bool(data.get("pilot_throttle_override",false)) else "AUTOPILOT THROTTLE ACTIVE"
	for button in engine_buttons:
		button.disabled = auto
	engine_cutoff_button.disabled = auto
	pitch_slider.editable = true
	yaw_slider.editable = true
	roll_slider.editable = true
	var states:Array = data.get("engine_states",[])
	for i in range(mini(engine_buttons.size(),states.size())):
		engine_buttons[i].text = "E%d %s" % [i+1,"ON" if bool(states[i]) else "OFF"]
