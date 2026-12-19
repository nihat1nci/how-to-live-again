extends Node2D

# World heights compensate for the room and street cameras' 0.75 zoom.
# All motion is measured at the soles, independent of frame rate and acceleration.
# Match each scene's perspective at its back walk boundary. A bench back is
# about half an adult, while the market's display fridge is slightly taller.
const HEIGHTS := {"room": 193.0, "street": 153.0, "hall": 188.0, "market": 229.0, "park": 209.0, "school": 183.0,
	"corridor": 202.0, "classroom": 210.0, "yard": 187.0, "upper": 207.0, "library": 215.0,
	"kitchen": 264.0, "bedroom": 251.0, "balcony": 259.0, "arcade": 305.0}
const DEPTH := {"room": Vector2(180, 680), "street": Vector2(484, 668), "hall": Vector2(381, 491),
	"market": Vector2(381, 491), "park": Vector2(394, 491), "school": Vector2(394, 491),
	"corridor": Vector2(381, 491), "classroom": Vector2(441, 491), "yard": Vector2(381, 491),
	"upper": Vector2(398, 491), "library": Vector2(420, 491),
	"kitchen": Vector2(434, 491), "bedroom": Vector2(410, 491),
	"balcony": Vector2(410, 491), "arcade": Vector2(420, 491)}
const ELIAS := preload("res://assets/art/elias.png")
const REACH := preload("res://assets/art/reach.png")
const KICKS := preload("res://assets/art/football.png")
# Hand-drawn poses share the same boot position, independent of the arm span.
const REACH_PIVOTS := [194, 571, 948, 1325]
const REACH_TIMES := [0.0, 0.06, 0.14, 0.23, 0.43, 0.51, 0.60]
const REACH_POSES := [0, 1, 2, 3, 2, 1, 0]
const STRIDE := preload("res://assets/art/elias_walk.png")
const PEOPLE := preload("res://assets/art/encounters.png")
const SIDE_ANCHORS := [218, 596, 974, 1348, 218, 596, 974, 1348]
const FRONT_ANCHORS := [159, 401, 631, 866, 1099]

var stranger := false
var wet_street := false
var location := "room"
var facing := Vector2.DOWN
var walk_phase := 0.0
var moving := false
var elapsed := 0.0
var reach_time := -1.0
var shot_time := -1.0
var low_reach := false

func reach(low: bool) -> void:
	low_reach = low
	reach_time = -1.0 if GameManager.still_mode else 0.0

func reach_frame() -> int:
	if reach_time < 0:
		return -1
	return REACH_POSES[REACH_TIMES.bsearch(reach_time, false) - 1]

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS if stranger else CanvasItem.TEXTURE_FILTER_LINEAR

func _process(delta: float) -> void:
	elapsed += delta
	if shot_time >= 0:
		shot_time += delta
		if shot_time >= 0.42 or GameManager.still_mode:
			shot_time = -1.0
	if reach_time >= 0:
		reach_time += delta
		if moving or reach_time >= 0.66 or GameManager.still_mode:
			reach_time = -1.0
	queue_redraw()

func _draw() -> void:
	var side := absf(facing.x) > absf(facing.y)
	var flip := -1.0 if side and facing.x < 0 else 1.0
	var atlas: Texture2D = ELIAS
	var height: float = HEIGHTS.get(location, 150.0)
	var span: Vector2 = DEPTH.get(location, DEPTH.room)
	height *= 1.0 + 0.075 * smoothstep(span.x, span.y, global_position.y - position.y)
	var source: Rect2
	var pivot := 0.5
	if stranger:
		atlas = PEOPLE
		source = Rect2(153, 5, 430, 1010)
		height = 151
		pivot = 0.576
	elif shot_time >= 0:
		atlas = KICKS
		var backswing := shot_time < 0.14
		source = Rect2(140, 4, 296, 612) if backswing else Rect2(710, 4, 460, 612)
		pivot = 0.50 if backswing else 0.319
		flip = 1
	elif side and reach_time >= 0 and not moving:
		var pose := reach_frame()
		atlas = REACH
		source = Rect2(pose * 384, 525 if low_reach else 9, 384, 483)
		pivot = (REACH_PIVOTS[pose] - source.position.x) / source.size.x
	elif side and moving:
		var index := floori(walk_phase * 8) % 8
		atlas = STRIDE
		source = Rect2(index % 4 * 384, 8 if index < 4 else 522, 384, 486)
		pivot = (SIDE_ANCHORS[index] - source.position.x) / source.size.x
	elif side:
		source = Rect2(79, 838, 144, 396)
	else:
		var back := facing.y < 0
		var frame := 0
		if moving:
			var phase := floori(walk_phase * 4) % 4
			frame = [1, 2, 3, 4][phase]
			# The two contact drawings lead with the same leg in the source.
			if phase == 2:
				flip = -1
		source = Rect2(FRONT_ANCHORS[frame] - 91, 421 if back else 5, 182, 392)
	var breath := 0.0 if GameManager.still_mode else sin(elapsed * 2.1) * 0.75
	var rise := 1.8 * sin(walk_phase * TAU * 2.0 - 1.2) if moving else breath
	height += rise if reach_time < 0 else 0.0
	var width := height * source.size.x / source.size.y
	var target := Rect2(-width * pivot, 3.0 - height, width, height)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, 0.24))
	draw_circle(Vector2.ZERO, height * 0.19, Color("#04091496"))
	draw_circle(Vector2.ZERO, height * 0.115, Color("#02050b88"))
	if wet_street or stranger:
		draw_set_transform(Vector2(0, 1), 0, Vector2(flip, -0.39))
		draw_texture_rect_region(atlas, target, source, Color("#8eb7d830"))
	draw_set_transform(Vector2.ZERO, 0, Vector2(flip, 1))
	draw_texture_rect_region(atlas, target, source)
