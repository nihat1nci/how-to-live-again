extends CharacterBody2D

const MOVE_SPEED := 150.0
const ACCELERATION := 900.0

@export var can_move: bool = true

var nearby_interactions: Array[Interactable] = []
var facing_right: bool = true
var is_moving: bool = false
var walk_frame: int = 0
var walk_timer: float = 0.0

@onready var sprite: ColorRect = $Sprite
@onready var prompt_label: Label = $PromptCanvas/PromptLabel
@onready var interaction_area: Area2D = $InteractionArea

func _ready() -> void:
	add_to_group("player")
	interaction_area.area_entered.connect(_on_area_entered)
	interaction_area.area_exited.connect(_on_area_exited)
	sprite.visible = false
	z_index = 20

func _physics_process(delta: float) -> void:
	if not can_move:
		velocity = velocity.move_toward(Vector2.ZERO, ACCELERATION * delta)
		move_and_slide()
		return
	var input_vector := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var target_velocity := input_vector * MOVE_SPEED
	velocity = velocity.move_toward(target_velocity, ACCELERATION * delta)
	move_and_slide()
	queue_redraw()
	sprite.visible = false
	if input_vector.x != 0.0:
		facing_right = input_vector.x > 0.0
	is_moving = input_vector.length_squared() > 0.01
	if is_moving:
		walk_timer += delta
		if walk_timer >= 0.16:
			walk_timer = 0.0
			walk_frame = 1 - walk_frame
	queue_redraw()

func _draw() -> void:
	var direction := 1 if facing_right else -1
	var shadow_color := Color("#080a10")
	var skin_color := Color("#c49a84")
	var hair_color := Color("#202434")
	var coat_color := Color("#7a8793")
	var dark_coat := Color("#52616d")
	var trouser_color := Color("#303846")
	var shoe_color := Color("#171923")

	draw_rect(Rect2(-10, 13, 20, 4), shadow_color)
	draw_rect(Rect2(-8, -20, 16, 6), hair_color)
	draw_rect(Rect2(-10, -16, 20, 4), hair_color)
	draw_rect(Rect2(-7, -14, 14, 10), skin_color)
	draw_rect(Rect2(-9, -4, 18, 16), coat_color)
	draw_rect(Rect2(-9, -4, 4, 16), dark_coat)
	draw_rect(Rect2(5, -4, 4, 16), dark_coat)
	draw_rect(Rect2(-8, 12, 16, 6), trouser_color)
	if is_moving:
		draw_rect(Rect2(-7 + walk_frame * 2, 18, 6, 4), shoe_color)
		draw_rect(Rect2(1 - walk_frame * 2, 18, 6, 4), shoe_color)
	else:
		draw_rect(Rect2(-8, 18, 7, 4), shoe_color)
		draw_rect(Rect2(1, 18, 7, 4), shoe_color)
	if direction > 0:
		draw_rect(Rect2(5, -9, 3, 3), Color("#b4a89e"))
	else:
		draw_rect(Rect2(-8, -9, 3, 3), Color("#b4a89e"))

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
