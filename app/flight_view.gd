extends Control
## Orthographic 2D flight renderer. Planar physics stay authoritative; sprite frames
## communicate the cylindrical vehicle's axial roll without introducing 3D physics.

const WORLD_SPRITE_ATLAS: Texture2D = preload("res://assets/sprites/world_atlas.svg")
const SKY_BACKGROUND: Texture2D = preload("res://assets/sprites/sky_background.svg")
const DUAL_TOWER_ATLAS: Texture2D = preload("res://assets/sprites/starbase_dual_tower_atlas.svg")
const VehicleSpriteLayer = preload("res://app/vehicle_sprite_layer.gd")

var ship_sprite_layer: Node2D
var booster_sprite_layer: Node2D

var simulator
var camera_mode := 0 # 0 AUTO, 1 CLOSE, 2 WIDE

func set_camera_mode(mode: int) -> void:
	camera_mode = posmod(mode, 3)
	queue_redraw()

func _ready() -> void:
	ship_sprite_layer = VehicleSpriteLayer.new()
	ship_sprite_layer.name = "ShipSpriteLayer"
	ship_sprite_layer.z_index = 10
	add_child(ship_sprite_layer)
	booster_sprite_layer = VehicleSpriteLayer.new()
	booster_sprite_layer.name = "BoosterSpriteLayer"
	booster_sprite_layer.z_index = 9
	add_child(booster_sprite_layer)

func _process(_delta: float) -> void:
	queue_redraw()

func _draw() -> void:
	var w := size.x
	var h := size.y
	draw_texture_rect(SKY_BACKGROUND, Rect2(Vector2.ZERO, size), false)
	var sim_time: float = float(simulator.vehicle.simulation_time_s) if simulator != null else 0.0
	_draw_world_sprites(w, h, sim_time)
	var altitude := 0.0
	var attitude := 0.0
	var axial_roll := 0.0
	var speed := 0.0
	var downrange := 0.0
	var camera_scale := 1.0
	if simulator != null and simulator.vehicle != null:
		altitude = maxf(0.0, simulator.vehicle.position_m.y)
		attitude = simulator.vehicle.attitude_rad
		axial_roll = simulator.vehicle.axial_roll_rad
		speed = simulator.vehicle.velocity_m_s.length()
		downrange = simulator.vehicle.position_m.x
		camera_scale = lerpf(1.0, 0.62, clampf(altitude / 150000.0, 0.0, 1.0))
		match camera_mode:
			1:
				camera_scale = maxf(0.88, camera_scale * 1.22)
			2:
				camera_scale = minf(0.72, camera_scale)
	var horizon_y := h * 0.60 + clampf(altitude / 250000.0, 0.0, 1.0) * h * 0.30
	var selected_pad_x := w * 0.65
	if simulator != null and simulator.selected_launchpad_id.ends_with("pad_1"):
		selected_pad_x = w * 0.35
	var environment_shift := w * 0.5 - selected_pad_x
	_draw_environment_sprites(w, h, horizon_y, downrange, altitude, environment_shift)
	var control_dock_height := clampf(h * 0.255, 310.0, 326.0)
	var control_dock_top := h - control_dock_height - 30.0
	var craft_center_y := maxf(h * 0.35, minf(h * 0.53, control_dock_top - 90.0))
	var craft_center := Vector2(w * 0.5, craft_center_y)
	if simulator != null:
		var active_stage = simulator.stack.active_stage()
		var is_booster: bool = active_stage != null and str(active_stage.stage_id) == "super_heavy"
		var active_throttle: float = float(active_stage.throttle) if active_stage != null else 0.5
		ship_sprite_layer.configure(craft_center, attitude, axial_roll, is_booster, simulator.vehicle.powered, simulator.vehicle.propellant_kg, active_throttle, camera_scale, sim_time)
		if simulator.booster_body != null:
			var horizontal_separation := w * 0.19
			var vertical_factor := 0.0008
			var vertical_limit := h * 0.2
			if camera_mode == 2:
				horizontal_separation = w * 0.14
				vertical_factor = 0.00045
				vertical_limit = h * 0.14
			var separation := Vector2(-horizontal_separation, clampf((simulator.vehicle.position_m.y - simulator.booster_body.position_m.y) * vertical_factor, -vertical_limit, vertical_limit))
			booster_sprite_layer.configure(craft_center + separation, simulator.booster_body.attitude_rad, simulator.booster_body.axial_roll_rad, true, simulator.booster_body.powered, simulator.booster_body.propellant_kg, 0.5, camera_scale, sim_time)
		else:
			booster_sprite_layer.visible = false
		if speed > 80.0:
			_draw_motion_streaks(craft_center, speed, sim_time)
	else:
		ship_sprite_layer.visible = false
		booster_sprite_layer.visible = false
	if simulator != null and w >= 600.0:
		_draw_trajectory_map(Vector2(w - 252.0, 132.0), simulator.telemetry_history)


func _draw_world_sprites(w: float, h: float, sim_time: float) -> void:
	# Starfield and cloud layers are atlas sprites; positions scroll at different rates.
	for i in range(42):
		var x := fposmod(float(i * 173 + 29) - sim_time * (2.0 + float(i % 3)), maxf(1.0, w))
		var y := fposmod(float(i * 83 + 17), maxf(1.0, h * 0.72))
		draw_texture_rect_region(WORLD_SPRITE_ATLAS, Rect2(x, y, 7.0, 7.0), Rect2(640.0, 128.0, 128.0, 128.0))
	for i in range(4):
		var x := fposmod(float(i) * (w * 0.38) - sim_time * (3.0 + float(i)), w + 180.0) - 90.0
		var y := 55.0 + float((i * 67) % maxi(1, int(h * 0.3)))
		draw_texture_rect_region(WORLD_SPRITE_ATLAS, Rect2(x, y, 128.0, 64.0), Rect2(768.0, 0.0, 128.0, 128.0))

func _draw_environment_sprites(w: float, h: float, horizon_y: float, downrange: float, altitude: float, environment_shift: float) -> void:
	var ground_y := horizon_y
	for i in range(10):
		var gx := fposmod(float(i) * 128.0 - downrange * 0.012 + environment_shift, w + 128.0) - 64.0
		draw_texture_rect_region(WORLD_SPRITE_ATLAS, Rect2(gx, ground_y, 128.0, 128.0), Rect2(0.0, 384.0, 128.0, 128.0))
	draw_texture_rect_region(WORLD_SPRITE_ATLAS, Rect2(w * 0.56 + environment_shift, ground_y + 12.0, w * 0.5, h - ground_y), Rect2(128.0, 384.0, 128.0, 128.0))
	var scale := clampf(1.0 - altitude / 180000.0, 0.45, 1.0)
	draw_texture_rect_region(WORLD_SPRITE_ATLAS, Rect2(w * 0.08 + environment_shift, ground_y - 54.0, 86.0, 70.0), Rect2(384.0, 384.0, 128.0, 128.0))
	draw_texture_rect_region(WORLD_SPRITE_ATLAS, Rect2(w * 0.77 + environment_shift, ground_y - 58.0, 96.0, 72.0), Rect2(512.0, 256.0, 128.0, 128.0))
	_draw_dual_catch_towers(w, ground_y, scale, environment_shift)


func _draw_dual_catch_towers(w: float, ground_y: float, visual_scale: float, environment_shift: float) -> void:
	# Two distinct, independent catch installations: historic Pad 1 and updated Pad 2.
	# Each receives its own tower silhouette, launch mount and articulated chopstick pair.
	var tower_width := 112.0 * visual_scale
	var tower_height := 224.0 * visual_scale
	var pad_width := 112.0 * visual_scale
	var pad_height := 36.0 * visual_scale
	var catch_y := ground_y - 150.0 * visual_scale
	var arm_length := 94.0 * visual_scale
	var arm_height := 22.0 * visual_scale
	var left_x := w * 0.22 + environment_shift
	var right_x := w * 0.78 + environment_shift
	var left_pad_x := w * 0.35 + environment_shift
	var right_pad_x := w * 0.65 + environment_shift
	var tower_rect_left := Rect2(left_x - tower_width * 0.5, ground_y - tower_height, tower_width, tower_height)
	var tower_rect_right := Rect2(right_x - tower_width * 0.5, ground_y - tower_height, tower_width, tower_height)
	draw_texture_rect_region(DUAL_TOWER_ATLAS, tower_rect_left, Rect2(0.0, 0.0, 128.0, 256.0))
	draw_texture_rect_region(DUAL_TOWER_ATLAS, tower_rect_right, Rect2(128.0, 0.0, 128.0, 256.0))
	draw_texture_rect_region(DUAL_TOWER_ATLAS, Rect2(left_pad_x - pad_width * 0.5, ground_y - pad_height, pad_width, pad_height), Rect2(0.0, 256.0, 128.0, 256.0))
	draw_texture_rect_region(DUAL_TOWER_ATLAS, Rect2(right_pad_x - pad_width * 0.5, ground_y - pad_height, pad_width, pad_height), Rect2(128.0, 256.0, 128.0, 256.0))
	# Left tower arms point inward; right tower arms are mirrored by a 180-degree pivot.
	for arm_index in range(2):
		var vertical_offset := (float(arm_index) - 0.5) * 13.0 * visual_scale
		var left_pivot := Vector2(left_x + tower_width * 0.28, catch_y + vertical_offset)
		draw_set_transform(left_pivot, (0.06 if arm_index == 0 else -0.06), Vector2.ONE)
		draw_texture_rect_region(DUAL_TOWER_ATLAS, Rect2(0.0, -arm_height * 0.5, arm_length, arm_height), Rect2(256.0, 45.0, 128.0, 40.0))
		var right_pivot := Vector2(right_x - tower_width * 0.28, catch_y + vertical_offset)
		draw_set_transform(right_pivot, PI + (-0.06 if arm_index == 0 else 0.06), Vector2.ONE)
		draw_texture_rect_region(DUAL_TOWER_ATLAS, Rect2(0.0, -arm_height * 0.5, arm_length, arm_height), Rect2(256.0, 0.0, 128.0, 128.0))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	_draw_hud_text(Vector2(left_pad_x - 31.0, ground_y + 13.0), "PAD 1", 9, Color(0.78, 0.80, 0.82))
	_draw_hud_text(Vector2(right_pad_x - 31.0, ground_y + 13.0), "PAD 2", 9, Color(0.78, 0.80, 0.82))

func _draw_trajectory_map(origin: Vector2, history: Array[Dictionary]) -> void:
	var panel := Rect2(origin, Vector2(228.0, 128.0))
	draw_rect(panel, Color(0.025, 0.03, 0.035, 0.92))
	draw_rect(panel, Color(0.48, 0.51, 0.54, 0.85), false, 1.0)
	_draw_hud_text(origin + Vector2(10.0, 17.0), "FLIGHT PATH  /  LOCAL 2D", 10, Color(0.78, 0.80, 0.82))
	var plot := Rect2(origin + Vector2(10.0, 25.0), Vector2(208.0, 91.0))
	draw_line(plot.position + Vector2(0.0, plot.size.y), plot.position + plot.size, Color(0.45, 0.48, 0.51, 0.85), 1.0)
	draw_line(plot.position, plot.position + Vector2(0.0, plot.size.y), Color(0.45, 0.48, 0.51, 0.85), 1.0)
	if history.size() < 2:
		_draw_hud_text(plot.position + Vector2(8.0, 45.0), "AWAITING FLIGHT DATA", 9, Color(0.62, 0.64, 0.66))
		return
	var max_downrange := 1.0
	var max_altitude := 1.0
	for sample in history:
		var position: Array = sample.get("position_m", [0.0, 0.0])
		if position.size() == 2:
			max_downrange = maxf(max_downrange, absf(float(position[0])))
			max_altitude = maxf(max_altitude, float(position[1]))
	# Keep one pixel scale for both SI axes so the inset never distorts trajectory angles.
	var world_to_pixel := minf(plot.size.x / max_downrange, plot.size.y / max_altitude)
	var path := PackedVector2Array()
	# Downsample the 30-second history to keep per-frame CanvasItem work bounded on mobile.
	var sample_stride := maxi(1, ceili(float(history.size()) / 240.0))
	for sample_index in range(0, history.size(), sample_stride):
		var sample: Dictionary = history[sample_index]
		var position: Array = sample.get("position_m", [0.0, 0.0])
		if position.size() != 2:
			continue
		var px := float(position[0]) * world_to_pixel
		var py := plot.size.y - float(position[1]) * world_to_pixel
		px = clampf(px, 0.0, plot.size.x)
		py = clampf(py, 0.0, plot.size.y)
		path.append(plot.position + Vector2(px, py))
	if not history.is_empty() and (history.size() - 1) % sample_stride != 0:
		var latest: Dictionary = history[history.size() - 1]
		var latest_position: Array = latest.get("position_m", [0.0, 0.0])
		if latest_position.size() == 2:
			var latest_px := clampf(float(latest_position[0]) * world_to_pixel, 0.0, plot.size.x)
			var latest_py := clampf(plot.size.y - float(latest_position[1]) * world_to_pixel, 0.0, plot.size.y)
			path.append(plot.position + Vector2(latest_px, latest_py))
	if path.size() >= 2:
		draw_polyline(path, Color(0.84, 0.86, 0.88, 0.95), 2.0, true)
	if not path.is_empty():
		draw_circle(path[path.size() - 1], 3.0, Color(1.0, 1.0, 1.0, 1.0))

func _draw_motion_streaks(center: Vector2, speed: float, sim_time: float) -> void:
	var intensity := clampf((speed - 80.0) / 1200.0, 0.0, 1.0)
	for i in range(8):
		var phase := fposmod(sim_time * (90.0 + speed * 0.12) + float(i) * 61.0, 150.0)
		var y := center.y - 95.0 + float(i % 4) * 42.0
		var side := -1.0 if i % 2 == 0 else 1.0
		var x := center.x + side * (55.0 + phase)
		var streak := Rect2(x if side > 0.0 else x - 30.0, y, 30.0 + intensity * 24.0, 3.0)
		draw_texture_rect_region(WORLD_SPRITE_ATLAS, streak, Rect2(256.0, 384.0, 128.0, 128.0))

func _draw_hud_text(position: Vector2, value: String, font_size: int, color: Color) -> void:
	var font := ThemeDB.fallback_font
	if font != null:
		draw_string(font, position, value, HORIZONTAL_ALIGNMENT_LEFT, -1.0, font_size, color)

func _format_number(value: float) -> String:
	if absf(value) >= 1000000.0:
		return "%.2fM" % (value / 1000000.0)
	if absf(value) >= 1000.0:
		return "%.1fk" % (value / 1000.0)
	return "%.0f" % value
