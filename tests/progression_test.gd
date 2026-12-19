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
	Sound.settings_path = test_path + ".cfg"
	Sound.load_levels()
	get_tree().create_timer(110.0).timeout.connect(_timeout)
	GameManager.language = 0
	_check_save_recovery()
	_check_story_migration()
	_clear_test_files()
	GameManager.change_scene(MENU)
	await get_tree().scene_changed
	await _check_audio_settings()
	for route in ["wait", "answer", "announcement"]:
		await _play_route(route)
	_clear_test_files()
	print("Progression checks: %d, failures: %d" % [checks, failures])
	get_tree().quit(1 if failures else 0)

func _check_audio_settings() -> void:
	for voice in [Sound.score, Sound.window_rain, Sound.street_rain]:
		_expect(voice.stream.loop_mode == AudioStreamWAV.LOOP_FORWARD, voice.name + " loops")
		_expect(voice.stream.loop_end > voice.stream.loop_begin, voice.name + " loop is valid")
	_expect(Sound.score.playing and Sound.window_rain.playing and not Sound.street_rain.playing, "title music and rain start")
	var menu := get_tree().current_scene
	var button := menu.get_node("Options/AudioButton") as Button
	button.pressed.emit()
	var panel: PanelContainer = menu.get_node("AudioSettings").panel
	_expect(panel.find_child("Master", true, false).has_focus() and not button.is_visible_in_tree(), "audio owns the menu focus")
	panel.find_child("Music", true, false).value = 0
	_expect(AudioServer.is_bus_mute(AudioServer.get_bus_index("Music")), "zero mutes music")
	_expect(not AudioServer.is_bus_mute(AudioServer.get_bus_index("Ambience")), "rain is independent of music")
	panel.find_child("Effects", true, false).value = 49
	panel.find_child("Done", true, false).pressed.emit()
	await get_tree().process_frame
	_expect(button.has_focus(), "audio returns focus to the menu")
	Sound.set_level("Effects", 100)
	Sound.load_levels()
	_expect(Sound.levels.Effects == 49 and Sound.levels.Music == 0, "sliders survive settings reload")
	Sound.set_level("Music", 150)
	_expect(Sound.levels.Music == 100 and not AudioServer.is_bus_mute(AudioServer.get_bus_index("Music")), "levels clamp and unmute")
	for bus in Sound.DEFAULTS:
		Sound.set_level(bus, Sound.DEFAULTS[bus])

func _check_steps(player: CharacterBody2D, clip: String) -> void:
	for frame in 3:
		await get_tree().physics_frame
	_expect(not Sound.effects[clip].playing, "standing still is silent on " + clip)
	Input.action_press("move_left")
	for frame in 16:
		await get_tree().physics_frame
	Input.action_release("move_left")
	_expect(Sound.effects[clip].playing, "walking triggers " + clip)
	player.velocity = Vector2.ZERO

func _play_route(route: String) -> void:
	var explore := route == "wait"
	GameManager.language = 1 if explore else 0
	GameManager.still_mode = route == "announcement"
	Sound.set_level("Master", 0 if GameManager.still_mode else 85)
	get_tree().current_scene._on_new_game_pressed()
	await get_tree().scene_changed
	var room := get_tree().current_scene
	_expect(room.scene_file_path == ROOM, "New Game starts in the apartment")
	_expect(Sound.effects.knock.playing and not room.player.can_move, "knock and wake up")
	_expect(room.opening.texture.region.position.y < 4 and room.opening.visible, "opening starts under the ceiling")
	_expect(room.hud.dialogue_label.position.x >= 15 and room.hud.dialogue_panel.size.x < 550, "short line stays inset")
	if route == "answer":
		_action("skip_scene")
		_expect(room.player.can_move and room.room_camera.zoom == Vector2.ONE * 0.75, "skip restores overhead view")
	else:
		for line in room.OPENING.size() - 1:
			room.hud.advance_dialogue()
		_expect(room.opening.texture.region.position.y > 400, "sitting view follows the crack")
	_finish_dialogue(room.hud)
	_expect(room.player.can_move and GameManager.objective == GameManager.t("P01.OBJECTIVE"), "wake releases movement")
	_expect(room.hud.tip_key in ["HUD.HELP", "HUD.PAD"] and room.hud.tip_seconds > 0, "short guide appears after waking or skipping")
	_expect(not GameManager.t("J.START").contains("Elias"), "name withheld before swing")
	_expect(room.hud.minimap._target() == "Television" and not room.get_node("Notebook").enabled, "TV is the first required interaction")
	_expect(not GameManager.apply_event("I06.CHILD") and not GameManager.can_enter("park"), "prelude cannot bypass the city")
	if explore:
		await _check_steps(room.player, "wood_0")
		await _walk_into_wall(room.player, Vector2(1100, 390), "move_right")
		_expect(room.player.position.x <= 1175.1, "locked threshold blocks movement")
		_interact()
		_expect(room.hud.dialogue_label.text == GameManager.t("P03.HOOK"), "early door hint")
		_finish_dialogue(room.hud)
		await _use_at(room, "LockedDrawer", Vector2(296, 244))
		_expect(not GameManager.has_item("house_key"), "no early drawer reward")
		await _blocked(room, "Phone", Vector2(652, 542))
		_expect(not GameManager.has_item("phone"), "no early message")
		await _use_at(room, "Mirror", Vector2(406, 248))
		await _use_at(room, "Mirror", Vector2(406, 248))
		_expect(GameManager.state.seen_events.count("P02.MIRROR") == 1, "mirror lag is one-shot")
		await _walk_into_wall(room.player, Vector2(406, 287), "move_up")
		_expect(is_equal_approx(room.player.position.y, 239.0), "vanity footprint")
		_expect(not room.player.test_move(Transform2D(0.0, Vector2(1106, 507)), Vector2(0, 123)), "old sink is clear")
		await _use_at(room, "Calendar", Vector2(156, 508))
		await _use_at(room, "Cup", Vector2(582, 452))
		await _use_at(room, "Plates", Vector2(995, 259))
		await _use_at(room, "Note", Vector2(1079, 260))
		await _use_at(room, "Refrigerator", Vector2(1155, 260))
		room.player.position = Vector2(770, 276)
		await get_tree().process_frame
		await get_tree().process_frame
		_expect(GameManager.dialogue_active and not GameManager.seen("P02.TV"), "crossing triggers the TV without committing unread lines")
		_finish_dialogue(room.hud)
		_expect(GameManager.seen("P02.TV"), "finished TV lines unlock the notebook")
		await _use_at(room, "FrozenClock", Vector2(532, 196))
		await _use_at(room, "Window", Vector2(690, 198))
		await _use_at(room, "Television", Vector2(786, 274))
		_expect(Sound.effects.static.playing, "TV hiss")
	else:
		if route == "announcement":
			await _at(room, "Mirror", Vector2(406, 248))
			_interact()
			_interact()
			_expect(room.hud.dialogue_label.text == GameManager.t("P02.PRINT"), "silent still mode uses the handprint")
			_finish_dialogue(room.hud)
		await _blocked(room, "Photograph", Vector2(530, 449))
		await _blocked(room, "Notebook", Vector2(633, 450))
		room.player.position = Vector2(770, 276)
		await get_tree().process_frame
		await get_tree().process_frame
		_finish_dialogue(room.hud)
	_expect(room.hud.minimap._target() == "Notebook" and not room.get_node("Photograph").enabled, "TV leads to book before photo")
	await _use_at(room, "Notebook", Vector2(633, 450))
	_expect(GameManager.has_item("small_key") and not GameManager.is_exit_puzzle_complete(), "distinct keys")
	await _use_at(room, "LockedDrawer", Vector2(296, 244))
	_expect(GameManager.has_item("house_key") and GameManager.has_item("ticket"), "drawer grants both objects")
	_expect(Sound.effects.buzz.playing, "the drawer triggers the phone")
	await _use_at(room, "Phone", Vector2(650, 545))
	_expect(GameManager.seen("P03.PHONE"), "first message read")
	_action("phone")
	_expect(room.hud.phone_active and room.hud.phone_message.text == GameManager.t("HUD.NO_MSG"), "cleared phone screen")
	_action("back")
	_action("journal")
	_expect(room.hud.journal.visible and "P03.PHONE" in room.hud.journal.entries, "first message remains in the journal")
	_action("journal")
	_expect(not GameManager.is_exit_puzzle_complete() and room.hud.minimap._target() == "Photograph", "message leads to photo")
	await _at(room, "Photograph", Vector2(530, 449))
	_interact()
	_expect(room.hud.memory_image.visible and room.hud.memory_image.texture.atlas == preload("res://assets/art/keepsakes.png") and room.hud.memory_image.texture.region.position.y > 460, "prologue shows the damaged photograph, never the revealed face")
	_finish_dialogue(room.hud)
	_expect(not room.hud.memory_image.visible, "put away the photograph before leaving")
	if explore:
		await _continue_from_menu()
		room = get_tree().current_scene
		_expect(room.player.can_move and not room.black_overlay.visible, "continue skips opening")
	_expect(GameManager.is_exit_puzzle_complete(), "all four items restore the door")
	await _use_at(room, "ApartmentDoor", Vector2(1172, 390))
	_expect(not room.player.can_move and Sound.effects.door.playing, "exit locks input during title")
	_interact()
	await get_tree().scene_changed
	var city := get_tree().current_scene
	_expect(city.place == "hall" and GameManager.state.seen_events.count("P03.TITLE") == 1, "one title and seven-door hall")
	if explore:
		await _use_at(city, "Radio", Vector2(198, 413))
		await _use_at(city, "Bags", Vector2(680, 410))
		await _use_at(city, "Noticeboard", Vector2(891, 394))
		_expect(GameManager.has_item("number"), "board provides number")
	city = await _move_to(city, "Downstairs", Vector2(890, 464), "street")
	_expect(not city.get_node("ClosedCafe").enabled and not city.get_node("Napkin").enabled and not city.get_node("Payphone").enabled and not city.get_node("UnderpassEcho").enabled, "street clues wait for their story beats")
	await _blocked(city, "UnderpassEcho", Vector2(1518, 537))
	await _blocked(city, "Payphone", Vector2(296, 523))
	if explore:
		await _check_steps(city.player, "wet_0")
		await _walk_into_wall(city.player, Vector2(50, 550), "move_up")
		_expect(is_equal_approx(city.player.position.y, 484.0), "sidewalk collision")
		_expect(not Sound.window_rain.playing and Sound.street_rain.playing, "outdoor rain replaces indoor rain")
		await _use_at(city, "Car", Vector2(581, 650))
		city = await _move_to(city, "ConvenienceStore", Vector2(485, 512), "market")
		await _use_at(city, "Checkout", Vector2(662, 415))
		_expect(GameManager.seen("I01.CALL"), "lost phone rings at the checkout")
		await _use_at(city, "StrayCat", Vector2(364, 415))
		city.hud._on_choice_one_pressed()
		_finish_dialogue(city.hud)
		_expect(not GameManager.seen("I01.FEED_CAT"), "food alone does not earn trust")
		Input.action_press("move_right")
		for frame in 51:
			await get_tree().physics_frame
		Input.action_release("move_right")
		_finish_dialogue(city.hud)
		_expect("cat_trust" in GameManager.state.world_flags, "stepping away builds trust")
		_expect(city.world_painter.feeding and not city.get_node("StrayCat").enabled, "cat walks before follow is offered")
		await get_tree().create_timer(3.6).timeout
		_expect(is_equal_approx(city.world_painter.cat_x, 223.0) and not city.world_painter.feeding, "cat finishes eating and leaves the bowl")
		await _use_at(city, "StrayCat", Vector2(219, 414))
		city = await _move_to(city, "ShopExit", Vector2(900, 431), "street")
	if route == "announcement":
		await _use_at(city, "ParkGate", Vector2(1080, 535))
	else:
		await _use_at(city, "BusStop", Vector2(808, 525))
	_expect(city.hud.choice_active and city.hud.conversation.visible and city.hud.conversation.partner == "stranger", "both approaches keep the stranger visible during the choice")
	if explore:
		city.hud.choice_two.grab_focus()
		city.hud.toggle_pause()
		_expect(city.hud.get_node("PausePanel/ResumeButton").has_focus(), "pause focuses Resume")
		var audio := city.hud.get_node("PausePanel/AudioButton") as Button
		audio.pressed.emit()
		_action("pause")
		_expect(GameManager.paused and audio.has_focus(), "closing audio preserves pause")
		city.hud.toggle_pause()
		_expect(city.hud.choice_two.has_focus(), "resume restores selected branch")
	_interact()
	_finish_dialogue(city.hud)
	_expect(GameManager.state.choices.get("I02.WARN") == ("bus" if explore else "park"), "branch and warning persist")
	city = await _move_to(city, "ParkGate", Vector2(1081, 534), "park")
	await _blocked(city, "Swing", Vector2(803, 421))
	_expect(not GameManager.reflection_unlocked, "swing requires meeting Mara")
	await _use_at(city, "Mara", Vector2(356, 426))
	_expect(city.hud.choice_active and city.hud.conversation.speaker == "Mara" and GameManager.t("I03.OFFER").contains(city.hud.choice_label.text), "Mara offers optional help after the introduction")
	if route == "answer":
		city.hud._on_choice_one_pressed()
		_finish_dialogue(city.hud)
		_expect(city.hud.minimap._target() == "Board" and GameManager.objective == GameManager.t("I03.BOARD_TASK"), "accepted bench task matches the map")
		await _blocked(city, "Swing", Vector2(803, 421))
		await _use_at(city, "Board", Vector2(475, 428))
		_expect(city.get_node("Swing").enabled and GameManager.life_count() == 1, "keeping the promise releases the swing")
	else:
		city.hud._on_choice_two_pressed()
	if explore:
		await _use_at(city, "Board", Vector2(475, 428))
		await _use_at(city, "Cart", Vector2(124, 409))
		_expect(city.hud.minimap._target() == "Beds" and GameManager.objective == GameManager.t("I03.WATER_TASK"), "map guides the coupling to the tap")
		await _blocked(city, "Swing", Vector2(803, 421))
		await _use_at(city, "Beds", Vector2(630, 422))
		_expect(city.hud.minimap._target() == "Swing" and GameManager.pending_park_task().is_empty(), "return to swing after optional chores")
		await _use_at(city, "Tea", Vector2(245, 424))
		await _use_at(city, "Tea", Vector2(245, 424))
		_expect(GameManager.life_count() == 4 and city.get_node("Coffee").enabled, "four unique activities")
		await _use_at(city, "Coffee", Vector2(555, 466))
	elif route == "announcement":
		_expect(GameManager.life_count() == 0, "declining optional help leaves the main route open")
	await _at(city, "Swing", Vector2(805, 431))
	_interact()
	_expect(city.memory and not city.player.can_move and Sound.memory_active, "memory locks input and lowers rain")
	if route == "answer":
		_action("pause")
		city.hud._on_save_pressed()
		var saves: Node = city.hud.get_node("SaveSlots")
		saves.slots[3].pressed.emit()
		_expect(SaveSystem.slot_info(3).get("place") == "park", "mid-memory save belongs to its manual slot")
		saves.done.pressed.emit()
		_expect(GameManager.paused and not GameManager.reflection_unlocked, "pause cannot complete the swing")
		city.hud._on_main_menu_pressed()
		await get_tree().scene_changed
		var title := get_tree().current_scene
		title.get_node("Options/LoadButton").pressed.emit()
		title.get_node("SaveSlots").slots[3].pressed.emit()
		await get_tree().scene_changed
		city = get_tree().current_scene
		_expect(city.place == "park" and city.player.can_move and not city.memory and not GameManager.reflection_unlocked, "mid-memory save resumes before the award")
		await _at(city, "Swing", Vector2(805, 431))
		_interact()
		_action("skip_scene")
	else:
		_finish_dialogue(city.hud)
	_expect(GameManager.reflection_unlocked and GameManager.t("J.START").contains("Elias") and city.player.can_move, "name and blue return together")
	city.hud.show_notes()
	city.hud.journal.guide.pressed.emit()
	_expect(city.hud.journal.note.text.contains(GameManager.t("J.FOCUS")), "journal explains focus after the swing")
	city.hud.journal.close.pressed.emit()
	_expect(GameManager.objective == GameManager.t("I04.LEAVE_PARK") and city.hud.minimap._target() == "ParkExit", "route to café begins at park exit")
	_expect("park_call" in GameManager.state.memories and GameManager.state.ending_id.is_empty(), "memory is not an ending")
	if explore:
		_interact()
		city.hud._on_choice_two_pressed()
		_action("skip_scene")
		await _use_at(city, "Mara", Vector2(356, 422))
		_expect(GameManager.seen("I04.NAME"), "optional name return")
		await _continue_from_menu()
		city = get_tree().current_scene
		_expect(city.place == "park" and not city.memory and city.player.can_move, "restored at park checkpoint")
	_expect(GameManager.state.memories.count("park_call") == 1 and GameManager.state.abilities.count("blue") == 1 and GameManager.state.seen_events.count("I04.SWING.FIRST") == 1, "swing is idempotent")
	city = await _move_to(city, "ParkExit", Vector2(54, 468), "street")
	_expect(GameManager.objective == GameManager.t("I04.OBJECTIVE"), "street objective identifies café window")
	await _use_at(city, "ClosedCafe", Vector2(1309, 518))
	_expect(not GameManager.seen("I05.GLASS"), "blue focus required")
	_blue(explore)
	await _blocked(city, "Napkin", Vector2(1403, 517))
	_expect(not GameManager.seen("I05.CAFE"), "phone before napkin")
	await _use_at(city, "ClosedCafe", Vector2(1308, 515))
	await _use_at(city, "Napkin", Vector2(1403, 517))
	_expect("window_bird" in GameManager.state.memories, "café drawing stored")
	if route != "announcement":
		if route == "answer":
			await get_tree().create_timer(7.8).timeout
			_expect(city.rings == 1 and not GameManager.seen("I06.ARROW"), "walking to the booth does not spend the wait choice")
		if explore:
			await _at(city, "Payphone", Vector2(296, 523))
			await get_tree().create_timer(4.9).timeout
			_expect(GameManager.seen("I06.ARROW"), "third ring shows arrow")
		await _use_at(city, "Payphone", Vector2(296, 523))
	await _use_at(city, "UnderpassEcho", Vector2(1518, 537))
	_expect(GameManager.state.choices.get("I06.CALL") == route, "phone route " + route)
	_expect(GameManager.seen("I06.PASS1") and GameManager.seen("I01.CAR") == explore, "first crossing keeps car state")
	_expect(GameManager.crossing == 1 and city.get_node("HallDoor").position.x == 944 and city.get_node("ParkGate").enabled, "first crossing moves the building while keeping the park")
	_expect(not city.get_node("Payphone").enabled and not city.get_node("Napkin").enabled, "finished clues cannot restart")
	if explore:
		city = await _move_to(city, "ConvenienceStore", Vector2(485, 512), "market")
		_expect(GameManager.seen("I06.MARKET") and GameManager.crossing == 1 and city.hud.dialogue_active, "market reacts to the passing years")
		_finish_dialogue(city.hud)
		city = await _move_to(city, "ShopExit", Vector2(900, 431), "street")
		city = await _move_to(city, "HallDoor", Vector2(946, 516), "hall")
		city = await _move_to(city, "Downstairs", Vector2(890, 465), "street")
		_expect(absf(city.player.position.x - 944) < 2, "return uses moved entrance")
		await _continue_from_menu()
		city = get_tree().current_scene
		_expect(GameManager.crossing == 1 and GameManager.seen("I01.CAR") and city.player.position.x == 752, "restore keeps the aged car and first crossing position")
	await _use_at(city, "UnderpassEcho", Vector2(1518, 537))
	_expect(city.rain.reverse and not city.get_node("ParkGate").enabled and not GameManager.reflection_active, "second crossing hides park and reverses rain")
	_expect(GameManager.crossing == 2 and not GameManager.can_enter("park"), "second crossing closes the park at the travel layer")
	await _use_at(city, "UnderpassEcho", Vector2(1518, 537))
	_expect(not GameManager.seen("I06.STAIRS"), "side stairs require reflection")
	_blue(not explore)
	await _at(city, "UnderpassEcho", Vector2(1518, 537))
	_interact()
	await get_tree().create_timer(0.6).timeout
	_expect(city.player.position.x <= 1460 if not GameManager.still_mode else city.player.position.x >= 1510, "stair reveal clears sightline unless motion is disabled")
	_finish_dialogue(city.hud)
	_expect(GameManager.seen("I06.STAIRS"), "side stairs revealed without a third crossing")
	_expect(("pawprints" in GameManager.state.world_flags) == explore, "pawprints require following the cat")
	city = await _move_to(city, "UnderpassEcho", Vector2(1518, 537), "school")
	_finish_dialogue(city.hud)
	_expect(GameManager.chapter_one_complete and GameManager.seen("I06.CHILD") and GameManager.state.ending_id == "", "school window ends Chapter I only")
	_expect(city.hud.minimap._target() == "SchoolDoor" and GameManager.objective == GameManager.t("I06.END"), "school door replaces window marker")
	await _continue_from_menu()
	city = get_tree().current_scene
	_expect(city.place == "school" and not city.hud.dialogue_active and not GameManager.reflection_active, "Continue restores school without replay")
	city = await _move_to(city, "SchoolExit", Vector2(42, 430), "street")
	_expect(city.get_node("ParkGate").enabled and not city.rain.reverse and GameManager.crossing == 0 and city.hud.minimap._target() == "UnderpassEcho", "normal map restored with route back to school")
	city = await _move_to(city, "UnderpassEcho", Vector2(1518, 537), "school")
	await _school_route(city, ["wait", "answer", "announcement"].find(route))
	city = get_tree().current_scene
	city.hud._on_main_menu_pressed()
	await get_tree().scene_changed

func _school_route(city: Node, route: int) -> void:
	var lives := GameManager.life_count()
	_expect(not GameManager.can_enter("classroom") and not GameManager.can_enter("yard"), "no bypassing the school entrance")
	city = await _move_to(city, "SchoolDoor", Vector2(160, 423), "corridor")
	_finish_dialogue(city.hud)
	_expect(GameManager.seen("II01.BELL") and city.hud.minimap._target() == "ClassDoor", "first bell marks the classroom")
	await _blocked(city, "YardGate", Vector2(622, 435))
	city = await _move_to(city, "ClassDoor", Vector2(872, 432), "classroom")
	await _blocked(city, "SignedPaper", Vector2(799, 462))
	_expect(GameManager.hero_name() == "Elias", "surname still hidden")
	await _use_at(city, "Chalkboard", Vector2(440, 460))
	_expect(city.hud.minimap._target() == "SignedPaper", "the question leads to the signature")
	await _use_at(city, "SignedPaper", Vector2(799, 462))
	_expect(GameManager.hero_name() == "Elias Ward" and GameManager.state.memories.count("signature") == 1, "read signature once")
	if route == 0:
		_expect(SaveSystem.save_manual(4, city.player.position) and SaveSystem.load_game(4), "manual save at the first unanswered question")
		_expect(SaveSystem.delete_slot(4), "release the isolated school test slot")
		GameManager.change_scene(GameManager.current_scene_path)
		await get_tree().scene_changed
		city = get_tree().current_scene
		_expect(city.hud.minimap._target() == "Schoolboy" and not GameManager.dialogue_active, "resume at a pending reply")
		_expect(city.player.position.distance_to(Vector2(799, 462)) < 2.0, "classroom restores a safe manual position")
		await _use_at(city, "Schoolboy", Vector2(664, 461))
	var hud: CanvasLayer = city.hud
	_expect(hud.choice_active and hud.choice_three.visible and hud.conversation.partner == "child", "three ways to remember the seat")
	hud.buttons[route].grab_focus()
	hud.toggle_pause()
	var old_language := GameManager.language
	GameManager.language = 1 - old_language
	GameManager.language_changed.emit()
	hud.toggle_pause()
	_expect(hud.buttons[route].has_focus() and hud.choice_three.text == GameManager.t("II01.LATER"), "resume and retranslate all three options")
	_expect(hud.choice_three.get_rect().end.x <= hud.choice_panel.size.x - 20 and hud.choice_label.get_rect().end.y < hud.choice_two.position.y, "all responses fit")
	if route == 2:
		for down in [true, false]:
			var click := InputEventMouseButton.new()
			click.position = hud.choice_three.get_global_rect().get_center()
			click.button_index = MOUSE_BUTTON_LEFT
			click.pressed = down
			get_viewport().push_input(click, true)
	else:
		_interact()
	_expect(hud.conversation.visible and hud.story_keys[0] == ["II01.TELL", "II01.TURN", "II01.PENCIL"][route], "reply changes how the mark is revealed")
	_finish_dialogue(hud)
	GameManager.language = old_language
	GameManager.language_changed.emit()
	_expect(GameManager.state.choices.get("II01.TICKET") == ["unsure", "together", "later"][route] and not hud.conversation.visible, "seat choice commits at the bell")
	city = await _move_to(city, "ClassExit", Vector2(72, 460), "corridor")
	city = await _move_to(city, "YardGate", Vector2(628, 432), "yard")
	_expect(not GameManager.apply_event("II02.WHEEL") and not GameManager.apply_event("II02.MATCH", "goal"), "no wheel reward or goal out of order")
	await _use_at(city, "Ball", Vector2(445, 435))
	city.hud.buttons[1 if route == 2 else 0].pressed.emit()
	_finish_dialogue(city.hud)
	if route != 2:
		_expect(not city.get_node("Ball").enabled, "no shot before the first pass lands")
		await get_tree().create_timer(0.9).timeout
		_expect(city.hud.minimap._target() == "Ball" and not city.get_node("WheelMarks").enabled, "pass settles before the untimed choice")
		await _continue_from_menu()
		city = get_tree().current_scene
		await _use_at(city, "Ball", Vector2(323, 440))
		city.hud.buttons[route].pressed.emit()
		await get_tree().create_timer(1.6).timeout
		_expect(not city.world_painter.rolling and not city.lining_up and city.hud.conversation.visible, "kick and sit both return control to the child")
		_finish_dialogue(city.hud)
	_expect(GameManager.state.choices.get("II02.MATCH") == ["goal", "sit", "skip"][route], "goal, first pass or no game")
	_expect(GameManager.life_count() == lives + int(route != 2), "only a played pass counts once")
	await _use_at(city, "WheelMarks", Vector2(672, 428))
	await _use_at(city, "WheelMarks", Vector2(672, 428))
	_expect(GameManager.state.memories.count("wheel") == 1 and city.hud.minimap._target() == "YardExit", "wheel available once on every route")
	city = await _move_to(city, "YardExit", Vector2(162, 430), "corridor")
	_expect(city.hud.story_keys[0] == ("II02.LEFT" if route == 2 else "II02.PLAYED"), "child remembers the match")
	_finish_dialogue(city.hud)
	await _continue_from_menu()
	city = get_tree().current_scene
	_expect(city.place == "corridor" and GameManager.objective_id == "II02.END" and GameManager.state.memories.count("wheel") == 1 and GameManager.state.memories.count("signature") == 1, "Chapter II checkpoint restores without replay")
	_expect(not GameManager.apply_event("II02.PASS") and GameManager.life_count() == lives + int(route != 2), "cannot claim a skipped or duplicate activity")
	await _wing_route(city, route)

func _wing_route(city: Node, route: int) -> void:
	_expect(city.hud.minimap._target() == "Upstairs" and not GameManager.can_enter("library"), "old corridor checkpoint leads upstairs")
	city = await _move_to(city, "Upstairs", Vector2(432, 439), "upper")
	_finish_dialogue(city.hud)
	_expect(not GameManager.apply_event("II03.DESK") and not GameManager.apply_event("II03.CITY"), "photo and lesson cannot be skipped")
	await _walk_into_wall(city.player, Vector2(173, 443), "move_right")
	_expect(city.player.position.x < 216 and not city.get_node("BackStairs").enabled, "threshold is safe")
	await _use_at(city, "ClassPhoto", Vector2(98, 435))
	var model: Control = city.hud.model
	_click_button(model.assist)
	_expect(model.zoom and not GameManager.has_item("class_photo"), "enlargement alone cannot solve the photo")
	_action("reflect")
	_expect(GameManager.has_item("class_photo") and model.visible, "mirror the letters on the cup")
	model.close.pressed.emit()
	await _use_at(city, "ClassModel", Vector2(186, 438))
	_action("pause")
	_expect(GameManager.paused and model.visible, "pause remains available in the model")
	_action("pause")
	_click_button(model.options[1])
	_expect(model.wrong == 0 and GameManager.floor_count() == 0, "wrong window does not extend the floor")
	model.assist.pressed.emit()
	model.assist.pressed.emit()
	_expect(model.wrong == -1 and model.hint == 0 and GameManager.floor_count() == 0, "undo and hint never grant a piece")
	var order: Array = [[0, 3, 4], [4, 0, 3], [3, 4, 0]][route]
	for i in 2:
		model.options[order[i]].pressed.emit()
		_expect(GameManager.floor_count() == i + 1 and model.options[order[i]].disabled, "each accepted piece locks and restores one strip")
	_expect(SaveSystem.save_manual(4, city.player.position) and SaveSystem.load_game(4), "save and reload two pieces")
	GameManager.change_scene(CITY)
	await get_tree().scene_changed
	city = get_tree().current_scene
	_expect(SaveSystem.delete_slot(4) and GameManager.floor_count() == 2 and city.get_node("Gap").position.x == 1092, "two restored strips and matching collision")
	await _use_at(city, "ClassModel", Vector2(184, 440))
	model = city.hud.model
	model.options[order[2]].pressed.emit()
	_expect(GameManager.floor_count() == 3 and not GameManager.can_enter("library"), "drawing required even with all three pieces")
	if route == 1:
		await _continue_from_menu()
		city = get_tree().current_scene
	else:
		model.close.pressed.emit()
	_expect(city.hud.memory_image.visible and not city.hud.conversation.visible, "teacher flashback survives interruption")
	_finish_dialogue(city.hud)
	await _use_at(city, "CityDrawing", Vector2(742, 441))
	_expect(GameManager.seen("II03.CITY") and not GameManager.apply_event("II04.PAGE"), "two drafts unlock only the library")
	city = await _move_to(city, "BackStairs", Vector2(880, 437), "library")
	await _blocked(city, "HomeDoor", Vector2(880, 455))
	await _use_at(city, "ReturnBox", Vector2(485, 446))
	_expect(GameManager.has_item("map_copy") and city.hud.choice_active and city.hud.signatures.visible, "the map and names precede the optional back")
	city.hud.buttons[0 if route == 0 else 1].pressed.emit()
	_finish_dialogue(city.hud)
	_expect(GameManager.seen("II04.PAGE") == (route == 0), "only inspecting the reading room earns page")
	await _use_at(city, "ReturnBox", Vector2(485, 446))
	city.hud.choice_one.pressed.emit()
	_finish_dialogue(city.hud)
	_expect(city.get_node("HomeDoor").enabled and not city.get_node("ReturnBox").enabled, "returning the book opens the rear door")
	if route == 2:
		# v0.0.8 stored the street view at the library, before a kitchen existed.
		GameManager.record("II04.HOME")
		await _continue_from_menu()
		city = get_tree().current_scene
		_expect(city.place == "library" and GameManager.objective_id == "II05.ENTER", "old last checkpoint points to the house")
		city = await _move_to(city, "HomeDoor", Vector2(875, 447), "kitchen")
	else:
		await _use_at(city, "HomeDoor", Vector2(875, 447))
		await get_tree().scene_changed
		city = get_tree().current_scene
	_finish_dialogue(city.hud)
	await _continue_from_menu()
	city = get_tree().current_scene
	_expect(GameManager.seen("II04.HOME") and city.place == "kitchen" and not city.hud.dialogue_active, "resume in the house without replaying the call")
	if route != 2:
		city.hud.show_notes()
		var notes: Control = city.hud.journal
		notes._select(notes.entries.find("J.ROUTE"))
		if route == 0:
			_click_button(notes.route)
		else:
			_interact()
		_expect(city.hud.choice_active and not notes.visible, "open the journal map with mouse or keyboard")
		city.hud.choice_one.pressed.emit()
		_finish_dialogue(city.hud)
		_expect(notes.visible and notes.route.visible and GameManager.state.melody_parts.count("page") == 1, "recover or reread the back in the journal")
		_action("journal")
	_expect(GameManager.state.memories.count("signature") == 1 and GameManager.state.melody_parts.count("wheel") == 1 and GameManager.state.memories.count("page") == int(route != 2), "no duplicated memories or mandatory page")
	await _childhood_route(city, route)

func _childhood_route(city: Node, route: int) -> void:
	var lives := GameManager.life_count()
	_expect(not GameManager.can_enter("balcony") and not GameManager.apply_event("II06.SEAT"), "no shortcut to the piano")
	if route == 0:
		await _use_at(city, "Breakfast", Vector2(570, 457))
		_expect(not city.get_node("Breakfast").enabled and GameManager.has_item("breakfast_note"), "keep the optional note only once")
	elif route == 1:
		city = await _move_to(city, "LibraryDoor", Vector2(110, 456), "library")
		_expect(GameManager.objective_id == "II05.ENTER", "the previous version's home checkpoint leads back inside")
		city = await _move_to(city, "HomeDoor", Vector2(882, 451), "kitchen")
	city = await _move_to(city, "BedroomDoor", Vector2(870, 459), "bedroom")
	await _blocked(city, "Sash", Vector2(510, 440))
	await _blocked(city, "BalconyDoor", Vector2(865, 459))
	await _use_at(city, "WishList", Vector2(294, 441))
	_expect(GameManager.has_item("holiday_list") and "green" not in GameManager.state.abilities, "the list comes before the sprout")
	_check_keepsake(city.hud, "J.LIST")
	await _use_at(city, "Sash", Vector2(503, 447))
	_expect(GameManager.state.abilities.count("green") == 1 and city.hud.minimap._target() == "BalconyDoor", "green is independent of breakfast")
	city = await _move_to(city, "BalconyDoor", Vector2(891, 439), "balcony")
	await _blocked(city, "Trellis", Vector2(708, 458))
	await _blocked(city, "Courtyard", Vector2(874, 457))
	await _use_at(city, "Shoot", Vector2(267, 435))
	city.hud.choice_one.pressed.emit()
	_finish_dialogue(city.hud)
	_expect(not GameManager.seen("II05.SHOOT") and not GameManager.can_enter("arcade"), "dry branch can be retried")
	await _use_at(city, "Shoot", Vector2(267, 435))
	city.hud.choice_two.pressed.emit()
	_finish_dialogue(city.hud)
	await _continue_from_menu()
	city = get_tree().current_scene
	_expect(city.hud.minimap._target() == "Trellis" and city.get_node("Trellis").enabled, "load between green endpoints")
	await _use_at(city, "Trellis", Vector2(711, 436))
	city = await _move_to(city, "Courtyard", Vector2(883, 437), "arcade")
	await _blocked(city, "Racer", Vector2(237, 449))
	await _blocked(city, "ArcadeWindow", Vector2(891, 451))
	await _use_at(city, "Piano", Vector2(632, 455))
	_expect(city.hud.conversation.partner == "noah" and city.hud.choice_active, "Noah invites the player to sit")
	if route == 1:
		city.hud.choice_two.pressed.emit()
		_expect(not GameManager.seen("II06.SEAT") and not GameManager.dialogue_active, "sitting can be deferred")
		await _use_at(city, "Piano", Vector2(638, 445))
	city.hud.choice_one.pressed.emit()
	_finish_dialogue(city.hud)
	_expect(GameManager.seen("II06.SEAT") and not city.get_node("Racer").enabled, "listen before inspecting the strip")
	await _use_at(city, "Piano", Vector2(636, 454))
	await _use_at(city, "Piano", Vector2(636, 454))
	_expect(GameManager.state.inventory.count("music_strip") == 1 and "keys" not in GameManager.state.melody_parts and "cups" not in GameManager.state.melody_parts, "strip does not finish the music")
	_check_keepsake(city.hud, "J.STRIP")
	await _use_at(city, "Racer", Vector2(242, 458))
	_expect(city.hud.ink.comparing and not city.hud.conversation.visible and not GameManager.apply_event("II07.SECOND"), "no face or second message before matching")
	city.hud.choice_one.pressed.emit()
	_finish_dialogue(city.hud)
	_expect(city.hud.choice_active and not GameManager.seen("II07.FACE"), "ink clue allows retry")
	city.hud.choice_three.pressed.emit()
	_expect(not GameManager.dialogue_active and GameManager.objective_id == "II07.MATCH", "comparison can be put away")
	await _use_at(city, "Racer", Vector2(242, 454))
	_click_button(city.hud.choice_two)
	if route == 1:
		for i in 25:
			if city.hud.conversation.partner == "nora": break
			_interact()
		_expect(city.hud.conversation.visible and city.hud.conversation.partner == "nora" and not GameManager.seen("II07.TICKET"), "Nora speaks only after the scarf match")
		await _continue_from_menu()
		city = get_tree().current_scene
		_expect(GameManager.objective_id == "II07.FRIDAY" and city.get_node("Racer").enabled, "unfinished Friday memory resumes at the cabinet")
		await _at(city, "Racer", Vector2(240, 450))
		_interact()
	for i in 40:
		if city.hud.phone_active: break
		_interact()
	_expect(GameManager.seen("II07.FACE") and GameManager.seen("II07.TICKET") and city.hud.phone_key == "II07.FIRST", "face, Friday and first message in order")
	if route == 0:
		await _continue_from_menu()
		city = get_tree().current_scene
		_expect(city.hud.phone_key == "II07.FIRST", "unread first message survives reload")
	if city.hud.phone_message.visible_characters == 0:
		_interact()
		_expect(city.hud.phone_key == "II07.FIRST", "revealing the text does not dismiss the first message")
	_interact()
	_expect(city.hud.phone_key == "II07.SECOND" and not city.get_node("ArcadeWindow").enabled, "second message precedes the siren")
	await _continue_from_menu()
	city = get_tree().current_scene
	_expect(city.hud.phone_key == "II07.SECOND" and GameManager.state.seen_events.count("II07.FIRST") == 1, "resume at second message without repeating the first")
	_finish_dialogue(city.hud)
	await _use_at(city, "ArcadeWindow", Vector2(890, 445))
	await _continue_from_menu()
	city = get_tree().current_scene
	_expect(city.place == "arcade" and GameManager.objective_id == "II07.END" and not city.hud.dialogue_active, "end of chapter II restores without replay")
	_expect(GameManager.has_item("breakfast_note") == (route == 0) and GameManager.life_count() == lives and GameManager.state.abilities == ["blue", "green"], "optional items, no red or premature reward")
	_expect(GameManager.state.ending_id.is_empty() and GameManager.state.loop_index == 0 and GameManager.state.memories.count("nora_face") == 1, "the hospital light is not an ending")

func _check_keepsake(hud: CanvasLayer, key: String) -> void:
	hud.show_notes()
	var notes: Control = hud.journal
	notes._select(notes.entries.find(key))
	_interact()
	_expect(hud.memory_image.visible and not notes.visible, "reopen " + key)
	_finish_dialogue(hud)
	_expect(notes.visible and notes.entries[notes.page] == key, "return to " + key)
	_action("journal")

func _click_button(button: Button) -> void:
	for down in [true, false]:
		var click := InputEventMouseButton.new()
		click.position = button.get_global_rect().get_center()
		click.global_position = click.position
		click.button_index = MOUSE_BUTTON_LEFT
		click.pressed = down
		get_viewport().push_input(click, true)

func _blue(keyboard: bool) -> void:
	if keyboard:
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
	_expect(GameManager.reflection_active, "manual Reflection input")

func _action(action: String) -> void:
	var event := InputEventAction.new()
	event.action = action
	event.pressed = true
	get_viewport().push_input(event)

func _move_to(city: Node, id: String, point: Vector2, destination: String) -> Node:
	await _at(city, id, point)
	_interact()
	await get_tree().scene_changed
	var next := get_tree().current_scene
	_expect(next.place == destination, "travel to " + destination)
	var map: Control = next.hud.minimap
	var bounds := Vector2(1600, 720) if destination == "street" else Vector2(960, 540)
	_expect(map.world_size == bounds and map._project(bounds * 0.5) == map.inset.get_center() and map._project(bounds) == map.inset.end, "uncropped world projection for " + destination)
	return next

func _at(location: Node, target: String, point: Vector2) -> void:
	location.player.position = point
	for frame in 3:
		await get_tree().physics_frame
	_expect(location.get_node(target).player_in_range, target + " is in range")
	_expect(location.player._nearest() == location.get_node(target), target + " is the selected interaction")

func _blocked(location: Node, target: String, point: Vector2) -> void:
	location.player.position = point
	for frame in 3:
		await get_tree().physics_frame
	var item: Interactable = location.get_node(target)
	_expect(item.player_in_range and not item.enabled and location.player._nearest() != item, target + " is gated even in reach")
	var before := GameManager.state.duplicate(true)
	item.try_interact()
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	item._on_input_event(get_viewport(), click, 0)
	_expect(not GameManager.dialogue_active and GameManager.state == before, target + " rejects key and mouse without rewards")

func _use_at(location: Node, target: String, point: Vector2) -> void:
	await _at(location, target, point)
	_interact()
	_expect(GameManager.dialogue_active, target + " responds to interaction")
	_finish_dialogue(location.hud)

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

func _interact() -> void:
	var event := InputEventAction.new()
	event.action = "interact"
	event.pressed = true
	get_viewport().push_input(event)

func _finish_dialogue(hud: CanvasLayer) -> void:
	for i in 40:
		if not hud.dialogue_active or hud.choice_active:
			return
		_interact()
	_expect(false, "dialogue did not finish")

func _check_save_recovery() -> void:
	_expect(SaveSystem.available_save_path().is_empty(), "no save on first launch")
	_write_fixture('{"phone_read":true,"photograph_seen":true,"objective":"Old task"}')
	_expect(SaveSystem.load_game() and GameManager.is_exit_puzzle_complete(), "legacy clues restore the door")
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
		_expect(not SaveSystem.load_game() and GameManager.is_exit_puzzle_complete(), "invalid save rejected without modifying state")

func _check_story_migration() -> void:
	_clear_test_files()
	var legacy := {"version": 1, "current_scene_path": CITY, "objective": "Chapter I complete."}
	for flag in SaveSystem.FLAGS:
		legacy[flag] = not flag.begins_with("stray")
	_write_fixture(JSON.stringify(legacy))
	_expect(SaveSystem.load_game(), "v1 city migration")
	_expect(GameManager.chapter_one_complete and GameManager.state.checkpoint_id == "school", "v1 completion preserves progress")
	_expect(GameManager.life_count() == 0 and not GameManager.reflection_active, "migration fabricates no optional help")
	_expect(FileAccess.get_file_as_string(test_path + ".v1.bak") == JSON.stringify(legacy), "original save remains byte-for-byte intact")
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(test_path))
	_expect(data.save_version == 2 and not data.has("objective"), "save stores IDs instead of rendered text")
	data.seen_events = ["P01.WAKE", "P03.BOOK", "P03.BOOK", "I04.SWING.FIRST", "I06.SCHOOL"]
	data.erase("inventory")
	_write_fixture(JSON.stringify(data))
	_expect(SaveSystem.load_game() and GameManager.state.checkpoint_id == "room", "impossible school checkpoint rolls back")
	_expect(GameManager.state.inventory == ["small_key"] and not GameManager.reflection_unlocked, "replay reconstructs one key and drops illegal awards")
	data.seen_events = ["P01.WAKE", "P02.PHOTO", "P03.BOOK", "P03.DRAWER", "P03.PHONE", "P03.TITLE"]
	data.checkpoint_id = "park"
	_write_fixture(JSON.stringify(data))
	_expect(SaveSystem.load_game() and GameManager.has_item("photo") and GameManager.seen("P02.TV") and GameManager.seen("P03.TITLE"), "0.0.5 early photo and missed television migrate without losing progress")
	_expect(GameManager.state.checkpoint_id == "street", "loading cannot put the player in the park before the stranger")

func _write_fixture(value: String) -> void:
	var file := FileAccess.open(test_path, FileAccess.WRITE)
	file.store_string(value)
	file.close()

func _clear_test_files() -> void:
	if FileAccess.file_exists(SaveSystem.slot_path(3)):
		DirAccess.remove_absolute(SaveSystem.slot_path(3))
	for suffix in ["", ".bak", ".tmp", ".cfg", ".v1.bak"]:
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
