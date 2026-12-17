extends Node2D

const PlayerScene := preload("res://scenes/player.tscn")
const HUDScene := preload("res://scenes/hud.tscn")
const InteractableScript := preload("res://scripts/interactable.gd")
const PixelExteriorPainterScript := preload("res://scripts/pixel_exterior_painter.gd")

var rain_drops: Array[ColorRect] = []
var player: CharacterBody2D
var hud: CanvasLayer
var world_painter: Node2D
var pending_choice: String = ""

func _ready() -> void:
	GameManager.paused = false
	GameManager.dialogue_active = false
	get_tree().paused = false
	_setup_world()
	_setup_interactions()
	_setup_player()
	_setup_hud()
	_update_city_objective()

	if not GameManager.city_intro_seen:
		GameManager.city_intro_seen = true
		hud.show_dialogue([
			"The door clicks shut behind you.",
			"No cars. No voices. Only rain.",
			"One streetlight blinks at the end of the block."
		])
		SaveSystem.save_game()

func _update_city_objective() -> void:
	# Players may reach the park before the stranger, including in older saves.
	if GameManager.chapter_one_complete:
		GameManager.set_objective("Chapter I complete.")
	elif GameManager.memory_fragment_found:
		GameManager.set_objective("Use Reflection at the underpass. (Q / left face button)")
	elif GameManager.mysterious_person_met:
		GameManager.set_objective("Look for the blue glimmer in the park.")
	else:
		GameManager.set_objective("Reach the bus stop.")

func _setup_world() -> void:
	world_painter = PixelExteriorPainterScript.new()
	world_painter.scale = Vector2(2.0, 2.0)
	world_painter.z_index = -10
	add_child(world_painter)
	if GameManager.mysterious_person_met:
		world_painter.hide_stranger()
	if GameManager.stray_interaction_resolved:
		world_painter.hide_cat()

	for index in range(9):
		var height := 220.0 + float(index % 3) * 45.0
		_create_collision_box(
			"BuildingBlocker" + str(index),
			Vector2(180 + index * 170, 240),
			Vector2(140, height)
		)
	_create_collision_box("StreetBoundaryTop", Vector2(800, -20), Vector2(1600, 40))
	_create_collision_box("StreetBoundaryBottom", Vector2(800, 700), Vector2(1600, 40))
	_create_collision_box("StreetBoundaryLeft", Vector2(-24, 360), Vector2(48, 720))
	_create_collision_box("StreetBoundaryRight", Vector2(1624, 360), Vector2(48, 720))

	for index in range(110):
		var rain := ColorRect.new()
		rain.size = Vector2(1.5, 14)
		rain.position = Vector2(randf_range(0.0, 1600.0), randf_range(0.0, 720.0))
		rain.color = Color(0.55, 0.68, 0.78, randf_range(0.22, 0.5))
		rain.z_index = 5
		rain_drops.append(rain)
		add_child(rain)

func _setup_player() -> void:
	player = PlayerScene.instantiate()
	player.position = Vector2(100, 550)
	player.can_move = true
	add_child(player)
	var camera := Camera2D.new()
	camera.position = Vector2(0, -190)
	camera.zoom = Vector2(0.75, 0.75)
	camera.position_smoothing_enabled = true
	camera.position_smoothing_speed = 3.2
	camera.limit_left = 0
	camera.limit_top = 0
	camera.limit_right = 1600
	camera.limit_bottom = 720
	player.add_child(camera)

func _setup_hud() -> void:
	hud = HUDScene.instantiate()
	add_child(hud)
	hud.choice_selected.connect(_on_choice_selected)

func _setup_interactions() -> void:
	_create_interactable("Payphone", Vector2(300, 540), Vector2(82, 100), "Answer the ringing phone", _inspect_payphone)
	_create_interactable("ConvenienceStore", Vector2(550, 470), Vector2(142, 82), "Look inside the convenience store", _inspect_store)
	_create_interactable("BusStop", Vector2(830, 525), Vector2(134, 110), "Speak to the person at the bus stop", _inspect_stranger)
	if not GameManager.stray_interaction_resolved:
		_create_interactable("StrayCat", Vector2(1060, 560), Vector2(82, 64), "Approach the stray cat", _meet_cat)
	_create_interactable("MemoryFragment", Vector2(1190, 525), Vector2(90, 72), "Pick up the blue fragment", _find_memory_fragment)
	_create_interactable("ClosedCafe", Vector2(1380, 500), Vector2(140, 96), "Read the note on the cafe door", _inspect_cafe)
	_create_interactable("UnderpassEcho", Vector2(1510, 540), Vector2(100, 110), "Look into the underpass", _inspect_underpass)

func _create_interactable(interaction_name: String, position: Vector2, size: Vector2, prompt: String, callback: Callable) -> void:
	var interaction: Area2D = InteractableScript.new()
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
	interaction.interacted.connect(callback)
	add_child(interaction)

func _create_collision_box(box_name: String, position: Vector2, size: Vector2) -> void:
	var body := StaticBody2D.new()
	body.name = box_name
	body.position = position
	body.collision_layer = 1
	var shape := CollisionShape2D.new()
	var rectangle := RectangleShape2D.new()
	rectangle.size = size
	shape.shape = rectangle
	body.add_child(shape)
	add_child(body)

func _process(delta: float) -> void:
	for rain in rain_drops:
		rain.position.y += 230.0 * delta
		rain.position.x -= 42.0 * delta
		if rain.position.y > 720:
			rain.position.y = -20
			rain.position.x = randf_range(0.0, 1600.0)

func _inspect_payphone() -> void:
	hud.show_dialogue([
		"The phone rings from inside the booth.",
		"The receiver is already off the hook.",
		"A breath. Then a whisper: \"Don't wait for the last bus.\""
	])

func _inspect_store() -> void:
	hud.show_dialogue([
		"The shop door is chained shut from the inside.",
		"Every clock on the wall reads 03:17.",
		"A receipt curls beneath the door. Today's date is scratched out."
	])

func _inspect_stranger() -> void:
	if GameManager.mysterious_person_met:
		hud.show_dialogue(["The bus stop is empty now.", "A damp handprint darkens the bench."])
		return
	pending_choice = "stranger"
	hud.dialogue_finished.connect(_ask_stranger_question, CONNECT_ONE_SHOT)
	hud.show_dialogue([
		"A person waits beneath the shelter, perfectly dry.",
		"They look at the empty road. \"You heard it too, didn't you?\"",
		"Before you can answer, they glance toward the park."
	])

func _ask_stranger_question() -> void:
	hud.show_choices("What do you say?", ["\"What did you hear?\"", "\"Who are you waiting for?\""])

func _inspect_cafe() -> void:
	hud.show_dialogue([
		"A handwritten note is taped to the cafe door:",
		"\"Closed until the rain stops.\"",
		"The ink is still wet."
	])

func _meet_cat() -> void:
	if GameManager.stray_interaction_resolved and GameManager.stray_helped:
		hud.show_dialogue(["The cat recognizes you.", "It keeps pace for a few steps, then slips beneath a parked car."])
		return
	if GameManager.stray_interaction_resolved:
		hud.show_dialogue(["The cat watches from a safe distance.", "It has found its own way through the rain."])
		return
	GameManager.stray_met = true
	pending_choice = "cat"
	hud.dialogue_finished.connect(_ask_about_cat, CONNECT_ONE_SHOT)
	hud.show_dialogue([
		"A small stray watches from beneath the shelter.",
		"It is wary, but not afraid.",
		"There is a wrapped snack in your coat pocket."
	])

func _ask_about_cat() -> void:
	hud.show_choices("What do you do?", ["Leave the food and step back", "Give it space and move on"])

func _on_choice_selected(choice_index: int) -> void:
	if pending_choice == "stranger":
		pending_choice = ""
		GameManager.mysterious_person_met = true
		hud.dialogue_finished.connect(_hide_stranger, CONNECT_ONE_SHOT)
		if choice_index == 0:
			hud.show_dialogue([
				"\"I heard a voice under the street,\" they say.",
				"\"It used your name.\"",
				"They are gone before you can ask how they know it."
			])
		else:
			hud.show_dialogue([
				"\"Someone is waiting below,\" they say.",
				"\"But it isn't the person you think.\"",
				"They are gone before you can ask another question."
			])
		_update_city_objective()
		SaveSystem.save_game()
		return
	if pending_choice != "cat" or GameManager.stray_helped:
		return
	pending_choice = ""
	GameManager.stray_helped = choice_index == 0
	GameManager.stray_interaction_resolved = true
	hud.dialogue_finished.connect(_hide_cat, CONNECT_ONE_SHOT)
	SaveSystem.save_game()
	if choice_index == 0:
		hud.show_dialogue([
			"You place the snack on the dry side of the pavement.",
			"After you step away, the cat eats.",
			"For a moment, the empty street feels a little less empty."
		])
	else:
		hud.show_dialogue([
			"You leave the cat to its own night.",
			"It watches you go, then disappears beneath the shelter.",
			"Not every kindness needs to become a promise."
		])

func _hide_stranger() -> void:
	world_painter.hide_stranger()

func _hide_cat() -> void:
	world_painter.hide_cat()
	var cat_interaction := get_node_or_null("StrayCat")
	if cat_interaction:
		cat_interaction.queue_free()

func _find_memory_fragment() -> void:
	if GameManager.memory_fragment_found:
		hud.show_dialogue(["The blue light is quiet now.", "Use Q or the left face button to toggle Reflection."])
		return
	GameManager.memory_fragment_found = true
	GameManager.reflection_unlocked = true
	_update_city_objective()
	SaveSystem.save_game()
	hud.show_dialogue([
		"A small blue shard lies beside the bench.",
		"Your reflection reaches for it before you do.",
		"Something inside you answers. Press Q or the left face button to see the city differently."
	])

func _inspect_underpass() -> void:
	if GameManager.chapter_one_complete:
		hud.show_dialogue(["The impossible street is quiet again.", "Your phone has no signal. It still shows one new message."])
		return
	if not GameManager.reflection_unlocked:
		hud.show_dialogue([
			"The underpass descends into a wall of darkness.",
			"Somewhere below, someone says your name."
		])
		return
	if not GameManager.reflection_active:
		hud.show_dialogue(["Only wet concrete and old posters.", "Press Q or the left face button. The blue reflection is waiting."])
		return
	_complete_chapter()

func _complete_chapter() -> void:
	world_painter.start_impossible_event()
	GameManager.chapter_one_complete = true
	_update_city_objective()
	SaveSystem.save_game()
	hud.show_dialogue([
		"The lights in every window turn on at once.",
		"Your shadow stays still when you move.",
		"Far above the street, someone waves from your apartment window.",
		"Your phone lights up: UNKNOWN: \"You are not alone.\"",
		"CHAPTER I - THE EMPTY CITY"
	])
