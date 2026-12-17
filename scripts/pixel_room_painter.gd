extends Node2D

var animation_clock: float = 0.0
var rain_frame: int = 0
var television_flicker: bool = false
var door_unlocked: bool = false

func _process(delta: float) -> void:
	animation_clock += delta
	if animation_clock >= 0.12:
		animation_clock = 0.0
		rain_frame = (rain_frame + 1) % 4
		television_flicker = not television_flicker
		queue_redraw()

func unlock_door() -> void:
	door_unlocked = true
	queue_redraw()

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
	_draw_wall_clock()
	_draw_television()
	_draw_photograph()
	_draw_phone()
	_draw_notebook()
	_draw_door()
	_draw_room_details()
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
	draw_rect(Rect2(278, 188, 12, 8), Color("#8a7a63"))
	draw_rect(Rect2(282, 184, 4, 4), Color("#b9a98b"))
	draw_rect(Rect2(304, 194, 8, 8), Color("#a3a5a0"))
	draw_rect(Rect2(306, 190, 4, 4), Color("#d5cec2"))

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
	draw_rect(Rect2(514, 118, 38, 48), Color("#252e3a"))
	draw_rect(Rect2(518, 122, 30, 40), Color("#697985"))
	draw_rect(Rect2(521, 126, 24, 30), Color("#475c69"))
	draw_rect(Rect2(526, 120, 14, 3), Color("#9eabb0"))
	draw_rect(Rect2(531, 126, 4, 12), Color("#263643"))
	draw_rect(Rect2(540, 143, 4, 4), Color("#9eb2ad"))

func _draw_bathroom() -> void:
	draw_rect(Rect2(500, 220, 76, 80), Color("#202633"))
	draw_rect(Rect2(508, 228, 60, 64), Color("#282f3e"))
	draw_rect(Rect2(516, 236, 44, 48), Color("#1b202c"))
	draw_rect(Rect2(520, 240, 36, 40), Color("#8aa1a8"))
	draw_rect(Rect2(524, 244, 28, 32), Color("#5e7a82"))
	draw_rect(Rect2(527, 248, 20, 20), Color("#8aa7aa", 0.6))
	draw_rect(Rect2(541, 250, 2, 2), Color("#d5dfd9"))

func _draw_window() -> void:
	draw_rect(Rect2(360, 36, 92, 68), Color("#111827"))
	draw_rect(Rect2(366, 42, 80, 56), Color("#26384a"))
	draw_line(Vector2(406, 42), Vector2(406, 98), Color("#111827"), 4)
	draw_line(Vector2(366, 70), Vector2(446, 70), Color("#111827"), 4)
	for x in range(372, 444, 12):
		var offset := (rain_frame * 3 + x) % 12
		draw_line(Vector2(x, 44 + offset), Vector2(x - 4, 55 + offset), Color("#7ba3b2", 0.42), 1)

func _draw_wall_clock() -> void:
	draw_rect(Rect2(214, 24, 24, 24), Color("#303847"))
	draw_rect(Rect2(216, 26, 20, 20), Color("#a0a195"))
	draw_rect(Rect2(218, 28, 16, 16), Color("#d0c8aa"))
	draw_line(Vector2(226, 36), Vector2(226, 30), Color("#34343b"), 2)
	draw_line(Vector2(226, 36), Vector2(232, 39), Color("#34343b"), 2)
	draw_rect(Rect2(223, 34, 4, 4), Color("#644c49"))
	draw_rect(Rect2(217, 46, 18, 2), Color("#111722"))

func _draw_television() -> void:
	draw_rect(Rect2(390, 122, 62, 42), Color("#10131b"))
	draw_rect(Rect2(394, 126, 54, 32), Color("#303944") if television_flicker else Color("#1c2933"))
	for index in range(9):
		var x := 397 + ((index * 7 + rain_frame * 5) % 48)
		var y := 128 + ((index * 11 + rain_frame * 3) % 25)
		draw_rect(Rect2(x, y, 4, 2), Color("#9aa7a7", 0.72) if index % 2 == 0 else Color("#536777", 0.8))
	draw_rect(Rect2(416, 160, 10, 4), Color("#30333b"))
	draw_rect(Rect2(406, 164, 30, 3), Color("#161a22"))

func _draw_photograph() -> void:
	draw_rect(Rect2(269, 178, 18, 16), Color("#171820"))
	draw_rect(Rect2(271, 180, 14, 12), Color("#c1b695"))
	draw_rect(Rect2(273, 182, 10, 8), Color("#64747c"))
	draw_rect(Rect2(275, 183, 6, 5), Color("#343b45"))
	draw_rect(Rect2(276, 183, 4, 4), Color("#25252d"))
	draw_rect(Rect2(274, 190, 8, 1), Color("#8b675f"))

func _draw_phone() -> void:
	draw_rect(Rect2(318, 266, 12, 7), Color("#0d111a"))
	draw_rect(Rect2(320, 267, 8, 5), Color("#53727a"))
	draw_rect(Rect2(322, 268, 4, 2), Color("#a7c7c3"))
	if television_flicker:
		draw_rect(Rect2(330, 268, 2, 2), Color("#97c3ce"))

func _draw_notebook() -> void:
	draw_rect(Rect2(298, 184, 8, 10), Color("#292d36"))
	draw_rect(Rect2(299, 185, 6, 8), Color("#d0c5a6"))
	draw_line(Vector2(300, 187), Vector2(304, 187), Color("#727376"), 1)
	draw_line(Vector2(300, 189), Vector2(303, 189), Color("#727376"), 1)
	draw_line(Vector2(300, 191), Vector2(304, 191), Color("#727376"), 1)

func _draw_door() -> void:
	draw_rect(Rect2(578, 160, 38, 78), Color("#11151d"))
	draw_rect(Rect2(584, 164, 28, 70), Color("#473b39"))
	draw_rect(Rect2(588, 168, 20, 62), Color("#57453f"))
	draw_rect(Rect2(590, 172, 2, 54), Color("#70594d"))
	draw_rect(Rect2(602, 198, 4, 4), Color("#9fc9bd") if door_unlocked else Color("#c4a878"))

func _draw_room_details() -> void:
	draw_rect(Rect2(188, 132, 28, 10), Color("#272a35"))
	draw_rect(Rect2(192, 136, 20, 4), Color("#bba278"))
	draw_rect(Rect2(196, 128, 12, 4), Color("#d5c6a5"))
	draw_rect(Rect2(122, 126, 6, 12), Color("#333b47"))
	draw_rect(Rect2(118, 122, 14, 6), Color("#8c9291"))
	draw_rect(Rect2(108, 128, 28, 4), Color("#202632"))
	draw_rect(Rect2(88, 250, 24, 18), Color("#303343"))
	draw_rect(Rect2(92, 254, 16, 10), Color("#6a4f54"))
	draw_rect(Rect2(96, 258, 8, 4), Color("#8e7770"))
	draw_rect(Rect2(420, 180, 12, 8), Color("#34333b"))
	draw_rect(Rect2(424, 178, 4, 4), Color("#d8caa8"))
	draw_rect(Rect2(406, 176, 5, 5), Color("#8a9b91"))
	draw_rect(Rect2(407, 173, 3, 4), Color("#aebba0"))

func _draw_rain() -> void:
	for x in range(368, 444, 7):
		var y := 48 + ((x + rain_frame * 4) % 28)
		draw_line(Vector2(x, y), Vector2(x - 3, y + 8), Color("#91afba", 0.45), 1)
