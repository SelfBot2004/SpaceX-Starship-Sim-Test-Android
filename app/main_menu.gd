extends Control
## Offline-first branded entry screen. Gameplay is loaded only after an explicit tap.

const LOADING_SCENE := "res://scenes/loading.tscn"
const EMBLEM: Texture2D = preload("res://assets/branding/asterion_rocket_mark.svg")
const APP_VERSION := "0.2.0"

var start_button: Button
var status_label: Label
var content: VBoxContainer

func _ready() -> void:
	_build_menu()
	_layout_menu()
	Diagnostics.info("app", "Asterion main menu ready", {"app_version": APP_VERSION})

func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED and is_node_ready():
		_layout_menu()

func _build_menu() -> void:
	var center := CenterContainer.new()
	center.name = "MenuCenter"
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.offset_left = 24.0
	center.offset_top = 28.0
	center.offset_right = -24.0
	center.offset_bottom = -28.0
	add_child(center)

	content = VBoxContainer.new()
	content.name = "MenuContent"
	content.alignment = BoxContainer.ALIGNMENT_CENTER
	content.add_theme_constant_override("separation", 14)
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.custom_minimum_size = Vector2(0.0, 440.0)
	center.add_child(content)

	var emblem := TextureRect.new()
	emblem.name = "AsterionEmblem"
	emblem.texture = EMBLEM
	emblem.custom_minimum_size = Vector2(176.0, 176.0)
	emblem.expand_mode = TextureRect.EXPAND_FIT_WIDTH_PROPORTIONAL
	emblem.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	emblem.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	content.add_child(emblem)

	var title := Label.new()
	title.name = "ProductTitle"
	title.text = "ASTERION"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 34)
	title.add_theme_color_override("font_color", Color("#E7EBEF"))
	content.add_child(title)

	var subtitle := Label.new()
	subtitle.text = "LAUNCH SIMULATOR"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_size_override("font_size", 15)
	subtitle.add_theme_color_override("font_color", Color("#AEB7C0"))
	content.add_child(subtitle)

	var tagline := Label.new()
	tagline.text = "BUILD. LAUNCH. REACH ORBIT."
	tagline.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tagline.add_theme_font_size_override("font_size", 12)
	tagline.add_theme_color_override("font_color", Color("#65717D"))
	content.add_child(tagline)

	var spacer := Control.new()
	spacer.custom_minimum_size.y = 20.0
	content.add_child(spacer)

	start_button = Button.new()
	start_button.name = "StartFlight"
	start_button.text = "START FLIGHT"
	start_button.custom_minimum_size = Vector2(0.0, 58.0)
	start_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	start_button.add_theme_font_size_override("font_size", 18)
	_style_start_button(start_button)
	start_button.pressed.connect(_start_flight)
	content.add_child(start_button)

	var version := Label.new()
	version.text = "DEVELOPMENT BUILD  " + APP_VERSION
	version.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	version.add_theme_font_size_override("font_size", 10)
	version.add_theme_color_override("font_color", Color("#65717D"))
	content.add_child(version)

	status_label = Label.new()
	status_label.name = "MenuStatus"
	status_label.text = "OFFLINE FLIGHT SANDBOX"
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_label.add_theme_font_size_override("font_size", 10)
	status_label.add_theme_color_override("font_color", Color("#87919B"))
	content.add_child(status_label)

func _style_start_button(button: Button) -> void:
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color("#303941")
	normal.border_color = Color("#AEB7C0")
	normal.set_border_width_all(1)
	normal.set_corner_radius_all(10)
	normal.set_content_margin_all(12)
	var pressed := normal.duplicate() as StyleBoxFlat
	pressed.bg_color = Color("#46515B")
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", normal)
	button.add_theme_stylebox_override("pressed", pressed)
	button.add_theme_color_override("font_color", Color("#E7EBEF"))
	button.add_theme_color_override("font_hover_color", Color.WHITE)
	button.add_theme_color_override("font_pressed_color", Color.WHITE)

func _layout_menu() -> void:
	var viewport := get_viewport_rect().size
	var center := get_node_or_null("MenuCenter") as CenterContainer
	if center == null or viewport.x <= 0.0 or viewport.y <= 0.0:
		return
	center.offset_left = 24.0
	center.offset_right = -24.0
	center.offset_top = 28.0
	center.offset_bottom = -28.0
	if content != null:
		content.custom_minimum_size = Vector2(0.0, minf(500.0, viewport.y - 56.0))

func _start_flight() -> void:
	if start_button != null:
		start_button.disabled = true
		start_button.text = "LOADING FLIGHT..."
	if status_label != null:
		status_label.text = "INITIALISING SIMULATION"
	var error := get_tree().change_scene_to_file(LOADING_SCENE)
	if error != OK:
		if start_button != null:
			start_button.disabled = false
			start_button.text = "START FLIGHT"
		if status_label != null:
			status_label.text = "UNABLE TO LOAD FLIGHT — " + error_string(error)
		push_error("Unable to load Asterion flight scene: " + error_string(error))
