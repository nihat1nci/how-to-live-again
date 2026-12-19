extends Node

var checks := 0
var failures := 0
var prefix: String

func _ready() -> void:
	call_deferred("_run")

func _expect(value: bool, reason: String) -> void:
	checks += 1
	if not value:
		failures += 1
		push_error(reason)

func _settle() -> void:
	for i in 4:
		await get_tree().process_frame

func _check_layout(hud: CanvasLayer) -> void:
	var previous := GameManager.language
	for language in [0, 1]:
		GameManager.language = language
		_expect(GameManager.t("INK.TICKET") == ["FRIDAY — PLATFORM 4", "CUMA — PERON 4"][language], "printed ticket is not a speaker")
		_expect(GameManager.t("INK.LIST").split("|").size() == 8 and GameManager.t("INK.STRIP").split("|").size() == 4, "all seven wishes and four music windows are present")
		var prefix_text := "Sen: “" if language else "You: “"
		_expect(GameManager.t("P03.BOOK").begins_with(prefix_text) and GameManager.t("P03.BOOK").ends_with("”"), "quote the speaker in both languages")
		for key: String in GameManager.Words.LINES:
			if not (key.begins_with("P0") or key.begins_with("I0") or key.begins_with("II0")):
				continue
			var line := GameManager.t(key)
			if line.contains(": “") or line.begins_with("[") or line.begins_with("“") or key in ["P02.BACK", "I04.CALL", "I04.VOICE", "I06.PASS2", "I06.DONE"]:
				hud.dialogue_label.text = line
				hud._layout()
				var bounds: Rect2 = hud.dialogue_label.get_rect()
				_expect(bounds.position.x >= 15 and bounds.end.x <= hud.dialogue_panel.size.x - 15 and bounds.end.y < hud.continue_label.position.y and hud.dialogue_label.get_line_count() == hud.dialogue_label.get_visible_line_count(), "dialogue bounds %d %s" % [language, key])
			elif key.ends_with("OBJECTIVE") or key.ends_with("_TASK") or key in ["I06.END", "I06.PICKUP", "I04.LEAVE_PARK", "I03.GATE"]:
				hud._on_objective_changed(line)
				_expect(hud.objective_panel.size.x <= 235 and hud.objective_label.get_line_count() == hud.objective_label.get_visible_line_count(), "objective bounds %d %s" % [language, key])
	GameManager.language = previous
	hud.say(["P01.KNOCK", "P01.CEIL", "P03.BOOK"])
	hud.dialogue_label.visible_characters = 2
	hud.advance_dialogue()
	hud.advance_dialogue()
	_expect(hud.dialogue_panel.size.y >= 80 and hud.dialogue_label.get_rect().end.y < hud.continue_label.position.y, "reserve both lines while typewriter is running")
	hud.advance_dialogue()
	hud._on_objective_changed(GameManager.objective)

func _click(control: Control, button := MOUSE_BUTTON_LEFT) -> void:
	var p := control.get_global_rect().get_center()
	for down in [true, false]:
		var event := InputEventMouseButton.new()
		event.position = p
		event.global_position = p
		event.button_index = button
		event.pressed = down
		get_viewport().push_input(event, true)

func _run() -> void:
	reparent(get_tree().root)
	prefix = "user://ui_%d_%d" % [OS.get_process_id(), Time.get_ticks_usec()]
	SaveSystem.save_path = prefix + ".json"
	Sound.settings_path = prefix + ".cfg"
	GameManager.settings_path = prefix + "_story.cfg"
	GameManager.language = 0
	GameManager.minimap_enabled = true
	GameManager.still_mode = false
	GameManager.reset_milestone_state()
	get_tree().create_timer(35.0).timeout.connect(_timeout)
	GameManager.apply_event("P01.WAKE")
	_expect(SaveSystem.save_game(), "autosave succeeds")
	var auto_hash := FileAccess.get_sha256(SaveSystem.save_path)
	_expect(not SaveSystem.save_manual(0, Vector2.ZERO) and not SaveSystem.save_manual(6, Vector2.ZERO), "autosave and invalid slot are protected")
	for slot in range(1, 6):
		_expect(SaveSystem.save_manual(slot, Vector2(225 + slot * 30, 443)), "save slot %d" % slot)
		_expect(SaveSystem.slot_info(slot).place == "room", "slot preview %d" % slot)
	for slot in range(1, 6):
		_expect(SaveSystem.load_game(slot) and GameManager.resume_position == Vector2(225 + slot * 30, 443), "independent position %d" % slot)
	_expect(FileAccess.get_sha256(SaveSystem.save_path) == auto_hash, "manual saves leave autosave intact")
	_expect(SaveSystem.save_manual(5, Vector2(470, 480)), "rotate a manual save")
	var file := FileAccess.open(SaveSystem.slot_path(5), FileAccess.WRITE)
	file.store_string("{")
	file.close()
	_expect(SaveSystem.slot_info(5).backup and SaveSystem.load_game(5) and GameManager.resume_position == Vector2(375, 443), "slot backup works")
	_expect(SaveSystem.load_game(), "autosave loads")
	GameManager.change_scene(GameManager.MENU)
	await get_tree().scene_changed
	await _settle()
	var menu := get_tree().current_scene
	_click(menu.get_node("Options/AudioButton"))
	await _settle()
	var settings := menu.get_node("AudioSettings")
	_click(settings.language)
	_expect(GameManager.language == 1 and settings.title.text == "Ayarlar", "switch language with mouse")
	_click(settings.minimap)
	_expect(not GameManager.minimap_enabled, "hide minimap")
	_click(settings.minimap)
	_click(settings.motion)
	_expect(GameManager.still_mode and GameManager.minimap_enabled, "both toggles are independent")
	_click(settings.done)
	await _settle()
	_expect(menu.get_node("Options/AudioButton").has_focus(), "settings returns focus")
	_click(menu.get_node("Options/LoadButton"))
	await _settle()
	var reader := menu.get_node("SaveSlots")
	_expect(reader.slots.size() == 6 and not reader.slots[0].disabled, "load menu has all six slots")
	_expect(not SaveSystem.delete_slot(-1) and not SaveSystem.delete_slot(6), "reject invalid delete targets")
	var other := FileAccess.get_sha256(SaveSystem.slot_path(2))
	_click(reader.delete_buttons[5])
	await _settle()
	_expect(reader.deleting and reader.pending == 5 and reader.cancel.has_focus(), "delete requests explicit confirmation with cancel selected")
	_click(reader.cancel)
	await _settle()
	_expect(SaveSystem.slot_info(5).backup and not reader.deleting, "cancel keeps recoverable saves")
	_click(reader.delete_buttons[5])
	await _settle()
	_click(reader.confirm)
	await _settle()
	_expect(not SaveSystem.slot_exists(5) and not SaveSystem.load_game(5) and reader.delete_buttons[5].disabled, "confirmed deletion removes corrupt primary and backup")
	_expect(FileAccess.get_sha256(SaveSystem.slot_path(2)) == other and FileAccess.get_sha256(SaveSystem.save_path) == auto_hash, "deleting one slot leaves other files unchanged")
	_click(reader.delete_buttons[0])
	await _settle()
	_click(reader.confirm)
	await _settle()
	_expect(menu.continue_button.disabled and reader.slots[0].disabled and not SaveSystem.slot_exists(0), "delete autosave immediately disables Continue")
	_click(reader.slots[2])
	await get_tree().scene_changed
	await _settle()
	var room := get_tree().current_scene
	_expect(room.player.position.is_equal_approx(Vector2(285, 443)), "manual load restores exact position")
	_expect(room.hud.minimap.visible and room.hud.minimap.markers.size() >= 10, "room map follows interactables")
	var map: Control = room.hud.minimap
	_expect(map.inset.size == Vector2(160, 90) and map._project(Vector2(640, 360)) == map.inset.get_center(), "apartment art and markers share a 16:9 projection")
	_expect(map._project(Vector2(400, 240)) == map.inset.position + Vector2(50, 30), "interior coordinates use the same scale on both axes")
	_expect(room.hud.tip_key.is_empty(), "loading a save does not replay onboarding")
	room.hud.show_tip("HUD.HELP", 0.25)
	await _settle()
	_expect(room.hud.hint.visible, "movement guide appears during free roam")
	room.hud._process(0.4)
	_expect(not room.hud.hint.visible and room.hud.tip_key.is_empty(), "movement guide expires")
	_check_layout(room.hud)
	GameManager.record("P01.CALENDAR")
	GameManager.record("P02.NOTE")
	await _settle()
	_click(room.hud.notes_button)
	await _settle()
	var journal: Control = room.hud.journal
	_expect(journal.visible and journal.page == 2 and not room.hud.minimap.visible, "journal opens on last note")
	_click(journal.guide)
	await _settle()
	_expect(journal.reading_guide and journal.note.text.contains("WASD") and not journal.note.text.contains("Q / X"), "guide is available before focus without spoilers")
	_expect(journal.note.get_line_count() == journal.note.get_visible_line_count(), "all controls fit the journal")
	_click(journal.guide)
	_expect(not journal.reading_guide and journal.page == 2 and journal.note.text == GameManager.t(journal.entries[2]), "return from guide preserves the selected page")
	_click(journal.index_list.get_child(0))
	_expect(journal.page == 0, "click first entry")
	_click(journal.next)
	_expect(journal.page == 1, "next page click")
	_click(journal.note, MOUSE_BUTTON_WHEEL_DOWN)
	_expect(journal.page == 2, "wheel over text turns page")
	_click(journal.previous)
	_expect(journal.page == 1, "previous page click")
	_click(journal.close)
	_expect(not journal.visible and not GameManager.dialogue_active, "close journal with mouse")
	room.hud.toggle_pause()
	await _settle()
	_click(room.hud.get_node("PausePanel/SaveButton"))
	await _settle()
	var writer: Node = room.hud.get_node("SaveSlots")
	_expect(writer.slots[0].disabled and writer.slots.size() == 6, "automatic slot is read only")
	_expect(SaveSystem.slot_exists(0), "next story event creates a new autosave")
	_click(writer.delete_buttons[3])
	await _settle()
	_click(writer.confirm)
	await _settle()
	_expect(not SaveSystem.slot_exists(3) and not writer.slots[3].disabled and GameManager.paused, "deletion in pause leaves the slot available for a new save")
	_click(writer.slots[3])
	await _settle()
	_expect(SaveSystem.slot_exists(3) and not writer.controls.visible, "save into an emptied slot")
	var hash_before := FileAccess.get_sha256(SaveSystem.slot_path(1))
	_click(writer.slots[1])
	await _settle()
	_expect(writer.controls.visible and writer.cancel.has_focus(), "overwrite needs explicit confirmation")
	_click(writer.cancel)
	_expect(FileAccess.get_sha256(SaveSystem.slot_path(1)) == hash_before, "cancel preserves the file")
	_click(writer.slots[1])
	await _settle()
	_click(writer.confirm)
	_expect(FileAccess.get_sha256(SaveSystem.slot_path(1)) != hash_before and FileAccess.get_sha256(SaveSystem.slot_path(1) + ".bak") == hash_before, "overwrite rotates backup")
	await _settle()
	_click(writer.done)
	await _settle()
	_expect(GameManager.paused and room.hud.pause_panel.visible, "save returns to pause")
	_click(room.hud.get_node("PausePanel/LoadButton"))
	await _settle()
	reader = room.hud.get_node("SaveSlots")
	_click(reader.slots[4])
	await _settle()
	_expect(GameManager.paused and reader.controls.visible, "in-game load needs confirmation")
	_click(reader.confirm)
	await get_tree().scene_changed
	await _settle()
	_expect(not GameManager.paused and not get_tree().paused and not GameManager.seen("P02.NOTE"), "load clears pause and restores the selected story")
	_expect(get_tree().current_scene.player.position == Vector2(345, 443), "load restores correct manual position")
	room = get_tree().current_scene
	room.hud.say(["P01.CAL", "P01.FRIDAY"])
	room.hud.toggle_pause()
	GameManager.set_preferences(0, false)
	room.hud.toggle_pause()
	_expect(room.hud.dialogue_label.text == GameManager.t("P01.CAL") and room.hud.dialogue_queue[0] == GameManager.t("P01.FRIDAY"), "language updates current and queued lines")
	room.hud.advance_dialogue()
	room.hud.advance_dialogue()
	room.hud.show_story_phone("P03.PHONE")
	_expect(room.hud.phone_panel.size.x <= 292 and room.hud.phone_panel.size.y < 180, "compact English message")
	GameManager.set_preferences(1, true)
	_expect(room.hud.phone_title.text.ends_with(GameManager.t("HUD.PHONE")) and room.hud.phone_panel.size.y < 180, "compact localized message and sender")
	_expect(room.hud.phone_message.text == GameManager.t("P03.PHONE"), "phone follows language")
	room.hud._advance_phone_message()
	room.hud.ask("I01.CAT", "I01.FEED", "I01.WAIT", func(_answer): pass)
	var panel: Panel = room.hud.choice_panel
	_expect(panel.position.y > 395 and panel.get_rect().end.y <= 530 and panel.size.x < 500, "Turkish choice stays near lower edge")
	GameManager.set_preferences(0, false)
	_expect(panel.position.y > 395 and panel.get_rect().end.y <= 530 and panel.size.x < 500, "English choice stays near lower edge")
	_expect(room.hud.choice_one.text == GameManager.t("I01.FEED") and room.hud.choice_two.text == GameManager.t("I01.WAIT"), "choices follow language")
	room.hud._on_choice_one_pressed()
	room.hud.say(["I02.GREET", "I02.EARLY"])
	var stage: Control = room.hud.conversation
	_expect(stage.visible and stage.partner == "stranger" and stage.speaking_side == 0, "player opens face-to-face conversation")
	room.hud.advance_dialogue()
	_expect(stage.speaking_side == 1 and stage.speaker == "Stranger" and not room.hud.dialogue_label.text.begins_with("Stranger"), "portrait and caption change together")
	GameManager.set_preferences(1, true)
	_expect(stage.speaker == "Yabancı" and room.hud.dialogue_label.text.begins_with("Bu sefer"), "line keeps its speaker on language switch")
	room.hud.advance_dialogue()
	_expect(not stage.visible, "restore the scene after the last line")
	room.hud.say(["I05.DREAM", "I05.DAY"])
	_expect(not stage.visible, "anonymous café memory does not reveal a face")
	room.hud.advance_dialogue()
	room.hud.advance_dialogue()
	GameManager.set_preferences(0, false)
	_expect(SaveSystem.save_manual(3, Vector2(580, 396)) and SaveSystem.load_game(3), "test blocked position")
	GameManager.change_scene(GameManager.ROOM)
	await get_tree().scene_changed
	await _settle()
	_expect(get_tree().current_scene.player.position.is_equal_approx(Vector2(252, 369)), "blocked manual position returns to a safe spawn")
	_finish()

func _timeout() -> void:
	_expect(false, "UI test timeout")
	_finish()

func _finish() -> void:
	for slot in SaveSystem.SLOT_COUNT:
		for suffix in ["", ".bak", ".tmp"]:
			var path: String = SaveSystem.slot_path(slot) + suffix
			if FileAccess.file_exists(path):
				DirAccess.remove_absolute(path)
	for path in [Sound.settings_path, GameManager.settings_path]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)
	print("Polish checks: %d, failures: %d" % [checks, failures])
	get_tree().quit(1 if failures else 0)
