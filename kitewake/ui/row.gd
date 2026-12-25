class_name UiRow
extends Control
## One setting. Left and right change it, accept goes to the next value, the mouse uses the two arrows or
## the bar. The same control for choices, on and off, and amounts, so there is one thing to learn.

signal changed(key: String)
signal chosen(key: String)

var key := ""
## For the buttons page: shows this action's button instead of a value.
var action: StringName = &""
var listening := false:
	set(to):
		listening = to
		if _glyph != null:
			_glyph.visible = not to
		queue_redraw()

var _choices: Array = []
var _glyph: UiGlyph = null


static func setting(for_key: String) -> UiRow:
	var made := UiRow.new()
	made.key = for_key
	made._choices = Options.ALL[for_key][3]
	if Options.ALL[for_key][2] is bool:
		made._choices = [[false, "Off"], [true, "On"]]
	made._common()
	return made


static func binding(for_action: StringName, pad: bool) -> UiRow:
	var made := UiRow.new()
	made.action = for_action
	made._glyph = UiGlyph.make(for_action, 32.0, "pad" if pad else "key")
	made._glyph.whole = false
	made._glyph.refresh()
	made.add_child(made._glyph)
	made._common()
	return made


func _common() -> void:
	focus_mode = FOCUS_ALL
	custom_minimum_size.y = maxf(46.0, UiLook.size(UiLook.BODY) * 1.36 + 16.0)
	size_flags_horizontal = SIZE_EXPAND_FILL
	mouse_entered.connect(func() -> void: grab_focus())
	focus_entered.connect(queue_redraw)
	focus_exited.connect(queue_redraw)
	resized.connect(queue_redraw)
	# Another row may have changed this value while the row was covered.
	visibility_changed.connect(refresh)


## Shows and says the value as it is now.
func refresh() -> void:
	if action.is_empty():
		accessibility_name = "%s: %s" % [title(), shown()]
	queue_redraw()


func title() -> String:
	return UiText.of(String(action)) if not action.is_empty() else Options.ALL[key][1]


func is_amount() -> bool:
	return _choices.size() == 3 and not _choices[0] is Array


func shown() -> String:
	var value: Variant = Options.value(key)
	if is_amount():
		return "%d%%" % roundi(float(value) * 100.0)
	for choice: Array in _choices:
		if choice[0] == value:
			return choice[1]
	return str(value)


## Moves the value. `around`: after the last comes the first.
func move(by: int, around: bool) -> void:
	if not action.is_empty():
		return
	var value: Variant = Options.value(key)
	if is_amount():
		value = snappedf(clampf(float(value) + by * _choices[2], _choices[0], _choices[1]), 0.01)
	else:
		var at := 0
		for i: int in _choices.size():
			if _choices[i][0] == value:
				at = i
		at = posmod(at + by, _choices.size()) if around else clampi(at + by, 0, _choices.size() - 1)
		value = _choices[at][0]
	_put(value)


func _put(value: Variant) -> void:
	if value != Options.value(key):
		Options.put(key, value)
		refresh()
		changed.emit(key)


func _gui_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ui_left", not action.is_empty() or is_amount()):
		move(-1, false)
		accept_event()
	elif event.is_action_pressed(&"ui_right", not action.is_empty() or is_amount()):
		move(1, false)
		accept_event()
	elif event.is_action_pressed(&"ui_accept"):
		accept_event()
		if action.is_empty():
			move(1, not is_amount())
		else:
			chosen.emit(String(action))
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		if not action.is_empty():
			chosen.emit(String(action))
			return
		var area := _area()
		var x: float = event.position.x
		if x < area.position.x + 40.0 and x > area.position.x - 6.0:
			move(-1, false)
		elif x > area.end.x - 40.0:
			move(1, false)
		elif is_amount() and x > area.position.x:
			_drag(x)
		elif x > area.position.x:
			move(1, true)
	elif event is InputEventMouseMotion and event.button_mask & MOUSE_BUTTON_MASK_LEFT and is_amount():
		var area := _area()
		if event.position.x > area.position.x + 40.0 and event.position.x < area.end.x - 40.0:
			_drag(event.position.x)


func _drag(x: float) -> void:
	var bar := _bar()
	var part := clampf(inverse_lerp(bar.position.x, bar.end.x, x), 0.0, 1.0)
	_put(snappedf(lerpf(_choices[0], _choices[1], part), _choices[2]))


## Where the value and its arrows are.
func _area() -> Rect2:
	var wide := minf(330.0 * lerpf(1.0, UiLook.text_scale, 0.7), size.x * 0.5)
	return Rect2(size.x - wide - 8.0, 0.0, wide, size.y)


func _bar() -> Rect2:
	var area := _area()
	return Rect2(area.position.x + 44.0, size.y * 0.5 - 5.0, area.size.x - 88.0 - 74.0 * UiLook.text_scale, 10.0)


func _draw() -> void:
	var here := has_focus()
	var paper := UiPaper.tag(UiLook.FOCUS if here else UiLook.PLATE, 11 + get_index() % 5)
	paper.shadow = 0.0
	paper.outline = UiLook.BORDER_FOCUS if here else 2.0
	paper.flag = here
	draw_style_box(paper, Rect2(Vector2.ZERO, size))
	var font := UiLook.font()
	var high := UiLook.size(UiLook.BODY)
	var base := (size.y + font.get_ascent(high) - font.get_descent(high)) * 0.5
	var area := _area()
	draw_string(font, Vector2(18.0, base), title(), HORIZONTAL_ALIGNMENT_LEFT, area.position.x - 24.0, high, UiLook.INK)
	if not action.is_empty():
		if listening:
			draw_string(font, Vector2(area.position.x, base), UiText.of("bind_press"), HORIZONTAL_ALIGNMENT_CENTER, area.size.x, high, UiLook.INK)
		elif _glyph != null:
			_glyph.position = Vector2(area.get_center().x - _glyph.custom_minimum_size.x * 0.5, (size.y - _glyph.tall) * 0.5)
			_glyph.size = _glyph.custom_minimum_size
		return
	var value: Variant = Options.value(key)
	var at_first: bool = is_equal_approx(value, _choices[0]) if is_amount() else value == _choices[0][0]
	var at_last: bool = is_equal_approx(value, _choices[1]) if is_amount() else value == _choices[-1][0]
	for way: int in [-1, 1]:
		var ended := at_first if way < 0 else at_last
		var tip := Vector2(area.position.x + 14.0 if way < 0 else area.end.x - 14.0, size.y * 0.5)
		var shape := PackedVector2Array([tip, tip + Vector2(-way * 13.0, -10.0), tip + Vector2(-way * 13.0, 10.0)])
		if ended:
			UiLook.piece(self, shape, Color.TRANSPARENT, 1.5, Color(UiLook.INK, 0.5))
		else:
			draw_colored_polygon(shape, UiLook.INK)
	if is_amount():
		var bar := _bar()
		var part := inverse_lerp(_choices[0], _choices[1], float(value))
		draw_rect(bar, Color(UiLook.INK, 0.2))
		draw_rect(Rect2(bar.position, Vector2(bar.size.x * part, bar.size.y)), UiLook.INK)
		draw_rect(bar, UiLook.INK, false, 2.0)
		draw_circle(Vector2(bar.position.x + bar.size.x * part, size.y * 0.5), 10.0, UiLook.INK, true, -1.0, true)
		draw_circle(Vector2(bar.position.x + bar.size.x * part, size.y * 0.5), 6.0, UiLook.LIGHT, true, -1.0, true)
		draw_string(font, Vector2(bar.end.x + 10.0, base), shown(), HORIZONTAL_ALIGNMENT_RIGHT, area.end.x - 40.0 - bar.end.x - 10.0, high, UiLook.INK)
	else:
		draw_string(font, Vector2(area.position.x + 34.0, base), shown(), HORIZONTAL_ALIGNMENT_CENTER, area.size.x - 68.0, high, UiLook.INK)
