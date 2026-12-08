extends SceneTree

var failures: Array[String] = []

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	print("QA_SMOKE_START")
	var scene_resource := load("res://scenes/main.tscn")
	_check(scene_resource is PackedScene, "Main menu scene loads as PackedScene")
	if scene_resource is PackedScene:
		var instance: Node = scene_resource.instantiate()
		root.add_child(instance)
		current_scene = instance
		await process_frame
		_check(instance is Control, "Application root is a Control")
		_check(instance.get_node_or_null("MenuCenter/MenuContent/AsterionEmblem") is TextureRect, "Branded Asterion emblem is present")
		_check(instance.get_node_or_null("MenuCenter/MenuContent/ProductTitle") is Label, "Product title is present")
		var start_button := instance.get_node_or_null("MenuCenter/MenuContent/StartFlight") as Button
		_check(start_button != null, "Start Flight action is present")
		if start_button != null:
			start_button.pressed.emit()
			var loading_seen := false
			for frame in range(120):
				await process_frame
				if current_scene != null and current_scene.find_child("LoadingStatus", true, false) is Label:
					loading_seen = true
				if current_scene != null and current_scene.get_node_or_null("FlightView") is Control:
					break
			var flight_root := current_scene
			_check(loading_seen, "Start Flight displays the branded asynchronous loading screen")
			_check(flight_root != null and flight_root.get_node_or_null("FlightView") is Control, "Loading screen opens the playable flight console")
			_check(flight_root != null and flight_root.get_node_or_null("TelemetryPanel") is PanelContainer, "Flight telemetry panel is present")
			_check(flight_root != null and flight_root.get_node_or_null("FlightControls") is PanelContainer, "Two-thumb flight controls are present")
			_check(flight_root != null and flight_root.get_node_or_null("FlightControls/FlightControlLayout/ThumbControls") is HBoxContainer, "Left/right thumb controls are laid out side by side")
			_check(flight_root != null and flight_root.get_node_or_null("AdvancedPanel") is PanelContainer, "Advanced flight controls are available")
		_check(Engine.get_main_loop() == self, "SceneTree is active")
	_check(load("res://qa/run_flight_campaign.gd") is Script, "Forty-flight campaign runner parses as a Godot script")
	if current_scene != null:
		current_scene.queue_free()
		await process_frame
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
