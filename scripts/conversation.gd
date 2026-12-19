extends Control

# A visual layer for the existing HUD. The HUD still owns input, callbacks and timing.
const UI := preload("res://scripts/night_ui.gd")
const SHEET := preload("res://assets/art/portraits.png")
const ARCADE := preload("res://assets/art/arcade_cast.png")
const FACES := {
	"elias": Rect2(2, 1, 622, 617), "mara": Rect2(630, 6, 621, 612),
	"stranger": Rect2(2, 629, 621, 605), "child": Rect2(632, 632, 619, 600),
	"noah": Rect2(9, 1, 614, 617), "nora": Rect2(638, 4, 610, 614),
}
const PARTNERS := {"Stranger": "stranger", "Woman": "mara", "Mara": "mara", "Boy": "child", "Young Elias": "child",
	"Noah": "noah", "Nora": "nora"}
const LISTENING := Color("#9ba9ba")
var partner := ""
var speaker := ""
var speaking_side := -1
var choosing := false
var panel := Rect2()
var name_font := UI.font(["Segoe UI", "DejaVu Sans"], 1, 650)
var glass := UI.panel(Color("#081825f5"), Color("#e4b777ba"), 1)

func _ready() -> void:
	name = "Conversation"
	mouse_filter = MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	glass.set_corner_radius_all(9)
	glass.set_border_width_all(1)
	glass.shadow_size = 14
	var backdrop := ColorRect.new()
	backdrop.mouse_filter = MOUSE_FILTER_IGNORE
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var blur := ShaderMaterial.new()
	blur.shader = preload("res://scripts/conversation.gdshader")
	backdrop.material = blur
	backdrop.show_behind_parent = true
	add_child(backdrop)
	hide()

func begin(keys: Array) -> void:
	partner = ""
	for key: String in keys:
		# Keep unidentified voices and flashbacks off stage, especially the café woman.
		if key == "I02.ASK":
			partner = "stranger"
		elif key == "I03.CHAIN":
			partner = "mara"
		elif key.begins_with("II03."):
			continue # The teacher and child are already pictured in the memory.
		elif key.begins_with("I02.") or key.begins_with("I03.") or key.begins_with("II0") or key == "I06.CHILD":
			var actor: String = GameManager.Words.LINES[key][0].get_slice(" — ", 0)
			partner = PARTNERS.get(actor, "")
		if not partner.is_empty():
			break
	visible = not partner.is_empty()

func line(text: String, choice := false) -> String:
	choosing = choice
	if not visible:
		return text
	speaker = ""
	speaking_side = -1
	var split := text.find(": “")
	if split > 0:
		speaker = text.left(split)
		speaking_side = 0 if speaker == GameManager.hero_name() or speaker == "Elias" else 1
		text = text.substr(split + 3).trim_suffix("”")
	elif choice:
		speaker = GameManager.hero_name()
		speaking_side = 0
	queue_redraw()
	return text

func layout(viewport: Vector2, content: Panel, body_height: float) -> void:
	var w := minf(690, viewport.x * 0.81)
	var h := maxf(122, body_height)
	panel = Rect2(roundf((viewport.x - w) / 2), viewport.y - h - 22, w, h)
	content.size = panel.size
	content.position = panel.position
	queue_redraw()

func _draw() -> void:
	if partner.is_empty():
		return
	var middle := panel.get_center().x
	var foot := panel.position.y + 6
	var height := minf(panel.size.x * 0.475, foot - 28)
	for side in 2:
		var id: String = "elias" if side == 0 else partner
		var source: Rect2 = FACES[id]
		var h := height * (0.85 if id == "child" else 1.0)
		var w := h * source.size.x / source.size.y
		var center := middle + (1 if side else -1) * panel.size.x * 0.25
		var target := Rect2(center - w / 2, foot - h, w, h)
		# These two portraits were painted looking right. Turn them toward Elias.
		if id in ["mara", "child", "noah"]:
			target.size.x *= -1
		var tint := Color.WHITE if speaking_side in [-1, side] else LISTENING
		draw_texture_rect_region(ARCADE if id in ["noah", "nora"] else SHEET, target, source, tint)
	draw_style_box(glass, panel)
	if speaker.is_empty():
		return
	var left := panel.position + Vector2(25, 24)
	var ink := UI.AMBER if speaking_side == 0 else Color("#a4deeb")
	draw_string(name_font, left + Vector2(0, 5), speaker, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, ink)
	var x := left.x + name_font.get_string_size(speaker, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x + 16
	draw_line(Vector2(x, left.y), Vector2(panel.end.x - (158 if choosing else 28), left.y), Color(ink, 0.32), 1)
	draw_set_transform(Vector2(x, left.y), PI / 4)
	draw_rect(Rect2(-2, -2, 4, 4), ink)
	draw_set_transform(Vector2.ZERO)
