extends Node2D

const PlayerScene := preload("res://scenes/player.tscn")
const HUDScene := preload("res://scenes/hud.tscn")
const PixelRoomPainterScript := preload("res://scripts/pixel_room_painter.gd")

var player: CharacterBody2D
var hud: CanvasLayer
@onready var black_overlay: ColorRect = $Transition/BlackOverlay
var room_painter: Node2D
var room_camera: Camera2D
const OPENING := ["P01.KNOCK", "P01.CEIL", "P01.STATIC", "P01.VOICE", "P01.RECOGNIZE", "P01.WHO", "P01.SHOES"]
var opening: TextureRect
var opening_fade: Tween
const AWAKENING := preload("res://assets/art/wake.png")

func _ready() -> void:
	GameManager.paused = false
	GameManager.dialogue_active = false
	get_tree().paused = false
	Sound.enter(Sound.Place.ROOM)
	_setup_room()
	_setup_player()
	SaveSystem.restore_position(player, Rect2(35, 181, 1141, 499))
	_setup_hud()

	if not GameManager.seen("P01.WAKE"):
		_start_opening_sequence()
	else:
		player.can_move = true
		_refresh()

func _process(_delta: float) -> void:
	if not player.can_move or GameManager.dialogue_active or GameManager.paused:
		return
	var near_tv := Rect2(467, 165, 475, 167).has_point(player.position)
	var crossing: bool = player.is_moving and Rect2(485, 332, 393, 185).has_point(player.position)
	if not GameManager.seen("P02.TV") and (near_tv or crossing):
		_inspect_television()

func _setup_room() -> void:
	room_painter = PixelRoomPainterScript.new()
	room_painter.z_index = -10
	add_child(room_painter)
	# Coordinates are in the painting's 1280 x 720 world. Only the footprint
	# blocks movement, so the player can stand in front of the furniture.
	_block("WallTop", Rect2(0, 0, 1280, 169))
	_block("WallBottom", Rect2(0, 691, 1280, 29))
	_block("WallLeft", Rect2(0, 0, 26, 720))
	_block("WallRight", Rect2(1184, 0, 96, 720))
	_block("Bed", Rect2(30, 167, 223, 163))
	_block("BedsideTable", Rect2(252, 168, 76, 53))
	_block("Plant", Rect2(25, 327, 44, 94))
	_block("Dresser", Rect2(23, 490, 139, 201))
	_block("Table", Rect2(491, 342, 187, 89))
	_block("Sofa", Rect2(768, 503, 242, 139))
	_block("PhoneStand", Rect2(694, 554, 75, 79))
	_block("TelevisionStand", Rect2(723, 168, 134, 80))
	_block("KitchenCounter", Rect2(975, 165, 209, 72))
	_block("BathroomSink", Rect2(360, 165, 93, 62))


	_create_interactable("FrozenClock", Vector2(515, 129), Vector2(87, 176), "ACT.CLOCK", _clock)
	_create_interactable("Television", Vector2(786, 204), Vector2(146, 163), "ACT.TV", _inspect_television)
	_create_interactable("Photograph", Vector2(522, 398), Vector2(90, 130), "ACT.PHOTO", _photo)
	_create_interactable("Phone", Vector2(696, 539), Vector2(137, 110), "ACT.PHONE", _phone)
	_create_interactable("Mirror", Vector2(406, 142), Vector2(104, 258), "ACT.MIRROR", _mirror)
	_create_interactable("Window", Vector2(693, 118), Vector2(110, 192), "ACT.WINDOW", _say.bind(["P03.WINDOW"]))
	_create_interactable("Notebook", Vector2(636, 398), Vector2(75, 130), "ACT.BOOK", _book)
	_create_interactable("Refrigerator", Vector2(1172, 208), Vector2(98, 138), "ACT.FRIDGE", _say.bind(["P02.FRIDGE"]))
	_create_interactable("LockedDrawer", Vector2(296, 193), Vector2(99, 122), "ACT.DRAWER", _drawer)
	_create_interactable("ApartmentDoor", Vector2(1207, 390), Vector2(131, 155), "ACT.DOOR", _try_door)
	_create_interactable("Ceiling", Vector2(158, 299), Vector2(172, 145), "ACT.CEILING", _say.bind(["P01.CEIL"]))
	_create_interactable("Calendar", Vector2(137, 500), Vector2(97, 121), "ACT.CALENDAR", _calendar)
	_create_interactable("Cup", Vector2(582, 386), Vector2(31, 155), "ACT.CUP", _say.bind(["P01.CUP"]))
	_create_interactable("Plates", Vector2(1028, 213), Vector2(103, 141), "ACT.PLATES", _say.bind(["P02.PLATES"]))
	_create_interactable("Note", Vector2(1108, 210), Vector2(56, 140), "ACT.NOTE", _note)
	# The note is pinned above the dishes, with a separate approach on the floor.
	var paper := CollisionShape2D.new()
	var sheet := RectangleShape2D.new()
	sheet.size = Vector2(38, 38)
	paper.shape = sheet
	paper.position = Vector2(1074, 104) - $Note.position
	$Note.add_child(paper)

func _setup_player() -> void:
	player = PlayerScene.instantiate()
	player.position = Vector2(252, 369)
	player.can_move = false
	add_child(player)
	room_camera = Camera2D.new()
	room_camera.position = Vector2(640, 360)
	room_camera.zoom = Vector2(0.75, 0.75)
	add_child(room_camera)

func _setup_hud() -> void:
	hud = HUDScene.instantiate()
	add_child(hud)

func _start_opening_sequence() -> void:
	black_overlay.hide()
	opening = TextureRect.new()
	opening.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	opening.mouse_filter = Control.MOUSE_FILTER_IGNORE
	$Transition.add_child(opening)
	opening.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hud.line_shown.connect(_opening_line)
	Sound.play("knock")
	hud.say(OPENING, _awaken, true)

func _opening_line(remaining: int) -> void:
	if remaining == OPENING.size() - 3:
		Sound.play("static", 0.35)
	if remaining != OPENING.size() - 1 and remaining != 0:
		return
	var view := AtlasTexture.new()
	view.atlas = AWAKENING
	var half := AWAKENING.get_height() / 2.0
	view.region = Rect2(2, (0.0 if remaining > 0 else half) + 2, AWAKENING.get_width() - 4, half - 4)
	opening.texture = view
	if GameManager.still_mode:
		return
	if opening_fade:
		opening_fade.kill()
	opening.modulate = Color("#131729")
	opening_fade = create_tween()
	opening_fade.tween_property(opening, "modulate", Color.WHITE, 0.66 if remaining > 0 else 0.32).set_trans(Tween.TRANS_SINE)

func _awaken() -> void:
	hud.line_shown.disconnect(_opening_line)
	if opening_fade:
		opening_fade.kill()
	if GameManager.still_mode or hud.skipped:
		opening.queue_free()
	else:
		# Rise from the bedside, then settle at the regular overhead camera.
		room_camera.zoom = Vector2.ONE * 1.32
		room_camera.position = Vector2(375, 320)
		var rise := create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		rise.tween_property(opening, "modulate:a", 0.0, 0.36)
		rise.tween_property(room_camera, "zoom", Vector2.ONE * 0.75, 1.16)
		rise.tween_property(room_camera, "position", Vector2(640, 360), 1.16)
		rise.chain().tween_callback(opening.queue_free)
	GameManager.record("P01.WAKE")
	hud.show_tip("HUD.HELP" if Input.get_connected_joypads().is_empty() else "HUD.PAD", 10.0)
	player.can_move = true
	_refresh()

func _refresh() -> void:
	GameManager.refresh_objective()
	$Photograph.prompt_text = "ACT.FRAME" if GameManager.has_item("photo") else "ACT.PHOTO"
	# The handle and drawer still give hints, but neither grants its reward early.
	$Notebook.enabled = GameManager.prerequisites_met("P03.BOOK")
	$Phone.enabled = GameManager.prerequisites_met("P03.PHONE")
	$Photograph.enabled = GameManager.prerequisites_met("P02.PHOTO") or GameManager.has_item("photo")
	var target := "book" if $Notebook.enabled else "tv"
	if GameManager.seen("P03.DRAWER"):
		target = "phone" if not GameManager.has_item("phone") else "photograph"
	elif GameManager.has_item("small_key"):
		target = "drawer"
	if GameManager.is_exit_puzzle_complete():
		target = ""
		room_painter.unlock_door()
	room_painter.set_objective_highlight(target)

func _say(keys: Array) -> void:
	hud.say(keys)

func _calendar() -> void:
	GameManager.record("P01.CALENDAR")
	_say(["P01.CAL", "P01.REMINDERS", "P01.FRIDAY"])

func _note() -> void:
	GameManager.record("P02.NOTE")
	_say(["P02.NOTE", "P02.SMILE"])

func _clock() -> void:
	room_painter.clock_dark_until = room_painter.clock + 0.42
	_say(["P01.CLOCK"])

func _finish_beat(id: String) -> void:
	GameManager.record(id)
	_refresh()

func _inspect_television() -> void:
	if GameManager.seen("P02.TV"):
		Sound.play("static")
		_say(["P02.STATIC"])
		return
	room_painter.tv_start = room_painter.clock
	hud.clear_tip()
	hud.say(["P02.DARK", "P02.TV", "P02.WHO", "P02.HANDS"], _finish_beat.bind("P02.TV"))
	get_tree().create_timer(1.2, false).timeout.connect(_static)

func _static() -> void:
	Sound.play("static")

func _photo() -> void:
	if GameManager.has_item("photo"):
		_say(["P02.BACK"])
	elif GameManager.prerequisites_met("P02.PHOTO"):
		hud.illustration(preload("res://assets/art/keepsakes.png"), 2)
		hud.say(["P02.PHOTO", "P02.FACE", "P02.BACK", "P02.KEEP"], _keep_photo)

func _keep_photo() -> void:
	hud.memory_frame(-1)
	_finish_beat("P02.PHOTO")

func _mirror() -> void:
	if GameManager.record("P02.MIRROR"):
		room_painter.mirror_start = room_painter.clock
		_say(["P02.MIRROR", "P02.PRINT" if GameManager.still_mode else "P02.LATE"])
	else:
		_say(["P02.NORMAL"])

func _book() -> void:
	if GameManager.has_item("small_key"):
		_say(["P03.TOMORROW"])
	elif GameManager.prerequisites_met("P03.BOOK"):
		hud.say(["P03.BOOK", "P03.GRASS", "P03.BILLS", "P03.INK", "P03.TOMORROW", "P03.KEY"], _finish_beat.bind("P03.BOOK"))

func _drawer() -> void:
	if not GameManager.has_item("small_key"):
		GameManager.record("P03.TRY")
		_say(["P03.THREAD"])
	elif not GameManager.seen("P03.DRAWER"):
		Sound.play("latch")
		hud.say(["P03.DRAWER", "P03.TICKET", "P03.BUZZ"], _buzz)
	else:
		_say(["P03.EMPTY"])

func _buzz() -> void:
	_finish_beat("P03.DRAWER")
	Sound.play("buzz")

func _phone() -> void:
	if not GameManager.has_item("ticket"):
		_say(["HUD.NO_PHONE"])
	elif not GameManager.seen("P03.PHONE"):
		hud.phone_closed.connect(_reply, CONNECT_ONE_SHOT)
		hud.show_story_phone("P03.PHONE")
	else:
		_blank_phone()

func _reply() -> void:
	hud.say(["P03.REPLY"], _finish_message)

func _finish_message() -> void:
	_finish_beat("P03.PHONE")
	_blank_phone()

func _blank_phone() -> void:
	hud.show_story_phone("HUD.NO_MSG")

func _try_door() -> void:
	if not GameManager.is_exit_puzzle_complete():
		Sound.play("handle")
		if not GameManager.has_item("house_key") and GameManager.record("P03.TRY_DOOR"):
			_say(["P03.HOOK"])
		elif not GameManager.has_item("small_key"):
			_say(["P03.THREAD"])
		else:
			_say(["P03.OPEN" if not GameManager.has_item("ticket") else ("P03.READ" if not GameManager.has_item("phone") else "P03.TAKE")])
		return
	Sound.play("knock")
	hud.say(["P03.KNOCK"], _fade_to_exterior)

func _fade_to_exterior() -> void:
	player.can_move = false
	GameManager.dialogue_active = true
	Sound.play("door")
	black_overlay.show()
	var title := Label.new()
	title.text = "HOW TO LIVE AGAIN"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	title.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	title.add_theme_font_override("font", preload("res://scripts/night_ui.gd").font(["Georgia", "DejaVu Serif"], 5))
	title.add_theme_font_size_override("font_size", 32)
	title.modulate.a = 0
	black_overlay.add_child(title)
	var tween := create_tween()
	tween.tween_property(black_overlay, "color:a", 1.0, 0.6)
	tween.tween_property(title, "modulate:a", 1.0, 0.5)
	tween.tween_interval(0.95)
	tween.tween_callback(_enter_exterior)

func _enter_exterior() -> void:
	GameManager.apply_event("P03.TITLE")
	GameManager.travel("hall")

func _block(block_name: String, footprint: Rect2) -> void:
	var body := StaticBody2D.new()
	body.name = block_name
	body.position = footprint.get_center()
	var shape := CollisionShape2D.new()
	var rectangle := RectangleShape2D.new()
	rectangle.size = footprint.size
	shape.shape = rectangle
	body.add_child(shape)
	add_child(body)

func _create_interactable(interaction_name: String, position: Vector2, size: Vector2, prompt: String, callback: Callable) -> void:
	var interaction := Interactable.new()
	interaction.name = interaction_name
	interaction.position = position
	interaction.prompt_text = prompt
	interaction.require_proximity = true
	interaction.collision_layer = 1
	interaction.collision_mask = 2
	var shape := CollisionShape2D.new()
	var rectangle := RectangleShape2D.new()
	rectangle.size = size
	shape.shape = rectangle
	interaction.add_child(shape)
	interaction.interacted.connect(_on_interaction_triggered.bind(interaction, callback))
	add_child(interaction)

func _on_interaction_triggered(item: Interactable, callback: Callable) -> void:
	if not player.can_move or not item.enabled or GameManager.dialogue_active or GameManager.paused:
		return
	hud.clear_tip()
	player.play_interaction_animation(item)
	callback.call()
