extends "res://scripts/atmosphere.gd"

const STREET := preload("res://assets/art/street.png")
const Figure := preload("res://scripts/figure.gd")
const WINDOWS := [
	Rect2(427, 223, 39, 43), Rect2(472, 223, 37, 43),
	Rect2(517, 223, 36, 43), Rect2(1276, 210, 39, 54),
	Rect2(902, 143, 16, 13), Rect2(928, 143, 17, 13)
]
var stranger := Figure.new()
var cat_gone := false
var impossible_event := false
var event_time := 0.0

func _ready() -> void:
	super()
	stranger.stranger = true
	stranger.position = Vector2(819, 504)
	stranger.scale = Vector2.ONE * 1.08
	add_child(stranger)

func start_impossible_event() -> void:
	impossible_event = true
	event_time = clock

func hide_stranger() -> void:
	stranger.hide()

func hide_cat() -> void:
	cat_gone = true

func _draw() -> void:
	draw_texture_rect(STREET, Rect2(0, 0, 1600, 720), false)
	var pulse := 0.5 + 0.5 * sin(clock * 3.3)
	var flicker := 0.35 if fmod(clock, 9.0) < 0.14 else 0.16
	light(Vector2(234, 200), Vector2(133, 148), Color(1, 0.64, 0.28, flicker))
	light(Vector2(772, 355), Vector2(148, 110), Color(1, 0.71, 0.35, 0.15))
	light(Vector2(292, 371), Vector2(43, 54), Color(0.65, 1, 0.93, 0.07 + pulse * 0.19))
	if not cat_gone:
		_draw_cat(Vector2(1059, 559))
	if not GameManager.memory_fragment_found:
		var shard := Vector2(1187, 507 - roundf(pulse * 5))
		light(shard, Vector2(57, 57), Color(0.1, 0.68, 1.0, 0.48 + 0.18 * pulse))
		draw_colored_polygon(PackedVector2Array([shard + Vector2(0, -13), shard + Vector2(7, -2), shard + Vector2(1, 12), shard + Vector2(-6, 2)]), Color("#49c7ff"))
		glint(shard, Color("#c6f9ff"), 12)
		light(Vector2(1187, 539), Vector2(35, 8), Color(0.14, 0.7, 1, 0.72))
	if GameManager.reflection_active and not GameManager.chapter_one_complete:
		_draw_traces()
	if impossible_event or GameManager.chapter_one_complete:
		_draw_event()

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
	var fade := smoothstep(0.35, 1.25, clock - event_time)
	for pane: Rect2 in WINDOWS:
		draw_rect(pane, Color(1, 0.72, 0.39, 0.34 * fade))
		draw_line(pane.get_center() - Vector2(0, pane.size.y * 0.5), pane.get_center() + Vector2(0, pane.size.y * 0.5), Color(0.08, 0.09, 0.14, fade), 2)
		light(pane.get_center(), pane.size * 2.1, Color(1, 0.6, 0.2, 0.34 * fade))
	light(Vector2(1528, 451), Vector2(64, 76), Color(1, 0.64, 0.38, fade * 0.5))

func _draw_cat(p: Vector2) -> void:
	draw_set_transform(p, 0, Vector2(1, 0.28))
	draw_circle(Vector2(0, 0), 20, Color("#020814", 0.72))
	draw_set_transform(p, 0, Vector2(1.6, 1.6))
	var tail := PackedVector2Array([Vector2(5, -2), Vector2(11, -2), Vector2(14, -6), Vector2(14 + sin(clock * 2), -11)])
	draw_polyline(tail, Color("#412c2c"), 4)
	draw_polyline(tail, Color("#be8053"), 2)
	draw_circle(Vector2(1, -5), 6.5, Color("#9a6247"))
	draw_rect(Rect2(-6, -8, 6, 8), Color("#e7c3a0"))
	draw_rect(Rect2(-6, -2, 3, 2), Color("#fff2d8"))
	draw_rect(Rect2(3, -2, 4, 2), Color("#e6c29d"))
	draw_rect(Rect2(-9, -15, 10, 8), Color("#ce8958"))
	for x in [-9, -2]:
		draw_rect(Rect2(x, -17, 3, 3), Color("#dc9459"))
		draw_rect(Rect2(x + 1, -12, 1, 2), Color("#08141b"))
	draw_rect(Rect2(-7, -9, 5, 2), Color("#fae0bd"))
	draw_rect(Rect2(-5, -10, 2, 1), Color("#452834"))
	draw_set_transform(Vector2.ZERO)
