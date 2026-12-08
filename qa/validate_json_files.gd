extends SceneTree

var failures: Array[String] = []
var checked_files := 0

func _initialize() -> void:
	_scan_json_directory("res://data")
	_scan_json_directory("res://qa")
	if failures.is_empty():
		print("JSON_VALIDATION_PASS files=%d" % checked_files)
		quit(0)
		return
	for failure in failures:
		push_error(failure)
	print("JSON_VALIDATION_FAIL files=%d errors=%d" % [checked_files, failures.size()])
	quit(1)

func _scan_json_directory(path: String) -> void:
	var directory := DirAccess.open(path)
	if directory == null:
		return
	directory.list_dir_begin()
	var entry := directory.get_next()
	while not entry.is_empty():
		if entry != "." and entry != "..":
			var child_path := path.path_join(entry)
			if directory.current_is_dir():
				_scan_json_directory(child_path)
			elif entry.to_lower().ends_with(".json"):
				checked_files += 1
				var parser := JSON.new()
				var parse_error: Error = parser.parse(FileAccess.get_file_as_string(child_path))
				if parse_error != OK:
					failures.append("%s:%d %s" % [child_path, parser.get_error_line(), parser.get_error_message()])
		entry = directory.get_next()
	directory.list_dir_end()
