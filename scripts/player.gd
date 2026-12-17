extends CharacterBody2D

const MOVE_SPEED := 150.0
const ACCELERATION := 900.0

@export var can_move: bool = true

var nearby_interactions: Array[Interactable] = []
var facing_direction: Vector2 = Vector2.DOWN
var is_moving: bool = false
var walk_frame: int = 0
var walk_timer: float = 0.0
var idle_timer: float = 0.0
var idle_bob: int = 0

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
	if not can_move or GameManager.dialogue_active or GameManager.paused:
		velocity = velocity.move_toward(Vector2.ZERO, ACCELERATION * delta)
		move_and_slide()
		return
	var input_vector := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var target_velocity := input_vector * MOVE_SPEED
	velocity = velocity.move_toward(target_velocity, ACCELERATION * delta)
	move_and_slide()
	sprite.visible = false
	if input_vector != Vector2.ZERO:
		facing_direction = input_vector
	is_moving = input_vector.length_squared() > 0.01
	if is_moving:
		walk_timer += delta
		if walk_timer >= 0.12:
			walk_timer = 0.0
			walk_frame = (walk_frame + 1) % 4
	else:
		walk_timer += delta
		idle_bob = 0
	queue_redraw()

func _process(_delta: float) -> void:
	if GameManager.dialogue_active or GameManager.paused:
		prompt_label.visible = false
	elif not prompt_label.visible:
		_update_prompt()
	if prompt_label.visible:
		prompt_label.modulate.a = 0.75 + 0.25 * sin(Time.get_ticks_msec() / 220.0)
	if not is_moving:
		idle_timer += _delta
		if idle_timer >= 0.48:
			idle_timer = 0.0
			idle_bob = 1 - idle_bob
			queue_redraw()

func _draw() -> void:
	var shadow_color := Color("#080a10")
	var skin_color := Color("#c49a84")
	var hair_color := Color("#202434")
	var coat_color := Color("#7a8793")
	var dark_coat := Color("#52616d")
	var trouser_color := Color("#303846")
	var shoe_color := Color("#171923")
	var bob := -1 if is_moving and walk_frame % 2 == 1 else -idle_bob
	var head_y := -16 + bob

	draw_rect(Rect2(-10, 13, 20, 4), shadow_color)
	draw_rect(Rect2(-8, head_y - 4, 16, 6), hair_color)
	draw_rect(Rect2(-10, head_y, 20, 4), hair_color)
	draw_rect(Rect2(-7, head_y + 2, 14, 10), skin_color)
	draw_rect(Rect2(-9, head_y + 12, 18, 5), coat_color)
	draw_rect(Rect2(-10, head_y + 16, 20, 15), coat_color)
	draw_rect(Rect2(-10, head_y + 16, 4, 15), dark_coat)
	draw_rect(Rect2(6, head_y + 16, 4, 15), dark_coat)
	draw_rect(Rect2(-2, head_y + 18, 2, 9), Color("#c2b9a2"))
	draw_rect(Rect2(-8, head_y + 31, 16, 7), trouser_color)
	var left_foot := 0
	var right_foot := 0
	if is_moving:
		left_foot = [-2, 0, 2, 0][walk_frame]
		right_foot = [2, 0, -2, 0][walk_frame]
	draw_rect(Rect2(-8 + left_foot, head_y + 37, 7, 4), shoe_color)
	draw_rect(Rect2(1 + right_foot, head_y + 37, 7, 4), shoe_color)
	if facing_direction.y < -0.5:
		draw_rect(Rect2(-5, head_y + 1, 10, 6), hair_color)
	elif facing_direction.x > 0.0:
		draw_rect(Rect2(5, head_y + 5, 3, 3), Color("#e0c3a9"))
	elif facing_direction.x < 0.0:
		draw_rect(Rect2(-8, head_y + 5, 3, 3), Color("#e0c3a9"))
	else:
		draw_rect(Rect2(-5, head_y + 5, 3, 2), Color("#45404a"))
		draw_rect(Rect2(2, head_y + 5, 3, 2), Color("#45404a"))

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact") and not GameManager.dialogue_active and not GameManager.paused:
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
			get_viewport().set_input_as_handled()

func _on_area_entered(area: Area2D) -> void:
	if area is Interactable:
		nearby_interactions.append(area)
		_update_prompt()

func _on_area_exited(area: Area2D) -> void:
	if area is Interactable:
		nearby_interactions.erase(area)
		_update_prompt()

func _update_prompt() -> void:
	if GameManager.dialogue_active or GameManager.paused:
		prompt_label.visible = false
		return
	var nearest: Interactable = null
	var nearest_distance := INF
	for interaction in nearby_interactions:
		if is_instance_valid(interaction) and interaction.player_in_range:
			var distance := global_position.distance_squared_to(interaction.global_position)
			if distance < nearest_distance:
				nearest = interaction
				nearest_distance = distance
	if nearest:
		prompt_label.text = "[E] " + nearest.prompt_text
		prompt_label.visible = true
	else:
		prompt_label.visible = false
