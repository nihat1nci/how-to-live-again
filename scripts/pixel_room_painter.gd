extends "res://scripts/atmosphere.gd"

const ELIAS := preload("res://assets/art/elias.png")
const WorldArt := preload("res://scripts/world_art.gd")
const PHOTO := preload("res://assets/art/interior.png")
const UI := preload("res://scripts/night_ui.gd")
const WINDOW := Rect2(677, 20, 197, 102)
var door_unlocked := false
var highlighted_object := ""
var tv_start := -10.0
var mirror_start := -10.0
var clock_dark_until := 0.0

func set_objective_highlight(target: String) -> void:
	highlighted_object = target

func unlock_door() -> void:
	door_unlocked = true

func _draw() -> void:
	WorldArt.background(self, "room")
	var flicker := 0.17 + sin(clock * 3.0) * 0.021 + sin(clock * 13.0) * 0.009
	light(Vector2(278, 112), Vector2(112, 92), Color(1.0, 0.55, 0.20, flicker))
	light(Vector2(717, 550), Vector2(68, 66), Color(1.0, 0.59, 0.17, flicker))
	_draw_clock()
	_draw_window()
	_details()
	if GameManager.has_item("ticket"):
		_draw_phone()
	if highlighted_object == "tv":
		glint(Vector2(790, 186), Color("#b8dcf2"))
	elif highlighted_object == "book":
		glint(Vector2(639, 365), Color("#f2c99b"))
	elif highlighted_object == "drawer":
		glint(Vector2(294, 174), Color("#f2c99b"))
	if not GameManager.has_item("photo"):
		# Use only the collectible's footprint. The bare tabletop is painted underneath.
		var source := Rect2(669, 476, 51, 49)
		var ratio := Vector2(1280, 720) / PHOTO.get_size()
		draw_texture_rect_region(PHOTO, Rect2(source.position * ratio, source.size * ratio), source)
		if GameManager.has_item("ticket"):
			light(Vector2(530, 381), Vector2(65, 53), Color("#8dcfff", 0.31))
			glint(Vector2(543, 370), Color("#fff5c7"), 10)
	if door_unlocked:
		draw_line(Vector2(1214, 303), Vector2(1214, 491), Color("#f9be79", 0.63), 2)
		light(Vector2(1212, 391), Vector2(34, 105), Color("#f5ae62", 0.35))
		glint(Vector2(1221, 391), Color("#ffdf91"))

func _draw_clock() -> void:
	# Keep the clock casing, plates, wall note and calendar in the painting.
	if clock < clock_dark_until:
		draw_rect(Rect2(493, 50, 42, 15), Color("#130f0df9"))
	else:
		light(Vector2(514, 57), Vector2(44, 28), Color("#f89146", 0.11))

func _details() -> void:
	var tv := clock - tv_start
	if tv < 1.2:
		draw_rect(Rect2(745, 147, 62, 51), Color("#091421"))
	else:
		_draw_static()
		if tv < (1.85 if GameManager.still_mode else 1.38):
			for x in [762, 785]:
				draw_rect(Rect2(x, 155, 6, 29), Color("#ded0b4"))
				draw_circle(Vector2(x + 3, 175), 6, Color("#bb8974"))
	_mirror()

func _mirror() -> void:
	var age := clock - mirror_start
	if age >= 4.2:
		return
	var fade := 1.0 - smoothstep(3.45, 4.2, age)
	# The reflection raises its head a beat late. Crop at the bottom edge of the glass.
	var lag := 0.0 if GameManager.still_mode else 17.0 * (1.0 - smoothstep(1.35, 1.86, age))
	var top := 29.0 + lag
	var height := 111.0 - top
	var portrait := Rect2(88, 6, 143, height * 2.48)
	draw_texture_rect_region(ELIAS, Rect2(378, top, 57, height), portrait, Color(0.80, 0.89, 1.0, 0.84 * fade))
	draw_rect(Rect2(379, 31, 55, 80), Color(0.21, 0.49, 0.62, 0.105 * fade))
	for i in 3:
		draw_line(Vector2(381 + 8 * i, 73), Vector2(399 + 8 * i, 27), Color(0.69, 0.89, 1.0, 0.14 * fade), 1.2, true)
	if GameManager.still_mode:
		var tint := Color(0.68, 0.89, 1.0, 0.77 * fade)
		draw_circle(Vector2(422, 86), 6.5, tint)
		for i in 4:
			draw_line(Vector2(417 + i * 3, 83), Vector2(415 + i * 4, 73 + abs(i - 2)), tint, 2.0, true)
		draw_line(Vector2(419, 87), Vector2(411, 80), tint, 3.0, true)

func _draw_window() -> void:
	var flash := 0.0 if GameManager.still_mode else maxf(0, 1.0 - absf(fmod(clock, 15.0) - 7.4) * 3.2)
	light(Vector2(775, 96), Vector2(252, 230), Color(0.34, 0.68, 1, 0.05 + flash * 0.21))
	# Beads cling to the pane, then gather speed and leave a faint wet trail.
	var time := 0.0 if GameManager.still_mode else clock
	for i in 39:
		var x := WINDOW.position.x + 2 + fposmod(i * 81.7 + sin(i * 12.54) * 27, WINDOW.size.x - 5)
		if x > 768 and x < 785: continue
		var phase := fposmod(i * 0.786 + time * (0.094 + fposmod(i * 0.153, 0.24)), 1.0)
		var head := Vector2(x + sin(phase * 7 + i) * 0.68, WINDOW.position.y + 3 + phase * phase * 96)
		var strength := sin(phase * PI) * 0.34
		draw_line(head - Vector2(0.3, 15 * phase * phase), head, Color(0.52, 0.79, 1, strength * 0.6), 0.85, true)
		draw_circle(head, 0.86, Color(0.76, 0.91, 1, strength), true, -1, true)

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
