extends CharacterBody2D

const MOVE_SPEED := 150.0
const ACCELERATION := 900.0

@export var can_move: bool = true

var nearby_interactions: Array[Interactable] = []

@onready var sprite: ColorRect = $Sprite
@onready var prompt_label: Label = $PromptCanvas/PromptLabel
@onready var interaction_area: Area2D = $InteractionArea

func _ready() -> void:
	add_to_group("player")
	interaction_area.area_entered.connect(_on_area_entered)
	interaction_area.area_exited.connect(_on_area_exited)

func _physics_process(delta: float) -> void:
	if not can_move:
		velocity = velocity.move_toward(Vector2.ZERO, ACCELERATION * delta)
		move_and_slide()
		return
	var input_vector := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var target_velocity := input_vector * MOVE_SPEED
	velocity = velocity.move_toward(target_velocity, ACCELERATION * delta)
	move_and_slide()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact"):
		var nearest: Interactable = null
		var nearest_distance := INF
		for interaction in nearby_interactions:
			if is_instance_valid(interaction) and interaction.player_in_range:
				var distance := global_position.distance_squared_to(interaction.global_position)
				if distance < nearest_distance:
					nearest = interaction
					nearest_distance = distance
		if nearest:
			nearest.try_interact()

func _on_area_entered(area: Area2D) -> void:
	if area is Interactable:
		nearby_interactions.append(area)
		_update_prompt()

func _on_area_exited(area: Area2D) -> void:
	if area is Interactable:
		nearby_interactions.erase(area)
		_update_prompt()

func _update_prompt() -> void:
	for interaction in nearby_interactions:
		if is_instance_valid(interaction) and interaction.player_in_range:
			prompt_label.text = "[E] " + interaction.prompt_text
			prompt_label.visible = true
			return
	prompt_label.visible = false
