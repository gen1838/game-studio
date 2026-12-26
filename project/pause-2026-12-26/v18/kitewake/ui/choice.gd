class_name UiChoice
extends UiMenu
## The story's one question: two answers side by side, each with its price in words under the button.
## There is no hurry, and neither is chosen beforehand: a push to a side chooses, a button decides.
## B and Escape lead back into the talk. offer.gd uses the same screen for another question.

signal chosen(answer: Dictionary)

## A press that was meant for the talk before must not decide, so it is deaf for a moment.
const DEAF := 0.4

## The "choice" of a flight's file; see flight_list.gd.
var question: Dictionary = {}

## Whether a button leads back.
var way_back := true

var _answers: Array[Button] = []
var _back: Button = null
var _open_for := 0.0


func build() -> void:
	var middle := CenterContainer.new()
	middle.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(middle)
	var down := VBoxContainer.new()
	down.add_theme_constant_override(&"separation", 22)
	middle.add_child(down)
	if question.has("asks"):
		var board := PanelContainer.new()
		var skin := UiPaper.tag(UiLook.BOARD, 12)
		skin.nails = true
		skin.set_margins(34.0, 14.0)
		board.add_theme_stylebox_override(&"panel", skin)
		board.size_flags_horizontal = SIZE_SHRINK_CENTER
		board.add_child(label(words(question["asks"]), UiLook.TALK))
		down.add_child(board)
	var across := HBoxContainer.new()
	across.add_theme_constant_override(&"separation", 40)
	down.add_child(across)
	var wide := 400.0 * lerpf(1.0, UiLook.text_scale, 0.6)
	_answers.clear()
	for answer: Dictionary in question["answers"]:
		var card := PanelContainer.new()
		card.add_theme_stylebox_override(&"panel", UiPaper.panel(UiLook.PLATE, 21 + _answers.size()))
		across.add_child(card)
		var list := VBoxContainer.new()
		list.add_theme_constant_override(&"separation", 14)
		card.add_child(list)
		var made := _button(words(answer["button"]), func() -> void: chosen.emit(answer))
		made.alignment = HORIZONTAL_ALIGNMENT_CENTER
		made.custom_minimum_size = Vector2(wide, 58.0)
		made.add_theme_font_size_override(&"font_size", UiLook.size(UiLook.TALK))
		list.add_child(made)
		_answers.append(made)
		list.add_child(label(words(answer["button"] + "_hint"), UiLook.BODY, wide))
	if question.has("note"):
		var note := PanelContainer.new()
		note.add_theme_stylebox_override(&"panel", UiPaper.tag(UiLook.PLATE, 14))
		note.size_flags_horizontal = SIZE_SHRINK_CENTER
		note.add_child(label(words(question["note"]), UiLook.SMALL))
		down.add_child(note)
	var foot := HBoxContainer.new()
	foot.add_theme_constant_override(&"separation", 30)
	foot.alignment = BoxContainer.ALIGNMENT_CENTER
	down.add_child(foot)
	if way_back:
		_back = _button(UiText.of("back"), back)
		foot.add_child(_back)
	var plate := PanelContainer.new()
	plate.add_theme_stylebox_override(&"panel", UiPaper.tag(UiLook.PLATE, 9))
	plate.add_child(hints([[&"ui_left", ""], [&"ui_right", UiText.of("choose")], [&"ui_accept", UiText.of("decide")]]))
	foot.add_child(plate)


## The question's words are the story's.
func words(key: String) -> String:
	return Words.text(key)


func is_deaf() -> bool:
	return _open_for < DEAF


## Unlike in other menus the mouse has to move over a button to choose it: a button that appears under a
## resting mouse is not a choice.
func _button(text: String, pressed: Callable) -> Button:
	var made := Button.new()
	made.text = text
	made.pressed.connect(func() -> void:
		if not is_deaf():
			pressed.call())
	made.gui_input.connect(func(event: InputEvent) -> void:
		if event is InputEventMouseMotion and not event.relative.is_zero_approx():
			made.grab_focus())
	return made


func _process(delta: float) -> void:
	super(delta)
	if on_top:
		_open_for += delta


func _unhandled_input(event: InputEvent) -> void:
	super(event)
	if not on_top or get_viewport().is_input_handled() or get_viewport().gui_get_focus_owner() != null:
		return
	for way: StringName in [&"ui_left", &"ui_right", &"ui_up", &"ui_down", &"ui_focus_next", &"ui_focus_prev"]:
		if event.is_action_pressed(way):
			get_viewport().set_input_as_handled()
			var to: Button = {&"ui_left": _answers[0], &"ui_right": _answers[-1]}.get(way, _back if way_back else _answers[0])
			to.grab_focus()
			return
