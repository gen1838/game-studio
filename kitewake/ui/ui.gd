extends CanvasLayer
## The whole interface. Lives as long as the game, also while it is paused. Follows Game.phase and opens
## screens in a stack: only the top one answers. It asks Game for everything and changes nothing itself.
##
## What other parts can use:
## - Look: look.gd alone holds colours, borders, textures and letters.
## - Prompt: Events.goal_changed(words or key). "[slip] when he whistles" shows that button until it is done;
##   without a button it is a goal and goes after six seconds. An empty text means done.
## - Air line: Events.line_spoken(who, key or words). A "must" line waits for the end of an attack.
## - Danger: from Events.attack_warned until attack_ended; the ui counts no time of its own. If the target is
##   not the player, the attacker gets a mark with the target's name.
## - Bell: Events.bell_answered(kite, place, false_bell), or bell_rung by another kite, sent when the bell is
##   struck. The rings come when the sound arrives, with the pilot's name: a kite's meta "who", or a person's
##   name in the kite's name, as in sound/.
## - Choice: "choice" in a flight's file, see flight_list.gd. The answer to the story's only one is
##   Game.progress["flags"]["bell_at"], "doorstep" or "sunday"; missing means not asked yet.
## - Crossbow: "crossbow": false in a flight's file hides the aim. "order", "title", "about", "story" in a
##   flight's file: see flight_list.gd. Signatures: Game.progress["flags"]["signatures"], a list of people.
## - Gentle: offer.gd asks after two lost fights; gentle.gd counts them.
## - Settings: Options.num("mouse_speed"), Options.on("reduce_motion"); every key is in options.gd.

## Physics ticks after a new start until the offer comes: by then everybody is back at the checkpoint.
const OFFER_TICKS := 4

var display := UiDisplay.new()
var title_turn := UiTitleTurn.new()

var _root := Control.new()
var _scenery := UiScenery.new()
## The painted morning behind the brush menu.
var _dawn := UiDawn.new()
var _stack: Array[UiMenu] = []
var _rate := Label.new()
## True while the ui itself asks Game for another phase.
var _asked := false
## How many names stood in the lane book when the flight began.
var _names_before := 0
var _gentle := UiGentle.new()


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
	_root.add_child(_scenery)
	_root.add_child(_dawn)
	_root.add_child(display)
	display.air_line.danger = display.mirror.in_danger
	_rate.position = Vector2(8.0, 4.0)
	_rate.add_theme_color_override(&"font_color", UiLook.LIGHT)
	_rate.add_theme_color_override(&"font_outline_color", UiLook.INK)
	_rate.add_theme_constant_override(&"outline_size", 8)
	_root.add_child(_rate)
	Events.phase_changed.connect(_phase_changed)
	Events.flight_started.connect(func(_flight: String, _seed: int) -> void: _names_before = UiBook.signatures().size())
	Events.attack_warned.connect(func(kite: Node3D, target: Node3D) -> void:
		if UiMirror.is_here(kite):
			_shake(target, 0.7, 0.3, 0.35))
	Events.bolt_hit.connect(func(kite: Node3D, _by: Node3D, _damage: float, _at: Vector3) -> void: _shake(kite, 0.2, 0.8, 0.15))
	Events.kite_stalled.connect(func(kite: Node3D) -> void: _shake(kite, 0.5, 0.1, 0.4))
	_enter(Game.phase)


func _process(_delta: float) -> void:
	# Over the pause menu the pause button means "one level back", so Game must not resume.
	# A press meant for the fight must not send the offer away either.
	Game.menu_deep = _stack.size() > 1 or not _stack.is_empty() and _stack[-1] is UiOffer and (_stack[-1] as UiOffer).is_deaf()
	if _gentle.due and Game.phase == Game.FLYING and Game.tick >= OFFER_TICKS:
		Game.pause()
	_rate.visible = Options.on("show_speed")
	if _rate.visible:
		_rate.text = "%d" % Engine.get_frames_per_second()


func _phase_changed(from: StringName, to: StringName) -> void:
	_enter(to, from)


func _enter(phase: StringName, from: StringName = &"") -> void:
	display.visible = phase in [Game.FLYING, Game.DOWN, Game.PAUSED]
	# The same sky behind every screen of title and harbour, and behind the cover of ui/preparing.gd.
	_scenery.visible = phase in [Game.TITLE, Game.HARBOUR]
	_scenery.deck = phase == Game.HARBOUR
	_scenery.queue_redraw()
	_dawn.visible = false
	_close_all()
	if phase in [Game.TITLE, Game.HARBOUR]:
		display.clear()
	match phase:
		Game.TITLE:
			_open_title()
		Game.PAUSED:
			if _gentle.due:
				_open_offer()
			else:
				_open_pause()
		Game.HARBOUR:
			var flown := UiFlights.called(Game.flight)
			var home := from == Game.FLYING and not flown.is_empty() and UiFlights.won(flown) and not _asked
			# Its machine is heard. Without an id, sound/ keeps the island that was near last.
			var island := UiFlights.island(flown) if home else UiFlights.island_now()
			if not island.is_empty():
				UiMenu.sound(&"harbour", [island])
			_open_harbour()
			if home:
				_talk(UiFlights.talk(flown, true), func() -> void: _ask(UiFlights.question(flown), func() -> void: pass), UiBook.signatures().size() > _names_before)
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


# Screens

func _open_title() -> void:
	var title := title_turn.next()
	title.wants.connect(_do)
	# Each main menu brings its own picture; the painted sky stays behind one that has none.
	var brush := title as UiTitleBrush
	_dawn.visible = brush != null
	_scenery.visible = brush == null
	_open(title)


func _open_pause() -> void:
	var pause := UiPause.new()
	pause.goal = display.prompt.goal
	pause.wants.connect(_do)
	_open(pause)


func _open_offer() -> void:
	_gentle.offered()
	var offer := UiOffer.new()
	offer.chosen.connect(func(answer: Dictionary) -> void:
		if answer["value"]:
			Options.put("gentle", true)
			Game.save()
		_go(Game.resume))
	_open(offer)


func _open_harbour() -> void:
	var harbour := UiHarbour.new()
	harbour.wants.connect(_do)
	harbour.flight_chosen.connect(_fly)
	_open(harbour)


func _open_flights() -> void:
	var list := UiHarbour.new()
	list.listing = true
	list.wants.connect(_do)
	list.flight_chosen.connect(_fly)
	_open(list)


## A question left open, the talk before the flight, then the flight.
func _fly(flight: Dictionary) -> void:
	var start := func() -> void: _open_flight(flight["name"])
	var talk := UiFlights.talk(flight, false)
	var question := UiFlights.open_question(flight)
	if Game.phase == Game.TITLE and not (talk.is_empty() and question.is_empty()):
		_go(Game.to_harbour)
	_ask(question, func() -> void: _talk(talk, start))


func _open_flight(called: String) -> void:
	UiCover.flight = called
	Game.open_flight(called)


## Plays a talk, closes it and goes on. Without lines it goes on at once.
func _talk(keys: Array[String], then: Callable, new_name := false) -> void:
	if keys.is_empty():
		then.call()
		return
	var talk := UiTalk.new()
	talk.new_name = new_name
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
			_open_flight(UiFlights.PRACTICE)
		&"flights":
			_open_flights()
		&"settings":
			var settings := UiSettings.new()
			settings.tree_exiting.connect(func() -> void: _root.theme = UiLook.theme())
			_open(settings)
		&"book":
			UiMenu.cue("page")
			_open(UiBook.new())
		&"quit":
			Game.save()
			Game.quit()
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
