extends Control
## Lightweight offline loading scene. The flight scene is loaded asynchronously.

const FLIGHT_SCENE_PATH := "res://scenes/flight.tscn"
const EMBLEM: Texture2D = preload("res://assets/branding/asterion_rocket_mark.svg")

var progress_bar: ProgressBar
var status_label: Label
var back_button: Button
var request_started := false
var scene_transition_started := false
var elapsed_s := 0.0
const MINIMUM_DISPLAY_TIME_S := 0.35

func _ready() -> void:
	_build_loading_screen()
	var error := ResourceLoader.load_threaded_request(FLIGHT_SCENE_PATH, "PackedScene", true)
	if error != OK:
		_show_error("FLIGHT SCENE REQUEST FAILED — " + error_string(error))
		return
	request_started = true
	Diagnostics.info("app", "Flight scene loading requested", {"scene": FLIGHT_SCENE_PATH})

func _process(delta: float) -> void:
	elapsed_s += maxf(0.0, delta)
	if not request_started or scene_transition_started:
		return
	var progress: Array = []
	var status := ResourceLoader.load_threaded_get_status(FLIGHT_SCENE_PATH, progress)
	if not progress.is_empty() and progress_bar != null:
		progress_bar.value = clampf(float(progress[0]) * 100.0, 0.0, 100.0)
	if status == ResourceLoader.THREAD_LOAD_LOADED and elapsed_s < MINIMUM_DISPLAY_TIME_S:
		if progress_bar != null:
			progress_bar.value = maxf(progress_bar.value, 90.0)
		return
	match status:
		ResourceLoader.THREAD_LOAD_LOADED:
			var packed := ResourceLoader.load_threaded_get(FLIGHT_SCENE_PATH) as PackedScene
			if packed == null:
				_show_error("FLIGHT SCENE COULD NOT BE OPENED")
				return
			scene_transition_started = true
			if progress_bar != null:
				progress_bar.value = 100.0
			Diagnostics.info("app", "Flight scene loaded", {"scene": FLIGHT_SCENE_PATH})
			var error := get_tree().change_scene_to_packed(packed)
			if error != OK:
				scene_transition_started = false
				_show_error("FLIGHT START FAILED — " + error_string(error))
		ResourceLoader.THREAD_LOAD_FAILED, ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
			_show_error("FLIGHT SCENE LOAD FAILED")

func _build_loading_screen() -> void:
	var center := CenterContainer.new()
	center.name = "LoadingCenter"
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.offset_left = 24.0
	center.offset_right = -24.0
	add_child(center)
	var layout := VBoxContainer.new()
	layout.alignment = BoxContainer.ALIGNMENT_CENTER
	layout.add_theme_constant_override("separation", 14)
	center.add_child(layout)
	var emblem := TextureRect.new()
	emblem.texture = EMBLEM
	emblem.custom_minimum_size = Vector2(120.0, 120.0)
	emblem.expand_mode = TextureRect.EXPAND_FIT_WIDTH_PROPORTIONAL
	emblem.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	emblem.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	layout.add_child(emblem)
	var title := Label.new()
	title.text = "ASTERION"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 24)
	title.add_theme_color_override("font_color", Color("#E7EBEF"))
	layout.add_child(title)
	status_label = Label.new()
	status_label.name = "LoadingStatus"
	status_label.text = "INITIALISING FLIGHT SYSTEMS"
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_label.add_theme_font_size_override("font_size", 11)
	status_label.add_theme_color_override("font_color", Color("#AEB7C0"))
	layout.add_child(status_label)
	progress_bar = ProgressBar.new()
	progress_bar.name = "LoadingProgress"
	progress_bar.custom_minimum_size = Vector2(220.0, 8.0)
	progress_bar.show_percentage = false
	layout.add_child(progress_bar)
	back_button = Button.new()
	back_button.name = "ReturnToMenu"
	back_button.text = "RETURN TO MAIN MENU"
	back_button.custom_minimum_size = Vector2(220.0, 48.0)
	back_button.visible = false
	back_button.pressed.connect(_return_to_menu)
	layout.add_child(back_button)

func _show_error(message: String) -> void:
	request_started = false
	if status_label != null:
		status_label.text = message
	if progress_bar != null:
		progress_bar.value = 0.0
	if back_button != null:
		back_button.visible = true
	push_error(message)
	Diagnostics.error("app", "Flight scene loading failed", {"message": message})

func _return_to_menu() -> void:
	var error := get_tree().change_scene_to_file("res://scenes/main.tscn")
	if error != OK:
		_show_error("MAIN MENU LOAD FAILED — " + error_string(error))
