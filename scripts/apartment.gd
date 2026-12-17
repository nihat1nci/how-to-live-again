extends Node2D

const PlayerScene := preload("res://scenes/player.tscn")
const HUDScene := preload("res://scenes/hud.tscn")
const PixelRoomPainterScript := preload("res://scripts/pixel_room_painter.gd")

var player: CharacterBody2D
var hud: CanvasLayer
var black_overlay: Node
var room_painter: Node2D
var opening_sequence_finished: bool = false

func _ready() -> void:
	GameManager.paused = false
	GameManager.dialogue_active = false
	get_tree().paused = false
	_setup_room()
	_setup_player()
	_setup_hud()

	var has_apartment_progress := GameManager.phone_read or GameManager.photograph_seen or GameManager.door_unlocked
	if GameManager.objective == "" and not has_apartment_progress:
		_start_opening_sequence()
	else:
		player.can_move = true
		_update_apartment_objective()

func _setup_room() -> void:
	room_painter = PixelRoomPainterScript.new()
	room_painter.scale = Vector2(2.0, 2.0)
	room_painter.z_index = -10
	add_child(room_painter)
	var floor := _create_rect("Floor", Vector2(640, 360), Vector2(1160, 620), Color(0.095, 0.105, 0.135, 1), false)
	floor.z_index = -20
	add_child(floor)
	_create_wall("WallTop", Vector2(640, 40), Vector2(1160, 32))
	_create_wall("WallBottom", Vector2(640, 680), Vector2(1160, 32))
	_create_wall("WallLeft", Vector2(80, 360), Vector2(32, 650))
	_create_wall("WallRightTop", Vector2(1200, 180), Vector2(32, 290))
	_create_wall("WallRightBottom", Vector2(1200, 590), Vector2(32, 210))

	_create_furniture("Bed", Vector2(256, 188), Vector2(240, 164))
	_create_furniture("BedsideTable", Vector2(408, 280), Vector2(80, 56))
	_create_furniture("Sofa", Vector2(820, 538), Vector2(296, 116))
	_create_furniture("Table", Vector2(576, 390), Vector2(184, 88))
	_create_furniture("KitchenCounter", Vector2(1038, 220), Vector2(180, 28))
	_create_furniture("RefrigeratorBody", Vector2(1070, 286), Vector2(80, 96))
	_create_furniture("BathroomSink", Vector2(1084, 548), Vector2(100, 92))

	_create_interactable("FrozenClock", Vector2(448, 70), Vector2(58, 50), "Inspect the frozen clock", _inspect_clock)
	_create_interactable("Television", Vector2(840, 292), Vector2(88, 54), "Watch the television", _inspect_television)
	_create_interactable("Photograph", Vector2(548, 403), Vector2(76, 120), "Inspect the photograph", _inspect_photograph)
	_create_interactable("Phone", Vector2(648, 530), Vector2(48, 38), "Read the phone", _inspect_phone)
	_create_interactable("Mirror", Vector2(1088, 448), Vector2(48, 76), "Look in the mirror", _inspect_mirror)
	_create_interactable("Window", Vector2(816, 126), Vector2(116, 72), "Look through the window", _inspect_window)
	_create_interactable("Notebook", Vector2(612, 403), Vector2(38, 120), "Read the notebook", _inspect_notebook)
	_create_interactable("Refrigerator", Vector2(1056, 250), Vector2(68, 72), "Open the refrigerator", _inspect_refrigerator)
	_create_interactable("LockedDrawer", Vector2(380, 264), Vector2(48, 42), "Try the bedside drawer", _inspect_drawer)
	_create_interactable("ApartmentDoor", Vector2(1184, 390), Vector2(48, 96), "Try the apartment door", _try_door)

func _setup_player() -> void:
	player = PlayerScene.instantiate()
	player.position = Vector2(640, 500)
	player.can_move = false
	add_child(player)
	var camera := Camera2D.new()
	camera.position = Vector2(640, 360)
	camera.zoom = Vector2(0.8, 0.8)
	add_child(camera)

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
		"I forgot what it meant to be alive.",
		"03:17. A phone vibrates in the dark."
	])

func _on_opening_dialogue_finished() -> void:
	if not opening_sequence_finished:
		opening_sequence_finished = true
		hud.dialogue_finished.disconnect(_on_opening_dialogue_finished)
		var tween := create_tween()
		tween.tween_property(black_overlay, "color:a", 0.0, 1.8)
		tween.tween_callback(func() -> void:
			black_overlay.visible = false
			player.can_move = true
			GameManager.set_objective("Read the phone message, then inspect the photograph.")
		)

func _inspect_clock() -> void:
	hud.show_dialogue(["The clock stopped at 03:17.", "You have the uneasy feeling that it has been waiting for you."])

func _inspect_television() -> void:
	hud.show_dialogue(["The television wakes with a hiss of static.", "For one blink, a figure stands behind you.", "When you turn around, the room is empty."])

func _inspect_photograph() -> void:
	var lines: Array = [
		"A photograph, worn smooth at the corners.",
		"You are beneath a bus shelter. Someone beside you has been scratched out.",
		"On the back, in your handwriting: \"03:17. If I call, answer.\""
	]
	var door_was_locked := not GameManager.door_unlocked
	GameManager.photograph_seen = true
	_update_apartment_objective()
	if door_was_locked and GameManager.door_unlocked:
		lines.append("The latch releases with a quiet click.")
		lines.append("The rain and the city wait beyond the door.")
	hud.show_dialogue(lines)
	SaveSystem.save_game()

func _inspect_phone() -> void:
	var door_was_locked := not GameManager.door_unlocked
	GameManager.phone_read = true
	_update_apartment_objective()
	var message := "You survived.\n\nThe person beside you is waiting at the bus stop.\n\nThe photograph will tell you who to find."
	if door_was_locked and GameManager.door_unlocked:
		message = "You remembered enough.\n\nThe lock has released. Find the person from the photograph before 03:17."
	elif GameManager.door_unlocked:
		message = "The door is open.\n\nFind the person in the photograph at the bus stop."
	elif GameManager.photograph_seen:
		message = "That face is missing from the photograph, not from your memory.\n\nThe door must remember."
	hud.show_phone_message("UNKNOWN", message)
	SaveSystem.save_game()

func _update_apartment_objective() -> void:
	if GameManager.door_unlocked or GameManager.is_exit_puzzle_complete():
		if not GameManager.door_unlocked:
			GameManager.unlock_apartment_door()
		else:
			GameManager.set_objective("Leave through the apartment door to reach the city.")
		room_painter.unlock_door()
		room_painter.set_objective_highlight("")
	elif GameManager.phone_read:
		GameManager.set_objective("Inspect the photograph to open the apartment door.")
		room_painter.set_objective_highlight("photograph")
	elif GameManager.photograph_seen:
		GameManager.set_objective("Read the incoming message on your phone.")
		room_painter.set_objective_highlight("phone")
	else:
		GameManager.set_objective("Read the phone message, then inspect the photograph.")
		room_painter.set_objective_highlight("phone")

func _inspect_mirror() -> void:
	hud.show_dialogue(["Your reflection moves a moment late.", "It looks toward the apartment door.", "You do not."])

func _inspect_window() -> void:
	hud.show_dialogue(["The rain runs upward across the glass.", "Somewhere outside, a streetlight flickers three times."])

func _inspect_notebook() -> void:
	hud.show_dialogue([
		"An entry in your handwriting: \"03:17. The last bus stops once.\"",
		"Below it: \"If the blue light appears, trust what the puddle remembers.\""
	])

func _inspect_refrigerator() -> void:
	hud.show_dialogue(["A half-empty carton. A takeout box gone cold.", "Someone planned to come back for dinner."])

func _inspect_drawer() -> void:
	hud.show_dialogue(["The drawer is locked.", "A small paper tag reads: 03:17.", "The keyhole is empty."])

func _try_door() -> void:
	if not GameManager.door_unlocked:
		if not GameManager.phone_read and not GameManager.photograph_seen:
			hud.show_dialogue(["The lock holds fast.", "Your phone and the scratched photograph may be connected to the missing key."])
		elif not GameManager.phone_read:
			hud.show_dialogue(["The lock holds fast.", "An unread message waits on your phone."])
		else:
			hud.show_dialogue(["The lock holds fast.", "The missing face in the photograph still feels important."])
		return
	hud.show_dialogue(["The lock releases.", "Cold rain waits beyond the threshold."])
	hud.dialogue_finished.connect(_fade_to_exterior, CONNECT_ONE_SHOT)

func _fade_to_exterior() -> void:
	black_overlay.visible = true
	var tween := create_tween()
	tween.tween_property(black_overlay, "color:a", 1.0, 0.8)
	tween.tween_callback(_enter_exterior)

func _enter_exterior() -> void:
	GameManager.change_scene("res://scenes/exterior.tscn")
	SaveSystem.save_game()

func _create_wall(wall_name: String, position: Vector2, size: Vector2) -> void:
	var wall := _create_rect(wall_name, position, size, Color.TRANSPARENT, true)
	add_child(wall)

func _create_furniture(furniture_name: String, position: Vector2, size: Vector2) -> void:
	var furniture := _create_rect(furniture_name, position, size, Color.TRANSPARENT, true)
	add_child(furniture)

func _create_rect(rect_name: String, position: Vector2, size: Vector2, color: Color, collision: bool) -> Node:
	if collision:
		var body := StaticBody2D.new()
		body.name = rect_name
		body.position = position
		body.collision_layer = 1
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

func _create_interactable(interaction_name: String, position: Vector2, size: Vector2, prompt: String, callback: Callable) -> void:
	var interaction := Interactable.new()
	interaction.name = interaction_name
	interaction.position = position
	interaction.prompt_text = prompt
	interaction.collision_layer = 1
	interaction.collision_mask = 2
	var shape := CollisionShape2D.new()
	var rectangle := RectangleShape2D.new()
	rectangle.size = size
	shape.shape = rectangle
	interaction.add_child(shape)
	interaction.interacted.connect(_on_interaction_triggered.bind(callback))
	add_child(interaction)

func _on_interaction_triggered(callback: Callable) -> void:
	if is_instance_valid(player):
		player.play_interaction_animation()
	callback.call()
