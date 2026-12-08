extends Control
class_name FlightTrajectoryView

var plan: Dictionary = {}

func set_plan(value: Dictionary) -> void:
	plan = value.duplicate(true)
	queue_redraw()


func _draw() -> void:
	var area := size
	if area.x < 20.0 or area.y < 20.0:
		return
	var left := 26.0
	var right := area.x - 18.0
	var top := 18.0
	var bottom := area.y - 24.0
	draw_line(Vector2(left, bottom), Vector2(right, bottom), Color("#65717D"), 2.0)
	draw_line(Vector2(left, top), Vector2(left, bottom), Color("#65717D"), 1.0)
	for fraction in [0.25, 0.5, 0.75]:
		var y := lerpf(bottom, top, fraction)
		draw_line(Vector2(left, y), Vector2(right, y), Color("#65717D", 0.22), 1.0)

	var target := maxf(float(plan.get("target_altitude_m", 180.0)), 1.0)
	var raw_points: Array = plan.get("trajectory_points", [])
	var points := PackedVector2Array()
	var highest_index := 0
	var highest_altitude := -1.0
	for i in range(raw_points.size()):
		var waypoint: Dictionary = raw_points[i]
		var progress := clampf(float(waypoint.get("progress", 0.0)), 0.0, 1.0)
		var altitude := clampf(float(waypoint.get("altitude_m", 0.0)), 0.0, target)
		points.append(Vector2(lerpf(left, right, progress), lerpf(bottom, top, altitude / target)))
		if altitude > highest_altitude:
			highest_altitude = altitude
			highest_index = i

	if points.size() >= 2:
		draw_polyline(points, Color("#E7EBEF"), 2.5, true)
		for point in points:
			draw_circle(point, 3.5, Color("#E7EBEF"))
		draw_string(ThemeDB.fallback_font, Vector2(points[0].x + 5.0, bottom - 8.0), "PAD", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color("#E7EBEF"))
		draw_string(ThemeDB.fallback_font, Vector2(points[highest_index].x - 28.0, top + 12.0), "TARGET", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color("#E7EBEF"))
		draw_string(ThemeDB.fallback_font, Vector2(points[points.size() - 1].x - 64.0, bottom - 8.0), "RECOVERY", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color("#E7EBEF"))
	else:
		draw_string(ThemeDB.fallback_font, Vector2(left + 8.0, top + 18.0), "NO TRAJECTORY DATA", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color("#E7EBEF"))
	draw_string(ThemeDB.fallback_font, Vector2(left + 6.0, top + 14.0), "%.0f m TARGET" % target, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color("#AAB6C0"))
