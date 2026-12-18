extends CanvasLayer

# Shared, keyboard-accessible overlay for both title and pause menus.
const UI := preload("res://scripts/night_ui.gd")
var opener: Button
var panel := PanelContainer.new()
var layout := VBoxContainer.new()
var title := Label.new()
var done: Button
var face := UI.font(["Segoe UI", "DejaVu Sans"], 0, 500)
var mono := UI.font(["Consolas", "DejaVu Sans Mono"], 1, 500)

func present(host: Node, button: Button) -> void:
	opener = button
	opener.get_parent().hide()
	host.add_child(self)

func _ready() -> void:
	layer = 60
	process_mode = Node.PROCESS_MODE_ALWAYS
	var shade := ColorRect.new()
	shade.color = Color("#020915ba")
	add_child(shade)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var center := CenterContainer.new()
	shade.add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.add_child(panel)
	var frame := UI.panel(Color("#0a1825fc"), UI.AMBER, 0)
	frame.set_border_width_all(1)
	frame.border_color = Color("#516070")
	frame.border_width_top = 2
	frame.set_corner_radius_all(8)
	frame.shadow_size = 18
	frame.content_margin_left = 26
	frame.content_margin_right = 26
	frame.content_margin_top = 17
	frame.content_margin_bottom = 18
	panel.add_theme_stylebox_override("panel", frame)
	panel.add_child(layout)
	layout.add_theme_constant_override("separation", 12)
	layout.add_child(title)
	title.add_theme_font_override("font", UI.font(["Georgia", "DejaVu Serif"]))
	title.add_theme_font_size_override("font_size", 26)
	title.add_theme_color_override("font_color", UI.AMBER)
	layout.add_child(HSeparator.new())
	done = make_button("Done")
	done.text = GameManager.t("MENU.CLOSE")
	done.pressed.connect(_close)
	get_viewport().size_changed.connect(_resize)
	_resize()

func _resize() -> void:
	panel.custom_minimum_size.x = clampf(get_viewport().get_visible_rect().size.x * 0.72, 610, 750)

func caption(value: String, points := 15, tint := UI.PAPER) -> Label:
	var label := Label.new()
	label.text = value
	label.add_theme_font_override("font", face)
	label.add_theme_font_size_override("font_size", points)
	label.add_theme_color_override("font_color", tint)
	return label

func make_button(id: String) -> Button:
	var button := Button.new()
	button.name = id
	UI.button(button)
	button.add_theme_font_override("font", face)
	button.custom_minimum_size.y = 34
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return button

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("pause") or event.is_action_pressed("ui_cancel") or event.is_action_pressed("back"):
		get_viewport().set_input_as_handled()
		_close()

func _close() -> void:
	hide()
	set_process_input(false)
	opener.get_parent().show()
	opener.grab_focus()
	queue_free()
