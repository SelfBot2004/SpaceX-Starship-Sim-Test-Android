extends SceneTree

const NavigationScene = preload("res://scripts/asterion_navigation.gd")
var failures: Array[String] = []


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var navigation := NavigationScene.new() as AsterionNavigation
	root.add_child(navigation)
	await process_frame
	_expect(navigation.current_page == "HANGAR", "Application should open in Hangar.")
	_expect(navigation.root.visible, "Main navigation shell should be visible outside flight.")
	_expect(navigation.nav_buttons.size() == 6, "All five non-flight destinations should be available.")

	var config := {
		"config_id": "test_vehicle",
		"display_name": "Test Vehicle",
		"dimensions_m": {"height": 50.0, "diameter": 9.0},
		"dry_mass_kg": 700000.0,
		"propellant_mass_kg": 500000.0,
		"engines": {"count": 6, "thrust_per_engine_n": 2250000.0},
		"aerodynamics": {"drag_coefficient": 0.5}
	}
	navigation.set_vehicle_data(config, {"altitude_m": 42.0, "speed_m_s": 10.0, "vertical_speed_m_s": 2.0})
	navigation.show_page("BUILD")
	_expect(navigation.current_page == "BUILD", "Build destination should open.")
	_expect(navigation.page_title.text == "Build", "Build page should have a clear title.")
	_expect(not navigation._validate_configuration(config).size() > 0, "Valid test configuration should pass structural checks.")

	navigation.show_page("MISSION")
	_expect(navigation.current_page == "MISSION", "Mission destination should open.")
	var automated_requests := [0]
	navigation.automated_flight_requested.connect(func() -> void: automated_requests[0] += 1)
	navigation._enter_flight(true)
	_expect(not navigation.root.visible, "Navigation shell should leave the screen during flight.")
	_expect(navigation.flight_exit_button.visible, "Flight return control should remain visible.")
	_expect(automated_requests[0] == 1, "Automated flight action should emit exactly once.")

	navigation._on_return_from_flight()
	_expect(navigation.current_page == "HANGAR", "Flight return should restore Hangar.")
	_expect(navigation.root.visible, "Main navigation should be restored after flight.")
	_expect(not navigation.flight_exit_button.visible, "Flight return control should hide outside flight.")

	navigation.set_mission_result({"altitude_m": 180.0, "speed_m_s": 0.2, "vertical_speed_m_s": 0.1, "fuel_kg": 400000.0, "engines": 6}, "LANDED")
	navigation.show_page("REVIEW")
	_expect(navigation.page_title.text == "Review", "Review destination should open.")
	_expect(navigation.mission_state == "LANDED", "Review should retain the reported mission state.")
	navigation.show_page("PLANNER")
	_expect(navigation.current_page == "PLANNER", "Flight Planner destination should open before launch.")
	_expect(navigation.content.get_child_count() > 0, "Flight Planner should expose mission configuration and readiness content.")
	var planned_requests := [0]
	navigation.planned_flight_requested.connect(func(_plan: Dictionary, _automated: bool) -> void: planned_requests[0] += 1)
	var plan := { "target_altitude_m": 180.0 }
	navigation._launch_planned_mission(true, plan)
	_expect(planned_requests[0] == 1, "Flight Planner launch should emit one planned-flight request.")
	navigation.show_page("MAP")
	_expect(navigation.page_title.text == "Map", "Map destination should open.")
	_expect(navigation.content.get_child_count() > 0, "Map should provide a meaningful local flight-state view.")

	navigation.queue_free()
	await process_frame
	if failures.is_empty():
		print("PASS: Asterion navigation, screen structure, vehicle validation, flight handoff and review state.")
		quit(0)
	else:
		for failure in failures:
			push_error(failure)
		quit(1)


func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
