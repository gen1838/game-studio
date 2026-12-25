class_name UiSettings
extends UiMenu
## Settings: groups on the left, their rows on the right, one sentence about the chosen row below.
## Every change counts at once and is saved on leaving.

const LISTEN_SECONDS := 6.0

var _group := "help"
var _group_buttons: Dictionary[String, Button] = {}
var _rows: VBoxContainer = null
var _scroll: ScrollContainer = null
var _about: Label = null
var _listening: UiRow = null
var _left := 0.0
var _in_rows := false


func build() -> void:
	_group_buttons.clear()
	_listening = null
	var shade := ColorRect.new()
	shade.color = UiLook.SHADE
	shade.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(shade)
	var panel := PanelContainer.new()
	panel.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	panel.offset_left = 34.0
	panel.offset_right = -34.0
	panel.offset_top = 24.0
	panel.offset_bottom = -28.0
	add_child(panel)
	var across := HBoxContainer.new()
	across.add_theme_constant_override(&"separation", 40)
	panel.add_child(across)
	var left := VBoxContainer.new()
	left.add_theme_constant_override(&"separation", 9)
	left.custom_minimum_size.x = 200.0 * lerpf(1.0, UiLook.text_scale, 0.6)
	across.add_child(left)
	left.add_child(UiLetters.make(UiText.of("settings"), 26.0))
	left.add_child(gap(6.0))
	for group: Array in Options.GROUPS:
		var called: String = group[0]
		var made := button(group[1], func() -> void: _enter_rows(called))
		made.focus_entered.connect(func() -> void: _show_group(called))
		left.add_child(made)
		_group_buttons[called] = made
	var push := gap(0.0)
	push.size_flags_vertical = SIZE_EXPAND_FILL
	left.add_child(push)
	left.add_child(button(UiText.of("back"), back))
	first = _group_buttons[_group]

	var right := VBoxContainer.new()
	right.size_flags_horizontal = SIZE_EXPAND_FILL
	right.add_theme_constant_override(&"separation", 12)
	across.add_child(right)
	_scroll = ScrollContainer.new()
	_scroll.size_flags_vertical = SIZE_EXPAND_FILL
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.follow_focus = true
	right.add_child(_scroll)
	var inset := MarginContainer.new()
	inset.size_flags_horizontal = SIZE_EXPAND_FILL
	for side: String in ["margin_top", "margin_bottom"]:
		inset.add_theme_constant_override(side, 6)
	inset.add_theme_constant_override(&"margin_left", 34)
	inset.add_theme_constant_override(&"margin_right", 14)
	_scroll.add_child(inset)
	_rows = VBoxContainer.new()
	_rows.add_theme_constant_override(&"separation", 8)
	inset.add_child(_rows)
	_about = label("", UiLook.SMALL, 300.0)
	_about.custom_minimum_size.y = UiLook.size(UiLook.SMALL) * 2.9
	_about.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_about.size_flags_horizontal = SIZE_EXPAND_FILL
	var foot := HBoxContainer.new()
	foot.add_theme_constant_override(&"separation", 24)
	right.add_child(foot)
	foot.add_child(_about)
	foot.add_child(hints([[&"ui_accept", UiText.of("change")], [&"ui_cancel", UiText.of("back")]]))
	_show_group(_group, true)


func _ready() -> void:
	super()
	UiDevice.current.changed.connect(func() -> void:
		if _group == "buttons" and _listening == null and is_visible_in_tree():
			_show_group("buttons", true)
			if _in_rows:
				_enter_rows("buttons"))


func _show_group(group: String, again := false) -> void:
	_in_rows = false
	if group == _group and not again and _rows.get_child_count() > 0:
		_about.text = ""
		return
	_group = group
	first = _group_buttons[group]
	# The open group keeps a mark while the focus is in its rows.
	for each: String in _group_buttons:
		if each == group:
			_group_buttons[each].add_theme_stylebox_override(&"normal", UiPaper.tag(UiLook.METAL, 1))
		else:
			_group_buttons[each].remove_theme_stylebox_override(&"normal")
	for child: Node in _rows.get_children():
		_rows.remove_child(child)
		child.queue_free()
	_about.text = ""
	if group == "buttons":
		_rows.add_child(label(UiText.of("for_pad" if UiDevice.pad else "for_keys"), UiLook.SMALL))
		for action: StringName in (Options.PAD_ACTIONS if UiDevice.pad else Options.KEY_ACTIONS):
			_add(UiRow.binding(action, UiDevice.pad), UiText.of("bind_about"))
		var reset := button(UiText.of("bind_reset"), func() -> void:
			Options.reset_buttons()
			_refresh_glyphs()
			_about.text = UiText.of("bind_reset_done"))
		_rows.add_child(reset)
	else:
		for key: String in Options.ALL:
			if Options.ALL[key][0] == group:
				_add(UiRow.setting(key), Options.ALL[key][4])
	_scroll.scroll_vertical = 0


func _add(row: UiRow, about: String) -> void:
	row.focus_entered.connect(func() -> void:
		_in_rows = true
		_about.text = about)
	row.changed.connect(_changed)
	row.chosen.connect(func(_action: String) -> void: _listen(row))
	# Left and right belong to the value, so B or the group list is the way out.
	row.focus_neighbor_left = NodePath(".")
	row.focus_neighbor_right = NodePath(".")
	_rows.add_child(row)


func _enter_rows(group: String) -> void:
	_show_group(group, false)
	for row: Node in _rows.get_children():
		if row is UiRow:
			row.grab_focus()
			return


func _changed(key: String) -> void:
	Options.apply(get_tree())
	# "Gentle" moves other rows, and they move it.
	for row: Node in _rows.get_children():
		if row is UiRow:
			row.refresh()
	if key in ["window", "vsync"]:
		Options.apply_window()
	if key == "text_size":
		var at := get_viewport().gui_get_focus_owner().get_index()
		rebuild()
		(_rows.get_child(at) as Control).grab_focus.call_deferred()


## The shoulder buttons and Page Up and Down turn to the group before or after.
func _unhandled_input(event: InputEvent) -> void:
	super(event)
	if not on_top or _listening != null or not event.is_pressed() or event.is_echo():
		return
	var by := 0
	if event is InputEventJoypadButton:
		by = {JOY_BUTTON_LEFT_SHOULDER: -1, JOY_BUTTON_RIGHT_SHOULDER: 1}.get(event.button_index, 0)
	elif event is InputEventKey:
		by = {KEY_PAGEUP: -1, KEY_PAGEDOWN: 1}.get(event.keycode, 0)
	if by != 0:
		var names: Array = _group_buttons.keys()
		_group_buttons[names[posmod(names.find(_group) + by, names.size())]].grab_focus()


func back() -> void:
	if _in_rows:
		_group_buttons[_group].grab_focus()
		return
	Game.save()
	super()


# A new button for an action

func _listen(row: UiRow) -> void:
	_listening = row
	_left = LISTEN_SECONDS
	row.listening = true


func _process(delta: float) -> void:
	super(delta)
	if _listening != null:
		_left -= delta
		_about.text = UiText.of("bind_wait_pad" if UiDevice.pad else "bind_wait") % ceili(_left)
		if _left <= 0.0:
			_stop_listening(UiText.of("bind_late"))


func _input(event: InputEvent) -> void:
	if _listening == null:
		return
	if event is InputEventMouseMotion or event is InputEventAction:
		return
	get_viewport().set_input_as_handled()
	if event.is_echo() or _left > LISTEN_SECONDS - 0.05:
		return
	if event is InputEventKey and event.pressed and event.physical_keycode == KEY_ESCAPE:
		_stop_listening(UiText.of("bind_kept"))
		return
	var pad := UiDevice.pad
	var good: bool = event is InputEventJoypadButton and event.pressed or event is InputEventJoypadMotion and event.axis >= JOY_AXIS_TRIGGER_LEFT and event.axis_value > 0.6
	if not pad:
		good = event is InputEventKey and event.pressed or event is InputEventMouseButton and event.pressed
	if not good:
		return
	var action := _listening.action
	var kept: InputEvent = event.duplicate()
	kept.device = -1
	if kept is InputEventJoypadMotion:
		kept.axis_value = 1.0
	var other := Options.rebind(action, kept)
	_refresh_glyphs()
	_stop_listening(UiText.of("bind_done") if other.is_empty() else UiText.of("bind_swapped") % UiText.of(String(other)))


func _stop_listening(words: String) -> void:
	_listening.listening = false
	_listening = null
	_about.text = words


func _refresh_glyphs() -> void:
	for row: Node in _rows.get_children():
		if row is UiRow and row._glyph != null:
			row._glyph.refresh()
			row.queue_redraw()
