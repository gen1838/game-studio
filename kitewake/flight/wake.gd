class_name Wake
extends RefCounted
## The path one kite flew, and the lift it leaves on both sides of it: later.wake_* in rules/numbers.json.
## Every kite keeps one of these. Whoever flies beside another's path, close behind, is lifted by it; held
## level with the nose slightly down, that is speed. Never from your own path, and two wakes do not add up.
##
## Pure: no scene and no clock. `keep` is called once a tick.

## Ticks between two kept places: 0.1 s, about 3.5 m of flight.
const EVERY := 6

## Newest first. The way from the kite to the first of them is the youngest part of the path.
var places := PackedVector3Array()
var now := Vector3.ZERO

var _tick := 0
# Numbers, read once: twelve followers ask each other sixty times a second.
var _lift := Rules.num("later.wake_lift")
var _side := Rules.list("later.wake_side")
var _height := Feel.num("wake.height")
var _start := Feel.num("wake.start")
var _soft := Feel.num("wake.soft")
var _shake_radius := Rules.num("later.wake_shake_radius")
var _most := ceili(Feel.num("wake.path_seconds") * 60.0 / EVERY)


func _init(at := Vector3.ZERO) -> void:
	now = at
	places.append(at)


func keep(at: Vector3) -> void:
	now = at
	_tick += 1
	if _tick % EVERY != 0:
		return
	places.insert(0, at)
	if places.size() > _most:
		places.resize(_most)


## Where the kite was in the last seconds: first where it is now, then one place every 0.1 s.
func path(seconds: float) -> PackedVector3Array:
	var out := PackedVector3Array([now])
	out.append_array(places.slice(0, ceili(seconds * 60.0 / EVERY)))
	return out


## A place as seen from the path: x metres to the right of it, y metres above it, z metres behind the kite
## along it. INF if the place is not beside the last `reach` metres.
func beside(at: Vector3, reach: float) -> Vector3:
	var best := Vector3.INF
	var least := INF
	var behind := 0.0
	var newer := now
	for older: Vector3 in places:
		var piece := older - newer
		var length := piece.length()
		if length < 0.01:
			continue
		var way := piece / length
		var along := (at - newer).dot(way)
		var part := clampf(along, 0.0, length)
		var off := at - (newer + way * part)
		var far := off.length_squared()
		if far < least:
			least = far
			best = Vector3.INF
			# Ahead of the kite is not beside its path.
			if along >= 0.0 or behind > 0.0:
				var right := Vector3(way.z, 0.0, -way.x)
				if right.length() > 0.1:
					var side := off.dot(right.normalized())
					var over := off - right.normalized() * side
					best = Vector3(side, over.length() * (1.0 if over.y >= 0.0 else -1.0), behind + part)
		behind += length
		newer = older
		if behind > reach:
			break
	return best


## m/s upwards at a place, for somebody else.
func lift_at(at: Vector3, reach: float) -> float:
	# Far away is the usual case, and it is quick to tell.
	var farthest := reach + _side[1] + _height + _soft * 3.0
	if at.distance_squared_to(now) > farthest * farthest:
		return 0.0
	var place := beside(at, reach + _soft)
	if not place.is_finite():
		return 0.0
	return _lift * _within(absf(place.x), _side[0], _side[1]) * _within(absf(place.y), 0.0, _height) \
			* _within(place.z, _start, reach)


## How rough the air is right behind the kite, 0 to 1: all of it on the path, nothing later.wake_shake_radius
## away from it. So it never reaches the lift beside it.
func rough_at(at: Vector3, reach: float) -> float:
	if at.distance_to(now) > reach + _shake_radius:
		return 0.0
	var place := beside(at, reach)
	if not place.is_finite() or place.z < _start or place.z > reach:
		return 0.0
	return clampf(2.0 - 2.0 * Vector2(place.x, place.y).length() / _shake_radius, 0.0, 1.0)


## The middle of the lift on one side, for whoever shows it: `side` is 1 for the right, -1 for the left.
func line(side: float, reach: float, from := now) -> PackedVector3Array:
	var out := PackedVector3Array()
	var beside_it := side * (_side[0] + _side[1]) * 0.5
	var behind := 0.0
	var newer := from
	for older: Vector3 in places:
		var piece := older - newer
		var length := piece.length()
		if length < 0.01:
			continue
		var right := Vector3(piece.z, 0.0, -piece.x).normalized() * beside_it
		if out.is_empty() and behind + length > _start:
			out.append(newer + piece * (maxf(_start - behind, 0.0) / length) + right)
		if behind + length >= reach:
			out.append(newer + piece * ((reach - behind) / length) + right)
			break
		if not out.is_empty():
			out.append(older + right)
		behind += length
		newer = older
	return out


## Whether kites leave wakes in this flight: from flight wake.from_flight on, unless its file says otherwise.
static func blows(flight: Dictionary) -> bool:
	return bool(flight.get("wake", float(flight.get("order", 0)) >= Feel.num("wake.from_flight")))


## 1 from `least` to `most`, falling to 0 within wake.soft outside of both.
func _within(value: float, least: float, most: float) -> float:
	return clampf(minf(value - least, most - value) / _soft + 1.0, 0.0, 1.0)
