extends SceneTree

var failures: Array[String] = []


func _initialize() -> void:
	call_deferred("_run_tests")


func _run_tests() -> void:
	var hud := FlightHud.new()
	root.add_child(hud)
	await process_frame

	_expect(hud.telemetry_label != null, "Compact telemetry label should be created.")
	_expect(hud.flight_status_label != null, "Flight status label should be created.")
	_expect(hud.engine_buttons.size() == 6, "Advanced panel should expose six engine controls.")
	_expect(not hud.advanced_panel.visible, "Advanced systems should be hidden by default.")
	_expect(hud.advanced_toggle_button.text == "MORE / SYSTEMS", "Advanced controls should have a clear entry point.")
	_expect(hud.throttle_slider.custom_minimum_size.y >= 48.0, "Throttle control should meet the 48 logical UI-unit touch-target baseline.")
	_expect(hud.pitch_slider.custom_minimum_size.y >= 48.0 and hud.yaw_slider.custom_minimum_size.y >= 48.0 and hud.roll_slider.custom_minimum_size.y >= 48.0, "Attitude controls should meet the 48 logical UI-unit touch-target baseline.")
	_expect(hud.mode_selector.custom_minimum_size.y >= 48.0 and hud.advanced_toggle_button.custom_minimum_size.y >= 48.0, "Primary flight buttons should meet the 48 logical UI-unit touch-target baseline.")

	var throttle_events: Array[float] = []
	hud.throttle_changed.connect(func(value: float) -> void: throttle_events.append(value))
	hud.throttle_slider.value = 0.5
	_expect(throttle_events.size() == 1 and is_equal_approx(throttle_events[0], 0.5), "Throttle slider should emit the requested throttle.")

	var mode_events: Array[String] = []
	hud.control_mode_changed.connect(func(mode: String) -> void: mode_events.append(mode))
	hud._on_mode_selected(1)
	_expect(mode_events.size() == 1 and mode_events[0] == "ASSIST", "Mode selector should emit the selected control mode.")

	hud.update_telemetry({
		"altitude_m": 125.0,
		"speed_m_s": 42.5,
		"vertical_speed_m_s": -2.5,
		"throttle": 0.65,
		"fuel_fraction": 0.82,
		"engines": 5,
		"engine_states": [true, false, true, true, true, true],
		"fuel_kg": 410000.0,
		"thrust_n": 2250000.0,
		"mass_kg": 910000.0,
		"air_density_kg_m3": 1.1,
		"gravity_m_s2": 8.5,
		"mode": "AUTOPILOT",
		"autopilot_phase": "LANDING"
	})
	_expect(hud.telemetry_label.text.contains("125 m"), "Telemetry should display the current altitude.")
	_expect(hud.telemetry_label.text.contains("42.5 m/s"), "Telemetry should display the current speed.")
	_expect(hud.advanced_telemetry_label.text.contains("2.25 MN"), "Advanced telemetry should retain detailed thrust values.")
	_expect(hud.advanced_telemetry_label.text.contains("8.50 m/s²"), "Advanced telemetry should retain environment values.")
	_expect(not hud.throttle_slider.editable, "Autopilot telemetry should lock direct pilot sliders.")
	_expect(hud.mode_selector.selected == 2, "Telemetry should synchronise the visible control mode.")
	_expect(hud.engine_buttons[1].text == "E2  OFF", "Engine controls should reflect actual engine state.")
	_expect(hud.flight_status_label.text.contains("LANDING"), "Flight status should explain the active autopilot phase.")

	_expect(hud.pause_button != null and hud.pause_button.custom_minimum_size.y >= 48.0, "Flight HUD should expose a 48-unit pause control.")
	hud.set_pause_state(true)
	_expect(hud.pause_button.text == "RESUME", "Pause control should show Resume while paused.")
	hud.set_pause_state(false)
	_expect(hud.pause_button.text == "PAUSE", "Pause control should return to Pause when resumed.")

	hud._toggle_advanced_panel()
	_expect(hud.advanced_panel.visible, "Advanced controls should open on request.")
	hud._toggle_advanced_panel()
	_expect(not hud.advanced_panel.visible, "Advanced controls should close on request.")

	hud.set_atmosphere_settings({"gravity_m_s2": 8.5, "wind_speed_m_s": 12.0})
	_expect(is_equal_approx(float(hud.atmosphere_sliders["gravity_m_s2"].value), 8.5), "Environment settings should update their controls.")
	_expect(is_equal_approx(float(hud.atmosphere_sliders["wind_speed_m_s"].value), 12.0), "Wind settings should update their controls.")

	hud.free()
	await process_frame
	if failures.is_empty():
		print("PASS: compact HUD, telemetry, mode state, advanced panel, engine state and environment controls.")
		quit(0)
	else:
		for failure in failures:
			push_error(failure)
		quit(1)


func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
