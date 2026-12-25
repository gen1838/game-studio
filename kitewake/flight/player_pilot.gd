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
##   turn, the wanted nose never gets far ahead of the real one, so moving back works at once, and a small
##   lean or a nearly level nose straightens by itself when the mouse rests.
## - Stick or keys released: the nose drifts back to level with a third of the stick, slowly enough to
##   hold a dive on purpose. The kite pays for that turn like any other.
##
## Settings (ui/options.gd): invert_y, stick_speed, mouse_speed, hold_spread. The ui catches the mouse.

const MOUSE := &"mouse"
const STICK := &"stick"
const KEYS := &"keys"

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
## Wings opened by one press.
var _open := false


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		let_go()


## Forgets everything the hands were doing. A held button counts again only after a new press.
func let_go() -> void:
	_mouse = Vector2.ZERO
	_keys = Vector2.ZERO
	_slip_open = 0.0
	_open = false
	lean = 0.0
	aim_pitch = 0.0


func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		# Raw counts, the same at every window size. Collected here, used once in the next tick.
		_mouse += (event as InputEventMouseMotion).screen_relative
	elif event is InputEventKey:
		if event.is_action(&"steer_left") or event.is_action(&"steer_right") or event.is_action(&"steer_up") or event.is_action(&"steer_down"):
			device = KEYS
	elif event is InputEventJoypadMotion and absf((event as InputEventJoypadMotion).axis_value) > 0.3:
		device = STICK


func think(kite: Node3D, delta: float) -> KiteInput:
	var model: FlightModel = kite.get(&"model")
	var hand := Vector2(
			Input.get_action_raw_strength(&"steer_right") - Input.get_action_raw_strength(&"steer_left"),
			Input.get_action_raw_strength(&"steer_up") - Input.get_action_raw_strength(&"steer_down"))
	var moved := _mouse * Options.num("mouse_speed")
	_mouse = Vector2.ZERO
	if Options.on("invert_y"):
		hand.y = -hand.y
		moved.y = -moved.y

	var wish := KiteInput.new()
	wish.steer = steer(hand, moved, model, delta)
	wish.spread = _spread(model)
	wish.fire = Input.is_action_pressed(&"fire")
	wish.bell = Input.is_action_just_pressed(&"bell")
	wish.line = Input.is_action_just_pressed(&"line")
	wish.slip = _slip(delta)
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
	if device == KEYS:
		# A key is all or nothing: build up, and let go twice as fast.
		var ramp := delta / Feel.num("pilot.key_ramp")
		_keys.x = move_toward(_keys.x, hand.x, ramp * (2.0 if absf(hand.x) < absf(_keys.x) else 1.0))
		_keys.y = move_toward(_keys.y, hand.y, ramp * (2.0 if absf(hand.y) < absf(_keys.y) else 1.0))
		shaped = _keys.limit_length(1.0)
	else:
		_keys = Vector2.ZERO
		shaped = shape_stick(hand, Options.num("stick_speed"))
	if shaped.y == 0.0 and not model.landed:
		shaped.y = level_pull(model.pitch)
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


## The gentle pull back to level, as a share of the stick.
static func level_pull(pitch: float) -> float:
	var off := clampf(-rad_to_deg(pitch) / Feel.num("pilot.level_angle"), -1.0, 1.0)
	return off * Feel.num("pilot.level_strength")


static func _past(value: float, zone: float) -> float:
	return signf(value) * maxf(absf(value) - zone, 0.0)


func _steer_by_mouse(moved: Vector2, model: FlightModel, delta: float) -> Vector2:
	if model.daze_left > 0.0 or model.stalled:
		_thrown = true
	if _thrown:
		# Thrown about: whatever the mouse asked before is over. Straight on and level out, until the nose
		# is near level or the hand asks for something new.
		lean = move_toward(lean, 0.0, delta / 0.2)
		var asks := moved.length() > 2.0
		if not model.stalled and (asks or absf(model.pitch) < 0.1):
			_thrown = false
			aim_pitch = model.pitch if asks else 0.0
	_mouse_rest = 0.0 if moved != Vector2.ZERO else _mouse_rest + delta
	lean = clampf(lean + moved.x / Feel.num("pilot.mouse_lean"), -1.0, 1.0)
	var lead := deg_to_rad(Feel.num("pilot.mouse_lead"))
	var limit := deg_to_rad(Feel.num("handling.pitch_limit"))
	aim_pitch -= deg_to_rad(moved.y * Feel.num("pilot.mouse_nose"))
	aim_pitch = 0.0 if _thrown else clampf(clampf(aim_pitch, model.pitch - lead, model.pitch + lead), -limit, limit)
	if _mouse_rest > Feel.num("pilot.mouse_rest"):
		if absf(lean) < Feel.num("pilot.mouse_centre"):
			lean = move_toward(lean, 0.0, delta * 0.5)
		if absf(rad_to_deg(aim_pitch)) < Feel.num("pilot.mouse_level"):
			aim_pitch = move_toward(aim_pitch, 0.0, delta * 0.1)
	var error := (aim_pitch - model.pitch) / deg_to_rad(Feel.num("pilot.mouse_gain"))
	return Vector2(signf(lean) * curve(absf(lean)), clampf(error, -1.0, 1.0)).limit_length(1.0)


## Held, or one press to open and one to close. On a deck they close by themselves, ready to leave.
func _spread(model: FlightModel) -> float:
	if Options.word("hold_spread") != "press":
		_open = false
		return clampf(Input.get_action_strength(&"spread"), 0.0, 1.0)
	if Input.is_action_just_pressed(&"spread"):
		_open = not _open
	if model.landed and model.speed <= 0.0:
		_open = false
	return 1.0 if _open else 0.0


## One slip for each press. The direction may come a moment after the button.
func _slip(delta: float) -> Vector2:
	_slip_open = maxf(_slip_open - delta, 0.0)
	var pressed := Input.is_action_just_pressed(&"slip")
	if device != STICK and Input.is_action_pressed(&"slip"):
		# Shift held down: every new tap of a direction key is a slip.
		for way: StringName in [&"slip_left", &"slip_right", &"slip_up", &"slip_down"]:
			pressed = pressed or Input.is_action_just_pressed(way)
	if pressed:
		_slip_open = Feel.num("pilot.slip_aim_time") + delta
	if _slip_open <= 0.0:
		return Vector2.ZERO
	var way := Vector2(
			Input.get_action_strength(&"slip_right") - Input.get_action_strength(&"slip_left"),
			Input.get_action_strength(&"slip_up") - Input.get_action_strength(&"slip_down"))
	if way.length() < 0.3:
		return Vector2.ZERO
	_slip_open = 0.0
	return way.normalized()
