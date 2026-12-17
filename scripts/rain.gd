extends Node2D

# A single draw list for two depths of rain, with smaller ripples on the road.
var extent := Vector2(1600, 720)
var on_title := false
var reverse := false
var elapsed := 0.0

func _process(delta: float) -> void:
	elapsed += delta
	queue_redraw()

func _draw() -> void:
	var count := 180 if on_title else 340
	for i in count:
		var depth := float(i % 7) / 6.0
		var speed := lerpf(165.0, 470.0, depth)
		var distance := elapsed * speed * (-1.0 if reverse else 1.0)
		var x := fposmod(i * 389.23 - distance * 0.16, extent.x)
		var y := fposmod(i * 117.37 + distance, extent.y + 20.0) - 20.0
		var alpha := 0.08 + depth * 0.23
		if on_title:
			alpha *= smoothstep(0.32, 0.72, x / extent.x) * 0.8
		var start := Vector2(x, y).round()
		draw_line(start, start + Vector2(-0.16, 1) * (4.0 + 11.0 * depth), Color(0.72, 0.87, 1, alpha), 1.0)
	for i in (26 if on_title else 54):
		var phase := fposmod(elapsed * (1.1 + i % 5 * 0.19) + i * 0.323, 1.0)
		var x := fposmod(i * 517.7, extent.x)
		if on_title and x < extent.x * 0.46:
			continue
		var y := extent.y * (0.79 + fposmod(i * 0.137, 0.21))
		var radius := 1.0 + phase * 9.0
		var tone := Color(0.74, 0.88, 1.0, (1.0 - phase) * 0.36)
		draw_line(Vector2(x - radius, y), Vector2(x + radius, y), tone)
		draw_line(Vector2(x - radius * 0.45, y + 2), Vector2(x + radius * 0.45, y + 2), tone)
