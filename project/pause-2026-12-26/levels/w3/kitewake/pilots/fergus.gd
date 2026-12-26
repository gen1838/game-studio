class_name Fergus
extends Rival
## Fergus, flight 11. The same fight as Rival, but cloud is his home.
## - First half: he hides in the nearest cloud, state HIDE. His cracked bell in there answers yours and rings by
##   itself, always as a false one. Go to it and he is on your tail at once. Keep away and he has to come out:
##   state COMES_OUT, in plain sight for a while before he whistles.
## - After an attack he flees into the nearest cloud, but not before the opening you earned is over.
## - From half his hull on he is silent and comes to your bell: the habit COMES_TO_BELL of Rival.
## He hears you in cloud as well as he sees you outside. The flight gives him its clouds through `warm_air`.
## Numbers: groups `fergus` in rules/numbers.json and pilots/habits.json, the rest from `first_rival`.

const HIDE := &"hide"
const COMES_OUT := &"comes_out"

## The cloud he uses: an entry of the flight's "air", or empty.
var cloud: Dictionary = {}
## Where his cracked bell hangs.
var bell_at := Vector3.INF

var _next_stroke := INF
var _came_out_at := -INF


func _init() -> void:
	super()
	_group = &"fergus"
	introduces_himself = false


## {"place": [x, y, z]} is only needed in a flight without clouds.
func setup(entry: Dictionary) -> void:
	super(entry)
	if not entry.has("habit"):
		habit = COMES_TO_BELL
		habit_at = float(entry.get("habit_at", 0.5))


func number(key: StringName) -> float:
	if key == &"attack_distance_min":
		return Rules.list("fergus.distance")[0]
	if key == &"attack_distance_max":
		return Rules.list("fergus.distance")[1]
	return super(key)


func _begin(kite: Node3D, model: FlightModel) -> void:
	if not place.is_finite():
		place = kite.position
	_next_stroke = INF
	_came_out_at = -INF
	super(kite, model)


func _sees_nothing() -> bool:
	return false


func _may_attack() -> bool:
	return super() and _time - _came_out_at > number(&"seen_first")


## While you may shoot at him he goes round clouds: an opening you cannot see is none.
func _is_free(way: Vector3) -> bool:
	if not super(way):
		return false
	if open:
		for part: float in [0.35, 0.7, 1.0]:
			if Air.sample(_at + way * _speed * 2.5 * part).cloud > 0.1:
				return false
	return true


func _choose(delta: float) -> Vector3:
	if state in [COMES_OUT, GET_BEHIND, DIVE, FRONT] and _distance > number(&"dive_from"):
		_run(delta)
	match state:
		HIDE: return _hide()
		COMES_OUT: return _come_out()
	return super(delta)


func _gain() -> Vector3:
	if _may_wait and _time - _turned_at >= number(&"turn_climb"):
		_go_home()
		if not _has_habit():
			_may_wait = false
			_next_stroke = _time + 1.0
			_go(HIDE, "back to his bell")
			return _hide()
	return super()


func _hide() -> Vector3:
	if _time >= _next_stroke:
		_next_stroke = _time + number(&"lure_every")
		Events.bell_answered.emit(_kite, bell_at, true)
	if _you.distance_to(bell_at) < number(&"lure_near"):
		_go(GET_BEHIND, "you went to his bell")
		_rested_at = _time
	elif _since > number(&"lure_patience") or _since > number(&"lure_alone") and _distance > Rules.num("later.bell_reach"):
		_came_out_at = _time
		_go(COMES_OUT, "you would not come")
	return _circle(bell_at, bell_at.y, number(&"hide_radius"))


func _come_out() -> Vector3:
	if _since > number(&"seen_first"):
		_go(GET_BEHIND, "you have seen him")
		_rested_at = _time
	return _pitched((_you - _at).normalized(), number(&"climb_out_angle") if _speed > number(&"climb_speed") else 3.0)


func _stop_waiting(why: String) -> void:
	_came_out_at = _time
	super(why)


## With his last bolt gone he runs, or at his speed he would never come past you, and be open behind your back.
func _pass() -> Vector3:
	_run(1.0 / Engine.physics_ticks_per_second)
	return super()


## If you have earned an opening he flies straight on until it is over, like everybody. If not, home at once.
func _leave(delta: float) -> Vector3:
	var wish := super(delta)
	if open or state != LEAVE:
		return wish
	_go_home()
	wish = (bell_at - _at).normalized()
	return _pitched(wish, clampf(_pitch_of(wish), -15.0, number(&"climb_out_angle") if _speed > number(&"climb_speed") else 3.0))


## Whoever circles shows him his tail only for a moment. Going for it cost him 18 s, and 71 s went by without a whistle.
func _flies_on() -> bool:
	return _your_way.length() > 0.6


func _on_bell_rung(kite: Node3D, at: Vector3) -> void:
	super(kite, at)
	if _kite == null or state != HIDE or kite != target or at.distance_to(bell_at) > Rules.num("later.bell_reach"):
		return
	_next_stroke = minf(_next_stroke, _time + 2.0 * at.distance_to(bell_at) / Rules.num("later.bell_sound_speed"))


## Chooses the cloud nearest to him now.
func _go_home() -> void:
	cloud = {}
	bell_at = place
	var nearest := INF
	for air: Dictionary in warm_air:
		if air.get("kind") != "cloud":
			continue
		var middle := Vector3(air["at"][0], air["at"][1], air["at"][2])
		if middle.distance_to(_at) < nearest:
			nearest = middle.distance_to(_at)
			cloud = air
			bell_at = middle
	place = bell_at
