extends SceneTree

var failures: Array[String] = []

func _initialize() -> void:
	_validate_scene("res://scenes/main_menu.tscn")
	_validate_scene("res://scenes/apartment.tscn")
	_validate_scene("res://scenes/exterior.tscn")
	quit(1 if not failures.is_empty() else 0)

func _validate_scene(scene_path: String) -> void:
	var packed_scene := load(scene_path) as PackedScene
	if packed_scene == null:
		failures.append("Could not load " + scene_path)
		return
	var instance := packed_scene.instantiate()
	if instance == null:
		failures.append("Could not instantiate " + scene_path)
		return
	root.add_child(instance)
	instance.queue_free()
