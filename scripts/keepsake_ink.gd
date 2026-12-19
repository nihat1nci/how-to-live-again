extends Control

# Typeset translated clues on the same paper in both languages.
const UI := preload("res://scripts/night_ui.gd")
const Story := preload("res://scripts/childhood.gd")
const INK := Color("#343744")
var pen := UI.font(["Segoe Print", "Comic Sans MS", "DejaVu Serif"], 0, 600)
var stamp := UI.font(["Consolas", "DejaVu Sans Mono"], 2, 700)
var sheet: Texture2D
var frame := -1
var comparing := false

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE
	GameManager.language_changed.connect(queue_redraw)
	hide()

func display(atlas: Texture2D, index: int) -> void:
	sheet = atlas
	frame = index
	comparing = false
	visible = (sheet == Story.DETAILS and frame in [0, 1]) or (sheet == Story.PAPER and frame in [1, 3])
	queue_redraw()

func compare() -> void:
	comparing = true
	show()
	queue_redraw()

func _draw() -> void:
	if comparing:
		draw_rect(Rect2(0, 0, 960, 540), Color("#07101aeb"))
		_print(Rect2(29, 93, 440, 247), Story.PAPER, Rect2(4, 475, 826, 461), "INK.PHOTO")
		_print(Rect2(491, 93, 440, 247), Story.FRIDAY, Rect2(841, 4, 826, 461), "INK.ARCADE")
	elif sheet == Story.DETAILS and frame == 0:
		var words := GameManager.t("INK.BREAKFAST").split("|")
		for i in 2:
			draw_string(pen, Vector2(438, 258 + 58 * i), words[i], HORIZONTAL_ALIGNMENT_CENTER, 420, 32, INK)
		draw_polyline(PackedVector2Array([Vector2(571, 346), Vector2(620, 362), Vector2(666, 339), Vector2(665, 350), Vector2(666, 339), Vector2(654, 339)]), Color("#9a372a"), 2, true)
		draw_string(pen, Vector2(677, 363), GameManager.t("INK.FIX"), HORIZONTAL_ALIGNMENT_LEFT, 124, 18, Color("#9a372a"))
	elif sheet == Story.DETAILS:
		var rows := GameManager.t("INK.LIST").split("|")
		for i in rows.size():
			var y := 82 + 35 * i + (11 if i > 0 else 0)
			draw_string(pen, Vector2(271, y), rows[i], HORIZONTAL_ALIGNMENT_LEFT, 343, 17, Color("#8e3829") if i in [0, 7] else INK)
	elif frame == 1:
		_strip()
	elif frame == 3:
		draw_string(stamp, Vector2(110, 278), GameManager.t("INK.TICKET"), HORIZONTAL_ALIGNMENT_CENTER, 606, 36, Color("#813d33"))

func _print(rect: Rect2, atlas: Texture2D, region: Rect2, caption: String) -> void:
	draw_string(stamp, rect.position - Vector2(0, 18), GameManager.t(caption), HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, 16, UI.AMBER)
	draw_rect(rect.grow(5), Color("#d8c9a9"))
	draw_texture_rect_region(atlas, rect, region)

func _strip() -> void:
	var labels := GameManager.t("INK.STRIP").split("|")
	for i in 4:
		draw_set_transform(Vector2(201 + i * 185, 274))
		draw_rect(Rect2(-71, -54, 142, 106), INK, false, 2)
		draw_string(pen, Vector2(-82, 82), labels[i], HORIZONTAL_ALIGNMENT_CENTER, 164, 16, INK)
		match i:
			0:
				draw_circle(Vector2.ZERO, 31, INK, false, 3, true)
				for j in 4:
					var end := Vector2.RIGHT.rotated(j * PI / 4) * 31
					draw_line(-end, end, INK, 2, true)
				draw_circle(Vector2.ZERO, 6, INK)
				for j in 3:
					var at := Vector2(-33 + j * 21, 44)
					draw_line(at, at + Vector2(28 if j == 2 else 10, 0), INK, 3)
			1:
				draw_polyline(PackedVector2Array([Vector2(0, -22), Vector2(-18, -30), Vector2(-41, -30), Vector2(-41, 22), Vector2(-18, 22), Vector2(0, 30), Vector2(18, 22), Vector2(41, 22), Vector2(41, -30), Vector2(18, -30), Vector2(0, -22), Vector2(0, 30)]), INK, 3, true)
			2:
				for j in 7:
					draw_rect(Rect2(-49 + j * 14, -27, 14, 54), INK, false, 2)
				for j in [1, 2, 4, 5, 6]:
					draw_rect(Rect2(-53 + j * 14, -28, 8, 33), INK)
			3:
				for x in [-43, 4]:
					draw_rect(Rect2(x, -10, 31, 27), INK, false, 3)
					draw_arc(Vector2(x + 31, 1), 9, -PI / 2, PI / 2, 18, INK, 3, true)
					draw_line(Vector2(x - 4, 23), Vector2(x + 39, 23), INK, 2)
					draw_arc(Vector2(x + 12, -24), 7, -PI / 2, PI / 2, 12, INK, 2, true)
	draw_set_transform(Vector2.ZERO)
