extends Control
## Two-axis touch stick: vertical pitch, horizontal axial-roll command.
signal steering_changed(value: Vector2)

var stick_value := Vector2.ZERO
var active_touch := -1
var mouse_active := false

func _ready() -> void:
	custom_minimum_size = Vector2(132.0, 132.0)
	mouse_filter = Control.MOUSE_FILTER_STOP
	queue_redraw()

func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed and active_touch == -1:
			active_touch = event.index
			_update_stick(event.position)
			accept_event()
		elif not event.pressed and event.index == active_touch:
			active_touch = -1
			_reset_stick()
			accept_event()
	elif event is InputEventScreenDrag and event.index == active_touch:
		_update_stick(event.position)
		accept_event()
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		mouse_active = event.pressed
		if mouse_active:
			_update_stick(event.position)
		else:
			_reset_stick()
		accept_event()
	elif event is InputEventMouseMotion and mouse_active:
		_update_stick(event.position)
		accept_event()

func _update_stick(pointer_position: Vector2) -> void:
	var centre := size * 0.5
	var radius := minf(size.x, size.y) * 0.34
	var offset := (pointer_position - centre) / maxf(1.0, radius)
	stick_value = offset.limit_length(1.0)
	steering_changed.emit(stick_value)
	queue_redraw()

func _reset_stick(silent: bool = false) -> void:
	stick_value = Vector2.ZERO
	if not silent:
		steering_changed.emit(stick_value)
	queue_redraw()

func _draw() -> void:
	var centre := size * 0.5
	var radius := minf(size.x, size.y) * 0.39
	draw_circle(centre, radius, Color(0.063, 0.082, 0.106, 0.92))
	draw_arc(centre, radius, 0.0, TAU, 64, Color(0.40, 0.45, 0.50, 0.95), 2.0, true)
	draw_line(centre + Vector2(-radius * 0.72, 0.0), centre + Vector2(radius * 0.72, 0.0), Color(0.40, 0.45, 0.50, 0.55), 1.0)
	draw_line(centre + Vector2(0.0, -radius * 0.72), centre + Vector2(0.0, radius * 0.72), Color(0.40, 0.45, 0.50, 0.55), 1.0)
	var knob_radius := radius * 0.31
	var knob_centre := centre + stick_value * radius * 0.66
	draw_circle(knob_centre, knob_radius, Color(0.78, 0.82, 0.86, 0.98))
	draw_arc(knob_centre, knob_radius, 0.0, TAU, 48, Color(0.96, 0.97, 0.98, 1.0), 2.0, true)
