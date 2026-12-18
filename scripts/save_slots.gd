extends "res://scripts/menu_overlay.gd"

var writing := false
var slots: Array[Button] = []
var status: Label
var controls := HBoxContainer.new()
var confirm: Button
var cancel: Button
var pending := -1
var deleting := false
var delete_buttons: Array[Button] = []

static func open(host: Node, button: Button, saving := false) -> void:
	var dialog = new()
	dialog.name = "SaveSlots"
	dialog.writing = saving
	dialog.present(host, button)

func _ready() -> void:
	super()
	title.text = GameManager.t("MENU.SAVE" if writing else "MENU.LOAD")
	status = caption("", 14, UI.MUTED)
	layout.add_child(status)
	var list := VBoxContainer.new()
	list.add_theme_constant_override("separation", 5)
	layout.add_child(list)
	for i in SaveSystem.SLOT_COUNT:
		var button := make_button("Slot%d" % i)
		button.custom_minimum_size.y = 44
		button.pressed.connect(_select.bind(i))
		var entry := HBoxContainer.new()
		entry.add_theme_constant_override("separation", 7)
		list.add_child(entry)
		entry.add_child(button)
		slots.append(button)
		var erase := make_button("Delete%d" % i)
		erase.text = GameManager.t("MENU.DELETE")
		erase.size_flags_horizontal = Control.SIZE_SHRINK_END
		erase.custom_minimum_size = Vector2(74, 44)
		erase.add_theme_color_override("font_color", Color("#efac99"))
		erase.pressed.connect(_delete.bind(i))
		entry.add_child(erase)
		delete_buttons.append(erase)
		var row := HBoxContainer.new()
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		button.add_child(row)
		row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 14)
		for column in 3:
			var cell := caption("", 15, UI.AMBER if column == 0 else UI.PAPER)
			cell.name = ["Slot", "Place", "Time"][column]
			cell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			cell.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			if column == 2:
				cell.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
				cell.add_theme_font_override("font", mono)
				cell.add_theme_font_size_override("font_size", 13)
			row.add_child(cell)
		row.name = "Details"
	layout.add_child(controls)
	confirm = make_button("Confirm")
	cancel = make_button("Cancel")
	confirm.text = GameManager.t("MENU.YES")
	cancel.text = GameManager.t("MENU.CANCEL")
	controls.add_child(cancel)
	controls.add_child(confirm)
	cancel.pressed.connect(_cancel)
	confirm.pressed.connect(_apply)
	layout.add_child(done)
	_refresh()

func _refresh(focus := -1) -> void:
	pending = -1
	deleting = false
	confirm.text = GameManager.t("MENU.YES")
	controls.hide()
	done.show()
	status.text = GameManager.t("MENU.SLOT_HELP" if writing else "MENU.PICK")
	for i in slots.size():
		var info := SaveSystem.slot_info(i)
		var row := slots[i].get_node("Details")
		row.get_node("Slot").text = GameManager.t("MENU.AUTO") if i == 0 else GameManager.t("MENU.SLOT") % i
		var bad := SaveSystem.slot_exists(i)
		delete_buttons[i].disabled = not bad
		delete_buttons[i].focus_mode = Control.FOCUS_ALL if bad else Control.FOCUS_NONE
		delete_buttons[i].mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if bad else Control.CURSOR_ARROW
		delete_buttons[i].modulate.a = 1.0 if bad else 0.32
		var place := GameManager.t("MENU.BAD" if bad else "MENU.EMPTY")
		if not info.is_empty():
			place = GameManager.t("LOC." + info.place)
			if info.backup:
				place += "  ·  " + GameManager.t("MENU.RESTORE")
		row.get_node("Place").text = place
		row.get_node("Time").text = info.get("stamp", "")
		var locked := (i == 0) if writing else info.is_empty()
		slots[i].disabled = locked
		slots[i].focus_mode = Control.FOCUS_NONE if locked else Control.FOCUS_ALL
		slots[i].mouse_default_cursor_shape = Control.CURSOR_ARROW if locked else Control.CURSOR_POINTING_HAND
		slots[i].modulate = Color(1, 1, 1, 0.6 if locked else 1.0)
		if not locked and focus < 0:
			focus = i
	if focus >= 0 and not slots[focus].disabled:
		slots[focus].grab_focus()
	else:
		done.grab_focus()

func _select(slot: int) -> void:
	if pending >= 0 or slots[slot].disabled:
		return
	pending = slot
	if writing and not SaveSystem.slot_exists(slot):
		_apply()
		return
	if not writing and not GameManager.paused:
		_apply()
		return
	status.text = (GameManager.t("MENU.REPLACE") % slot) if writing else GameManager.t("MENU.RELOAD")
	_request_confirmation(slot)

func _delete(slot: int) -> void:
	if pending >= 0 or not SaveSystem.slot_exists(slot):
		return
	pending = slot
	deleting = true
	var label := GameManager.t("MENU.AUTO") if slot == 0 else GameManager.t("MENU.SLOT") % slot
	status.text = GameManager.t("MENU.DELETE_ASK") % label
	confirm.text = GameManager.t("MENU.DELETE")
	_request_confirmation(slot)

func _request_confirmation(slot: int) -> void:
	for i in slots.size():
		delete_buttons[i].disabled = true
		delete_buttons[i].focus_mode = Control.FOCUS_NONE
		slots[i].disabled = true
		slots[i].focus_mode = Control.FOCUS_NONE
		slots[i].modulate.a = 1.0 if i == slot else 0.5
	done.hide()
	controls.show()
	cancel.grab_focus()

func _apply() -> void:
	var slot := pending
	if slot < 0:
		return
	if deleting:
		var removed := SaveSystem.delete_slot(slot)
		_refresh(slot)
		status.text = GameManager.t("MENU.DELETED" if removed else "MENU.DELETE_FAILED")
	elif writing:
		var player := get_tree().get_first_node_in_group("player") as CharacterBody2D
		var success := player != null and SaveSystem.save_manual(slot, player.position)
		_refresh(slot)
		status.text = (GameManager.t("MENU.SLOT") % slot) + "  ·  " + GameManager.t("MENU.SAVED" if success else "MENU.FAILED")
	elif SaveSystem.load_game(slot):
		GameManager.change_scene(GameManager.current_scene_path)
	else:
		_refresh(slot)
		status.text = GameManager.t("MENU.ERROR")

func _cancel() -> void:
	_refresh(pending)

func _close() -> void:
	if pending >= 0:
		_cancel()
	else:
		super()
