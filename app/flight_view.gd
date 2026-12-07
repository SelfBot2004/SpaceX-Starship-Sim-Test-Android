extends Control
## Orthographic 2D flight renderer. Planar physics stay authoritative; sprite frames
## communicate the cylindrical vehicle's axial roll without introducing 3D physics.

const VEHICLE_SPRITE_SHEET: Texture2D = preload("res://assets/sprites/starship_roll_sheet.svg")
const WORLD_SPRITE_ATLAS: Texture2D = preload("res://assets/sprites/world_atlas.svg")
const SKY_BACKGROUND: Texture2D = preload("res://assets/sprites/sky_background.svg")
const VEHICLE_PARTS_ATLAS: Texture2D = preload("res://assets/sprites/vehicle_parts_atlas.svg")
const VEHICLE_SURFACE_DETAIL: Texture2D = preload("res://assets/sprites/vehicle_surface_detail.svg")
const SPRITE_FRAME_WIDTH := 80.0
const SPRITE_FRAME_HEIGHT := 256.0
const SPRITE_FRAME_COUNT := 16

var simulator

func _process(_delta: float) -> void:
	queue_redraw()

func _draw() -> void:
	var w := size.x
	var h := size.y
	draw_texture_rect(SKY_BACKGROUND, Rect2(Vector2.ZERO, size), false)
	var sim_time := simulator.vehicle.simulation_time_s if simulator != null else 0.0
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
	var horizon_y := h * 0.78 + clampf(altitude / 250000.0, 0.0, 1.0) * h * 0.12
	_draw_environment_sprites(w, h, horizon_y, downrange, altitude, sim_time)
	var craft_center := Vector2(w * 0.5, h * 0.53)
	if simulator != null:
		var active_stage = simulator.stack.active_stage()
		var is_booster := active_stage != null and active_stage.stage_id == "super_heavy"
		_draw_vehicle(craft_center, attitude, axial_roll, is_booster, simulator.vehicle.powered, simulator.vehicle.propellant_kg, active_stage, camera_scale)
		if simulator.booster_body != null:
			var separation := Vector2(-w * 0.19, clampf((simulator.vehicle.position_m.y - simulator.booster_body.position_m.y) * 0.0008, -h * 0.2, h * 0.2))
			_draw_booster(craft_center + separation, simulator.booster_body.attitude_rad, simulator.booster_body.axial_roll_rad, simulator.booster_body.powered, camera_scale)
		if speed > 80.0:
			_draw_motion_streaks(craft_center, speed, sim_time)
	_draw_hud_text(Vector2(24, 34), "STARBASE FLIGHT TEST  /  2D FLIGHT PLANE", 17, Color(0.72, 0.85, 0.91))
	_draw_hud_text(Vector2(24, 60), "ALT  %s   SPEED  %s   Q  %s" % [_format_number(altitude) + " m", _format_number(speed) + " m/s", _format_number(simulator.vehicle.max_q_pa) + " Pa" if simulator != null else "0 Pa"], 14, Color(0.48, 0.75, 0.77))
	_draw_hud_text(Vector2(24, 84), "PITCH  %+.1f°   AXIAL ROLL  %+.1f°" % [rad_to_deg(attitude), rad_to_deg(axial_roll)], 13, Color(0.72, 0.8, 0.84))
	if simulator != null:
		_draw_trajectory_map(Vector2(w - 252.0, 20.0), simulator.telemetry_history)
	_draw_hud_text(Vector2(24, h - 22), "2D PHYSICS  /  SPRITE-ANIMATED ROLL  /  NOT TO SCALE", 12, Color(0.5, 0.62, 0.68))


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

func _draw_environment_sprites(w: float, h: float, horizon_y: float, downrange: float, altitude: float, sim_time: float) -> void:
	var ground_y := horizon_y
	for i in range(10):
		var gx := fposmod(float(i) * 128.0 - downrange * 0.012, w + 128.0) - 64.0
		draw_texture_rect_region(WORLD_SPRITE_ATLAS, Rect2(gx, ground_y, 128.0, 128.0), Rect2(0.0, 384.0, 128.0, 128.0))
	draw_texture_rect_region(WORLD_SPRITE_ATLAS, Rect2(w * 0.56, ground_y + 12.0, w * 0.5, h - ground_y), Rect2(128.0, 384.0, 128.0, 128.0))
	var scale := clampf(1.0 - altitude / 180000.0, 0.45, 1.0)
	draw_texture_rect_region(WORLD_SPRITE_ATLAS, Rect2(w * 0.36, ground_y - 76.0 * scale, 112.0 * scale, 112.0 * scale), Rect2(0.0, 0.0, 128.0, 128.0))
	draw_texture_rect_region(WORLD_SPRITE_ATLAS, Rect2(w * 0.44, ground_y - 180.0 * scale, 54.0 * scale, 180.0 * scale), Rect2(128.0, 0.0, 128.0, 128.0))
	draw_texture_rect_region(WORLD_SPRITE_ATLAS, Rect2(w * 0.47, ground_y - 92.0 * scale, 112.0 * scale, 90.0 * scale), Rect2(384.0, 0.0, 128.0, 128.0))
	draw_texture_rect_region(WORLD_SPRITE_ATLAS, Rect2(w * 0.08, ground_y - 54.0, 86.0, 70.0), Rect2(384.0, 384.0, 128.0, 128.0))
	draw_texture_rect_region(WORLD_SPRITE_ATLAS, Rect2(w * 0.77, ground_y - 58.0, 96.0, 72.0), Rect2(512.0, 256.0, 128.0, 128.0))

func _draw_vehicle(center: Vector2, attitude: float, axial_roll: float, booster_frame: bool, powered: bool, propellant: float, active_stage, camera_scale: float) -> void:
	var frame := _roll_frame(axial_roll)
	var row_y := SPRITE_FRAME_HEIGHT if booster_frame else 0.0
	draw_set_transform(center, -attitude, Vector2.ONE * camera_scale)
	var source := Rect2(float(frame) * SPRITE_FRAME_WIDTH, row_y, SPRITE_FRAME_WIDTH, SPRITE_FRAME_HEIGHT)
	draw_texture_rect_region(VEHICLE_SPRITE_SHEET, Rect2(-23.0, -65.0, 46.0, 130.0), source)
	draw_texture_rect_region(VEHICLE_SURFACE_DETAIL, Rect2(-23.0, -65.0, 46.0, 130.0), source)
	# Modular surface hardware is layered from the shared parts atlas.
	if booster_frame:
		draw_texture_rect_region(VEHICLE_PARTS_ATLAS, Rect2(-30.0, -24.0, 13.0, 27.0), Rect2(128.0, 64.0, 64.0, 64.0))
		draw_texture_rect_region(VEHICLE_PARTS_ATLAS, Rect2(17.0, -24.0, 13.0, 27.0), Rect2(192.0, 64.0, 64.0, 64.0))
	else:
		draw_texture_rect_region(VEHICLE_PARTS_ATLAS, Rect2(-27.0, 26.0, 12.0, 20.0), Rect2(192.0, 64.0, 64.0, 64.0))
		draw_texture_rect_region(VEHICLE_PARTS_ATLAS, Rect2(15.0, 26.0, 12.0, 20.0), Rect2(256.0, 64.0, 64.0, 64.0))
	for engine_index in range(3):
		var engine_x := -12.0 + float(engine_index) * 12.0
		draw_texture_rect_region(VEHICLE_PARTS_ATLAS, Rect2(engine_x - 4.0, 45.0, 8.0, 12.0), Rect2(320.0 + float(engine_index) * 64.0, 0.0, 64.0, 64.0))
	if powered and propellant > 0.0:
		var throttle := clampf(active_stage.throttle if active_stage != null else 0.5, 0.0, 1.0)
		var pulse := 0.88 + 0.12 * sinf(simulator.vehicle.simulation_time_s * 34.0)
		var plume_length := (18.0 + 34.0 * throttle) * pulse
		var plume_source := Rect2(896.0, 0.0, 128.0, 128.0)
		draw_texture_rect_region(WORLD_SPRITE_ATLAS, Rect2(-15.0, 55.0, 30.0, plume_length + 30.0), plume_source)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _draw_booster(center: Vector2, attitude: float, axial_roll: float, powered: bool, camera_scale: float) -> void:
	var frame := _roll_frame(axial_roll)
	draw_set_transform(center, -attitude, Vector2.ONE * camera_scale)
	var source := Rect2(float(frame) * SPRITE_FRAME_WIDTH, SPRITE_FRAME_HEIGHT, SPRITE_FRAME_WIDTH, SPRITE_FRAME_HEIGHT)
	draw_texture_rect_region(VEHICLE_SPRITE_SHEET, Rect2(-21.0, -59.0, 42.0, 118.0), source)
	draw_texture_rect_region(VEHICLE_SURFACE_DETAIL, Rect2(-21.0, -59.0, 42.0, 118.0), source)
	if powered:
		draw_texture_rect_region(WORLD_SPRITE_ATLAS, Rect2(-12.0, 53.0, 24.0, 42.0), Rect2(896.0, 0.0, 128.0, 128.0))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _draw_trajectory_map(origin: Vector2, history: Array[Dictionary]) -> void:
	var panel := Rect2(origin, Vector2(228.0, 128.0))
	draw_rect(panel, Color(0.015, 0.03, 0.045, 0.86))
	draw_rect(panel, Color(0.24, 0.47, 0.53, 0.75), false, 1.0)
	_draw_hud_text(origin + Vector2(10.0, 17.0), "FLIGHT PATH  /  LOCAL 2D", 10, Color(0.65, 0.8, 0.84))
	var plot := Rect2(origin + Vector2(10.0, 25.0), Vector2(208.0, 91.0))
	draw_line(plot.position + Vector2(0.0, plot.size.y), plot.position + plot.size, Color(0.35, 0.55, 0.59, 0.75), 1.0)
	draw_line(plot.position, plot.position + Vector2(0.0, plot.size.y), Color(0.35, 0.55, 0.59, 0.75), 1.0)
	if history.size() < 2:
		_draw_hud_text(plot.position + Vector2(8.0, 45.0), "AWAITING FLIGHT DATA", 9, Color(0.48, 0.61, 0.65))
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
	for sample in history:
		var position: Array = sample.get("position_m", [0.0, 0.0])
		if position.size() != 2:
			continue
		var px := float(position[0]) * world_to_pixel
		var py := plot.size.y - float(position[1]) * world_to_pixel
		px = clampf(px, 0.0, plot.size.x)
		py = clampf(py, 0.0, plot.size.y)
		path.append(plot.position + Vector2(px, py))
	if path.size() >= 2:
		draw_polyline(path, Color(0.37, 0.88, 0.77, 0.95), 2.0, true)
	if not path.is_empty():
		draw_circle(path[path.size() - 1], 3.0, Color(0.95, 0.75, 0.35))

func _roll_frame(roll_rad: float) -> int:
	var degrees := fposmod(rad_to_deg(roll_rad), 360.0)
	return clampi(floori(degrees / (360.0 / float(SPRITE_FRAME_COUNT))), 0, SPRITE_FRAME_COUNT - 1)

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
