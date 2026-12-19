extends Control

const UI := preload("res://scripts/night_ui.gd")
const NOTES := {
	"P01.WAKE": "J.START", "P01.CALENDAR": "J.CALENDAR", "P02.PHOTO": "P02.BACK",
	"P02.NOTE": "P02.NOTE", "P03.BOOK": "J.BOOK", "P03.DRAWER": "J.DRAWER",
	"P03.PHONE": "P03.PHONE", "I01.BOARD": "J.POSTER", "I01.FEED_CAT": "I01.FED",
	"I02.WARN": "I02.WARN", "I03.MARA": "J.MARA", "I04.SWING.FIRST": "J.SWING",
	"I05.CAFE": "J.CAFE", "I06.PASS2": "I06.PASS2", "I06.STAIRS": "J.STEPS", "I06.CHILD": "I06.CHILD",
	"II01.PAPER": "J.SIGNATURE", "II01.TICKET": "J.SEAT", "II02.PASS": "J.BALL", "II02.WHEEL": "J.WHEEL",
	"II03.ALIGN": "J.CLASS", "II03.CITY": "J.CITY", "II04.FRONT": "J.ROUTE", "II04.PAGE": "J.PAGE", "II04.HOME": "J.HOME",
	"II05.NOTE": "J.BREAKFAST", "II05.LIST": "J.LIST", "II05.WINDOW": "J.GREEN",
	"II06.STRIP": "J.STRIP", "II07.FACE": "J.NORA", "II07.TICKET": "J.FRIDAY",
	"II07.SECOND": "J.MESSAGES", "II07.LIGHTS": "J.LIGHTS",
}
const ART := {"J.ROUTE": "J.OPEN_MAP", "J.LIST": "J.OPEN_LIST", "J.STRIP": "J.OPEN_STRIP"}
var entries: Array[String] = []
var page := 0
signal closed
signal illustration_requested(entry: String)
var route := Button.new()
var index_scroll := ScrollContainer.new()
var index_list := VBoxContainer.new()
var previous := Button.new()
var next := Button.new()
var close := Button.new()
var guide := Button.new()
var reading_guide := false
var title := Label.new()
var heading := Label.new()
var counter := Label.new()
var note := Label.new()
var goal := Label.new()
var drawing := Control.new()
var titles: PackedStringArray
var body := UI.font(["Segoe UI", "DejaVu Sans"])
var mono := UI.font(["Consolas", "DejaVu Sans Mono"], 1)
var serif := UI.font(["Georgia", "DejaVu Serif"])

func _ready() -> void:
	name = "Journal"
	mouse_filter = Control.MOUSE_FILTER_STOP
	_place(index_scroll, Rect2(119, 130, 207, 303))
	index_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	index_scroll.add_child(index_list)
	index_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_text(title, Rect2(126, 80, 260, 34), mono, 16, UI.AMBER)
	_text(counter, Rect2(615, 87, 98, 26), mono, 13, UI.MUTED)
	_text(heading, Rect2(365, 137, 450, 44), serif, 25, UI.AMBER)
	_text(note, Rect2(365, 193, 448, 105), body, 17, UI.PAPER)
	_text(goal, Rect2(365, 315, 448, 77), body, 15, UI.MUTED)
	_place(drawing, Rect2(0, 0, 960, 540))
	drawing.mouse_filter = Control.MOUSE_FILTER_IGNORE
	drawing.draw.connect(_sketch)
	_button(guide, "Controls", Rect2(387, 81, 162, 32), _toggle_guide)
	_button(route, "Illustration", Rect2(365, 322, 223, 38), func(): illustration_requested.emit(entries[page]))
	_button(close, "Close", Rect2(731, 81, 105, 32), func(): closed.emit())
	_button(previous, "Previous", Rect2(365, 400, 158, 36), step.bind(-1))
	_button(next, "Next", Rect2(660, 400, 158, 36), step.bind(1))

func _place(item: Control, bounds: Rect2) -> void:
	add_child(item)
	item.position = bounds.position
	item.size = bounds.size

func _text(label: Label, bounds: Rect2, font: Font, points: int, tint: Color) -> void:
	_place(label, bounds)
	label.add_theme_font_override("font", font)
	label.add_theme_font_size_override("font_size", points)
	label.add_theme_color_override("font_color", tint)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

func _button(button: Button, id: String, bounds: Rect2, action: Callable) -> void:
	button.name = id
	_place(button, bounds)
	UI.button(button)
	button.add_theme_font_override("font", body)
	button.pressed.connect(action)

func open() -> void:
	entries.clear()
	for id in GameManager.state.seen_events:
		if id in NOTES:
			entries.append(NOTES[id])
	if GameManager.life_count() >= 2:
		entries.append("J.PARK")
	if entries.is_empty():
		entries.append("J.START")
	titles = GameManager.t("J.TITLES").split("|")
	title.text = GameManager.t("HUD.JOURNAL")
	close.text = GameManager.t("MENU.CLOSE") + "  ×"
	previous.text = GameManager.t("J.PREV")
	next.text = GameManager.t("J.NEXT")
	for button in index_list.get_children():
		index_list.remove_child(button)
		button.queue_free()
	for i in entries.size():
		var item := Button.new()
		item.name = "Entry%d" % i
		UI.button(item)
		item.add_theme_font_override("font", body)
		item.add_theme_font_size_override("font_size", 14)
		item.custom_minimum_size.y = 33
		item.alignment = HORIZONTAL_ALIGNMENT_LEFT
		item.text = "   %02d    %s" % [i + 1, _title(i)]
		item.pressed.connect(_select.bind(i))
		index_list.add_child(item)
	show()
	_select(entries.size() - 1)

func _title(i: int) -> String:
	var at := NOTES.values().find(entries[i])
	return titles[at] if at >= 0 else titles[-1]

func step(amount: int) -> void:
	_select(clampi(page + amount, 0, entries.size() - 1))

func _toggle_guide() -> void:
	if reading_guide:
		_select(page)
		return
	reading_guide = true
	route.hide()
	guide.text = GameManager.t("HUD.BACK")
	heading.text = GameManager.t("HUD.GUIDE")
	note.tab_stops = PackedFloat32Array([136])
	note.text = GameManager.t("J.GUIDE")
	if GameManager.reflection_unlocked:
		note.text += "\n" + GameManager.t("J.FOCUS")
	note.text += "\n" + GameManager.t("J.MAP")
	note.add_theme_font_size_override("font_size", 15)
	note.size = Vector2(448, 237)
	counter.hide()
	previous.hide()
	next.hide()
	goal.hide()
	drawing.hide()

func _select(i: int) -> void:
	reading_guide = false
	guide.text = GameManager.t("HUD.GUIDE")
	counter.show()
	previous.show()
	next.show()
	drawing.show()
	note.tab_stops = PackedFloat32Array()
	note.add_theme_font_size_override("font_size", 17)
	page = i
	heading.text = _title(i)
	note.text = GameManager.t(entries[i])
	note.size = Vector2(448, 105)
	goal.text = GameManager.t("HUD.GOAL") + "\n" + GameManager.objective
	route.visible = entries[i] in ART
	if route.visible:
		route.text = GameManager.t(ART[entries[i]])
	goal.visible = not route.visible and entries[i] not in ["J.CAFE", "J.PARK", "J.SWING"]
	counter.text = "%02d  /  %02d" % [i + 1, entries.size()]
	previous.disabled = i == 0
	next.disabled = i == entries.size() - 1
	for item in index_list.get_children():
		var current: bool = item.get_index() == i
		item.add_theme_color_override("font_color", UI.AMBER if current else UI.PAPER)
		item.add_theme_stylebox_override("normal", UI.panel(Color("#2a4050") if current else Color("#102231"), UI.AMBER if current else Color.TRANSPARENT))
		if current:
			if route.visible:
				route.grab_focus()
			else:
				item.grab_focus()
			_scroll_to_page.call_deferred()
	drawing.queue_redraw()

func _scroll_to_page() -> void:
	# Opening a map can rebuild the index before deferred layout runs.
	if visible and page < index_list.get_child_count():
		index_scroll.ensure_control_visible(index_list.get_child(page))

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("#020810bc"))
	draw_style_box(UI.panel(Color("#0a1a29fc"), UI.AMBER), Rect2(98, 61, 764, 408))
	draw_line(Vector2(119, 119), Vector2(836, 119), Color("#435865"))
	draw_line(Vector2(343, 130), Vector2(343, 438), Color("#344656"))

func _sketch() -> void:
	if entries.is_empty():
		return
	var key := entries[page]
	drawing.draw_set_transform(Vector2(184, 60), 0.0, Vector2(0.83, 0.83))
	var ink := Color("#8db6cf")
	if key in ["J.CAFE", "J.PARK"]:
		drawing.draw_rect(Rect2(428, 273, 106, 61), ink, false, 2)
		drawing.draw_line(Vector2(481, 273), Vector2(481, 334), ink, 2)
		if key == "J.CAFE":
			for x in [377, 563]:
				drawing.draw_polyline(PackedVector2Array([Vector2(x, 360), Vector2(x, 305), Vector2(x, 339), Vector2(x+24, 339), Vector2(x+24, 360)]), ink, 2)
			drawing.draw_polyline(PackedVector2Array([Vector2(493, 295), Vector2(505, 303), Vector2(518, 293)]), ink, 2)
		else:
			for x in [368, 394, 567]:
				drawing.draw_line(Vector2(x, 353), Vector2(x, 294), ink, 2)
				drawing.draw_circle(Vector2(x, 293), 23, ink, false, 2)
			for x in [446, 495]:
				drawing.draw_line(Vector2(x, 273), Vector2(x, 318), ink, 1)
			drawing.draw_line(Vector2(441, 318), Vector2(501, 318), ink, 3)
	elif key == "J.SWING":
		for i in 3:
			drawing.draw_arc(Vector2(480, 319), 13 + i * 10, 0, TAU, 44, ink, 1.5)
	elif key == "J.WHEEL":
		for i in 3:
			var p := Vector2(369 + i * 83, 285)
			drawing.draw_line(p, p + Vector2(68 if i == 2 else 20, 0), ink, 3, true)
