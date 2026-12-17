extends Node

const SAVE_PATH := "user://htla_save.json"

func save_game() -> bool:
	var data := {
		"phone_read": GameManager.phone_read,
		"photograph_seen": GameManager.photograph_seen,
		"objective": GameManager.objective,
		"door_unlocked": GameManager.door_unlocked,
		"reflection_unlocked": GameManager.reflection_unlocked,
		"memory_fragment_found": GameManager.memory_fragment_found,
		"stray_met": GameManager.stray_met,
		"stray_helped": GameManager.stray_helped,
		"stray_interaction_resolved": GameManager.stray_interaction_resolved,
		"mysterious_person_met": GameManager.mysterious_person_met,
		"chapter_one_complete": GameManager.chapter_one_complete,
		"city_intro_seen": GameManager.city_intro_seen,
		"current_scene_path": GameManager.current_scene_path
	}
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		push_error("Could not open save file: " + SAVE_PATH)
		return false
	file.store_string(JSON.stringify(data, "\t"))
	file.close()
	return true

func load_game() -> bool:
	if not FileAccess.file_exists(SAVE_PATH):
		return false
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		push_error("Could not read save file: " + SAVE_PATH)
		return false
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if typeof(parsed) != TYPE_DICTIONARY:
		push_error("Save file is not valid JSON object data.")
		return false
	GameManager.phone_read = bool(parsed.get("phone_read", false))
	GameManager.photograph_seen = bool(parsed.get("photograph_seen", false))
	GameManager.objective = str(parsed.get("objective", ""))
	GameManager.door_unlocked = bool(parsed.get("door_unlocked", GameManager.is_exit_puzzle_complete()))
	GameManager.reflection_unlocked = bool(parsed.get("reflection_unlocked", false))
	GameManager.memory_fragment_found = bool(parsed.get("memory_fragment_found", false))
	GameManager.stray_met = bool(parsed.get("stray_met", false))
	GameManager.stray_helped = bool(parsed.get("stray_helped", false))
	GameManager.stray_interaction_resolved = bool(parsed.get("stray_interaction_resolved", false))
	GameManager.mysterious_person_met = bool(parsed.get("mysterious_person_met", false))
	GameManager.chapter_one_complete = bool(parsed.get("chapter_one_complete", false))
	GameManager.city_intro_seen = bool(parsed.get("city_intro_seen", false))
	GameManager.current_scene_path = str(parsed.get("current_scene_path", "res://scenes/apartment.tscn"))
	return true
