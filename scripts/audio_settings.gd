extends CanvasLayer

const UI := preload("res://scripts/night_ui.gd")
var opener: Button
var panel := Panel.new()
var face := UI.font(["Segoe UI", "DejaVu Sans"], 0, 500)
var readout := UI.font(["Consolas", "DejaVu Sans Mono"], 1)

static func open(host: Node, button: Button) -> void:
	var dialog = new()
	dialog.name = "AudioSettings"
	dialog.opener = button
	button.get_parent().hide()
	host.add_child(dialog)

func _ready() -> void:
	layer = 60
	process_mode = Node.PROCESS_MODE_ALWAYS
	var shade := ColorRect.new()
	shade.color = Color("#020912ba")
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(shade)
	panel.size = Vector2(476, 344)
	panel.position = (get_viewport().get_visible_rect().size - panel.size) / 2
	panel.add_theme_stylebox_override("panel", UI.panel(Color("#081420fa"), UI.AMBER))
	add_child(panel)
	var title := _label(GameManager.t("MENU.AUDIO"), Vector2(36, 21), 24, UI.font(["Georgia", "DejaVu Serif"]))
	title.add_theme_color_override("font_color", UI.AMBER)
	var y := 83
	for bus in Sound.DEFAULTS:
		_slider(bus, y)
		y += 45
	var done := Button.new()
	done.name = "Done"
	done.text = GameManager.t("MENU.DONE")
	done.position = Vector2(36, 274)
	done.size = Vector2(404, 40)
	UI.button(done)
	done.add_theme_font_override("font", face)
	done.pressed.connect(_close)
	panel.add_child(done)
	panel.get_node("Master").grab_focus()

func _label(value: String, at: Vector2, points: int, font: Font) -> Label:
	var label := Label.new()
	label.position = at
	label.text = value
	label.add_theme_font_override("font", font)
	label.add_theme_font_size_override("font_size", points)
	label.add_theme_color_override("font_color", UI.PAPER)
	panel.add_child(label)
	return label

func _slider(bus: String, y: int) -> void:
	_label(GameManager.t("MENU." + bus), Vector2(36, y - 4), 16, face)
	var amount := _label("%d%%" % Sound.levels[bus], Vector2(382, y - 2), 14, readout)
	amount.size.x = 58
	amount.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	amount.add_theme_color_override("font_color", UI.MUTED)
	var slider := HSlider.new()
	slider.name = bus
	slider.position = Vector2(145, y - 5)
	slider.size = Vector2(226, 28)
	slider.step = 1
	slider.value = Sound.levels[bus]
	slider.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	for state in ["slider", "grabber_area", "grabber_area_highlight"]:
		var bar := StyleBoxFlat.new()
		bar.bg_color = Color("#2a4053") if state == "slider" else UI.AMBER
		bar.content_margin_top = 3
		bar.content_margin_bottom = 3
		slider.add_theme_stylebox_override(state, bar)
	slider.value_changed.connect(func(value: float) -> void:
		Sound.set_level(bus, int(value))
		amount.text = "%d%%" % int(value)
	)
	panel.add_child(slider)

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("pause") or event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_close()

func _close() -> void:
	if Sound.save_levels() != OK:
		push_warning("Could not save audio settings. Changes apply to this session.")
	opener.get_parent().show()
	opener.grab_focus()
	queue_free()
