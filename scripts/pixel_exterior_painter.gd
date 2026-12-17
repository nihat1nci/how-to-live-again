extends "res://scripts/atmosphere.gd"

const STREET := preload("res://assets/art/street.png")
const CARS := preload("res://assets/art/people_and_car.png")
const Figure := preload("res://scripts/figure.gd")
const WINDOWS := [
	Rect2(427, 223, 39, 43), Rect2(472, 223, 37, 43),
	Rect2(517, 223, 36, 43), Rect2(1276, 210, 39, 54),
	Rect2(902, 143, 16, 13), Rect2(928, 143, 17, 13)
]
var stranger := Figure.new()
const UI := preload("res://scripts/night_ui.gd")
var letters := UI.font(["Consolas", "DejaVu Sans Mono"], 1, 700)
var rings := 0

func _ready() -> void:
	super()
	stranger.stranger = true
	stranger.position = Vector2(819, 504)
	add_child(stranger)

func _draw() -> void:
	draw_texture_rect(STREET, Rect2(0, 0, 1600, 720), false)
	var moved := GameManager.seen("I06.PASS1") and not GameManager.chapter_one_complete
	var lost := GameManager.seen("I06.PASS2") and not GameManager.chapter_one_complete
	if moved:
		# Duplicate the original facade beyond the shelter and leave the old entrance dark.
		draw_texture_rect_region(STREET, Rect2(0, 0, 242, 498), Rect2(1070, 0, 288, 580))
		draw_texture_rect_region(STREET, Rect2(905, 0, 122 if not lost else 302, 494), Rect2(0, 0, 286, 580))
	_sign(944 if moved else 106, 439, "⌂   7", 66)
	_sign(481, 339, GameManager.t("MAP.STORE"), 110)
	_sign(768, 364, "1 min" if not GameManager.language else "1 dk", 90)
	_sign(1343, 338, "Somewhere", 160)
	for x in [1311, 1360]:
		draw_rect(Rect2(x - 4, 324, 9, 17), Color("#0b1722bd"))
	_sign(1526, 363, GameManager.t("MAP.SCHOOL") + "  →", 128)
	if not lost:
		_sign(1093, 426, GameManager.t("MAP.PARK") + "  ↑", 98)
	if GameManager.state.choices.get("I02.WARN") == "bus":
		for i in 105:
			var p := Vector2(664 + i % 35 * 5, 405 + floori(i / 35.0) * 15)
			draw_line(p, p + Vector2(-2, 9), Color("#a1c9df88"))
	if stranger.visible:
		var hand := stranger.position + Vector2(21, -51)
		draw_line(hand, hand + Vector2(11, 53), Color("#0a1019"), 4)
		draw_arc(hand - Vector2(4, 2), 5, PI, TAU, 10, Color("#d19761"), 3)
		draw_colored_polygon(PackedVector2Array([hand + Vector2(-5, 8), hand + Vector2(11, 46), hand + Vector2(9, 8)]), Color("#37415a"))
	light(Vector2(772, 355), Vector2(148, 110), Color(1, 0.71, 0.35, 0.15))
	_car()
	if GameManager.reflection_unlocked and not GameManager.seen("I05.CAFE"):
		_cafe()
	if GameManager.seen("I05.CAFE") and not GameManager.seen("I06.CALL"):
		light(Vector2(295, 411), Vector2(64, 97), Color("#98ffec", 0.30))
		_sign(295, 314, ("→ " + GameManager.t("MAP.SCHOOL")) if rings >= 3 else GameManager.t("MAP.RING") + " " + str(rings), 121)
	if lost:
		_sign(1510, 567, "← " + GameManager.t("MAP.SCHOOL"), 146)
		if GameManager.reflection_active or GameManager.seen("I06.STAIRS"):
			_draw_traces()
		if GameManager.seen("I06.STAIRS"):
			for i in 8:
				draw_rect(Rect2(1460 + i * 7, 498 - i * 10, 38, 8), Color("#577797"))
				draw_rect(Rect2(1460 + i * 7, 498 - i * 10, 38, 2), Color("#ceeaff"))
			if GameManager.seen("I01.FOLLOW"):
				for i in 6:
					var pt := Vector2(1392 + 14 * i, 521 - 4 * i)
					draw_circle(pt, 3, UI.AMBER)
					for dy in [-3, 0, 3]:
						draw_circle(pt + Vector2(4, dy), 1, UI.AMBER)
	if GameManager.chapter_one_complete:
		_draw_event()

func _sign(x: int, y: int, value: String, width: int) -> void:
	draw_rect(Rect2(x - width * 0.5, y - 16, width, 24), Color("#081522ec"))
	draw_string(letters, Vector2(x - width * 0.5, y + 1), value, HORIZONTAL_ALIGNMENT_CENTER, width, 14, Color("#efce98"))

func _cafe() -> void:
	var right := GameManager.seen("I05.GLASS")
	var x := 1396 if right else 1311
	draw_arc(Vector2(x, 410), 14, 0, TAU, 40, Color("#95e4ff"), 2)
	draw_arc(Vector2(x, 410), 21, 0, TAU, 40, Color("#6bc7f0"), 1)
	light(Vector2(x, 410), Vector2(61, 61), Color("#39b7fc", 0.3))
	if GameManager.reflection_active:
		draw_rect(Rect2(1303, 405, 12, 22), Color("#c3effd"))
		draw_rect(Rect2(1384, 411, 24, 15), Color("#ffeac2"))
		if right:
			for i in 8:
				var u := fposmod(i * 0.125 + clock * 0.32, 1.0)
				draw_circle(Vector2(1320 + 60 * u, 419 + 8 * sin(u * PI)), 2, Color("#a8efff"))

func _car() -> void:
	draw_set_transform(Vector2(568, 628), 0, Vector2(1, 0.23))
	draw_circle(Vector2.ZERO, 112, Color("#010815bd"))
	draw_set_transform(Vector2.ZERO)
	var source_x := 627 if GameManager.seen("I01.CAR") else 0
	draw_texture_rect_region(CARS, Rect2(443, 520, 250, 116), Rect2(source_x, 145, 627, 290))
	light(Vector2(688, 590), Vector2(122, 39), Color("#ffce89", 0.25))

func _draw_traces() -> void:
	# A pair of luminous tracks leads from the park to the stairwell.
	for i in 16:
		var p := Vector2(1190 + i * 22, 573 + sin(i * 0.28) * 31 - i * 3.0 + (i % 2) * 9)
		var strength := 0.4 + 0.5 * pow(maxf(0.0, cos(clock * 2.2 - i * 0.42)), 3)
		light(p, Vector2(24, 14), Color(0.06, 0.62, 1.0, strength * 0.6))
		draw_set_transform(p.round(), sin(i * 0.32 + PI * 0.5) * 0.4 - 0.2)
		draw_rect(Rect2(-6, -2, 3, 4), Color(0.58, 0.87, 1, strength))
		draw_rect(Rect2(-1, -2, 6, 4), Color(0.58, 0.87, 1, strength))
	draw_set_transform(Vector2.ZERO)
	light(Vector2(1528, 451), Vector2(75, 95), Color(0.16, 0.66, 1, 0.48))
	glint(Vector2(1528, 454), Color("#a8efff"), 16)

func _draw_event() -> void:
	var fade := smoothstep(0.35, 1.25, clock)
	for pane: Rect2 in WINDOWS:
		draw_rect(pane, Color(1, 0.72, 0.39, 0.34 * fade))
		draw_line(pane.get_center() - Vector2(0, pane.size.y * 0.5), pane.get_center() + Vector2(0, pane.size.y * 0.5), Color(0.08, 0.09, 0.14, fade), 2)
		light(pane.get_center(), pane.size * 2.1, Color(1, 0.6, 0.2, 0.34 * fade))
	light(Vector2(1528, 451), Vector2(64, 76), Color(1, 0.64, 0.38, fade * 0.5))
