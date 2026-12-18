extends RefCounted

const PAPER := Color("#e3edf1")
const AMBER := Color("#efbd80")
const MUTED := Color("#93aaba")
const INK := Color("#081420")

static func font(names: PackedStringArray, tracking := 0, weight := 400) -> Font:
	var base := SystemFont.new()
	base.font_names = names
	base.font_weight = weight
	var face := FontVariation.new()
	face.base_font = base
	face.spacing_glyph = tracking
	return face

static func panel(color: Color, edge: Color, width := 2) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = color
	box.border_color = edge
	box.border_width_left = width
	box.set_corner_radius_all(2)
	box.shadow_color = Color(0, 0.02, 0.05, 0.32)
	box.shadow_size = 7
	return box

static func button(control: Button) -> void:
	control.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	control.add_theme_font_size_override("font_size", 15)
	control.add_theme_color_override("font_color", PAPER)
	control.add_theme_color_override("font_hover_color", AMBER)
	control.add_theme_color_override("font_focus_color", AMBER)
	control.add_theme_stylebox_override("normal", panel(Color("#172937"), Color("#385064")))
	for state in ["hover", "pressed", "focus"]:
		control.add_theme_stylebox_override(state, panel(Color("#253a49"), AMBER))
	control.mouse_entered.connect(func():
		if not control.disabled and control.focus_mode != Control.FOCUS_NONE:
			control.grab_focus()
	)
