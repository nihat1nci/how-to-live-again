extends Node2D

const PlayerScene := preload("res://scenes/player.tscn")
const HUDScene := preload("res://scenes/hud.tscn")
const Street := preload("res://scripts/pixel_exterior_painter.gd")
const Places := preload("res://scripts/chapter_painter.gd")
const WorldArt := preload("res://scripts/world_art.gd")
const Rain := preload("res://scripts/rain.gd")
const SPAWNS := {
	"hall": Vector2(98, 431), "market": Vector2(777, 434),
	"park": Vector2(188, 447), "school": Vector2(422, 444),
	"corridor": Vector2(152, 440), "classroom": Vector2(129, 464), "yard": Vector2(175, 434),
	"upper": Vector2(113, 444), "library": Vector2(167, 450),
	"kitchen": Vector2(160, 463), "bedroom": Vector2(145, 455),
	"balcony": Vector2(132, 450), "arcade": Vector2(137, 452),
}
const RETURNS := {"market": 488, "park": 1086, "school": 1476, "hall": 116}
var player: CharacterBody2D
var hud: CanvasLayer
var world_painter: Node2D
var rain: Node2D
var place: String
var rings := 0
var ring_delay := 0.0
var feed_origin := Vector2.ZERO
const SWING_EVENT := "I04.SWING.FIRST"
var memory := false
var travelling := false
var lining_up := false
var childhood: RefCounted

func _ready() -> void:
	GameManager.paused = false
	GameManager.dialogue_active = false
	get_tree().paused = false
	place = GameManager.state.checkpoint_id
	if place == "room":
		place = "street"
	var outside := place in ["street", "park", "school", "yard"]
	Sound.enter(Sound.Place.STREET if outside else Sound.Place.ROOM)
	_setup_world(outside)
	_setup_player(outside)
	var top := _floor_top() + 12
	SaveSystem.restore_position(player, Rect2(9, 484, 1583, 185) if place == "street" else Rect2(9, top, 943, 492 - top))
	if place == "upper":
		player.position.x = minf(player.position.x, GameManager.floor_edge() - 10)
	hud = HUDScene.instantiate()
	add_child(hud)
	hud.conversation.visibility_changed.connect(_stage_actors)
	match place:
		"hall": _hall()
		"street": _street()
		"market": _market()
		"park": _park()
		"school": _school()
		"corridor": _corridor()
		"classroom": _classroom()
		"yard": _yard()
		"upper": _upper()
		"library": _library()
		"kitchen", "bedroom", "balcony", "arcade":
			childhood = preload("res://scripts/childhood.gd").new()
			childhood.setup(self)
	_refresh()

func _stage_actors() -> void:
	var on_map: bool = not hud.conversation.visible
	player.figure.visible = on_map
	if place == "street":
		world_painter.stranger.visible = on_map and not GameManager.seen("I02.WARN")
	else:
		world_painter.show_actors = on_map

func _floor_top() -> int:
	if place == "street": return 472
	if place == "classroom": return 431
	if place == "upper": return 386
	if place == "library": return 404
	if place == "kitchen": return 422
	if place in ["bedroom", "balcony"]: return 398
	if place == "arcade": return 408
	return 382 if place in ["park", "school"] else 369

func _setup_world(outside: bool) -> void:
	if place == "street":
		world_painter = Street.new()
	else:
		world_painter = Places.new()
		world_painter.place = place
	world_painter.z_index = -10
	add_child(world_painter)
	var width := 1600 if place == "street" else 960
	var top := _floor_top()
	var bottom := 680 if place == "street" else 503
	_wall("Buildings", Rect2(0, 0, width, top))
	_wall("StreetBoundaryBottom", Rect2(0, bottom, width, 80))
	_wall("StreetBoundaryLeft", Rect2(-40, 0, 40, 720))
	_wall("StreetBoundaryRight", Rect2(width, 0, 40, 720))
	if place == "upper":
		_wall("Gap", Rect2(GameManager.floor_edge(), 0, 760, 540))
	if outside:
		rain = Rain.new()
		rain.z_index = 25
		rain.extent = Vector2(width, 720 if place == "street" else 540)
		add_child(rain)

func _wall(id: String, bounds: Rect2) -> void:
	var body := StaticBody2D.new()
	body.name = id
	body.position = bounds.get_center()
	var shape := CollisionShape2D.new()
	shape.shape = RectangleShape2D.new()
	shape.shape.size = bounds.size
	body.add_child(shape)
	add_child(body)

func _setup_player(outside: bool) -> void:
	player = PlayerScene.instantiate()
	player.figure.wet_street = outside
	if place == "market" and GameManager.crossing > 0:
		player.figure.modulate = Color("#9eb2c7")
	add_child(player)
	if place != "street":
		player.position = SPAWNS[place]
		if place == "hall" and GameManager.arrival == "street":
			player.position.x = 824
		elif place == "corridor" and GameManager.arrival == "classroom":
			player.position.x = 848
		elif place == "corridor" and GameManager.arrival == "yard":
			player.position.x = 565
		elif place == "corridor" and GameManager.arrival == "upper":
			player.position.x = 434
		elif place == "upper" and GameManager.arrival == "library":
			player.position.x = 870
		elif [place, GameManager.arrival] in [["library", "kitchen"], ["kitchen", "bedroom"], ["bedroom", "balcony"], ["balcony", "arcade"]]:
			player.position.x = 837
		elif place == "school" and GameManager.arrival == "corridor":
			player.position.x = 168
		return
	var street_x: float = RETURNS.get(GameManager.arrival, 107)
	if GameManager.crossing > 0:
		if GameManager.arrival == "hall":
			street_x = 944
		elif GameManager.arrival.is_empty():
			street_x = 752 if GameManager.crossing == 1 else 1453
	player.position = Vector2(street_x, 551)
	var camera := Camera2D.new()
	camera.position = Vector2(0, -190)
	camera.zoom = Vector2(0.75, 0.75)
	camera.position_smoothing_enabled = not GameManager.still_mode
	camera.position_smoothing_speed = 3.2
	camera.limit_left = 0
	camera.limit_top = 0
	camera.limit_right = 1600
	camera.limit_bottom = 720
	player.add_child(camera)

func _zone(id: String, x: float, width: float, key: String, action: Callable, y := 360.0, height := 194.0) -> void:
	var area := Interactable.new()
	area.name = id
	area.position = Vector2(x, y)
	area.prompt_text = key
	area.require_proximity = true
	area.collision_layer = 1
	area.collision_mask = 2
	var shape := CollisionShape2D.new()
	shape.shape = RectangleShape2D.new()
	shape.shape.size = Vector2(width, height)
	area.add_child(shape)
	area.interacted.connect(_act.bind(area, action))
	add_child(area)

func _act(item: Interactable, action: Callable) -> void:
	if not item.enabled or travelling or not player.can_move or GameManager.dialogue_active or GameManager.paused:
		return
	player.play_interaction_animation(item)
	action.call()

func _go(next: String) -> void:
	if travelling or not GameManager.can_enter(next):
		return
	travelling = true
	player.can_move = false
	GameManager.travel(next, place)

func _refresh() -> void:
	GameManager.refresh_objective()
	hud.clear_tip()
	match place:
		"school":
			$SchoolDoor.enabled = GameManager.seen("I06.CHILD")
			$SchoolWindow.enabled = not GameManager.seen("II01.BELL")
		"corridor":
			$ClassDoor.enabled = GameManager.seen("II01.BELL")
			$YardGate.enabled = GameManager.seen("II01.TICKET")
			$Upstairs.enabled = GameManager.seen("II02.UPSTAIRS")
		"upper":
			$Gap.position.x = GameManager.floor_edge() + 380
			$ClassModel.enabled = GameManager.seen("II03.ALIGN") and GameManager.floor_count() < 3
			$ClassPhoto.enabled = GameManager.floor_count() < 3
			$CityDrawing.enabled = GameManager.seen("II03.LESSON")
			$BackStairs.enabled = GameManager.seen("II03.CITY")
		"library":
			$ReturnBox.enabled = not GameManager.seen("II04.RETURN")
			$ReturnBox.prompt_text = "ACT.DROP" if GameManager.seen("II04.FRONT") else "ACT.BOOK_MAP"
			$HomeDoor.enabled = GameManager.seen("II04.RETURN")
			$HomeDoor.prompt_text = "ACT.HOUSE" if GameManager.seen("II04.HOME") else "ACT.HOME"
		"kitchen", "bedroom", "balcony", "arcade":
			childhood.refresh()
		"classroom":
			$SignedPaper.enabled = GameManager.seen("II01.BOARD") and not GameManager.seen("II01.PAPER")
			$Schoolboy.enabled = GameManager.seen("II01.PAPER") and not GameManager.seen("II01.TICKET")
		"yard":
			$Ball.enabled = not world_painter.rolling and not GameManager.seen("II02.MATCH")
			$Ball.position.x = 327 if GameManager.seen("II02.PASS") else 487
			$Ball.prompt_text = "ACT.SHOT" if GameManager.seen("II02.PASS") else "ACT.BOY"
			$WheelMarks.enabled = not GameManager.seen("II02.PASS") or GameManager.seen("II02.MATCH")
			$WheelMarks.prompt_text = "ACT.STATION" if GameManager.seen("II02.WHEEL") else "ACT.WHEEL"
		"street":
			var moved := GameManager.crossing > 0
			var lost := GameManager.crossing == 2
			$ClosedCafe.enabled = GameManager.prerequisites_met("I05.GLASS") and not GameManager.seen("I05.GLASS")
			$Napkin.enabled = GameManager.prerequisites_met("I05.CAFE") and not GameManager.seen("I05.CAFE")
			$Payphone.enabled = GameManager.prerequisites_met("I06.CALL") and not GameManager.seen("I06.CALL")
			$UnderpassEcho.enabled = GameManager.seen("I05.CAFE")
			world_painter.car.queue_redraw()
			$HallDoor.position.x = 944 if moved else 105
			$ParkGate.enabled = not lost
			$BusStop.prompt_text = "ACT.BUS" if GameManager.seen("I02.WARN") else "ACT.TALK"
			$UnderpassEcho.prompt_text = "ACT.RETURN" if GameManager.chapter_one_complete else ("ACT.STAIRS" if GameManager.seen("I06.STAIRS") else ("ACT.WATER" if lost else "ACT.CROSS"))
			if GameManager.reflection_unlocked and (not GameManager.seen("I05.CAFE") or (lost and not GameManager.seen("I06.STAIRS"))):
				hud.show_tip("I04.HINT")
			_stage_actors()
			rain.reverse = lost
		"market":
			$StrayCat.enabled = not world_painter.feeding and not GameManager.seen("I01.FOLLOW")
			$StrayCat.prompt_text = "ACT.FOLLOW" if GameManager.seen("I01.FEED_CAT") else "ACT.CAT"
			$Checkout.prompt_text = "ACT.CALL" if GameManager.has_item("number") and not GameManager.seen("I01.CALL") else "ACT.TILL"
		"park":
			$Mara.prompt_text = "ACT.MARA" if GameManager.seen("I03.MARA") else "ACT.WOMAN"
			$Swing.prompt_text = "ACT.REPLAY" if GameManager.reflection_unlocked else "ACT.SWING"
			$Coffee.enabled = GameManager.life_count() >= 4
			var met := GameManager.seen("I03.MARA")
			var task := GameManager.pending_park_task()
			$Swing.enabled = met and task.is_empty()
			$Board.enabled = met and not GameManager.seen("I03.BENCH")
			$Cart.enabled = met and task != "I03.BOARD_TASK" and not GameManager.has_item("coupling")
			$Tea.enabled = met
			$Beds.enabled = met and task != "I03.BOARD_TASK"
			$Beds.prompt_text = "ACT.WET_BEDS" if GameManager.seen("I03.WATER") else ("ACT.WATER_BEDS" if GameManager.has_item("coupling") else "ACT.BEDS")
			if GameManager.reflection_unlocked and not GameManager.seen("I05.CAFE"):
				hud.show_tip("I04.HINT")

func _process(delta: float) -> void:
	if place in ["corridor", "bedroom"]:
		world_painter.face_visitor(player.position.x)
	if lining_up and not player.dialogue_destination.is_finite():
		lining_up = false
		player.facing_direction = Vector2.RIGHT
		player.figure.facing = Vector2.RIGHT
		player.figure.shot_time = 0.0
		world_painter.landed.connect(_goal, CONNECT_ONE_SHOT)
		world_painter.kick(true)
	if place == "market":
		$StrayCat.position.x = world_painter.cat_x
		$StrayCat.enabled = not world_painter.feeding and not GameManager.seen("I01.FOLLOW")
	if place == "street":
		# Keep the roof in front of pedestrians on the far side of the car.
		world_painter.car.z_index = 32 if player.position.y < 583 else 2
	if travelling or GameManager.dialogue_active or GameManager.paused:
		return
	if place == "market":
		_update_cat()
	if place != "street":
		return
	if not GameManager.seen("I02.WARN"):
		var at_gate := player.position.x > 966
		world_painter.stranger.position.x = 1080 if at_gate else 819
		$BusStop.enabled = not at_gate
		$ParkGate.prompt_text = "ACT.TALK" if at_gate else "ACT.PARK"
	else:
		$BusStop.enabled = true
		$ParkGate.prompt_text = "ACT.PARK"
	if GameManager.seen("I05.CAFE") and not GameManager.seen("I06.CALL"):
		# The first ring carries across town. Count the next two at the booth,
		# otherwise the walk from the café outlasts the entire choice.
		if rings > 0 and absf(player.position.x - $Payphone.position.x) > 185:
			return
		ring_delay -= delta
		if ring_delay <= 0 and rings < 3:
			rings += 1
			ring_delay = 2.25
			Sound.play("ring")
			world_painter.rings = rings
			if rings == 3:
				GameManager.record("I06.ARROW")
				hud.show_tip("I06.WAIT")

func _hall() -> void:
	_zone("Radio", 197, 115, "ACT.RADIO", hud.say.bind(["I01.RADIO", "I01.ADDRESS"]))
	_zone("Bags", 682, 100, "ACT.BAGS", hud.say.bind(["I01.BAGS"]))
	_zone("Noticeboard", 892, 106, "ACT.BOARD", _notice, 293, 250)
	_zone("Downstairs", 890, 114, "ACT.EXIT", _go.bind("street"), 470, 65)

func _notice() -> void:
	if GameManager.record("I01.BOARD"):
		hud.say(["I01.BOARD", "I01.NUMBER", "I01.POCKET"])
	else:
		hud.say(["I01.BOARD"])

func _market() -> void:
	_zone("ShopExit", 900, 90, "HUD.STREET", _go.bind("street"), 373, 245)
	_zone("Checkout", 657, 190, "ACT.TILL", _checkout)
	_zone("StrayCat", 361, 136, "ACT.CAT", _cat, 404, 134)
	if GameManager.crossing > 0 and GameManager.record("I06.MARKET"):
		hud.say(["I06.DARK"])
	if GameManager.seen("I01.FOOD"):
		feed_origin = Vector2(361, 420)
		if GameManager.seen("I01.FEED_CAT"):
			$StrayCat.position.x = 223
			world_painter.cat_x = 223

func _checkout() -> void:
	if GameManager.has_item("number") and GameManager.record("I01.CALL"):
		Sound.play("ring")
		hud.say(["I01.TILL", "I01.DIAL", "I01.CALL", "I01.BREATH"])
		_refresh()
	else:
		hud.say(["I01.TILL"])

func _cat() -> void:
	if GameManager.seen("I01.FEED_CAT"):
		if GameManager.record("I01.FOLLOW"):
			hud.say(["I01.TRACK"])
			_refresh()
	elif GameManager.seen("I01.FOOD"):
		hud.say(["I01.FOOD"])
	else:
		hud.ask("I01.RECOGNIZE" if GameManager.has_item("number") else "I01.CAT", "I01.FEED", "I01.WAIT", _offer_food)

func _offer_food(answer: int) -> void:
	if answer == 0:
		feed_origin = player.position
		GameManager.record("I01.FOOD")
		hud.say(["I01.FOOD"])

func _update_cat() -> void:
	if GameManager.seen("I01.FOOD") and not GameManager.seen("I01.FEED_CAT") and player.position.distance_to(feed_origin) > 85 and absf(player.position.x - 361) > 85:
		GameManager.record("I01.FEED_CAT")
		world_painter.feed_cat()
		hud.say(["I01.FED"])
		_refresh()

func _street() -> void:
	_zone("HallDoor", 105, 104, "ACT.HALL", _go.bind("hall"), 465, 164)
	_zone("Payphone", 296, 92, "ACT.BOOTH", _payphone, 464, 196)
	_zone("ConvenienceStore", 486, 174, "ACT.MARKET", _go.bind("market"), 459, 202)
	_wall("CarBody", Rect2(411, 583, 309, 51))
	_zone("Car", 569, 316, "ACT.CAR", _car, 621, 113)
	_zone("BusStop", 807, 202, "ACT.TALK", _stranger, 480, 216)
	_zone("ParkGate", 1080, 178, "ACT.PARK", _gate, 487, 218)
	_zone("ClosedCafe", 1308, 88, "ACT.GLASS", _glass.bind(false), 469, 191)
	_zone("Napkin", 1401, 67, "ACT.NAPKIN", _glass.bind(true), 469, 191)
	_zone("UnderpassEcho", 1522, 126, "ACT.CROSS", _underpass, 496, 235)
	if GameManager.seen("I06.ARROW"):
		rings = 3
		world_painter.rings = 3

func _car() -> void:
	if GameManager.record("I01.CAR"):
		world_painter.car.queue_redraw()
		Sound.play("door")
		hud.say(["I01.CAR"])
	else:
		hud.say(["I01.CLOSED"])

func _gate() -> void:
	if not GameManager.seen("I02.WARN"):
		_stranger(true)
	elif not GameManager.seen("I06.PASS2") or GameManager.chapter_one_complete:
		_go("park")

func _stranger(at_gate := false) -> void:
	if GameManager.seen("I02.WARN"):
		hud.say(["I01.COME", "I02.AFTER" if GameManager.state.choices.get("I02.WARN") == "bus" else "I01.COUNT"])
		return
	var lines := ["I02.GREET", "I02.EARLY", "I02.ME", "I02.KNOW"]
	if not at_gate:
		lines = ["I01.COME", "I01.COUNT"] + lines
	hud.say(lines, _ask_stranger)

func _ask_stranger() -> void:
	hud.ask("I02.ASK", "I02.WHERE", "I02.BUS", _answer)

func _answer(answer: int) -> void:
	var lines := ["I02.PARK"] if answer == 0 else ["I02.COUNT", "I02.MARKS", "I02.STOP", "I02.WAY", "I02.SLOW"]
	lines.append_array(["I02.NAME", "I02.STRANGER", "I02.MY_NAME", "I02.PAUSE", "I02.WARN", "I02.TAP"])
	hud.say(lines, _warned.bind("park" if answer == 0 else "bus"))

func _warned(branch: String) -> void:
	GameManager.record("I02.WARN", branch)
	Sound.play("wood_0")
	get_tree().create_timer(0.22, false).timeout.connect(_tap)
	_refresh()

func _tap() -> void:
	Sound.play("wood_1")

func _park() -> void:
	_zone("ParkExit", 56, 107, "HUD.STREET", _go.bind("street"), 466, 85)
	_zone("Cart", 120, 107, "ACT.CART", _cart, 350, 150)
	_zone("Tea", 246, 80, "ACT.TEA", _tea)
	_zone("Mara", 334, 120, "ACT.WOMAN", _mara, 339, 235)
	_zone("Board", 481, 99, "ACT.BENCH", _board)
	_zone("Beds", 622, 136, "ACT.BEDS", _water)
	_zone("Swing", 805, 148, "ACT.SWING", _swing)
	_zone("Coffee", 555, 71, "ACT.COFFEE", hud.say.bind(["I03.COFFEE", "I03.COFFEE_A"]), 462, 64)

func _mara() -> void:
	if not GameManager.seen("I03.MARA"):
		hud.say(["I03.PLANK", "I03.FIX", "I03.JOKE", "I03.ALONE", "I03.HERE", "I03.BOX", "I03.NAME", "I03.UNKNOWN", "I03.REASSURE", "I03.BELIEVE", "I03.LATER"], _met_mara)
	elif GameManager.reflection_unlocked and GameManager.record("I04.NAME"):
		hud.say(["I04.RETURN", "I03.MARA.NAME_RETURN"])
	elif GameManager.pending_park_task() == "I03.BOARD_TASK":
		hud.say(["I03.OTHER"])
	elif not GameManager.seen("I03.BENCH"):
		_offer_board()
	else:
		hud.say(["I03.REST" if GameManager.seen("I03.WATER") else "I03.WATER_HINT"])

func _met_mara() -> void:
	GameManager.record("I03.MARA")
	_refresh()
	Sound.play("chain")
	hud.say(["I03.CHAIN"], _offer_board)

func _offer_board() -> void:
	hud.ask("I03.OFFER", "I03.HELP", "I03.DEFER", _board_choice)

func _board_choice(answer: int) -> void:
	if answer == 0:
		GameManager.record("I03.BOARD_CHOICE", "help")
		hud.say(["I03.OTHER"])
	else:
		GameManager.record("I03.DEFER")
	_refresh()

func _board() -> void:
	if not GameManager.seen("I03.MARA"):
		_mara()
	elif GameManager.record("I03.BENCH"):
		Sound.play("latch")
		_refresh()
		var lines := ["I03.REPAIR", "I03.WHO", "I03.ME"]
		if not GameManager.has_item("coupling"):
			lines.append("I03.WATER_HINT")
		hud.say(lines)

func _cart() -> void:
	if not GameManager.seen("I03.MARA"):
		_mara()
		return
	GameManager.record("I03.RING")
	_refresh()
	hud.say(["I03.RING"])

func _water() -> void:
	if not GameManager.seen("I03.MARA"):
		_mara()
	elif not GameManager.has_item("coupling"):
		hud.say(["I03.WATER_HINT"])
	elif GameManager.record("I03.WATER"):
		Sound.play("latch")
		hud.say(["I03.WATER", "I03.GROW", "I03.TOMORROW"])
		_refresh()
	else:
		hud.say(["I03.TOMORROW"])

func _tea() -> void:
	if not GameManager.seen("I03.MARA"):
		_mara()
		return
	if GameManager.record("I03.TEA"):
		hud.say(["I03.TOOLBOX", "I03.TEA", "I03.SIP"])
	else:
		hud.say(["I03.MORE"])
	_refresh()

func _swing() -> void:
	if not $Swing.enabled:
		return
	elif GameManager.reflection_unlocked:
		hud.ask("I04.RECALL", "I04.NOTES", "I04.REPLAY", _recall)
	else:
		_play_memory()

func _recall(answer: int) -> void:
	if answer == 0:
		hud.show_notes()
	else:
		_play_memory()

func _play_memory() -> void:
	memory = true
	player.can_move = false
	player.velocity = Vector2.ZERO
	Sound.memory_active = true
	Sound.update_mix()
	Sound.play("chain")
	rain.hide()
	world_painter.memory = true
	hud.line_shown.connect(_memory_frame)
	hud.say(["I04.INSPECT", "I04.CALL", "I04.RUN", "I04.AGAIN", "I04.SHOE", "I04.KNOT", "I04.BLUE", "I04.VOICE"], _finish_memory, true)

func _memory_frame(remaining: int) -> void:
	hud.memory_frame(0 if remaining > 3 else (1 if remaining > 1 else -1))

func _finish_memory() -> void:
	if not memory:
		return
	memory = false
	hud.line_shown.disconnect(_memory_frame)
	hud.memory_frame(-1)
	world_painter.memory = false
	rain.show()
	player.can_move = true
	Sound.memory_active = false
	Sound.update_mix()
	if GameManager.record(SWING_EVENT):
		Sound.play("echo")
	_refresh()

func _glass(right: bool) -> void:
	if not GameManager.reflection_unlocked or GameManager.seen("I05.CAFE"):
		hud.say(["I05.LOCKED"])
	elif not GameManager.reflection_active:
		hud.say(["I04.HINT"])
	elif not GameManager.seen("I05.GLASS"):
		if right:
			hud.say(["I05.FIRST"])
			return
		hud.memory_frame(2)
		hud.say(["I05.GLASS", "I05.DREAM", "I05.DAY", "I05.SOMEDAY", "I05.WORK", "I05.BUSY"], _glass_done)
	elif not right:
		hud.say(["I05.NEXT"])
	else:
		hud.memory_frame(3)
		hud.say(["I05.NAPKIN", "I05.COUNTER", "I05.READ", "I05.BIRD", "I05.REFLECTION", "I05.RING"], _cafe_done)

func _glass_done() -> void:
	hud.memory_frame(-1)
	GameManager.record("I05.GLASS")
	_refresh()

func _cafe_done() -> void:
	hud.memory_frame(-1)
	GameManager.record("I05.CAFE")
	_refresh()

func _payphone() -> void:
	if not GameManager.seen("I05.CAFE") or GameManager.seen("I06.CALL"):
		hud.say(["I06.DEAD"])
		return
	var lines := ["I06.THROAT", "I06.VOICE", "I06.WHO", "I06.PLEASE", "I06.WHY", "I06.LAST", "I06.SELF"]
	world_painter.rings = 0
	if rings >= 3:
		lines.push_front("I06.WAIT")
	hud.say(lines, _call_done.bind("wait" if rings >= 3 else "answer"))

func _call_done(branch: String) -> void:
	GameManager.record("I06.CALL", branch)
	_refresh()

func _underpass() -> void:
	if GameManager.chapter_one_complete:
		_go("school")
	elif not GameManager.seen("I05.CAFE"):
		hud.say(["I06.EARLY"])
	elif not GameManager.seen("I06.PASS1"):
		if not GameManager.seen("I06.CALL"):
			Sound.play("static")
			hud.say(["I06.PA"], _first_crossing)
		else:
			_first_crossing()
	elif not GameManager.seen("I06.PASS2"):
		GameManager.record("I06.PASS2")
		GameManager.reflection_active = false
		hud.reflection_overlay.hide()
		Sound.update_mix()
		Sound.play("buzz")
		_refresh()
		player.position = Vector2(1453, 555)
		hud.say(["I06.PASS2", "I06.REVERSE"])
	elif GameManager.seen("I06.STAIRS"):
		_reach_school()
	elif not GameManager.reflection_active:
		hud.say(["I06.FOCUS", "I04.HINT"])
	else:
		GameManager.record("I06.STAIRS")
		Sound.play("echo", 0.68)
		_refresh()
		hud.say(["I06.TRACE", "I06.STAIRS"])
		if player.position.x > 1472 and not GameManager.still_mode:
			# Take one step out of the sightline while reading the traces.
			player.dialogue_destination = Vector2(1455, 555)

func _first_crossing() -> void:
	if not GameManager.seen("I06.CALL"):
		GameManager.apply_event("I06.CALL", "announcement")
	if not GameManager.record("I06.PASS1"):
		return
	world_painter.rings = 0
	player.position = Vector2(752, 553)
	get_viewport().get_camera_2d().reset_smoothing()
	_refresh()
	hud.say(["I06.PASS1", "I06.CAR" if GameManager.seen("I01.CAR") else "I06.AGED"])

func _reach_school() -> void:
	GameManager.apply_event("I06.SCHOOL")
	_go("school")

func _school() -> void:
	_zone("SchoolExit", 43, 85, "HUD.STREET", _go.bind("street"), 440, 129)
	_zone("SchoolDoor", 160, 143, "ACT.ENTER_SCHOOL", _go.bind("corridor"), 330, 330)
	_zone("SchoolWindow", 579, 209, "ACT.SCHOOL", _window, 312, 306)
	if not GameManager.seen("I06.CHILD"):
		_window()

func _window() -> void:
	hud.say(["I06.WINDOW"], _read_lips)

func _read_lips() -> void:
	hud.say(["I06.CHILD"], _window_done)

func _window_done() -> void:
	GameManager.record("I06.CHILD")
	_refresh()

func _corridor() -> void:
	_zone("Upstairs", 434, 119, "ACT.UP", _go.bind("upper"), 333, 329)
	_zone("FrontDoor", 69, 133, "ACT.SCHOOL_EXIT", _go.bind("school"), 394, 210)
	_zone("ClassDoor", 876, 140, "ACT.CLASS", _go.bind("classroom"), 320, 351)
	_zone("YardGate", 626, 180, "ACT.YARD", _go.bind("yard"), 350, 300)
	if not GameManager.seen("II01.BELL"):
		Sound.play("school_bell")
		hud.say(["II01.TITLE", "II01.BELL", "II01.ERASER"], _school_beat.bind("II01.BELL"))
	elif GameManager.seen("II02.WHEEL") and not GameManager.seen("II02.UPSTAIRS"):
		var goodbye := ["II02.PLAYED" if GameManager.seen("II02.PASS") else "II02.LEFT"]
		if GameManager.state.choices.get("II02.MATCH") == "goal":
			goodbye.append("II02.REMATCH")
		goodbye.append("II02.NEXT")
		Sound.play("school_bell")
		hud.say(goodbye, _school_beat.bind("II02.UPSTAIRS"))

func _school_beat(id: String, branch := "") -> void:
	GameManager.record(id, branch)
	_refresh()

func _classroom() -> void:
	_zone("ClassExit", 68, 130, "ACT.HALLWAY", _go.bind("corridor"), 338, 330)
	_zone("Chalkboard", 445, 281, "ACT.BLACKBOARD", _read_board, 291, 418)
	_zone("SignedPaper", 803, 170, "ACT.PAPER", _read_paper, 387, 228)
	_zone("Schoolboy", 668, 121, "ACT.BOY", _child, 391, 220)

func _read_board() -> void:
	hud.say(["II01.BOARD", "II01.ANSWERS"], _school_beat.bind("II01.BOARD"))

func _read_paper() -> void:
	hud.school_memory(true)
	hud.say(["II01.INK"], _signature)

func _signature() -> void:
	hud.memory_frame(-1)
	_school_beat("II01.PAPER")
	_child()

func _child() -> void:
	hud.say(["II01.DREW", "II01.WHO", "II01.FIRST", "II01.NAME", "II01.BOTH", "II01.DOUBT",
		"II01.WORLD", "II01.DRAW", "II01.BOOK", "II01.BORING"], _ticket_question)

func _ticket_question() -> void:
	hud.ask("II01.ASK", "II01.UNSURE", "II01.TOGETHER", _ticket_answer, "II01.LATER")

func _ticket_answer(index: int) -> void:
	var answer: Array = [["II01.TELL"], ["II01.TURN", "II01.SHOW"], ["II01.PENCIL", "II01.PENCIL_REPLY"]][index]
	hud.say(answer + ["II01.RULE", "II01.WITH"], _second_bell.bind(["unsure", "together", "later"][index]))

func _second_bell(branch: String) -> void:
	_school_beat("II01.TICKET", branch)
	Sound.play("school_bell")
	hud.say(["II01.GONE"])

func _yard() -> void:
	_zone("YardExit", 167, 156, "ACT.HALLWAY", _go.bind("corridor"), 358, 290)
	_zone("Ball", 487, 148, "ACT.BOY", _ball, 406, 187)
	_zone("WheelMarks", 675, 148, "ACT.WHEEL", _wheel, 373, 255)

func _ball() -> void:
	if world_painter.rolling:
		return
	if GameManager.seen("II02.PASS"):
		hud.ask("II02.KICK", "II02.GOAL", "II02.SIT", _shoot)
	else:
		hud.say(["II02.PLAY", "II02.TIME", "II02.THEN", "II02.THINK"], _invite)

func _invite() -> void:
	hud.ask("II02.OFFER", "II02.YES", "II02.NO", _accept_pass)

func _accept_pass(answer: int) -> void:
	if answer == 1:
		_sit("skip")
		return
	player.facing_direction = (Vector2(484, 383) - player.position).normalized()
	world_painter.landed.connect(_refresh, CONNECT_ONE_SHOT)
	world_painter.kick(false)
	_school_beat("II02.PASS")

func _shoot(answer: int) -> void:
	if answer == 1:
		_sit("sit")
		return
	if GameManager.still_mode:
		world_painter.kick(true)
		_goal()
	else:
		GameManager.dialogue_active = true
		lining_up = true
		player.dialogue_destination = Vector2(273, 444)

func _goal() -> void:
	_school_beat("II02.MATCH", "goal")
	hud.say(["II02.OUT", "II02.CHEAT", "II02.GRIN", "II02.REST"])

func _sit(branch: String) -> void:
	_school_beat("II02.MATCH", branch)
	hud.say(["II02.REST"])

func _wheel() -> void:
	if not GameManager.seen("II02.MATCH"):
		_school_beat("II02.MATCH", "skip")
	hud.school_memory(false)
	Sound.play("wheel")
	if GameManager.seen("II02.WHEEL"):
		hud.say(["J.WHEEL"], hud.memory_frame.bind(-1))
	else:
		hud.say(["II02.TAPS", "II02.ECHO"], _station)

func _station() -> void:
	hud.memory_frame(-1)
	hud.say(["II02.OURS", "II02.COPY"], _school_beat.bind("II02.WHEEL"))

func _upper() -> void:
	_zone("Landing", 31, 61, "ACT.HALLWAY", _go.bind("corridor"), 418, 172)
	_zone("ClassPhoto", 103, 77, "ACT.CLASS_PHOTO", hud.model.open.bind(true), 329, 353)
	_zone("ClassModel", 207, 121, "ACT.MODEL", hud.model.open.bind(false), 413, 184)
	_zone("CityDrawing", 743, 166, "ACT.CITY", _drawing, 314, 382)
	_zone("BackStairs", 892, 117, "ACT.LIBRARY", _go.bind("library"), 341, 326)
	hud.model.closed.connect(_after_model)
	if not GameManager.seen("II03.ENTRY"):
		hud.say(["II03.GAP", "II03.MIRROR"], _school_beat.bind("II03.ENTRY"))
	else:
		_after_model()

func _after_model() -> void:
	_refresh()
	if GameManager.floor_count() == 3 and not GameManager.seen("II03.LESSON"):
		hud.illustration(WorldArt.WING, 3)
		hud.say(["II03.REAL", "II03.NOT_YET", "II03.YET", "II03.GROWN", "II03.CARD"], _end_illustration.bind("II03.LESSON"))

func _end_illustration(id: String) -> void:
	hud.memory_frame(-1)
	_school_beat(id)

func _drawing() -> void:
	hud.illustration(WorldArt.ROUTES, 1)
	hud.say(["II03.STREET", "II03.ERASED"], _first_draft)

func _first_draft() -> void:
	hud.illustration(WorldArt.ROUTES, 0)
	hud.say(["II03.UNDER", "II03.EMPTY", "II03.REVERSE"], _end_illustration.bind("II03.CITY"))

func _library() -> void:
	_zone("LibraryStairs", 69, 131, "ACT.UP", _go.bind("upper"), 341, 326)
	_zone("ReturnBox", 483, 176, "ACT.BOOK_MAP", _book, 357, 295)
	_zone("HomeDoor", 877, 144, "ACT.HOME", _home, 341, 326)

func _book() -> void:
	if GameManager.seen("II04.FRONT"):
		hud.ask("II04.RETURN_Q", "II04.RETURN_BOOK", "J.OPEN_MAP", _return_choice)
	else:
		hud.say(["II04.TITLE", "II04.FOLD"], _front)

func _front() -> void:
	hud.illustration(WorldArt.ROUTES, 2)
	hud.say(["II04.PIER", "II04.GULLS", "II04.CARS", "II04.WAVES", "II04.VOICE", "II04.NAMES", "II04.SOUNDS"], _ask_child)

func _ask_child() -> void:
	hud.memory_frame(-1)
	hud.say(["II04.WHERE", "II04.HER_PAGE"], _keep_copy)

func _keep_copy() -> void:
	_school_beat("II04.FRONT")
	hud.open_map()

func _return_choice(answer: int) -> void:
	if answer == 1:
		hud.open_map()
		return
	_school_beat("II04.RETURN")
	Sound.play("latch")
	hud.say(["II04.OPEN"])

func _home() -> void:
	if GameManager.seen("II04.HOME"):
		_go("kitchen")
		return
	hud.illustration(WorldArt.WING, 2)
	hud.say(["II04.RUG", "II04.STREET"], _enter_house)

func _enter_house() -> void:
	_end_illustration("II04.HOME")
	_go("kitchen")
