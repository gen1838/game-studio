class_name UiLamps
extends Control
## Twelve small lamps on the mirror's rim, one for each kite that follows you, from the top and round with the clock in
## the order of their places. You ring; within lead.roll_call_time they answer one after the other, front to back.
## Who is there gives a full lamp with rays, who is lost an empty ring: that can be told without the colours.
## flights/facts.gd says who: `roll`, `lit` and `rolled_at`. Without a roll nothing shows.

enum { WAITING, THERE, LOST }

const CELL := 96.0
const ACROSS := 24.0
## How long they stay after the last answer, and how long one takes to come up, in seconds.
const STAY := 3.0
const COMES := 0.12

## What each lamp says now, in the order of the roll.
var says: Array[int] = []
## Who is asked instead of the flight. For checks only.
var asks: Object = null

## When this call began and when the last ring was, in the flight's seconds.
var _began := -INF
var _rang := -INF
var _now := 0.0
var _picture: Texture2D = null


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	_picture = load("res://ui/lamps.png")


func clear() -> void:
	says.clear()
	_began = -INF
	_rang = -INF
	queue_redraw()


## True from the ring until the lamps go.
func are_on() -> bool:
	return not says.is_empty()


func look_at_flight() -> void:
	var facts := asks
	if facts == null and Game.world != null and Game.world.runner != null:
		facts = Game.world.runner.get(&"facts")
	var roll: Variant = facts.get(&"roll") if facts != null else null
	if not roll is Array or roll.is_empty() or facts.get(&"rolled_at") == -INF:
		if are_on():
			clear()
		return
	follow(roll, facts.get(&"lit"), facts.get(&"rolled_at"), facts.get(&"seconds"))


## `roll`: everybody, front to back. `there`: who answered the last ring. A ring while the answers still come does not begin
## again, and a later one leaves every lamp as it is until its turn: nothing goes dark in between, so nothing flashes.
func follow(roll: Array, there: Array, rang: float, now: float) -> void:
	var takes := Rules.num("lead.roll_call_time")
	if rang != _rang:
		if says.size() != roll.size() or now - _began > takes:
			_began = rang
		_rang = rang
	_now = now
	if now - _began > takes + STAY or now < _began:
		says.clear()
	else:
		if says.size() != roll.size():
			says.resize(roll.size())
			says.fill(WAITING)
		for i: int in roll.size():
			if now >= _turn(i):
				says[i] = THERE if roll[i] in there else LOST
	queue_redraw()


## The moment lamp `i` answers. The last one answers when the time is over.
func _turn(i: int) -> float:
	return _began + Rules.num("lead.roll_call_time") * (i + 1) / says.size()


func _draw() -> void:
	for i: int in says.size():
		var wide := ACROSS
		if says[i] != WAITING and not Options.on("reduce_motion"):
			wide *= lerpf(0.7, 1.0, clampf((_now - _turn(i)) / COMES, 0.0, 1.0))
		var at := size * 0.5 + Vector2.from_angle(TAU * i / says.size() - PI * 0.5) * (size.x - UiMirror.RIM) * 0.5
		draw_texture_rect_region(_picture, Rect2(at - Vector2.ONE * wide * 0.5, Vector2.ONE * wide), Rect2(CELL * says[i], 0.0, CELL, CELL))
