class_name UiAirSign
extends Control
## What the air and the speed are doing to the player, said before he wonders: a small stroke over speed and
## height. Never red, because red means attack. It also keeps the smooth values that UiNumbers draws.
## "ease": he pulls up and loses height all the same, because the speed is used up; "turn": because he turns hard.
## In the steady climb he does nothing wrong and nothing is said. "sink", "rise": the air itself moves.

## Speeds between which the speed display warns, in m/s, while the nose is up and speed is being lost. In the steady
## climb at 20 m/s nothing is lost any more, and the warning rests.
const SLOW_FROM := 26.0
const SLOW_TO := 22.0
## The sentence about the nose or the turn: in flights 1 to 3, at most so often. It comes when he has lost height for
## so long, in a stall at once, and goes when he no longer does, but can always be read.
const EASE_FLIGHTS := 3
const EASE_SPEED := 24.0
const EASE_AGAIN := 20.0
const EASE_AFTER := 1.0
const EASE_LEAST := 1.5
const EASE_SECONDS := 4.5
const LOSING := -0.5
## Steering sideways harder than this, the turn is what costs the height.
const TURNING := 0.5
const SINK := -2.0
const RISE := 1.5
## Air must move for so long before it is worth a sign, and the sign stays at least so long.
const AIR_AFTER := 0.25
const AIR_LEAST := 1.0
## After so long in rising air only the arrow is left.
const RISE_WORDS := 4.0
const HIGH := 21.0

## "", "ease", "turn", "sink" or "rise".
var what := ""
## 0 to 1: how strongly the speed display warns.
var slowing := 0.0
## Metres won or lost in a second, smooth enough to read.
var climbing := 0.0

var _speed := 0.0
var _gain := 0.0
var _asks := 0.0
var _why := "ease"
var _ease_since := -INF
var _ease_until := -INF
var _ease_next := -INF
var _air := ""
var _air_for := 0.0
var _air_since := 0.0
var _air_last := -INF
var _stroke := UiStroke.make("low_1")
var _start := 46.0
## What the paint carries; it stays while it is wiped away.
var _shows := ""
var _said := PackedStringArray()


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	visible = false
	add_child(_stroke)
	Events.kite_stalled.connect(func(kite: Node3D) -> void:
		if Game.world != null and kite == Game.world.player:
			_say_ease(kite))


func clear() -> void:
	what = ""
	slowing = 0.0
	climbing = 0.0
	_speed = 0.0
	_gain = 0.0
	_asks = 0.0
	_ease_until = -INF
	_ease_next = -INF
	_air = ""
	_air_for = 0.0
	_air_last = -INF
	_stroke.clear()
	visible = false


func _say_ease(kite: Node3D) -> void:
	if int(Game.world.flight.get("order", 99)) > EASE_FLIGHTS or Game.seconds() < _ease_next or _teaches():
		return
	_why = "turn" if absf(_hand(kite).x) > TURNING else "ease"
	_ease_since = Game.seconds()
	_ease_until = _ease_since + EASE_SECONDS
	_ease_next = _ease_since + EASE_AGAIN


## While a lesson's card stands, the card speaks.
func _teaches() -> bool:
	var runner := Game.world.runner
	var lesson: Variant = runner.get(&"lesson") if is_instance_valid(runner) else null
	return lesson is Dictionary and not lesson.is_empty()


## The stick as the wings feel it.
func _hand(kite: Node3D) -> Vector2:
	var model: Variant = kite.get(&"model")
	return model.steer if model is FlightModel else Vector2.ZERO


func _physics_process(delta: float) -> void:
	var kite := Game.world.player if Game.world != null else null
	if Game.phase != Game.FLYING or not is_instance_valid(kite):
		return
	var speed: Variant = kite.get(&"speed")
	var flies: bool = speed is float and not (kite.has_method(&"flags") and "landed" in kite.call(&"flags"))
	var moves: Variant = kite.get(&"velocity")
	climbing = lerpf(climbing, (moves as Vector3).y if flies and moves is Vector3 else 0.0, 1.0 - exp(-delta * 6.0))
	if not flies:
		slowing = 0.0
		_asks = 0.0
		_speed = 0.0
		_watch_air(0.0, delta)
		return
	if _speed > 0.0:
		_gain = lerpf(_gain, (speed - _speed) / delta, 1.0 - exp(-delta * 5.0))
	_speed = speed
	var nose := kite.global_rotation.x
	var warns: bool = nose > 0.02 and speed < SLOW_FROM and _gain < -0.5
	slowing = move_toward(slowing, clampf(remap(speed, SLOW_FROM, SLOW_TO, 0.35, 1.0), 0.0, 1.0) if warns else 0.0, delta * (5.0 if warns else 1.2))
	var lift := Air.sample(kite.global_position).lift
	_watch_nose(kite, speed, lift, delta)
	_watch_air(lift, delta)


## Does he pull up, slow, and lose height all the same? In sinking air the air is the reason, and has its own sign.
func _watch_nose(kite: Node3D, speed: float, lift: float, delta: float) -> void:
	var hand := _hand(kite)
	var losing := climbing < LOSING and lift >= SINK
	_asks = _asks + delta if losing and speed < EASE_SPEED and hand.y > 0.1 else 0.0
	if _asks > EASE_AFTER:
		_say_ease(kite)
	if _teaches() or Game.seconds() > _ease_since + EASE_LEAST and (not losing or hand.y < -0.1):
		_ease_until = -INF


func _watch_air(lift: float, delta: float) -> void:
	var there := "sink" if lift < SINK else "rise" if lift > RISE else ""
	if there != _air:
		_air_for = _air_for + delta
		# A sign that has just come does not go again at once.
		if _air_for < AIR_AFTER or _air != "" and Game.seconds() - _air_since < AIR_LEAST:
			return
		_air = there
		_air_since = Game.seconds()
	_air_for = 0.0


## `at`: where the words begin, and its lower edge. Under a whistle there is only the whistle.
func place(at: Vector2, danger: bool, delta: float) -> void:
	what = _why if Game.seconds() < _ease_until and _air != "sink" and not _teaches() else _air
	if danger or Game.phase == Game.DOWN:
		what = ""
		_stroke.clear()
	_stroke.want(not what.is_empty(), delta)
	visible = _stroke.is_on()
	if what.is_empty():
		if visible:
			queue_redraw()
		return
	_shows = what
	_said = lines()
	var high := UiLook.size(HIGH)
	var wide := 0.0
	for line: String in _said:
		wide = maxf(wide, hand().get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, high).x)
	_start = at.x
	size = Vector2(at.x + _icon() + (wide + 24.0 if wide > 0.0 else 14.0), maxf(hand().get_height(high) * _said.size(), _icon()) + 14.0)
	position = Vector2(0.0, at.y - size.y).round()
	_stroke.lay(size.x, 0.0, size.y)
	queue_redraw()


static func hand() -> Font:
	return UiStroke.font(true)


func lines() -> PackedStringArray:
	if what == "turn":
		return PackedStringArray([UiText.of("turn_less")])
	if what == "ease":
		# One sentence on each line.
		var both := UiText.of("nose_eases").split(". ")
		return PackedStringArray([both[0] + ".", both[1]]) if both.size() == 2 else both
	if what == "rise" and Game.seconds() - _air_since > RISE_WORDS:
		return PackedStringArray()
	return PackedStringArray([UiText.of("sinking_air" if what == "sink" else "rising_air")])


func _icon() -> float:
	return 24.0 * lerpf(1.0, UiLook.text_scale, 0.7)


func _draw() -> void:
	if not _stroke.is_on():
		return
	var ink := Color(UiStroke.PAINT["cream"][1], _stroke.words())
	var icon := _icon()
	chevrons(self, Vector2(_start + icon * 0.5, size.y * 0.5), 2, -1.0 if _shows == "rise" else 1.0, icon * 0.8, ink)
	var high := UiLook.size(HIGH)
	var base := (size.y - hand().get_height(high) * _said.size()) * 0.5 + hand().get_ascent(high)
	for i: int in _said.size():
		draw_string(hand(), Vector2(_start + icon + 12.0, base + i * hand().get_height(high)), _said[i], HORIZONTAL_ALIGNMENT_LEFT, -1, high, ink)


## Arrows without a shaft, one above the other. `down`: 1 points down, -1 up.
static func chevrons(on: CanvasItem, middle: Vector2, count: int, down: float, wide: float, colour: Color) -> void:
	var step := wide * 0.42
	for i: int in count:
		var at := middle + Vector2(0.0, (i - (count - 1) * 0.5) * step)
		on.draw_polyline(PackedVector2Array([at + Vector2(-wide * 0.5, -wide * 0.18 * down), at + Vector2(0.0, wide * 0.2 * down), at + Vector2(wide * 0.5, -wide * 0.18 * down)]), colour, wide * 0.2, true)
