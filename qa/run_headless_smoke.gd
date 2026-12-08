extends SceneTree

var failures: Array[String] = []

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	print("QA_SMOKE_START")
	var scene_resource: PackedScene = load("res://scenes/main.tscn") as PackedScene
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
		instance.queue_free()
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
