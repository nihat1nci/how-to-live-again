extends "res://scripts/atmosphere.gd"

const STREET := preload("res://assets/art/market_open.png")
const PASSAGE := preload("res://assets/art/passage.png")
const MEMORIES := preload("res://assets/art/memories.png")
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
var enamel := UI.font(["Georgia", "DejaVu Serif"], 1, 700)
var rings := 0
var reveal := 0.0
var car := Node2D.new()

func _ready() -> void:
	super()
	stranger.stranger = true
	stranger.position = Vector2(819, 504)
	add_child(stranger)
	add_child(car)
	car.draw.connect(_car)

func _process(delta: float) -> void:
	super(delta)
	var discovered := GameManager.seen("I06.STAIRS") and not GameManager.chapter_one_complete
	var focus := GameManager.seen("I06.PASS2") and GameManager.reflection_active and not GameManager.chapter_one_complete
	var target := 1.0 if discovered or focus else 0.0
	reveal = target if GameManager.still_mode else move_toward(reveal, target, delta * 2.4)

func _draw() -> void:
	draw_texture_rect(STREET, Rect2(0, 0, 1600, 720), false)
	var moved := GameManager.seen("I06.PASS1") and not GameManager.chapter_one_complete
	var lost := GameManager.seen("I06.PASS2") and not GameManager.chapter_one_complete
	if lost and reveal > 0:
		# Only the eastern end changes. The shop must stay open in both versions of the street.
		var east := Rect2(1100, 0, 500, 720)
		var ratio := PASSAGE.get_size() / Vector2(1600, 720)
		draw_texture_rect_region(PASSAGE, east, Rect2(east.position * ratio, east.size * ratio), Color(Color.WHITE, smoothstep(0.0, 1.0, reveal)))
	if moved:
		# The building moves one bay at a time. Keep the skyline and its wires
		# intact, cropping at the parapet and never compressing the windows.
		draw_texture_rect_region(STREET, Rect2(0, 0, 243, 498), Rect2(1101, 0, 284, 582))
		var width := 296.0 if lost else 126.0
		var pixels := width * STREET.get_width() / 1600.0
		draw_texture_rect_region(STREET, Rect2(905, 52, width, 446), Rect2(279 - minf(pixels, 279), 61, minf(pixels, 279), 521))
	_street_signs(moved, lost)
	if GameManager.state.choices.get("I02.WARN") == "bus":
		for i in 105:
			var p := Vector2(664 + i % 35 * 5, 405 + floori(i / 35.0) * 15)
			draw_line(p, p + Vector2(-2, 9), Color("#a1c9df88"))
	light(Vector2(772, 355), Vector2(148, 110), Color(1, 0.71, 0.35, 0.15))
	if GameManager.reflection_unlocked and not GameManager.seen("I05.CAFE"):
		_cafe()
	if GameManager.seen("I05.CAFE") and not GameManager.seen("I06.CALL"):
		light(Vector2(295, 411), Vector2(64, 97), Color("#98ffec", 0.30))
		if rings >= 3:
			_paint(296, 409, "→", letters, 27, Color("#e1fff5"))
		else:
			for i in rings:
				light(Vector2(286 + i * 11, 357), Vector2(8, 6), Color("#96f2da", 0.8))
	if lost:
		_water_sign()
		if reveal > 0:
			light(Vector2(1521, 448), Vector2(86, 103), Color("#62c5fa", reveal * 0.19))
			if GameManager.seen("I01.FOLLOW"):
				_pawprints()
	if GameManager.chapter_one_complete:
		_draw_event()

func _paint(x: int, baseline: int, value: String, font: Font, points: int, tint: Color) -> void:
	var start := Vector2(roundf(x - font.get_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, -1, points).x * 0.5), baseline)
	draw_string_outline(font, start, value, HORIZONTAL_ALIGNMENT_LEFT, -1, points, 2, Color("#100e13ae"))
	draw_string(font, start, value, HORIZONTAL_ALIGNMENT_LEFT, -1, points, tint)

func _street_signs(moved: bool, lost: bool) -> void:
	# Paint on the masonry and striped canvas. The shop's letters are in the painting.
	_paint(944 if moved else 109, 447, "7", enamel, 20, Color("#e8c997"))
	_paint(1334, 346, "Somewhere", enamel, 20, Color("#edc997"))
	_paint(1527, 381, GameManager.t("MAP.SCHOOL") + "  →", letters, 14, Color("#e0d5b5"))
	if not lost:
		# A weathered green enamel plaque fixed to the park fence.
		var plate := Rect2(1044, 447, 86, 23)
		draw_rect(plate, Color("#173632"))
		draw_rect(plate.grow(-2), Color("#80957c"), false, 1)
		for x in [1049, 1125]:
			draw_circle(Vector2(x, 458), 1.3, Color("#969477"))
		_paint(1087, 463, GameManager.t("MAP.PARK") + " ↑", letters, 13, Color("#dad4ae"))
	# The arrival readout hangs from the left side of the shelter roof.
	for x in [669, 724]:
		draw_line(Vector2(x, 333), Vector2(x, 344), Color("#162028"), 3)
	draw_rect(Rect2(660, 343, 74, 25), Color("#39454a"))
	draw_rect(Rect2(662, 345, 70, 21), Color("#161a1b"))
	light(Vector2(697, 356), Vector2(39, 13), Color("#e69032", 0.20))
	_paint(697, 361, "1 dk" if GameManager.language else "1 min", letters, 15, Color("#ffc870"))

func _cafe() -> void:
	var right := GameManager.seen("I05.GLASS")
	var center := Vector2(1396 if right else 1322, 410)
	if GameManager.reflection_active:
		var cell := MEMORIES.get_size() * 0.5
		var origin := Vector2(cell.x if right else 0.0, cell.y)
		# The recollection is reflected behind four panes, with the original mullions between them.
		for i in 4:
			var pane := Rect2(1310 + 28 * i, 381, 25, 57)
			var source := Rect2(origin + Vector2(12 + 203 * i, 12), Vector2(183, cell.y - 24))
			draw_texture_rect_region(MEMORIES, pane, source, Color("#abd8f380"))
	light(center, Vector2(53, 44), Color("#39b7fc", 0.26))
	for i in 2:
		var phase := fposmod((0.0 if GameManager.still_mode else clock * 0.44) + i * 0.5, 1.0)
		draw_arc(center, 8 + 16 * phase, 0, TAU, 40, Color("#a3ecff", 0.87 - phase * 0.75), 1.3, true)

func _car() -> void:
	car.draw_set_transform(Vector2(568, 642), 0, Vector2(1, 0.105))
	car.draw_circle(Vector2.ZERO, 172, Color("#010815bd"))
	car.draw_set_transform(Vector2.ZERO)
	var source_x := 627 if GameManager.seen("I01.CAR") else 0
	car.draw_texture_rect_region(CARS, Rect2(375, 488, 386, 178), Rect2(source_x, 145, 627, 290))
	car.draw_texture_rect(glow, Rect2(613, 557, 282, 82), false, Color("#ffce89", 0.25))

func _water_sign() -> void:
	# The lettering lies in the wet pavement, inverted and broken up by ripples.
	var shimmer := 0.0 if GameManager.still_mode else sin(clock * 2.3)
	draw_set_transform(Vector2(1503 + shimmer, 560), -0.03, Vector2(1, -0.54))
	draw_string(letters, Vector2(-52, 4), "←  " + GameManager.t("MAP.SCHOOL"), HORIZONTAL_ALIGNMENT_CENTER, 104, 15, Color("#f8cf88ac"))
	draw_set_transform(Vector2.ZERO)
	light(Vector2(1503, 559), Vector2(73, 9), Color("#e1ad66", 0.12))

func _pawprints() -> void:
	var pad := PackedVector2Array([Vector2(-2, -1.9), Vector2(-0.4, -2.1), Vector2(1, -1), Vector2(1, 1), Vector2(-0.4, 2.1), Vector2(-2, 1.9), Vector2(-1.6, 0)])
	for i in 6:
		var step := Vector2(1376 + 16 * i, 529 - 4 * i + (i % 2) * 6)
		var ink := Color("#061624", reveal * (0.48 + 0.06 * i))
		draw_set_transform(step, -0.12 - i * 0.04, Vector2(1.1, 0.78))
		draw_colored_polygon(pad, ink)
		for toe in 4:
			draw_circle(Vector2(2.7 - absf(toe - 1.5), (toe - 1.5) * 1.5), 0.67, ink, true, -1, true)
	draw_set_transform(Vector2.ZERO)

func _draw_event() -> void:
	var fade := smoothstep(0.35, 1.25, clock)
	for pane: Rect2 in WINDOWS:
		draw_rect(pane, Color(1, 0.72, 0.39, 0.34 * fade))
		draw_line(pane.get_center() - Vector2(0, pane.size.y * 0.5), pane.get_center() + Vector2(0, pane.size.y * 0.5), Color(0.08, 0.09, 0.14, fade), 2)
		light(pane.get_center(), pane.size * 2.1, Color(1, 0.6, 0.2, 0.34 * fade))
	light(Vector2(1528, 451), Vector2(64, 76), Color(1, 0.64, 0.38, fade * 0.5))
