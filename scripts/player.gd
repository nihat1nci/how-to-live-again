extends CharacterBody2D

const MOVE_SPEED := 150.0
const ACCELERATION := 900.0
const STEP_DISTANCE := 53.0

@export var can_move: bool = true

var nearby_interactions: Array[Interactable] = []
var facing_direction: Vector2 = Vector2.DOWN
var is_moving: bool = false
var step_distance := STEP_DISTANCE * 0.55
var next_foot := 0
var dialogue_destination := Vector2.INF

const Figure := preload("res://scripts/figure.gd")
const UI := preload("res://scripts/night_ui.gd")
var figure := Figure.new()
@onready var prompt_label: Label = $PromptCanvas/PromptLabel
@onready var interaction_area: Area2D = $InteractionArea

func _ready() -> void:
	add_to_group("player")
	interaction_area.area_entered.connect(_on_area_entered)
	interaction_area.area_exited.connect(_on_area_exited)
	figure.position.y = 10
	figure.location = GameManager.state.checkpoint_id
	add_child(figure)
	var backdrop := UI.panel(Color("#08121ee8"), UI.AMBER)
	backdrop.content_margin_top = 5
	backdrop.content_margin_bottom = 5
	backdrop.content_margin_left = 10
	backdrop.content_margin_right = 10
	prompt_label.add_theme_stylebox_override("normal", backdrop)
	prompt_label.add_theme_font_override("font", UI.font(["Segoe UI", "DejaVu Sans"], 0, 500))
	z_index = 20

func _physics_process(delta: float) -> void:
	var direction := Vector2.ZERO
	var staging := can_move and GameManager.dialogue_active and dialogue_destination.is_finite()
	if can_move and not GameManager.dialogue_active and not GameManager.paused:
		direction = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if staging:
		var distance := dialogue_destination - position
		velocity = distance.limit_length(MOVE_SPEED * delta) / delta
		direction = velocity.normalized()
		if distance.length() <= MOVE_SPEED * delta:
			dialogue_destination = Vector2.INF
			direction = Vector2.UP
	else:
		if dialogue_destination.is_finite():
			dialogue_destination = Vector2.INF
			velocity = Vector2.ZERO
		velocity = velocity.move_toward(direction * MOVE_SPEED, ACCELERATION * delta) if can_move and not GameManager.dialogue_active else Vector2.ZERO
	move_and_slide()
	if direction.length_squared() > 0.01:
		facing_direction = direction
	is_moving = get_real_velocity().length_squared() > 4.0 and (staging or not GameManager.dialogue_active)
	figure.facing = facing_direction
	figure.moving = is_moving
	if is_moving:
		step_distance += get_position_delta().length()
		if step_distance >= STEP_DISTANCE:
			step_distance -= STEP_DISTANCE
			Sound.play(("wet_" if figure.wet_street else "wood_") + str(next_foot), randf_range(0.97, 1.02))
			next_foot = 1 - next_foot
		figure.walk_phase = (next_foot + step_distance / STEP_DISTANCE) * 0.5
	else:
		step_distance = STEP_DISTANCE * 0.55

func _process(_delta: float) -> void:
	_update_prompt()

const LOW_REACH := ["Photograph", "Notebook", "Phone", "LockedDrawer", "Cup", "Plates", "Board", "Cart", "Beds", "Tea", "Checkout", "Car", "SignedPaper", "WheelMarks"]
const HIGH_REACH := ["ApartmentDoor", "Television", "Note", "Mirror", "Refrigerator", "Calendar", "Radio", "Noticeboard", "Payphone", "Swing", "ClosedCafe", "Napkin"]

func play_interaction_animation(item: Interactable) -> void:
	var offset := item.global_position - global_position
	var id := str(item.name)
	if id in LOW_REACH or id in HIGH_REACH:
		var side := signf(offset.x) if absf(offset.x) > 5 else (-1.0 if facing_direction.x < 0 else 1.0)
		facing_direction = Vector2(side, 0)
		figure.reach(id in LOW_REACH)
	elif offset.length_squared() > 16:
		facing_direction = offset.normalized()
	figure.facing = facing_direction
	figure.moving = false

func _nearest() -> Interactable:
	var nearest: Interactable = null
	var nearest_distance := INF
	for interaction in nearby_interactions:
		if is_instance_valid(interaction) and interaction.enabled and interaction.player_in_range:
			var distance := global_position.distance_squared_to(interaction.global_position)
			if distance < nearest_distance:
				nearest = interaction
				nearest_distance = distance
	return nearest

func _unhandled_input(event: InputEvent) -> void:
	if can_move and event.is_action_pressed("interact") and not GameManager.dialogue_active and not GameManager.paused:
		var nearest := _nearest()
		if nearest:
			get_viewport().set_input_as_handled()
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
	var target := _nearest() if can_move and not GameManager.dialogue_active and not GameManager.paused else null
	prompt_label.visible = target != null
	if target:
		var hint := "  E   ·   " + GameManager.t(target.prompt_text) + "  "
		if prompt_label.text != hint:
			prompt_label.text = hint
			prompt_label.reset_size()
