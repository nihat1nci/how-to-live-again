extends Node

const MENU := "res://scenes/main_menu.tscn"
const ROOM := "res://scenes/apartment.tscn"
const CITY := "res://scenes/exterior.tscn"

var checks := 0
var failures := 0
var test_path: String

func _ready() -> void:
	call_deferred("_run")

func _run() -> void:
	# Keep the runner alive while the game itself changes scenes.
	reparent(get_tree().root)
	test_path = "user://htla_test_%d_%d.json" % [OS.get_process_id(), Time.get_ticks_usec()]
	SaveSystem.save_path = test_path
	get_tree().create_timer(30.0).timeout.connect(_timeout)
	_check_save_recovery()
	_clear_test_files()
	GameManager.change_scene(MENU)
	await get_tree().scene_changed
	await _play_route(true)
	await _play_route(false)
	_clear_test_files()
	print("Progression checks: %d, failures: %d" % [checks, failures])
	get_tree().quit(1 if failures else 0)

func _play_route(resume: bool) -> void:
	get_tree().current_scene._on_new_game_pressed()
	await get_tree().scene_changed
	var room := get_tree().current_scene
	_expect(room.scene_file_path == ROOM, "New Game starts in the apartment")
	_finish_dialogue(room.hud)
	await get_tree().create_timer(2.0).timeout
	_expect(room.player.can_move and not room.black_overlay.visible, "opening fade releases input")

	if resume:
		await _use_at(room, "FrozenClock", Vector2(464, 196))
		await _use_at(room, "LockedDrawer", Vector2(296, 244))
		await _use_at(room, "Window", Vector2(690, 198))
		await _use_at(room, "Television", Vector2(786, 274))
		await _use_at(room, "Refrigerator", Vector2(1155, 260))
		await _use_at(room, "Mirror", Vector2(1106, 506))
		await _use_at(room, "Notebook", Vector2(629, 455))
		await _walk_into_wall(room.player, Vector2(1100, 390), "move_right")
		_expect(room.player.position.x <= 1175.1, "the locked threshold blocks movement")
		_expect(room.get_node("ApartmentDoor").player_in_range, "the door remains in reach")
		_interact()
		_finish_dialogue(room.hud)
		_expect(not GameManager.door_unlocked, "the locked door stays shut")

	var clues := ["Phone", "Photograph"] if resume else ["Photograph", "Phone"]
	for clue in clues:
		var point := Vector2(640, 500) if clue == "Phone" else Vector2(548, 448)
		await _use_at(room, clue, point)
	_expect(GameManager.door_unlocked, "both clue orders unlock the door")
	if resume:
		await _continue_from_menu()
		room = get_tree().current_scene
		_expect(room.scene_file_path == ROOM and GameManager.door_unlocked, "Continue restores the door")
		_expect(room.player.can_move and not room.black_overlay.visible, "Continue skips the opening")

	await _use_at(room, "ApartmentDoor", Vector2(1172, 390))
	_expect(not room.player.can_move and room.black_overlay.visible, "door fade locks input")
	_interact()
	_expect(not GameManager.dialogue_active, "repeated interaction cannot restart the exit")
	await get_tree().scene_changed
	var city := get_tree().current_scene
	_expect(city.scene_file_path == CITY, "door leads to the city")
	_finish_dialogue(city.hud)
	_expect(GameManager.objective == "Reach the bus stop.", "city starts with the bus stop")
	if resume:
		await _walk_into_wall(city.player, Vector2(50, 550), "move_up")
		_expect(is_equal_approx(city.player.position.y, 484.0), "the sidewalk stops at the painted facades")
		await _use_at(city, "Payphone", Vector2(296, 511))
		await _use_at(city, "ConvenienceStore", Vector2(483, 507))
		await _use_at(city, "ClosedCafe", Vector2(1314, 527))
		await _use_at(city, "StrayCat", Vector2(1060, 558))
		_expect(city.hud.choice_active, "cat reaches the choice panel")
		city.hud.choice_two.grab_focus()
		city.hud.toggle_pause()
		_expect(city.hud.get_node("PausePanel/ResumeButton").has_focus(), "pause navigation starts on Resume")
		city.hud.toggle_pause()
		_expect(city.hud.choice_two.has_focus(), "resume restores the selected choice")
		_interact()
		_finish_dialogue(city.hud)
		await get_tree().process_frame
		_expect(city.world_painter.cat_gone and not city.has_node("StrayCat"), "resolved cat leaves the street")
		await _use_at(city, "MemoryFragment", Vector2(1190, 525))
		await _meet_stranger(city)
	else:
		await _meet_stranger(city)
		_expect(GameManager.objective.contains("park"), "stranger directs player to missing fragment")
		await _use_at(city, "MemoryFragment", Vector2(1190, 525))
	_expect(GameManager.memory_fragment_found and GameManager.reflection_unlocked, "fragment unlocks Reflection")
	_expect(not GameManager.reflection_active and not city.hud.reflection_overlay.visible, "Reflection starts off")
	_expect(GameManager.objective.contains("underpass"), "either route leads to the underpass")
	if resume:
		GameManager.set_objective("Look for the blue glimmer in the park.")
		_expect(SaveSystem.save_game(), "save stale objective fixture")
		await _continue_from_menu()
		city = get_tree().current_scene
		_expect(GameManager.objective.contains("underpass"), "Continue repairs stale city objectives")
	await _use_at(city, "UnderpassEcho", Vector2(1510, 540))
	_expect(not GameManager.chapter_one_complete, "inactive Reflection cannot finish Chapter I")
	if resume:
		var key := InputEventKey.new()
		key.physical_keycode = KEY_Q
		key.keycode = KEY_Q
		key.pressed = true
		get_viewport().push_input(key)
	else:
		var button := InputEventJoypadButton.new()
		button.button_index = JOY_BUTTON_X
		button.pressed = true
		get_viewport().push_input(button)
	_expect(GameManager.reflection_active and city.hud.reflection_overlay.visible, "manual Reflection input works")
	await _use_at(city, "UnderpassEcho", Vector2(1510, 540))
	_expect(GameManager.chapter_one_complete, "active Reflection finishes Chapter I")
	await _continue_from_menu()
	_expect(GameManager.chapter_one_complete and GameManager.objective == "Chapter I complete.", "ending survives Continue")
	_expect(not GameManager.reflection_active, "temporary Reflection mode is cleared on load")
	get_tree().current_scene.hud._on_main_menu_pressed()
	await get_tree().scene_changed

func _continue_from_menu() -> void:
	get_tree().current_scene.hud.toggle_pause()
	get_tree().current_scene.hud._on_main_menu_pressed()
	await get_tree().scene_changed
	_expect(not get_tree().current_scene.continue_button.disabled, "Continue is available")
	GameManager.reset_milestone_state()
	get_tree().current_scene._on_continue_pressed()
	await get_tree().scene_changed

func _walk_into_wall(player: CharacterBody2D, start: Vector2, action: String) -> void:
	player.position = start
	Input.action_press(action)
	for frame in 60:
		await get_tree().physics_frame
	Input.action_release(action)
	player.velocity = Vector2.ZERO

func _meet_stranger(city: Node) -> void:
	await _use_at(city, "BusStop", Vector2(830, 525))
	_expect(city.hud.choice_active, "stranger offers a choice")
	city.hud._on_choice_one_pressed()
	_finish_dialogue(city.hud)
	_expect(GameManager.mysterious_person_met, "stranger encounter is recorded")

func _use_at(location: Node, target: String, point: Vector2) -> void:
	location.player.position = point
	for frame in 3:
		await get_tree().physics_frame
	_expect(location.get_node(target).player_in_range, target + " is in range")
	_expect(location.player._nearest() == location.get_node(target), target + " is the selected interaction")
	_interact()
	_expect(GameManager.dialogue_active, target + " responds to interaction")
	_finish_dialogue(location.hud)

func _interact() -> void:
	var event := InputEventAction.new()
	event.action = "interact"
	event.pressed = true
	get_viewport().push_input(event)

func _finish_dialogue(hud: CanvasLayer) -> void:
	for i in 16:
		if not hud.dialogue_active or hud.choice_active:
			return
		_interact()
	_expect(false, "dialogue did not finish")

func _check_save_recovery() -> void:
	_expect(SaveSystem.available_save_path().is_empty(), "no save on first launch")
	_write_fixture('{"phone_read":true,"photograph_seen":true,"objective":"Old task"}')
	_expect(SaveSystem.load_game() and GameManager.door_unlocked, "legacy clues restore the door")
	_expect(GameManager.current_scene_path == ROOM, "old saves default to the apartment")
	_expect(SaveSystem.save_game(), "legacy save upgrades successfully")
	GameManager.current_scene_path = CITY
	_expect(SaveSystem.save_game(), "a second write rotates the backup")
	_write_fixture('{"truncated":')
	_expect(SaveSystem.available_save_path() == test_path + ".bak", "a corrupt primary falls back to backup")
	var menu := preload("res://scenes/main_menu.tscn").instantiate()
	add_child(menu)
	_expect(not menu.continue_button.disabled and menu.continue_button.text == "Continue from backup", "menu identifies recovery")
	menu.free()
	_expect(SaveSystem.load_game() and GameManager.current_scene_path == ROOM, "previous valid checkpoint survives")
	_expect(SaveSystem.save_game(), "a recovered game can save again")
	_clear_test_files()
	for invalid in ['{}', '{"phone_read":1,"photograph_seen":true,"objective":""}',
			'{"phone_read":false,"photograph_seen":false,"objective":"","version":42}',
			'{"phone_read":false,"photograph_seen":false,"objective":"","current_scene_path":"res://tests/progression_test.tscn"}']:
		_write_fixture(invalid)
		_expect(not SaveSystem.load_game() and GameManager.door_unlocked, "invalid save rejected without modifying state")

func _write_fixture(value: String) -> void:
	var file := FileAccess.open(test_path, FileAccess.WRITE)
	file.store_string(value)
	file.close()

func _clear_test_files() -> void:
	for suffix in ["", ".bak", ".tmp"]:
		if FileAccess.file_exists(test_path + suffix):
			DirAccess.remove_absolute(test_path + suffix)

func _timeout() -> void:
	_clear_test_files()
	push_error("Progression test timed out before reaching the end.")
	get_tree().quit(1)

func _expect(condition: bool, message: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		push_error(message)
