extends Node

signal window_mode_changed(is_fullscreen: bool)

var _windowed_size := Vector2i(1280, 720)
var _windowed_position := Vector2i.ZERO

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if DisplayServer.get_name() == "headless" or Engine.is_embedded_in_editor():
		return
	DisplayServer.window_set_min_size(Vector2i(960, 540))
	if DisplayServer.window_get_mode() != DisplayServer.WINDOW_MODE_WINDOWED:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	_windowed_size = DisplayServer.window_get_size()
	_center_window()
	_windowed_position = DisplayServer.window_get_position()

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F11:
		toggle_fullscreen()
		get_viewport().set_input_as_handled()

func toggle_fullscreen() -> void:
	if Engine.is_embedded_in_editor():
		return
	if is_fullscreen():
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		DisplayServer.window_set_size(_windowed_size)
		DisplayServer.window_set_position(_windowed_position)
		window_mode_changed.emit(false)
		return
	var current_mode := DisplayServer.window_get_mode()
	if current_mode == DisplayServer.WINDOW_MODE_WINDOWED:
		_windowed_size = DisplayServer.window_get_size()
		_windowed_position = DisplayServer.window_get_position()
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	window_mode_changed.emit(true)

func minimize_window() -> void:
	if Engine.is_embedded_in_editor():
		return
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_MINIMIZED)
	window_mode_changed.emit(false)

func is_fullscreen() -> bool:
	var current_mode := DisplayServer.window_get_mode()
	return current_mode == DisplayServer.WINDOW_MODE_FULLSCREEN or current_mode == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN

func _center_window() -> void:
	var screen_index := DisplayServer.window_get_current_screen()
	var screen_position := DisplayServer.screen_get_position(screen_index)
	var screen_size := DisplayServer.screen_get_size(screen_index)
	var window_size := DisplayServer.window_get_size()
	var centered_offset := Vector2i(
		int((screen_size.x - window_size.x) / 2.0),
		int((screen_size.y - window_size.y) / 2.0)
	)
	DisplayServer.window_set_position(screen_position + centered_offset)
