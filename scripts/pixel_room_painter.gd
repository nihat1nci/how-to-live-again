extends "res://scripts/atmosphere.gd"

const ROOM := preload("res://assets/art/room.png")
const UI := preload("res://scripts/night_ui.gd")
const WINDOW := Rect2(677, 20, 197, 102)
var digits := UI.font(["Consolas", "DejaVu Sans Mono"], 2, 700)
var door_unlocked := false
var highlighted_object := ""
var knock_start := -10.0
var tv_start := -10.0
var mirror_start := -10.0
var clock_dark_until := 0.0

func set_objective_highlight(target: String) -> void:
	highlighted_object = target

func unlock_door() -> void:
	door_unlocked = true

func _draw() -> void:
	draw_texture_rect(ROOM, Rect2(0, 0, 1280, 720), false)
	var flicker := 0.17 + sin(clock * 3.0) * 0.021 + sin(clock * 13.0) * 0.009
	light(Vector2(278, 112), Vector2(112, 92), Color(1.0, 0.55, 0.20, flicker))
	light(Vector2(717, 550), Vector2(68, 66), Color(1.0, 0.59, 0.17, flicker))
	_draw_clock()
	_draw_window()
	_details()
	if GameManager.has_item("ticket"):
		_draw_phone()
	if highlighted_object == "book":
		glint(Vector2(639, 365), Color("#f2c99b"))
	elif highlighted_object == "drawer":
		glint(Vector2(294, 174), Color("#f2c99b"))
	if GameManager.has_item("photo"):
		draw_rect(Rect2(511, 367, 40, 33), Color("#51342a"))
		for i in 4:
			draw_line(Vector2(512, 372+i*7), Vector2(550, 372+i*7), Color("#38211e"), 1)
	elif GameManager.has_item("ticket"):
		light(Vector2(530, 381), Vector2(65, 53), Color("#8dcfff", 0.31))
		glint(Vector2(543, 370), Color("#fff5c7"), 10)
	if door_unlocked:
		draw_line(Vector2(1214, 303), Vector2(1214, 491), Color("#f9be79", 0.63), 2)
		light(Vector2(1212, 391), Vector2(34, 105), Color("#f5ae62", 0.35))
		glint(Vector2(1221, 391), Color("#ffdf91"))

func _draw_clock() -> void:
	draw_set_transform(Vector2(532, 126))
	draw_rect(Rect2(-48, -16, 96, 38), Color("#050a11", 0.76))
	draw_rect(Rect2(-47, -18, 94, 36), Color("#111820"))
	draw_rect(Rect2(-47, -18, 94, 36), Color("#4f4941"), false, 2)
	if clock > clock_dark_until:
		draw_string(digits, Vector2(-38, 8), "03:17", HORIZONTAL_ALIGNMENT_CENTER, 77, 21, Color("#ffbc78"))
	draw_set_transform(Vector2.ZERO)
	light(Vector2(532, 126), Vector2(65, 29), Color("#f89146", 0.12))

func _details() -> void:
	var beat := clock - knock_start
	if beat < 1.15:
		var active := beat < 0.12 or (beat >= 0.23 and beat < 0.35) or (beat >= 0.58 and beat < 1.05)
		if active:
			var dx := 0 if GameManager.still_mode else roundi(2 * sin(beat * 90))
			draw_texture_rect_region(ROOM, Rect2(53 + dx, 317, 185, 18), Rect2(69, 414, 242, 24))
			light(Vector2(200, 325), Vector2(68, 28), Color("#efb776", 0.43))
	# Tear-off calendar, dishes and note each have their own interaction footprint.
	draw_rect(Rect2(105, 461, 31, 34), Color("#dfc69e"))
	draw_rect(Rect2(105, 461, 31, 7), Color("#934731"))
	for i in 15:
		draw_rect(Rect2(109 + i % 5 * 5, 472 + floori(i / 5.0) * 6, 3, 3), Color("#533a32"))
	draw_line(Vector2(127, 488), Vector2(134, 488), Color("#ac4433"), 2)
	for x in [996, 1019]:
		draw_set_transform(Vector2(x, 162), 0, Vector2(1, 0.43))
		draw_circle(Vector2.ZERO, 13, Color("#d8c7ae"))
		draw_circle(Vector2.ZERO, 9, Color("#756357"), false, 2)
		draw_set_transform(Vector2.ZERO)
	draw_rect(Rect2(1075, 142, 18, 20), Color("#e5d299"))
	for y in [147, 151, 155]:
		draw_line(Vector2(1079, y), Vector2(1090, y), Color("#614331"), 1)
	var tv := clock - tv_start
	if tv < 1.2:
		draw_rect(Rect2(745, 147, 62, 51), Color("#091421"))
	else:
		_draw_static()
		if tv < (1.85 if GameManager.still_mode else 1.38):
			for x in [762, 785]:
				draw_rect(Rect2(x, 155, 6, 29), Color("#ded0b4"))
				draw_circle(Vector2(x + 3, 175), 6, Color("#bb8974"))
	var age := clock - mirror_start
	if age < 3.3:
		if GameManager.still_mode:
			draw_circle(Vector2(407, 79), 8, Color("#a2d7e9", 0.75))
			for i in 4:
				draw_line(Vector2(401 + i * 4, 75), Vector2(400 + i * 4, 64 + abs(i - 2)), Color("#a2d7e9"), 2)
		else:
			var y := 80 - 25 * smoothstep(1.4, 1.7, age)
			draw_circle(Vector2(407, y), 15, Color("#0b1828", 0.91))
			draw_rect(Rect2(392, y + 13, 30, 5), Color("#aa4232"))
			draw_rect(Rect2(390, y + 18, 34, 94 - y), Color("#152b42"))
			for x in [401, 411]:
				draw_rect(Rect2(x, y, 3, 3), Color("#efcc96"))

func _draw_window() -> void:
	var flash := 0.0 if GameManager.still_mode else maxf(0, 1.0 - absf(fmod(clock, 15.0) - 7.4) * 3.2)
	light(Vector2(775, 96), Vector2(252, 230), Color(0.34, 0.68, 1, 0.05 + flash * 0.21))
	for i in 53:
		var x := int(WINDOW.position.x + fposmod(i * 47.1, WINDOW.size.x))
		if x > 770 and x < 784:
			continue
		var y := int(WINDOW.position.y + fposmod(i * 13.2 + clock * (22 + i % 8 * 13), WINDOW.size.y - 10))
		draw_rect(Rect2(x, y, 1, 3 + i % 7), Color(0.65, 0.88, 1, 0.18 + i % 4 * 0.06))

func _draw_static() -> void:
	var frame := int(clock * 13)
	light(Vector2(774, 181), Vector2(88, 74), Color(0.31, 0.76, 1, 0.12 + 0.04 * sin(frame)))
	for i in 95:
		var x := 750 + (i * 31 + frame * 7) % 49
		var y := 152 + (i * 17 + frame * 9) % 39
		draw_rect(Rect2(x, y, 1 + (i + frame) % 6, 1), Color(0.69, 0.87, 0.94, 0.11 + 0.08 * (i % 3)))

func _draw_phone() -> void:
	var incoming := highlighted_object == "phone"
	var pulse := 0.5 + 0.5 * sin(clock * 3.7)
	var p := Vector2(743, 569)
	if incoming and pulse > 0.8 and not GameManager.still_mode:
		p.x += roundf(sin(clock * 42))
	draw_set_transform(p, 0.16)
	draw_rect(Rect2(-9, -13, 19, 29), Color("#080c14"))
	draw_rect(Rect2(-8, -13, 17, 27), Color("#56717e"), false, 1)
	draw_rect(Rect2(-6, -10, 13, 20), Color("#92e6ff") if incoming else Color("#31546a"))
	draw_rect(Rect2(-4, -4, 9, 2), Color("#f6faff"))
	draw_rect(Rect2(-4, 0, 6, 1), Color("#ccdce3"))
	draw_set_transform(Vector2.ZERO)
	if incoming:
		light(p, Vector2(50, 39), Color(0.33, 0.78, 1.0, 0.22 + 0.27 * pulse))
		glint(p + Vector2(9, -13), Color("#b2eeff"), 9)
