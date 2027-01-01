class_name UiGlyph
extends Control
## Draws the button of an action for the device in use, from the real input map, and changes with the device.
## Also draws whole gestures: "steer" (stick or mouse), "slip" (button and stick, or key and WASD).

var action: StringName = &"":
	set(to):
		action = to
		_fit()
## Which device to show: "" follows the player, "pad" or "key" stays.
var only := "":
	set(to):
		only = to
		_fit()
var tall := 34.0:
	set(to):
		tall = to
		_fit()
## On dark paint: round and dark signs turn light, or they would be lost in it.
var on_paint := false
## Slip as a whole gesture, or only its button.
var whole := true

var _pieces: Array = []


static func make(for_action: StringName, high := 34.0, device := "") -> UiGlyph:
	var made := UiGlyph.new()
	made.tall = high
	made.only = device
	made.action = for_action
	return made


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	if UiDevice.current != null:
		UiDevice.current.changed.connect(_fit)


func refresh() -> void:
	_fit()


## What it says, for screen readers and checks: "A + left stick".
func spoken() -> String:
	var names: Array[String] = []
	for piece: Array in _pieces:
		names.append(piece[2])
	return " + ".join(names)


func _is_pad() -> bool:
	return UiDevice.pad if only.is_empty() else only == "pad"


func _fit() -> void:
	_pieces = _pieces_for(action, _is_pad())
	var wide := 0.0
	for piece: Array in _pieces:
		wide += piece[1] + tall * 0.18
	custom_minimum_size = Vector2(maxf(0.0, wide - tall * 0.18), tall)
	accessibility_name = spoken()
	queue_redraw()


## Each piece: [kind, width, words].
func _pieces_for(wanted: StringName, pad: bool) -> Array:
	if wanted.is_empty():
		return []
	if wanted == &"steer":
		return [_stick("L", "left stick")] if pad else [["mouse_move", tall * 0.95, "mouse"]]
	if wanted == &"slip" and whole:
		if pad:
			return [_event_piece(Options.event_of(&"slip", true)), _stick("L", "left stick")]
		return [_event_piece(Options.event_of(&"slip", false)), _direction_keys()]
	return [_event_piece(Options.event_of(wanted, pad))]


func _stick(letter: String, words: String) -> Array:
	return ["stick:" + letter, tall, words]


func _direction_keys() -> Array:
	var names := ""
	for way: StringName in [&"slip_up", &"slip_left", &"slip_down", &"slip_right"]:
		names += _key_name(Options.event_of(way, false)).left(1)
	return ["keys:" + names, tall * 1.5, names]


func _event_piece(event: InputEvent) -> Array:
	if event is InputEventKey:
		var called := _key_name(event)
		return ["key:" + called, maxf(tall, UiLook.font().get_string_size(called, HORIZONTAL_ALIGNMENT_LEFT, -1, int(tall * 0.58)).x + tall * 0.55), called]
	if event is InputEventMouseButton:
		return ["mouse:%d" % event.button_index, tall * 0.8, "mouse button %d" % event.button_index]
	if event is InputEventJoypadButton:
		return _pad_piece(event.button_index)
	if event is InputEventJoypadMotion:
		if event.axis == JOY_AXIS_TRIGGER_LEFT or event.axis == JOY_AXIS_TRIGGER_RIGHT:
			var left: bool = event.axis == JOY_AXIS_TRIGGER_LEFT
			var called: String = {"letters": "LT" if left else "RT", "shapes": "L2" if left else "R2", "switch": "ZL" if left else "ZR"}[UiDevice.brand]
			return ["trigger:" + called, tall * 1.25, called]
		return _stick("L" if event.axis < 2 else "R", "stick")
	return ["key:?", tall, "no button"]


func _pad_piece(button: int) -> Array:
	var brand := UiDevice.brand
	var faces: Dictionary = {
		"letters": ["A", "B", "X", "Y"], "shapes": ["cross", "circle", "square", "triangle"], "switch": ["B", "A", "Y", "X"]}
	if button <= JOY_BUTTON_Y:
		return ["face:%d:%s" % [button, faces[brand][button]], tall, faces[brand][button]]
	var others: Dictionary = {
		JOY_BUTTON_LEFT_SHOULDER: {"letters": "LB", "shapes": "L1", "switch": "L"},
		JOY_BUTTON_RIGHT_SHOULDER: {"letters": "RB", "shapes": "R1", "switch": "R"},
		JOY_BUTTON_LEFT_STICK: {"letters": "LS", "shapes": "L3", "switch": "LS"},
		JOY_BUTTON_RIGHT_STICK: {"letters": "RS", "shapes": "R3", "switch": "RS"},
		JOY_BUTTON_START: {"letters": "Menu", "shapes": "Options", "switch": "+"},
		JOY_BUTTON_BACK: {"letters": "View", "shapes": "Create", "switch": "-"},
		JOY_BUTTON_DPAD_UP: "Up", JOY_BUTTON_DPAD_DOWN: "Down", JOY_BUTTON_DPAD_LEFT: "Left", JOY_BUTTON_DPAD_RIGHT: "Right"}
	var found: Variant = others.get(button, "Button %d" % button)
	var called: String = found[brand] if found is Dictionary else found
	return ["pill:" + called, maxf(tall * 1.2, UiLook.font().get_string_size(called, HORIZONTAL_ALIGNMENT_LEFT, -1, int(tall * 0.56)).x + tall * 0.6), called]


## The name printed on the player's own keyboard.
static func _key_name(event: InputEvent) -> String:
	if not event is InputEventKey:
		return "?"
	var code: Key = event.keycode
	if event.physical_keycode != KEY_NONE:
		code = event.physical_keycode
		if DisplayServer.get_name() != "headless":
			var local := DisplayServer.keyboard_get_keycode_from_physical(event.physical_keycode)
			code = local if local != KEY_NONE else code
	var short: Dictionary = {KEY_ESCAPE: "Esc", KEY_UP: "Up", KEY_DOWN: "Down", KEY_LEFT: "Left", KEY_RIGHT: "Right"}
	return short.get(code, OS.get_keycode_string(code))


func _draw() -> void:
	var x := 0.0
	var shift := Vector2(0.0, (size.y - tall) * 0.5)
	for piece: Array in _pieces:
		_draw_piece(piece[0], Rect2(shift + Vector2(x, 0.0), Vector2(piece[1], tall)))
		x += piece[1] + tall * 0.18


func _draw_piece(kind: String, box: Rect2) -> void:
	var middle := box.get_center()
	var line := maxf(2.0, tall * 0.08)
	var inner := box.grow(-line * 0.5)
	var words := kind.get_slice(":", 1)
	match kind.get_slice(":", 0):
		"key":
			UiLook.piece(self, _round_box(Rect2(inner.position + Vector2(0, line), inner.size - Vector2(0, line)), 0.16), UiLook.INK, line)
			UiLook.piece(self, _round_box(Rect2(inner.position, inner.size - Vector2(0, tall * 0.12)), 0.16), UiLook.LIGHT, line)
			_word(words, middle - Vector2(0, tall * 0.06), 0.58)
		"keys":
			var one := tall * 0.47
			var top := box.position
			for i: int in 4:
				var at := top + ([Vector2(one * 1.08, 0), Vector2(0, one * 1.08), Vector2(one * 1.08, one * 1.08), Vector2(one * 2.16, one * 1.08)][i] as Vector2)
				UiLook.piece(self, _round_box(Rect2(at, Vector2(one, one)), 0.12), UiLook.LIGHT, line * 0.75)
				_word(words.substr(i, 1), at + Vector2(one, one) * 0.5, 0.42)
		"face":
			var number := int(words)
			UiLook.piece(self, UiLook.ring(middle, inner.size * 0.5), _field(), line if on_paint else 0.0)
			_face(kind.get_slice(":", 2), middle, number)
		"pill", "trigger":
			var shape := _round_box(inner, 0.34)
			if kind.begins_with("trigger"):
				shape = PackedVector2Array([inner.position + Vector2(inner.size.x * 0.2, 0), Vector2(inner.end.x - inner.size.x * 0.2, inner.position.y),
					Vector2(inner.end.x, inner.position.y + tall * 0.35), inner.end, Vector2(inner.position.x, inner.end.y), Vector2(inner.position.x, inner.position.y + tall * 0.35)])
			UiLook.piece(self, shape, _field(), line if on_paint else 0.0)
			_word(words, middle, 0.56, _sign())
		"stick":
			UiLook.piece(self, UiLook.ring(middle, inner.size * 0.5), UiLook.LIGHT, line)
			UiLook.piece(self, UiLook.ring(middle, inner.size * 0.33), UiLook.INK, 0.0)
			_word(words, middle, 0.42, UiLook.LIGHT)
		"mouse", "mouse_move":
			var body := Rect2(middle.x - tall * 0.29, box.position.y + line * 0.5, tall * 0.58, tall - line)
			UiLook.piece(self, _round_box(body, 0.29), UiLook.LIGHT, line)
			var number := int(words) if kind.begins_with("mouse:") else 0
			if number == MOUSE_BUTTON_LEFT or number == MOUSE_BUTTON_RIGHT:
				var x := body.position.x + line if number == MOUSE_BUTTON_LEFT else middle.x + line * 0.4
				draw_rect(Rect2(x, body.position.y + tall * 0.12, body.size.x * 0.5 - line * 1.4, tall * 0.33), UiLook.INK)
			draw_line(Vector2(body.position.x, body.position.y + tall * 0.47), Vector2(body.end.x, body.position.y + tall * 0.47), UiLook.INK, line * 0.7, true)
			draw_line(Vector2(middle.x, body.position.y), Vector2(middle.x, body.position.y + tall * 0.47), UiLook.INK, line * 0.7, true)
			if number > MOUSE_BUTTON_RIGHT:
				_word(str(number), body.position + Vector2(body.size.x * 0.5, tall * 0.68), 0.4)
			if kind == "mouse_move":
				for way: float in [-1.0, 1.0]:
					var tip := Vector2(middle.x + way * tall * 0.47, middle.y)
					draw_polyline(PackedVector2Array([tip + Vector2(-way * 5, -6), tip, tip + Vector2(-way * 5, 6)]), UiLook.INK, line, true)


## A face button: its letter or shape, and its place among the four, for pads with other letters.
func _face(called: String, middle: Vector2, _number: int) -> void:
	var r := tall * 0.24
	var line := maxf(2.0, tall * 0.09)
	match called:
		"cross":
			draw_line(middle + Vector2(-r, -r), middle + Vector2(r, r), _sign(), line, true)
			draw_line(middle + Vector2(-r, r), middle + Vector2(r, -r), _sign(), line, true)
		"circle":
			draw_arc(middle, r, 0.0, TAU, 28, _sign(), line, true)
		"square":
			UiLook.piece(self, PackedVector2Array([middle + Vector2(-r, -r), middle + Vector2(r, -r), middle + Vector2(r, r), middle + Vector2(-r, r)]), Color.TRANSPARENT, line, _sign())
		"triangle":
			UiLook.piece(self, PackedVector2Array([middle + Vector2(0, -r * 1.15), middle + Vector2(r * 1.1, r * 0.8), middle + Vector2(-r * 1.1, r * 0.8)]), Color.TRANSPARENT, line, _sign())
		_:
			_word(called, middle, 0.62, _sign())


func _field() -> Color:
	return UiLook.LIGHT if on_paint else UiLook.INK


func _sign() -> Color:
	return UiLook.INK if on_paint else UiLook.LIGHT


func _word(words: String, middle: Vector2, share: float, colour := UiLook.INK) -> void:
	var font := UiLook.font()
	var high := int(tall * share)
	var wide := font.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, high).x
	var base := middle + Vector2(-wide * 0.5, (font.get_ascent(high) - font.get_descent(high)) * 0.5)
	draw_string(font, base, words, HORIZONTAL_ALIGNMENT_LEFT, -1, high, colour)


func _round_box(box: Rect2, share: float) -> PackedVector2Array:
	var r := minf(tall * share, minf(box.size.x, box.size.y) * 0.5)
	var points := PackedVector2Array()
	var middles: Array[Vector2] = [box.position + Vector2(r, r), Vector2(box.end.x - r, box.position.y + r), box.end - Vector2(r, r), Vector2(box.position.x + r, box.end.y - r)]
	for corner: int in 4:
		for step: int in 5:
			var next := middles[corner] + Vector2.from_angle(PI + corner * PI * 0.5 + step * PI / 8.0) * r
			if points.is_empty() or next.distance_to(points[-1]) > 0.1 and next.distance_to(points[0]) > 0.1:
				points.append(next)
	return points
