extends "res://scripts/menu_overlay.gd"

var language := make_button("Language")
var motion := make_button("Motion")
var minimap := make_button("Minimap")
var fullscreen := make_button("Fullscreen")
var labels := {}

static func open(host: Node, button: Button) -> void:
	var dialog = new()
	dialog.name = "AudioSettings"
	dialog.present(host, button)

func _ready() -> void:
	super()
	var columns := HBoxContainer.new()
	columns.add_theme_constant_override("separation", 22)
	layout.add_child(columns)
	var audio := _column(columns, "MENU.AUDIO")
	for bus in Sound.DEFAULTS:
		_slider(audio, bus)
	columns.add_child(VSeparator.new())
	var game := _column(columns, "MENU.GAME")
	for key in ["MENU.LANGUAGE", "MENU.MOTION", "MENU.MAP"]:
		_label(game, key, 13)
		game.add_child({"MENU.LANGUAGE": language, "MENU.MOTION": motion, "MENU.MAP": minimap}[key])
	game.add_child(fullscreen)
	fullscreen.disabled = Engine.is_embedded_in_editor()
	language.pressed.connect(func(): GameManager.set_preferences(1 - GameManager.language, GameManager.still_mode))
	motion.pressed.connect(func(): GameManager.set_preferences(GameManager.language, not GameManager.still_mode))
	minimap.pressed.connect(func():
		GameManager.minimap_enabled = not GameManager.minimap_enabled
		GameManager.set_preferences(GameManager.language, GameManager.still_mode)
	)
	fullscreen.pressed.connect(DisplayManager.toggle_fullscreen)
	DisplayManager.window_mode_changed.connect(func(_value): _translate())
	layout.add_child(HSeparator.new())
	layout.add_child(done)
	GameManager.language_changed.connect(_translate)
	_translate()
	panel.find_child("Master", true, false).grab_focus()

func _column(row: HBoxContainer, key: String) -> VBoxContainer:
	var col := VBoxContainer.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.add_theme_constant_override("separation", 8)
	row.add_child(col)
	_label(col, key, 14, UI.AMBER)
	return col

func _label(parent: Control, key: String, points: int, tint := UI.PAPER) -> void:
	var label := caption("", points, tint)
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(label)
	labels[key] = label

func _translate() -> void:
	title.text = GameManager.t("MENU.SETTINGS")
	for key in labels:
		labels[key].text = GameManager.t(key)
	labels["MENU.AUDIO"].text = GameManager.t("MENU.AUDIO").to_upper()
	language.text = "‹     Türkçe     ›" if GameManager.language else "‹     English     ›"
	motion.text = GameManager.t("MENU.ON" if GameManager.still_mode else "MENU.OFF")
	minimap.text = GameManager.t("MENU.ON" if GameManager.minimap_enabled else "MENU.OFF")
	fullscreen.text = GameManager.t("MENU.WINDOW" if DisplayManager.is_fullscreen() else "MENU.FULL")
	done.text = GameManager.t("MENU.DONE")

func _slider(col: VBoxContainer, bus: String) -> void:
	var row := HBoxContainer.new()
	col.add_child(row)
	_label(row, "MENU." + bus, 15)
	var amount := caption("%d%%" % Sound.levels[bus], 14, UI.MUTED)
	amount.add_theme_font_override("font", mono)
	row.add_child(amount)
	var slider := HSlider.new()
	slider.name = bus
	slider.custom_minimum_size.y = 24
	slider.step = 1
	slider.value = Sound.levels[bus]
	slider.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	for state in ["slider", "grabber_area", "grabber_area_highlight"]:
		var bar := StyleBoxFlat.new()
		bar.bg_color = Color("#2a4053") if state == "slider" else UI.AMBER
		bar.content_margin_top = 3
		bar.content_margin_bottom = 3
		bar.set_corner_radius_all(3)
		slider.add_theme_stylebox_override(state, bar)
	slider.value_changed.connect(func(value: float) -> void:
		Sound.set_level(bus, int(value))
		amount.text = "%d%%" % int(value)
	)
	col.add_child(slider)

func _close() -> void:
	if Sound.save_levels() != OK:
		push_warning("Could not save audio settings. Changes apply to this session.")
	super()
