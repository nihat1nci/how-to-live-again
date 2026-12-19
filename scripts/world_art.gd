extends RefCounted

# Draw the world and the HUD inset in the same coordinate system, including
# the apartment move, the vanished park and the changing shop lights.
const ROOM := preload("res://assets/art/dresser.png")
const STREET := preload("res://assets/art/market_open.png")
const CROSSING := preload("res://assets/art/crossing.png")
const LOST := preload("res://assets/art/lost.png")
const PASSAGE := preload("res://assets/art/passage.png")
const ART := preload("res://assets/art/chapter_one.png")
const SCHOOL := preload("res://assets/art/school_days.png")
const WING := preload("res://assets/art/school_wing.png")
const ECHOES := preload("res://assets/art/school_echoes.png")
const ROUTES := preload("res://assets/art/paper_routes.png")
const PIECES := preload("res://assets/art/class_pieces.png")
const CHILDHOOD := preload("res://assets/art/childhood.png")
const OPEN := preload("res://assets/art/childhood_open.png")
const PIANO_ROOM := preload("res://assets/art/piano_room.png")
const ROOMS := {"kitchen": Vector2.ZERO, "bedroom": Vector2.RIGHT, "balcony": Vector2.DOWN}
const CHANGED := {"kitchen": "II05.NOTE", "bedroom": "II05.WINDOW", "balcony": "II05.LINK"}
const SCHOOL_CELLS := {"corridor": Vector2.ZERO, "classroom": Vector2.RIGHT, "yard": Vector2.DOWN}
const GARDEN := preload("res://assets/art/garden.png")
const CARS := preload("res://assets/art/people_and_car.png")
const RUST := preload("res://assets/art/overgrown.png")
const CELLS := {"hall": Vector2.ZERO, "market": Vector2.RIGHT, "school": Vector2.ONE}
const CAR := Rect2(375, 488, 386, 178)

static func extent(place: String) -> Vector2:
	if place == "street": return Vector2(1600, 720)
	if place == "room": return Vector2(1280, 720)
	return Vector2(960, 540)

static func background(canvas: CanvasItem, place: String, reveal := 0.0, show_actors := true) -> void:
	var bounds := Rect2(Vector2.ZERO, extent(place))
	if place == "room" or place == "park":
		canvas.draw_texture_rect(ROOM if place == "room" else GARDEN, bounds, false)
	elif place == "street":
		_street(canvas, bounds, reveal)
	elif place == "upper":
		var whole := GameManager.floor_count() == 3
		var cell := Rect2(3, 3, 829, 463)
		canvas.draw_texture_rect_region(WING if whole else ECHOES, bounds, cell)
		var ratio := cell.size / bounds.size
		if not whole and GameManager.floor_count() > 0:
			# Follow the staggered ends of the parquet instead of a vertical cut.
			const ENDS := [33, 18, 39, 23, 25, 15, 31, 12, 6, 20, 7, 12, 3, 16]
			for i in ENDS.size():
				var board := Rect2(0, 365 + i * 13, GameManager.floor_edge() + ENDS[i], 13)
				board.size.y = minf(board.size.y, 540 - board.position.y)
				canvas.draw_texture_rect_region(WING, board, Rect2(cell.position + board.position * ratio, board.size * ratio))
		if not whole and GameManager.reflection_active:
			# Reflect the wall and furniture together, leaving the two doors in place.
			var wall := Rect2(143, 0, 701, 386)
			var source := Rect2(cell.position + wall.position * ratio, wall.size * ratio)
			wall.size.x *= -1
			canvas.draw_texture_rect_region(WING, wall, source)
		if not whole:
			canvas.draw_texture_rect_region(PIECES, Rect2(190, 343, 94, 65), Rect2(628, 731, 622, 432))
	elif place == "library":
		canvas.draw_texture_rect_region(ECHOES if GameManager.seen("II04.RETURN") else WING, bounds, Rect2(839, 3, 828, 463))
	elif place == "arcade":
		var cell := Vector2.RIGHT if GameManager.seen("II06.STRIP") else Vector2.ZERO
		if GameManager.seen("II07.SECOND"): cell = Vector2.DOWN
		if not show_actors: cell = Vector2.ONE
		canvas.draw_texture_rect_region(PIANO_ROOM, bounds, Rect2(cell * Vector2(836, 470) + Vector2(3, 3), Vector2(830, 464)))
	elif place in ROOMS:
		var art := OPEN if GameManager.seen(CHANGED[place]) else CHILDHOOD
		var cell := Rect2(ROOMS[place] * Vector2(836, 470) + Vector2(3, 3), Vector2(830, 464))
		canvas.draw_texture_rect_region(art, bounds, cell)
	elif place in SCHOOL_CELLS:
		canvas.draw_texture_rect_region(SCHOOL, bounds, Rect2(SCHOOL_CELLS[place] * Vector2(836, 470) + Vector2(3, 3), Vector2(830, 464)))
	elif place in CELLS:
		var cell := ART.get_size() / 2
		var region := Rect2(CELLS[place] * cell + Vector2(2, 2), cell - Vector2(4, 4))
		var dark := place == "market" and GameManager.crossing > 0
		canvas.draw_texture_rect_region(ART, bounds, region, Color("#425973") if dark else Color.WHITE)
		if dark:
			# Emergency power only reaches the refrigerated case and the doorway.
			var ratio := region.size / bounds.size
			for patch: Rect2 in [Rect2(45, 135, 160, 199), Rect2(816, 83, 134, 291)]:
				canvas.draw_texture_rect_region(ART, patch, Rect2(region.position + patch.position * ratio, patch.size * ratio), Color("#83afbf70"))

static func _street(canvas: CanvasItem, bounds: Rect2, reveal: float) -> void:
	var phase := GameManager.crossing
	var street: Texture2D = [STREET, CROSSING, LOST][phase]
	canvas.draw_texture_rect(street, bounds, false)
	if phase == 2 and reveal > 0:
		# Keep the bricked-up park in place while the blue stairwell appears.
		var east := Rect2(1222, 0, 378, 720)
		var ratio := PASSAGE.get_size() / bounds.size
		canvas.draw_texture_rect_region(PASSAGE, east, Rect2(east.position * ratio, east.size * ratio), Color(Color.WHITE, smoothstep(0, 1, reveal)))

static func car(canvas: CanvasItem) -> void:
	var shut := GameManager.seen("I01.CAR")
	if GameManager.crossing > 0:
		canvas.draw_texture_rect_region(RUST, CAR, Rect2(0, 649 if shut else 24, 1254, 572))
	else:
		canvas.draw_texture_rect_region(CARS, CAR, Rect2(627 if shut else 0, 145, 627, 290))
