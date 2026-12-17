extends Node

const SAVE_PATH := "user://htla_save.json"

func save_game() -> bool:
	var data := {
		"phone_read": GameManager.phone_read,
		"photograph_seen": GameManager.photograph_seen,
		"objective": GameManager.objective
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
	return true
