class_name UiNumbers
extends Control
## Speed and height on one low stroke, and the bolts behind them once there is a crossbow; under them where the row is too
## short. It also says what the old bars said: too slow, too low, losing speed, climbing or sinking. While the
## wings are open, or the speed runs out, a thin line under the speed shows where the kite stalls and how fast it may land.

const BIG := 40.0
const SMALL := 20.0
const ROW := 58.0
const BOLTS := 48.0
const STEP := 16.0
const ARROW := 13.0
## Speeds shown on the line, in m/s.
const BAR_FROM := 6.0
const BAR_TO := 66.0
const BOLT := Vector2(64.0, 104.0)

## Where the writing begins, from the left edge.
var start := 46.0
## See UiAirSign.
var slowing := 0.0
var climbing := 0.0

var _stroke := UiStroke.make("low_1")
var _below := false


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	add_child(_stroke)


## Its lower edge is at `foot`. It may be `most` wide before the bolts go into a row of their own.
func place(foot: float, most: float, there: bool, delta: float) -> void:
	var columns := start + _column("speed", "slow", 2) + _column("height", "low", 3) - 8.0
	var bolts := _bolts_wide() if UiDisplay.is_armed() else 0.0
	_below = bolts > 0.0 and columns + bolts > most
	size = Vector2(maxf(columns, start + bolts + 10.0) if _below else columns + bolts, row() + (_bolts_tall() if _below else 0.0))
	position = Vector2(0.0, foot - size.y)
	_stroke.lay(size.x, 0.0, size.y)
	_stroke.want(there, delta)
	visible = _stroke.is_on()
	queue_redraw()


## The end of its dry paint.
func reach() -> float:
	return size.x + _stroke.tail()


static func row() -> float:
	return ROW * lerpf(1.0, UiLook.text_scale, 0.9)


static func _bolts_tall() -> float:
	return BOLTS * lerpf(1.0, UiLook.text_scale, 0.5)


static func _step() -> float:
	return STEP * lerpf(1.0, UiLook.text_scale, 0.5)


static func _bolts_wide() -> float:
	return Rules.num("player_arms.spring_size") * _step()


static func _said(key: String) -> String:
	return UiText.of(key).to_lower()


static func _wide(words: String, slanted: bool, high: float) -> float:
	return UiStroke.font(slanted).get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, UiLook.size(high)).x


## Room for the longest number and the longer of both words, so that nothing moves while they count or warn.
static func _column(calm: String, urgent: String, digits: int) -> float:
	return _wide("0".repeat(digits), false, BIG) + 7.0 + maxf(_wide(_said(calm), true, SMALL), _wide(_said(urgent), true, SMALL)) + (ARROW + 22.0) * lerpf(1.0, UiLook.text_scale, 0.5)


func _draw() -> void:
	if Game.world == null or not is_instance_valid(Game.world.player) or not _stroke.is_on():
		return
	draw_set_transform(Vector2.ZERO)
	var strong := _stroke.words()
	var kite := Game.world.player
	var flags: Array = kite.call(&"flags") if kite.has_method(&"flags") else []
	var landed := "landed" in flags
	var speed := UiDisplay.number_of(kite, &"speed")
	var slow := not landed and (speed < Rules.num("flight.stall_speed") + 3.0 or "stalled" in flags)
	var x := start
	var wide := _column("speed", "slow", 2)
	# Before anything happens the number stands on pale paint, and two arrows say nose down.
	_number(x, wide, str(roundi(speed)), "slow" if slow else "speed", "red" if slow else "cream", 1.0 if slow else slowing if slowing > 0.1 else 0.0, 2 if slowing > 0.1 else 0, 1.0, strong)
	var asked: Variant = kite.get(&"asked")
	var open: bool = asked is KiteInput and asked.spread > 0.1
	if not landed and (open or slow or slowing > 0.1):
		_line(Rect2(x, row() - 10.0, wide - 26.0, 5.0), speed, open, strong)
	x += wide
	var above := kite.global_position.y - Game.world.sea_level
	var low: bool = above < 30.0 and not landed
	var pace := absf(climbing)
	_number(x, _column("height", "low", 3), str(roundi(above)), "low" if low else "height", "red", 1.0 if low else 0.0, 0 if pace <= 0.8 or landed else 1 if pace < 5.0 else 2 if pace < 12.0 else 3, -signf(climbing), strong)
	x += _column("height", "low", 3) - 8.0
	if UiDisplay.is_armed():
		_bolts(start if _below else x, row() - 2.0 if _below else (row() - _bolts_tall()) * 0.5, UiDisplay.number_of(kite, &"shots"), strong)


## A number and its word. `on`: how strongly paint of its own stands behind it.
func _number(x: float, wide: float, number: String, word: String, colour: String, on: float, arrows: int, down: float, strong: float) -> void:
	var cream: Array = UiStroke.PAINT["cream"]
	var ink := (cream[1] as Color).lerp(UiLook.INK, on if colour == "cream" else 0.0)
	var quiet := (cream[0] as Color).lerp(UiLook.INK if colour == "cream" else cream[2], on)
	if on > 0.0:
		UiStroke.dab(self, colour, Rect2(x - 4.0, row() * 0.13, wide - 26.0, row() * 0.70), on * strong)
	var base := row() * 0.5 + UiLook.size(BIG) * 0.30
	draw_string(UiStroke.font(), Vector2(x, base), number, HORIZONTAL_ALIGNMENT_LEFT, -1, UiLook.size(BIG), Color(ink, strong))
	x += _wide(number, false, BIG) + 7.0
	draw_string(UiStroke.font(true), Vector2(x, base), _said(word), HORIZONTAL_ALIGNMENT_LEFT, -1, UiLook.size(SMALL), Color(quiet, strong))
	if arrows > 0:
		var arrow := ARROW * lerpf(1.0, UiLook.text_scale, 0.5)
		UiAirSign.chevrons(self, Vector2(x + _wide(_said(word), true, SMALL) + 9.0 + arrow * 0.5, base - UiLook.size(BIG) * 0.33), arrows, down, arrow, Color(ink, strong))


## Where the speed is between stalling and the fastest that is shown; with open wings also the fastest that still lands.
func _line(bar: Rect2, speed: float, open: bool, strong: float) -> void:
	var cream: Color = UiStroke.PAINT["cream"][1]
	var on := func(of: float) -> float: return lerpf(bar.position.x, bar.end.x, clampf(inverse_lerp(BAR_FROM, BAR_TO, of), 0.0, 1.0))
	var y := bar.get_center().y
	draw_line(Vector2(bar.position.x, y), Vector2(bar.end.x, y), Color(cream, 0.75 * strong), 2.0, true)
	draw_rect(Rect2(bar.position, Vector2(on.call(Rules.num("flight.stall_speed")) - bar.position.x, bar.size.y)), Color(UiStroke.PAINT["red"][2], strong))
	if open:
		var land: float = on.call(Rules.num("flight.landing_speed_max"))
		draw_line(Vector2(land, bar.position.y - 3.0), Vector2(land, bar.end.y + 3.0), Color(cream, strong), 3.0, true)
		draw_line(Vector2(land - 9.0, bar.end.y + 2.0), Vector2(land, bar.end.y + 2.0), Color(cream, strong), 2.0, true)
	var at := Vector2(on.call(speed), y)
	UiLook.piece(self, PackedVector2Array([at + Vector2(0, -7), at + Vector2(6, 0), at + Vector2(0, 7), at + Vector2(-6, 0)]), Color(UiLook.FOCUS, strong), 2.0)


## Spent ones leave a thin trace; the next one grows from its foot while the spring winds.
func _bolts(x: float, y: float, shots: float, strong: float) -> void:
	var marks := UiStroke.texture("bolts")
	var room := _bolts_tall()
	var tall := room - 4.0
	var step := _step()
	if shots < 1.0:
		UiStroke.dab(self, "red", Rect2(x + 8.0, y + 6.0, _bolts_wide() - 22.0, room - 12.0), strong)
	for i: int in roundi(Rules.num("player_arms.spring_size")):
		var hand := i * 3 % 5
		var part := clampf(shots - i, 0.0, 1.0)
		var box := Rect2(Vector2(x + i * step - tall * 0.31 + step * 0.5, y + 2.0), Vector2(tall * BOLT.x / BOLT.y, tall))
		if part < 1.0:
			draw_texture_rect_region(marks, box, Rect2(Vector2(hand * BOLT.x, BOLT.y), BOLT), Color(1.0, 1.0, 1.0, strong))
		if part > 0.02:
			var gone := 1.0 - part
			draw_texture_rect_region(marks, Rect2(box.position + Vector2(0.0, tall * gone), Vector2(box.size.x, tall * part)), Rect2(Vector2(hand * BOLT.x, BOLT.y * gone), Vector2(BOLT.x, BOLT.y * part)), Color(1.0, 1.0, 1.0, strong if part >= 1.0 else strong * 0.6))
