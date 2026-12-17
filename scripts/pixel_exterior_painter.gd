extends Node2D

var animation_clock: float = 0.0
var rain_frame: int = 0
var impossible_event: bool = false
var event_time: float = 0.0
var stranger_gone: bool = false
var cat_gone: bool = false
var lightning_timer: float = 9.0
var lightning_flash: float = 0.0

func _process(delta: float) -> void:
	animation_clock += delta
	lightning_timer -= delta
	if lightning_timer <= 0.0:
		lightning_flash = 0.3
		lightning_timer = randf_range(9.0, 17.0)
	if lightning_flash > 0.0:
		lightning_flash = maxf(0.0, lightning_flash - delta)
	if impossible_event:
		event_time += delta
	if animation_clock >= 0.11:
		animation_clock = 0.0
		rain_frame = (rain_frame + 1) % 4
		queue_redraw()

func start_impossible_event() -> void:
	impossible_event = true
	event_time = 0.0
	queue_redraw()

func hide_stranger() -> void:
	stranger_gone = true
	queue_redraw()

func hide_cat() -> void:
	cat_gone = true
	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(0, 0, 800, 360), Color("#080d18"))
	draw_rect(Rect2(0, 264, 800, 36), Color("#111722"))
	draw_rect(Rect2(0, 300, 800, 60), Color("#181c25"))
	draw_rect(Rect2(0, 302, 800, 2), Color("#313544"))
	draw_rect(Rect2(0, 330, 800, 2), Color("#10131b"))

	_draw_buildings()
	_draw_streetlights()
	_draw_shopfront()
	_draw_payphone()
	_draw_bus_stop()
	if not stranger_gone:
		_draw_stranger()
	_draw_park()
	if not cat_gone:
		_draw_cat()
	_draw_cafe()
	_draw_underpass()
	_draw_puddles()
	_draw_rain()
	_draw_lightning()
	if impossible_event:
		_draw_impossible_event()

func _draw_lightning() -> void:
	if lightning_flash <= 0.0:
		return
	var flash_alpha := minf(lightning_flash * 0.24, 0.08)
	draw_rect(Rect2(0, 0, 800, 360), Color(0.63, 0.76, 0.94, flash_alpha))
	var bolt_color := Color(0.78, 0.87, 0.98, minf(lightning_flash * 0.7, 0.2))
	draw_line(Vector2(300, 8), Vector2(286, 28), bolt_color, 2)
	draw_line(Vector2(286, 28), Vector2(296, 28), bolt_color, 2)
	draw_line(Vector2(296, 28), Vector2(280, 54), bolt_color, 2)

func _draw_buildings() -> void:
	for building_index in range(7):
		var x := building_index * 118 - 20
		var height := 154 + (building_index % 3) * 28
		draw_rect(Rect2(x, 250 - height, 108, height), Color("#111827"))
		draw_rect(Rect2(x + 4, 254 - height, 100, 4), Color("#1d2638"))
		draw_rect(Rect2(x + 8, 250 - height, 2, height - 8), Color("#1b2434"))
		for row in range(8):
			for col in range(4):
				var window_x := x + 18 + col * 22
				var window_y := 250 - height + 18 + row * 22
				if window_y > 240:
					continue
				var lit: bool = (row + col + building_index) % 7 == 0
				if impossible_event and event_time > 0.8:
					lit = true
				var window_color := Color("#d5be88") if lit else Color("#1a2535")
				draw_rect(Rect2(window_x, window_y, 9, 13), Color("#090e17"))
				draw_rect(Rect2(window_x + 1, window_y + 1, 7, 11), window_color)
				if lit:
					draw_rect(Rect2(window_x + 2, window_y + 2, 2, 8), Color("#e6d5aa", 0.45))
		draw_rect(Rect2(x + 10, 248 - height, 6, 8), Color("#222b3a"))
		draw_rect(Rect2(x + 86, 248 - height, 10, 8), Color("#252c39"))

func _draw_streetlights() -> void:
	for x in [80, 352, 624, 760]:
		draw_rect(Rect2(x, 150, 4, 112), Color("#202633"))
		draw_rect(Rect2(x - 9, 146, 22, 6), Color("#353a47"))
		draw_rect(Rect2(x - 5, 139, 14, 8), Color("#8a8b7f"))
		draw_rect(Rect2(x - 3, 141, 10, 4), Color("#c4b38d", 0.88))
		draw_rect(Rect2(x - 11, 150, 26, 2), Color("#c4b38d", 0.18))

func _draw_shopfront() -> void:
	draw_rect(Rect2(218, 174, 104, 82), Color("#151b28"))
	draw_rect(Rect2(224, 180, 92, 72), Color("#26303b"))
	draw_rect(Rect2(220, 174, 100, 10), Color("#6a5a50"))
	draw_rect(Rect2(224, 184, 92, 8), Color("#ba9b71"))
	draw_rect(Rect2(230, 198, 36, 34), Color("#101722"))
	draw_rect(Rect2(234, 202, 28, 26), Color("#40515d"))
	draw_rect(Rect2(274, 198, 36, 34), Color("#101722"))
	draw_rect(Rect2(278, 202, 28, 26), Color("#354754"))
	draw_rect(Rect2(230, 236, 76, 8), Color("#383b41"))
	draw_rect(Rect2(238, 239, 60, 2), Color("#8d826b"))
	draw_rect(Rect2(218, 252, 104, 5), Color("#10151d"))
	draw_rect(Rect2(266, 218, 4, 22), Color("#756558"))
	draw_rect(Rect2(254, 226, 20, 2), Color("#b09a77"))
	draw_rect(Rect2(250, 216, 26, 5), Color("#111720"))
	draw_rect(Rect2(254, 218, 18, 2), Color("#b6a37e"))

func _draw_payphone() -> void:
	draw_rect(Rect2(143, 233, 17, 40), Color("#121822"))
	draw_rect(Rect2(146, 236, 11, 34), Color("#414a52"))
	draw_rect(Rect2(148, 239, 7, 13), Color("#83a1a1"))
	draw_rect(Rect2(149, 241, 5, 3), Color("#d7c68e"))
	draw_rect(Rect2(148, 255, 7, 2), Color("#141a22"))
	draw_rect(Rect2(148, 260, 7, 2), Color("#b4aa91"))
	draw_rect(Rect2(150, 232, 3, 4), Color("#9b9d92"))
	draw_line(Vector2(154, 237), Vector2(158, 234), Color("#a5a595"), 1)

func _draw_bus_stop() -> void:
	draw_rect(Rect2(382, 214, 4, 52), Color("#343d49"))
	draw_rect(Rect2(451, 214, 4, 52), Color("#343d49"))
	draw_rect(Rect2(380, 211, 78, 4), Color("#6c7478"))
	draw_rect(Rect2(384, 218, 66, 29), Color("#293845", 0.78))
	draw_rect(Rect2(386, 220, 62, 25), Color("#71828a", 0.18))
	draw_rect(Rect2(390, 249, 57, 5), Color("#3d4147"))
	draw_rect(Rect2(395, 254, 4, 12), Color("#262b34"))
	draw_rect(Rect2(438, 254, 4, 12), Color("#262b34"))
	draw_rect(Rect2(389, 222, 14, 18), Color("#1b2532"))
	draw_rect(Rect2(391, 224, 10, 14), Color("#9e967c"))
	draw_rect(Rect2(391, 226, 10, 3), Color("#343944"))
	draw_rect(Rect2(390, 232, 8, 2), Color("#343944"))

func _draw_stranger() -> void:
	draw_rect(Rect2(427, 251, 12, 4), Color("#080b11"))
	draw_rect(Rect2(429, 232, 8, 8), Color("#323442"))
	draw_rect(Rect2(428, 239, 10, 16), Color("#242d3b"))
	draw_rect(Rect2(429, 232, 8, 3), Color("#181c28"))
	draw_rect(Rect2(431, 234, 2, 2), Color("#b8aa91"))
	draw_rect(Rect2(427, 244, 3, 9), Color("#242d3b"))
	draw_rect(Rect2(436, 244, 3, 9), Color("#242d3b"))
	draw_rect(Rect2(429, 254, 3, 4), Color("#171c26"))
	draw_rect(Rect2(434, 254, 3, 4), Color("#171c26"))

func _draw_park() -> void:
	draw_rect(Rect2(523, 204, 7, 57), Color("#292d35"))
	draw_rect(Rect2(508, 191, 38, 29), Color("#202a2d"))
	draw_rect(Rect2(514, 183, 28, 28), Color("#293633"))
	draw_rect(Rect2(520, 177, 14, 20), Color("#354038"))
	draw_rect(Rect2(520, 216, 6, 5), Color("#827d68"))
	draw_rect(Rect2(560, 250, 48, 5), Color("#454047"))
	draw_rect(Rect2(564, 254, 4, 11), Color("#30313a"))
	draw_rect(Rect2(600, 254, 4, 11), Color("#30313a"))
	draw_rect(Rect2(564, 246, 40, 4), Color("#6d5d55"))
	draw_rect(Rect2(592, 260, 8, 3), Color("#a9c5d0"))
	draw_rect(Rect2(595, 256, 4, 6), Color("#d4e5e5"))
	draw_rect(Rect2(594, 257, 6, 4), Color("#6ca8c8"))
	draw_rect(Rect2(576, 269, 16, 1), Color("#a8b3bb", 0.6))

func _draw_cat() -> void:
	var bob := 0 if rain_frame % 2 == 0 else -1
	draw_rect(Rect2(527, 283 + bob, 20, 4), Color("#080b11"))
	draw_rect(Rect2(530, 276 + bob, 12, 7), Color("#8e8b82"))
	draw_rect(Rect2(529, 273 + bob, 8, 6), Color("#a7a092"))
	draw_rect(Rect2(530, 271 + bob, 3, 4), Color("#a7a092"))
	draw_rect(Rect2(535, 271 + bob, 3, 4), Color("#a7a092"))
	draw_rect(Rect2(531, 274 + bob, 1, 1), Color("#17191e"))
	draw_rect(Rect2(535, 274 + bob, 1, 1), Color("#17191e"))
	draw_line(Vector2(541, 280 + bob), Vector2(547, 276 + bob), Color("#8e8b82"), 2)

func _draw_cafe() -> void:
	draw_rect(Rect2(660, 178, 102, 80), Color("#171b25"))
	draw_rect(Rect2(666, 184, 90, 67), Color("#32353d"))
	draw_rect(Rect2(664, 178, 96, 9), Color("#594847"))
	draw_rect(Rect2(669, 188, 84, 6), Color("#8d655d"))
	draw_rect(Rect2(672, 201, 31, 32), Color("#101722"))
	draw_rect(Rect2(676, 205, 23, 24), Color("#50616a"))
	draw_rect(Rect2(709, 201, 37, 46), Color("#332e30"))
	draw_rect(Rect2(714, 205, 27, 38), Color("#54433f"))
	draw_rect(Rect2(719, 213, 2, 4), Color("#c5a77c"))
	draw_rect(Rect2(676, 235, 21, 8), Color("#9b8a73"))
	draw_rect(Rect2(678, 237, 17, 4), Color("#ddd0b0"))
	draw_rect(Rect2(669, 252, 87, 5), Color("#11151d"))

func _draw_underpass() -> void:
	draw_rect(Rect2(736, 221, 64, 54), Color("#11151e"))
	draw_rect(Rect2(742, 226, 52, 48), Color("#272a34"))
	draw_rect(Rect2(748, 232, 40, 42), Color("#090c13"))
	draw_rect(Rect2(752, 237, 32, 37), Color("#11121a"))
	draw_rect(Rect2(756, 243, 24, 31), Color("#08090f"))
	for step in range(4):
		draw_line(Vector2(748 + step * 3, 261 + step * 3), Vector2(788 - step * 3, 261 + step * 3), Color("#323541"), 1)
	draw_rect(Rect2(736, 216, 64, 6), Color("#4b515d"))
	draw_rect(Rect2(742, 220, 52, 2), Color("#777d80"))

func _draw_puddles() -> void:
	for index in range(18):
		var x := (index * 47 + 17) % 780
		var y := 280 + (index * 13) % 68
		var width := 10 + (index % 4) * 5
		draw_rect(Rect2(x, y, width, 2), Color("#526174", 0.24))
		if index % 3 == 0:
			draw_rect(Rect2(x + 3, y + 3, width - 6, 1), Color("#8391a0", 0.22))

func _draw_rain() -> void:
	for x in range(0, 800, 13):
		var y := (x * 7 + rain_frame * 11) % 360
		draw_line(Vector2(x, y), Vector2(x - 2, y + 7), Color("#91afba", 0.38), 1)

func _draw_impossible_event() -> void:
	if event_time < 0.8:
		return
	var flash_alpha := 0.16 if int(event_time * 7.0) % 2 == 0 else 0.04
	draw_rect(Rect2(0, 0, 800, 360), Color(0.55, 0.75, 0.87, flash_alpha))
	draw_rect(Rect2(412, 244, 1, 24), Color("#d5e8ec"))
	draw_rect(Rect2(412 + int(sin(event_time * 8.0) * 5.0), 244, 1, 24), Color("#7db5d1", 0.75))
