extends RefCounted
## Hands for the checks of the interface: gamepad, keys and mouse, sent the way the engine gets them.
## Holds no check itself. The others extend it, call `begin(t)` first and `finish()` last.

## Words of our own, so that no check depends on the story.
const WORDS := {
	"plain": {"who": "barnaby", "text": "Mind the rocks, dear."},
	"must": {"who": "barnaby", "text": "Pennants out behind you!", "must": true},
	"goal": {"who": "", "text": "Reach the arch"},
	"talk_1": {"who": "maud", "text": "Tea is on."},
	"talk_2": {"who": "tam", "text": "Coming!"},
	"scene_1": {"who": "otto", "text": "One bell.", "where": "harbour"},
	"scene_2": {"who": "tam", "text": "Where does it go?", "where": "harbour"},
	"scene_here": {"who": "", "text": "Here", "where": "choice"},
	"scene_here_hint": {"who": "", "text": "Warm all winter.", "where": "choice"},
	"scene_there": {"who": "", "text": "There", "where": "choice"},
	"scene_there_hint": {"who": "", "text": "Anyone can cross.", "where": "choice"},
	"end_here_1": {"who": "tam", "text": "Here, then.", "where": "harbour"},
	"end_there_1": {"who": "tam", "text": "There, then.", "where": "harbour"},
}
const QUESTION := {"story": "scene", "flag": "test_answer", "asks": "scene_2", "answers": [
	{"value": "here", "button": "scene_here", "then": "end_here"},
	{"value": "there", "button": "scene_there", "then": "end_there"}]}

var t: Check
var ui: CanvasLayer


## A fresh title, standard settings, nothing pressed. Nothing here touches a save file.
func begin(check: Check) -> void:
	t = check
	ui = t.tree.root.find_child("Ui", true, false) as CanvasLayer
	Game.load_progress("")
	Options.apply(t.tree)
	(ui.get(&"_root") as Control).theme = UiLook.theme()
	# Through the harbour, because the title is only built when it comes.
	Game.to_harbour()
	Game.to_title()
	await wait(3)


func finish() -> void:
	for action: StringName in InputMap.get_actions():
		Input.action_release(action)
	# First the screens go, and then the words they show.
	Game.to_harbour()
	Game.to_title()
	await wait(2)
	Words.reload()
	Game.load_progress("")
	Options.reset_buttons()
	Options.apply(t.tree)
	(ui.get(&"_root") as Control).theme = UiLook.theme()
	await wait(2)


## Our own lines, with the names from the story, because the harbour shows the real flights.
func use_own_words() -> void:
	Words.use(WORDS, JSON.parse_string(FileAccess.get_file_as_string(Words.NAMES)))


## Ticks for the game and one drawn frame for the interface.
func wait(ticks: int) -> void:
	await t.ticks(ticks)
	await t.tree.process_frame


func send(event: InputEvent) -> void:
	Input.parse_input_event(event)
	Input.flush_buffered_events()
	await wait(2)


func pad(button: JoyButton) -> void:
	for down: bool in [true, false]:
		var event := InputEventJoypadButton.new()
		event.button_index = button
		event.pressed = down
		event.pressure = 1.0 if down else 0.0
		await send(event)


func stick(axis: JoyAxis, value: float) -> void:
	var event := InputEventJoypadMotion.new()
	event.axis = axis
	event.axis_value = value
	await send(event)


func key(code: Key) -> void:
	for down: bool in [true, false]:
		var event := InputEventKey.new()
		event.keycode = code
		event.physical_keycode = code
		event.pressed = down
		await send(event)


## A click in the middle of a control, or at a place in it.
func click(control: Control, at := Vector2.INF) -> void:
	if control == null:
		t.ok(false, "nothing to click on in %s" % screen())
		return
	var place := control.get_global_rect().get_center() if not at.is_finite() else control.global_position + at
	place = control.get_viewport().get_screen_transform() * place
	var move := InputEventMouseMotion.new()
	move.position = place
	move.global_position = place
	move.relative = Vector2(9, 9)
	await send(move)
	for down: bool in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = down
		event.position = place
		event.global_position = place
		await send(event)


## The screen that answers, or null in flight.
func top() -> UiMenu:
	var stack: Array[UiMenu] = ui.get(&"_stack")
	return null if stack.is_empty() else stack[-1]


## The kind of that screen: "UiPause".
func screen() -> String:
	return "" if top() == null else str((top().get_script() as Script).get_global_name())


## What the chosen control says.
func chosen() -> String:
	return says(ui.get_viewport().gui_get_focus_owner())


func says(control: Control) -> String:
	return (control as Button).text if control is Button else (control as UiRow).title() if control is UiRow else str(control)


func button(words: String) -> Button:
	for each: Node in top().find_children("*", "Button", true, false):
		if (each as Button).text == words and (each as Button).is_visible_in_tree():
			return each
	return null


func row(number: int) -> UiRow:
	return (top().get(&"_rows") as Control).get_child(number) as UiRow


## Every control of this screen can be reached from every other with four directions.
func all_reachable(where: String) -> void:
	var all: Array[Control] = []
	for each: Node in top().find_children("*", "Control", true, false):
		var control := each as Control
		if control.focus_mode == Control.FOCUS_ALL and control.is_visible_in_tree() and not (control is Button and (control as Button).disabled):
			all.append(control)
	t.ok(not all.is_empty(), "%s: nothing to choose" % where)
	for start: Control in all:
		var seen: Array[Control] = [start]
		var i := 0
		while i < seen.size():
			for side: Side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
				var next := seen[i].find_valid_focus_neighbor(side)
				if next != null and next not in seen:
					seen.append(next)
			i += 1
		for control: Control in all:
			if control not in seen:
				t.ok(false, "%s: no way from \"%s\" to \"%s\"" % [where, says(start), says(control)])


## Presses A through any talk before a flight.
func through_talk() -> void:
	for i: int in 200:
		if screen() != "UiTalk":
			return
		await pad(JOY_BUTTON_A)


## Puts an ear in the place of sound/ that writes down what it is asked for, or nothing at all in its place.
## Call `sound_back()` afterwards.
func replace_sound(by: Node) -> void:
	var main := Game.world.get_parent()
	var real := main.get_node_or_null(^"Sound")
	if real != null:
		real.name = "RealSound"
	if by != null:
		by.name = "Sound"
		main.add_child(by)


func sound_back() -> void:
	var main := Game.world.get_parent()
	var ear := main.get_node_or_null(^"Sound")
	if ear != null:
		main.remove_child(ear)
		ear.free()
	var real := main.get_node_or_null(^"RealSound")
	if real != null:
		real.name = "Sound"


## High above everything, so that nobody falls into the sea during a check.
func fly_high() -> void:
	Game.start_flight("first_flight")
	Game.world.put(Game.world.player, {"position": [0, 900, 0]})
	await wait(2)


func display() -> UiDisplay:
	return ui.get(&"display")


## The name of an action's button for a device: "pad" or "keys".
func button_name(action: StringName, device: String) -> String:
	var glyph := UiGlyph.make(action, 34.0, device)
	var named := glyph.spoken()
	glyph.free()
	return named
