extends Control
## Lightweight 2D flight scene renderer. The simulator remains the single source of truth.

var simulator

func _process(_delta: float) -> void:
	queue_redraw()

func _draw() -> void:
	var w := size.x
	var h := size.y
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.018, 0.035, 0.065))
	for i in range(70):
		var x := fposmod(float(i * 137 + 31), maxf(1.0, w))
		var y := fposmod(float(i * 71 + 19), maxf(1.0, h * 0.72))
		draw_circle(Vector2(x, y), 1.0 if i % 4 == 0 else 1.6, Color(0.65, 0.76, 0.9, 0.45))
	var altitude := 0.0
	var attitude := 0.0
	var speed := 0.0
	if simulator != null and simulator.vehicle != null:
		altitude = maxf(0.0, simulator.vehicle.position_m.y)
		attitude = simulator.vehicle.attitude_rad
		speed = simulator.vehicle.velocity_m_s.length()
	var horizon_y := h * 0.78 + clampf(altitude / 250000.0, 0.0, 1.0) * h * 0.12
	draw_rect(Rect2(Vector2(0, horizon_y), Vector2(w, h - horizon_y)), Color(0.025, 0.065, 0.075))
	draw_line(Vector2(0, horizon_y), Vector2(w, horizon_y), Color(0.25, 0.62, 0.57), 2.0)
	for i in range(1, 12):
		var gx := float(i) * w / 12.0
		draw_line(Vector2(gx, horizon_y), Vector2(gx, h), Color(0.12, 0.25, 0.27, 0.45), 1.0)
	var craft_center := Vector2(w * 0.5, h * 0.53)
	if simulator != null:
		_draw_vehicle(craft_center, attitude, simulator.stack.active_stage(), simulator.vehicle.powered, simulator.vehicle.propellant_kg)
		if simulator.booster_body != null:
			var separation := Vector2(-w * 0.19, clampf((simulator.vehicle.position_m.y - simulator.booster_body.position_m.y) * 0.0008, -h * 0.2, h * 0.2))
			_draw_booster(craft_center + separation, simulator.booster_body.attitude_rad, simulator.booster_body.powered)
	_draw_hud_text(Vector2(24, 34), "STARBASE FLIGHT TEST  /  2D SIMULATION", 17, Color(0.72, 0.85, 0.91))
	_draw_hud_text(Vector2(24, 60), "ALT  %s   SPEED  %s   Q  %s" % [_format_number(altitude) + " m", _format_number(speed) + " m/s", _format_number(simulator.vehicle.max_q_pa) + " Pa" if simulator != null else "0 Pa"], 14, Color(0.48, 0.75, 0.77))
	_draw_hud_text(Vector2(24, h - 22), "FLIGHT VISUALISATION — NOT TO SCALE", 12, Color(0.5, 0.62, 0.68))

func _draw_vehicle(center: Vector2, attitude: float, active_stage, powered: bool, propellant: float) -> void:
	var body_height := 112.0
	var body_width := 25.0
	draw_set_transform(center, -attitude, Vector2.ONE)
	var body := PackedVector2Array([
		Vector2(-body_width * 0.5, 35), Vector2(-body_width * 0.5, -43),
		Vector2(-8, -body_height * 0.5), Vector2(8, -body_height * 0.5),
		Vector2(body_width * 0.5, -43), Vector2(body_width * 0.5, 35)
	])
	draw_colored_polygon(body, Color(0.78, 0.82, 0.84))
	draw_colored_polygon(PackedVector2Array([Vector2(-body_width * 0.5, -43), Vector2(-8, -body_height * 0.5), Vector2(8, -body_height * 0.5), Vector2(body_width * 0.5, -43)]), Color(0.92, 0.94, 0.94))
	draw_line(Vector2(0, -39), Vector2(0, 32), Color(0.28, 0.35, 0.39), 2.0)
	draw_line(Vector2(-body_width * 0.5, 28), Vector2(body_width * 0.5, 28), Color(0.35, 0.42, 0.46), 2.0)
	if active_stage != null and active_stage.stage_id == "super_heavy":
		draw_rect(Rect2(Vector2(-body_width * 0.5, 34), Vector2(body_width, 48)), Color(0.68, 0.73, 0.76))
		draw_line(Vector2(-body_width * 0.5, 40), Vector2(body_width * 0.5, 40), Color(0.24, 0.32, 0.37), 2.0)
	if powered and propellant > 0.0:
		var plume_length := 18.0 + 28.0 * clampf(active_stage.throttle if active_stage != null else 0.5, 0.0, 1.0)
		draw_colored_polygon(PackedVector2Array([Vector2(-6, 36), Vector2(6, 36), Vector2(0, 36 + plume_length)]), Color(1.0, 0.52, 0.16, 0.85))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _draw_booster(center: Vector2, attitude: float, powered: bool) -> void:
	draw_set_transform(center, -attitude, Vector2.ONE)
	draw_rect(Rect2(Vector2(-11, -43), Vector2(22, 86)), Color(0.63, 0.69, 0.72))
	draw_line(Vector2(-11, -35), Vector2(11, -35), Color(0.22, 0.31, 0.36), 2.0)
	draw_line(Vector2(-11, 32), Vector2(11, 32), Color(0.22, 0.31, 0.36), 2.0)
	if powered:
		draw_colored_polygon(PackedVector2Array([Vector2(-5, 44), Vector2(5, 44), Vector2(0, 68)]), Color(1.0, 0.48, 0.12))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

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
