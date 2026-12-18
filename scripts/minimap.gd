extends Control

const UI := preload("res://scripts/night_ui.gd")
const APARTMENT := preload("res://assets/art/dresser.png")
const ATLAS := preload("res://assets/art/atlas.png")
const EXITS := ["ApartmentDoor", "Downstairs", "HallDoor", "ConvenienceStore", "ParkGate", "UnderpassEcho", "ParkExit", "SchoolExit", "ShopExit"]
# Each atlas panel covers the traversable area plus some scenery above it.
const BOUNDS := {
	"room": Rect2(0, 0, 1280, 720), "hall": Rect2(0, 215, 960, 315),
	"street": Rect2(0, 266, 1600, 454), "market": Rect2(0, 218, 960, 308),
	"park": Rect2(0, 159, 960, 376), "school": Rect2(0, 140, 960, 400),
}
var inset := Rect2(4, 22, 159, 68)
var player: CharacterBody2D
var frame := UI.panel(Color("#0b1926dc"), Color("#98b7c076"))
var markers: Array[Interactable] = []
var place: String
var ink := UI.font(["Segoe UI", "DejaVu Sans"], 0, 600)
var region: Rect2

func _ready() -> void:
	name = "Minimap"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	place = GameManager.state.checkpoint_id
	player = get_parent().get_parent().get_node_or_null("Player") as CharacterBody2D
	if place == "room":
		# Project the game room and its markers through the exact same 16:9 rectangle.
		inset = Rect2(4, 22, 160, 90)
	size = inset.end + Vector2(4, 4)
	frame.set_corner_radius_all(7)
	frame.set_border_width_all(1)
	frame.shadow_size = 4
	var index := GameManager.PLACES.find(place)
	var cell := ATLAS.get_size() / Vector2(2, 3)
	region = Rect2(Vector2(index % 2, floori(index / 2.0)) * cell + Vector2(3, 3), cell - Vector2(6, 6))
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_index_world.call_deferred()

func _index_world() -> void:
	for item in get_parent().get_parent().get_children():
		if item is Interactable:
			markers.append(item)

func _target() -> String:
	match GameManager.state.checkpoint_id:
		"room":
			if not GameManager.has_item("small_key"): return "Notebook"
			if not GameManager.has_item("ticket"): return "LockedDrawer"
			if not GameManager.has_item("phone"): return "Phone"
			return "ApartmentDoor" if GameManager.has_item("photo") else "Photograph"
		"hall": return "Downstairs"
		"market": return "ShopExit"
		"park":
			if not GameManager.seen("I03.MARA"): return "Mara"
			if GameManager.pending_park_task() == "I03.BOARD_TASK": return "Board"
			if GameManager.pending_park_task() == "I03.WATER_TASK": return "Beds"
			return "ParkExit" if GameManager.reflection_unlocked else "Swing"
		"street":
			if GameManager.seen("I06.CALL"): return "UnderpassEcho"
			if GameManager.seen("I05.CAFE"): return "UnderpassEcho" if GameManager.seen("I06.ARROW") else "Payphone"
			if GameManager.seen("I05.GLASS"): return "Napkin"
			if GameManager.reflection_unlocked: return "ClosedCafe"
			if GameManager.seen("I02.WARN") or player.position.x > 966: return "ParkGate"
			return "BusStop"
		"school": return "" if GameManager.seen("I06.CHILD") else "SchoolWindow"
	return ""

func _project(point: Vector2) -> Vector2:
	var area: Rect2 = BOUNDS[place]
	var uv := ((point - area.position) / area.size).clamp(Vector2(0.04, 0.10), Vector2(0.96, 0.91))
	return inset.position + uv * inset.size

func _process(_delta: float) -> void:
	if visible and is_instance_valid(player):
		queue_redraw()

func _draw() -> void:
	if not is_instance_valid(player):
		return
	var blue := GameManager.reflection_active
	var tint := Color("#9edfff") if blue else UI.AMBER
	frame.border_color = Color(tint, 0.67 if blue else 0.4)
	draw_style_box(frame, Rect2(Vector2.ZERO, size))
	draw_string(ink, Vector2(10, 15), GameManager.t("HUD.BLUE" if blue else "LOC." + place), HORIZONTAL_ALIGNMENT_LEFT, 85, 10, tint)
	draw_line(Vector2(90, 6), Vector2(90, 16), Color("#7994a178"), 1)
	if place == "room":
		draw_texture_rect(APARTMENT, inset, false, Color(1.18, 1.20, 1.24))
	else:
		draw_texture_rect_region(ATLAS, inset, region, Color("#b7dcff") if blue else Color.WHITE)
	draw_rect(inset, Color("#07111e28"))
	var target := _target()
	var dest := Vector2.INF
	for item in markers:
		if not item.enabled: continue
		var anchor := item.position
		if place == "room":
			match str(item.name):
				"Phone": anchor = Vector2(743, 569)
				"ApartmentDoor": anchor = Vector2(1225, 389)
				"Notebook": anchor = Vector2(633, 380)
				"LockedDrawer": anchor = Vector2(296, 175)
		var p := _project(anchor)
		if str(item.name) == target:
			dest = p
		elif str(item.name) in EXITS:
			draw_circle(p, 3, Color("#0b1723d0"))
			draw_rect(Rect2(p - Vector2(1.6, 1.6), Vector2(3.2, 3.2)), UI.PAPER, false, 1)
		elif item.player_in_range:
			draw_circle(p, 1.6, UI.PAPER)
	var here := _project(player.position)
	if dest.is_finite():
		var delta := dest - here
		if delta.length() > 23:
			var unit := delta.normalized()
			draw_dashed_line(here + unit * 9, dest - unit * 7, Color("#ffe0a788"), 1, 2.5)
		draw_circle(dest, 6, Color("#201b19cb"), true, -1, true)
		draw_set_transform(dest, PI * 0.25)
		draw_rect(Rect2(-3.3, -3.3, 6.6, 6.6), Color("#ffc26e"), false, 1.6, true)
		draw_circle(Vector2.ZERO, 1.1, Color("#fff4cf"))
		draw_set_transform(Vector2.ZERO)
	draw_circle(here, 7, Color("#052136cc"), true, -1, true)
	draw_circle(here, 7, Color("#94eaffba"), false, 1, true)
	draw_set_transform(here, player.facing_direction.angle())
	draw_colored_polygon(PackedVector2Array([Vector2(5.8, 0), Vector2(-4, -4), Vector2(-2, 0), Vector2(-4, 4)]), Color("#adf4ff"))
