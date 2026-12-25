class_name UiMenu
extends Control
## The base of every screen with things to choose. Keeps one visible focus for gamepad, keyboard and mouse
## alike: the mouse moves the same focus, and focus that gets lost comes back.
## B and Escape call `back()`.

signal closed()

## Where focus starts. Set it while building.
var first: Control = null
## The screen on top answers input; ui.gd sets this.
var on_top := false:
	set(to):
		on_top = to
		if to:
			_take_focus()

var _last: Control = null
var _scale := 0.0


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_scale = UiLook.text_scale
	build()


## Makes the screen's contents. Called again after a change of text size.
func build() -> void:
	pass


## One level back. The title has nowhere to go and overrides this.
func back() -> void:
	closed.emit()


## After a change of text size while this screen was covered or open. The same control keeps the focus.
func rebuild() -> void:
	var place := _choices().find(_last)
	theme = UiLook.theme()
	_scale = UiLook.text_scale
	first = null
	_last = null
	for child: Node in get_children():
		remove_child(child)
		child.queue_free()
	build()
	var now := _choices()
	if place >= 0 and place < now.size():
		_last = now[place]
	if on_top:
		_take_focus()


func is_stale() -> bool:
	return _scale != UiLook.text_scale


func _choices() -> Array[Control]:
	var found: Array[Control] = []
	for each: Node in find_children("*", "Control", true, false):
		if (each as Control).focus_mode == FOCUS_ALL:
			found.append(each)
	return found


func _process(_delta: float) -> void:
	if not on_top:
		return
	var now := get_viewport().gui_get_focus_owner()
	if now != null and is_ancestor_of(now):
		_last = now
	else:
		_take_focus()


func _unhandled_input(event: InputEvent) -> void:
	if not on_top:
		return
	# Start and Escape are also the game's pause button. Over the pause menu they mean "one level back".
	var is_pause := event.is_action_pressed(&"pause")
	if is_pause and answers_pause() or event.is_action_pressed(&"ui_cancel") and not is_pause:
		get_viewport().set_input_as_handled()
		if can_go_back():
			cue("ui_back")
		back()


## False where B and Escape do nothing, so that nothing sounds either.
func can_go_back() -> bool:
	return true


## False for the pause menu itself: there Game answers the pause button.
func answers_pause() -> bool:
	return true


func _take_focus() -> void:
	var wanted := _last if is_instance_valid(_last) and _last.is_visible_in_tree() else first
	if is_instance_valid(wanted) and wanted.is_visible_in_tree():
		wanted.grab_focus()


## A button that the mouse, the stick and the keys choose in the same way.
static func button(words: String, pressed: Callable) -> Button:
	var made := Button.new()
	made.text = words
	made.alignment = HORIZONTAL_ALIGNMENT_LEFT
	made.custom_minimum_size.y = 46.0
	made.pressed.connect(pressed)
	made.mouse_entered.connect(func() -> void:
		if not made.disabled:
			made.grab_focus())
	return made


## A label that wraps at a width.
static func label(words: String, base := UiLook.BODY, wide := 0.0, colour := UiLook.INK) -> Label:
	var made := Label.new()
	made.text = words
	made.add_theme_font_size_override(&"font_size", UiLook.size(base))
	made.add_theme_color_override(&"font_color", colour)
	if wide > 0.0:
		made.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		made.custom_minimum_size.x = wide
	return made


## Asks sound/ for something, if it is there. By name and never as `Sound.play`, so that the interface also
## loads and works without that folder. Buttons sound by themselves.
static func sound(what: StringName, values: Array = []) -> void:
	var part := Game.world.get_parent().get_node_or_null(^"Sound") if Game.world != null and Game.world.is_inside_tree() else null
	if part != null and part.has_method(what):
		part.callv(what, values)


## One sound from the list in sound/mix.json.
static func cue(called: String) -> void:
	sound(&"play", [called])


static func gap(high: float) -> Control:
	var made := Control.new()
	made.custom_minimum_size.y = high
	made.mouse_filter = MOUSE_FILTER_IGNORE
	return made


## A row at the foot of a screen: which button does what, for the device in use.
static func hints(pairs: Array) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override(&"separation", 10)
	row.mouse_filter = MOUSE_FILTER_IGNORE
	for pair: Array in pairs:
		row.add_child(UiGlyph.make(pair[0], 28.0))
		row.add_child(label(pair[1], UiLook.SMALL))
		var space := Control.new()
		space.custom_minimum_size.x = 12.0
		row.add_child(space)
	return row
