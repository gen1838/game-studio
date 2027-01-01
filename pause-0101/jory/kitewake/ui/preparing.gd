class_name UiCover
extends Control
## The sheet in front of a flight that is being made ready: the same painted sky as title and harbour, so that only
## the card changes, and on the card the flight's name and a kite on its course. core/preparing.gd shows it and calls
## `show_part`, which may move the picture only between two steps. Nothing here needs a shader of its own.
##
## It comes at once before every flight, also when there is nothing to prepare: then it says for the moment in which
## the world is built which flight comes. The kite then stands at the start of its course and promises no more.

const WIDE := 640.0
const PAD := 34.0
const COURSE := 104.0
## Height of the letters of the name, if there is room.
const NAME := 40.0
const NAME_LEAST := 18.0

## The flight that comes. The ui says it before it asks Game: until the world is built, Game knows only the last one.
static var flight := ""

var part := 0.0
var words := ""
var above := ""

var _scenery := UiScenery.new()
var _card := Control.new()


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_STOP
	add_child(_scenery)
	add_child(_card)
	_card.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_card.mouse_filter = MOUSE_FILTER_IGNORE
	_card.draw.connect(_draw_card)
	resized.connect(_card.queue_redraw)


## From 0 to 1. 0 also means: a new flight.
func show_part(to: float) -> void:
	part = clampf(to, 0.0, 1.0)
	if part <= 0.0:
		# Once the world stands, Game itself knows best, whoever began the flight.
		var data := UiFlights.called(Game.flight if Game.phase == Game.FLYING or flight.is_empty() else flight)
		words = UiFlights.words(data, "title") if not data.is_empty() else UiText.of("practice")
		# One between two others (22.5) has no number: "Flight 22" is the one before it.
		above = UiText.of("flight") % int(data["order"]) if data.has("order") and is_equal_approx(data["order"], roundf(data["order"])) else ""
		# In the harbour its wooden deck stays where it is, also when the world is built behind the cover.
		var deck := Game.phase == Game.HARBOUR if Game.phase in [Game.TITLE, Game.HARBOUR] else _scenery.deck
		if _scenery.deck != deck:
			_scenery.deck = deck
			_scenery.queue_redraw()
	_card.queue_redraw()


## The card in the middle, as large as its words need.
func box() -> Rect2:
	var wide := minf(WIDE * lerpf(1.0, UiLook.text_scale, 0.5), size.x - UiLook.MARGIN * 2.0)
	var tall := PAD * 2.0 + _above_high() + _letter(wide) + 18.0 + COURSE
	return Rect2((size - Vector2(wide, tall)) * 0.5, Vector2(wide, tall))


func _above_high() -> float:
	return 0.0 if above.is_empty() else UiLook.font().get_height(UiLook.size(UiLook.BODY)) + 10.0


## A long name gets smaller letters instead of a second line.
func _letter(wide: float) -> float:
	var high := NAME * lerpf(1.0, UiLook.text_scale, 0.5)
	while high > NAME_LEAST and UiLook.letters_width(words, high) > wide - PAD * 2.0:
		high -= 1.0
	return high


func _draw_card() -> void:
	if size.x < 100.0:
		return
	var card := box()
	_card.draw_style_box(UiPaper.panel(UiLook.PLATE, 7), card)
	var y := card.position.y + PAD
	var middle := card.get_center().x
	if not above.is_empty():
		var high := UiLook.size(UiLook.BODY)
		_card.draw_string(UiLook.font(), Vector2(card.position.x, y + UiLook.font().get_ascent(high)), above, HORIZONTAL_ALIGNMENT_CENTER, card.size.x, high, UiLook.DANGER)
		y += _above_high()
	var letter := _letter(card.size.x)
	UiLook.letters(_card, words, Vector2(middle - UiLook.letters_width(words, letter) * 0.5, y), letter, UiLook.INK)
	_draw_course(Rect2(card.position.x + PAD + 46.0, card.end.y - PAD - COURSE, card.size.x - PAD * 2.0 - 64.0, COURSE))


## The way as a thread: sewn stitches still to fly, a whole orange cord behind the kite. With less motion the kite rests
## at its start and only the cord grows.
func _draw_course(room: Rect2) -> void:
	var still := Options.on("reduce_motion")
	var at := func(share: float) -> Vector2:
		var x := room.position.x + room.size.x * share
		return Vector2(x, room.get_center().y - (0.0 if still else sin(share * PI * 2.0) * 15.0))
	const STEPS := 72
	for i: int in range(0, STEPS, 2):
		_card.draw_line(at.call(float(i) / STEPS), at.call(float(i + 1) / STEPS), UiLook.INK, 3.0, true)
	var flown := PackedVector2Array()
	for i: int in STEPS + 1:
		if float(i) / STEPS < part:
			flown.append(at.call(float(i) / STEPS))
	flown.append(at.call(part))
	if flown.size() > 1:
		_card.draw_polyline(flown, UiLook.INK, 11.0, true)
		_card.draw_polyline(flown, UiLook.FOCUS, 6.0, true)
	for end: float in [0.0, 1.0]:
		UiLook.piece(_card, UiLook.ring(at.call(end), Vector2(8, 8)), UiLook.FOCUS if end < part or end <= 0.0 else UiLook.PLATE, 3.0)
	var there := kite_share()
	_draw_kite(at.call(there), (at.call(there) as Vector2).angle_to_point(at.call(there + 0.01)))


## Where on its course the kite stands, 0 to 1.
func kite_share() -> float:
	return 0.0 if Options.on("reduce_motion") else part


## Tam's kite from above, its nose to the right: swept cloth wings with a scalloped edge, orange tips, two tails, and
## her red hair and scarf.
func _draw_kite(middle: Vector2, angle: float) -> void:
	var pose := Transform2D(angle, middle)
	var put := func(points: Array) -> PackedVector2Array:
		var found := PackedVector2Array()
		for point: Vector2 in points:
			found.append(pose * point)
		return found
	for side: float in [-1.0, 1.0]:
		var tail := put.call([Vector2(-14, side * 4), Vector2(-26, side * 9), Vector2(-37, side * 6), Vector2(-49, side * 11)]) as PackedVector2Array
		_card.draw_polyline(tail, UiLook.INK, 7.0, true)
		_card.draw_polyline(tail, UiLook.LIGHT, 3.0, true)
	for side: float in [-1.0, 1.0]:
		var wing: PackedVector2Array = put.call([Vector2(20, 0), Vector2(20, side * 12), Vector2(16, side * 26), Vector2(6, side * 39), Vector2(-9, side * 49), Vector2(-5, side * 38), Vector2(-11, side * 33), Vector2(-4, side * 26), Vector2(-13, side * 19), Vector2(-6, side * 12), Vector2(-15, side * 6), Vector2(-14, 0)])
		UiLook.piece(_card, wing, UiLook.LIGHT, 3.0)
		UiLook.piece(_card, put.call([Vector2(6, side * 39), Vector2(-9, side * 49), Vector2(-5, side * 38)]), UiLook.FOCUS, 2.5)
		for rib: Array in [[Vector2(20, 3), Vector2(-13, 19)], [Vector2(19, 13), Vector2(-11, 33)]]:
			_card.draw_line(pose * Vector2(rib[0].x, side * rib[0].y), pose * Vector2(rib[1].x, side * rib[1].y), UiLook.INK, 1.5, true)
	_card.draw_line(pose * Vector2(25, 0), pose * Vector2(-19, 0), UiLook.INK, 5.0, true)
	var scarf := put.call([Vector2(0, 0), Vector2(-11, 4), Vector2(-22, -2), Vector2(-34, 3)]) as PackedVector2Array
	_card.draw_polyline(scarf, UiLook.INK, 9.0, true)
	_card.draw_polyline(scarf, UiLook.FOCUS, 5.0, true)
	UiLook.piece(_card, UiLook.ring(middle, Vector2(7.5, 7.5), 18), UiLook.DANGER, 2.5)
