extends RefCounted

# II05–II07 use the existing exterior scene, its interaction zones and shared HUD.
const DETAILS := preload("res://assets/art/small_things.png")
const FRIDAY := preload("res://assets/art/friday.png")
const PAPER := preload("res://assets/art/keepsakes.png")
var world: Node2D
var hud: CanvasLayer

func setup(location: Node2D) -> void:
	world = location
	hud = world.hud
	match world.place:
		"kitchen":
			_exit("LibraryDoor", 103, "ACT.TO_LIBRARY", "library")
			world._zone("Breakfast", 573, 231, "ACT.BREAKFAST", _breakfast, 390, 226)
			_exit("BedroomDoor", 880, "ACT.BEDROOM", "bedroom")
			if not GameManager.seen("II05.ARRIVE"):
				hud.say(["II05.MOTHER", "II05.MUM", "II05.EMPTY"], _done.bind("II05.ARRIVE"))
		"bedroom":
			_exit("KitchenDoor", 89, "ACT.KITCHEN", "kitchen")
			world._zone("WishList", 301, 186, "ACT.LIST", _list, 391, 227)
			world._zone("Sash", 514, 172, "ACT.SASH", _window, 334, 340)
			_exit("BalconyDoor", 884, "ACT.BALCONY", "balcony")
		"balcony":
			_exit("BedroomReturn", 72, "ACT.BEDROOM", "bedroom")
			world._zone("Shoot", 265, 157, "ACT.SHOOT", _pot, 341, 325)
			world._zone("Trellis", 715, 146, "ACT.TRELLIS", _link, 341, 325)
			_exit("Courtyard", 879, "ACT.ARCADE", "arcade")
		"arcade":
			_exit("ArcadeExit", 66, "ACT.BALCONY", "balcony")
			world._zone("Racer", 240, 175, "ACT.RACE", _racer, 343, 321)
			world._zone("Piano", 638, 248, "ACT.NOAH", _piano, 368, 267)
			world._zone("ArcadeWindow", 883, 145, "ACT.LIGHTS", _lights, 332, 340)
			if GameManager.seen("II07.TICKET") and not GameManager.seen("II07.SECOND"):
				_messages()
			elif not GameManager.seen("II06.SEAT"):
				Sound.play("left_hand")

func _exit(id: String, x: int, prompt: String, destination: String) -> void:
	world._zone(id, x, 144, prompt, world._go.bind(destination), 357, 294)

func refresh() -> void:
	match world.place:
		"kitchen":
			world.get_node("Breakfast").enabled = not GameManager.seen("II05.NOTE")
			world.get_node("BedroomDoor").enabled = GameManager.seen("II05.ARRIVE")
		"bedroom":
			world.get_node("WishList").enabled = not GameManager.seen("II05.LIST")
			world.get_node("Sash").enabled = GameManager.seen("II05.LIST") and not GameManager.seen("II05.WINDOW")
			world.get_node("BalconyDoor").enabled = GameManager.seen("II05.WINDOW")
		"balcony":
			world.get_node("Shoot").enabled = not GameManager.seen("II05.SHOOT")
			if not GameManager.seen("II05.SHOOT"):
				hud.show_tip("II05.GREEN")
			world.get_node("Trellis").enabled = GameManager.seen("II05.SHOOT") and not GameManager.seen("II05.LINK")
			world.get_node("Courtyard").enabled = GameManager.seen("II05.LINK")
		"arcade":
			var racer: Interactable = world.get_node("Racer")
			racer.enabled = GameManager.seen("II06.STRIP") and not GameManager.seen("II07.TICKET")
			if GameManager.seen("II07.FACE"): racer.prompt_text = "ACT.TICKETS"
			elif GameManager.seen("II07.RACE"): racer.prompt_text = "ACT.COMPARE"
			world.get_node("Piano").prompt_text = "ACT.STRIP" if GameManager.seen("II06.SEAT") else "ACT.NOAH"
			world.get_node("ArcadeWindow").enabled = GameManager.seen("II07.SECOND")

func _done(id: String) -> void:
	hud.memory_frame(-1)
	world._school_beat(id)

func _breakfast() -> void:
	hud.illustration(DETAILS, 0)
	hud.say(["II05.OLIVES", "II05.JAM", "II05.ARROWS"], _done.bind("II05.NOTE"))

func _list() -> void:
	hud.illustration(DETAILS, 1)
	hud.say(["II05.PAPER", "II05.LAST"], _plans)

func _plans() -> void:
	hud.memory_frame(-1)
	hud.say(["II05.WHICH", "II05.FORGOT", "II05.STILL"], _postcard)

func _postcard() -> void:
	hud.illustration(PAPER, 2)
	hud.say(["II05.PIER", "II05.LIGHTHOUSE"], _shelf)

func _shelf() -> void:
	hud.memory_frame(-1)
	hud.say(["II05.ONE", "II05.SHELF", "II05.STUCK"], _done.bind("II05.LIST"))

func _window() -> void:
	hud.say(["II05.TOGETHER", "II05.THREE"], _open_window)

func _open_window() -> void:
	Sound.play("latch")
	_done("II05.WINDOW")
	hud.say(["II05.BREEZE", "II05.FORK", "II05.TWINS"])

func _pot() -> void:
	hud.illustration(DETAILS, 2)
	hud.ask("II05.BRANCH", "II05.DRY", "II05.ALIVE", _choose_branch)

func _choose_branch(index: int) -> void:
	if index == 0:
		hud.say(["II05.BRITTLE"], hud.memory_frame.bind(-1))
	else:
		hud.say(["II05.KNOT"], _done.bind("II05.SHOOT"))

func _link() -> void:
	Sound.play("latch")
	_done("II05.LINK")
	Sound.play("left_hand")
	hud.say(["II05.GROW", "II05.KEYS"])

func _piano() -> void:
	if GameManager.seen("II06.SEAT"):
		_strip()
		return
	hud.illustration(FRIDAY, 0)
	Sound.play("left_hand")
	hud.say(["II06.SANDWICH", "II06.NOTE"], _meet)

func _meet() -> void:
	hud.memory_frame(-1)
	hud.say(["II06.WHY", "II06.FORGOT", "II06.YOURS", "II06.FRIEND", "II06.AUDIENCE"], _invite)

func _invite() -> void:
	hud.ask("II06.INVITE", "II06.SIT", "II06.WAIT", _seat)

func _seat(answer: int) -> void:
	if answer != 0: return
	hud.illustration(PAPER, 0)
	Sound.play("left_hand")
	hud.say(["II06.REPEAT", "II06.HUM"], _duet)

func _duet() -> void:
	hud.memory_frame(-1)
	hud.say(["II06.REMEMBER", "II06.WHAT", "II06.GO_ON", "II06.WHOLE", "II06.PART", "II06.WRITER", "II06.PEEK"], _done.bind("II06.SEAT"))

func _strip() -> void:
	hud.illustration(PAPER, 1)
	if GameManager.seen("II06.STRIP"):
		hud.say(["J.STRIP"], hud.memory_frame.bind(-1))
		return
	Sound.play("wheel")
	hud.say(["II06.SIGNS", "II06.KNOCK"], _last_bar)

func _last_bar() -> void:
	hud.memory_frame(-1)
	hud.say(["II06.LAST", "II06.STOP"], _done.bind("II06.STRIP"))

func _racer() -> void:
	if GameManager.seen("II07.FACE"):
		_tickets()
	elif GameManager.seen("II07.RACE"):
		_compare()
	else:
		hud.illustration(FRIDAY, 1)
		hud.say(["II07.SCREEN", "II07.LOSING", "II07.BROKEN", "II07.ALWAYS", "II07.AGAIN", "II07.COFFEE", "II07.OK", "II07.INK"], _compare)

func _compare() -> void:
	if not GameManager.seen("II07.RACE"):
		world._school_beat("II07.RACE")
	hud.illustration(FRIDAY, 1)
	hud.ink.compare()
	hud.ask("II07.PAIR", "II07.HAND", "II07.SCARF", _match_scarf, "II07.LATER")

func _match_scarf(answer: int) -> void:
	if answer == 2:
		hud.memory_frame(-1)
	elif answer == 0:
		hud.say(["II07.HINT"], _compare)
	else:
		hud.illustration(FRIDAY, 2)
		hud.say(["II07.STRIPES", "II07.NAME", "II07.BOOKS", "II07.TRAINS", "II07.PICTURES"], _recognise)

func _recognise() -> void:
	world._school_beat("II07.FACE")
	_tickets()

func _tickets() -> void:
	hud.illustration(FRIDAY, 3)
	hud.say(["II07.GROWN"], _friday)

func _friday() -> void:
	hud.memory_frame(-1)
	hud.say(["II07.GOING", "II07.WORK", "II07.MONTHS", "II07.KNOW", "II07.YOURSELF", "II07.TIME", "II07.LEAVE", "II07.STORY", "II07.OUTBOUND"], _platform)

func _platform() -> void:
	hud.illustration(PAPER, 3)
	hud.say(["II07.WARM", "II07.FOUR"], _phone)

func _phone() -> void:
	_done("II07.TICKET")
	_messages()

func _messages() -> void:
	var second := GameManager.seen("II07.FIRST")
	var key := "II07.SECOND" if second else "II07.FIRST"
	hud.phone_closed.connect(_received.bind(key), CONNECT_ONE_SHOT)
	Sound.play("buzz")
	hud.show_story_phone(key)

func _received(key: String) -> void:
	world._school_beat(key)
	if key == "II07.FIRST":
		_messages()
	else:
		Sound.play("distant_siren")

func _lights() -> void:
	hud.illustration(DETAILS, 3)
	hud.say(["II07.CHAIR", "II07.HOSPITAL", "II07.SIREN"], _done.bind("II07.LIGHTS"))
