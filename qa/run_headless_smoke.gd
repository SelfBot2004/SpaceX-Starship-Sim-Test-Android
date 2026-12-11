extends SceneTree

var failures: Array[String] = []

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	print("QA_SMOKE_START")
	var scene_resource := load("res://scenes/main.tscn")
	_check(scene_resource is PackedScene, "Main scene loads as PackedScene")
	if scene_resource is PackedScene:
		var instance: Node = scene_resource.instantiate()
		root.add_child(instance)
		await process_frame
		_check(instance is Control, "Application root is a Control")
		_check(instance.get_node_or_null("FlightView") is Control, "Live flight visualisation is present")
		_check(instance.get_node_or_null("TelemetryPanel") is PanelContainer, "Flight telemetry panel is present")
		_check(instance.get_node_or_null("FlightControls") is PanelContainer, "Interactive flight controls are present")
		_check(instance.get_node_or_null("FlightControls/ControlsScroll") is ScrollContainer, "Touch controls are vertically scrollable on compact screens")
		_check(instance.get_node_or_null("TelemetryPanel") != null, "Compact telemetry panel is present")
		_check(Engine.get_main_loop() == self, "SceneTree is active")
		_check_civilian_roster(instance)
		instance.queue_free()
		await process_frame
		await _check_portrait_layout(scene_resource)
	var report := {
		"schema_version": 1,
		"test_suite": "android_bootstrap_smoke",
		"status": "PASS" if failures.is_empty() else "FAIL",
		"failures": failures,
		"engine_version": Engine.get_version_info().string,
		"timestamp_unix": Time.get_unix_time_from_system()
	}
	print("QA_SMOKE_REPORT=" + JSON.stringify(report))
	if failures.is_empty():
		print("QA_SMOKE_PASS")
		quit(0)
	else:
		print("QA_SMOKE_FAIL")
		quit(1)

func _check(condition: bool, description: String) -> void:
	if condition:
		print("PASS: " + description)
	else:
		failures.append(description)
		push_error("FAIL: " + description)

func _check_civilian_roster(instance: Node) -> void:
	var selector := instance.find_child("CivilianRoster", true, false) as OptionButton
	var details := instance.find_child("CivilianRosterStatus", true, false) as Label
	_check(selector != null and details != null, "Civilian roster and status appear in the flight planner")
	if selector == null or details == null:
		return
	var expected := [
		"starship", "saturn_v", "saturn", "atlas", "falcon_9", "falcon_heavy", "delta",
		"titan", "gemini", "ariane", "r7", "soyuz", "vostok", "proton", "energia",
		"long_march", "kosmos", "vulcan", "firefly_alpha", "terran", "sls", "thor",
		"mercury_redstone", "n1", "new_glenn", "new_shepard", "neutron", "electron"
	]
	var seen: Array[String] = []
	var flight_before: String = str(instance.get("simulator").selected_vehicle_variant_id)
	for index in range(1, selector.item_count):
		var entry: Dictionary = selector.get_item_metadata(index)
		var id := str(entry.get("id", ""))
		seen.append(id)
		selector.select(index)
		selector.item_selected.emit(index)
		if entry.get("status") == "planned":
			_check(details.text.contains("not flyable"), "Planned roster preview labels " + id)
		else:
			_check(id in ["starship", "saturn_v"] and details.text.contains("prototype"),
				"Prototype label avoids completed-flight claim for " + id)
	_check(seen == expected, "All 28 civilian roster entries appear in order without duplicates")
	_check(str(instance.get("simulator").selected_vehicle_variant_id) == flight_before,
		"Browsing roster does not change or activate flight model")

func _check_portrait_layout(scene_resource: PackedScene) -> void:
	var axes := Vector2i(
		int(ProjectSettings.get_setting("display/window/size/viewport_width")),
		int(ProjectSettings.get_setting("display/window/size/viewport_height"))
	)
	_check(axes == Vector2i(720, 1280), "Android project keeps 720 × 1280 logical portrait")
	_check(int(ProjectSettings.get_setting("display/window/handheld/orientation")) == 1,
		"Android project keeps portrait orientation")
	var viewport := SubViewport.new()
	viewport.size = axes
	root.add_child(viewport)
	var app: Node = scene_resource.instantiate()
	viewport.add_child(app)
	app.set_process(false)
	for screen in [Vector2i(720, 1280), Vector2i(360, 780)]:
		viewport.size = screen
		# Godot containers defer sorting, including after an actual viewport resize.
		await process_frame
		await process_frame
		await process_frame
		var telemetry := app.get_node_or_null("TelemetryPanel") as PanelContainer
		var controls := app.get_node_or_null("FlightControls") as PanelContainer
		var scroll := app.get_node_or_null("FlightControls/ControlsScroll") as ScrollContainer
		var selector := app.find_child("CivilianRoster", true, false) as OptionButton
		var suffix := " at %d × %d" % [screen.x, screen.y]
		_check(telemetry != null and controls != null and scroll != null and selector != null,
			"Portrait flight UI is built" + suffix)
		if telemetry == null or controls == null or scroll == null or selector == null:
			continue
		var portrait := Rect2(Vector2.ZERO, Vector2(screen))
		print("PORTRAIT_LAYOUT", screen, " root ", (app as Control).get_global_rect(), " HUD ", telemetry.get_global_rect(), " controls ", controls.get_global_rect(), " scroll ", scroll.get_global_rect())
		_check(portrait.encloses(telemetry.get_global_rect()) and portrait.encloses(controls.get_global_rect()),
			"HUD and controls fit inside the viewport" + suffix)
		_check(not telemetry.get_global_rect().intersects(controls.get_global_rect()),
			"HUD leaves a flight-view gap above controls" + suffix)
		var button := selector.get_global_rect()
		_check(button.size.y > 0.0 and scroll.get_global_rect().encloses(button),
			"Roster entry is in the visible touch scroll region" + suffix)
		selector.select(selector.item_count - 1)
		selector.item_selected.emit(selector.item_count - 1)
		_check((app.find_child("CivilianRosterStatus", true, false) as Label).text.contains("not flyable"),
			"Roster selection still updates status after portrait resize" + suffix)
	viewport.queue_free()
	await process_frame
