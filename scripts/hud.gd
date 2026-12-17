extends CanvasLayer

signal dialogue_finished
signal choice_selected(choice_index: int)

const TYPEWRITER_SPEED := 34.0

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

func _ready() -> void:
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

func _process(delta: float) -> void:
	if not dialogue_active:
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
	phone_title.text = "INCOMING MESSAGE  /  " + sender.to_upper()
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
	GameManager.paused = not GameManager.paused
	get_tree().paused = GameManager.paused
	pause_panel.visible = GameManager.paused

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
