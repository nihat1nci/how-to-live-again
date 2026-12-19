extends Control

const UI := preload("res://scripts/night_ui.gd")
const WorldArt := preload("res://scripts/world_art.gd")
const EXITS := ["ApartmentDoor", "Downstairs", "HallDoor", "ConvenienceStore", "ParkGate", "UnderpassEcho", "ParkExit", "SchoolExit", "ShopExit",
	"SchoolDoor", "FrontDoor", "ClassDoor", "ClassExit", "YardGate", "YardExit",
	"Upstairs", "Landing", "BackStairs", "LibraryStairs", "HomeDoor", "LibraryDoor", "BedroomDoor", "KitchenDoor",
	"BalconyDoor", "BedroomReturn", "Courtyard", "ArcadeExit"]
const TARGETS := {
	"P01.OBJECTIVE": "Television", "P02.OBJECTIVE": "Notebook", "P03.OPEN": "LockedDrawer",
	"P03.READ": "Phone", "P03.TAKE": "Photograph", "P03.EXIT": "ApartmentDoor",
	"I01.EXIT": "Downstairs", "I01.MARKET_EXIT": "ShopExit", "I03.GATE": "ParkGate",
	"I03.OBJECTIVE": "Mara", "I03.BOARD_TASK": "Board", "I03.WATER_TASK": "Beds",
	"I03.SWING": "Swing", "I04.LEAVE_PARK": "ParkExit", "I03.RETURN": "ParkExit", "I04.OBJECTIVE": "ClosedCafe",
	"I05.NEXT": "Napkin", "I06.CROSS": "UnderpassEcho", "I06.AGAIN": "UnderpassEcho",
	"I06.FOCUS": "UnderpassEcho", "I06.CLIMB": "UnderpassEcho", "I06.RETURN": "UnderpassEcho",
	"I06.LOOK": "SchoolWindow", "I06.END": "SchoolDoor", "II01.DOOR": "ClassDoor",
	"II01.LOOK": "Chalkboard", "II01.READ": "SignedPaper", "II01.TALK": "Schoolboy",
	"II01.LEAVE": "ClassExit", "II01.OUT": "YardGate", "II02.MEET": "Ball",
	"II02.TURN": "Ball", "II02.STEP": "WheelMarks", "II02.BACK": "YardExit",
	"II02.END": "Upstairs", "II03.PHOTO": "ClassPhoto", "II03.MODEL": "ClassModel",
	"II03.DRAWING": "CityDrawing", "II03.DOWN": "BackStairs", "II04.BOOK": "ReturnBox",
	"II04.DROP": "ReturnBox", "II04.DOOR": "HomeDoor",
	"II05.ENTER": "HomeDoor", "II05.ROOM": "BedroomDoor", "II05.DRAWER": "WishList",
	"II05.LIFT": "Sash", "II05.OUT": "BalconyDoor", "II05.POT": "Shoot",
	"II05.TIE": "Trellis", "II05.GATE": "Courtyard", "II06.PIANO": "Piano", "II06.PAPER": "Piano",
	"II07.PLAY": "Racer", "II07.MATCH": "Racer", "II07.FRIDAY": "Racer", "II07.GLASS": "ArcadeWindow",
}
const ANCHORS := {
	"Phone": Vector2(743, 569), "ApartmentDoor": Vector2(1225, 389), "Notebook": Vector2(633, 380),
	"LockedDrawer": Vector2(296, 175), "Photograph": Vector2(530, 384), "Television": Vector2(780, 181),
	"SchoolWindow": Vector2(565, 227), "Board": Vector2(480, 344), "Beds": Vector2(625, 354),
	"Chalkboard": Vector2(460, 186), "SignedPaper": Vector2(801, 302), "WheelMarks": Vector2(675, 305),
	"ClassPhoto": Vector2(90, 193), "ClassModel": Vector2(232, 376), "CityDrawing": Vector2(748, 163),
	"Upstairs": Vector2(435, 277), "ReturnBox": Vector2(484, 280), "HomeDoor": Vector2(883, 281),
	"Breakfast": Vector2(577, 303), "WishList": Vector2(328, 347), "Sash": Vector2(511, 210),
	"Shoot": Vector2(269, 219), "Trellis": Vector2(746, 223), "Piano": Vector2(641, 271),
	"Racer": Vector2(225, 210), "ArcadeWindow": Vector2(888, 197),
	"ConvenienceStore": Vector2(486, 433), "Payphone": Vector2(296, 419),
	"Napkin": Vector2(1401, 414), "ClosedCafe": Vector2(1319, 414),
}
var inset := Rect2(4, 22, 160, 90)
var world_size: Vector2
var player: CharacterBody2D
var frame := UI.panel(Color("#0b1926dc"), Color("#98b7c076"))
var markers: Array[Interactable] = []
var place: String
var ink := UI.font(["Segoe UI", "DejaVu Sans"], 0, 600)

func _ready() -> void:
	name = "Minimap"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	place = GameManager.state.checkpoint_id
	player = get_parent().get_parent().get_node_or_null("Player") as CharacterBody2D
	world_size = WorldArt.extent(place)
	inset.size = world_size * (160.0 / world_size.x)
	size = inset.end + Vector2(4, 4)
	frame.set_corner_radius_all(7)
	frame.set_border_width_all(1)
	frame.shadow_size = 4
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_index_world.call_deferred()

func _index_world() -> void:
	for item in get_parent().get_parent().get_children():
		if item is Interactable:
			markers.append(item)

func _target() -> String:
	if GameManager.objective_id == "I02.OBJECTIVE":
		return "ParkGate" if player.position.x > 966 else "BusStop"
	if GameManager.objective_id == "I06.PICKUP":
		return "UnderpassEcho" if GameManager.seen("I06.ARROW") else "Payphone"
	return TARGETS.get(GameManager.objective_id, "")

func _project(point: Vector2) -> Vector2:
	return inset.position + point / world_size * inset.size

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
	draw_set_transform(inset.position, 0, inset.size / world_size)
	var reveal := 0.0
	if place == "street":
		reveal = get_parent().get_parent().world_painter.reveal
	WorldArt.background(self, place, reveal)
	if place == "street":
		WorldArt.car(self)
	draw_set_transform(Vector2.ZERO)
	draw_rect(inset, Color("#07111e19"))
	var target := _target()
	var dest := Vector2.INF
	for item in markers:
		if not item.enabled: continue
		var p := _project(ANCHORS.get(str(item.name), item.position))
		if str(item.name) == target:
			dest = p
		elif str(item.name) in EXITS:
			draw_circle(p, 3, Color("#0b1723d0"))
			draw_rect(Rect2(p - Vector2(1.6, 1.6), Vector2(3.2, 3.2)), UI.PAPER, false, 1)
		elif item.player_in_range:
			draw_circle(p, 1.6, UI.PAPER)
	var here := _project(player.position).clamp(inset.position + Vector2(4, 4), inset.end - Vector2(4, 4))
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
