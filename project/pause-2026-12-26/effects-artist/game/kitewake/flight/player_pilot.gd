class_name PlayerPilot
extends Node
## Turns gamepad, mouse or arrow keys into what every pilot gives a kite: a KiteInput.
##
## How a hand becomes a turn, and why:
## - Stick: where it stands is how hard you turn. A round dead zone, rescaled so that nothing jumps at its
##   edge, then half linear and half cubic: fine near the middle, the whole turn at the rim. A notch along
##   both axes keeps a long level turn level when the thumb is a few degrees off.
## - No filter here. The wings' own weight (0.11 s, in FlightModel) is the only smoothing between hand and
##   turn, so there is no hidden second delay, and rivals feel the same kite.
## - Mouse: it moves two things that stay where you leave them: how far you lean, and where the nose
##   points. You can circle in warm air with a still hand, and nothing runs away: the lean ends at a full
##   turn, the wanted nose never gets far ahead of the real one nor above what the speed carries, so moving
##   back works at once, and a small lean or a nearly level nose straightens by itself when the mouse rests.
## - Stick or keys released: the nose drifts back to level with a third of the stick, slowly enough to
##   hold a dive on purpose. The kite pays for that turn like any other.
##
## - In somebody's wake "level" is a little nose down, so that the lift becomes speed and not height: whoever
##   follows closely gets quicker without doing anything. Warm air still lifts, because there you want height.
##
## - No press is lost on a slow computer. Events come once a frame, and a slow frame holds several ticks. A
##   click or key pressed and let go inside one frame is noted when its event comes, and then counts as held
##   for the ticks of one frame.
##
## Settings (ui/options.gd): invert_y, stick_speed, mouse_speed, hold_spread. The ui catches the mouse.

const MOUSE := &"mouse"
const STICK := &"stick"
const KEYS := &"keys"
const SLIP_WAYS: Array[StringName] = [&"slip_left", &"slip_right", &"slip_up", &"slip_down"]
const WATCHED: Array[StringName] = [&"slip", &"slip_left", &"slip_right", &"slip_up", &"slip_down", &"spread",
		&"fire", &"bell", &"line", &"steer_left", &"steer_right", &"steer_up", &"steer_down"]

## Last used device, for hints on screen.
var device := STICK
## The mouse's two values, for a mark on screen: -1 to 1, and radians above level.
var lean := 0.0
var aim_pitch := 0.0

var _mouse := Vector2.ZERO
var _mouse_rest := 0.0
var _thrown := false
var _keys := Vector2.ZERO
var _slip_open := 0.0
## The last frame in which the direction of a slip may still arrive.
var _slip_frame := -1
## Wings opened by one press.
var _open := false

## Presses since the last tick, by action.
var _presses: Dictionary[StringName, int] = {}
## Pressed lately: the frame whose ticks have used it, or -1 while none has.
var _taps: Dictionary[StringName, int] = {}
var _down: Dictionary[StringName, bool] = {}


func _ready() -> void:
	_read_held()


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		let_go()
	elif what == NOTIFICATION_UNPAUSED:
		# The button that chose "Resume" is still down. It was meant for the menu.
		_read_held()


## Forgets everything the hands were doing. A held button counts again only after a new press.
func let_go() -> void:
	_mouse = Vector2.ZERO
	_keys = Vector2.ZERO
	_slip_open = 0.0
	_slip_frame = -1
	_open = false
	_presses.clear()
	_taps.clear()
	lean = 0.0
	aim_pitch = 0.0


func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		# Raw counts, the same at every window size. Collected here, used once in the next tick.
		_mouse += (event as InputEventMouseMotion).screen_relative
		return
	_note_presses(event)
	if event is InputEventKey:
		if event.is_action(&"steer_left") or event.is_action(&"steer_right") or event.is_action(&"steer_up") or event.is_action(&"steer_down"):
			device = KEYS
	elif event is InputEventJoypadMotion and absf((event as InputEventJoypadMotion).axis_value) > 0.3:
		device = STICK


func _note_presses(event: InputEvent) -> void:
	if event.is_echo():
		return
	for action: StringName in WATCHED:
		if not event.is_action(action):
			continue
		var down := event.is_action_pressed(action)
		# A stick or trigger sends many events while it is pushed. Only the first is a press.
		if down and not _down.get(action, false):
			_presses[action] = _presses.get(action, 0) + 1
			_taps[action] = -1
		_down[action] = down


## Before the ticks of a new frame use them: what an earlier frame has used is over.
func _begin_tick() -> void:
	# Down without an event, as Input.action_press does it.
	for action: StringName in WATCHED:
		if not _down.get(action, false) and Input.is_action_pressed(action):
			_presses[action] = _presses.get(action, 0) + 1
			_taps[action] = -1
	var frame := Engine.get_process_frames()
	for action: StringName in _taps.keys():
		if _taps[action] < 0:
			_taps[action] = frame
		elif _taps[action] != frame:
			_taps.erase(action)


func _end_tick() -> void:
	_presses.clear()
	_read_held()


## What is down now is no news: only a new press counts.
func _read_held() -> void:
	for action: StringName in WATCHED:
		_down[action] = Input.is_action_pressed(action)


func _pressed(action: StringName) -> bool:
	return _presses.has(action)


## How far an action is pushed, 0 to 1. A tap that is already over counts as a full push for one frame.
func _strength(action: StringName) -> float:
	if _taps.has(action) and not Input.is_action_pressed(action):
		return 1.0
	return Input.get_action_strength(action)


func think(kite: Node3D, delta: float) -> KiteInput:
	var model: FlightModel = kite.get(&"model")
	_begin_tick()
	var hand := Vector2(
			Input.get_action_raw_strength(&"steer_right") - Input.get_action_raw_strength(&"steer_left"),
			Input.get_action_raw_strength(&"steer_up") - Input.get_action_raw_strength(&"steer_down"))
	if device == KEYS:
		hand = Vector2(_strength(&"steer_right") - _strength(&"steer_left"), _strength(&"steer_up") - _strength(&"steer_down"))
	var moved := _mouse * Options.num("mouse_speed")
	_mouse = Vector2.ZERO
	if Options.on("invert_y"):
		hand.y = -hand.y
		moved.y = -moved.y

	var wish := KiteInput.new()
	wish.steer = steer(hand, moved, model, delta)
	wish.spread = _spread(model)
	wish.fire = _strength(&"fire") > 0.0
	wish.bell = _pressed(&"bell")
	wish.line = _pressed(&"line")
	wish.slip = _slip(delta)
	_end_tick()
	return wish


## From hand to stick, without asking any device, so that scripted hands go the same way.
## `hand`: raw stick or keys, y up. `moved`: mouse counts since the last tick, y down as on screen.
func steer(hand: Vector2, moved: Vector2, model: FlightModel, delta: float) -> Vector2:
	if moved != Vector2.ZERO:
		if device != MOUSE:
			lean = 0.0
			aim_pitch = model.pitch
		device = MOUSE
	if device == MOUSE and hand.length() > Feel.num("pilot.dead_zone") * 2.0:
		device = STICK
	if device == MOUSE:
		return _steer_by_mouse(moved, model, delta)

	var shaped := Vector2.ZERO
	var rest := level_nose(model)
	if device == KEYS:
		shaped = _shape_keys(hand, model, delta)
		# Wings open and no key: down in a gentle glide, so that landing is steering and little else.
		rest -= deg_to_rad(Feel.num("pilot.key_glide")) * model.spread
	else:
		_keys = Vector2.ZERO
		shaped = shape_stick(hand, Options.num("stick_speed"))
	if shaped.y == 0.0 and not model.landed:
		shaped.y = level_pull(model.pitch - rest)
	return shaped


## A key is all or nothing, so time makes the steps: it builds up, and lets go twice as fast. The nose gets a
## gentle part of the stick as quickly as a turn, and the rest only while the key stays down. Slow, near the
## stall, the up key pulls less.
func _shape_keys(hand: Vector2, model: FlightModel, delta: float) -> Vector2:
	var ramp := delta / Feel.num("pilot.key_ramp")
	_keys.x = move_toward(_keys.x, hand.x, ramp * (2.0 if absf(hand.x) < absf(_keys.x) else 1.0))
	var first := Feel.num("pilot.key_first")
	var step := ramp * 2.0
	if hand.y != 0.0 and _keys.y * hand.y >= 0.0:
		step = ramp * first if absf(_keys.y) < first else delta * (1.0 - first) / Feel.num("pilot.key_ramp_nose")
	_keys.y = move_toward(_keys.y, hand.y, step)
	var shaped := _keys.limit_length(1.0)
	if shaped.y > 0.0 and not model.landed:
		var quick := inverse_lerp(Rules.num("flight.landing_speed_max"), Rules.num("flight.best_turn_speed"), model.speed)
		shaped.y *= lerpf(Feel.num("pilot.key_slow_up"), 1.0, clampf(quick, 0.0, 1.0))
	return shaped


## Dead zone, curve and notch. Pure. `strength` above 1 turns harder for the same push, below 1 softer;
## the rim is a full turn either way, so a soft stick never takes the hard turn away.
static func shape_stick(raw: Vector2, strength: float = 1.0) -> Vector2:
	var inner := Feel.num("pilot.dead_zone")
	var length := raw.length()
	if length <= inner:
		return Vector2.ZERO
	var share := clampf((length - inner) / (Feel.num("pilot.outer_zone") - inner), 0.0, 1.0)
	share = 1.0 - pow(1.0 - share, maxf(strength, 0.1))
	var out := raw / length * curve(share)
	var notch := Feel.num("pilot.notch")
	return Vector2(_past(out.x, notch * absf(out.y)), _past(out.y, notch * absf(out.x)))


## 0 to 1 in, 0 to 1 out: part straight, part cubic. Keeps the sign.
static func curve(share: float) -> float:
	return lerpf(share, share * share * share, Feel.num("pilot.curve"))


## The nose that keeps the height, in radians: 0, or below it in somebody's wake.
static func level_nose(model: FlightModel) -> float:
	return -asin(clampf(model.wake / maxf(model.speed, 1.0), 0.0, 0.5))


## The gentle pull back to level, as a share of the stick.
static func level_pull(pitch: float) -> float:
	var off := clampf(-rad_to_deg(pitch) / Feel.num("pilot.level_angle"), -1.0, 1.0)
	return off * Feel.num("pilot.level_strength")


static func _past(value: float, zone: float) -> float:
	return signf(value) * maxf(absf(value) - zone, 0.0)


func _steer_by_mouse(moved: Vector2, model: FlightModel, delta: float) -> Vector2:
	if model.daze_left > 0.0:
		_thrown = true
	if _thrown:
		# Thrown about: whatever the mouse asked before is over. Straight on and level out, until the nose
		# is near level or the hand asks for something new.
		lean = move_toward(lean, 0.0, delta / 0.2)
		var asks := moved.length() > 2.0
		if asks or absf(model.pitch) < 0.1:
			_thrown = false
			aim_pitch = model.pitch if asks else 0.0
	_mouse_rest = 0.0 if moved != Vector2.ZERO else _mouse_rest + delta
	lean = clampf(lean + moved.x / Feel.num("pilot.mouse_lean"), -1.0, 1.0)
	var lead := deg_to_rad(Feel.num("pilot.mouse_lead"))
	var limit := deg_to_rad(Feel.num("handling.pitch_limit"))
	aim_pitch -= deg_to_rad(moved.y * Feel.num("pilot.mouse_nose"))
	# Nor above what the speed carries: else the hand would go on asking for a climb that is long over.
	var top := clampf(model.climb_limit(model.speed) + deg_to_rad(Feel.num("pilot.mouse_over")), 0.0, limit)
	aim_pitch = 0.0 if _thrown else clampf(clampf(aim_pitch, model.pitch - lead, model.pitch + lead), -limit, top)
	if _mouse_rest > Feel.num("pilot.mouse_rest"):
		if absf(lean) < Feel.num("pilot.mouse_centre"):
			lean = move_toward(lean, 0.0, delta * 0.5)
		if absf(rad_to_deg(aim_pitch)) < Feel.num("pilot.mouse_level"):
			aim_pitch = move_toward(aim_pitch, 0.0, delta * 0.1)
	var error := (aim_pitch + level_nose(model) - model.pitch) / deg_to_rad(Feel.num("pilot.mouse_gain"))
	return Vector2(signf(lean) * curve(absf(lean)), clampf(error, -1.0, 1.0)).limit_length(1.0)


## Held, or one press to open and one to close. On a deck they close by themselves, ready to leave.
func _spread(model: FlightModel) -> float:
	if Options.word("hold_spread") != "press":
		_open = false
		return clampf(_strength(&"spread"), 0.0, 1.0)
	if _presses.get(&"spread", 0) % 2 == 1:
		_open = not _open
	if model.landed and model.speed <= 0.0:
		_open = false
	return 1.0 if _open else 0.0


## One slip for each press. The direction may come a moment after the button.
func _slip(delta: float) -> Vector2:
	_slip_open = maxf(_slip_open - delta, 0.0)
	var pressed := _pressed(&"slip")
	if device != STICK and _strength(&"slip") > 0.0:
		# Shift held down: every new tap of a direction key is a slip.
		for way: StringName in SLIP_WAYS:
			pressed = pressed or _pressed(way)
	if pressed:
		_slip_open = Feel.num("pilot.slip_aim_time") + delta
		# On a slow computer that time may be over before the next events come, so they are waited for.
		_slip_frame = Engine.get_process_frames() + 1
	if _slip_open <= 0.0 and Engine.get_process_frames() > _slip_frame:
		return Vector2.ZERO
	var way := Vector2(_strength(&"slip_right") - _strength(&"slip_left"), _strength(&"slip_up") - _strength(&"slip_down"))
	if way.length() < 0.3:
		return Vector2.ZERO
	_slip_open = 0.0
	_slip_frame = -1
	return way.normalized()
