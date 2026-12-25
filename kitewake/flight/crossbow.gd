class_name Crossbow
extends RefCounted
## One kite's crossbow and its bolts on their way. Pure rules: no scene, no events, no chance.
## Speed winds the spring. A bolt flies straight on and remembers how fast its kite was when it left.
##
## Each tick, after the kite has moved: `wind`, `pull`, `fly`. Kite does this. A fight without a screen can
## do the same.


class Bolt:
	extends RefCounted
	var at := Vector3.ZERO
	var way := Vector3.FORWARD
	## The kite's speed when it shot, for `force`.
	var kite_speed := 0.0
	## Seconds until it drops.
	var left := 0.0


class Hit:
	extends RefCounted
	var mark: Node3D = null
	var bolt: Bolt = null
	## Where the bolt was, somewhere inside the radius.
	var at := Vector3.ZERO


## Shots wound into the spring. Part of a shot counts as wound, but does not fly.
var shots := 0.0
var bolts: Array[Bolt] = []
## True in the one tick in which the trigger found nothing. Once for each press.
var ran_dry := false

var bolt_speed := Rules.num("player_arms.bolt_speed")

var _wait := 0.0
var _told := false
var _size := Rules.num("player_arms.spring_size")
var _gap := Rules.num("player_arms.shot_gap")
var _life := Rules.num("player_arms.bolt_life")
var _wind_from := Feel.num("spring.wind_from")
var _wind_per_shot := Feel.num("spring.wind_per_shot")
var _wind_most := Feel.num("spring.wind_most")


## A new crossbow is fully wound.
func _init() -> void:
	shots = _size


func wind(speed: float, delta: float) -> void:
	shots = minf(shots + clampf((speed - _wind_from) / _wind_per_shot, 0.0, _wind_most) * delta, _size)


## The trigger, once a tick, held or not. Returns the bolt that left, or null.
func pull(held: bool, from: Vector3, way: Vector3, speed: float, delta: float) -> Bolt:
	ran_dry = false
	_wait = maxf(_wait - delta, 0.0)
	if not held:
		_told = false
		return null
	if _wait > 0.0001:
		return null
	if shots < 1.0:
		ran_dry = not _told
		_told = true
		return null
	shots -= 1.0
	_wait = _gap
	var bolt := Bolt.new()
	bolt.at = from
	bolt.way = way.normalized()
	bolt.kite_speed = speed
	bolt.left = _life
	bolts.append(bolt)
	return bolt


## Moves every bolt on by one tick. Swept, so that no bolt jumps over a kite.
## `rock_between`: (from, to) -> is there land between them?
func fly(delta: float, marks: Array[Node3D], radius: float, rock_between: Callable) -> Array[Hit]:
	var hits: Array[Hit] = []
	var flying: Array[Bolt] = []
	for bolt: Bolt in bolts:
		var from := bolt.at
		var to := from + bolt.way * bolt_speed * delta
		var hit: Hit = null
		for mark: Node3D in marks:
			var near := Geometry3D.get_closest_point_to_segment(mark.position, from, to)
			if near.distance_to(mark.position) < radius and (hit == null or near.distance_to(from) < hit.at.distance_to(from)):
				hit = Hit.new()
				hit.mark = mark
				hit.bolt = bolt
				hit.at = near
		if rock_between.call(from, to if hit == null else hit.at):
			continue
		if hit != null:
			hits.append(hit)
			continue
		bolt.at = to
		bolt.left -= delta
		if bolt.left > 0.0:
			flying.append(bolt)
	bolts = flying
	return hits


## Speed is force: how many times its damage a player's bolt does.
static func force(speed: float) -> float:
	return clampf(speed / Rules.num("flight.level_speed"), Rules.num("player_arms.force_low"), Rules.num("player_arms.force_high"))
