extends Node2D

func _draw() -> void:
	draw_rect(Rect2(0, 0, 800, 360), Color("#080d18"))
	draw_rect(Rect2(0, 264, 800, 96), Color("#101622"))
	draw_rect(Rect2(0, 300, 800, 60), Color("#151922"))

	for building_index in range(7):
		var x := building_index * 118 - 20
		var height := 154 + (building_index % 3) * 28
		draw_rect(Rect2(x, 250 - height, 108, height), Color("#111827"))
		draw_rect(Rect2(x + 4, 254 - height, 100, 4), Color("#1d2638"))
		for row in range(8):
			for col in range(4):
				var window_x := x + 18 + col * 22
				var window_y := 250 - height + 18 + row * 22
				if window_y > 240:
					continue
				var lit: bool = (row + col + building_index) % 5 == 0
				draw_rect(Rect2(window_x, window_y, 8, 12), Color("#42536a") if lit else Color("#1a2535"))

	draw_line(Vector2(0, 274), Vector2(800, 274), Color("#263142"), 2)
	draw_line(Vector2(0, 302), Vector2(800, 302), Color("#080b12"), 3)
