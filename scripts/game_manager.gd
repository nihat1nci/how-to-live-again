extends Node

signal objective_changed(objective: String)

var phone_read: bool = false
var photograph_seen: bool = false
var objective: String = ""
var paused: bool = false
var dialogue_active: bool = false
var door_unlocked: bool = false
var reflection_unlocked: bool = false
var reflection_active: bool = false
var memory_fragment_found: bool = false
var stray_met: bool = false
var stray_helped: bool = false
var stray_interaction_resolved: bool = false
var mysterious_person_met: bool = false
var chapter_one_complete: bool = false
var city_intro_seen: bool = false
var current_scene_path: String = "res://scenes/main_menu.tscn"

func reset_milestone_state() -> void:
	phone_read = false
	photograph_seen = false
	objective = ""
	paused = false
	dialogue_active = false
	door_unlocked = false
	reflection_unlocked = false
	reflection_active = false
	memory_fragment_found = false
	stray_met = false
	stray_helped = false
	stray_interaction_resolved = false
	mysterious_person_met = false
	chapter_one_complete = false
	city_intro_seen = false
	current_scene_path = "res://scenes/main_menu.tscn"

func set_objective(value: String) -> void:
	objective = value
	objective_changed.emit(objective)

func is_exit_puzzle_complete() -> bool:
	return phone_read and photograph_seen

func unlock_apartment_door() -> void:
	if door_unlocked:
		return
	door_unlocked = true
	set_objective("Leave through the apartment door to reach the city.")

func change_scene(scene_path: String) -> void:
	current_scene_path = scene_path
	dialogue_active = false
	paused = false
	get_tree().paused = false
	get_tree().change_scene_to_file(scene_path)
