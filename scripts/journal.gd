extends Control

const UI := preload("res://scripts/night_ui.gd")
const NOTES := {
	"P01.WAKE": "J.START", "P01.CALENDAR": "P01.CAL", "P02.PHOTO": "P02.BACK",
	"P02.NOTE": "P02.NOTE", "P03.BOOK": "P03.KEY", "P03.DRAWER": "J.DRAWER",
	"P03.PHONE": "P03.PHONE", "I01.BOARD": "I01.NUMBER", "I01.FEED_CAT": "I01.FED",
	"I02.WARN": "I02.WARN", "I03.MARA": "I03.LATER", "I04.SWING.FIRST": "J.SWING",
	"I05.CAFE": "J.CAFE", "I06.PASS2": "I06.PASS2", "I06.STAIRS": "J.STEPS", "I06.CHILD": "I06.CHILD",
}
var entries: Array[String] = []
var page := 0
var body := UI.font(["Segoe UI", "DejaVu Sans"])
var mono := UI.font(["Consolas", "DejaVu Sans Mono"], 1)

func open() -> void:
	entries.clear()
	for id in GameManager.state.seen_events:
		if id in NOTES:
			entries.append(NOTES[id])
	if GameManager.life_count() >= 2:
		entries.append("J.PARK")
	if entries.is_empty():
		entries.append("J.START")
	page = entries.size() - 1
	show()
	queue_redraw()

func step(amount: int) -> void:
	page = posmod(page + amount, entries.size())
	queue_redraw()

func _draw() -> void:
	if entries.is_empty():
		return
	var key := entries[page]
	draw_rect(Rect2(0, 0, 960, 540), Color("#020810c8"))
	draw_style_box(UI.panel(Color("#0b1c2afc"), UI.AMBER), Rect2(183, 79, 594, 382))
	draw_string(mono, Vector2(218, 123), GameManager.t("HUD.JOURNAL"), 0, -1, 16, UI.AMBER)
	draw_string(mono, Vector2(593, 123), "%02d  /  %02d" % [page + 1, entries.size()], 2, 144, 14, UI.MUTED)
	draw_line(Vector2(218, 143), Vector2(739, 143), Color("#415462"))
	draw_multiline_string(body, Vector2(218, 189), GameManager.t(key), 0, 510, 19, 4, UI.PAPER)
	var ink := Color("#8db6cf")
	if key in ["J.CAFE", "J.PARK"]:
		draw_rect(Rect2(428, 273, 106, 61), ink, false, 2)
		draw_line(Vector2(481, 273), Vector2(481, 334), ink, 2)
		if key == "J.CAFE":
			for x in [377, 563]:
				draw_polyline(PackedVector2Array([Vector2(x, 360), Vector2(x, 305), Vector2(x, 339), Vector2(x+24, 339), Vector2(x+24, 360)]), ink, 2)
			draw_polyline(PackedVector2Array([Vector2(493, 295), Vector2(505, 303), Vector2(518, 293)]), ink, 2)
		else:
			for x in [368, 394, 567]:
				draw_line(Vector2(x, 353), Vector2(x, 294), ink, 2)
				draw_circle(Vector2(x, 293), 23, ink, false, 2)
			for x in [446, 495]:
				draw_line(Vector2(x, 273), Vector2(x, 318), ink, 1)
			draw_line(Vector2(441, 318), Vector2(501, 318), ink, 3)
	elif key == "J.SWING":
		for i in 3:
			draw_arc(Vector2(480, 319), 13 + i * 10, 0, TAU, 44, ink, 1.5)
	else:
		draw_multiline_string(body, Vector2(218, 314), GameManager.objective, 0, 508, 16, 3, UI.MUTED)
	draw_string(mono, Vector2(219, 427), GameManager.t("HUD.PAGE"), 0, 530, 13, UI.AMBER)
