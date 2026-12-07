extends Node

const LOG_DIR := "user://logs"
const LOG_FILE := "user://logs/application.jsonl"

var _session_id := ""

func _ready() -> void:
	_session_id = "%s-%s" % [Time.get_unix_time_from_system(), randi()]
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(LOG_DIR))
	info("diagnostics", "Diagnostic session started", {
		"session_id": _session_id,
		"app_name": ProjectSettings.get_setting("application/config/name", "Unknown")
	})

func info(category: String, message: String, data: Dictionary = {}) -> void:
	_write("INFO", category, message, data)

func warning(category: String, message: String, data: Dictionary = {}) -> void:
	_write("WARNING", category, message, data)

func error(category: String, message: String, data: Dictionary = {}) -> void:
	_write("ERROR", category, message, data)

func _write(level: String, category: String, message: String, data: Dictionary) -> void:
	var record := {
		"schema_version": 1,
		"timestamp_unix": Time.get_unix_time_from_system(),
		"session_id": _session_id,
		"level": level,
		"category": category,
		"message": message,
		"data": data
	}
	var file := FileAccess.open(LOG_FILE, FileAccess.READ_WRITE)
	if file == null:
		file = FileAccess.open(LOG_FILE, FileAccess.WRITE)
	if file == null:
		push_warning("Could not open diagnostic log: %s" % FileAccess.get_open_error())
		return
	file.seek_end()
	file.store_line(JSON.stringify(record))
	file.close()

func export_log_text() -> String:
	if not FileAccess.file_exists(LOG_FILE):
		return ""
	var file := FileAccess.open(LOG_FILE, FileAccess.READ)
	if file == null:
		return ""
	var contents := file.get_as_text()
	file.close()
	return contents

func get_session_id() -> String:
	return _session_id
