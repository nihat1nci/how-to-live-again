extends Node2D

var animation_clock: float = 0.0
var frame_timer: float = 0.0
var rain_frame: int = 0
var television_flicker: bool = false
var door_unlocked: bool = false
var highlighted_object: String = "phone"
var lightning_timer: float = 7.0
var lightning_flash: float = 0.0

func _process(delta: float) -> void:
	animation_clock += delta
	frame_timer += delta
	lightning_timer -= delta
	if lightning_timer <= 0.0:
		lightning_flash = 0.34
		lightning_timer = randf_range(8.0, 15.0)
	if lightning_flash > 0.0:
		lightning_flash = maxf(0.0, lightning_flash - delta)
	if frame_timer >= 0.12:
		frame_timer = 0.0
		rain_frame = (rain_frame + 1) % 4
		television_flicker = not television_flicker
		queue_redraw()

func set_objective_highlight(target: String) -> void:
	highlighted_object = target
	queue_redraw()

func unlock_door() -> void:
	door_unlocked = true
	queue_redraw()

func _draw() -> void:
	_draw_room_shell()
	_draw_wood_floor()
	_draw_shadows()
	_draw_rug()
	_draw_bed()
	_draw_side_table()
	_draw_main_table()
	_draw_sofa()
	_draw_phone_table()
	_draw_kitchen()
	_draw_bathroom()
	_draw_window()
	_draw_wall_clock()
	_draw_television()
	_draw_wall_art()
	_draw_door()
	_draw_plant()
	_draw_dresser()
	_draw_rain()

func _draw_room_shell() -> void:
	draw_rect(Rect2(24, 8, 592, 320), Color("#070912"))
	draw_rect(Rect2(40, 16, 560, 304), Color("#101321"))
	draw_rect(Rect2(48, 20, 544, 296), Color("#25263b"))
	draw_rect(Rect2(56, 24, 528, 36), Color("#242843"))
	for x in range(60, 584, 12):
		draw_rect(Rect2(x, 28, 1, 25), Color("#343956", 0.75))
		draw_rect(Rect2(x + 4, 33 + (x % 3), 2, 2), Color("#586080", 0.65))
		draw_rect(Rect2(x + 9, 44 - (x % 4), 2, 2), Color("#3d4564", 0.8))
	draw_rect(Rect2(56, 56, 528, 7), Color("#080b14"))
	draw_rect(Rect2(56, 56, 528, 3), Color("#656078"))
	draw_rect(Rect2(56, 307, 528, 8), Color("#0a0c15"))
	draw_rect(Rect2(56, 307, 528, 2), Color("#574c50"))
	draw_rect(Rect2(48, 24, 8, 288), Color("#121624"))
	draw_rect(Rect2(584, 24, 8, 288), Color("#111522"))
	draw_rect(Rect2(48, 24, 544, 2), Color("#464760"))

func _draw_wood_floor() -> void:
	for row in range(21):
		var y := 63 + row * 12
		var base_color := Color("#39272c") if row % 2 == 0 else Color("#412b2e")
		if row % 4 == 1:
			base_color = Color("#34262c")
		draw_rect(Rect2(56, y, 528, 12), base_color)
		draw_rect(Rect2(56, y + 10, 528, 2), Color("#201b25", 0.9))
		draw_line(Vector2(58, y + 1), Vector2(582, y + 1), Color("#68464a", 0.45), 1)
		var seam_start := 56 + (row % 2) * 28
		for seam in range(seam_start, 584, 76):
			draw_rect(Rect2(seam, y + 2, 2, 8), Color("#211b24", 0.8))
			draw_rect(Rect2(seam + 2, y + 2, 1, 8), Color("#704a4b", 0.38))
		for grain in range(2):
			var grain_x := 72 + ((row * 67 + grain * 101) % 480)
			var grain_y := y + 4 + grain * 3
			draw_rect(Rect2(grain_x, grain_y, 9 + (row % 5) * 2, 1), Color("#805555", 0.23))

func _draw_shadows() -> void:
	draw_rect(Rect2(68, 122, 128, 16), Color("#090b13", 0.72))
	draw_rect(Rect2(226, 225, 160, 20), Color("#090a11", 0.7))
	draw_rect(Rect2(340, 286, 140, 12), Color("#080a12", 0.8))
	draw_rect(Rect2(470, 112, 98, 8), Color("#090b14", 0.75))
	draw_rect(Rect2(490, 294, 92, 12), Color("#090b14", 0.72))
	draw_rect(Rect2(188, 143, 38, 8), Color("#0b0c14", 0.7))
	draw_rect(Rect2(310, 281, 30, 8), Color("#080a12", 0.8))
	draw_circle(Vector2(205, 132), 35, Color("#f0ad57", 0.09))
	draw_circle(Vector2(205, 132), 22, Color("#ffc66b", 0.08))

func _draw_rug() -> void:
	draw_rect(Rect2(214, 142, 160, 108), Color("#211a27"))
	draw_rect(Rect2(218, 146, 152, 100), Color("#58303d"))
	draw_rect(Rect2(222, 150, 144, 92), Color("#753d4c"))
	draw_rect(Rect2(226, 154, 136, 84), Color("#542c39"))
	draw_rect(Rect2(230, 158, 128, 76), Color("#673544"))
	draw_rect(Rect2(234, 162, 120, 68), Color("#713c4a"))
	draw_rect(Rect2(238, 166, 112, 60), Color("#603342"))
	for x in range(224, 370, 8):
		draw_rect(Rect2(x, 146, 3, 2), Color("#c39b77", 0.75))
		draw_rect(Rect2(x, 242, 3, 2), Color("#c39b77", 0.75))
	for y in range(152, 242, 8):
		draw_rect(Rect2(220, y, 2, 3), Color("#c39b77", 0.7))
		draw_rect(Rect2(368, y, 2, 3), Color("#c39b77", 0.7))
	draw_rect(Rect2(230, 158, 128, 2), Color("#d0a879", 0.8))
	draw_rect(Rect2(230, 234, 128, 2), Color("#d0a879", 0.8))

func _draw_bed() -> void:
	draw_rect(Rect2(66, 54, 126, 84), Color("#11131e"))
	draw_rect(Rect2(70, 50, 116, 78), Color("#30212d"))
	draw_rect(Rect2(72, 54, 112, 8), Color("#72515d"))
	draw_rect(Rect2(76, 62, 104, 60), Color("#8582b5"))
	draw_rect(Rect2(80, 66, 96, 16), Color("#aaa6d3"))
	draw_rect(Rect2(82, 68, 42, 12), Color("#c6c1e9"))
	draw_rect(Rect2(128, 68, 44, 12), Color("#ddd0e9"))
	draw_rect(Rect2(84, 82, 40, 2), Color("#736f9e"))
	draw_rect(Rect2(130, 82, 40, 2), Color("#8f86ac"))
	draw_rect(Rect2(76, 86, 104, 34), Color("#625b99"))
	draw_rect(Rect2(80, 88, 96, 30), Color("#756ca9"))
	for y in range(92, 118, 12):
		for x in range(86, 176, 16):
			draw_rect(Rect2(x, y, 3, 3), Color("#aaa1d2", 0.8))
			draw_rect(Rect2(x + 1, y + 4, 1, 2), Color("#c4b8df", 0.55))
	draw_rect(Rect2(74, 120, 108, 5), Color("#28202c"))
	draw_rect(Rect2(80, 126, 8, 8), Color("#171923"))
	draw_rect(Rect2(168, 126, 8, 8), Color("#171923"))

func _draw_side_table() -> void:
	draw_rect(Rect2(184, 127, 40, 26), Color("#241921"))
	draw_rect(Rect2(188, 126, 32, 22), Color("#57352f"))
	draw_rect(Rect2(190, 129, 28, 14), Color("#754431"))
	draw_rect(Rect2(192, 132, 24, 2), Color("#aa6945"))
	draw_rect(Rect2(190, 144, 4, 10), Color("#211820"))
	draw_rect(Rect2(214, 144, 4, 10), Color("#211820"))
	draw_rect(Rect2(196, 136, 16, 1), Color("#d5a26b"))
	draw_rect(Rect2(203, 131, 2, 2), Color("#f6cb78"))
	draw_rect(Rect2(197, 128, 14, 3), Color("#8e5032"))

func _draw_main_table() -> void:
	draw_rect(Rect2(236, 168, 104, 68), Color("#17121b"))
	draw_rect(Rect2(242, 172, 92, 60), Color("#2a1d23"))
	draw_rect(Rect2(244, 170, 88, 48), Color("#70412f"))
	draw_rect(Rect2(248, 174, 80, 4), Color("#a96e46"))
	draw_rect(Rect2(248, 182, 80, 2), Color("#8a5439"))
	draw_rect(Rect2(248, 196, 80, 2), Color("#583229"))
	draw_rect(Rect2(252, 214, 8, 20), Color("#24181c"))
	draw_rect(Rect2(316, 214, 8, 20), Color("#24181c"))
	draw_rect(Rect2(254, 216, 4, 16), Color("#5b392e"))
	draw_rect(Rect2(318, 216, 4, 16), Color("#5b392e"))
	draw_rect(Rect2(252, 173, 44, 31), Color("#18171f"))
	draw_rect(Rect2(254, 175, 40, 27), Color("#987650"))
	draw_rect(Rect2(257, 178, 34, 21), Color("#232b3a"))
	draw_rect(Rect2(259, 180, 30, 12), Color("#536b80"))
	draw_rect(Rect2(259, 192, 30, 5), Color("#343d49"))
	draw_rect(Rect2(261, 181, 26, 2), Color("#c1a477"))
	draw_rect(Rect2(262, 183, 2, 10), Color("#b4a07f"))
	draw_rect(Rect2(284, 183, 2, 10), Color("#b4a07f"))
	draw_rect(Rect2(263, 190, 22, 2), Color("#c6ac80"))
	draw_rect(Rect2(265, 184, 4, 4), Color("#242d3b"))
	draw_rect(Rect2(264, 188, 6, 5), Color("#303847"))
	draw_rect(Rect2(277, 184, 4, 4), Color("#d1b99b"))
	draw_rect(Rect2(276, 188, 6, 5), Color("#5a4650"))
	draw_line(Vector2(275, 182), Vector2(285, 194), Color("#d2b4a0"), 1)
	draw_line(Vector2(280, 182), Vector2(286, 189), Color("#d2b4a0"), 1)
	draw_rect(Rect2(300, 180, 11, 17), Color("#252b31"))
	draw_rect(Rect2(302, 182, 7, 13), Color("#e0d1b5"))
	draw_line(Vector2(303, 185), Vector2(308, 185), Color("#77716a"), 1)
	draw_line(Vector2(303, 188), Vector2(308, 188), Color("#77716a"), 1)
	draw_line(Vector2(303, 191), Vector2(307, 191), Color("#77716a"), 1)
	draw_rect(Rect2(316, 183, 4, 9), Color("#67432f"))
	draw_rect(Rect2(317, 182, 2, 2), Color("#d9bd8e"))
	draw_circle(Vector2(258, 210), 5, Color("#ded2cb"))
	draw_circle(Vector2(258, 210), 3, Color("#704552"))
	draw_rect(Rect2(254, 208, 7, 4), Color("#bd9186"))
	if highlighted_object == "photograph":
		_draw_target_highlight(Rect2(250, 171, 48, 35))

func _draw_sofa() -> void:
	draw_rect(Rect2(336, 240, 148, 58), Color("#15131b"))
	draw_rect(Rect2(340, 244, 140, 48), Color("#432a36"))
	draw_rect(Rect2(344, 244, 132, 20), Color("#7d4754"))
	draw_rect(Rect2(348, 247, 58, 15), Color("#9a5a64"))
	draw_rect(Rect2(412, 247, 58, 15), Color("#89505e"))
	draw_rect(Rect2(408, 246, 3, 17), Color("#432a36"))
	draw_rect(Rect2(350, 249, 52, 2), Color("#c07c7e", 0.75))
	draw_rect(Rect2(414, 249, 52, 2), Color("#b56e7a", 0.7))
	draw_rect(Rect2(340, 253, 12, 31), Color("#613541"))
	draw_rect(Rect2(342, 255, 8, 25), Color("#a35c67"))
	draw_rect(Rect2(468, 253, 12, 31), Color("#613541"))
	draw_rect(Rect2(470, 255, 8, 25), Color("#a35c67"))
	draw_rect(Rect2(350, 263, 120, 21), Color("#633845"))
	draw_rect(Rect2(354, 265, 54, 16), Color("#8b4e5b"))
	draw_rect(Rect2(412, 265, 54, 16), Color("#794351"))
	draw_rect(Rect2(410, 265, 2, 16), Color("#482733"))
	draw_rect(Rect2(356, 267, 48, 2), Color("#b66f78", 0.72))
	draw_rect(Rect2(414, 267, 48, 2), Color("#a96370", 0.72))
	draw_rect(Rect2(346, 283, 128, 7), Color("#2d2029"))
	draw_rect(Rect2(350, 290, 6, 7), Color("#211820"))
	draw_rect(Rect2(464, 290, 6, 7), Color("#211820"))
	draw_rect(Rect2(356, 251, 2, 8), Color("#d5b68f", 0.7))
	draw_rect(Rect2(460, 251, 2, 8), Color("#d5b68f", 0.7))

func _draw_phone_table() -> void:
	draw_rect(Rect2(312, 259, 24, 23), Color("#21191b"))
	draw_rect(Rect2(312, 257, 24, 17), Color("#6a4637"))
	draw_rect(Rect2(314, 259, 20, 12), Color("#9b6749"))
	draw_rect(Rect2(315, 261, 18, 2), Color("#bc8a61"))
	draw_rect(Rect2(314, 273, 4, 9), Color("#3d2c2a"))
	draw_rect(Rect2(330, 273, 4, 9), Color("#3d2c2a"))
	draw_rect(Rect2(315, 275, 5, 6), Color("#604133"))
	draw_rect(Rect2(328, 275, 5, 6), Color("#604133"))
	draw_rect(Rect2(314, 260, 18, 11), Color("#111722"))
	draw_rect(Rect2(316, 259, 16, 9), Color("#293744"))
	draw_rect(Rect2(318, 261, 12, 5), Color("#8ab9c5"))
	draw_rect(Rect2(320, 262, 7, 2), Color("#d3e6e2"))
	draw_rect(Rect2(314, 269, 18, 2), Color("#080d15"))
	if highlighted_object == "phone":
		_draw_target_highlight(Rect2(312, 258, 22, 14))

func _draw_target_highlight(bounds: Rect2) -> void:
	var pulse := 0.34 + 0.2 * sin(animation_clock * 3.2)
	var glow_color := Color(0.95, 0.73, 0.43, pulse)
	draw_rect(Rect2(bounds.position.x, bounds.position.y, bounds.size.x, 1), glow_color)
	draw_rect(Rect2(bounds.position.x, bounds.position.y + bounds.size.y - 1, bounds.size.x, 1), glow_color)
	draw_rect(Rect2(bounds.position.x, bounds.position.y, 1, bounds.size.y), glow_color)
	draw_rect(Rect2(bounds.position.x + bounds.size.x - 1, bounds.position.y, 1, bounds.size.y), glow_color)

func _draw_kitchen() -> void:
	draw_rect(Rect2(470, 58, 98, 62), Color("#151b29"))
	draw_rect(Rect2(474, 62, 88, 48), Color("#52536b"))
	draw_rect(Rect2(478, 66, 80, 8), Color("#8988a2"))
	draw_rect(Rect2(478, 76, 80, 28), Color("#303b52"))
	for cabinet_x in [482, 508, 534]:
		draw_rect(Rect2(cabinet_x, 78, 22, 23), Color("#3f5069"))
		draw_rect(Rect2(cabinet_x + 2, 80, 18, 19), Color("#536780"))
		draw_rect(Rect2(cabinet_x + 4, 82, 2, 13), Color("#8290a1", 0.7))
		draw_rect(Rect2(cabinet_x + 17, 87, 2, 5), Color("#c2b49a"))
	draw_rect(Rect2(474, 106, 90, 8), Color("#77788f"))
	draw_rect(Rect2(478, 110, 82, 5), Color("#252b39"))
	draw_rect(Rect2(514, 118, 42, 52), Color("#171d29"))
	draw_rect(Rect2(518, 122, 34, 44), Color("#596c7a"))
	draw_rect(Rect2(522, 126, 26, 36), Color("#42586a"))
	draw_rect(Rect2(526, 120, 16, 4), Color("#b0b4b1"))
	draw_rect(Rect2(528, 128, 14, 2), Color("#788a93"))
	draw_rect(Rect2(530, 136, 4, 10), Color("#263745"))
	draw_rect(Rect2(543, 143, 4, 5), Color("#d5c39c"))
	draw_rect(Rect2(532, 158, 8, 2), Color("#98b5bd", 0.8))
	draw_rect(Rect2(488, 114, 12, 4), Color("#d4c4a0"))
	draw_rect(Rect2(490, 110, 8, 4), Color("#eee0bc"))

func _draw_bathroom() -> void:
	draw_rect(Rect2(486, 224, 98, 88), Color("#111a29"))
	draw_rect(Rect2(490, 228, 90, 80), Color("#263752"))
	for x in range(494, 580, 12):
		draw_line(Vector2(x, 228), Vector2(x, 308), Color("#485b7a", 0.8), 1)
	for y in range(232, 308, 12):
		draw_line(Vector2(490, y), Vector2(580, y), Color("#485b7a", 0.8), 1)
	draw_rect(Rect2(514, 198, 50, 42), Color("#121827"))
	draw_rect(Rect2(518, 202, 42, 34), Color("#6b718b"))
	draw_rect(Rect2(522, 206, 34, 26), Color("#a7c0d0"))
	draw_rect(Rect2(526, 210, 26, 18), Color("#d7d4ca"))
	draw_rect(Rect2(528, 212, 22, 14), Color("#a9c5d0"))
	draw_rect(Rect2(538, 214, 3, 3), Color("#e6d8b7"))
	draw_rect(Rect2(520, 232, 38, 4), Color("#313844"))
	draw_rect(Rect2(518, 244, 49, 51), Color("#141a29"))
	draw_rect(Rect2(522, 248, 41, 43), Color("#7d88d0"))
	draw_rect(Rect2(526, 252, 33, 35), Color("#a8a9e3"))
	draw_rect(Rect2(531, 258, 23, 22), Color("#777bc3"))
	draw_rect(Rect2(536, 254, 14, 7), Color("#a4b1e2"))
	draw_rect(Rect2(540, 248, 7, 7), Color("#686fa9"))
	draw_rect(Rect2(528, 282, 29, 4), Color("#d2ccea", 0.65))
	draw_rect(Rect2(534, 290, 4, 5), Color("#121a26"))
	draw_rect(Rect2(550, 290, 4, 5), Color("#121a26"))
	draw_rect(Rect2(518, 240, 49, 4), Color("#131a29"))
func _draw_window() -> void:
	draw_rect(Rect2(354, 28, 112, 88), Color("#17121d"))
	draw_rect(Rect2(360, 32, 100, 80), Color("#4b2839"))
	draw_rect(Rect2(366, 36, 88, 68), Color("#111a2b"))
	draw_rect(Rect2(370, 40, 80, 60), Color("#203352"))
	if lightning_flash > 0.0:
		draw_rect(Rect2(370, 40, 80, 60), Color(0.72, 0.82, 1.0, minf(lightning_flash, 0.28)))
	draw_rect(Rect2(372, 42, 76, 56), Color("#2d4568", 0.75))
	for x in range(374, 448, 9):
		for y in range(44 + (x % 5), 98, 13):
			draw_rect(Rect2(x, y, 2, 2), Color("#7895bc", 0.7))
	draw_rect(Rect2(406, 40, 4, 60), Color("#171a27"))
	draw_rect(Rect2(370, 68, 80, 4), Color("#171a27"))
	draw_rect(Rect2(354, 28, 112, 4), Color("#8a6070"))
	draw_rect(Rect2(354, 108, 112, 7), Color("#30202d"))
	draw_rect(Rect2(346, 32, 13, 82), Color("#4c2436"))
	draw_rect(Rect2(350, 36, 7, 74), Color("#672d43"))
	draw_rect(Rect2(460, 32, 13, 82), Color("#4c2436"))
	draw_rect(Rect2(462, 36, 7, 74), Color("#672d43"))
	draw_rect(Rect2(350, 80, 8, 3), Color("#bc9a73"))
	draw_rect(Rect2(460, 80, 8, 3), Color("#bc9a73"))
	for index in range(10):
		var x := 374 + ((index * 19 + rain_frame * 7) % 72)
		var y := 42 + ((index * 23 + rain_frame * 5) % 54)
		draw_line(Vector2(x, y), Vector2(x - 4, y + 8), Color("#aec4e4", 0.76), 1)

func _draw_wall_clock() -> void:
	draw_rect(Rect2(214, 22, 27, 28), Color("#15151f"))
	draw_rect(Rect2(216, 24, 23, 24), Color("#5a3b37"))
	draw_rect(Rect2(218, 26, 19, 20), Color("#d5c7b5"))
	draw_rect(Rect2(220, 28, 15, 16), Color("#eaded0"))
	draw_rect(Rect2(222, 30, 11, 12), Color("#b7adad"))
	for point in [Vector2(227, 30), Vector2(233, 35), Vector2(227, 41), Vector2(221, 35)]:
		draw_rect(Rect2(point.x, point.y, 1, 2), Color("#38333d"))
	draw_line(Vector2(227, 35), Vector2(227, 29), Color("#38333d"), 2)
	draw_line(Vector2(227, 35), Vector2(232, 38), Color("#38333d"), 2)
	draw_rect(Rect2(225, 33, 4, 4), Color("#744641"))
	draw_rect(Rect2(216, 48, 23, 3), Color("#111520"))

func _draw_television() -> void:
	draw_rect(Rect2(382, 116, 76, 54), Color("#11131c"))
	draw_rect(Rect2(386, 120, 68, 44), Color("#252a36"))
	draw_rect(Rect2(390, 124, 60, 34), Color("#243b50") if television_flicker else Color("#111c2a"))
	for index in range(18):
		var x := 392 + ((index * 11 + rain_frame * 5) % 56)
		var y := 126 + ((index * 17 + rain_frame * 3) % 30)
		draw_rect(Rect2(x, y, 2 + (index % 3), 1 + (index % 2)), Color("#9fb8c8", 0.75) if index % 2 == 0 else Color("#4e7189", 0.8))
	draw_rect(Rect2(412, 160, 12, 5), Color("#34333b"))
	draw_rect(Rect2(398, 165, 40, 4), Color("#191920"))
	draw_rect(Rect2(390, 169, 60, 4), Color("#090d16"))
	draw_rect(Rect2(414, 174, 12, 5), Color("#191921"))
	draw_rect(Rect2(398, 178, 42, 3), Color("#171923"))
	draw_rect(Rect2(398, 184, 42, 5), Color("#111721"))
	draw_rect(Rect2(404, 184, 30, 3), Color("#778b9a", 0.56))

func _draw_wall_art() -> void:
	draw_rect(Rect2(500, 112, 50, 64), Color("#17131d"))
	draw_rect(Rect2(504, 116, 42, 56), Color("#947a60"))
	draw_rect(Rect2(508, 120, 34, 48), Color("#445b79"))
	draw_rect(Rect2(510, 122, 30, 44), Color("#526a89"))
	draw_line(Vector2(516, 158), Vector2(531, 130), Color("#a5c1e2"), 3)
	draw_line(Vector2(530, 146), Vector2(536, 138), Color("#839dbd"), 2)
	draw_rect(Rect2(504, 170, 42, 3), Color("#29222a"))

func _draw_door() -> void:
	draw_rect(Rect2(574, 154, 42, 92), Color("#0c0e17"))
	draw_rect(Rect2(578, 158, 34, 84), Color("#211c24"))
	draw_rect(Rect2(582, 162, 26, 76), Color("#563c35"))
	draw_rect(Rect2(586, 166, 18, 68), Color("#66473c"))
	draw_rect(Rect2(588, 170, 2, 60), Color("#8a6551", 0.7))
	draw_rect(Rect2(586, 174, 18, 2), Color("#49342f"))
	draw_rect(Rect2(586, 218, 18, 2), Color("#49342f"))
	draw_rect(Rect2(598, 198, 5, 6), Color("#d6bd82"))
	draw_rect(Rect2(600, 199, 2, 3), Color("#f0d89c") if door_unlocked else Color("#927a55"))
	draw_rect(Rect2(572, 150, 44, 5), Color("#111620"))

func _draw_plant() -> void:
	draw_rect(Rect2(58, 152, 27, 7), Color("#17141e"))
	draw_rect(Rect2(62, 155, 20, 12), Color("#6c392e"))
	draw_rect(Rect2(64, 158, 16, 6), Color("#99523d"))
	draw_rect(Rect2(66, 142, 3, 15), Color("#2d634c"))
	draw_rect(Rect2(72, 137, 3, 20), Color("#356d52"))
	draw_rect(Rect2(77, 144, 3, 13), Color("#2c604a"))
	draw_rect(Rect2(60, 140, 10, 6), Color("#346d53"))
	draw_rect(Rect2(64, 135, 9, 6), Color("#47805e"))
	draw_rect(Rect2(70, 132, 9, 8), Color("#397552"))
	draw_rect(Rect2(77, 139, 10, 6), Color("#4a815e"))
	draw_rect(Rect2(58, 146, 9, 5), Color("#2d604c"))
	draw_rect(Rect2(70, 144, 8, 5), Color("#548a65"))
	draw_rect(Rect2(80, 145, 7, 5), Color("#315c49"))

func _draw_dresser() -> void:
	draw_rect(Rect2(84, 252, 46, 34), Color("#17131c"))
	draw_rect(Rect2(88, 254, 38, 28), Color("#46323a"))
	draw_rect(Rect2(91, 257, 32, 8), Color("#634149"))
	draw_rect(Rect2(91, 268, 32, 10), Color("#354c68"))
	draw_rect(Rect2(93, 259, 28, 5), Color("#79535a"))
	draw_rect(Rect2(93, 270, 28, 6), Color("#45617d"))
	draw_rect(Rect2(105, 261, 3, 2), Color("#d1b987"))
	draw_rect(Rect2(105, 272, 3, 2), Color("#c8b17f"))
	draw_rect(Rect2(88, 282, 5, 5), Color("#211920"))
	draw_rect(Rect2(119, 282, 5, 5), Color("#211920"))
	draw_rect(Rect2(96, 248, 24, 5), Color("#272a35"))
	draw_rect(Rect2(100, 250, 15, 2), Color("#8097ad"))

func _draw_rain() -> void:
	for index in range(20):
		var x := 370 + ((index * 13 + rain_frame * 5) % 82)
		var y := 43 + ((index * 17 + rain_frame * 7) % 54)
		draw_line(Vector2(x, y), Vector2(x - 3, y + 6), Color("#a9c1df", 0.68), 1)
