extends Control

signal closed
const UI := preload("res://scripts/night_ui.gd")
const PHOTO := preload("res://assets/art/class_memory.png")
const ITEMS := preload("res://assets/art/class_pieces.png")
const CUTS := [Rect2(108, 55, 415, 530), Rect2(665, 76, 528, 487), Rect2(75, 650, 443, 565)]
const SPOTS := [Rect2(85, 121, 244, 312), Rect2(705, 263, 313, 289), Rect2(243, 259, 218, 278)]
const LABELS := ["MODEL.WINDOW", "MODEL.DESK", "MODEL.PLANT"]
const ANSWERS := [0, 1, 0]
var face := UI.font(["Segoe UI", "DejaVu Sans"], 0, 600)
var photo := true
var zoom := false
var wrong := -1
var hint := -1
var options: Array[Button] = []
var switch_view := Button.new()
var assist := Button.new()
var close := Button.new()

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	hide()
	for row in 3:
		for side in 2:
			var pick := Button.new()
			options.append(pick)
			_button(pick, Rect2(670 + side * 124, 139 + row * 91, 115, 36), place_piece.bind(row, side))
	_button(switch_view, Rect2(54, 452, 218, 38), change_view)
	_button(assist, Rect2(283, 452, 217, 38), _assist)
	_button(close, Rect2(760, 452, 149, 38), finish)
	GameManager.language_changed.connect(refresh)

func _button(button: Button, rect: Rect2, action: Callable) -> void:
	add_child(button)
	button.position = rect.position
	button.size = rect.size
	UI.button(button)
	button.add_theme_font_override("font", face)
	button.pressed.connect(action)

func open(show_photo: bool) -> void:
	GameManager.dialogue_active = true
	photo = show_photo
	zoom = false
	wrong = -1
	hint = -1
	show()
	refresh()
	if photo:
		switch_view.grab_focus()
	else:
		_focus_piece()

func _focus_piece() -> void:
	for button in options:
		if not button.disabled:
			button.grab_focus()
			return
	close.grab_focus()

func change_view() -> void:
	if not GameManager.seen("II03.ALIGN"):
		GameManager.record("II03.ALIGN")
	else:
		photo = not photo
		zoom = false
	refresh()
	if not photo:
		_focus_piece()

func _assist() -> void:
	if photo:
		zoom = not zoom
	elif wrong >= 0:
		wrong = -1
	else:
		for row in 3:
			if not GameManager.seen(GameManager.PIECES[row]):
				hint = row
				options[row * 2 + ANSWERS[row]].grab_focus()
				break
	refresh()

func place_piece(row: int, side: int) -> void:
	if photo or GameManager.seen(GameManager.PIECES[row]):
		return
	if ANSWERS[row] == side:
		GameManager.record(GameManager.PIECES[row])
		if row == hint: hint = -1
		if row == wrong: wrong = -1
		refresh()
		_focus_piece()
	else:
		wrong = row
		hint = -1
		refresh()

func finish() -> void:
	hide()
	GameManager.dialogue_active = false
	closed.emit()

func refresh() -> void:
	if not visible: return
	var aligned := GameManager.seen("II03.ALIGN")
	switch_view.text = GameManager.t(("MODEL.BUILD" if aligned else "MODEL.FLIP") if photo else "MODEL.SEE")
	assist.text = GameManager.t(("MODEL.REDUCE" if zoom else "MODEL.ZOOM") if photo else ("MODEL.UNDO" if wrong >= 0 else "MODEL.HINT"))
	assist.visible = photo or GameManager.floor_count() < 3
	close.text = GameManager.t("MODEL.DONE" if GameManager.floor_count() == 3 else "MENU.CLOSE")
	for i in options.size():
		var row := floori(i / 2.0)
		var btn := options[i]
		btn.visible = not photo
		btn.disabled = GameManager.seen(GameManager.PIECES[row])
		var mark: bool = (btn.disabled or row == hint) and i % 2 == ANSWERS[row]
		btn.text = ("✓  " if mark else "") + GameManager.t("MODEL.LEFT" if i % 2 == 0 else "MODEL.RIGHT")
		btn.add_theme_color_override("font_disabled_color", UI.AMBER if mark else UI.MUTED)
	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(0, 0, 960, 540), Color("#050e19b3"))
	draw_style_box(UI.panel(Color("#0b1a27f7"), UI.AMBER), Rect2(31, 28, 898, 482))
	var aligned := GameManager.seen("II03.ALIGN")
	var title := ("MODEL.SEE" if photo else "MODEL.BUILD")
	draw_string(face, Vector2(54, 65), GameManager.t(title), HORIZONTAL_ALIGNMENT_LEFT, 560, 21, UI.AMBER)
	var rect := Rect2(54, 83, 592, 333)
	if photo:
		rect = Rect2(176, 78, 608, 342) if not zoom else Rect2(54, 78, 854, 342)
	# The cup lettering shares the photograph's transform, including the reflection.
	var origin := rect.position
	var factor := rect.size / Vector2(1182, 665)
	if photo and not aligned:
		origin.x = rect.end.x
		factor.x *= -1
	draw_set_transform(origin, 0, factor)
	var frame := Rect2(0, 0 if photo else 665, 1182, 665)
	var dest := Rect2(0, 0, 1182, 665)
	if photo and zoom:
		frame = Rect2(0, 142, 1182, 473)
	draw_texture_rect_region(PHOTO, dest, frame)
	if photo:
		var words := GameManager.t("MODEL.MUG").split("|")
		for i in 2:
			var y := (411.0 + 30 * i - frame.position.y) * 665 / frame.size.y
			draw_string(face, Vector2(930, y), words[i], HORIZONTAL_ALIGNMENT_CENTER, 143, 23 if zoom else 20, Color("#363e41"))
	else:
		for row in 3:
			if GameManager.seen(GameManager.PIECES[row]) or wrong == row:
				var slot: Rect2 = SPOTS[row]
				if wrong == row: slot.position.x = 1182 - slot.end.x
				draw_texture_rect_region(ITEMS, slot, CUTS[row], Color("#ffada2") if wrong == row else Color.WHITE)
	draw_set_transform(Vector2.ZERO)
	draw_rect(rect.grow(1), Color("#bfa57c99"), false)
	var status := "MODEL.ALIGNED" if aligned else "MODEL.CUE"
	if not photo:
		for row in 3:
			draw_string(face, Vector2(670, 128 + row * 91), GameManager.t(LABELS[row]), HORIZONTAL_ALIGNMENT_LEFT, 244, 16, UI.AMBER if row == hint else UI.PAPER)
			var color := UI.AMBER if row < GameManager.floor_count() else Color("#385064")
			draw_rect(Rect2(670 + row * 81, 405, 76, 4), color)
		status = "MODEL.WRONG" if wrong >= 0 else "MODEL.COUNT"
	draw_string(face, Vector2(54, 441), GameManager.t(status).replace("{n}", str(GameManager.floor_count())), HORIZONTAL_ALIGNMENT_LEFT, 850, 14, UI.PAPER)
