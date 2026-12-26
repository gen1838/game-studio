class_name Options
extends RefCounted
## The player's settings. Kept in Game.progress["settings"]; only what differs from the default is saved.
## Anyone may read: `Options.num("mouse_speed")`, `Options.on("invert_y")`, `Options.word("mirror")`.
## Read at the moment of use, so that a change counts at once. Only the settings screen calls `put`.

## key: [group, name, default, choices, explanation]. Choices are [value, shown] pairs; numbers use [from, to, step].
const ALL := {
	"gentle": ["help", "Gentle", false, [], "Longer to dodge, half the damage and kinder aim, all at once. Off brings back what you had."],
	"help_prompts": ["help", "Button prompts", true, [], "Names the button when something new comes up."],
	"help_slip": ["help", "Slip reminder", "learning", [["learning", "Until learned"], ["always", "Always"], ["never", "Never"]], "Shows the slip button when a rival whistles behind you."],
	"help_warning": ["help", "Time to dodge", 1.0, [[1.0, "Normal"], [1.5, "Longer"], [2.0, "Longest"]], "Time between the whistle and the first bolt."],
	"help_damage": ["help", "Damage to you", 1.0, [[1.0, "Normal"], [0.5, "Half"], [0.0, "None"]], "How much a hit costs your kite. The story stays the same."],
	"help_aim": ["help", "Kinder aim", false, [], "Near misses count as hits."],

	"invert_y": ["fly", "Turn up and down round", false, [], "On: pull back for nose up, as in an aeroplane."],
	"stick_speed": ["fly", "Stick strength", 1.0, [0.5, 2.0, 0.1], "Higher turns harder for the same push."],
	"mouse_speed": ["fly", "Mouse strength", 1.0, [0.3, 3.0, 0.1], "Higher needs less room on the desk."],
	"hold_spread": ["fly", "Spread wings", "hold", [["hold", "Hold"], ["press", "Press once"]], "Press once to open the wings, again to close them."],
	"vibration": ["fly", "Vibration", 1.0, [0.0, 1.0, 0.25], "In the gamepad: hits, the whistle, and flying too slowly."],

	"text_size": ["see", "Text size", 1.0, [[1.0, "Normal"], [1.25, "Large"], [1.5, "Largest"]], "For everything you read."],
	"mirror": ["see", "Mirror", "picture", [["picture", "Picture"], ["signs", "Signs only"], ["off", "Off"]], "Signs only is lighter for your computer. The red pennant always warns you."],
	"reduce_motion": ["see", "Less motion", false, [], "No camera shake, no swaying menus, a steadier view."],
	"sound_signs": ["see", "Show sounds", true, [], "Bells and whistles as marks in the sky, with names."],
	"talk_words": ["see", "Words in a talk", "letters", [["letters", "Letter by letter"], ["once", "At once"]], "Next shows the whole line, too."],

	"volume_all": ["hear", "Everything", 0.8, [0.0, 1.0, 0.05], ""],
	"volume_music": ["hear", "Music", 0.8, [0.0, 1.0, 0.05], ""],
	"volume_wind": ["hear", "Wind and kites", 0.8, [0.0, 1.0, 0.05], ""],
	"volume_signals": ["hear", "Bells and whistles", 1.0, [0.0, 1.0, 0.05], "They tell you where to go and when to dodge."],
	"volume_voices": ["hear", "Harbour sounds", 0.8, [0.0, 1.0, 0.05], "Spoons, coughs and one bee."],

	"window": ["picture", "Window", "full", [["full", "Full screen"], ["window", "Window"]], ""],
	"quality": ["picture", "Quality", "normal", [["low", "Low"], ["normal", "Normal"], ["high", "High"]], "Choose low if flying stutters."],
	"vsync": ["picture", "Match the screen", true, [], "Stops the picture from tearing."],
	"show_speed": ["picture", "Show pictures a second", false, [], ""],
}
const GROUPS := [["help", "Help"], ["fly", "Flying"], ["see", "Seeing"], ["hear", "Hearing"], ["picture", "Picture"], ["buttons", "Buttons"]]
## Volume setting to audio bus. A bus that does not exist is passed over.
const BUSES := {"volume_all": "Master", "volume_music": "Music", "volume_wind": "Wind", "volume_signals": "Signals", "volume_voices": "Voices"}
## What can be given another button, in the order shown. Sticks, mouse steering and menu keys stay.
const PAD_ACTIONS: Array[StringName] = [&"slip", &"spread", &"fire", &"bell", &"line", &"restart", &"pause"]
const KEY_ACTIONS: Array[StringName] = [&"slip", &"slip_up", &"slip_down", &"slip_left", &"slip_right", &"spread", &"fire", &"bell", &"line", &"restart", &"pause", &"steer_up", &"steer_down", &"steer_left", &"steer_right"]

static var _original: Dictionary[StringName, Array] = {}


## "gentle" is no setting of its own: it is on while these three help at least that much.
static func gentle() -> Dictionary[String, Variant]:
	return {"help_warning": Rules.num("difficulty.gentle_warning"), "help_damage": Rules.num("difficulty.gentle_damage"), "help_aim": Rules.num("difficulty.gentle_aim") > 0.0}


static func _is_gentle() -> bool:
	var least := gentle()
	return num("help_warning") >= least["help_warning"] and num("help_damage") <= least["help_damage"] and (on("help_aim") or not least["help_aim"])


## On never takes away help that somebody has set already, and off gives back exactly what was there.
static func _put_gentle(to: bool) -> void:
	if to == _is_gentle():
		return
	var kept: Dictionary = Game.progress["settings"]
	var least := gentle()
	if to:
		var had := {}
		for key: String in least:
			had[key] = value(key)
		kept["before_gentle"] = had
		put("help_warning", maxf(num("help_warning"), least["help_warning"]))
		put("help_damage", minf(num("help_damage"), least["help_damage"]))
		put("help_aim", on("help_aim") or least["help_aim"])
		return
	var before: Variant = kept.get("before_gentle")
	kept.erase("before_gentle")
	for key: String in least:
		put(key, before.get(key, ALL[key][2]) if before is Dictionary else ALL[key][2])


static func value(key: String) -> Variant:
	if key == "gentle":
		return _is_gentle()
	var standard: Variant = ALL[key][2]
	var kept: Variant = Game.progress.get("settings", {}).get(key, standard)
	if standard is float and kept is int:
		kept = float(kept)
	return kept if typeof(kept) == typeof(standard) else standard


static func num(key: String) -> float:
	return float(value(key))


static func on(key: String) -> bool:
	return bool(value(key))


static func word(key: String) -> String:
	return str(value(key))


static func put(key: String, to: Variant) -> void:
	if key == "gentle":
		_put_gentle(to)
		return
	var kept: Dictionary = Game.progress["settings"]
	if to == ALL[key][2]:
		kept.erase(key)
	else:
		kept[key] = to


## Brings window, sound, text and buttons in line with the settings.
static func apply(tree: SceneTree) -> void:
	UiLook.text_scale = clampf(num("text_size"), 1.0, 1.5)
	for key: String in BUSES:
		var bus := AudioServer.get_bus_index(BUSES[key])
		if bus >= 0:
			AudioServer.set_bus_volume_linear(bus, num(key))
			AudioServer.set_bus_mute(bus, num(key) <= 0.0)
	var root := tree.root
	root.scaling_3d_scale = {"low": 0.67, "normal": 1.0, "high": 1.0}.get(word("quality"), 1.0)
	root.msaa_3d = {"low": Viewport.MSAA_DISABLED, "normal": Viewport.MSAA_2X, "high": Viewport.MSAA_4X}.get(word("quality"), Viewport.MSAA_2X)
	_apply_buttons()


## Separate from `apply`: only when the player asked, and once at the start of a build that is not a test.
static func apply_window() -> void:
	if DisplayServer.get_name() == "headless":
		return
	var full := word("window") == "full"
	var mode := DisplayServer.WINDOW_MODE_FULLSCREEN if full else DisplayServer.WINDOW_MODE_WINDOWED
	if DisplayServer.window_get_mode() != mode:
		DisplayServer.window_set_mode(mode)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if on("vsync") else DisplayServer.VSYNC_DISABLED)


# Buttons

## The first event of an action for this kind of device, or null.
static func event_of(action: StringName, pad: bool) -> InputEvent:
	for event: InputEvent in InputMap.action_get_events(action):
		if is_pad(event) == pad:
			return event
	return null


static func is_pad(event: InputEvent) -> bool:
	return event is InputEventJoypadButton or event is InputEventJoypadMotion


## Gives an action a new button. An action that had this button takes the old one in exchange, so
## nothing is ever left without a button. Returns that action, or an empty name.
static func rebind(action: StringName, event: InputEvent) -> StringName:
	var pad := is_pad(event)
	var before := event_of(action, pad)
	var swapped := &""
	for other: StringName in (PAD_ACTIONS if pad else KEY_ACTIONS):
		if other != action and _code(event_of(other, pad)) == _code(event):
			_set_event(other, before, pad)
			swapped = other
	_set_event(action, event, pad)
	var kept := {}
	for each: StringName in KEY_ACTIONS:
		for kind: bool in [false, true]:
			if kind and each not in PAD_ACTIONS:
				continue
			var code := _code(event_of(each, kind))
			if code != _code(_original_event(each, kind)):
				kept["%s/%s" % [each, "pad" if kind else "key"]] = code
	if kept.is_empty():
		Game.progress["settings"].erase("buttons")
	else:
		Game.progress["settings"]["buttons"] = kept
	return swapped


static func reset_buttons() -> void:
	Game.progress["settings"].erase("buttons")
	_apply_buttons()


## Godot's own menu actions know no gamepad button for yes and back, and no WASD. These never change, so
## nobody can lock themselves out of the menus.
static func _add_menu_buttons() -> void:
	var pads: Dictionary[StringName, JoyButton] = {&"ui_accept": JOY_BUTTON_A, &"ui_cancel": JOY_BUTTON_B}
	for action: StringName in pads:
		var press := InputEventJoypadButton.new()
		press.device = -1
		press.button_index = pads[action]
		InputMap.action_add_event(action, press)
	var keys: Dictionary[StringName, Key] = {&"ui_up": KEY_W, &"ui_down": KEY_S, &"ui_left": KEY_A, &"ui_right": KEY_D}
	for action: StringName in keys:
		var press := InputEventKey.new()
		press.device = -1
		press.physical_keycode = keys[action]
		InputMap.action_add_event(action, press)


static func _apply_buttons() -> void:
	if _original.is_empty():
		_add_menu_buttons()
		for action: StringName in KEY_ACTIONS:
			_original[action] = InputMap.action_get_events(action)
	for action: StringName in _original:
		InputMap.action_erase_events(action)
		for event: InputEvent in _original[action]:
			InputMap.action_add_event(action, event)
	var kept: Variant = Game.progress.get("settings", {}).get("buttons", {})
	if not kept is Dictionary:
		return
	for place: String in kept:
		var action := StringName(place.get_slice("/", 0))
		var event := _event(str(kept[place]))
		if action in KEY_ACTIONS and event != null and is_pad(event) == place.ends_with("/pad"):
			_set_event(action, event, is_pad(event))


static func _original_event(action: StringName, pad: bool) -> InputEvent:
	for event: InputEvent in _original.get(action, []):
		if is_pad(event) == pad:
			return event
	return null


static func _set_event(action: StringName, event: InputEvent, pad: bool) -> void:
	for old: InputEvent in InputMap.action_get_events(action):
		if is_pad(old) == pad:
			InputMap.action_erase_event(action, old)
	if event != null:
		InputMap.action_add_event(action, event)


static func _code(event: InputEvent) -> String:
	if event is InputEventKey:
		return "key:%d" % (event.physical_keycode if event.physical_keycode != 0 else event.keycode)
	if event is InputEventMouseButton:
		return "mouse:%d" % event.button_index
	if event is InputEventJoypadButton:
		return "button:%d" % event.button_index
	if event is InputEventJoypadMotion:
		return "axis:%d:%d" % [event.axis, 1 if event.axis_value > 0.0 else -1]
	return ""


static func _event(code: String) -> InputEvent:
	var parts := code.split(":")
	if parts.size() < 2 or not parts[1].is_valid_int():
		return null
	var made: InputEvent = null
	match parts[0]:
		"key":
			made = InputEventKey.new()
			made.physical_keycode = int(parts[1]) as Key
		"mouse":
			made = InputEventMouseButton.new()
			made.button_index = int(parts[1]) as MouseButton
		"button":
			made = InputEventJoypadButton.new()
			made.button_index = int(parts[1]) as JoyButton
		"axis":
			made = InputEventJoypadMotion.new()
			made.axis = int(parts[1]) as JoyAxis
			made.axis_value = float(parts[2]) if parts.size() > 2 else 1.0
	if made != null:
		made.device = -1
	return made


static func forget() -> void:
	_original.clear()
