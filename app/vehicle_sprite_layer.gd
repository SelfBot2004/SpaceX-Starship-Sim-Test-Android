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
var _variant_id := ""
var _engine_count := 6
var _sea_level_engine_count := 0
var _vacuum_engine_count := 0
var _hot_stage_interface := ""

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

func configure(center: Vector2, attitude: float, axial_roll: float, is_booster: bool, powered: bool, propellant_kg: float, throttle: float, camera_scale: float, simulation_time_s: float, variant_id: String = "", engine_count: int = 6, hot_stage_interface: String = "", sea_level_engine_count: int = 0, vacuum_engine_count: int = 0) -> void:
	position = center
	rotation = -attitude
	scale = Vector2.ONE * camera_scale
	_frame = _roll_frame(axial_roll)
	_booster = is_booster
	_powered = powered
	_propellant_kg = propellant_kg
	_throttle = clampf(throttle, 0.0, 1.0)
	_simulation_time_s = simulation_time_s
	_variant_id = variant_id
	_engine_count = clampi(engine_count, 0, 33)
	_sea_level_engine_count = clampi(sea_level_engine_count, 0, _engine_count)
	_vacuum_engine_count = clampi(vacuum_engine_count, 0, _engine_count - _sea_level_engine_count)
	_hot_stage_interface = hot_stage_interface
	visible = true
	queue_redraw()

func _draw() -> void:
	var row_y := FRAME_HEIGHT if _booster else 0.0
	var source := Rect2(float(_frame) * FRAME_WIDTH, row_y, FRAME_WIDTH, FRAME_HEIGHT)
	var destination := Rect2(-23.0, -60.0, 46.0, 120.0)
	if _booster:
		destination = Rect2(-23.0, -83.0, 46.0, 166.0)
	draw_texture_rect_region(VEHICLE_TEXTURE, destination, source)
	draw_texture_rect_region(SURFACE_DETAIL_TEXTURE, destination, source)
	if _booster:
		var is_v3_booster := _variant_id.contains("v3")
		var fin_y := -7.0 if is_v3_booster else -22.0
		var fin_width := 17.0 if is_v3_booster else 13.0
		var fin_height := 31.0 if is_v3_booster else 27.0
		draw_texture_rect_region(PARTS_TEXTURE, Rect2(-30.0, fin_y, fin_width, fin_height), Rect2(128.0, 64.0, 64.0, 64.0))
		draw_texture_rect_region(PARTS_TEXTURE, Rect2(13.0, fin_y, fin_width, fin_height), Rect2(192.0, 64.0, 64.0, 64.0))
		if is_v3_booster:
			draw_colored_polygon(PackedVector2Array([Vector2(-5.0, -13.0), Vector2(5.0, -13.0), Vector2(3.0, 4.0), Vector2(-3.0, 4.0)]), Color(0.38, 0.42, 0.44))
	else:
		draw_texture_rect_region(PARTS_TEXTURE, Rect2(-27.0, 26.0, 12.0, 20.0), Rect2(192.0, 64.0, 64.0, 64.0))
		draw_texture_rect_region(PARTS_TEXTURE, Rect2(15.0, 26.0, 12.0, 20.0), Rect2(256.0, 64.0, 64.0, 64.0))
		var is_v3_ship := _variant_id.contains("v3")
		var flap_color := Color(0.56, 0.59, 0.59) if is_v3_ship else Color(0.46, 0.49, 0.50)
		draw_colored_polygon(PackedVector2Array([Vector2(-19.0, -40.0), Vector2(-9.0, -40.0), Vector2(-7.0, -22.0), Vector2(-17.0, -24.0)]), flap_color)
		draw_colored_polygon(PackedVector2Array([Vector2(19.0, -40.0), Vector2(9.0, -40.0), Vector2(7.0, -22.0), Vector2(17.0, -24.0)]), flap_color)
		draw_line(Vector2(-18.0, -22.0), Vector2(-12.0, -8.0), Color(0.24, 0.28, 0.30), 2.0)
		draw_line(Vector2(18.0, -22.0), Vector2(12.0, -8.0), Color(0.24, 0.28, 0.30), 2.0)
		if is_v3_ship:
			draw_circle(Vector2(-13.0, 8.0), 2.2, Color(0.18, 0.22, 0.24))
			draw_circle(Vector2(13.0, 8.0), 2.2, Color(0.18, 0.22, 0.24))
			draw_line(Vector2(-10.0, 12.0), Vector2(10.0, 12.0), Color(0.56, 0.59, 0.58), 1.0)
		else:
			draw_rect(Rect2(-7.0, 4.0, 14.0, 10.0), Color(0.27, 0.30, 0.32))
	for engine_index in range(_engine_count):
		var nozzle_position := _engine_position(engine_index)
		var is_vacuum_nozzle := not _booster and _vacuum_engine_count > 0 and engine_index >= _sea_level_engine_count
		draw_circle(nozzle_position, 1.7 if _booster else (3.0 if is_vacuum_nozzle else 2.2), Color(0.10, 0.12, 0.14) if not is_vacuum_nozzle else Color(0.18, 0.21, 0.23))
	if not _booster and _hot_stage_interface == "separate_ring":
		draw_rect(Rect2(-23.0, 51.0, 46.0, 5.0), Color(0.19, 0.22, 0.24))
		draw_line(Vector2(-22.0, 52.0), Vector2(22.0, 52.0), Color(0.57, 0.60, 0.60), 1.0)
	if _powered and _propellant_kg > 0.0:
		var pulse: float = 0.88 + 0.12 * sin(_simulation_time_s * 34.0)
		var plume_length: float = (18.0 + 34.0 * _throttle) * pulse
		draw_texture_rect_region(WORLD_TEXTURE, Rect2(-15.0, 55.0, 30.0, plume_length + 30.0), Rect2(896.0, 0.0, 128.0, 128.0))
		for engine_index in range(_engine_count):
			var nozzle_position := _engine_position(engine_index)
			var flicker := 0.82 + 0.18 * sin(_simulation_time_s * 39.0 + float(engine_index) * 1.73)
			var flame_length: float = (5.0 + 15.0 * _throttle) * flicker
			var is_vacuum_nozzle := not _booster and _vacuum_engine_count > 0 and engine_index >= _sea_level_engine_count
			var flame_width: float = 1.0 if _booster else (2.1 if is_vacuum_nozzle else 1.55)
			draw_colored_polygon(PackedVector2Array([
				nozzle_position + Vector2(-flame_width, 0.0),
				nozzle_position + Vector2(flame_width, 0.0),
				nozzle_position + Vector2(0.0, flame_length)
			]), Color(1.0, 0.48 + 0.18 * flicker, 0.12, 0.9))


func _engine_position(engine_index: int) -> Vector2:
	if _booster:
		var columns := 11
		var row: int = floori(float(engine_index) / float(columns))
		var column: int = engine_index % columns
		return Vector2(-16.0 + float(column) * 3.2, 66.0 + float(row) * 3.0)
	if _engine_count >= 6:
		var ship_positions := [
			Vector2(-10.0, 47.0), Vector2(0.0, 47.0), Vector2(10.0, 47.0),
			Vector2(-6.0, 53.0), Vector2(6.0, 53.0), Vector2(0.0, 56.0)
		]
		var ship_position: Vector2 = ship_positions[engine_index % ship_positions.size()]
		return ship_position
	return Vector2(-12.0 + float(engine_index) * 12.0, 50.0)


func _roll_frame(roll_rad: float) -> int:
	var degrees := fposmod(rad_to_deg(roll_rad), 360.0)
	return clampi(floori(degrees / (360.0 / float(FRAME_COUNT))), 0, FRAME_COUNT - 1)
