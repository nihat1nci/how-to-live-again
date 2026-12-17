extends Node

signal objective_changed(objective: String)

var phone_read: bool = false
var photograph_seen: bool = false
var objective: String = ""
var paused: bool = false

func reset_milestone_state() -> void:
	phone_read = false
	photograph_seen = false
	objective = ""

func set_objective(value: String) -> void:
	objective = value
	objective_changed.emit(objective)

func is_exit_puzzle_complete() -> bool:
	return phone_read and photograph_seen

func change_scene(scene_path: String) -> void:
	get_tree().change_scene_to_file(scene_path)

