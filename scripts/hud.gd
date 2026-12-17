extends CanvasLayer

signal dialogue_finished
signal line_shown(remaining: int)
signal choice_selected(choice_index: int)

const TYPEWRITER_SPEED := 34.0
const UI := preload("res://scripts/night_ui.gd")
const AudioSettings := preload("res://scripts/audio_settings.gd")

@onready var objective_label: Label = $ObjectivePanel/ObjectiveLabel
@onready var objective_panel: Panel = $ObjectivePanel
@onready var dialogue_panel: Panel = $DialoguePanel
@onready var dialogue_label: Label = $DialoguePanel/DialogLabel
@onready var continue_label: Label = $DialoguePanel/ContinueLabel
@onready var pause_panel: Panel = $PausePanel
@onready var choice_panel: Panel = $ChoicePanel
@onready var reflection_overlay: ColorRect = $ReflectionOverlay
@onready var choice_label: Label = $ChoicePanel/ChoiceLabel
@onready var choice_one: Button = $ChoicePanel/ChoiceOne
@onready var choice_two: Button = $ChoicePanel/ChoiceTwo
@onready var phone_panel: Panel = $PhonePanel
@onready var phone_title: Label = $PhonePanel/PhoneTitle
@onready var phone_message: Label = $PhonePanel/PhoneMessage
@onready var phone_continue: Label = $PhonePanel/PhoneContinue
@onready var window_mode_button: Button = $PausePanel/WindowModeButton

var dialogue_queue: Array[String] = []
var dialogue_active: bool = false
var choice_active: bool = false
var phone_active: bool = false
var typewriter_progress: float = 0.0
var previous_focus: Control

func _ready() -> void:
	_apply_theme()
	$PausePanel/AudioButton.pressed.connect(_open_audio)
	if Engine.is_embedded_in_editor():
		window_mode_button.disabled = true
		$PausePanel/MinimizeButton.disabled = true
	dialogue_panel.visible = false
	pause_panel.visible = false
	choice_panel.visible = false
	phone_panel.visible = false
	dialogue_panel.gui_input.connect(_on_dialogue_panel_gui_input)
	phone_panel.gui_input.connect(_on_phone_panel_gui_input)
	DisplayManager.window_mode_changed.connect(_on_window_mode_changed)
	_on_window_mode_changed(DisplayManager.is_fullscreen())
	reflection_overlay.visible = GameManager.reflection_active
	GameManager.objective_changed.connect(_on_objective_changed)
	_on_objective_changed(GameManager.objective)

func _apply_theme() -> void:
	var prose := UI.font(["Segoe UI", "DejaVu Sans"], 0, 500)
	var book := UI.font(["Georgia", "Constantia", "DejaVu Serif"])
	var small := UI.font(["Consolas", "DejaVu Sans Mono"], 1)
	var blue := Color("#9bdffe")
	for panel: Panel in [objective_panel, dialogue_panel, pause_panel, choice_panel]:
		panel.add_theme_stylebox_override("panel", UI.panel(Color("#07121ef2"), UI.AMBER))
	for label: Label in [$ObjectivePanel/ObjectiveTitle, continue_label, phone_continue, phone_title, $ChoicePanel/ChoiceHint, $ReflectionOverlay/ModeLabel]:
		label.add_theme_font_override("font", small)
		label.add_theme_font_size_override("font_size", 11)
		label.add_theme_color_override("font_color", UI.MUTED)
	$ObjectivePanel/ObjectiveTitle.add_theme_color_override("font_color", UI.AMBER)
	$ReflectionOverlay/ModeLabel.add_theme_color_override("font_color", blue)
	$ReflectionOverlay/ModeLabel.add_theme_stylebox_override("normal", UI.panel(UI.INK, blue))
	var phone_box := UI.panel(Color("#0b1a29fa"), Color("#528298"))
	phone_box.set_corner_radius_all(15)
	phone_box.set_border_width_all(2)
	phone_panel.add_theme_stylebox_override("panel", phone_box)
	phone_title.add_theme_color_override("font_color", blue)
	phone_message.add_theme_font_override("font", prose)
	phone_message.add_theme_font_size_override("font_size", 15)
	objective_label.add_theme_font_override("font", prose)
	objective_label.add_theme_font_size_override("font_size", 14)
	for label: Label in [dialogue_label, choice_label, $PausePanel/PauseTitle]:
		label.add_theme_font_override("font", book)
		label.add_theme_font_size_override("font_size", 18)
	$PausePanel/PauseTitle.add_theme_color_override("font_color", UI.AMBER)
	for container: Panel in [pause_panel, choice_panel]:
		for child in container.get_children():
			if child is Button:
				UI.button(child)
				child.add_theme_font_override("font", prose)

func _process(delta: float) -> void:
	if not dialogue_active or GameManager.paused or choice_active:
		return
	if phone_active:
		typewriter_progress = minf(typewriter_progress + TYPEWRITER_SPEED * delta, float(phone_message.text.length()))
		phone_message.visible_characters = int(typewriter_progress)
		phone_continue.visible = phone_message.visible_characters >= phone_message.text.length()
		return
	typewriter_progress = minf(typewriter_progress + TYPEWRITER_SPEED * delta, float(dialogue_label.text.length()))
	dialogue_label.visible_characters = int(typewriter_progress)
	continue_label.visible = dialogue_label.visible_characters >= dialogue_label.text.length()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		toggle_pause()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("reflect") and GameManager.reflection_unlocked and not dialogue_active and not GameManager.paused:
		GameManager.reflection_active = not GameManager.reflection_active
		reflection_overlay.visible = GameManager.reflection_active
		Sound.play("echo", 0.82 if GameManager.reflection_active else 1.15)
		Sound.update_mix()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("interact") and dialogue_active and not GameManager.paused:
		if phone_active:
			_advance_phone_message()
			get_viewport().set_input_as_handled()
			return
		if choice_active:
			_select_choice(1 if choice_two.has_focus() else 0)
			get_viewport().set_input_as_handled()
			return
		_advance_dialogue_input()
		get_viewport().set_input_as_handled()

func _on_objective_changed(value: String) -> void:
	objective_label.text = value
	objective_panel.visible = value != ""

func show_dialogue(lines: Array) -> void:
	phone_active = false
	phone_panel.visible = false
	choice_active = false
	choice_panel.visible = false
	dialogue_queue.clear()
	for line in lines:
		dialogue_queue.append(str(line))
	dialogue_active = not dialogue_queue.is_empty()
	GameManager.dialogue_active = dialogue_active
	if not dialogue_active:
		dialogue_panel.visible = false
		dialogue_finished.emit()
		return
	dialogue_panel.visible = true
	dialogue_panel.scale = Vector2(0.985, 0.985)
	var entrance := create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	entrance.tween_property(dialogue_panel, "scale", Vector2.ONE, 0.16).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_show_next_line()

func _show_next_line() -> void:
	if dialogue_queue.is_empty():
		dialogue_active = false
		GameManager.dialogue_active = false
		dialogue_panel.visible = false
		dialogue_finished.emit()
		return
	dialogue_label.text = dialogue_queue.pop_front()
	line_shown.emit(dialogue_queue.size())
	dialogue_label.visible_characters = 0
	typewriter_progress = 0.0
	continue_label.visible = false

func advance_dialogue() -> void:
	_show_next_line()

func _advance_dialogue_input() -> void:
	if dialogue_label.visible_characters >= 0 and dialogue_label.visible_characters < dialogue_label.text.length():
		dialogue_label.visible_characters = -1
		typewriter_progress = float(dialogue_label.text.length())
		continue_label.visible = true
	else:
		advance_dialogue()

func show_phone_message(sender: String, message: String) -> void:
	dialogue_queue.clear()
	choice_active = false
	choice_panel.visible = false
	dialogue_active = true
	phone_active = true
	GameManager.dialogue_active = true
	dialogue_panel.visible = false
	phone_title.text = "03:17    /    " + sender.to_upper()
	phone_message.text = message
	phone_message.visible_characters = 0
	phone_continue.visible = false
	typewriter_progress = 0.0
	phone_panel.visible = true
	phone_panel.scale = Vector2(0.97, 0.97)
	var entrance := create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	entrance.tween_property(phone_panel, "scale", Vector2.ONE, 0.16).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

func _advance_phone_message() -> void:
	if phone_message.visible_characters >= 0 and phone_message.visible_characters < phone_message.text.length():
		phone_message.visible_characters = -1
		typewriter_progress = float(phone_message.text.length())
		phone_continue.visible = true
		return
	phone_active = false
	dialogue_active = false
	GameManager.dialogue_active = false
	phone_panel.visible = false

func _on_phone_panel_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed and phone_active and not GameManager.paused:
		_advance_phone_message()
		get_viewport().set_input_as_handled()

func _on_dialogue_panel_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed and dialogue_active and not phone_active and not choice_active and not GameManager.paused:
		_advance_dialogue_input()
		get_viewport().set_input_as_handled()

func show_choices(question: String, choices: Array) -> void:
	if choices.size() != 2:
		push_error("The current choice panel requires exactly two choices.")
		return
	choice_active = true
	phone_active = false
	dialogue_active = true
	GameManager.dialogue_active = true
	choice_label.text = question
	choice_one.text = choices[0]
	choice_two.text = choices[1]
	choice_panel.visible = true
	choice_one.grab_focus()

func _on_choice_one_pressed() -> void:
	_select_choice(0)

func _on_choice_two_pressed() -> void:
	_select_choice(1)

func _select_choice(choice_index: int) -> void:
	choice_active = false
	dialogue_active = false
	GameManager.dialogue_active = false
	choice_panel.visible = false
	choice_selected.emit(choice_index)

func toggle_pause() -> void:
	if not GameManager.paused:
		previous_focus = get_viewport().gui_get_focus_owner()
	GameManager.paused = not GameManager.paused
	get_tree().paused = GameManager.paused
	Sound.update_mix()
	$PauseShade.visible = GameManager.paused
	choice_panel.visible = choice_active and not GameManager.paused
	pause_panel.visible = GameManager.paused
	if GameManager.paused:
		$PausePanel/SaveButton.text = "Save"
		$PausePanel/ResumeButton.grab_focus()
	elif is_instance_valid(previous_focus) and previous_focus.is_visible_in_tree():
		previous_focus.grab_focus()

func _open_audio() -> void:
	AudioSettings.open(self, $PausePanel/AudioButton)

func _on_resume_pressed() -> void:
	toggle_pause()

func _on_window_mode_pressed() -> void:
	DisplayManager.toggle_fullscreen()

func _on_minimize_pressed() -> void:
	DisplayManager.minimize_window()

func _on_window_mode_changed(is_fullscreen: bool) -> void:
	if is_instance_valid(window_mode_button):
		window_mode_button.text = "Return to Windowed" if is_fullscreen else "Enter Fullscreen"

func _on_save_pressed() -> void:
	if SaveSystem.save_game():
		$PausePanel/SaveButton.text = "Saved"
	else:
		$PausePanel/SaveButton.text = "Save failed"

func _on_main_menu_pressed() -> void:
	get_tree().paused = false
	GameManager.paused = false
	GameManager.dialogue_active = false
	GameManager.reflection_active = false
	GameManager.change_scene("res://scenes/main_menu.tscn")
