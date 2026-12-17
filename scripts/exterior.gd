extends Node2D

const PlayerScene := preload("res://scenes/player.tscn")
const HUDScene := preload("res://scenes/hud.tscn")
const PixelExteriorPainterScript := preload("res://scripts/pixel_exterior_painter.gd")

var rain_drops: Array[ColorRect] = []

func _ready() -> void:
	_setup_world()
	var player := PlayerScene.instantiate()
	player.position = Vector2(220, 430)
	player.can_move = true
	add_child(player)
	var camera := Camera2D.new()
	camera.zoom = Vector2(1.15, 1.15)
	camera.position_smoothing_enabled = true
	camera.position_smoothing_speed = 4.0
	player.add_child(camera)
	var hud := HUDScene.instantiate()
	add_child(hud)
	hud.show_dialogue(["HOW TO LIVE AGAIN"])
	hud.dialogue_finished.connect(func() -> void: pass, CONNECT_ONE_SHOT)

func _setup_world() -> void:
	var painter: Node2D = PixelExteriorPainterScript.new()
	painter.z_index = -10
	add_child(painter)
	var sky := ColorRect.new()
	sky.position = Vector2.ZERO
	sky.size = Vector2(1600, 720)
	sky.color = Color(0.035, 0.055, 0.075, 1)
	sky.z_index = -20
	add_child(sky)

	for index in range(9):
		var building := StaticBody2D.new()
		building.position = Vector2(180 + index * 170, 240)
		building.collision_layer = 1
		var height := 220.0 + float(index % 3) * 45.0
		var rect := ColorRect.new()
		rect.position = Vector2(-70, -height * 0.5)
		rect.size = Vector2(140, height)
		rect.color = Color(0.065, 0.075, 0.095, 1)
		building.add_child(rect)
		var shape := CollisionShape2D.new()
		var rectangle := RectangleShape2D.new()
		rectangle.size = Vector2(140, height)
		shape.shape = rectangle
		building.add_child(shape)
		add_child(building)

	var ground := StaticBody2D.new()
	ground.position = Vector2(800, 650)
	ground.collision_layer = 1
	var ground_rect := ColorRect.new()
	ground_rect.position = Vector2(-800, -30)
	ground_rect.size = Vector2(1600, 60)
	ground_rect.color = Color(0.055, 0.060, 0.070, 1)
	ground.add_child(ground_rect)
	var ground_shape := CollisionShape2D.new()
	var ground_collision := RectangleShape2D.new()
	ground_collision.size = Vector2(1600, 60)
	ground_shape.shape = ground_collision
	ground.add_child(ground_shape)
	add_child(ground)

	for index in range(70):
		var rain := ColorRect.new()
		rain.size = Vector2(1.5, 14)
		rain.position = Vector2(randf_range(0.0, 1280.0), randf_range(0.0, 720.0))
		rain.color = Color(0.55, 0.68, 0.78, randf_range(0.25, 0.55))
		rain.z_index = 5
		rain_drops.append(rain)
		add_child(rain)

func _process(delta: float) -> void:
	for rain in rain_drops:
		rain.position.y += 220.0 * delta
		rain.position.x -= 35.0 * delta
		if rain.position.y > 720:
			rain.position.y = -20
			rain.position.x = randf_range(0.0, 1280.0)
