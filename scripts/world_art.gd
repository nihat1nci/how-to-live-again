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

static func background(canvas: CanvasItem, place: String, reveal := 0.0) -> void:
	var bounds := Rect2(Vector2.ZERO, extent(place))
	if place == "room" or place == "park":
		canvas.draw_texture_rect(ROOM if place == "room" else GARDEN, bounds, false)
	elif place == "street":
		_street(canvas, bounds, reveal)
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
