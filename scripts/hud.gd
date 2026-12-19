extends CanvasLayer

signal phone_closed
signal dialogue_finished
signal line_shown(remaining: int)
signal choice_selected(choice_index: int)

const TYPEWRITER_SPEED := 34.0
const UI := preload("res://scripts/night_ui.gd")
const WorldArt := preload("res://scripts/world_art.gd")
const AudioSettings := preload("res://scripts/audio_settings.gd")

@onready var objective_label: Label = $ObjectivePanel/ObjectiveLabel
@onready var objective_panel: Panel = $ObjectivePanel
@onready var dialogue_panel: Panel = $DialoguePanel
@onready var dialogue_label: Label = $DialoguePanel/DialogLabel
@onready var continue_label: Label = $DialoguePanel/ContinueLabel
@onready var pause_panel: Panel = $PausePanel
@onready var choice_panel: Panel = $ChoicePanel
@onready var reflection_overlay: ColorRect = $ReflectionOverlay
@onready var choice_label: Label = $ChoicePanel/ChoiceLabel
@onready var choice_one: Button = $ChoicePanel/ChoiceOne
@onready var choice_two: Button = $ChoicePanel/ChoiceTwo
@onready var choice_three: Button = $ChoicePanel/ChoiceThree
@onready var buttons: Array[Button] = [choice_one, choice_two, choice_three]
@onready var phone_panel: Panel = $PhonePanel
@onready var phone_title: Label = $PhonePanel/PhoneTitle
@onready var phone_message: Label = $PhonePanel/PhoneMessage
@onready var phone_continue: Label = $PhonePanel/PhoneContinue
@onready var window_mode_button: Button = $PausePanel/WindowModeButton

var dialogue_queue: Array[String] = []
var story_keys: Array = []
var choice_keys: Array[String] = []
var phone_key := ""
var dialogue_active: bool = false
var choice_active: bool = false
var phone_active: bool = false
var typewriter_progress: float = 0.0
var previous_focus: Control
var minimap := preload("res://scripts/minimap.gd").new()
var notes_button := Button.new()
var journal := preload("res://scripts/journal.gd").new()
var model := preload("res://scripts/class_model.gd").new()
var ink := preload("res://scripts/keepsake_ink.gd").new()
var signatures := Control.new()
var skippable := false
var skipped := false
var hint := Label.new()
var tip_key := ""
var tip_seconds := 0.0
var memory_image := TextureRect.new()
var handwriting := Label.new()
var conversation := preload("res://scripts/conversation.gd").new()
var empty_box := StyleBoxEmpty.new()
var prose_box: StyleBox
var choice_box: StyleBox

func memory_frame(index: int) -> void:
	handwriting.hide()
	ink.hide()
	signatures.hide()
	memory_image.visible = index >= 0
	objective_panel.visible = index < 0 and not GameManager.objective.is_empty()
	reflection_overlay.visible = index < 0 and GameManager.reflection_active
	if index >= 0:
		illustration(preload("res://assets/art/memories.png"), index)

func illustration(atlas: Texture2D, index: int) -> void:
	var image := AtlasTexture.new()
	image.atlas = atlas
	var cell := atlas.get_size() / 2
	image.region = Rect2(Vector2(index % 2, floori(index / 2.0)) * cell + Vector2(2, 2), cell - Vector2(4, 4))
	memory_image.texture = image
	memory_image.show()
	objective_panel.hide()
	reflection_overlay.hide()
	signatures.visible = atlas == WorldArt.ROUTES and index == 2
	ink.display(atlas, index)

func _draw_signatures() -> void:
	var graphite := Color("#473b3a")
	var pen := handwriting.get_theme_font("font")
	signatures.draw_string(pen, Vector2(234, 481), "Elias Ward", HORIZONTAL_ALIGNMENT_LEFT, 199, 28, graphite)
	signatures.draw_string(pen, Vector2(610, 479), "Nora", HORIZONTAL_ALIGNMENT_LEFT, 145, 30, graphite)
	var x := 433.0
	for width in [46, 46, 23]:
		var wave := PackedVector2Array()
		for i in 25:
			wave.append(Vector2(x + i * width / 24.0, 471 - sin(i * TAU / 24) * 6))
		signatures.draw_polyline(wave, Color("#315d7d"), 2.5, true)
		x += width + 8

func school_memory(paper: bool) -> void:
	memory_image.show()
	reflection_overlay.hide()
	objective_panel.hide()
	handwriting.visible = paper
	if paper:
		memory_image.texture = preload("res://assets/art/window_seat.png")
		handwriting.text = GameManager.t("II01.WISH")
	else:
		var detail := AtlasTexture.new()
		detail.atlas = preload("res://assets/art/school_days.png")
		detail.region = Rect2(839, 473, 830, 464)
		memory_image.texture = detail

func _ready() -> void:
	_apply_theme()
	prose_box = dialogue_panel.get_theme_stylebox("panel")
	choice_box = choice_panel.get_theme_stylebox("panel")
	add_child(conversation)
	move_child(conversation, dialogue_panel.get_index())
	choice_three.pressed.connect(_select_choice.bind(2))
	get_viewport().size_changed.connect(_layout)
	memory_image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	memory_image.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	memory_image.mouse_filter = Control.MOUSE_FILTER_IGNORE
	memory_image.hide()
	add_child(memory_image)
	move_child(memory_image, 0)
	memory_image.add_child(handwriting)
	memory_image.add_child(ink)
	handwriting.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	handwriting.anchor_left = 0.19
	handwriting.anchor_right = 0.81
	handwriting.anchor_top = 0.55
	handwriting.anchor_bottom = 0.8
	handwriting.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	handwriting.mouse_filter = Control.MOUSE_FILTER_IGNORE
	handwriting.add_theme_font_override("font", UI.font(["Segoe Print", "Comic Sans MS", "DejaVu Serif"]))
	handwriting.add_theme_font_size_override("font_size", 19)
	handwriting.add_theme_color_override("font_color", Color("#44322d"))
	handwriting.hide()
	$ChoicePanel/ChoiceHint.text = "←   /   →      E"
	memory_image.add_child(signatures)
	signatures.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	signatures.mouse_filter = Control.MOUSE_FILTER_IGNORE
	signatures.draw.connect(_draw_signatures)
	signatures.hide()
	add_child(model)
	move_child(model, $PauseShade.get_index())
	notes_button.name = "JournalButton"
	notes_button.focus_mode = Control.FOCUS_NONE
	notes_button.pressed.connect(show_notes)
	UI.button(notes_button)
	notes_button.add_theme_font_override("font", UI.font(["Segoe UI", "DejaVu Sans"], 0, 600))
	notes_button.add_theme_font_size_override("font_size", 10)
	for state in ["normal", "focus", "hover", "pressed"]:
		notes_button.add_theme_stylebox_override(state, StyleBoxEmpty.new())
	notes_button.size = Vector2(82, 20)
	add_child(notes_button)
	add_child(minimap)
	move_child(minimap, notes_button.get_index())
	_layout()
	journal.closed.connect(_close_notes)
	journal.illustration_requested.connect(_journal_art)
	GameManager.language_changed.connect(_translate)
	_translate(false)
	journal.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	journal.hide()
	add_child(journal)
	hint.name = "PlayGuide"
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint.add_theme_font_override("font", UI.font(["Segoe UI", "DejaVu Sans"], 0, 500))
	hint.add_theme_font_size_override("font_size", 13)
	hint.add_theme_color_override("font_color", UI.PAPER)
	var tip_box := UI.panel(Color("#0b1c2adb"), UI.AMBER)
	tip_box.content_margin_left = 13
	tip_box.content_margin_right = 13
	tip_box.content_margin_top = 7
	tip_box.content_margin_bottom = 7
	tip_box.set_corner_radius_all(5)
	hint.add_theme_stylebox_override("normal", tip_box)
	hint.hide()
	add_child(hint)
	$PausePanel/AudioButton.pressed.connect(_open_audio)
	$PausePanel/LoadButton.pressed.connect(func(): preload("res://scripts/save_slots.gd").open(self, $PausePanel/LoadButton))
	if Engine.is_embedded_in_editor():
		window_mode_button.disabled = true
		$PausePanel/MinimizeButton.disabled = true
	dialogue_panel.visible = false
	pause_panel.visible = false
	choice_panel.visible = false
	phone_panel.visible = false
	dialogue_panel.gui_input.connect(_on_dialogue_panel_gui_input)
	phone_panel.gui_input.connect(_on_phone_panel_gui_input)
	DisplayManager.window_mode_changed.connect(_on_window_mode_changed)
	_on_window_mode_changed(DisplayManager.is_fullscreen())
	reflection_overlay.visible = GameManager.reflection_active
	GameManager.objective_changed.connect(_on_objective_changed)
	_on_objective_changed(GameManager.objective)

func _translate(refresh := true) -> void:
	if handwriting.visible:
		handwriting.text = GameManager.t("II01.WISH")
	$ObjectivePanel/ObjectiveTitle.text = GameManager.t("HUD.GOAL")
	$ReflectionOverlay/ModeLabel.text = GameManager.t("HUD.BLUE")
	phone_continue.text = GameManager.t("HUD.CLICK")
	$PausePanel/PauseTitle.text = GameManager.t("MENU.PAUSE")
	var labels := {"Resume": "RESUME", "Minimize": "MIN", "Audio": "SETTINGS", "Save": "SAVE", "Load": "LOAD", "MainMenu": "BACK"}
	for action in labels:
		var key: String = labels[action]
		pause_panel.get_node(action + "Button").text = GameManager.t("MENU." + key)
	_on_window_mode_changed(DisplayManager.is_fullscreen())
	notes_button.text = ("Günlük" if GameManager.language else "Journal") + "  [Tab]"
	notes_button.tooltip_text = GameManager.t("HUD.JOURNAL")
	continue_label.text = GameManager.t("HUD.SKIP" if skippable else "HUD.NEXT")
	if not tip_key.is_empty():
		show_tip(tip_key, tip_seconds)
	if refresh and dialogue_active:
		_refresh_conversation()
		_layout()
	if refresh and get_parent().has_method("_refresh"):
		get_parent()._refresh()
		if memory_image.visible:
			objective_panel.hide()
		if get_viewport().get_camera_2d() and GameManager.state.checkpoint_id == "street":
			get_viewport().get_camera_2d().position_smoothing_enabled = not GameManager.still_mode

func _refresh_conversation() -> void:
	# Keep the same line and callbacks when changing language during a pause.
	if choice_active and not choice_keys.is_empty():
		choice_label.text = conversation.line(GameManager.t(choice_keys[0]), true)
		for i in choice_keys.size() - 1:
			buttons[i].text = GameManager.t(choice_keys[i + 1])
	elif phone_active and not phone_key.is_empty():
		phone_title.text = "03:17  ·  " + GameManager.t("HUD.PHONE")
		phone_message.text = GameManager.t(phone_key)
		typewriter_progress = phone_message.text.length()
		phone_message.visible_characters = -1
	elif story_keys.size() > dialogue_queue.size():
		var at := story_keys.size() - dialogue_queue.size() - 1
		dialogue_label.text = conversation.line(GameManager.t(story_keys[at]))
		for i in dialogue_queue.size():
			dialogue_queue[i] = GameManager.t(story_keys[at + i + 1])
		typewriter_progress = dialogue_label.text.length()
		dialogue_label.visible_characters = -1

func _apply_theme() -> void:
	var prose := UI.font(["Segoe UI", "DejaVu Sans"], 0, 500)
	var book := UI.font(["Georgia", "Constantia", "DejaVu Serif"])
	var small := UI.font(["Consolas", "DejaVu Sans Mono"], 1)
	var blue := Color("#9bdffe")
	for panel: Panel in [pause_panel, choice_panel]:
		panel.add_theme_stylebox_override("panel", UI.panel(Color("#0b1c2ad9"), UI.AMBER))
	for panel: Panel in [objective_panel, dialogue_panel]:
		var glass := UI.panel(Color("#0b1c2ab8" if panel == objective_panel else "#0a1929c0"), Color("#dfb57cce"), 2)
		glass.set_corner_radius_all(5)
		glass.shadow_size = 4
		panel.add_theme_stylebox_override("panel", glass)
	for label: Label in [objective_label, dialogue_label, continue_label, $ObjectivePanel/ObjectiveTitle]:
		label.add_theme_color_override("font_shadow_color", Color("#000816dd"))
		label.add_theme_constant_override("shadow_offset_y", 1)
		label.add_theme_constant_override("shadow_offset_x", 0)
		label.add_theme_constant_override("line_spacing", 2)
	for label: Label in [$ObjectivePanel/ObjectiveTitle, continue_label, phone_continue, phone_title, $ChoicePanel/ChoiceHint, $ReflectionOverlay/ModeLabel]:
		label.add_theme_font_override("font", small)
		label.add_theme_font_size_override("font_size", 11)
		label.add_theme_color_override("font_color", UI.MUTED)
	$ObjectivePanel/ObjectiveTitle.add_theme_color_override("font_color", UI.AMBER)
	$ReflectionOverlay/ModeLabel.add_theme_color_override("font_color", blue)
	$ReflectionOverlay/ModeLabel.add_theme_stylebox_override("normal", UI.panel(UI.INK, blue))
	var phone_box := UI.panel(Color("#0b1a29fa"), Color("#528298"))
	phone_box.set_corner_radius_all(9)
	phone_box.set_border_width_all(1)
	phone_panel.add_theme_stylebox_override("panel", phone_box)
	phone_title.add_theme_color_override("font_color", blue)
	phone_message.add_theme_font_override("font", prose)
	phone_message.add_theme_font_size_override("font_size", 14)
	objective_label.add_theme_font_override("font", prose)
	objective_label.add_theme_font_size_override("font_size", 13)
	$ObjectivePanel/ObjectiveTitle.add_theme_font_size_override("font_size", 9)
	continue_label.add_theme_font_size_override("font_size", 10)
	for label: Label in [dialogue_label, choice_label, $PausePanel/PauseTitle]:
		label.add_theme_font_override("font", book)
		label.add_theme_font_size_override("font_size", 18)
	dialogue_label.add_theme_font_size_override("font_size", 16)
	$PausePanel/PauseTitle.add_theme_color_override("font_color", UI.AMBER)
	for container: Panel in [pause_panel, choice_panel]:
		for child in container.get_children():
			if child is Button:
				UI.button(child)
				child.add_theme_font_override("font", prose)

	choice_label.add_theme_font_size_override("font_size", 16)
	choice_one.add_theme_font_size_override("font_size", 13)
	choice_two.add_theme_font_size_override("font_size", 13)
	choice_three.add_theme_font_size_override("font_size", 13)
	$ChoicePanel/ChoiceHint.add_theme_font_size_override("font_size", 9)

func show_tip(key: String, seconds := 5.5) -> void:
	tip_key = key
	tip_seconds = seconds
	hint.text = GameManager.t(key)
	_place_tip(get_viewport().get_visible_rect().size)

func clear_tip() -> void:
	tip_key = ""
	tip_seconds = 0
	hint.hide()

func _place_tip(viewport: Vector2) -> void:
	var text_size := _measure(hint, 160, minf(viewport.x - 74, 465))
	hint.size = text_size + Vector2(26, 16)
	hint.position = Vector2(roundf((viewport.x - hint.size.x) * 0.5), viewport.y - hint.size.y - 56)

func _measure(label: Label, min_width: float, max_width: float) -> Vector2:
	var font := label.get_theme_font("font")
	var points := label.get_theme_font_size("font_size")
	var single := font.get_string_size(label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, points).x
	var width := clampf(ceilf(single) + 5, min_width, max_width)
	# Reflow at the new width first. Otherwise the previous line's minimum
	# height can push a short reply into the continue prompt.
	label.size.x = width
	var wrapped := font.get_multiline_string_size(label.text, HORIZONTAL_ALIGNMENT_LEFT, width, points)
	# Ask the Label to update its shaping cache too. During a typewriter
	# reveal the rendered line count can lag behind the full text.
	var rows := maxi(label.get_line_count(), roundi(wrapped.y / font.get_height(points)))
	var height := label.get_line_height() + label.get_theme_constant("line_spacing")
	return Vector2(width, rows * height)

func _layout() -> void:
	var viewport := get_viewport().get_visible_rect().size
	var home: bool = GameManager.state.checkpoint_id == "room"
	var goal := _measure(objective_label, 104, minf(211, viewport.x * 0.235))
	objective_panel.size = goal + Vector2(24, 23)
	objective_panel.position = Vector2(roundf((viewport.x - objective_panel.size.x) * 0.60) if home else 15.0, 13)
	$ObjectivePanel/ObjectiveTitle.position = Vector2(12, 3)
	$ObjectivePanel/ObjectiveTitle.size = Vector2(goal.x, 13)
	objective_label.position = Vector2(12, 15)
	objective_label.size = goal
	var lines := _measure(dialogue_label, 268, minf(510, viewport.x * 0.55))
	dialogue_panel.size = lines + Vector2(38, 40)
	dialogue_panel.pivot_offset = dialogue_panel.size * 0.5
	dialogue_panel.position = Vector2(roundf((viewport.x - dialogue_panel.size.x) / 2.0), viewport.y - dialogue_panel.size.y - 22)
	if signatures.visible:
		dialogue_panel.position.y = 16
	dialogue_label.size = lines
	dialogue_label.position = Vector2(19, 11)
	if conversation.visible and not choice_active:
		var width := minf(690, viewport.x * 0.81) - 50
		lines = _measure(dialogue_label, width, width)
		conversation.layout(viewport, dialogue_panel, lines.y + 70)
		dialogue_label.position = Vector2(25, 38 if not conversation.speaker.is_empty() else 22)
		dialogue_label.size = lines
	continue_label.position = Vector2(dialogue_panel.size.x - 225, dialogue_panel.size.y - 22)
	continue_label.size = Vector2(209, 16)
	minimap.position = Vector2(15 if home else viewport.x - minimap.size.x - 15, 13)
	notes_button.position = minimap.position + Vector2(minimap.size.x - notes_button.size.x - 1, 1)
	$ReflectionOverlay/ModeLabel.position.y = notes_button.position.y + notes_button.size.y + 4
	if not tip_key.is_empty():
		_place_tip(viewport)
	if phone_active:
		_layout_phone(viewport)
	if choice_active:
		_layout_choices(viewport)

func _layout_phone(viewport: Vector2) -> void:
	var message := _measure(phone_message, 202, minf(259, viewport.x * 0.3))
	phone_panel.size = message + Vector2(32, 74)
	phone_panel.pivot_offset = phone_panel.size * 0.5
	phone_panel.position = viewport - phone_panel.size - Vector2(20, 22)
	phone_title.position = Vector2(16, 9)
	phone_title.size = Vector2(message.x, 16)
	$PhonePanel/Separator.position = Vector2(16, 31)
	$PhonePanel/Separator.size = Vector2(message.x, 1)
	phone_message.size = message
	phone_message.position = Vector2(16, 40)
	phone_continue.position = Vector2(16, phone_panel.size.y - 23)
	phone_continue.size = Vector2(message.x, 16)

func _layout_choices(viewport: Vector2) -> void:
	if conversation.visible:
		var width := minf(690, viewport.x * 0.81) - 50
		var text_size := _measure(choice_label, width, width)
		conversation.layout(viewport, choice_panel, text_size.y + 101)
		choice_label.position = Vector2(25, 35)
		choice_label.size = text_size
		$ChoicePanel/ChoiceHint.add_theme_font_size_override("font_size", 11)
		$ChoicePanel/ChoiceHint.position = Vector2(width - 90, 13)
		$ChoicePanel/ChoiceHint.size = Vector2(100, 20)
		_layout_buttons(25, choice_panel.size.y - 48, width)
		return
	var content := _measure(choice_label, 354, minf(422, viewport.x * 0.46))
	$ChoicePanel/ChoiceHint.add_theme_font_size_override("font_size", 9)
	var count := 3 if choice_three.visible else 2
	var column := ceilf((content.x + 10) / count) - 10
	for i in count:
		column = maxf(column, buttons[i].get_minimum_size().x)
	var inner := (column + 10) * count - 10
	choice_panel.size = Vector2(inner + 28, content.y + 71)
	choice_panel.position = Vector2(roundf((viewport.x - choice_panel.size.x) * 0.5), viewport.y - choice_panel.size.y - 18)
	if signatures.visible:
		choice_panel.position.y = 16
	choice_label.size = Vector2(inner, content.y)
	choice_label.position = Vector2(14, 7)
	$ChoicePanel/ChoiceHint.position = Vector2(14, content.y + 8)
	$ChoicePanel/ChoiceHint.size = Vector2(inner, 14)
	_layout_buttons(14, content.y + 27, inner)

func _layout_buttons(x: float, y: float, width: float) -> void:
	var count := 3 if choice_three.visible else 2
	var stride := (width + 10) / count
	for i in count:
		buttons[i].size = Vector2(stride - 10, 32)
		buttons[i].position = Vector2(x + stride * i, y)

func _process(delta: float) -> void:
	var free_roam := not GameManager.dialogue_active and not GameManager.paused
	if free_roam and tip_seconds > 0:
		tip_seconds -= delta
		hint.modulate.a = 1.0 if GameManager.still_mode else clampf(tip_seconds * 2, 0, 1)
		if tip_seconds <= 0:
			clear_tip()
	hint.visible = free_roam and tip_seconds > 0
	notes_button.visible = free_roam
	minimap.visible = free_roam and GameManager.minimap_enabled
	objective_panel.visible = not model.visible and not conversation.visible and not memory_image.visible and not GameManager.objective.is_empty()
	$ReflectionOverlay/ModeLabel.visible = not GameManager.minimap_enabled
	notes_button.modulate = Color.WHITE if GameManager.minimap_enabled else Color("#ffe4ba")
	if not dialogue_active or GameManager.paused or choice_active:
		return
	if phone_active:
		typewriter_progress = minf(typewriter_progress + TYPEWRITER_SPEED * delta, float(phone_message.text.length()))
		phone_message.visible_characters = int(typewriter_progress)
		phone_continue.visible = phone_message.visible_characters >= phone_message.text.length()
		return
	typewriter_progress = minf(typewriter_progress + TYPEWRITER_SPEED * delta, float(dialogue_label.text.length()))
	dialogue_label.visible_characters = int(typewriter_progress)
	continue_label.visible = dialogue_label.visible_characters >= dialogue_label.text.length()

func say(keys: Array, after := Callable(), can_skip := false) -> void:
	var lines := []
	for key in keys:
		lines.append(GameManager.t(key))
	if after.is_valid():
		dialogue_finished.connect(after, CONNECT_ONE_SHOT)
	skippable = can_skip
	skipped = false
	continue_label.text = GameManager.t("HUD.SKIP" if can_skip else "HUD.NEXT")
	show_dialogue(lines, keys)

func ask(question: String, first: String, second: String, after: Callable, third := "") -> void:
	choice_selected.connect(after, CONNECT_ONE_SHOT)
	var options := [GameManager.t(first), GameManager.t(second)]
	if not third.is_empty():
		options.append(GameManager.t(third))
	show_choices(GameManager.t(question), options, question)
	choice_keys = [question, first, second]
	if not third.is_empty():
		choice_keys.append(third)

func _close_notes() -> void:
	journal.hide()
	GameManager.dialogue_active = false

func _journal_art(entry: String) -> void:
	_close_notes()
	if entry == "J.ROUTE":
		open_map(true)
	else:
		illustration(ink.Story.PAPER if entry == "J.STRIP" else ink.Story.DETAILS, 1)
		say([entry], _return_to_page.bind(entry))

func _return_to_page(entry: String) -> void:
	memory_frame(-1)
	show_notes()
	journal._select(journal.entries.find(entry))

func open_map(from_journal := false) -> void:
	illustration(WorldArt.ROUTES, 2)
	ask("II04.TURN", "II04.FLIP", "II04.KEEP", _map_choice.bind(from_journal))

func _map_choice(answer: int, from_journal: bool) -> void:
	if answer == 0:
		illustration(WorldArt.ROUTES, 3)
		Sound.play("page")
		say(["II04.ROOMS", "II04.EVENING", "II04.PIANO", "II04.DREAM"], _put_away_map.bind(true, from_journal))
	else:
		_put_away_map(false, from_journal)

func _put_away_map(read_back: bool, from_journal: bool) -> void:
	memory_frame(-1)
	if read_back:
		GameManager.record("II04.PAGE")
	if from_journal:
		_return_to_page("J.ROUTE")

func show_notes() -> void:
	if GameManager.paused or GameManager.dialogue_active:
		return
	clear_tip()
	GameManager.dialogue_active = true
	journal.open()

func _input(event: InputEvent) -> void:
	if GameManager.paused:
		return
	if model.visible:
		var focus := get_viewport().gui_get_focus_owner()
		if event.is_action_pressed("pause"):
			toggle_pause()
		elif event.is_action_pressed("back"):
			model.finish()
		elif event.is_action_pressed("reflect"):
			model.change_view()
		elif event.is_action_pressed("interact") and focus is Button and model.is_ancestor_of(focus) and not focus.disabled:
			focus.pressed.emit()
		else:
			return
		get_viewport().set_input_as_handled()
		return
	if journal.visible:
		if event.is_action_pressed("journal") or event.is_action_pressed("back") or event.is_action_pressed("pause"):
			_close_notes()
		elif event.is_action_pressed("interact") and journal.route.has_focus():
			journal.route.pressed.emit()
		elif event.is_action_pressed("interact") and journal.guide.has_focus():
			journal.guide.pressed.emit()
		elif event.is_action_pressed("ui_left") or event.is_action_pressed("move_left"):
			journal.step(-1)
		elif event.is_action_pressed("ui_right") or event.is_action_pressed("move_right") or event.is_action_pressed("interact"):
			journal.step(1)
		elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_RIGHT:
			_close_notes()
		elif event is InputEventMouseButton and event.pressed and event.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN] and not journal.index_scroll.get_global_rect().has_point(event.position):
			journal.step(-1 if event.button_index == MOUSE_BUTTON_WHEEL_UP else 1)
		else:
			return
		get_viewport().set_input_as_handled()
		return
	if phone_active and (event.is_action_pressed("back") or event.is_action_pressed("phone")):
		phone_message.visible_characters = -1
		_advance_phone_message()
	elif skippable and dialogue_active and event.is_action_pressed("skip_scene"):
		skipped = true
		dialogue_queue.clear()
		_show_next_line()
	elif not GameManager.dialogue_active and event.is_action_pressed("journal"):
		show_notes()
	elif not GameManager.dialogue_active and event.is_action_pressed("phone"):
		if GameManager.has_item("phone"):
			var message := "I06.PASS2" if GameManager.seen("I06.PASS2") else ("I04.VOICE" if GameManager.reflection_unlocked else "HUD.NO_MSG")
			if GameManager.seen("II07.SECOND"):
				message = "II07.SECOND"
			show_story_phone(message)
		else:
			say(["HUD.NO_PHONE"])
	else:
		return
	get_viewport().set_input_as_handled()

func _unhandled_input(event: InputEvent) -> void:
	if journal.visible or (model.visible and not GameManager.paused):
		return
	if event.is_action_pressed("pause"):
		toggle_pause()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("reflect") and GameManager.reflection_unlocked and not dialogue_active and not GameManager.paused:
		GameManager.reflection_active = not GameManager.reflection_active
		reflection_overlay.visible = GameManager.reflection_active
		Sound.play("echo", 0.82 if GameManager.reflection_active else 1.15)
		Sound.update_mix()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("interact") and dialogue_active and not GameManager.paused:
		# The final reply can replace the scene and detach this canvas immediately.
		get_viewport().set_input_as_handled()
		if phone_active:
			_advance_phone_message()
			return
		if choice_active:
			_select_choice(2 if choice_three.has_focus() else (1 if choice_two.has_focus() else 0))
			return
		_advance_dialogue_input()

func _on_objective_changed(value: String) -> void:
	objective_label.text = value
	_layout()
	objective_panel.visible = value != "" and not memory_image.visible

func show_dialogue(lines: Array, keys := []) -> void:
	story_keys = keys.duplicate()
	conversation.begin(keys)
	dialogue_panel.add_theme_stylebox_override("panel", empty_box if conversation.visible else prose_box)
	phone_active = false
	phone_panel.visible = false
	choice_active = false
	choice_panel.visible = false
	dialogue_queue.clear()
	for line in lines:
		dialogue_queue.append(str(line))
	dialogue_active = not dialogue_queue.is_empty()
	GameManager.dialogue_active = dialogue_active
	if not dialogue_active:
		conversation.hide()
		dialogue_panel.visible = false
		dialogue_finished.emit()
		return
	dialogue_panel.visible = true
	if conversation.visible or GameManager.still_mode:
		dialogue_panel.scale = Vector2.ONE
		_show_next_line()
		return
	dialogue_panel.scale = Vector2(0.985, 0.985)
	var entrance := create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	entrance.tween_property(dialogue_panel, "scale", Vector2.ONE, 0.16).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_show_next_line()

func _show_next_line() -> void:
	if dialogue_queue.is_empty():
		skippable = false
		dialogue_active = false
		GameManager.dialogue_active = false
		dialogue_panel.visible = false
		conversation.hide()
		dialogue_finished.emit()
		return
	dialogue_label.visible_characters = -1
	dialogue_label.text = conversation.line(dialogue_queue.pop_front())
	_layout()
	line_shown.emit(dialogue_queue.size())
	dialogue_label.visible_characters = -1 if GameManager.still_mode else 0
	typewriter_progress = float(dialogue_label.text.length()) if GameManager.still_mode else 0.0
	continue_label.visible = false

func advance_dialogue() -> void:
	_show_next_line()

func _advance_dialogue_input() -> void:
	if dialogue_label.visible_characters >= 0 and dialogue_label.visible_characters < dialogue_label.text.length():
		dialogue_label.visible_characters = -1
		typewriter_progress = float(dialogue_label.text.length())
		continue_label.visible = true
	else:
		advance_dialogue()

func show_story_phone(key: String) -> void:
	show_phone_message(GameManager.t("HUD.PHONE"), GameManager.t(key))
	phone_key = key

func show_phone_message(sender: String, message: String) -> void:
	conversation.hide()
	phone_key = ""
	dialogue_queue.clear()
	choice_active = false
	choice_panel.visible = false
	dialogue_active = true
	phone_active = true
	GameManager.dialogue_active = true
	dialogue_panel.visible = false
	phone_title.text = "03:17  ·  " + sender
	phone_message.text = message
	phone_message.visible_characters = -1 if GameManager.still_mode else 0
	phone_continue.visible = false
	typewriter_progress = float(message.length()) if GameManager.still_mode else 0.0
	_layout_phone(get_viewport().get_visible_rect().size)
	phone_panel.visible = true
	phone_panel.scale = Vector2(0.97, 0.97)
	var entrance := create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	entrance.tween_property(phone_panel, "scale", Vector2.ONE, 0.16).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

func _advance_phone_message() -> void:
	if phone_message.visible_characters >= 0 and phone_message.visible_characters < phone_message.text.length():
		phone_message.visible_characters = -1
		typewriter_progress = float(phone_message.text.length())
		phone_continue.visible = true
		return
	phone_active = false
	dialogue_active = false
	GameManager.dialogue_active = false
	phone_panel.visible = false
	phone_closed.emit()

func _on_phone_panel_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed and phone_active and not GameManager.paused:
		_advance_phone_message()
		get_viewport().set_input_as_handled()

func _on_dialogue_panel_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed and dialogue_active and not phone_active and not choice_active and not GameManager.paused:
		get_viewport().set_input_as_handled()
		_advance_dialogue_input()

func show_choices(question: String, choices: Array, question_key := "") -> void:
	choice_keys.clear()
	if choices.size() not in [2, 3]:
		push_error("The choice panel requires two or three choices.")
		return
	conversation.begin([question_key] if not question_key.is_empty() else [])
	choice_panel.add_theme_stylebox_override("panel", empty_box if conversation.visible else choice_box)
	choice_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT if conversation.visible else HORIZONTAL_ALIGNMENT_CENTER
	choice_active = true
	phone_active = false
	dialogue_active = true
	GameManager.dialogue_active = true
	choice_label.text = conversation.line(question, true)
	choice_three.visible = choices.size() == 3
	choice_two.focus_neighbor_right = NodePath("../ChoiceThree") if choice_three.visible else NodePath("../ChoiceTwo")
	for i in choices.size():
		buttons[i].text = choices[i]
	_layout_choices(get_viewport().get_visible_rect().size)
	choice_panel.visible = true
	choice_one.grab_focus()

func _on_choice_one_pressed() -> void:
	_select_choice(0)

func _on_choice_two_pressed() -> void:
	_select_choice(1)

func _select_choice(choice_index: int) -> void:
	if not choice_active or GameManager.paused or not buttons[choice_index].visible:
		return
	choice_active = false
	dialogue_active = false
	GameManager.dialogue_active = false
	choice_panel.visible = false
	conversation.hide()
	choice_selected.emit(choice_index)

func toggle_pause() -> void:
	if not GameManager.paused:
		previous_focus = get_viewport().gui_get_focus_owner()
	GameManager.paused = not GameManager.paused
	get_tree().paused = GameManager.paused
	Sound.update_mix()
	$PauseShade.visible = GameManager.paused
	choice_panel.visible = choice_active and not GameManager.paused
	pause_panel.visible = GameManager.paused
	if GameManager.paused:
		$PausePanel/SaveButton.text = GameManager.t("MENU.SAVE")
		$PausePanel/ResumeButton.grab_focus()
	elif is_instance_valid(previous_focus) and previous_focus.is_visible_in_tree():
		previous_focus.grab_focus()

func _open_audio() -> void:
	AudioSettings.open(self, $PausePanel/AudioButton)

func _on_resume_pressed() -> void:
	toggle_pause()

func _on_window_mode_pressed() -> void:
	DisplayManager.toggle_fullscreen()

func _on_minimize_pressed() -> void:
	DisplayManager.minimize_window()

func _on_window_mode_changed(is_fullscreen: bool) -> void:
	if is_instance_valid(window_mode_button):
		window_mode_button.text = GameManager.t("MENU.WINDOW" if is_fullscreen else "MENU.FULL")

func _on_save_pressed() -> void:
	preload("res://scripts/save_slots.gd").open(self, $PausePanel/SaveButton, true)

func _on_main_menu_pressed() -> void:
	get_tree().paused = false
	GameManager.paused = false
	GameManager.dialogue_active = false
	GameManager.reflection_active = false
	GameManager.change_scene("res://scenes/main_menu.tscn")
