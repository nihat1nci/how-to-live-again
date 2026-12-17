extends Node2D

const PlayerScene := preload("res://scenes/player.tscn")
const HUDScene := preload("res://scenes/hud.tscn")
const PixelRoomPainterScript := preload("res://scripts/pixel_room_painter.gd")

var player: CharacterBody2D
var hud: CanvasLayer
@onready var black_overlay: ColorRect = $Transition/BlackOverlay
var room_painter: Node2D

func _ready() -> void:
	GameManager.paused = false
	GameManager.dialogue_active = false
	get_tree().paused = false
	Sound.enter(Sound.Place.ROOM)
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
	room_painter.z_index = -10
	add_child(room_painter)
	# Coordinates are in the painting's 1280 x 720 world. Only the footprint
	# blocks movement, so the player can stand in front of the furniture.
	_block("WallTop", Rect2(0, 0, 1280, 169))
	_block("WallBottom", Rect2(0, 691, 1280, 29))
	_block("WallLeft", Rect2(0, 0, 26, 720))
	_block("WallRight", Rect2(1184, 0, 96, 720))
	_block("Bed", Rect2(30, 167, 223, 163))
	_block("BedsideTable", Rect2(252, 168, 76, 53))
	_block("Plant", Rect2(25, 327, 44, 94))
	_block("Dresser", Rect2(25, 468, 107, 223))
	_block("Table", Rect2(491, 342, 187, 89))
	_block("Sofa", Rect2(768, 503, 242, 139))
	_block("PhoneStand", Rect2(694, 554, 75, 79))
	_block("TelevisionStand", Rect2(723, 168, 134, 80))
	_block("KitchenCounter", Rect2(975, 165, 209, 72))
	_block("BathroomSink", Rect2(360, 165, 93, 62))

	_create_interactable("FrozenClock", Vector2(532, 148), Vector2(102, 118), "Inspect the frozen clock", _inspect_clock)
	_create_interactable("Television", Vector2(786, 204), Vector2(146, 163), "Watch the television", _inspect_television)
	_create_interactable("Photograph", Vector2(524, 398), Vector2(92, 130), "Inspect the photograph", _inspect_photograph)
	_create_interactable("Phone", Vector2(696, 539), Vector2(137, 110), "Read the phone", _inspect_phone)
	_create_interactable("Mirror", Vector2(406, 142), Vector2(104, 258), "Look in the mirror", _inspect_mirror)
	_create_interactable("Window", Vector2(705, 118), Vector2(116, 192), "Look through the window", _inspect_window)
	_create_interactable("Notebook", Vector2(629, 398), Vector2(75, 130), "Read the notebook", _inspect_notebook)
	_create_interactable("Refrigerator", Vector2(1180, 200), Vector2(120, 126), "Open the refrigerator", _inspect_refrigerator)
	_create_interactable("LockedDrawer", Vector2(296, 193), Vector2(99, 122), "Try the bedside drawer", _inspect_drawer)
	_create_interactable("ApartmentDoor", Vector2(1207, 390), Vector2(131, 155), "Try the apartment door", _try_door)

func _setup_player() -> void:
	player = PlayerScene.instantiate()
	player.position = Vector2(645, 584)
	player.can_move = false
	add_child(player)
	var camera := Camera2D.new()
	camera.position = Vector2(640, 360)
	camera.zoom = Vector2(0.75, 0.75)
	add_child(camera)

func _setup_hud() -> void:
	hud = HUDScene.instantiate()
	add_child(hud)
	# Keep the mirror and clock visible beside the objective.
	hud.objective_panel.position.x = 960 - hud.objective_panel.size.x - 18

func _start_opening_sequence() -> void:
	black_overlay.color = Color.BLACK
	black_overlay.show()
	hud.dialogue_finished.connect(_on_opening_dialogue_finished, CONNECT_ONE_SHOT)
	hud.line_shown.connect(_on_opening_line)
	hud.show_dialogue([
		"Rain.",
		"Somewhere between yesterday and tomorrow...",
		"I forgot what it meant to be alive.",
		"03:17. A phone vibrates in the dark."
	])

func _on_opening_line(remaining: int) -> void:
	if remaining == 0:
		Sound.play("buzz")
		hud.line_shown.disconnect(_on_opening_line)

func _on_opening_dialogue_finished() -> void:
	var tween := create_tween()
	tween.tween_property(black_overlay, "color:a", 0.0, 1.8)
	tween.tween_callback(func() -> void:
		black_overlay.hide()
		player.can_move = true
		_update_apartment_objective()
	)

func _inspect_clock() -> void:
	hud.show_dialogue(["The clock stopped at 03:17.", "You have the uneasy feeling that it has been waiting for you."])

func _inspect_television() -> void:
	Sound.play("static")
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
			Sound.play("latch")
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
		Sound.play("handle")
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
	Sound.play("door")
	player.can_move = false
	black_overlay.show()
	var tween := create_tween()
	tween.tween_property(black_overlay, "color:a", 1.0, 0.8)
	tween.tween_callback(_enter_exterior)

func _enter_exterior() -> void:
	GameManager.change_scene("res://scenes/exterior.tscn")

func _block(block_name: String, footprint: Rect2) -> void:
	var body := StaticBody2D.new()
	body.name = block_name
	body.position = footprint.get_center()
	var shape := CollisionShape2D.new()
	var rectangle := RectangleShape2D.new()
	rectangle.size = footprint.size
	shape.shape = rectangle
	body.add_child(shape)
	add_child(body)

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
	if not player.can_move:
		return
	player.play_interaction_animation()
	callback.call()
