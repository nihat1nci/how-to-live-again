extends Node

signal objective_changed(objective: String)
signal language_changed

const Words := preload("res://scripts/story_text.gd")
const ROOM := "res://scenes/apartment.tscn"
const CITY := "res://scenes/exterior.tscn"
const MENU := "res://scenes/main_menu.tscn"
const PLACES := ["room", "hall", "street", "market", "park", "school", "corridor", "classroom", "yard", "upper", "library",
	"kitchen", "bedroom", "balcony", "arcade"]
const PIECES := ["II03.WINDOW", "II03.DESK", "II03.PLANT"]
const LIFE := ["cat_trust", "bank_help", "watered", "played_ball", "concert", "shared_tea"]
const SETTINGS := "user://htla_story.cfg"
var settings_path := SETTINGS
const REWARDS := {
	"P02.PHOTO": {"inventory": ["photo"], "world_flags": ["photo_seen"]},
	"P03.BOOK": {"inventory": ["small_key"]},
	"P03.DRAWER": {"inventory": ["house_key", "ticket"]},
	"P03.PHONE": {"inventory": ["phone"], "memories": ["first_message"]},
	"I01.BOARD": {"inventory": ["number"]},
	"I01.CAR": {"world_flags": ["car_closed"]},
	"I01.FEED_CAT": {"world_flags": ["cat_trust"]},
	"I01.FOLLOW": {"world_flags": ["pawprints"]},
	"I03.BENCH": {"world_flags": ["bank_help"]},
	"I03.RING": {"inventory": ["coupling"]},
	"I03.WATER": {"world_flags": ["watered"]},
	"I03.TEA": {"world_flags": ["shared_tea"]},
	"I04.SWING.FIRST": {"memories": ["park_call"], "abilities": ["blue"], "world_flags": ["name_known"]},
	"I05.CAFE": {"memories": ["window_bird"]},
	"I06.PASS1": {"world_flags": ["building_moved"]},
	"I06.SCHOOL": {"world_flags": ["school_reached"]},
	"II01.PAPER": {"memories": ["signature"], "world_flags": ["full_name_known"]},
	"II01.TICKET": {"memories": ["window_seat"]},
	"II02.PASS": {"world_flags": ["played_ball"]},
	"II02.WHEEL": {"memories": ["wheel"], "melody_parts": ["wheel"]},
	"II03.ALIGN": {"inventory": ["class_photo"]},
	"II03.CITY": {"memories": ["city_drafts"]},
	"II04.FRONT": {"inventory": ["map_copy"], "world_flags": ["nora_known"]},
	"II04.PAGE": {"memories": ["page"], "melody_parts": ["page"]},
	"II04.RETURN": {"world_flags": ["home_open"]},
	"II05.NOTE": {"inventory": ["breakfast_note"]},
	"II05.LIST": {"inventory": ["holiday_list"]},
	"II05.WINDOW": {"abilities": ["green"]},
	"II05.LINK": {"world_flags": ["courtyard_open"]},
	"II06.STRIP": {"inventory": ["music_strip"]},
	"II07.FACE": {"memories": ["nora_face"]},
	"II07.TICKET": {"world_flags": ["friday_platform"]},
	"II07.LIGHTS": {"world_flags": ["hospital_lit"]},
}
# The same prerequisites drive world interactions, rewards and save replay.
const NEEDS := {
	"P02.TV": ["P01.WAKE"], "P03.BOOK": ["P02.TV"], "P02.PHOTO": ["P03.PHONE"],
	"P03.DRAWER": ["P03.BOOK"], "P03.PHONE": ["P03.DRAWER"],
	"P03.TITLE": ["P03.DRAWER", "P02.PHOTO", "P03.PHONE"],
	"I01.CALL": ["I01.BOARD"], "I01.FEED_CAT": ["I01.FOOD"], "I01.FOLLOW": ["I01.FEED_CAT"],
	"I02.WARN": ["P03.TITLE"], "I03.MARA": ["I02.WARN"], "I03.BENCH": ["I03.MARA"],
	"I03.BOARD_CHOICE": ["I03.MARA"],
	"I03.RING": ["I03.MARA"], "I03.WATER": ["I03.RING"], "I03.TEA": ["I03.MARA"],
	"I04.SWING.FIRST": ["I03.MARA"], "I04.NAME": ["I04.SWING.FIRST"],
	"I05.GLASS": ["I04.SWING.FIRST"], "I05.CAFE": ["I05.GLASS"],
	"I06.ARROW": ["I05.CAFE"], "I06.CALL": ["I05.CAFE"], "I06.PASS1": ["I06.CALL"], "I06.PASS2": ["I06.PASS1"], "I06.MARKET": ["I06.PASS1"],
	"I06.STAIRS": ["I06.PASS2"], "I06.SCHOOL": ["I06.STAIRS"], "I06.CHILD": ["I06.SCHOOL"],
	"II01.BELL": ["I06.CHILD"], "II01.BOARD": ["II01.BELL"], "II01.PAPER": ["II01.BOARD"],
	"II01.TICKET": ["II01.PAPER"], "II02.PASS": ["II01.TICKET"],
	"II02.MATCH": ["II01.TICKET"], "II02.WHEEL": ["II02.MATCH"],
	"II02.UPSTAIRS": ["II02.WHEEL"],
	"II03.ENTRY": ["II02.UPSTAIRS"], "II03.ALIGN": ["II03.ENTRY"],
	"II03.WINDOW": ["II03.ALIGN"], "II03.DESK": ["II03.ALIGN"], "II03.PLANT": ["II03.ALIGN"],
	"II03.LESSON": PIECES, "II03.CITY": ["II03.LESSON"],
	"II04.FRONT": ["II03.CITY"], "II04.PAGE": ["II04.FRONT"],
	"II04.RETURN": ["II04.FRONT"], "II04.HOME": ["II04.RETURN"],
	"II05.ARRIVE": ["II04.HOME"], "II05.NOTE": ["II05.ARRIVE"], "II05.LIST": ["II05.ARRIVE"],
	"II05.WINDOW": ["II05.LIST"], "II05.SHOOT": ["II05.WINDOW"], "II05.LINK": ["II05.SHOOT"],
	"II06.SEAT": ["II05.LINK"], "II06.STRIP": ["II06.SEAT"],
	"II07.RACE": ["II06.STRIP"], "II07.FACE": ["II07.RACE", "P02.PHOTO"],
	"II07.TICKET": ["II07.FACE", "P03.DRAWER"], "II07.FIRST": ["II07.TICKET"],
	"II07.SECOND": ["II07.FIRST"], "II07.LIGHTS": ["II07.SECOND"],
}

var paused := false
var dialogue_active := false
var reflection_active := false
var current_scene_path := MENU
var objective := ""
var objective_id := ""
# These temporary street changes are independent of the later story's loop_index.
var crossing: int:
	get:
		if chapter_one_complete: return 0
		if seen("I06.PASS2"): return 2
		return 1 if seen("I06.PASS1") else 0
var language := 0
var still_mode := false
var minimap_enabled := true
var resume_position := Vector2.INF
var arrival := ""
var state: Dictionary
var reflection_unlocked: bool:
	get: return "blue" in state.abilities
var chapter_one_complete: bool:
	get: return seen("I06.SCHOOL")

func _ready() -> void:
	reset_milestone_state()
	var settings := ConfigFile.new()
	if FileAccess.file_exists(settings_path) and settings.load(settings_path) == OK:
		language = 1 if settings.get_value("story", "language") == "tr" else 0
		still_mode = settings.get_value("story", "still", false) == true
		minimap_enabled = settings.get_value("story", "minimap", true) == true

func set_preferences(locale: int, still: bool) -> void:
	language = clampi(locale, 0, 1)
	still_mode = still
	var settings := ConfigFile.new()
	settings.set_value("story", "language", "tr" if language else "en")
	settings.set_value("story", "still", still_mode)
	settings.set_value("story", "minimap", minimap_enabled)
	if settings.save(settings_path) != OK:
		push_warning("Story preferences could not be saved.")
	language_changed.emit()
	refresh_objective()

func hero_name() -> String:
	if seen("II01.PAPER"): return "Elias Ward"
	return "Elias" if reflection_unlocked else ("Sen" if language else "You")

func t(key: String) -> String:
	if not Words.LINES.has(key):
		push_error("Missing story key " + key)
		return key
	var value: String = Words.LINES[key][language]
	value = value.replace("@", hero_name())
	var separator := value.find(" — ")
	if separator > 0 and not key.begins_with("INK."):
		return value.left(separator) + ": “" + value.substr(separator + 3) + "”"
	return value

func reset_milestone_state() -> void:
	resume_position = Vector2.INF
	state = {
		"save_version": 2, "scene_id": "P01", "checkpoint_id": "room", "loop_index": 0,
		"inventory": [], "abilities": [], "memories": [], "world_flags": [], "choices": {},
		"melody_parts": [], "seen_events": [], "ending_id": "", "settings_ref": SETTINGS,
	}
	current_scene_path = ROOM
	arrival = ""
	objective = ""
	objective_id = ""
	paused = false
	dialogue_active = false
	reflection_active = false

func seen(id: String) -> bool:
	return id in state.seen_events

func has_item(item: String) -> bool:
	return item in state.inventory

func is_exit_puzzle_complete() -> bool:
	return has_item("house_key") and has_item("ticket") and has_item("photo") and seen("P03.PHONE")

func life_count() -> int:
	var count := 0
	for flag in LIFE:
		if flag in state.world_flags:
			count += 1
	return count

func prerequisites_met(id: String) -> bool:
	for prior in NEEDS.get(id, []):
		if not seen(prior):
			return false
	return true

func apply_event(id: String, branch := "", restoring := false) -> bool:
	# In 0.0.5 the photograph could already be in a save before the first message.
	var early_photo := restoring and id == "P02.PHOTO" and seen("P01.WAKE")
	if not restoring and id == "I04.SWING.FIRST" and not pending_park_task().is_empty():
		return false
	if seen(id) or (not early_photo and not prerequisites_met(id)):
		return false
	if id.begins_with("I") and not seen("P03.TITLE"):
		return false
	if id == "II01.TICKET" and branch not in ["unsure", "together", "later"]:
		return false
	if id == "II02.PASS" and seen("II02.MATCH"):
		return false
	if id == "II02.MATCH":
		var valid_answers := ["goal", "sit"] if seen("II02.PASS") else ["skip"]
		if branch not in valid_answers:
			return false
	for group in REWARDS.get(id, {}):
		for reward in REWARDS[id][group]:
			if reward not in state[group]:
				state[group].append(reward)
	if not branch.is_empty():
		state.choices[id] = branch
	state.seen_events.append(id)
	return true

func record(id: String, branch := "") -> bool:
	if not apply_event(id, branch):
		return false
	refresh_objective()
	SaveSystem.save_game()
	return true

func pending_park_task() -> String:
	if reflection_unlocked:
		return ""
	if has_item("coupling") and not seen("I03.WATER"):
		return "I03.WATER_TASK"
	if state.choices.get("I03.BOARD_CHOICE") == "help" and not seen("I03.BENCH"):
		return "I03.BOARD_TASK"
	return ""

func floor_count() -> int:
	var count := 0
	for id in PIECES:
		if seen(id): count += 1
	return count

func floor_edge() -> float:
	return 216.0 + floor_count() * 248.0

func refresh_objective() -> void:
	var beat := "P01"
	var target := "P01.OBJECTIVE"
	if state.checkpoint_id == "upper":
		beat = "II03"
		target = "II03.PHOTO"
		if seen("II03.CITY"): target = "II03.DOWN"
		elif floor_count() == 3: target = "II03.DRAWING"
		elif seen("II03.ALIGN"): target = "II03.MODEL"
	elif state.checkpoint_id == "library":
		beat = "II04"
		target = "II04.BOOK"
		if seen("II04.HOME"): target = "II05.ENTER"
		elif seen("II04.RETURN"): target = "II04.DOOR"
		elif seen("II04.FRONT"): target = "II04.DROP"
	elif state.checkpoint_id in ["kitchen", "bedroom", "balcony"]:
		beat = "II05"
		target = "II05.ROOM"
		if state.checkpoint_id == "bedroom":
			target = "II05.DRAWER"
			if seen("II05.WINDOW"): target = "II05.OUT"
			elif seen("II05.LIST"): target = "II05.LIFT"
		elif state.checkpoint_id == "balcony":
			target = "II05.POT"
			if seen("II05.LINK"): target = "II05.GATE"
			elif seen("II05.SHOOT"): target = "II05.TIE"
	elif state.checkpoint_id == "arcade":
		beat = "II07" if seen("II06.STRIP") else "II06"
		target = "II06.PIANO"
		if seen("II07.LIGHTS"): target = "II07.END"
		elif seen("II07.SECOND"): target = "II07.GLASS"
		elif seen("II07.TICKET"): target = "II07.PHONE"
		elif seen("II07.FACE"): target = "II07.FRIDAY"
		elif seen("II07.RACE"): target = "II07.MATCH"
		elif seen("II06.STRIP"): target = "II07.PLAY"
		elif seen("II06.SEAT"): target = "II06.PAPER"
	elif state.checkpoint_id in ["corridor", "classroom", "yard"]:
		beat = "II02" if seen("II01.TICKET") else "II01"
		target = school_objective()
	elif seen("I06.SCHOOL"):
		beat = "I06"
		target = "I06.END" if seen("I06.CHILD") else "I06.LOOK"
	elif seen("I05.CAFE"):
		beat = "I06"
		target = "I06.PICKUP"
		if seen("I06.STAIRS"):
			target = "I06.CLIMB"
		elif seen("I06.PASS2"):
			target = "I06.FOCUS"
		elif seen("I06.CALL"):
			target = "I06.AGAIN" if seen("I06.PASS1") else "I06.CROSS"
	elif reflection_unlocked:
		beat = "I05" if seen("I05.GLASS") else "I04"
		target = "I05.NEXT" if seen("I05.GLASS") else "I04.OBJECTIVE"
	elif seen("I03.MARA"):
		beat = "I04"
		target = "I03.SWING"
	elif seen("I02.WARN"):
		beat = "I03"
		target = "I03.OBJECTIVE"
	elif seen("P03.TITLE"):
		beat = "I01" if state.checkpoint_id == "hall" else "I02"
		target = "I01.EXIT" if beat == "I01" else "I02.OBJECTIVE"
	elif seen("P03.BOOK"):
		beat = "P03"
		target = "P03.OPEN"
		if seen("P03.DRAWER"):
			target = "P03.READ" if not seen("P03.PHONE") else ("P03.EXIT" if has_item("photo") else "P03.TAKE")
	elif seen("P02.TV"):
		beat = "P02"
		target = "P02.OBJECTIVE"
	state.scene_id = beat
	if state.checkpoint_id == "hall":
		target = "I01.EXIT"
	elif state.checkpoint_id == "market":
		target = "I01.MARKET_EXIT"
	elif state.checkpoint_id == "park":
		if not pending_park_task().is_empty():
			target = pending_park_task()
		elif reflection_unlocked:
			target = "I04.LEAVE_PARK" if not seen("I05.CAFE") else "I03.RETURN"
	elif state.checkpoint_id == "street" and seen("I02.WARN") and not reflection_unlocked:
		target = "I03.GATE"
	if state.checkpoint_id == "street" and chapter_one_complete:
		target = "I06.RETURN"
	objective_id = target
	set_objective(t(target))

func school_objective() -> String:
	if state.checkpoint_id == "corridor":
		if seen("II02.UPSTAIRS"): return "II02.END"
		return "II01.OUT" if seen("II01.TICKET") else "II01.DOOR"
	if state.checkpoint_id == "classroom":
		if seen("II01.TICKET"): return "II01.LEAVE"
		if seen("II01.PAPER"): return "II01.TALK"
		return "II01.READ" if seen("II01.BOARD") else "II01.LOOK"
	if seen("II02.WHEEL"): return "II02.BACK"
	if seen("II02.MATCH"): return "II02.STEP"
	return "II02.TURN" if seen("II02.PASS") else "II02.MEET"

func set_objective(value: String) -> void:
	if objective != value:
		objective = value
		objective_changed.emit(value)

func can_enter(place: String) -> bool:
	if place == "room": return not seen("P03.TITLE")
	if not seen("P03.TITLE"): return false
	if place == "school": return chapter_one_complete
	if place == "corridor": return seen("I06.CHILD")
	if place == "classroom": return seen("II01.BELL")
	if place == "yard": return seen("II01.TICKET")
	if place == "upper": return seen("II02.UPSTAIRS")
	if place == "library": return seen("II03.CITY")
	if place == "kitchen": return seen("II04.HOME")
	if place == "bedroom": return seen("II05.ARRIVE")
	if place == "balcony": return seen("II05.WINDOW")
	if place == "arcade": return seen("II05.LINK")
	if place == "park": return seen("I02.WARN") and crossing != 2
	return place in ["street", "market", "hall"]

func travel(place: String, from := "") -> void:
	if not can_enter(place):
		return
	resume_position = Vector2.INF
	arrival = from
	state.checkpoint_id = place
	reflection_active = false
	refresh_objective()
	SaveSystem.save_game()
	change_scene(ROOM if place == "room" else CITY)

func change_scene(scene_path: String) -> void:
	current_scene_path = scene_path
	dialogue_active = false
	paused = false
	get_tree().paused = false
	get_tree().change_scene_to_file(scene_path)
