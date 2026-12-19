extends "res://scripts/atmosphere.gd"

const WorldArt := preload("res://scripts/world_art.gd")
const ART := WorldArt.ART
const GARDEN := WorldArt.GARDEN
const TABBY := preload("res://assets/art/tabby.png")
const UI := preload("res://scripts/night_ui.gd")
const PEOPLE := preload("res://assets/art/people_and_car.png")
const ENCOUNTERS := preload("res://assets/art/encounters.png")
const BOY := preload("res://assets/art/schoolboy.png")
const WAITING_BOY := preload("res://assets/art/corridor_boy.png")
const WINDOW_FEET := Vector2(630, 393)
var looking_right := false
const POSES := [Rect2(180, 6, 273, 613), Rect2(775, 5, 305, 615), Rect2(165, 646, 286, 598)]
const BALL := Rect2(812, 799, 254, 255)
const BALL_START := Vector2(445, 374)
const BALL_PASS := Vector2(327, 440)
const BALL_GOAL := Vector2(555, 354)
signal landed
var rolling := false
var shooting := false
var motion := 0.0
var chalk := UI.font(["Segoe Print", "Comic Sans MS", "DejaVu Serif"], 0, 500)
var place := "hall"
var memory := false
var show_actors := true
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
	WorldArt.background(self, place, 0.0, show_actors)
	match place:
		"park": _park()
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
			if GameManager.crossing > 0:
				light(Vector2(125, 238), Vector2(180, 233), Color("#69baca", 0.21))
				light(Vector2(135, 398), Vector2(137, 65), Color("#679db4", 0.13))
				light(Vector2(876, 369), Vector2(127, 138), Color("#c68955", 0.13))
			else:
				light(Vector2(504, 34), Vector2(366, 145), Color("#c4f6fc", 0.12))
		"school": _school()
		"corridor":
			_exit(8, 454, "MAP.OUT", true)
			if GameManager.seen("II02.UPSTAIRS"):
				glint(Vector2(465, 267), UI.AMBER)
			if GameManager.seen("II01.TICKET"):
				_wait_at_window()
			else:
				light(Vector2(853, 377), Vector2(40, 32), Color("#ffce8d88"))
		"classroom":
			var question := GameManager.t("II01.QUESTION").split("\n")
			for i in question.size():
				draw_string(chalk, Vector2(279, 168 + i * 34), question[i], HORIZONTAL_ALIGNMENT_CENTER, 365, 21, Color("#e6dfc9e6"))
			if GameManager.seen("II01.PAPER") and not GameManager.seen("II01.TICKET"):
				_boy(Vector2(658, 448), 0, 154)
			elif not GameManager.seen("II01.PAPER"):
				light(Vector2(804, 302), Vector2(61, 20), Color("#ffda8899"))
		"yard": _yard()
		"upper":
			var blue := GameManager.reflection_active
			var mirrored := not blue and GameManager.floor_count() < 3
			draw_set_transform(Vector2(492, 180), 0, Vector2(-1 if mirrored else 1, 1))
			draw_string(chalk, Vector2(-96, 0), "YARIN" if GameManager.language else "TOMORROW", HORIZONTAL_ALIGNMENT_CENTER, 192, 22, Color("#e6dfc9e6"))
			draw_set_transform(Vector2.ZERO)
			if GameManager.floor_count() < 3:
				for radius in [6, 10]:
					draw_arc(Vector2(494, 205), radius, 0, TAU, 32, Color("#93d7e394"), 1.2, true)
				glint(Vector2(230, 372) if GameManager.seen("II03.ALIGN") else Vector2(87, 190), UI.AMBER)
			elif not GameManager.seen("II03.CITY"):
				glint(Vector2(747, 161), UI.AMBER)
			else:
				glint(Vector2(888, 288), UI.AMBER)
		"library":
			glint(Vector2(881, 270) if GameManager.seen("II04.RETURN") else Vector2(485, 258), UI.AMBER)
		"kitchen":
			if not GameManager.seen("II05.NOTE"):
				glint(Vector2(577, 303), UI.AMBER)
			glint(Vector2(848, 284), UI.AMBER)
		"bedroom":
			if GameManager.seen("II05.WINDOW"):
				_fork(Vector2(573, 197))
				glint(Vector2(837, 248), UI.AMBER)
			elif GameManager.seen("II05.LIST"):
				glint(Vector2(503, 228), UI.AMBER)
				if show_actors:
					_wait_at_window(Vector2(652, 403), 171)
			else:
				glint(Vector2(329, 347), UI.AMBER)
		"balcony":
			if GameManager.seen("II05.LINK"):
				glint(Vector2(845, 292), UI.AMBER)
			else:
				_fork(Vector2(270, 211))
				if GameManager.seen("II05.SHOOT"):
					_fork(Vector2(724, 222))
		"arcade": _arcade()

func _fork(p: Vector2) -> void:
	light(p, Vector2(32, 32), Color("#7ef5ad75"))
	for width in [5, 2]:
		var ink := Color("#102c26") if width == 5 else Color("#acffd3")
		for tip in [Vector2(-7, -7), Vector2(7, -7), Vector2(0, 10)]:
			draw_line(p, p + tip, ink, width, true)

func _arcade() -> void:
	if GameManager.seen("II07.SECOND"):
		var strength := 0.18 if GameManager.still_mode else 0.18 + sin(clock * 2.4) * 0.07
		light(Vector2(886, 275), Vector2(105, 122), Color("#ff5a43", strength))
		light(Vector2(877, 432), Vector2(105, 35), Color("#f65047", strength))
		if not GameManager.seen("II07.LIGHTS"): glint(Vector2(897, 209), UI.AMBER)
	elif GameManager.seen("II06.STRIP"):
		glint(Vector2(230, 211), UI.AMBER)
	else:
		glint(Vector2(729, 241), UI.AMBER)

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
	var tint := Color("#98acbc") if GameManager.crossing > 0 else Color("#f0e7d7")
	draw_texture_rect_region(TABBY, Rect2(-34, -54 + dip, 68, 55 - dip), source, tint)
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
	if show_actors:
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
	_exit(2, 441, "MAP.OUT", true)
	light(Vector2(568, 193), Vector2(187, 133), Color("#ffbe69", 0.27))
	if GameManager.seen("I06.CHILD"):
		light(Vector2(153, 294), Vector2(80, 141), Color("#ffc17d44"))
	if not show_actors or GameManager.seen("II01.BELL"):
		return
	var glide := 0.0 if GameManager.still_mode else sin(clock * 1.85) * 3.0
	# The child sits inside the far room. Repaint the window frame over his arm.
	draw_texture_rect_region(ENCOUNTERS, Rect2(536 + glide * 0.30, 216, 52, 39), Rect2(843, 29, 630, 465), Color("#ffe6c6ed"))
	draw_texture_rect_region(ENCOUNTERS, Rect2(574 + glide, 242, 19, 13), Rect2(876, 614, 500, 345), Color("#ffe6d0eb"))
	var cell := ART.get_size() * 0.5
	var ratio := (cell - Vector2(4, 4)) / Vector2(960, 540)
	for trim: Rect2 in [Rect2(570, 212, 6, 44), Rect2(528, 254, 75, 4)]:
		draw_texture_rect_region(ART, trim, Rect2(cell + Vector2(2, 2) + trim.position * ratio, trim.size * ratio))

func face_visitor(x: float) -> void:
	# Keep the last direction while the player crosses directly in front of him.
	var center := 652.0 if place == "bedroom" else WINDOW_FEET.x
	if absf(x - center) > 26:
		looking_right = x > center

func _wait_at_window(feet := WINDOW_FEET, height := 148.0) -> void:
	if not show_actors:
		return
	# Both crops are centred between the boots, including when mirrored.
	var source := Rect2(683 if GameManager.seen("II02.UPSTAIRS") else 100, 28, 440, 1176)
	var width := height * source.size.x / source.size.y
	light(feet, Vector2(25, 6), Color("#070d17df"))
	draw_set_transform(feet, 0, Vector2(-1 if looking_right else 1, 1))
	draw_texture_rect_region(WAITING_BOY, Rect2(-width / 2, -height, width, height), source, Color("#e3dcd6"))
	draw_set_transform(Vector2.ZERO)

func _boy(feet: Vector2, pose: int, height: float) -> void:
	if not show_actors:
		return
	var source: Rect2 = POSES[pose]
	var width := height * source.size.x / source.size.y
	light(feet, Vector2(35, 8), Color("#050c17e9"))
	draw_texture_rect_region(BOY, Rect2(feet.x - width / 2, feet.y - height, width, height), source, Color("#e7ded4"))

func kick(goal: bool) -> void:
	if GameManager.still_mode:
		Sound.play("pass", 0.91 if goal else 1.1)
		landed.emit()
		return
	shooting = goal
	rolling = true
	motion = -1
	var play := create_tween()
	play.tween_interval(0.14)
	play.tween_callback(Sound.play.bind("pass", 0.91 if goal else 1.1))
	play.tween_callback(func(): motion = 0.0)
	play.tween_property(self, "motion", 1.0, 0.72 if goal else 0.63).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	play.tween_callback(func():
		rolling = false
		landed.emit()
	)

func _football(at: Vector2, lift := 0.0, spin := 0.0) -> void:
	light(at + Vector2(0, 14), Vector2(22, 6), Color("#040b16dc"))
	draw_set_transform(at - Vector2(0, lift), spin)
	draw_texture_rect_region(BOY, Rect2(-15, -15, 30, 30), BALL, Color("#d4d8de"))
	draw_set_transform(Vector2.ZERO)

func _yard() -> void:
	var goal: bool = GameManager.state.choices.get("II02.MATCH") == "goal"
	var done := GameManager.seen("II02.MATCH") and not rolling
	if goal and (done or motion > 0.74):
		# Slide the painted leather bag across the step, carrying its contact shadow.
		var shift := 77.0 if done else 77.0 * smoothstep(0.74, 0.98, motion)
		var ratio := Vector2(830, 464) / Vector2(960, 540)
		var patch := Rect2(469, 278, 85, 86)
		for x in [patch.position.x, patch.position.x + shift]:
			var sample := patch.position - Vector2(88, 0) if x == patch.position.x else patch.position
			draw_texture_rect_region(WorldArt.SCHOOL, Rect2(x, patch.position.y, patch.size.x, patch.size.y),
				Rect2(Vector2(3, 473) + sample * ratio, patch.size * ratio))
	if rolling and not shooting and motion < 0.7:
		var pose := Rect2(205, 656, 306, 586) if motion < 0 else Rect2(696, 656, 455, 586)
		var pivot := 0.43 if motion < 0 else 0.59
		var width := pose.size.x * 142.0 / pose.size.y
		light(Vector2(484, 383), Vector2(35, 8), Color("#050c17e9"))
		draw_texture_rect_region(preload("res://assets/art/football.png"), Rect2(484 - width * pivot, 241, width, 142), pose)
	elif done:
		_boy(Vector2(673, 366), 2, 116)
	else:
		_boy(Vector2(484, 383), 1, 142)
	if rolling:
		var phase := maxf(motion, 0)
		var p := BALL_PASS.lerp(BALL_GOAL, phase) if shooting else BALL_START.lerp(BALL_PASS, phase)
		_football(p, absf(sin(phase * PI * 2)) * (1 - phase) * (60 if shooting else 17), phase * (12 if shooting else -8))
	elif goal:
		_football(BALL_GOAL)
	else:
		_football(BALL_PASS if GameManager.seen("II02.PASS") else BALL_START)
	if not GameManager.seen("II02.WHEEL"):
		light(Vector2(663, 306), Vector2(55, 16), Color("#edbf7740"))
	for x in [635, 646, 657]:
		draw_line(Vector2(x, 317), Vector2(x + (16 if x == 657 else 5), 316), Color("#eddcbaab"), 1.3, true)
