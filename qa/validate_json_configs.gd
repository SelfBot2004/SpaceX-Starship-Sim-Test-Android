extends SceneTree

var failures: Array[String] = []

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var directory := DirAccess.open("res://qa")
	if directory == null:
		push_error("Cannot open res://qa")
		quit(1)
		return
	var files := directory.get_files()
	var json_count := 0
	for file_name in files:
		if not file_name.ends_with(".json"):
			continue
		json_count += 1
		var path := "res://qa/" + file_name
		var parser := JSON.new()
		var error := parser.parse(FileAccess.get_file_as_string(path))
		if error == OK:
			print("VALID JSON: " + path)
		else:
			var message := "%s: %s at line %d" % [path, parser.get_error_message(), parser.get_error_line()]
			failures.append(message)
			push_error(message)
	if json_count == 0:
		failures.append("No QA JSON configuration files were found")
	if failures.is_empty():
		print("QA_JSON_VALIDATION_PASS files=%d" % json_count)
		quit(0)
	else:
		print("QA_JSON_VALIDATION_FAIL failures=%d" % failures.size())
		quit(1)
