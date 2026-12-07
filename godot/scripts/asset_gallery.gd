extends Node3D
class_name ProceduralAssetGallery

const ASSETS := {
	"Starship V1": {"scene": preload("res://scenes/assets/starship_procedural_preview.tscn"), "property": "ship_generation", "value": 0},
	"Starship V2": {"scene": preload("res://scenes/assets/starship_procedural_preview.tscn"), "property": "ship_generation", "value": 1},
	"Starship V3": {"scene": preload("res://scenes/assets/starship_procedural_preview.tscn"), "property": "ship_generation", "value": 2},
	"Starship internal tank cutaway": {"scene": preload("res://scenes/assets/starship_internal_cutaway_procedural_preview.tscn"), "properties": {"ship_generation": 2, "internal_systems_preview": true}},
	"Super Heavy internal cutaway": {"scene": preload("res://scenes/assets/super_heavy_internal_cutaway_procedural_preview.tscn"), "properties": {"booster_generation": 4, "internal_systems_preview": true}},
	"Super Heavy V1": {"scene": preload("res://scenes/assets/super_heavy_procedural_preview.tscn"), "property": "booster_generation", "value": 2},
	"Super Heavy V2": {"scene": preload("res://scenes/assets/super_heavy_procedural_preview.tscn"), "property": "booster_generation", "value": 3},
	"Super Heavy V3": {"scene": preload("res://scenes/assets/super_heavy_procedural_preview.tscn"), "property": "booster_generation", "value": 4},
	"Raptor 2 sea-level": {"scene": preload("res://scenes/assets/raptor_engine_procedural_preview.tscn"), "property": "engine_variant", "value": 0},
	"Raptor 2 vacuum": {"scene": preload("res://scenes/assets/raptor_engine_procedural_preview.tscn"), "property": "engine_variant", "value": 1},
	"Raptor 3 sea-level": {"scene": preload("res://scenes/assets/raptor_engine_procedural_preview.tscn"), "property": "engine_variant", "value": 2},
	"Raptor 3 vacuum": {"scene": preload("res://scenes/assets/raptor_engine_procedural_preview.tscn"), "property": "engine_variant", "value": 3},
	"Mechazilla": {"scene": preload("res://scenes/assets/mechazilla_tower_procedural_preview.tscn")},
	"Pad 2 OLM": {"scene": preload("res://scenes/assets/olm_pad2_procedural_preview.tscn")},
	"Propellant farm": {"scene": preload("res://scenes/assets/propellant_farm_procedural_preview.tscn")},
	"Transporter": {"scene": preload("res://scenes/assets/transporter_procedural_preview.tscn")},
	"Recovery barge": {"scene": preload("res://scenes/assets/barge_procedural_preview.tscn")},
	"Production hangar": {"scene": preload("res://scenes/assets/hangar_procedural_preview.tscn")},
	"Satellite payload": {"scene": preload("res://scenes/assets/satellite_payload_procedural_preview.tscn")},
	"Lunar HLS": {"scene": preload("res://scenes/assets/hls_lander_procedural_preview.tscn")},
	"Inspection stand": {"scene": preload("res://scenes/assets/inspection_stand_procedural_preview.tscn")},
	"Coastal terrain": {"scene": preload("res://scenes/assets/coastal_terrain_procedural_preview.tscn")},
	"Ocean tile": {"scene": preload("res://scenes/assets/ocean_tile_procedural_preview.tscn")},
	"Engine plume": {"scene": preload("res://scenes/assets/engine_plume_procedural_preview.tscn")},
	"Re-entry plasma": {"scene": preload("res://scenes/assets/reentry_plasma_procedural_preview.tscn")},
	"TPS damage panel": {"scene": preload("res://scenes/assets/damage_panel_procedural_preview.tscn")},
	"Mission control console": {"scene": preload("res://scenes/assets/mission_control_console_procedural_preview.tscn")}
}

var preview_root: Node3D
var camera: Camera3D
var status_label: Label
var camera_target := Vector3.ZERO
var camera_distance := 100.0
var camera_yaw := 0.7
var camera_pitch := 0.32
var pointer_dragging := false

func _ready() -> void:
	_build_stage()
	_build_camera()
	_build_ui()
	_select_asset("Starship V3")

func _build_stage() -> void:
	preview_root = Node3D.new()
	preview_root.name = "PreviewRoot"
	add_child(preview_root)
	var world := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color(0.025, 0.035, 0.05)
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.62, 0.68, 0.78)
	environment.ambient_light_energy = 0.8
	world.environment = environment
	add_child(world)
	var key_light := DirectionalLight3D.new()
	key_light.rotation_degrees = Vector3(-42, -28, 0)
	key_light.light_energy = 1.5
	key_light.shadow_enabled = true
	add_child(key_light)
	var fill := DirectionalLight3D.new()
	fill.rotation_degrees = Vector3(-18, 145, 0)
	fill.light_energy = 0.55
	add_child(fill)
	var floor := MeshInstance3D.new()
	var floor_mesh := PlaneMesh.new()
	floor_mesh.size = Vector2(600, 600)
	floor.mesh = floor_mesh
	var floor_material := StandardMaterial3D.new()
	floor_material.albedo_color = Color(0.07, 0.085, 0.1)
	floor_material.roughness = 0.92
	floor.material_override = floor_material
	floor.position.y = -2.0
	add_child(floor)

func _build_camera() -> void:
	camera = Camera3D.new()
	camera.name = "GalleryCamera"
	camera.fov = 48.0
	add_child(camera)
	camera.current = true

func _build_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var panel := PanelContainer.new()
	panel.position = Vector2(18, 18)
	panel.custom_minimum_size = Vector2(220, 0)
	layer.add_child(panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 7)
	panel.add_child(column)
	var title := Label.new()
	title.text = "ASSET DESIGN GALLERY"
	title.add_theme_font_size_override("font_size", 16)
	column.add_child(title)
	var note := Label.new()
	note.text = "Procedural studies • drag to orbit"
	note.add_theme_font_size_override("font_size", 10)
	column.add_child(note)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(220, 310)
	column.add_child(scroll)
	var asset_list := VBoxContainer.new()
	asset_list.add_theme_constant_override("separation", 4)
	scroll.add_child(asset_list)
	for asset_name in ASSETS.keys():
		var button := Button.new()
		button.text = asset_name
		button.custom_minimum_size = Vector2(190, 36)
		button.pressed.connect(_select_asset.bind(asset_name))
		asset_list.add_child(button)
	status_label = Label.new()
	status_label.text = "Select an asset"
	status_label.position = Vector2(260, 18)
	status_label.add_theme_font_size_override("font_size", 12)
	layer.add_child(status_label)
	var zoom_controls := HBoxContainer.new()
	zoom_controls.position = Vector2(260, 48)
	zoom_controls.add_theme_constant_override("separation", 6)
	layer.add_child(zoom_controls)
	var zoom_out := Button.new()
	zoom_out.text = "−"
	zoom_out.custom_minimum_size = Vector2(48, 42)
	zoom_out.pressed.connect(_zoom_camera.bind(1.2))
	zoom_controls.add_child(zoom_out)
	var zoom_in := Button.new()
	zoom_in.text = "+"
	zoom_in.custom_minimum_size = Vector2(48, 42)
	zoom_in.pressed.connect(_zoom_camera.bind(0.83))
	zoom_controls.add_child(zoom_in)

func _select_asset(asset_name: String) -> void:
	for child in preview_root.get_children():
		preview_root.remove_child(child)
		child.queue_free()
	var config: Dictionary = ASSETS[asset_name]
	var packed: PackedScene = config["scene"]
	var instance := packed.instantiate() as Node3D
	if config.has("property"):
		instance.set(config["property"], config["value"])
	if config.has("properties"):
		for property_name in config["properties"]:
			instance.set(property_name, config["properties"][property_name])
	instance.name = asset_name.replace(" ", "_")
	preview_root.add_child(instance)
	var target_height := 26.0
	var distance := 105.0
	match asset_name:
		"Mechazilla":
			target_height = 70.0
			distance = 220.0
		"Super Heavy V1", "Super Heavy V2", "Super Heavy V3":
			target_height = 34.0
			distance = 125.0
		"Starship V1", "Starship V2", "Starship V3":
			target_height = 25.0
			distance = 100.0
		"Starship internal tank cutaway":
			target_height = 23.0
			distance = 90.0
		"Super Heavy internal cutaway":
			target_height = 34.0
			distance = 125.0
		"Raptor 2 sea-level", "Raptor 2 vacuum", "Raptor 3 sea-level", "Raptor 3 vacuum":
			target_height = -0.35
			distance = 4.8
		"Pad 2 OLM", "Propellant farm":
			target_height = 8.0
			distance = 125.0
		"Transporter":
			target_height = 2.0
			distance = 55.0
		"Recovery barge", "Production hangar":
			target_height = 8.0
			distance = 155.0
		"Satellite payload":
			target_height = 0.0
			distance = 20.0
		"Lunar HLS":
			target_height = 21.0
			distance = 90.0
		"Inspection stand":
			target_height = 4.0
			distance = 34.0
		"Coastal terrain", "Ocean tile":
			target_height = 0.0
			distance = 125.0
		"Engine plume":
			target_height = -8.0
			distance = 38.0
		"Re-entry plasma", "TPS damage panel":
			target_height = 0.0
			distance = 22.0
		"Mission control console":
			target_height = 1.8
			distance = 22.0
	camera_target = Vector3(0, target_height, 0)
	camera_distance = distance
	camera_yaw = 0.7
	camera_pitch = 0.32
	_update_camera()
	status_label.text = "Showing: %s  |  Drag to orbit, use + / − to zoom" % asset_name

func _update_camera() -> void:
	camera_pitch = clampf(camera_pitch, -1.15, 1.15)
	camera_distance = clampf(camera_distance, 3.5, 420.0)
	var horizontal := cos(camera_pitch) * camera_distance
	var offset := Vector3(sin(camera_yaw) * horizontal, sin(camera_pitch) * camera_distance, cos(camera_yaw) * horizontal)
	camera.position = camera_target + offset
	camera.look_at(camera_target, Vector3.UP)

func _zoom_camera(factor: float) -> void:
	camera_distance *= factor
	_update_camera()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			pointer_dragging = event.pressed
		elif event.pressed and event.button_index == MOUSE_BUTTON_WHEEL_UP:
			_zoom_camera(0.88)
		elif event.pressed and event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_zoom_camera(1.14)
	elif event is InputEventMouseMotion and pointer_dragging:
		camera_yaw -= event.relative.x * 0.006
		camera_pitch += event.relative.y * 0.006
		_update_camera()
	elif event is InputEventScreenTouch:
		pointer_dragging = event.pressed
	elif event is InputEventScreenDrag:
		camera_yaw -= event.relative.x * 0.006
		camera_pitch += event.relative.y * 0.006
		_update_camera()
	elif event is InputEventMagnifyGesture:
		camera_distance /= maxf(event.factor, 0.1)
		_update_camera()
