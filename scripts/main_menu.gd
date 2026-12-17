extends Control

@onready var continue_button: Button = $CenterContainer/Panel/VBox/ContinueButton

func _ready() -> void:
	var checkpoint := SaveSystem.available_save_path()
	continue_button.disabled = checkpoint.is_empty()
	if checkpoint.ends_with(".bak"):
		continue_button.text = "Continue from backup"
	$CenterContainer/Panel/VBox/NewGameButton.grab_focus()

func _on_new_game_pressed() -> void:
	GameManager.reset_milestone_state()
	GameManager.change_scene("res://scenes/apartment.tscn")

func _on_continue_pressed() -> void:
	if SaveSystem.load_game():
		GameManager.change_scene(GameManager.current_scene_path)

func _on_quit_pressed() -> void:
	get_tree().quit()
