extends CanvasLayer

signal dialogue_finished

@onready var objective_label: Label = $ObjectiveLabel
@onready var dialogue_panel: Panel = $DialoguePanel
@onready var dialogue_label: Label = $DialoguePanel/DialogLabel
@onready var pause_panel: Panel = $PausePanel

var dialogue_queue: Array = []
var dialogue_active: bool = false

func _ready() -> void:
	dialogue_panel.visible = false
	pause_panel.visible = false
	GameManager.objective_changed.connect(_on_objective_changed)
	_on_objective_changed(GameManager.objective)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		if dialogue_active:
			advance_dialogue()
		else:
			toggle_pause()
	elif event.is_action_pressed("interact") and dialogue_active:
		advance_dialogue()

func _on_objective_changed(value: String) -> void:
	objective_label.text = "OBJECTIVE: " + value if value != "" else ""

func show_dialogue(lines: Array) -> void:
	dialogue_queue.clear()
	for line in lines:
		dialogue_queue.append(str(line))
	dialogue_active = true
	dialogue_panel.visible = true
	advance_dialogue()

func advance_dialogue() -> void:
	if dialogue_queue.is_empty():
		dialogue_active = false
		dialogue_panel.visible = false
		dialogue_finished.emit()
		return
	dialogue_label.text = dialogue_queue.pop_front()

func toggle_pause() -> void:
	GameManager.paused = not GameManager.paused
	get_tree().paused = GameManager.paused
	pause_panel.visible = GameManager.paused

func _on_resume_pressed() -> void:
	toggle_pause()

func _on_save_pressed() -> void:
	SaveSystem.save_game()

func _on_main_menu_pressed() -> void:
	get_tree().paused = false
	GameManager.paused = false
	GameManager.change_scene("res://scenes/main_menu.tscn")
