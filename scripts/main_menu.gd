extends Control

@onready var continue_button: Button = $CenterContainer/Panel/VBox/ContinueButton

func _ready() -> void:
	continue_button.disabled = not FileAccess.file_exists(SaveSystem.SAVE_PATH)

func _on_new_game_pressed() -> void:
	GameManager.reset_milestone_state()
	GameManager.change_scene("res://scenes/apartment.tscn")

func _on_continue_pressed() -> void:
	if SaveSystem.load_game():
		GameManager.change_scene(GameManager.current_scene_path)

func _on_quit_pressed() -> void:
	get_tree().quit()
