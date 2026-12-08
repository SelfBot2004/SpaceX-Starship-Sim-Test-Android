extends Node2D
class_name PlanarFlightDemo

signal exit_requested

const StateScript = preload("res://scripts/planar_flight_state.gd")
const FlightModel = preload("res://scripts/planar_flight_model.gd")
const AutopilotScript = preload("res://scripts/planar_vertical_autopilot.gd")

const FIXED_STEP := 1.0 / 60.0
const MAX_STEPS_PER_FRAME := 8
const PIXELS_PER_METRE := 0.42

var vehicle_thrust_n := 18000.0
var vehicle_isp_s := 300.0
var vehicle_drag_coefficient := 0.35
var vehicle_reference_area_m2 := 8.0

var flight_state: PlanarFlightState
var accumulator := 0.0
var throttle := 0.0
var attitude_command := 0.0
var engine_enabled := false
var elapsed_s := 0.0
var history: PackedVector2Array = []
var telemetry_label: Label
var throttle_slider: HSlider
var attitude_slider: HSlider
var launch_button: Button
var reset_button: Button
var auto_button: Button
var autopilot: PlanarVerticalAutopilot
var autopilot_active := false
var flap_angles_rad := PackedFloat32Array([0.0, 0.0, 0.0, 0.0])
var flap_targets_rad := PackedFloat32Array([0.0, 0.0, 0.0, 0.0])
var plume_phase_s := 0.0
var plume_flicker := 1.0
var camera_offset := Vector2(0.0, 0.0)

func _ready() -> void:
	flight_state = StateScript.new()
	flight_state.dry_mass_kg = 1000.0
	flight_state.propellant_mass_kg = 300.0
	flight_state.reset()
	throttle = 0.85
	autopilot = AutopilotScript.new()
	_build_controls()
	queue_redraw()

func _process(delta: float) -> void:
	_update_vehicle_presentation(delta)

func _update_vehicle_presentation(delta: float) -> void:
	plume_phase_s += maxf(delta, 0.0)
	var flicker_a := sin(plume_phase_s * 31.0)
	var flicker_b := sin(plume_phase_s * 53.7 + 1.4)
	var flicker_c := sin(plume_phase_s * 17.3 + 2.1)
	plume_flicker = clampf(0.88 + flicker_a * 0.055 + flicker_b * 0.035 + flicker_c * 0.025, 0.72, 1.08)
	var smoothing := 1.0 - exp(-7.5 * maxf(delta, 0.0))
	for index in range(4):
		flap_angles_rad[index] = lerpf(flap_angles_rad[index], flap_targets_rad[index], smoothing)
	queue_redraw()

func set_flap_commands(forward_left: float, forward_right: float, aft_left: float, aft_right: float) -> void:
	var commands := [forward_left, forward_right, aft_left, aft_right]
	for index in range(4):
		flap_targets_rad[index] = clampf(float(commands[index]), -35.0, 35.0) * PI / 180.0

func get_flap_angles_degrees() -> Array[float]:
	var result: Array[float] = []
	for angle in flap_angles_rad:
		result.append(rad_to_deg(angle))
	return result

func _physics_process(delta: float) -> void:
	accumulator += minf(delta, 0.25)
	var steps := 0
	while accumulator >= FIXED_STEP and steps < MAX_STEPS_PER_FRAME:
		_simulation_step(FIXED_STEP)
		accumulator -= FIXED_STEP
		steps += 1
	if steps == MAX_STEPS_PER_FRAME:
		accumulator = 0.0
	_update_camera_follow(delta)
	_update_telemetry()
	queue_redraw()

func _simulation_step(dt: float) -> void:
	if autopilot_active and autopilot != null:
		var guidance := autopilot.update(flight_state, vehicle_thrust_n, 9.81, dt)
		throttle = float(guidance.get("throttle", 0.0))
		attitude_command = float(guidance.get("attitude_command", 0.0))
		if throttle_slider != null:
			throttle_slider.set_value_no_signal(throttle)
		if attitude_slider != null:
			attitude_slider.set_value_no_signal(attitude_command)
		if str(guidance.get("phase", "")) == PlanarVerticalAutopilot.PHASE_LANDED:
			flight_state.position_m.y = 0.0
			flight_state.velocity_m_s.y = 0.0
			engine_enabled = false
			autopilot_active = false
			launch_button.text = "IGNITE / LIFTOFF"
			auto_button.text = "AUTO PROFILE"
			elapsed_s += dt
			return
		if str(guidance.get("phase", "")) == PlanarVerticalAutopilot.PHASE_ABORTED:
			engine_enabled = false
			autopilot_active = false
			auto_button.text = "AUTO PROFILE"
	if engine_enabled and flight_state.propellant_mass_kg > 0.0:
		var commands := {
			"gravity_m_s2": 9.81,
			"thrust_n": vehicle_thrust_n,
			"throttle": throttle,
			"specific_impulse_s": vehicle_isp_s,
			"drag_coefficient": vehicle_drag_coefficient,
			"reference_area_m2": vehicle_reference_area_m2,
			"sea_level_density_kg_m3": 1.225,
			"scale_height_m": 8500.0,
			"max_attitude_rate_rad_s": 0.35,
			"max_angular_acceleration_rad_s2": 0.5,
			"attitude_command": attitude_command
		}
		FlightModel.step(flight_state, commands, dt)
	else:
		FlightModel.step(flight_state, {"gravity_m_s2": 9.81}, dt)
	if flight_state.position_m.y < 0.0:
		flight_state.position_m.y = 0.0
		flight_state.velocity_m_s.y = maxf(flight_state.velocity_m_s.y, 0.0)
	elapsed_s += dt
	if history.is_empty() or history[history.size() - 1].distance_to(flight_state.position_m) >= 0.5:
		history.append(flight_state.position_m)
		if history.size() > 500:
			history.remove_at(0)

func _update_camera_follow(delta: float) -> void:
	var viewport_height := get_viewport_rect().size.y
	var desired_y := maxf(0.0, flight_state.position_m.y * PIXELS_PER_METRE - viewport_height * 0.30)
	var desired_x := -flight_state.position_m.x * PIXELS_PER_METRE
	var smoothing := 1.0 - exp(-4.0 * delta)
	camera_offset.y = lerpf(camera_offset.y, desired_y, smoothing)
	camera_offset.x = lerpf(camera_offset.x, desired_x, smoothing)

func _build_controls() -> void:
	var layer := CanvasLayer.new()
	layer.name = "FlightControls"
	add_child(layer)
	var panel := PanelContainer.new()
	panel.position = Vector2(18.0, 18.0)
	panel.custom_minimum_size = Vector2(270.0, 0.0)
	layer.add_child(panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 8)
	panel.add_child(column)
	var title := Label.new()
	title.text = "ASTERION  /  PLANAR FLIGHT TEST"
	column.add_child(title)
	telemetry_label = Label.new()
	telemetry_label.text = "ALT 0 m  |  VERT 0 m/s"
	column.add_child(telemetry_label)
	var throttle_row := HBoxContainer.new()
	column.add_child(throttle_row)
	var throttle_name := Label.new()
	throttle_name.text = "THROTTLE"
	throttle_row.add_child(throttle_name)
	throttle_slider = HSlider.new()
	throttle_slider.min_value = 0.0
	throttle_slider.max_value = 1.0
	throttle_slider.step = 0.01
	throttle_slider.value = 0.85
	throttle_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	throttle_slider.value_changed.connect(_on_throttle_changed)
	throttle_row.add_child(throttle_slider)
	var attitude_row := HBoxContainer.new()
	column.add_child(attitude_row)
	var attitude_name := Label.new()
	attitude_name.text = "PITCH"
	attitude_row.add_child(attitude_name)
	attitude_slider = HSlider.new()
	attitude_slider.min_value = -1.0
	attitude_slider.max_value = 1.0
	attitude_slider.step = 0.01
	attitude_slider.value = 0.0
	attitude_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	attitude_slider.value_changed.connect(_on_attitude_changed)
	attitude_row.add_child(attitude_slider)
	var actions := HBoxContainer.new()
	column.add_child(actions)
	launch_button = Button.new()
	launch_button.text = "IGNITE / LIFTOFF"
	launch_button.pressed.connect(_toggle_engine)
	actions.add_child(launch_button)
	auto_button = Button.new()
	auto_button.text = "AUTO PROFILE"
	auto_button.pressed.connect(func() -> void: start_automated_profile(180.0))
	actions.add_child(auto_button)
	reset_button = Button.new()
	reset_button.text = "RESET"
	reset_button.pressed.connect(_reset_flight)
	actions.add_child(reset_button)
	var note := Label.new()
	note.text = "2D simulation core • 2.5D presentation prototype"
	column.add_child(note)

func _on_throttle_changed(value: float) -> void:
	_manual_override_autopilot()
	throttle = clampf(value, 0.0, 1.0)

func _on_attitude_changed(value: float) -> void:
	_manual_override_autopilot()
	attitude_command = clampf(value, -1.0, 1.0)

func _manual_override_autopilot() -> void:
	if autopilot_active:
		autopilot_active = false
		autopilot.reset()
		auto_button.text = "AUTO PROFILE"

func _toggle_engine() -> void:
	_manual_override_autopilot()
	engine_enabled = not engine_enabled
	launch_button.text = "ENGINE CUTOFF" if engine_enabled else "IGNITE / LIFTOFF"

func _reset_flight() -> void:
	engine_enabled = false
	autopilot_active = false
	autopilot.reset()
	auto_button.text = "AUTO PROFILE"
	launch_button.text = "IGNITE / LIFTOFF"
	flight_state.reset()
	accumulator = 0.0
	elapsed_s = 0.0
	history.clear()
	attitude_command = 0.0
	if attitude_slider != null:
		attitude_slider.value = 0.0
	camera_offset = Vector2.ZERO
	_update_telemetry()
	queue_redraw()

func _update_telemetry() -> void:
	if telemetry_label == null:
		return
	var guidance_status := autopilot.phase if autopilot_active else "MANUAL"
	telemetry_label.text = "ALT %6.1f m  |  VERT %5.1f m/s\nMASS %7.1f kg  |  PROP %6.1f kg\nT+ %5.1f s  |  %s  |  %s" % [
		flight_state.position_m.y,
		flight_state.velocity_m_s.y,
		flight_state.mass_kg,
		flight_state.propellant_mass_kg,
		elapsed_s,
		"ENGINE ON" if engine_enabled else "ENGINE OFF",
		guidance_status
	]

func _world_to_screen(world_position: Vector2) -> Vector2:
	var viewport_size := get_viewport_rect().size
	var origin := Vector2(viewport_size.x * 0.5, viewport_size.y * 0.78)
	return Vector2(origin.x + world_position.x * PIXELS_PER_METRE, origin.y - world_position.y * PIXELS_PER_METRE) + camera_offset

func _draw() -> void:
	var size := get_viewport_rect().size
	var ground_y := size.y * 0.78
	var ground_origin := _world_to_screen(Vector2.ZERO)
	draw_rect(Rect2(Vector2(0.0, ground_y), Vector2(size.x, size.y - ground_y)), Color("#202A31"))
	draw_line(Vector2(0.0, ground_y), Vector2(size.x, ground_y), Color("#9AA7B2"), 2.0)
	for altitude_mark in range(1, 6):
		var mark_y := ground_y - float(altitude_mark) * 100.0
		draw_line(Vector2(0.0, mark_y), Vector2(size.x, mark_y), Color("#65717D", 0.16), 1.0)
		draw_string(ThemeDB.fallback_font, Vector2(size.x - 54.0, mark_y - 5.0), "%d m" % (altitude_mark * 100), HORIZONTAL_ALIGNMENT_RIGHT, -1.0, 10, Color("#8795A0"))
	var pad := Rect2(ground_origin.x - 62.0, ground_y - 8.0, 124.0, 8.0)
	draw_rect(pad, Color("#65717D"))
	for i in range(1, 12):
		var x := fposmod(float(i) * 180.0, size.x)
		draw_line(Vector2(x, ground_y + 18.0), Vector2(x + 28.0, ground_y + 18.0), Color("#3B4852"), 1.0)
	if history.size() > 1:
		var trail := PackedVector2Array()
		for point in history:
			trail.append(_world_to_screen(point))
		draw_polyline(trail, Color("#8FA4B5"), 2.0, true)
	var rocket_position := _world_to_screen(flight_state.position_m)
	draw_set_transform(rocket_position, -flight_state.attitude_rad, Vector2.ONE)
	var hull := PackedVector2Array([
		Vector2(0.0, -42.0),
		Vector2(-8.0, -25.0),
		Vector2(-9.0, 28.0),
		Vector2(9.0, 28.0),
		Vector2(8.0, -25.0)
	])
	draw_colored_polygon(hull, Color("#D9E0E5"))
	draw_line(Vector2(0.0, -40.0), Vector2(0.0, 27.0), Color("#8C9AA5"), 1.0)
	draw_line(Vector2(-6.0, -18.0), Vector2(6.0, -18.0), Color("#65717D"), 1.2)
	draw_line(Vector2(-8.0, -4.0), Vector2(8.0, -4.0), Color("#AAB6C0"), 1.0)
	draw_line(Vector2(-8.0, 10.0), Vector2(8.0, 10.0), Color("#AAB6C0"), 1.0)
	draw_rect(Rect2(-10.0, 18.0, 20.0, 10.0), Color("#65717D"))
	_draw_flap(Vector2(-8.0, -20.0), flap_angles_rad[0], true, false)
	_draw_flap(Vector2(8.0, -20.0), -flap_angles_rad[1], true, true)
	_draw_flap(Vector2(-8.0, 19.0), flap_angles_rad[2], false, false)
	_draw_flap(Vector2(8.0, 19.0), -flap_angles_rad[3], false, true)
	if engine_enabled and throttle > 0.01 and flight_state.propellant_mass_kg > 0.0:
		var plume_length := (16.0 + throttle * 34.0) * plume_flicker
		var plume_width := (3.5 + throttle * 3.0) * plume_flicker
		var plume_outer := PackedVector2Array([Vector2(-plume_width, 29.0), Vector2(plume_width, 29.0), Vector2(0.0, 29.0 + plume_length)])
		var plume_core := PackedVector2Array([Vector2(-plume_width * 0.48, 29.0), Vector2(plume_width * 0.48, 29.0), Vector2(0.0, 29.0 + plume_length * 0.76)])
		draw_colored_polygon(plume_outer, Color(0.48, 0.66, 0.82, 0.30))
		draw_colored_polygon(plume_core, Color(0.86, 0.91, 0.96, 0.88))
		draw_line(Vector2(0.0, 30.0), Vector2(0.0, 29.0 + plume_length * 0.92), Color(1.0, 0.94, 0.82, 0.72), maxf(1.0, plume_width * 0.22))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	draw_string(ThemeDB.fallback_font, Vector2(24.0, size.y - 24.0), "SIDE-ON FLIGHT VIEW  /  SIMULATION STATE IS INDEPENDENT OF CAMERA", HORIZONTAL_ALIGNMENT_LEFT, -1.0, 12, Color("#AAB6C0"))


func configure_vehicle(config: Dictionary) -> void:
	if flight_state == null:
		return
	throttle = 0.85
	attitude_command = 0.0
	if throttle_slider != null:
		throttle_slider.set_value_no_signal(throttle)
	if attitude_slider != null:
		attitude_slider.set_value_no_signal(attitude_command)
	var engines: Dictionary = config.get("engines", {})
	var aerodynamics: Dictionary = config.get("aerodynamics", {})
	flight_state.dry_mass_kg = maxf(float(config.get("dry_mass_kg", 1000.0)), 1.0)
	flight_state.propellant_mass_kg = maxf(float(config.get("propellant_mass_kg", 100.0)), 0.0)
	flight_state.reset()
	vehicle_thrust_n = maxf(float(engines.get("thrust_per_engine_n", 3000.0)), 0.0) * maxf(float(engines.get("count", 6)), 0.0)
	vehicle_isp_s = maxf(float(config.get("specific_impulse_s", 300.0)), 1.0)
	vehicle_drag_coefficient = maxf(float(aerodynamics.get("drag_coefficient", 0.35)), 0.0)
	vehicle_reference_area_m2 = maxf(float(aerodynamics.get("reference_area_m2", 8.0)), 0.0)
	engine_enabled = false
	autopilot_active = false
	autopilot.reset()
	auto_button.text = "AUTO PROFILE"
	elapsed_s = 0.0
	accumulator = 0.0
	history.clear()
	_update_telemetry()
	queue_redraw()

func get_telemetry() -> Dictionary:
	return {
		"altitude_m": flight_state.position_m.y,
		"speed_m_s": flight_state.velocity_m_s.length(),
		"vertical_speed_m_s": flight_state.velocity_m_s.y,
		"propellant_remaining_kg": flight_state.propellant_mass_kg,
		"mass_kg": flight_state.mass_kg,
		"engine_enabled": engine_enabled,
		"throttle": throttle,
		"attitude_rad": flight_state.attitude_rad,
		"elapsed_s": elapsed_s,
		"autopilot_phase": autopilot.phase if autopilot_active else "MANUAL"
	}


func start_automated_profile(target_altitude_m: float = 180.0) -> bool:
	_reset_flight()
	if vehicle_thrust_n / maxf(flight_state.mass_kg * 9.81, 0.001) < 1.05:
		return false
	if not autopilot.start(target_altitude_m, 3.0):
		return false
	autopilot_active = true
	engine_enabled = true
	launch_button.text = "ENGINE CONTROLLED BY AUTO"
	auto_button.text = "AUTO ACTIVE"
	_update_telemetry()
	return true


func _draw_flap(hinge: Vector2, angle: float, forward: bool, far_side: bool) -> void:
	var chord := 15.0 if forward else 17.0
	var span := 5.0 if far_side else 6.0
	var tint := Color("#82919D") if far_side else Color("#B6C0C8")
	draw_set_transform(hinge, angle, Vector2.ONE)
	var direction := -1.0 if forward else 1.0
	var panel := PackedVector2Array([
		Vector2(0.0, -span * 0.5),
		Vector2(direction * chord, -span * 0.5),
		Vector2(direction * (chord + 2.0), span * 0.5),
		Vector2(0.0, span * 0.5)
	])
	draw_colored_polygon(panel, tint)
	draw_polyline(PackedVector2Array([Vector2.ZERO, Vector2(direction * chord, 0.0)]), Color("#65717D"), 1.0, true)
	draw_circle(Vector2.ZERO, 1.8, Color("#D9E0E5"))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
