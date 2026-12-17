extends Node2D

func _draw() -> void:
	var wall_dark := Color("#10131f")
	var wall_mid := Color("#171c2d")
	var wall_light := Color("#232840")
	var floor_dark := Color("#171b29")
	var floor_mid := Color("#1d2234")
	var floor_light := Color("#252b40")

	draw_rect(Rect2(40, 16, 560, 304), wall_dark)
	draw_rect(Rect2(56, 24, 528, 288), wall_mid)

	for y in range(40, 312, 16):
		for x in range(56, 584, 16):
			var checker: bool = ((x - 56) / 16 + (y - 40) / 16) % 2 == 0
			draw_rect(Rect2(x, y, 16, 16), floor_mid if checker else floor_dark)
			if ((x - 56) / 16 + (y - 40) / 16) % 5 == 0:
				draw_rect(Rect2(x + 3, y + 12, 8, 1), floor_light)

	draw_rect(Rect2(56, 24, 528, 8), wall_light)
	draw_rect(Rect2(56, 24, 8, 288), wall_light)
	draw_rect(Rect2(576, 24, 8, 288), wall_dark)

	_draw_bed()
	_draw_table()
	_draw_sofa()
	_draw_kitchen()
	_draw_bathroom()
	_draw_window()
	_draw_rain()

func _draw_bed() -> void:
	draw_rect(Rect2(72, 52, 112, 72), Color("#24283b"))
	draw_rect(Rect2(72, 52, 112, 8), Color("#343956"))
	draw_rect(Rect2(80, 64, 96, 52), Color("#34364d"))
	draw_rect(Rect2(84, 68, 40, 18), Color("#a2aaa9"))
	draw_rect(Rect2(128, 68, 40, 18), Color("#898f9c"))
	draw_rect(Rect2(80, 88, 96, 28), Color("#4a4c65"))
	draw_rect(Rect2(80, 116, 96, 4), Color("#171a29"))

func _draw_table() -> void:
	draw_rect(Rect2(240, 170, 96, 52), Color("#2b2530"))
	draw_rect(Rect2(248, 178, 80, 36), Color("#4a3a32"))
	draw_rect(Rect2(248, 178, 80, 4), Color("#685245"))
	draw_rect(Rect2(252, 214, 8, 20), Color("#17131b"))
	draw_rect(Rect2(316, 214, 8, 20), Color("#17131b"))
	draw_rect(Rect2(278, 188, 16, 8), Color("#8a7a63"))

func _draw_sofa() -> void:
	draw_rect(Rect2(250, 248, 132, 44), Color("#25212d"))
	draw_rect(Rect2(258, 252, 116, 30), Color("#49383d"))
	draw_rect(Rect2(258, 248, 116, 6), Color("#65505a"))
	draw_rect(Rect2(250, 278, 132, 8), Color("#17151f"))

func _draw_kitchen() -> void:
	draw_rect(Rect2(474, 64, 88, 48), Color("#202633"))
	draw_rect(Rect2(480, 68, 76, 8), Color("#5d6670"))
	draw_rect(Rect2(480, 76, 76, 32), Color("#313947"))
	draw_rect(Rect2(492, 84, 20, 12), Color("#171c27"))
	draw_rect(Rect2(532, 84, 20, 12), Color("#171c27"))

func _draw_bathroom() -> void:
	draw_rect(Rect2(500, 220, 76, 80), Color("#202633"))
	draw_rect(Rect2(508, 228, 60, 64), Color("#282f3e"))
	draw_rect(Rect2(516, 236, 44, 48), Color("#1b202c"))
	draw_rect(Rect2(520, 240, 36, 40), Color("#8aa1a8"))
	draw_rect(Rect2(524, 244, 28, 32), Color("#5e7a82"))

func _draw_window() -> void:
	draw_rect(Rect2(360, 36, 92, 68), Color("#111827"))
	draw_rect(Rect2(366, 42, 80, 56), Color("#26384a"))
	draw_line(Vector2(406, 42), Vector2(406, 98), Color("#111827"), 4)
	draw_line(Vector2(366, 70), Vector2(446, 70), Color("#111827"), 4)
	for x in [372, 388, 420, 438]:
		draw_line(Vector2(x, 46), Vector2(x - 4, 58), Color("#7ba3b2", 0.32), 1)

func _draw_rain() -> void:
	for x in range(368, 444, 7):
		draw_line(Vector2(x, 50 + (x % 11)), Vector2(x - 3, 58 + (x % 11)), Color("#91afba", 0.28), 1)
