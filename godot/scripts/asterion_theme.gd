extends RefCounted
class_name AsterionTheme

const GRAPHITE := Color("#10151B")
const GRAPHITE_RAISED := Color("#18212A")
const GRAPHITE_HOVER := Color("#26323D")
const TITANIUM := Color("#E7EBEF")
const MUTED := Color("#AEB7C0")
const INDUSTRIAL := Color("#65717D")
const BORDER := Color("#46515B")
const SUCCESS := Color("#8DB7A0")
const WARNING := Color("#D7B978")
const ERROR := Color("#D58B8B")

static func panel_style(alpha: float = 0.98) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(GRAPHITE.r, GRAPHITE.g, GRAPHITE.b, alpha)
	style.border_color = BORDER
	style.set_border_width_all(1)
	style.set_corner_radius_all(10)
	style.set_content_margin_all(16)
	return style

static func button_style(pressed: bool = false, selected: bool = false) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = GRAPHITE_HOVER if pressed or selected else GRAPHITE_RAISED
	style.border_color = INDUSTRIAL if selected else BORDER
	style.set_border_width_all(1)
	style.set_corner_radius_all(8)
	style.set_content_margin(SIDE_LEFT, 14)
	style.set_content_margin(SIDE_RIGHT, 14)
	style.set_content_margin(SIDE_TOP, 8)
	style.set_content_margin(SIDE_BOTTOM, 8)
	return style

static func style_button(button: Button, selected: bool = false) -> void:
	button.custom_minimum_size.y = 48.0
	button.add_theme_stylebox_override("normal", button_style(false, selected))
	button.add_theme_stylebox_override("hover", button_style(true, selected))
	button.add_theme_stylebox_override("pressed", button_style(true, true))
	button.add_theme_color_override("font_color", TITANIUM)
	button.add_theme_color_override("font_hover_color", TITANIUM)
	button.add_theme_font_size_override("font_size", 14)
