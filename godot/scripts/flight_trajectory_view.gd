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
	var left := 18.0
	var right := area.x - 18.0
	var top := 18.0
	var bottom := area.y - 22.0
	draw_line(Vector2(left, bottom), Vector2(right, bottom), Color("#65717D"), 2.0)
	draw_line(Vector2(left, top), Vector2(left, bottom), Color("#65717D"), 1.0)
	for fraction in [0.25, 0.5, 0.75]:
		var y := lerpf(bottom, top, fraction)
		draw_line(Vector2(left, y), Vector2(right, y), Color("#65717D", 0.22), 1.0)
	var target := float(plan.get("target_altitude_m", 180.0))
	var points := PackedVector2Array()
	points.append(Vector2(left + 4.0, bottom - 2.0))
	points.append(Vector2(lerpf(left, right, 0.24), lerpf(bottom, top, 0.32)))
	points.append(Vector2(lerpf(left, right, 0.48), lerpf(bottom, top, 0.76)))
	points.append(Vector2(lerpf(left, right, 0.68), top + 8.0))
	points.append(Vector2(lerpf(left, right, 0.82), lerpf(top, bottom, 0.38)))
	points.append(Vector2(right - 4.0, bottom - 2.0))
	draw_polyline(points, Color("#E7EBEF"), 2.5, true)
	for point in points:
		draw_circle(point, 3.5, Color("#E7EBEF"))
	draw_string(ThemeDB.fallback_font, Vector2(left + 6.0, bottom - 8.0), "PAD", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color("#E7EBEF"))
	draw_string(ThemeDB.fallback_font, Vector2(right - 56.0, bottom - 8.0), "RECOVERY", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color("#E7EBEF"))
	draw_string(ThemeDB.fallback_font, Vector2(left + 8.0, top + 14.0), "TARGET  %.0f m" % target, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color("#E7EBEF"))
