extends Node

const FLAGS := [
	"phone_read", "photograph_seen", "door_unlocked", "reflection_unlocked",
	"memory_fragment_found", "stray_met", "stray_helped", "stray_interaction_resolved",
	"mysterious_person_met", "chapter_one_complete", "city_intro_seen"
]
var save_path := "user://htla_save.json"

func save_game() -> bool:
	var data := GameManager.state
	var previous := _read_save(save_path)
	if not previous.is_empty() and not previous.has("save_version") and not _preserve_legacy(save_path):
		return false

	# Only rotate a known-good checkpoint after the new file can be read back.
	var temporary := save_path + ".tmp"
	var file := FileAccess.open(temporary, FileAccess.WRITE)
	if file == null:
		push_error("Could not open temporary save file.")
		return false
	var written := file.store_string(JSON.stringify(data, "\t"))
	file.close()
	if not written or _read_save(temporary).is_empty():
		DirAccess.remove_absolute(temporary)
		push_error("Could not verify the new save.")
		return false
	if not previous.is_empty():
		if DirAccess.rename_absolute(save_path, save_path + ".bak") != OK:
			DirAccess.remove_absolute(temporary)
			push_error("Could not back up the previous save.")
			return false
	if DirAccess.rename_absolute(temporary, save_path) != OK:
		push_error("Could not install the new save. The previous checkpoint remains available.")
		return false
	return true

func _read_save(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {}
	var json := JSON.new()
	var result := json.parse(file.get_as_text())
	file.close()
	if result != OK or not json.data is Dictionary:
		return {}

	var data: Dictionary = json.data
	if not data.has("save_version"):
		return _legacy(data)
	if data.save_version != 2 or not data.get("seen_events") is Array:
		return {}
	if not data.get("choices", {}) is Dictionary or not data.get("checkpoint_id") is String:
		return {}
	if data.get("loop_index", 0) != 0 or data.get("ending_id", "") != "":
		return {}
	for id in data.seen_events:
		if not id is String or not (id.begins_with("P0") or id.begins_with("I0")):
			return {}
	return data

func _legacy(data: Dictionary) -> Dictionary:
	if not data.has_all(["phone_read", "photograph_seen", "objective"]) or not data.objective is String:
		return {}
	if data.has("version") and (data.version != 1 or not data.has_all(FLAGS) or not data.has("current_scene_path")):
		return {}
	for key in FLAGS:
		if data.has(key) and not data[key] is bool:
			return {}
	if data.get("current_scene_path", GameManager.ROOM) not in [GameManager.ROOM, GameManager.CITY]:
		return {}
	return data

func available_save_path() -> String:
	for path in [save_path, save_path + ".bak"]:
		if not _read_save(path).is_empty():
			return path
	return ""

func _preserve_legacy(path: String) -> bool:
	var archive := save_path + ".v1.bak"
	if FileAccess.file_exists(archive):
		return true
	if DirAccess.copy_absolute(path, archive) == OK:
		return true
	push_error("Could not preserve the previous save format.")
	return false

func load_game() -> bool:
	var path := available_save_path()
	if path.is_empty():
		return false
	var data := _read_save(path)
	var legacy := not data.has("save_version")
	if legacy and not _preserve_legacy(path):
		return false
	GameManager.reset_milestone_state()
	if legacy:
		_migrate(data)
	else:
		# Replay committed beats without sound, notifications or intermediate saves.
		# This also repairs missing item arrays and discards impossible later rewards.
		for id in data.seen_events:
			var branch: Variant = data.get("choices", {}).get(id, "")
			GameManager.apply_event(id, branch if branch is String else "")
		var place: String = data.checkpoint_id
		if GameManager.seen("P03.TITLE"):
			if place not in GameManager.PLACES or place == "room":
				place = "hall"
			if (place == "school" and not GameManager.chapter_one_complete) or (place == "park" and GameManager.seen("I06.PASS2") and not GameManager.chapter_one_complete):
				place = "street"
			GameManager.state.checkpoint_id = place
	GameManager.current_scene_path = GameManager.ROOM if GameManager.state.checkpoint_id == "room" else GameManager.CITY
	GameManager.refresh_objective()
	return save_game() if legacy else true

func _migrate(data: Dictionary) -> void:
	var city: bool = data.get("current_scene_path") == GameManager.CITY
	GameManager.apply_event("P01.WAKE")
	if data.photograph_seen or city:
		GameManager.apply_event("P02.PHOTO")
	if data.phone_read or city:
		for id in ["P03.BOOK", "P03.DRAWER", "P03.PHONE"]:
			GameManager.apply_event(id)
	if not city:
		return
	GameManager.apply_event("P03.TITLE")
	GameManager.state.checkpoint_id = "street"
	if data.get("stray_helped", false):
		GameManager.apply_event("I01.FOOD")
		GameManager.apply_event("I01.FEED_CAT")
	var complete: bool = data.get("chapter_one_complete", false)
	var blue: bool = data.get("memory_fragment_found", false) or complete
	if data.get("mysterious_person_met", false) or blue:
		GameManager.apply_event("I02.WARN", "legacy")
	if blue:
		GameManager.apply_event("I03.MARA")
		GameManager.apply_event("I04.SWING.FIRST")
	if complete:
		for id in ["I05.GLASS", "I05.CAFE", "I06.CALL", "I06.PASS1", "I06.PASS2", "I06.STAIRS", "I06.SCHOOL"]:
			GameManager.apply_event(id)
		GameManager.state.checkpoint_id = "school"
