extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var directory := DirAccess.open("res://qa")
	if directory == null:
		push_error("Unable to open QA configuration directory")
		quit(1)
		return
	var failures: Array[String] = []
	var checked := 0
	for filename in directory.get_files():
		if not filename.ends_with(".json"):
			continue
		var path := "res://qa/" + filename
		var file := FileAccess.open(path, FileAccess.READ)
		if file == null:
			failures.append("Unable to read " + path)
			continue
		var parser := JSON.new()
		var error := parser.parse(file.get_as_text())
		if error != OK:
			failures.append("%s: %s at line %d" % [path, parser.get_error_message(), parser.get_error_line()])
		else:
			checked += 1
			print("VALID JSON: " + path)
	if failures.is_empty():
		print("QA JSON CONFIGURATION VALIDATION PASSED (%d files)" % checked)
		quit(0)
		return
	for failure in failures:
		push_error(failure)
	quit(1)
