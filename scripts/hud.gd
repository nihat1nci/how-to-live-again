extends CanvasLayer

signal dialogue_finished
signal choice_selected(choice_index: int)

const TYPEWRITER_SPEED := 34.0

@onready var objective_label: Label = $ObjectiveLabel
@onready var dialogue_panel: Panel = $DialoguePanel
@onready var dialogue_label: Label = $DialoguePanel/DialogLabel
@onready var continue_label: Label = $DialoguePanel/ContinueLabel
@onready var pause_panel: Panel = $PausePanel
@onready var choice_panel: Panel = $ChoicePanel
@onready var reflection_overlay: ColorRect = $ReflectionOverlay
@onready var choice_label: Label = $ChoicePanel/ChoiceLabel
@onready var choice_one: Button = $ChoicePanel/ChoiceOne
@onready var choice_two: Button = $ChoicePanel/ChoiceTwo

var dialogue_queue: Array[String] = []
var dialogue_active: bool = false
var choice_active: bool = false
var typewriter_progress: float = 0.0

func _ready() -> void:
	dialogue_panel.visible = false
	pause_panel.visible = false
	choice_panel.visible = false
	reflection_overlay.visible = GameManager.reflection_active
	GameManager.objective_changed.connect(_on_objective_changed)
	_on_objective_changed(GameManager.objective)

func _process(delta: float) -> void:
	if not dialogue_active:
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
		if choice_active:
			_select_choice(1 if choice_two.has_focus() else 0)
			get_viewport().set_input_as_handled()
			return
		if dialogue_label.visible_characters >= 0 and dialogue_label.visible_characters < dialogue_label.text.length():
			dialogue_label.visible_characters = -1
			typewriter_progress = float(dialogue_label.text.length())
			continue_label.visible = true
		else:
			advance_dialogue()
		get_viewport().set_input_as_handled()

func _on_objective_changed(value: String) -> void:
	objective_label.text = "CURRENT THREAD   /   " + value.to_upper() if value != "" else ""
	objective_label.visible = value != ""

func show_dialogue(lines: Array) -> void:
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

func show_choices(question: String, choices: Array) -> void:
	if choices.size() != 2:
		push_error("The current choice panel requires exactly two choices.")
		return
	choice_active = true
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
