extends "res://scripts/atmosphere.gd"

const ART := preload("res://assets/art/chapter_one.png")
const UI := preload("res://scripts/night_ui.gd")
const CELLS := {"hall": Vector2.ZERO, "market": Vector2.RIGHT, "park": Vector2.DOWN, "school": Vector2.ONE}
const PEOPLE := preload("res://assets/art/people_and_car.png")
var place := "hall"
var memory := false
var cat_x := 361.0
var face := UI.font(["Consolas", "DejaVu Sans Mono"], 1, 700)

func feed_cat() -> void:
	var approach := create_tween()
	approach.tween_property(self, "cat_x", 395.0, 0.35)
	approach.tween_interval(0.7)
	approach.tween_property(self, "cat_x", 223.0, 1.0)

func _draw() -> void:
	var cell := ART.get_size() / 2
	var region := Rect2(CELLS[place] * cell + Vector2(2, 2), cell - Vector2(4, 4))
	draw_texture_rect_region(ART, Rect2(0, 0, 960, 540), region)
	match place:
		"hall":
			_exit(837, 445, "MAP.OUT", false)
			light(Vector2(194, 310), Vector2(90, 205), Color("#ffc77b", 0.16))
			glint(Vector2(191, 306), UI.AMBER)
			glint(Vector2(681, 343), UI.AMBER)
			if not GameManager.has_item("number"):
				glint(Vector2(896, 221), UI.AMBER, 9)
		"market":
			_exit(841, 335, "MAP.OUT", false)
			glint(Vector2(644, 244), UI.AMBER)
			if not GameManager.seen("I01.FOLLOW"):
				_cat(Vector2(cat_x, 402))
			if GameManager.seen("I01.FOOD"):
				draw_rect(Rect2(386, 405, 29, 7), Color("#9a5c42"))
				draw_rect(Rect2(384, 401, 33, 4), Color("#dca869"))
			light(Vector2(504, 34), Vector2(366, 145), Color("#c4f6fc", 0.12))
		"park": _park()
		"school": _school()

func _exit(x: int, y: int, key: String, left: bool) -> void:
	var label := "‹ " + GameManager.t(key) if left else GameManager.t(key) + " ›"
	draw_rect(Rect2(x, y, 104, 26), Color("#101a25eb"))
	draw_string(face, Vector2(x, y + 18), label, HORIZONTAL_ALIGNMENT_CENTER, 104, 13, UI.AMBER)

func _cat(p: Vector2) -> void:
	draw_set_transform(p, 0, Vector2(1, 0.24))
	draw_circle(Vector2.ZERO, 26, Color("#03081399"))
	draw_set_transform(Vector2.ZERO)
	draw_texture_rect_region(PEOPLE, Rect2(p - Vector2(29, 52), Vector2(58, 54)), Rect2(690, 670, 472, 450))

func _park() -> void:
	_exit(12, 455, "MAP.OUT", true)
	light(Vector2(569, 81), Vector2(136, 175), Color("#ffbd79", 0.16))
	# Keep the beds dormant. Water changes the soil and the hose, never the blooms.
	for x in [217, 635]:
		var soil := Color("#292321" if GameManager.seen("I03.WATER") else "#65432c")
		draw_line(Vector2(x - 41, 329), Vector2(x + 41, 329), soil, 3)
		for speck in 16:
			draw_circle(Vector2(x - 40 + speck * 5, 328 + speck % 3), 1.6, soil.lightened(0.12 * (speck % 2)))
		if GameManager.seen("I03.WATER"):
			draw_line(Vector2(x - 30, 328), Vector2(x + 23, 328), Color("#6eb4bd"), 2)
	if not GameManager.seen("I03.BENCH"):
		draw_set_transform(Vector2(448, 337), -0.13 if GameManager.seen("I03.DEFER") else -0.06)
		draw_texture_rect_region(ART, Rect2(-67, -4, 131, 11), Rect2(268, 707, 132, 11))
		draw_line(Vector2(-65, -4), Vector2(63, -4), Color("#b37648"), 1)
		draw_set_transform(Vector2.ZERO)
	_mara()
	if GameManager.seen("I03.MARA"):
		glint(Vector2(805, 298), Color("#93daff"), 9)
		if not GameManager.has_item("coupling"):
			draw_arc(Vector2(125, 305), 8, 0, TAU, 18, UI.AMBER, 3)
		elif not GameManager.seen("I03.WATER"):
			glint(Vector2(636, 334), UI.AMBER)
		if not GameManager.seen("I03.BENCH"):
			glint(Vector2(484, 326), UI.AMBER)
	for x in [239, 253]:
		draw_rect(Rect2(x, 322, 9, 10), Color("#9e6344"))
		draw_rect(Rect2(x+1, 323, 2, 7), Color("#d9a163"))
		draw_line(Vector2(x, 322), Vector2(x+9, 322), Color("#f5dca1"), 2)
		draw_line(Vector2(x-2, 333), Vector2(x+11, 333), Color("#ccb799"), 1)
	if GameManager.life_count() >= 4:
		glint(Vector2(552, 455), UI.AMBER)
	if memory or GameManager.reflection_unlocked:
		for i in 3:
			var radius := 12.0 + 11 * i + (0.0 if GameManager.still_mode else sin(clock * 2.0 + i) * 2.5)
			draw_set_transform(Vector2(797, 388), 0, Vector2(1, 0.37))
			draw_arc(Vector2.ZERO, radius, 0, TAU, 46, Color("#91e8ff"), 2)
			draw_set_transform(Vector2.ZERO)
		light(Vector2(797, 388), Vector2(96, 42), Color("#3aaeff", 0.45))
		if memory or GameManager.reflection_active:
			draw_rect(Rect2(420, 289, 39, 28), Color("#50687a"))
			draw_arc(Vector2(440, 290), 9, PI, TAU, 12, Color("#a9dbf6"), 2)
			for i in 4:
				draw_rect(Rect2(713 + i * 16, 383 + i % 2 * 6, 9, 4), Color("#b8e3f1"))

func _mara() -> void:
	draw_set_transform(Vector2(354, 387), 0, Vector2(1, 0.25))
	draw_circle(Vector2.ZERO, 32, Color("#040919aa"))
	var working := not GameManager.seen("I03.BENCH") and not GameManager.still_mode
	var tilt := 0.04 + sin(clock * 2.3) * 0.024 if working else 0.0
	draw_set_transform(Vector2(354, 387), tilt)
	draw_texture_rect_region(PEOPLE, Rect2(-23, -124, 46, 126), Rect2(187, 480, 270, 733))
	draw_set_transform(Vector2.ZERO)

func _school() -> void:
	_exit(85, 361, "MAP.OUT", true)
	light(Vector2(568, 193), Vector2(187, 133), Color("#ffbe69", 0.27))
	var dark := Color("#433327")
	draw_circle(Vector2(569, 205), 17, dark)
	for i in 6:
		draw_rect(Rect2(553 + 5*i, 184 + (i*7) % 6, 7, 10), dark)
	draw_rect(Rect2(579, 205, 10, 4), dark)
	draw_rect(Rect2(560, 215, 15, 9), dark)
	draw_rect(Rect2(551, 221, 31, 34), Color("#49291e"))
	draw_line(Vector2(553, 222), Vector2(575, 222), Color("#8b4526"), 4)
	draw_line(Vector2(553, 229), Vector2(543, 249), dark, 8)
	var x := 596.0 + (0.0 if GameManager.still_mode else sin(clock * 2.3) * 22)
	draw_line(Vector2(580, 228), Vector2(x, 244), dark, 8)
	draw_rect(Rect2(x, 240, 36, 10), Color("#943c25"))
	draw_rect(Rect2(x, 231, 14, 11), Color("#82301e"))
	draw_rect(Rect2(x + 27, 235, 5, 8), dark)
	for dx in [6, 16, 29]:
		draw_circle(Vector2(x + dx, 251), 4, dark)
