extends Node

# Input-only traversal. Never write to player transforms, rewards or story flags.
var path: String
var failed := false
var stops := 0

func _ready() -> void:
	call_deferred("_run")

func _run() -> void:
	reparent(get_tree().root)
	path = "user://walk_%d_%d.json" % [OS.get_process_id(), Time.get_ticks_usec()]
	SaveSystem.save_path = path
	get_tree().create_timer(140.0).timeout.connect(_fail.bind("timeout"))
	GameManager.change_scene(GameManager.MENU)
	await get_tree().scene_changed
	get_tree().current_scene._on_new_game_pressed()
	await get_tree().scene_changed
	_read()
	_key(KEY_TAB)
	if not get_tree().current_scene.hud.journal.visible:
		_fail("Tab does not open the journal")
	_key(KEY_TAB)
	await _walk(1, 459)
	await _walk(0, 637)
	_use("Notebook")
	await _walk(0, 295)
	await _walk(1, 247)
	_use("LockedDrawer")
	await _walk(1, 455)
	await _walk(0, 650)
	await _walk(1, 555)
	_use("Phone")
	await _walk(1, 455)
	await _walk(0, 529)
	_use("Photograph")
	await _walk(0, 1162)
	await _walk(1, 389)
	await _travel("ApartmentDoor", "hall")
	await _walk(1, 463)
	await _walk(0, 891)
	await _travel("Downstairs", "street")
	await _walk(1, 520)
	await _walk(0, 807)
	_use("BusStop")
	await _walk(0, 1075)
	await _travel("ParkGate", "park")
	await _walk(1, 415)
	await _walk(0, 350)
	_use("Mara")
	await _walk(0, 801)
	_use("Swing")
	await _walk(1, 458)
	await _walk(0, 57)
	await _travel("ParkExit", "street")
	await _walk(1, 522)
	_key(KEY_Q)
	await _walk(0, 1307)
	_use("ClosedCafe")
	await _walk(0, 1400)
	_use("Napkin")
	await _walk(0, 1520)
	_use("UnderpassEcho")
	await _walk(0, 1520)
	_use("UnderpassEcho")
	_key(KEY_Q)
	await _walk(0, 1520)
	_use("UnderpassEcho")
	await _travel("UnderpassEcho", "school")
	_read()
	if not GameManager.seen("I06.CHILD") or GameManager.life_count() != 0:
		_fail("optional-free school route")
	await _walk(0, 160)
	await _travel("SchoolDoor", "corridor")
	_read()
	await _walk(0, 876)
	await _travel("ClassDoor", "classroom")
	await _walk(0, 440)
	_use("Chalkboard")
	await _walk(0, 803)
	_use("SignedPaper")
	await _walk(0, 65)
	await _travel("ClassExit", "corridor")
	await _walk(0, 626)
	await _travel("YardGate", "yard")
	await _walk(0, 675)
	_use("WheelMarks")
	await _walk(0, 167)
	await _travel("YardExit", "corridor")
	_read()
	if not GameManager.seen("II02.UPSTAIRS") or "wheel" not in GameManager.state.memories or GameManager.life_count() != 0:
		_fail("optional-free schoolyard route")
	await _walk(0, 433)
	await _travel("Upstairs", "upper")
	_read()
	await _walk(0, 101)
	_use("ClassPhoto")
	_key(KEY_Q)
	_key(KEY_E) # model
	_key(KEY_E) # window, left
	_key(KEY_RIGHT)
	_key(KEY_E) # teacher, right
	_key(KEY_E) # plant, back left
	_key(KEY_E)
	_read()
	if not GameManager.seen("II03.LESSON"):
		_fail("keyboard classroom model")
	await _walk(0, 748)
	_use("CityDrawing")
	await _walk(0, 894)
	await _travel("BackStairs", "library")
	await _walk(0, 480)
	_use("ReturnBox")
	_use("ReturnBox")
	await _walk(0, 879)
	_use("HomeDoor")
	await get_tree().scene_changed
	_read()
	if not GameManager.seen("II04.HOME") or GameManager.seen("II04.PAGE") or GameManager.life_count() != 0:
		_fail("the book can be returned without the optional back")
	await _walk(0, 875)
	await _travel("BedroomDoor", "bedroom")
	await _walk(0, 300)
	_use("WishList")
	await _walk(0, 513)
	_use("Sash")
	await _walk(0, 878)
	await _travel("BalconyDoor", "balcony")
	await _walk(0, 268)
	_use("Shoot")
	await _walk(0, 711)
	_use("Trellis")
	await _walk(0, 880)
	await _travel("Courtyard", "arcade")
	await _walk(0, 642)
	_use("Piano")
	_use("Piano")
	await _walk(0, 242)
	_use("Racer")
	await _walk(0, 884)
	_use("ArcadeWindow")
	if not GameManager.seen("II07.LIGHTS") or GameManager.has_item("breakfast_note") or GameManager.life_count() != 0:
		_fail("optional-free route through Chapter II")
	if not failed:
		print("Walk passed: %d interactions from bed to the hospital lights" % stops)
		_finish()

func _walk(axis: int, target: float) -> void:
	if failed:
		return
	var player: CharacterBody2D = get_tree().current_scene.player
	var direction := signf(target - player.position[axis])
	var action := ("move_right" if direction > 0 else "move_left") if axis == 0 else ("move_down" if direction > 0 else "move_up")
	# Coast the last 11 units with the production acceleration.
	if absf(target - player.position[axis]) > 12:
		Input.action_press(action)
		for i in 620:
			await get_tree().physics_frame
			if GameManager.dialogue_active:
				_read()
			if direction * (target - player.position[axis]) <= 11:
				break
		Input.action_release(action)
	for i in 14:
		await get_tree().physics_frame
	if absf(target - player.position[axis]) > 14:
		_fail("blocked on %s at %s, expected %s" % [action, player.position, target])

func _key(code: Key) -> void:
	for down in [true, false]:
		var event := InputEventKey.new()
		event.physical_keycode = code
		event.keycode = code
		event.pressed = down
		get_viewport().push_input(event)

func _read() -> void:
	for i in 70:
		if failed or not get_tree().current_scene or not get_tree().current_scene.hud.dialogue_active:
			return
		var hud: CanvasLayer = get_tree().current_scene.hud
		if hud.choice_active and GameManager.seen("I03.MARA"):
			# Skip optional activities, but return the library book.
			if hud.choice_keys[0] not in ["II04.RETURN_Q", "II06.INVITE"]:
				_key(KEY_RIGHT)
		_key(KEY_E)
	_fail("dialogue failed to release controls")

func _use(id: String) -> void:
	if failed:
		return
	var location := get_tree().current_scene
	if location.player._nearest() != location.get_node(id):
		_fail("cannot reach %s at %s" % [id, location.player.position])
		return
	stops += 1
	_key(KEY_E)
	if get_tree().current_scene:
		_read()

func _travel(id: String, destination: String) -> void:
	_use(id)
	if failed:
		return
	await get_tree().scene_changed
	if get_tree().current_scene.place != destination:
		_fail("wrong destination " + destination)

func _fail(reason: String) -> void:
	if failed:
		return
	failed = true
	push_error(reason)
	_finish()

func _finish() -> void:
	for suffix in ["", ".bak", ".tmp"]:
		if FileAccess.file_exists(path + suffix):
			DirAccess.remove_absolute(path + suffix)
	get_tree().quit(1 if failed else 0)
