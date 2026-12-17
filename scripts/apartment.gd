extends Node2D

const PlayerScene := preload("res://scenes/player.tscn")
const HUDScene := preload("res://scenes/hud.tscn")
const PixelRoomPainterScript := preload("res://scripts/pixel_room_painter.gd")

var player: CharacterBody2D
var hud: CanvasLayer
var black_overlay: Node

func _ready() -> void:
	_setup_room()
	_setup_player()
	_setup_hud()

	if GameManager.objective == "":
		_start_opening_sequence()
	else:
		player.can_move = true
		hud._on_objective_changed(GameManager.objective)

func _setup_room() -> void:
	var painter: Node2D = PixelRoomPainterScript.new()
	painter.z_index = -10
	add_child(painter)
	var floor := _create_rect("Floor", Vector2(640, 360), Vector2(1160, 620), Color(0.095, 0.105, 0.135, 1), false)
	floor.z_index = -20
	add_child(floor)
	_create_wall("WallTop", Vector2(640, 40), Vector2(1160, 32))
	_create_wall("WallBottom", Vector2(640, 680), Vector2(1160, 32))
	_create_wall("WallLeft", Vector2(80, 360), Vector2(32, 650))
	_create_wall("WallRightTop", Vector2(1200, 180), Vector2(32, 290))
	_create_wall("WallRightBottom", Vector2(1200, 590), Vector2(32, 210))

	_create_furniture("Bed", Vector2(220, 180), Vector2(220, 140), Color(0.19, 0.22, 0.28, 1))
	_create_furniture("Sofa", Vector2(650, 575), Vector2(260, 90), Color(0.25, 0.20, 0.19, 1))
	_create_furniture("Table", Vector2(610, 360), Vector2(180, 100), Color(0.27, 0.23, 0.18, 1))
	_create_furniture("KitchenCounter", Vector2(1030, 180), Vector2(250, 80), Color(0.22, 0.25, 0.25, 1))
	_create_furniture("BathroomWall", Vector2(1030, 520), Vector2(140, 180), Color(0.18, 0.21, 0.24, 1))

	_create_interactable("FrozenClock", Vector2(450, 70), Vector2(64, 24), "Inspect the clock", Color(0.56, 0.58, 0.55, 1), _inspect_clock)
	_create_interactable("Television", Vector2(800, 105), Vector2(120, 70), "Watch television", Color(0.12, 0.14, 0.16, 1), _inspect_television)
	_create_interactable("Photograph", Vector2(700, 360), Vector2(34, 24), "Inspect photograph", Color(0.68, 0.61, 0.48, 1), _inspect_photograph)
	_create_interactable("Phone", Vector2(580, 575), Vector2(50, 32), "Read the phone", Color(0.10, 0.13, 0.16, 1), _inspect_phone)
	_create_interactable("Mirror", Vector2(1110, 400), Vector2(40, 80), "Look in the mirror", Color(0.42, 0.58, 0.62, 1), _inspect_mirror)
	_create_interactable("ApartmentDoor", Vector2(1184, 390), Vector2(50, 100), "Try the apartment door", Color(0.31, 0.23, 0.18, 1), _try_door)

	_create_rain_marker()

func _setup_player() -> void:
	player = PlayerScene.instantiate()
	player.position = Vector2(640, 500)
	player.can_move = false
	add_child(player)
	var camera := Camera2D.new()
	camera.zoom = Vector2(1.0, 1.0)
	camera.position_smoothing_enabled = true
	camera.position_smoothing_speed = 5.0
	player.add_child(camera)

func _setup_hud() -> void:
	hud = HUDScene.instantiate()
	add_child(hud)

func _start_opening_sequence() -> void:
	black_overlay = _create_rect("BlackOverlay", Vector2(640, 360), Vector2(1280, 720), Color.BLACK, false)
	black_overlay.z_index = 100
	add_child(black_overlay)
	hud.dialogue_finished.connect(_on_opening_dialogue_finished)
	hud.show_dialogue([
		"Rain.",
		"Somewhere between yesterday and tomorrow...",
		"I forgot what it meant to be alive."
	])

func _on_opening_dialogue_finished() -> void:
	if hud.dialogue_queue.is_empty() and not hud.dialogue_active and GameManager.objective == "":
		hud.dialogue_finished.disconnect(_on_opening_dialogue_finished)
		var tween := create_tween()
		tween.tween_property(black_overlay, "color:a", 0.0, 1.8)
		tween.tween_callback(func() -> void:
			black_overlay.visible = false
			player.can_move = true
		)

func _inspect_clock() -> void:
	hud.show_dialogue(["The hands are frozen.", "03:17."])

func _inspect_television() -> void:
	hud.show_dialogue(["The television is only static.", "It has no clear beginning or end."])

func _inspect_photograph() -> void:
	hud.show_dialogue(["A photograph rests in the frame.", "Someone has cut the face away.", "You remember the shape, but not the person."])
	GameManager.photograph_seen = true
	_check_exit_puzzle()

func _inspect_phone() -> void:
	hud.show_dialogue(["The phone vibrates.", "\"You survived.\"", "\"Now learn how to live again.\""])
	GameManager.phone_read = true
	_check_exit_puzzle()

func _inspect_mirror() -> void:
	hud.show_dialogue(["Your reflection moves a moment late.", "For a breath, you are not alone."])

func _check_exit_puzzle() -> void:
	if GameManager.is_exit_puzzle_complete():
		GameManager.set_objective("Find a way outside.")
		hud.show_dialogue(["Find a way outside.", "The apartment door has unlocked."])
		SaveSystem.save_game()

func _try_door() -> void:
	if not GameManager.is_exit_puzzle_complete():
		hud.show_dialogue(["The door will not open.", "There is something you should remember before leaving."])
		return
	hud.show_dialogue(["The lock releases.", "Cold rain waits beyond the threshold."])
	hud.dialogue_finished.connect(_enter_exterior, CONNECT_ONE_SHOT)

func _enter_exterior() -> void:
	GameManager.change_scene("res://scenes/exterior.tscn")

func _create_wall(wall_name: String, position: Vector2, size: Vector2) -> void:
	var wall := _create_rect(wall_name, position, size, Color(0.055, 0.060, 0.075, 1), true)
	add_child(wall)

func _create_furniture(furniture_name: String, position: Vector2, size: Vector2, color: Color) -> void:
	var furniture := _create_rect(furniture_name, position, size, color, true)
	add_child(furniture)

func _create_rect(rect_name: String, position: Vector2, size: Vector2, color: Color, collision: bool) -> Node:
	if collision:
		var body := StaticBody2D.new()
		body.name = rect_name
		body.position = position
		body.collision_layer = 1
		var rect := ColorRect.new()
		rect.size = size
		rect.position = -size * 0.5
		rect.color = color
		body.add_child(rect)
		var shape := CollisionShape2D.new()
		var rectangle := RectangleShape2D.new()
		rectangle.size = size
		shape.shape = rectangle
		body.add_child(shape)
		return body
	var rect_node := ColorRect.new()
	rect_node.name = rect_name
	rect_node.position = position - size * 0.5
	rect_node.size = size
	rect_node.color = color
	return rect_node

func _create_interactable(interaction_name: String, position: Vector2, size: Vector2, prompt: String, color: Color, callback: Callable) -> void:
	var interaction := Interactable.new()
	interaction.name = interaction_name
	interaction.position = position
	interaction.prompt_text = prompt
	interaction.collision_layer = 1
	interaction.collision_mask = 2
	var rect := ColorRect.new()
	rect.size = size
	rect.position = -size * 0.5
	rect.color = color
	interaction.add_child(rect)
	var shape := CollisionShape2D.new()
	var rectangle := RectangleShape2D.new()
	rectangle.size = size
	shape.shape = rectangle
	interaction.add_child(shape)
	interaction.interacted.connect(callback)
	add_child(interaction)

func _create_rain_marker() -> void:
	var rain := Label.new()
	rain.text = "RAIN AGAINST THE WINDOW"
	rain.position = Vector2(850, 45)
	rain.modulate = Color(0.45, 0.55, 0.62, 0.45)
	add_child(rain)
