extends Control

const UI := preload("res://scripts/night_ui.gd")
const Rain := preload("res://scripts/rain.gd")
const ART := preload("res://assets/art/menu.png")
const AudioSettings := preload("res://scripts/audio_settings.gd")
@onready var continue_button: Button = $Options/ContinueButton

func _ready() -> void:
	Sound.enter(Sound.Place.TITLE)
	$Options/AudioButton.pressed.connect(_open_audio)
	var checkpoint := SaveSystem.available_save_path()
	continue_button.disabled = checkpoint.is_empty()
	$Options/LanguageButton.pressed.connect(func(): GameManager.set_preferences(1 - GameManager.language, GameManager.still_mode))
	$Options/MotionButton.pressed.connect(func(): GameManager.set_preferences(GameManager.language, not GameManager.still_mode))
	GameManager.language_changed.connect(_translate)
	_translate()
	var rain := Rain.new()
	rain.extent = size
	rain.on_title = true
	add_child(rain)
	var title := PackedStringArray(["Georgia", "Constantia", "DejaVu Serif"])
	_label("HOW TO LIVE", Vector2(75, 122), UI.font(title, 4), 41, UI.PAPER)
	_label("AGAIN", Vector2(71, 159), UI.font(title, 7), 81, UI.AMBER)
	var mono := UI.font(["Consolas", "DejaVu Sans Mono"], 2)
	_label("03:17", Vector2(99, 91), mono, 13, UI.MUTED)
	_label("v" + str(ProjectSettings.get_setting("application/config/version")), Vector2(76, 492), mono, 10, UI.MUTED)
	var face := UI.font(["Segoe UI", "DejaVu Sans"], 1, 500)
	for option: Button in $Options.get_children():
		option.alignment = HORIZONTAL_ALIGNMENT_LEFT
		option.custom_minimum_size.y = 35
		option.mouse_default_cursor_shape = Control.CURSOR_ARROW if option.disabled else Control.CURSOR_POINTING_HAND
		option.add_theme_font_override("font", face)
		option.add_theme_font_size_override("font_size", 19)
		option.add_theme_color_override("font_color", UI.PAPER)
		option.add_theme_color_override("font_disabled_color", Color("#758698"))
		for state in ["hover", "focus", "pressed", "hover_pressed"]:
			option.add_theme_color_override("font_" + state + "_color", UI.AMBER)
		for state in ["normal", "focus", "hover", "pressed", "disabled", "hover_pressed"]:
			option.add_theme_stylebox_override(state, StyleBoxEmpty.new())
		if not option.disabled:
			option.mouse_entered.connect(option.grab_focus)
			option.focus_entered.connect(queue_redraw)
	$Options.sort_children.connect(queue_redraw)
	if continue_button.disabled:
		$Options/NewGameButton.grab_focus()
	else:
		continue_button.grab_focus()

func _translate() -> void:
	$Options/NewGameButton.text = GameManager.t("MENU.NEW")
	continue_button.text = GameManager.t("MENU.BACKUP" if SaveSystem.available_save_path().ends_with(".bak") else "MENU.CONTINUE")
	$Options/AudioButton.text = GameManager.t("MENU.AUDIO")
	$Options/LanguageButton.text = GameManager.t("MENU.LANG")
	$Options/MotionButton.text = GameManager.t("MENU.TEXT" if GameManager.still_mode else "MENU.STILL")
	$Options/QuitButton.text = GameManager.t("MENU.QUIT")

func _label(value: String, point: Vector2, face: Font, font_size: int, tint: Color) -> void:
	var label := Label.new()
	label.text = value
	label.position = point
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_override("font", face)
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", tint)
	label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.55))
	label.add_theme_constant_override("shadow_offset_y", 2)
	add_child(label)

func _draw() -> void:
	draw_texture_rect(ART, Rect2(Vector2.ZERO, size), false)
	draw_line(Vector2(78, 99), Vector2(90, 99), UI.MUTED)
	draw_line(Vector2(157, 99), Vector2(220, 99), Color(UI.MUTED, 0.56))
	for option: Button in $Options.get_children():
		if option.has_focus():
			var p := Vector2(84, option.global_position.y + option.size.y * 0.5)
			var diamond := PackedVector2Array([p + Vector2.UP * 5, p + Vector2.RIGHT * 5, p + Vector2.DOWN * 5, p + Vector2.LEFT * 5])
			draw_colored_polygon(diamond, UI.AMBER)
			draw_line(p + Vector2.LEFT * 10, p + Vector2.LEFT * 33, Color(UI.AMBER, 0.55))

func _open_audio() -> void:
	AudioSettings.open(self, $Options/AudioButton)

func _on_new_game_pressed() -> void:
	GameManager.reset_milestone_state()
	GameManager.change_scene("res://scenes/apartment.tscn")

func _on_continue_pressed() -> void:
	if SaveSystem.load_game():
		GameManager.change_scene(GameManager.current_scene_path)

func _on_quit_pressed() -> void:
	get_tree().quit()
