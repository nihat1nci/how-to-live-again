extends Node

const FORMAT_VERSION := 1
const SCENES := ["res://scenes/apartment.tscn", "res://scenes/exterior.tscn"]
const FLAGS := [
	"phone_read", "photograph_seen", "door_unlocked", "reflection_unlocked",
	"memory_fragment_found", "stray_met", "stray_helped", "stray_interaction_resolved",
	"mysterious_person_met", "chapter_one_complete", "city_intro_seen"
]

var save_path := "user://htla_save.json"

func save_game() -> bool:
	var data := {
		"version": FORMAT_VERSION,
		"objective": GameManager.objective,
		"current_scene_path": GameManager.current_scene_path
	}
	for key in FLAGS:
		data[key] = GameManager.get(key)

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
	if not _read_save(save_path).is_empty():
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

	# The first unversioned saves had just the two apartment clues and objective.
	var data: Dictionary = json.data
	if not data.has_all(["phone_read", "photograph_seen", "objective"]) or not data.objective is String:
		return {}
	if data.has("version"):
		if typeof(data.version) not in [TYPE_FLOAT, TYPE_INT] or data.version != FORMAT_VERSION:
			return {}
		if not data.has_all(FLAGS) or not data.has("current_scene_path"):
			return {}
	for key in FLAGS:
		if data.has(key) and not data[key] is bool:
			return {}
	if not data.has("current_scene_path"):
		data.current_scene_path = "res://scenes/apartment.tscn"
	if not data.current_scene_path is String or data.current_scene_path not in SCENES:
		return {}
	return data

func available_save_path() -> String:
	for path in [save_path, save_path + ".bak"]:
		if not _read_save(path).is_empty():
			return path
	return ""

func load_game() -> bool:
	var data := _read_save(save_path)
	if data.is_empty():
		data = _read_save(save_path + ".bak")
	if data.is_empty():
		return false
	GameManager.reset_milestone_state()
	for key in FLAGS:
		GameManager.set(key, data.get(key, false))
	GameManager.objective = data.objective
	GameManager.current_scene_path = data.current_scene_path
	GameManager.door_unlocked = GameManager.is_exit_puzzle_complete()
	GameManager.reflection_unlocked = GameManager.memory_fragment_found
	return true
