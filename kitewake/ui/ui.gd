extends CanvasLayer
## The whole interface. Lives as long as the game, also while it is paused. Follows Game.phase and opens
## screens in a stack: only the top one answers. It asks Game for everything and changes nothing itself.
##
## What other parts can use:
## - Look: look.gd alone holds colours, borders, textures and letters.
## - Prompt: Events.goal_changed(words or key). "[slip] when he whistles" shows that button until it is done;
##   without a button it is a goal and goes after six seconds. An empty text means done.
## - Air line: Events.line_spoken(who, key or words). A "must" line waits for the end of an attack.
## - Danger: Events.attack_warned opens it; attack_dodged, kite_opened or the volley's time closes it.
## - Bell: Events.bell_answered(kite, place, false_bell), sent when the player would hear it.
## - Choice: "choice" in a flight's file, see flight_list.gd. The answer to the story's only one is
##   Game.progress["flags"]["bell_at"], "doorstep" or "sunday"; missing means not asked yet.
## - Crossbow: "crossbow": false in a flight's file hides the aim. "order", "title", "about", "story" in a
##   flight's file: see flight_list.gd. Signatures: Game.progress["flags"]["signatures"], a list of people.
## - Settings: Options.num("mouse_speed"), Options.on("reduce_motion"); every key is in options.gd.

var display := UiDisplay.new()

var _root := Control.new()
var _scenery := UiScenery.new()
var _stack: Array[UiMenu] = []
var _rate := Label.new()
## True while the ui itself asks Game for another phase.
var _asked := false
var _again := false
## The physics frame in which a screen used the pause button to go back.
var _used_pause := -10


func _ready() -> void:
	layer = 10
	process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(UiDevice.new())
	Options.apply(get_tree())
	if Game.pause_without_focus and not OS.has_feature("editor"):
		Options.apply_window()
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.theme = UiLook.theme()
	add_child(_root)
	_scenery.deck = true
	_root.add_child(_scenery)
	_root.add_child(display)
	display.air_line.danger = display.mirror.in_danger
	_rate.position = Vector2(8.0, 4.0)
	_rate.add_theme_color_override(&"font_color", UiLook.LIGHT)
	_rate.add_theme_color_override(&"font_outline_color", UiLook.INK)
	_rate.add_theme_constant_override(&"outline_size", 8)
	_root.add_child(_rate)
	Events.phase_changed.connect(_phase_changed)
	Events.attack_warned.connect(func(_kite: Node3D, target: Node3D) -> void: _shake(target, 0.7, 0.3, 0.35))
	Events.bolt_hit.connect(func(kite: Node3D, _by: Node3D, _damage: float, _at: Vector3) -> void: _shake(kite, 0.2, 0.8, 0.15))
	Events.kite_stalled.connect(func(kite: Node3D) -> void: _shake(kite, 0.5, 0.1, 0.4))
	_enter(Game.phase)


func _process(_delta: float) -> void:
	if &"menu_deep" in Game:
		Game.set(&"menu_deep", _is_deep())
	_rate.visible = Options.on("show_speed")
	if _rate.visible:
		_rate.text = "%d" % Engine.get_frames_per_second()


func _phase_changed(from: StringName, to: StringName) -> void:
	if from == Game.PAUSED and to == Game.FLYING and not _asked and _is_deep():
		# The button meant "one level back", but Game resumed. Until Game knows `menu_deep`, pause again.
		_again = true
		Game.pause()
		_again = false
		return
	if _again:
		return
	_enter(to, from)


func _enter(phase: StringName, from: StringName = &"") -> void:
	display.visible = phase in [Game.FLYING, Game.DOWN, Game.PAUSED]
	_scenery.visible = phase == Game.HARBOUR
	_close_all()
	if phase in [Game.TITLE, Game.HARBOUR]:
		display.clear()
	match phase:
		Game.TITLE:
			_open_title()
		Game.PAUSED:
			_open_pause()
		Game.HARBOUR:
			var flown := UiFlights.called(Game.flight)
			_open_harbour()
			if from == Game.FLYING and not flown.is_empty() and UiFlights.won(flown) and not _asked:
				_talk(UiFlights.talk(flown, true), func() -> void: _ask(UiFlights.question(flown), func() -> void: pass))
	_show_pointer(phase)


## The mouse steers in flight, so its pointer goes away; in every menu it comes back.
func _show_pointer(phase: StringName) -> void:
	if DisplayServer.get_name() != "headless":
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if phase in [Game.FLYING, Game.DOWN] else Input.MOUSE_MODE_VISIBLE


## The gamepad as a second or third way to say it: whistle, hit and stall.
func _shake(kite: Node3D, light: float, heavy: float, seconds: float) -> void:
	var strong := Options.num("vibration")
	if UiDevice.pad and strong > 0.0 and Game.world != null and kite == Game.world.player:
		for device: int in Input.get_connected_joypads():
			Input.start_joy_vibration(device, light * strong, heavy * strong, seconds)


# The stack

func _open(screen: UiMenu) -> UiMenu:
	if not _stack.is_empty():
		_stack[-1].on_top = false
		_stack[-1].visible = false
	_stack.append(screen)
	screen.closed.connect(_close)
	screen.used_pause.connect(func() -> void: _used_pause = Engine.get_physics_frames())
	_root.add_child(screen)
	screen.on_top = true
	return screen


func _close() -> void:
	var top: UiMenu = _stack.pop_back()
	top.on_top = false
	top.queue_free()
	if not _stack.is_empty():
		_stack[-1].visible = true
		if _stack[-1].is_stale():
			_stack[-1].rebuild()
		_stack[-1].on_top = true


func _close_all() -> void:
	for screen: UiMenu in _stack:
		screen.on_top = false
		screen.queue_free()
	_stack.clear()


## Game's own pause button must not resume while a screen lies over the pause menu, nor in the moment
## in which that button closed the screen.
func _is_deep() -> bool:
	return _stack.size() > 1 or Engine.get_physics_frames() - _used_pause <= 2


# Screens

func _open_title() -> void:
	var title := UiTitle.new()
	title.wants.connect(_do)
	_open(title)


func _open_pause() -> void:
	var pause := UiPause.new()
	pause.goal = display.prompt.goal
	pause.wants.connect(_do)
	_open(pause)


func _open_harbour() -> void:
	var harbour := UiHarbour.new()
	harbour.wants.connect(_do)
	harbour.flight_chosen.connect(_fly)
	_open(harbour)


func _open_flights() -> void:
	var list := UiHarbour.new()
	list.listing = true
	list.flight_chosen.connect(_fly)
	_open(list)


## A question left open, the talk before the flight, then the flight.
func _fly(flight: Dictionary) -> void:
	var start := func() -> void: Game.start_flight(flight["name"])
	var talk := UiFlights.talk(flight, false)
	var question := UiFlights.open_question(flight)
	if Game.phase == Game.TITLE and not (talk.is_empty() and question.is_empty()):
		_go(Game.to_harbour)
	_ask(question, func() -> void: _talk(talk, start))


## Plays a talk, closes it and goes on. Without lines it goes on at once.
func _talk(keys: Array[String], then: Callable) -> void:
	if keys.is_empty():
		then.call()
		return
	var talk := UiTalk.new()
	_open(talk)
	talk.finished.connect(func() -> void:
		_close()
		then.call(), CONNECT_ONE_SHOT)
	talk.begin(keys)


## A scene that ends in a question: its talk, the buttons over it, and the talk that belongs to the answer.
## "Back" at the question leads into the talk again.
func _ask(question: Dictionary, then: Callable) -> void:
	if question.is_empty():
		then.call()
		return
	var talk := UiTalk.new()
	_open(talk)
	talk.finished.connect(func() -> void:
		var choice := UiChoice.new()
		choice.question = question
		choice.chosen.connect(func(answer: Dictionary) -> void:
			Game.progress["flags"][question["flag"]] = answer["value"]
			Game.save()
			_close()
			_close()
			_talk(UiFlights.scene(answer["then"]), then), CONNECT_ONE_SHOT)
		_open(choice))
	talk.begin(UiFlights.scene(question["story"]))


func _go(call_game: Callable) -> void:
	_asked = true
	call_game.call()
	_asked = false


func _do(what: StringName) -> void:
	match what:
		&"begin":
			if Game.progress.get("flights", {}).is_empty():
				_fly(UiFlights.next())
			else:
				_go(Game.to_harbour)
		&"practice":
			Game.start_flight(UiFlights.PRACTICE)
		&"flights":
			_open_flights()
		&"settings":
			var settings := UiSettings.new()
			settings.tree_exiting.connect(func() -> void: _root.theme = UiLook.theme())
			_open(settings)
		&"book":
			_open(UiBook.new())
		&"quit":
			Game.save()
			get_tree().quit()
		&"resume":
			_go(Game.resume)
		&"again":
			_go(Game.resume)
			_go(Game.restart)
		&"to_harbour":
			_go(Game.to_harbour)
		&"to_title":
			_go(Game.to_title)


## Shared pictures and events go before the engine counts what is left.
func _exit_tree() -> void:
	UiFaces.forget()
	Options.forget()
	UiDevice.current = null
