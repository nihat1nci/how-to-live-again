extends Node

var failures: Array[String] = []
var selected_choice: int = -1
var objective_signal_count: int = 0

func _ready() -> void:
	call_deferred("_run")

func _run() -> void:
	_expect(int(ProjectSettings.get_setting("display/window/size/window_width_override")) == 1920, "window width is Full HD")
	_expect(int(ProjectSettings.get_setting("display/window/size/window_height_override")) == 1080, "window height is Full HD")
	_expect(InputMap.has_action("reflect"), "reflection ability has a key binding")
	_expect(InputMap.action_get_events("move_up").size() >= 2, "movement supports keyboard and controller")

	GameManager.reset_milestone_state()
	GameManager.objective_changed.connect(_on_objective_changed)
	GameManager.phone_read = true
	_expect(not GameManager.is_exit_puzzle_complete(), "phone alone does not open the apartment door")
	GameManager.photograph_seen = true
	_expect(GameManager.is_exit_puzzle_complete(), "phone and photograph complete the exit puzzle")
	GameManager.unlock_apartment_door()
	_expect(GameManager.door_unlocked, "completed clues unlock the apartment door")
	GameManager.unlock_apartment_door()
	_expect(objective_signal_count == 1, "door unlock is idempotent")

	var hud_scene := load("res://scenes/hud.tscn") as PackedScene
	_expect(hud_scene != null, "HUD scene loads")
	if hud_scene == null:
		get_tree().quit(1)
		return
	var hud := hud_scene.instantiate()
	add_child(hud)
	await get_tree().process_frame

	hud.show_dialogue(["First line", "Second line"])
	_expect(GameManager.dialogue_active, "dialogue blocks player input")
	_expect(hud.dialogue_label.text == "First line", "dialogue starts with the first line")
	hud.dialogue_label.visible_characters = -1
	var interact_event := InputEventAction.new()
	interact_event.action = "interact"
	interact_event.pressed = true
	hud._unhandled_input(interact_event)
	_expect(hud.dialogue_label.text == "Second line", "one confirm advances one line")
	hud.dialogue_label.visible_characters = -1
	hud._unhandled_input(interact_event)
	_expect(not GameManager.dialogue_active, "dialogue releases input at the end")

	hud.choice_selected.connect(_on_choice_selected)
	hud.show_choices("Choose", ["Stay", "Go"])
	_expect(hud.choice_panel.visible, "choice panel opens")
	hud._on_choice_two_pressed()
	_expect(selected_choice == 1, "choice buttons emit the selected option")

	hud.queue_free()
	GameManager.objective_changed.disconnect(_on_objective_changed)
	GameManager.reset_milestone_state()

	var apartment_scene := load("res://scenes/apartment.tscn") as PackedScene
	var apartment := apartment_scene.instantiate()
	add_child(apartment)
	await get_tree().process_frame
	_expect(apartment.get_node_or_null("Player") != null, "apartment creates the player")
	_expect(apartment.get_node_or_null("HUD") != null, "apartment creates its HUD")
	_expect(GameManager.dialogue_active, "apartment starts with its opening sequence")
	apartment.queue_free()
	await get_tree().process_frame

	GameManager.city_intro_seen = true
	GameManager.set_objective("Reach the bus stop.")
	var exterior_scene := load("res://scenes/exterior.tscn") as PackedScene
	var exterior := exterior_scene.instantiate()
	add_child(exterior)
	await get_tree().process_frame
	_expect(exterior.get_node_or_null("Player") != null, "city creates the player")
	_expect(exterior.get_node_or_null("HUD") != null, "city creates its HUD")
	_expect(exterior.get_node_or_null("Payphone") != null, "city creates its first landmark")
	_expect(exterior.get_node_or_null("UnderpassEcho") != null, "city creates its chapter ending interaction")
	exterior.queue_free()
	await get_tree().process_frame
	GameManager.reset_milestone_state()

	if not failures.is_empty():
		for failure in failures:
			push_error(failure)
		get_tree().quit(1)
		return
	print("Gameplay flow checks passed.")
	get_tree().quit(0)

func _on_objective_changed(_objective: String) -> void:
	objective_signal_count += 1

func _on_choice_selected(choice_index: int) -> void:
	selected_choice = choice_index

func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
