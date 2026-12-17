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
var interaction_pose_timer: float = 0.0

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
	interaction_pose_timer = maxf(0.0, interaction_pose_timer - _delta)
	if interaction_pose_timer > 0.0:
		queue_redraw()
	if not can_move or GameManager.dialogue_active or GameManager.paused:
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
	var skin_color := Color("#caa18b")
	var hair_color := Color("#211e29")
	var coat_color := Color("#39485b")
	var coat_light := Color("#687789")
	var dark_coat := Color("#202b3b")
	var trouser_color := Color("#28303e")
	var shoe_color := Color("#171a23")
	var scarf_color := Color("#79464d")
	var bob := -1 if is_moving and walk_frame % 2 == 1 else -idle_bob
	var head_y := -20 + bob
	var gesture := interaction_pose_timer > 0.0

	var left_foot := 0
	var right_foot := 0
	var left_arm := 0
	var right_arm := 0
	if is_moving:
		left_foot = [-2, 0, 2, 0][walk_frame]
		right_foot = [2, 0, -2, 0][walk_frame]
		left_arm = [2, 0, -2, 0][walk_frame]
		right_arm = [-2, 0, 2, 0][walk_frame]

	var shadow_width := 28 if is_moving and walk_frame % 2 == 0 else 24
	draw_rect(Rect2(-shadow_width / 2.0, 29, shadow_width, 5), Color("#05070c", 0.58))
	draw_rect(Rect2(-8, 28, 16, 2), Color("#141a24", 0.28))
	draw_rect(Rect2(-10 + left_foot, head_y + 36, 9, 16), Color("#111721"))
	draw_rect(Rect2(1 + right_foot, head_y + 36, 9, 16), Color("#111721"))
	draw_rect(Rect2(-9 + left_foot, head_y + 37, 7, 14), trouser_color)
	draw_rect(Rect2(2 + right_foot, head_y + 37, 7, 14), trouser_color)
	draw_rect(Rect2(-8 + left_foot, head_y + 38, 2, 9), Color("#435064"))
	draw_rect(Rect2(3 + right_foot, head_y + 38, 2, 9), Color("#435064"))
	draw_rect(Rect2(-9 + left_foot, head_y + 49, 9, 5), shoe_color)
	draw_rect(Rect2(1 + right_foot, head_y + 49, 9, 5), shoe_color)
	draw_rect(Rect2(-8 + left_foot, head_y + 49, 5, 1), Color("#777b82"))
	draw_rect(Rect2(2 + right_foot, head_y + 49, 5, 1), Color("#777b82"))

	draw_rect(Rect2(-13, head_y - 4, 26, 19), Color("#0c1019"))
	draw_rect(Rect2(-11, head_y - 7, 22, 5), Color("#0c1019"))
	draw_rect(Rect2(-9, head_y - 9, 17, 4), hair_color)
	draw_rect(Rect2(-12, head_y - 5, 24, 6), hair_color)
	draw_rect(Rect2(-10, head_y - 1, 20, 12), skin_color)
	draw_rect(Rect2(-8, head_y + 1, 15, 8), Color("#dfb79e"))
	draw_rect(Rect2(-11, head_y - 3, 5, 11), hair_color)
	draw_rect(Rect2(7, head_y - 2, 4, 9), hair_color)
	draw_rect(Rect2(-8, head_y - 7, 11, 2), Color("#514653"))
	draw_rect(Rect2(-7, head_y + 9, 15, 3), Color("#976b68"))
	draw_rect(Rect2(-7, head_y + 12, 14, 5), scarf_color)
	draw_rect(Rect2(-4, head_y + 13, 9, 3), Color("#aa6460"))
	draw_rect(Rect2(2, head_y + 15, 4, 10), Color("#633a43"))

	draw_rect(Rect2(-13, head_y + 17, 26, 23), Color("#111722"))
	draw_rect(Rect2(-11, head_y + 18, 22, 19), coat_color)
	draw_rect(Rect2(-13, head_y + 19, 5, 17), dark_coat)
	draw_rect(Rect2(8, head_y + 19, 5, 17), dark_coat)
	draw_rect(Rect2(-9, head_y + 19, 4, 17), coat_light)
	draw_rect(Rect2(-4, head_y + 19, 2, 16), Color("#7d8996"))
	draw_rect(Rect2(2, head_y + 19, 2, 15), dark_coat)
	draw_rect(Rect2(-11, head_y + 35, 22, 5), Color("#202a39"))
	draw_rect(Rect2(-2, head_y + 22, 4, 3), Color("#c5ad86"))
	draw_rect(Rect2(-8, head_y + 28, 5, 4), Color("#293748"))
	draw_rect(Rect2(4, head_y + 28, 5, 4), Color("#293748"))
	draw_rect(Rect2(-7, head_y + 29, 3, 1), Color("#8994a0"))
	draw_rect(Rect2(5, head_y + 29, 3, 1), Color("#8994a0"))
	draw_rect(Rect2(-13, head_y + 18 + left_arm, 5, 13), dark_coat)
	draw_rect(Rect2(8, head_y + 18 + right_arm, 5, 13), dark_coat)
	draw_rect(Rect2(-13, head_y + 28 + left_arm, 5, 4), skin_color)
	draw_rect(Rect2(8, head_y + 28 + right_arm, 5, 4), skin_color)
	draw_rect(Rect2(-10, head_y + 18, 4, 2), Color("#9eabb0"))
	draw_rect(Rect2(6, head_y + 18, 4, 2), Color("#9eabb0"))

	if gesture:
		draw_rect(Rect2(10, head_y + 21, 7, 4), coat_color)
		draw_rect(Rect2(15, head_y + 21, 4, 5), skin_color)
		draw_rect(Rect2(10, head_y + 24, 7, 2), coat_light)

	if facing_direction.y < -0.5:
		draw_rect(Rect2(-11, head_y - 1, 22, 10), hair_color)
		draw_rect(Rect2(-8, head_y + 8, 16, 4), skin_color)
	elif facing_direction.x > 0.0:
		draw_rect(Rect2(7, head_y + 2, 3, 3), Color("#f0dfc2"))
		draw_rect(Rect2(4, head_y + 5, 3, 2), Color("#9a5d5c"))
	elif facing_direction.x < 0.0:
		draw_rect(Rect2(-10, head_y + 2, 3, 3), Color("#f0dfc2"))
		draw_rect(Rect2(-7, head_y + 5, 3, 2), Color("#9a5d5c"))
	else:
		draw_rect(Rect2(-6, head_y + 3, 3, 2), Color("#29252c"))
		draw_rect(Rect2(3, head_y + 3, 3, 2), Color("#29252c"))
		draw_rect(Rect2(-5, head_y + 3, 1, 1), Color("#fff0d3"))
		draw_rect(Rect2(4, head_y + 3, 1, 1), Color("#fff0d3"))

func play_interaction_animation() -> void:
	interaction_pose_timer = 0.28
	queue_redraw()

func _unhandled_input(event: InputEvent) -> void:
	if can_move and event.is_action_pressed("interact") and not GameManager.dialogue_active and not GameManager.paused:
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
	if not can_move or GameManager.dialogue_active or GameManager.paused:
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
		prompt_label.text = "[E / ENTER / CLICK] " + nearest.prompt_text
		prompt_label.visible = true
	else:
		prompt_label.visible = false
