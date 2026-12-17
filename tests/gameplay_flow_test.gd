extends Node

var failures: Array[String] = []
var selected_choice: int = -1
var objective_signal_count: int = 0
var mouse_interaction_count: int = 0

func _ready() -> void:
	call_deferred("_run")

func _run() -> void:
	_expect(int(ProjectSettings.get_setting("display/window/size/window_width_override")) == 1280, "default window width is comfortable for windowed play")
	_expect(int(ProjectSettings.get_setting("display/window/size/window_height_override")) == 720, "default window height is comfortable for windowed play")
	_expect(int(ProjectSettings.get_setting("display/window/size/mode")) == 0, "game starts windowed")
	_expect(bool(ProjectSettings.get_setting("display/window/size/resizable")), "game window can be resized")
	_expect(InputMap.has_action("reflect"), "reflection ability has a key binding")
	_expect(InputMap.action_get_events("move_up").size() >= 2, "movement supports keyboard and controller")
	var enter_event := InputEventKey.new()
	enter_event.keycode = KEY_ENTER
	enter_event.physical_keycode = KEY_ENTER
	enter_event.pressed = true
	_expect(enter_event.is_action("interact"), "Enter is mapped to interaction")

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

	_expect(hud.get_node_or_null("PausePanel/WindowModeButton") != null, "pause menu provides a fullscreen toggle")
	_expect(hud.get_node_or_null("PausePanel/MinimizeButton") != null, "pause menu provides a minimize control")
	hud.show_dialogue(["First line", "Second line"])
	_expect(GameManager.dialogue_active, "dialogue blocks player input")
	_expect(hud.dialogue_label.text == "First line", "dialogue starts with the first line")
	hud.dialogue_label.visible_characters = -1
	hud._unhandled_input(enter_event)
	_expect(hud.dialogue_label.text == "Second line", "one confirm advances one line")
	hud.dialogue_label.visible_characters = -1
	hud._unhandled_input(enter_event)
	_expect(not GameManager.dialogue_active, "dialogue releases input at the end")

	hud.show_dialogue(["Click to continue"])
	var click_event := InputEventMouseButton.new()
	click_event.button_index = MOUSE_BUTTON_LEFT
	click_event.pressed = true
	hud._on_dialogue_panel_gui_input(click_event)
	_expect(hud.dialogue_label.visible_characters == -1, "mouse click reveals a typing dialogue line")
	hud._on_dialogue_panel_gui_input(click_event)
	_expect(not GameManager.dialogue_active, "mouse click advances completed dialogue")

	hud.show_phone_message("UNKNOWN", "A test message.")
	_expect(hud.phone_panel.visible and GameManager.dialogue_active, "phone message opens as a modal card")
	hud.phone_message.visible_characters = -1
	hud._on_phone_panel_gui_input(click_event)
	_expect(not hud.phone_panel.visible and not GameManager.dialogue_active, "mouse click dismisses the phone message")

	hud.choice_selected.connect(_on_choice_selected)
	hud.show_choices("Choose", ["Stay", "Go"])
	_expect(hud.choice_panel.visible, "choice panel opens")
	hud._on_choice_two_pressed()
	_expect(selected_choice == 1, "choice buttons emit the selected option")

	hud.queue_free()
	GameManager.objective_changed.disconnect(_on_objective_changed)
	GameManager.reset_milestone_state()

	var interactable := Interactable.new()
	add_child(interactable)
	interactable.interacted.connect(_on_test_interaction)
	interactable._on_input_event(get_viewport(), click_event, 0)
	_expect(mouse_interaction_count == 1, "mouse click activates an interactable")
	GameManager.dialogue_active = true
	interactable._on_input_event(get_viewport(), click_event, 0)
	_expect(mouse_interaction_count == 1, "modal state blocks world mouse interactions")
	GameManager.dialogue_active = false
	interactable.queue_free()
	await get_tree().process_frame

	var apartment_scene := load("res://scenes/apartment.tscn") as PackedScene
	var apartment := apartment_scene.instantiate()
	add_child(apartment)
	await get_tree().process_frame
	_expect(apartment.get_node_or_null("Player") != null, "apartment creates the player")
	_expect(apartment.get_node_or_null("HUD") != null, "apartment creates its HUD")
	_expect(GameManager.dialogue_active, "apartment starts with its opening sequence")
	var phone := apartment.get_node_or_null("Phone") as Interactable
	_expect(phone != null, "apartment creates the phone interaction")
	var photograph := apartment.get_node_or_null("Photograph") as Interactable
	_expect(photograph != null, "apartment creates a dedicated photograph interaction")
	await get_tree().physics_frame
	_expect(phone != null and phone.player_in_range, "player starts within reach of the phone")
	var apartment_player := apartment.get_node_or_null("Player") as CharacterBody2D
	apartment_player.position = Vector2(548, 448)
	await get_tree().physics_frame
	await get_tree().physics_frame
	_expect(photograph != null and photograph.player_in_range, "photograph can be interacted with from the front of the table")
	GameManager.dialogue_active = false
	GameManager.phone_read = true
	apartment._update_apartment_objective()
	_expect(GameManager.objective == "Inspect the photograph to open the apartment door.", "reading the phone creates a clear next objective")
	_expect(apartment.hud.objective_panel.visible, "next objective remains clearly visible in the HUD")
	_expect(apartment.room_painter.highlighted_object == "photograph", "current objective highlights the photograph")
	GameManager.photograph_seen = true
	apartment._update_apartment_objective()
	_expect(GameManager.door_unlocked and GameManager.objective == "Leave through the apartment door to reach the city.", "both clues unlock the door and update the objective")
	_expect(apartment.room_painter.highlighted_object == "", "objective target highlight clears after the door unlocks")
	GameManager.phone_read = false
	GameManager.photograph_seen = false
	GameManager.door_unlocked = false
	GameManager.set_objective("Look around the apartment.")
	apartment._update_apartment_objective()
	_expect(GameManager.objective == "Read the phone message, then inspect the photograph.", "stale save objectives recover to the current apartment task")
	_expect(apartment.room_painter.highlighted_object == "phone", "new apartment progress highlights the phone first")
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

func _on_test_interaction() -> void:
	mouse_interaction_count += 1

func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
