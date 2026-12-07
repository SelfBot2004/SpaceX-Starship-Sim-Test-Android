extends Control

const APP_VERSION := "0.1.0"

func _ready() -> void:
	Diagnostics.info("app", "Application bootstrap completed", {
		"app_version": APP_VERSION,
		"engine_version": Engine.get_version_info().string
	})
