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
	GameManager.apply_event("P01.WAKE")
	_expect(not GameManager.apply_event("P02.PHOTO"), "the photograph waits for the first message")
	_expect(not GameManager.apply_event("P03.BOOK"), "the notebook waits for the television")
	GameManager.apply_event("P02.TV")
	_expect(not GameManager.apply_event("P03.PHONE"), "the phone is dormant before the drawer opens")
	GameManager.apply_event("P03.BOOK")
	_expect(not GameManager.is_exit_puzzle_complete(), "the small key cannot open the front door")
	GameManager.apply_event("P03.DRAWER")
	GameManager.apply_event("P03.PHONE")
	_expect(not GameManager.is_exit_puzzle_complete(), "the message does not bypass the photograph")
	GameManager.apply_event("P02.PHOTO")
	_expect(GameManager.is_exit_puzzle_complete(), "all exit clues unlock the door")
	GameManager.refresh_objective()
	GameManager.refresh_objective()
	_expect(objective_signal_count == 1, "the derived objective is idempotent")
	for action in ["journal", "phone", "back", "skip_scene"]:
		_expect(InputMap.action_get_events(action).size() >= 2, action + " accepts keyboard and controller")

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
	_expect(not phone.player_in_range, "player wakes by the bed")
	var apartment_player := apartment.get_node_or_null("Player") as CharacterBody2D
	apartment_player.position = Vector2(548, 448)
	await get_tree().physics_frame
	await get_tree().physics_frame
	_expect(photograph != null and photograph.player_in_range, "photograph is in reach from the front of the table")
	GameManager.dialogue_active = false
	GameManager.apply_event("P01.WAKE")
	apartment._refresh()
	_expect(GameManager.objective == GameManager.t("P01.OBJECTIVE"), "first objective invites exploration")
	_expect(apartment.hud.objective_panel.visible, "next objective remains visible")
	_expect(apartment.room_painter.highlighted_object == "tv" and not apartment.get_node("Notebook").enabled, "television has the first glint")
	GameManager.apply_event("P02.TV")
	apartment._refresh()
	_expect(apartment.room_painter.highlighted_object == "book", "TV leads to notebook")
	var book: Interactable = apartment.get_node("Notebook")
	var remote := InputEventMouseButton.new()
	remote.button_index = MOUSE_BUTTON_LEFT
	remote.pressed = true
	book._on_input_event(get_viewport(), remote, 0)
	_expect(book.require_proximity and not book.player_in_range and not GameManager.has_item("small_key"), "remote clicks cannot take the key")
	GameManager.apply_event("P03.BOOK")
	apartment._refresh()
	_expect(apartment.room_painter.highlighted_object == "drawer", "key leads to the drawer")
	GameManager.apply_event("P03.DRAWER")
	GameManager.apply_event("P03.PHONE")
	apartment._refresh()
	_expect(apartment.room_painter.highlighted_object == "photograph", "a missed photo is highlighted")
	GameManager.apply_event("P02.PHOTO")
	apartment._refresh()
	_expect(GameManager.is_exit_puzzle_complete() and apartment.room_painter.door_unlocked, "the door is lit when complete")
	_expect(apartment.room_painter.highlighted_object == "", "objective glint clears")
	apartment.queue_free()
	await get_tree().process_frame

	GameManager.apply_event("P03.TITLE")
	GameManager.state.checkpoint_id = "street"
	var exterior_scene := load("res://scenes/exterior.tscn") as PackedScene
	var exterior := exterior_scene.instantiate()
	add_child(exterior)
	await get_tree().process_frame
	_expect(exterior.get_node_or_null("Player") != null, "city creates the player")
	_expect(exterior.get_node_or_null("HUD") != null, "city creates its HUD")
	_expect(exterior.get_node_or_null("Payphone") != null, "city creates its first landmark")
	_expect(exterior.get_node_or_null("UnderpassEcho") != null, "city creates its chapter ending interaction")
	_check_motion(exterior)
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

func _check_motion(city: Node) -> void:
	var still := GameManager.still_mode
	GameManager.still_mode = false
	var rain: Node2D = city.rain
	var drop = rain.drops[0]
	drop.point = Vector2(840, 245)
	rain._process(0.04)
	_expect(drop.point.y > 245 and drop.point.x < 840, "gravity and wind move drops continuously")
	rain.reverse = true
	rain._process(0.04)
	_expect(is_equal_approx(drop.point.y, 245) and rain.rings.is_empty(), "reversing rain continues from the same point and clears ground rings")
	rain.reverse = false
	for frame in 45:
		rain._process(1.0 / 60)
	_expect(not rain.rings.is_empty() and rain.rings.size() <= 44, "rain creates a bounded number of impacts")
	var player: CharacterBody2D = city.player
	var origin := player.position
	player.play_interaction_animation(city.get_node("Car"))
	var body: Node2D = player.figure
	body._process(0.28)
	_expect(body.low_reach and body.reach_frame() == 3 and player.position == origin and body.rotation == 0, "low reach extends the hand without tipping the player")
	body._process(0.5)
	_expect(body.reach_frame() == -1, "hand returns to rest")
	player.play_interaction_animation(city.get_node("Payphone"))
	body._process(0.26)
	_expect(not body.low_reach and body.reach_frame() == 3, "payphone uses a high reach")
	GameManager.still_mode = true
	var before: Vector2 = drop.point
	rain._process(0.3)
	body._process(0.1)
	_expect(drop.point == before and body.reach_frame() == -1, "reduced motion freezes rainfall and skips the reach")
	GameManager.still_mode = still

func _on_objective_changed(_objective: String) -> void:
	objective_signal_count += 1

func _on_choice_selected(choice_index: int) -> void:
	selected_choice = choice_index

func _on_test_interaction() -> void:
	mouse_interaction_count += 1

func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
