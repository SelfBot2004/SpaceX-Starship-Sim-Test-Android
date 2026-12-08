extends Node2D
## Lit 2D sprite assembly. The 2D light affects only this layer's CanvasItems.
## No 3D nodes, meshes, cameras or physics are used.

const VEHICLE_TEXTURE: Texture2D = preload("res://assets/materials/starship_roll_canvas_texture.tres")
const SURFACE_DETAIL_TEXTURE: Texture2D = preload("res://assets/materials/vehicle_surface_detail_canvas_texture.tres")
const PARTS_TEXTURE: Texture2D = preload("res://assets/materials/vehicle_parts_canvas_texture.tres")
const WORLD_TEXTURE: Texture2D = preload("res://assets/sprites/world_atlas.svg")

const FRAME_WIDTH := 80.0
const FRAME_HEIGHT := 256.0
const FRAME_COUNT := 16

var _frame := 0
var _booster := false
var _powered := false
var _propellant_kg := 0.0
var _throttle := 0.0
var _simulation_time_s := 0.0

func _ready() -> void:
	light_mask = 2
	var sunlight := DirectionalLight2D.new()
	sunlight.name = "VehicleSurfaceLight"
	sunlight.rotation = deg_to_rad(-32.0)
	sunlight.energy = 0.24
	sunlight.height = 0.85
	sunlight.color = Color(0.86, 0.92, 1.0, 1.0)
	sunlight.range_item_cull_mask = 2
	sunlight.shadow_enabled = false
	add_child(sunlight)

func configure(center: Vector2, attitude: float, axial_roll: float, is_booster: bool, powered: bool, propellant_kg: float, throttle: float, camera_scale: float, simulation_time_s: float) -> void:
	position = center
	rotation = -attitude
	scale = Vector2.ONE * camera_scale
	_frame = _roll_frame(axial_roll)
	_booster = is_booster
	_powered = powered
	_propellant_kg = propellant_kg
	_throttle = clampf(throttle, 0.0, 1.0)
	_simulation_time_s = simulation_time_s
	visible = true
	queue_redraw()

func _draw() -> void:
	var row_y := FRAME_HEIGHT if _booster else 0.0
	var source := Rect2(float(_frame) * FRAME_WIDTH, row_y, FRAME_WIDTH, FRAME_HEIGHT)
	var destination := Rect2(-23.0, -65.0, 46.0, 130.0)
	if _booster:
		destination = Rect2(-21.0, -59.0, 42.0, 118.0)
	draw_texture_rect_region(VEHICLE_TEXTURE, destination, source)
	draw_texture_rect_region(SURFACE_DETAIL_TEXTURE, destination, source)
	if _booster:
		draw_texture_rect_region(PARTS_TEXTURE, Rect2(-30.0, -24.0, 13.0, 27.0), Rect2(128.0, 64.0, 64.0, 64.0))
		draw_texture_rect_region(PARTS_TEXTURE, Rect2(17.0, -24.0, 13.0, 27.0), Rect2(192.0, 64.0, 64.0, 64.0))
	else:
		draw_texture_rect_region(PARTS_TEXTURE, Rect2(-27.0, 26.0, 12.0, 20.0), Rect2(192.0, 64.0, 64.0, 64.0))
		draw_texture_rect_region(PARTS_TEXTURE, Rect2(15.0, 26.0, 12.0, 20.0), Rect2(256.0, 64.0, 64.0, 64.0))
	for engine_index in range(3):
		var engine_x := -12.0 + float(engine_index) * 12.0
		draw_texture_rect_region(PARTS_TEXTURE, Rect2(engine_x - 4.0, 45.0, 8.0, 12.0), Rect2(320.0 + float(engine_index) * 64.0, 0.0, 64.0, 64.0))
	if _powered and _propellant_kg > 0.0:
		var pulse: float = 0.88 + 0.12 * sin(_simulation_time_s * 34.0)
		var plume_length: float = (18.0 + 34.0 * _throttle) * pulse
		draw_texture_rect_region(WORLD_TEXTURE, Rect2(-15.0, 55.0, 30.0, plume_length + 30.0), Rect2(896.0, 0.0, 128.0, 128.0))

func _roll_frame(roll_rad: float) -> int:
	var degrees := fposmod(rad_to_deg(roll_rad), 360.0)
	return clampi(floori(degrees / (360.0 / float(FRAME_COUNT))), 0, FRAME_COUNT - 1)
