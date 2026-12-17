extends Area2D
class_name Interactable

signal interacted

@export var prompt_text: String = "Interact"

var player_in_range: bool = false

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	input_pickable = true
	input_event.connect(_on_input_event)
	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)

func _on_body_entered(body: Node) -> void:
	if body.is_in_group("player"):
		player_in_range = true

func _on_body_exited(body: Node) -> void:
	if body.is_in_group("player"):
		player_in_range = false

func try_interact() -> void:
	if player_in_range and not GameManager.dialogue_active and not GameManager.paused:
		interacted.emit()

func _on_input_event(viewport: Viewport, event: InputEvent, _shape_index: int) -> void:
	if not event is InputEventMouseButton:
		return
	var mouse_event := event as InputEventMouseButton
	if mouse_event.button_index != MOUSE_BUTTON_LEFT or not mouse_event.pressed:
		return
	if GameManager.dialogue_active or GameManager.paused:
		return
	interacted.emit()
	viewport.set_input_as_handled()

func _on_mouse_entered() -> void:
	if not GameManager.dialogue_active and not GameManager.paused:
		Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND)

func _on_mouse_exited() -> void:
	Input.set_default_cursor_shape(Input.CURSOR_ARROW)
