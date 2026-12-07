extends Control

const APP_VERSION := "0.1.0"
const FlightSimulator = preload("res://simulation/flight_simulator.gd")
const FlightAutopilot = preload("res://simulation/autopilot.gd")

var simulator
var throttle_control: HSlider
var pitch_control: HSlider
var telemetry_label: Label
var guidance_button: Button
var landing_button: Button
var plan_altitude_input: SpinBox
var plan_step_input: SpinBox
var plan_status_label: Label
var fixed_step_accumulator := 0.0
var autopilot_enabled := false

func _ready() -> void:
	simulator = FlightSimulator.new()
	Diagnostics.info("app", "Application bootstrap completed", {
		"app_version": APP_VERSION,
		"engine_version": Engine.get_version_info().string
	})
	_build_flight_console()

func _process(delta: float) -> void:
	fixed_step_accumulator += minf(delta, 0.1)
	while fixed_step_accumulator >= 1.0 / 60.0:
		var manual_override := autopilot_enabled and (absf(throttle_control.value - 1.0) > 0.02 or absf(pitch_control.value) > 0.02)
		simulator.set_manual_override(manual_override)
		var sample: Dictionary
		if autopilot_enabled and not manual_override:
			sample = simulator.step(1.0 / 60.0)
		else:
			sample = simulator.step(1.0 / 60.0, throttle_control.value, deg_to_rad(pitch_control.value))
		fixed_step_accumulator -= 1.0 / 60.0
		_update_telemetry(sample)

func _build_flight_console() -> void:
	var content := get_node_or_null("Center/Content") as VBoxContainer
	if content == null:
		return
	var controls := VBoxContainer.new()
	controls.name = "FlightConsole"
	controls.add_theme_constant_override("separation", 6)
	content.add_child(controls)
	var divider := HSeparator.new()
	controls.add_child(divider)
	var heading := Label.new()
	heading.text = "FLIGHT TEST CONSOLE — 2D PROTOTYPE"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	controls.add_child(heading)
	telemetry_label = Label.new()
	telemetry_label.text = "T+ 00:00 | ALT 0 m | SPEED 0 m/s | FUEL 100%"
	telemetry_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	controls.add_child(telemetry_label)
	var throttle_row := HBoxContainer.new()
	controls.add_child(throttle_row)
	var throttle_label := Label.new()
	throttle_label.text = "THROTTLE"
	throttle_row.add_child(throttle_label)
	throttle_control = HSlider.new()
	throttle_control.min_value = 0.0
	throttle_control.max_value = 1.0
	throttle_control.step = 0.01
	throttle_control.value = 1.0
	throttle_control.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	throttle_row.add_child(throttle_control)
	var pitch_row := HBoxContainer.new()
	controls.add_child(pitch_row)
	var pitch_label := Label.new()
	pitch_label.text = "PITCH"
	pitch_row.add_child(pitch_label)
	pitch_control = HSlider.new()
	pitch_control.min_value = -30.0
	pitch_control.max_value = 90.0
	pitch_control.step = 1.0
	pitch_control.value = 0.0
	pitch_control.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pitch_row.add_child(pitch_control)
	var actions := HBoxContainer.new()
	controls.add_child(actions)
	guidance_button = Button.new()
	guidance_button.text = "Enable gravity-turn autopilot"
	guidance_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	guidance_button.pressed.connect(_toggle_autopilot)
	actions.add_child(guidance_button)
	var plan_button := Button.new()
	plan_button.text = "Run flight plan"
	plan_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	plan_button.pressed.connect(_run_flight_plan)
	actions.add_child(plan_button)
	landing_button = Button.new()
	landing_button.text = "Landing assist"
	landing_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	landing_button.pressed.connect(_toggle_landing_guidance)
	actions.add_child(landing_button)
	var plan_editor := HBoxContainer.new()
	controls.add_child(plan_editor)
	var step_label := Label.new()
	step_label.text = "STEP"
	plan_editor.add_child(step_label)
	plan_step_input = SpinBox.new()
	plan_step_input.min_value = 1.0
	plan_step_input.max_value = 32.0
	plan_step_input.step = 1.0
	plan_step_input.value = 1.0
	plan_editor.add_child(plan_step_input)
	var altitude_label := Label.new()
	altitude_label.text = "TARGET ALTITUDE (m)"
	plan_editor.add_child(altitude_label)
	plan_altitude_input = SpinBox.new()
	plan_altitude_input.min_value = 0.0
	plan_altitude_input.max_value = 2000000.0
	plan_altitude_input.step = 1000.0
	plan_altitude_input.value = 1500.0
	plan_altitude_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	plan_editor.add_child(plan_altitude_input)
	var apply_plan_button := Button.new()
	apply_plan_button.text = "Apply to selected step"
	apply_plan_button.pressed.connect(_apply_plan_altitude)
	plan_editor.add_child(apply_plan_button)
	var plan_storage := HBoxContainer.new()
	controls.add_child(plan_storage)
	var save_plan_button := Button.new()
	save_plan_button.text = "Save flight plan"
	save_plan_button.pressed.connect(_save_flight_plan)
	plan_storage.add_child(save_plan_button)
	var load_plan_button := Button.new()
	load_plan_button.text = "Load flight plan"
	load_plan_button.pressed.connect(_load_flight_plan)
	plan_storage.add_child(load_plan_button)
	plan_status_label = Label.new()
	plan_status_label.text = "Default plan ready"
	controls.add_child(plan_status_label)
	var reset_button := Button.new()
	reset_button.text = "Reset flight"
	reset_button.pressed.connect(_reset_flight)
	actions.add_child(reset_button)

func _toggle_autopilot() -> void:
	autopilot_enabled = not autopilot_enabled
	if autopilot_enabled:
		simulator.autopilot.engage(FlightAutopilot.Mode.GRAVITY_TURN, 80000.0)
		guidance_button.text = "Disable autopilot"
	else:
		simulator.autopilot.disengage()
		simulator.plan_running = false
		guidance_button.text = "Enable gravity-turn autopilot"

func _run_flight_plan() -> void:
	autopilot_enabled = true
	if simulator.start_plan():
		guidance_button.text = "Autopilot / plan active"
		plan_status_label.text = "Executing: %s" % simulator.flight_plan.display_name
	else:
		guidance_button.text = "Flight plan unavailable"

func _apply_plan_altitude() -> void:
	var selected_index := int(plan_step_input.value) - 1
	if simulator.flight_plan.update_step(selected_index, {"target_altitude_m": plan_altitude_input.value}):
		plan_status_label.text = "Step %d target updated: %.0f m" % [selected_index + 1, plan_altitude_input.value]
	else:
		plan_status_label.text = "Could not update plan step"

func _save_flight_plan() -> void:
	var result: Error = simulator.flight_plan.save_to_file("user://flight_plan.json")
	plan_status_label.text = "Flight plan saved" if result == OK else "Save failed: %s" % error_string(result)

func _load_flight_plan() -> void:
	if simulator.flight_plan.load_from_file("user://flight_plan.json"):
		var selected_index := int(plan_step_input.value) - 1
		plan_altitude_input.value = float(simulator.flight_plan.steps[selected_index].get("target_altitude_m", 1500.0)) if selected_index >= 0 and selected_index < simulator.flight_plan.steps.size() else 1500.0
		plan_status_label.text = "Flight plan loaded"
	else:
		plan_status_label.text = "No valid saved flight plan found"

func _toggle_landing_guidance() -> void:
	if simulator.landing_guidance_active:
		simulator.disengage_landing_guidance()
		landing_button.text = "Landing assist"
	else:
		simulator.engage_landing_guidance()
		landing_button.text = "Disable landing assist"

func _reset_flight() -> void:
	simulator = FlightSimulator.new()
	autopilot_enabled = false
	guidance_button.text = "Enable gravity-turn autopilot"
	throttle_control.value = 1.0
	pitch_control.value = 0.0
	_update_telemetry(simulator.vehicle.telemetry())

func _update_telemetry(sample: Dictionary) -> void:
	if telemetry_label == null:
		return
	var fuel_tonnes := float(sample.get("propellant_kg", 0.0)) / 1000.0
	var aoa_degrees := rad_to_deg(float(sample.get("angle_of_attack_rad", 0.0)))
	var stage_name := str(sample.get("active_stage", "UNKNOWN"))
	telemetry_label.text = "T+ %05.1fs  |  ALT %.0f m  |  SPEED %.0f m/s  |  FUEL %.1f t  |  Q %.0f kPa  |  AOA %.0f°  |  %s" % [
		float(sample.get("time_s", 0.0)),
		float(sample.get("altitude_m", 0.0)),
		float(sample.get("speed_m_s", 0.0)),
		fuel_tonnes,
		float(sample.get("dynamic_pressure_pa", 0.0)) / 1000.0,
		aoa_degrees,
		stage_name
	]
