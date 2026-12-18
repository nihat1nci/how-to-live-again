extends "res://scripts/atmosphere.gd"

const ART := preload("res://assets/art/chapter_one.png")
const GARDEN := preload("res://assets/art/garden.png")
const TABBY := preload("res://assets/art/tabby.png")
const UI := preload("res://scripts/night_ui.gd")
const CELLS := {"hall": Vector2.ZERO, "market": Vector2.RIGHT, "park": Vector2.DOWN, "school": Vector2.ONE}
const PEOPLE := preload("res://assets/art/people_and_car.png")
const ENCOUNTERS := preload("res://assets/art/encounters.png")
var place := "hall"
var memory := false
var cat_x := 361.0
var face := UI.font(["Consolas", "DejaVu Sans Mono"], 1, 700)

var feeding := false
var eating := false
var cat_right := false

func _ready() -> void:
	super()
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS

func feed_cat() -> void:
	if feeding:
		return
	feeding = true
	cat_right = true
	var walk := create_tween()
	walk.tween_property(self, "cat_x", 396.0, 0.50)
	walk.tween_callback(func(): eating = true)
	walk.tween_interval(0.78)
	walk.tween_callback(func():
		eating = false
		cat_right = false
	)
	walk.tween_property(self, "cat_x", 223.0, 2.12)
	walk.tween_callback(func(): feeding = false)

func _draw() -> void:
	if place == "park":
		draw_texture_rect(GARDEN, Rect2(0, 0, 960, 540), false)
		_park()
		return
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
			if GameManager.seen("I01.FOOD"):
				light(Vector2(422, 407), Vector2(25, 6), Color("#040914d4"))
				draw_texture_rect_region(TABBY, Rect2(405, 388, 34, 21), Rect2(929, 1042, 221, 140), Color("#e1d7bf"))
			if not GameManager.seen("I01.FOLLOW"):
				_cat(Vector2(cat_x, 404))
			light(Vector2(504, 34), Vector2(366, 145), Color("#c4f6fc", 0.12))
		"school": _school()

func _exit(x: int, y: int, key: String, left: bool) -> void:
	var label := "‹ " + GameManager.t(key) if left else GameManager.t(key) + " ›"
	var baseline := Vector2(x, y + 18)
	light(baseline + Vector2(52, -5), Vector2(66, 18), Color("#061221", 0.67))
	draw_string_outline(face, baseline, label, HORIZONTAL_ALIGNMENT_CENTER, 104, 13, 3, Color("#08111bcd"))
	draw_string(face, baseline, label, HORIZONTAL_ALIGNMENT_CENTER, 104, 13, Color("#eed3a6"))

func _cat(p: Vector2) -> void:
	var frame := 6
	if eating:
		frame = 7
	elif feeding:
		frame = floori(absf(cat_x - 396.0) / 6.0) % 6
	var row := floori(frame / 3.0)
	var source := Rect2(frame % 3 * 418, [43, 442, 860][row], 414, 330)
	light(p + Vector2(0, 1), Vector2(37, 8), Color("#050e18ed"))
	var dip := sin(clock * 8.0) * 0.75 if eating and not GameManager.still_mode else 0.0
	draw_set_transform(p, 0, Vector2(-1 if cat_right else 1, 1))
	draw_texture_rect_region(TABBY, Rect2(-34, -54 + dip, 68, 55 - dip), source, Color("#f0e7d7"))
	draw_set_transform(Vector2.ZERO)

func _park() -> void:
	_exit(12, 455, "MAP.OUT", true)
	light(Vector2(579, 91), Vector2(140, 177), Color("#ffbd79", 0.12))
	if GameManager.seen("I03.WATER"):
		# Darken only the painted earth. The flowers do not bloom in Chapter I.
		var ratio := GARDEN.get_size() / Vector2(960, 540)
		for bed: Rect2 in [Rect2(182, 334, 55, 7), Rect2(608, 334, 79, 7)]:
			draw_texture_rect_region(GARDEN, bed, Rect2(bed.position * ratio, bed.size * ratio), Color("#99afbe"))
			light(bed.get_center(), Vector2(45, 3), Color("#8ebbaa", 0.23))
		if not GameManager.still_mode:
			var drop := fposmod(clock * 0.65, 1.0)
			var p := Vector2(624, 366 + 22 * drop * drop)
			draw_line(p, p + Vector2(0, 1.7), Color("#b9dded", 0.48 * (1 - drop)), 1, true)
	if GameManager.seen("I03.MARA"):
		var task := GameManager.pending_park_task()
		if task == "I03.BOARD_TASK":
			light(Vector2(483, 335), Vector2(39, 14), Color("#ffca82", 0.4))
		elif task == "I03.WATER_TASK":
			light(Vector2(624, 355), Vector2(20, 15), Color("#ffc375", 0.48))
		elif not GameManager.reflection_unlocked:
			light(Vector2(807, 333), Vector2(55, 35), Color("#92deff", 0.32))
		if not GameManager.has_item("coupling"):
			light(Vector2(157, 352), Vector2(15, 12), Color("#ffbf72", 0.38))
	if GameManager.life_count() >= 4:
		light(Vector2(552, 455), Vector2(17, 8), Color("#ffc675", 0.36))
	if memory or GameManager.reflection_unlocked:
		var p := Vector2(811, 390)
		light(p, Vector2(85, 22), Color("#399eda", 0.38))
		draw_set_transform(p, 0, Vector2(1, 0.25))
		for i in 3:
			var phase := fposmod(i / 3.0 + (0.0 if GameManager.still_mode else clock * 0.33), 1.0)
			draw_arc(Vector2.ZERO, 10 + 40 * phase, -0.4, PI + 0.3, 36, Color("#a6e7ff", 0.61 * (1 - phase)), 1.2, true)
		draw_set_transform(Vector2.ZERO)
	_mara()

func _mara() -> void:
	var feet := Vector2(308, 395)
	light(feet, Vector2(49, 11), Color("#050910ea"))
	var working := not GameManager.seen("I03.BENCH") and not GameManager.still_mode
	var tilt := 0.025 + sin(clock * 2.3) * 0.012 if working else 0.0
	draw_set_transform(feet, tilt)
	draw_texture_rect_region(PEOPLE, Rect2(-36, -198, 73, 201), Rect2(187, 480, 270, 733), Color("#eee4d9"))
	draw_set_transform(Vector2.ZERO)

func _school() -> void:
	_exit(85, 361, "MAP.OUT", true)
	light(Vector2(568, 193), Vector2(187, 133), Color("#ffbe69", 0.27))
	var glide := 0.0 if GameManager.still_mode else sin(clock * 1.85) * 3.0
	# The child sits inside the far room. Repaint the window frame over his arm.
	draw_texture_rect_region(ENCOUNTERS, Rect2(536 + glide * 0.30, 216, 52, 39), Rect2(843, 29, 630, 465), Color("#ffe6c6ed"))
	draw_texture_rect_region(ENCOUNTERS, Rect2(574 + glide, 242, 19, 13), Rect2(876, 614, 500, 345), Color("#ffe6d0eb"))
	var cell := ART.get_size() * 0.5
	var ratio := (cell - Vector2(4, 4)) / Vector2(960, 540)
	for trim: Rect2 in [Rect2(570, 212, 6, 44), Rect2(528, 254, 75, 4)]:
		draw_texture_rect_region(ART, trim, Rect2(cell + Vector2(2, 2) + trim.position * ratio, trim.size * ratio))
