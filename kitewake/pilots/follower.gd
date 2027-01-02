class_name Follower
extends RefCounted
## Somebody who follows you because you are the one who knows the way: Barnaby in flight 7, twelve people later.
##
## He flies the path the kite before him flew, `later.follower_gap` behind it and beside it, where the wake lifts.
## Alone he is slow, in the wake a little faster, and you are faster than both: fly level for long and he drops
## off. A small climb, a wide turn or a weave keeps him. He holds his speed only by spreading his wings.
## One exception, like the rivals' `extra_pull`: for a few seconds after joining you he is pulled into his place.
## - WITH: he is close enough.
## - FADING: the gap grows. Slow down now.
## - LOST: more than `lead.lost_after` seconds out of the wake's reach. He rings once, circles where he is, and
##   answers your bell. Pass within `lead.rejoin_distance` and he joins the end of the line.
## Several stand in a line by `behind`. If one is lost, the next one closes up to whoever flies before him.
## Numbers: rules/numbers.json, groups `later` and `lead`, and pilots/habits.json, group `follower`.

signal state_changed(from: StringName, to: StringName, why: String)

const WITH := &"with"
const FADING := &"fading"
const LOST := &"lost"
const LAND := 1
## The strong wind never carries anybody faster than this, m/s.
const MOST_HURRY := 54.0

var state: StringName = WITH
## The kite he follows, by its id in the flight.
var behind := "player"
## His wing is torn: he never climbs by himself. Only the wake lifts him, and the pull with which he joins you;
## otherwise he could sink below your wake and never come back into it.
var torn := false
## He waits where he is, like somebody who was lost, until you pass close by or `join` is called.
var waits := false
## For Kite: so far behind another he still feels its wake.
var wake_reach := Rules.num("later.wake_length")
## Metres along the way between him and the kite he follows.
var gap := 0.0

static var _habits: Dictionary = {}

var _kite: Node3D = null
var _model: FlightModel = null
var _tick := 0
var _time := 0.0
var _out_for := 0.0
## He has just joined you: until then, or until he is in his place, he has a stronger wind, as the rivals do.
var _hurry_until := -INF
var _ring := false
var _answer_at := INF
var _middle := Vector3.ZERO
var _carrot := Vector3.ZERO
## Metres by which he has overtaken the one he follows. Then he slows down.
var _in_front := -INF
var _side := 1.0
var _beside := 0.0
var _way_round := Vector3.ZERO
var _way_until := -INF
var _numbers: Dictionary[StringName, float] = {}


func _init() -> void:
	Events.bell_rung.connect(_on_bell_rung)


## What the flight's file says about this kite: {"behind": "player", "reach": 50, "torn": true}, all optional.
func setup(entry: Dictionary) -> void:
	behind = str(entry.get("behind", "player"))
	wake_reach = float(entry.get("reach", wake_reach))
	torn = bool(entry.get("torn", false))


func think(kite: Node3D, delta: float) -> KiteInput:
	var model: FlightModel = kite.get(&"model")
	if model != _model:
		_begin(kite, model)
	_tick += 1
	_time += delta
	var asked := KiteInput.new()
	var leader := _leader()
	if state == LOST:
		if leader != null and leader.position.distance_to(_kite.position) < Rules.num("lead.rejoin_distance"):
			join()
		else:
			_steer(asked, _circle(_middle, _number(&"wait_radius")), Rules.num("later.follower_speed_alone"))
	if state != LOST:
		_follow(asked, leader, delta)
	if _time >= _answer_at:
		_answer_at = INF
		_ring = true
	asked.bell = _ring
	_ring = false
	return asked


func _begin(kite: Node3D, model: FlightModel) -> void:
	_kite = kite
	_model = model
	_time = 0.0
	_out_for = 0.0
	_answer_at = INF
	_way_until = -INF
	_carrot = kite.position - kite.basis.z * 30.0
	_middle = kite.position
	_hurry_until = _number(&"hurry")
	_go(LOST if waits else WITH, "a new start")


## True for him and for all who fly behind him while he waits: a group circles together and comes together.
func waits_for_you() -> bool:
	var pilot := self
	for i in 20:
		if pilot.waits:
			return true
		var kite := _kite_called(pilot.behind)
		var next: Variant = kite.get(&"pilot") if kite != null else null
		if not next is Follower or next == self:
			return false
		pilot = next
	return false


## Circles where he is until you come for him.
func wait_here() -> void:
	waits = true
	if _kite != null:
		_middle = _kite.position
		_go(LOST, "he waits")


## Comes to the end of your line, wherever he is. `most`: seconds of strong wind, at most, until he is in his place.
func join(most := _number(&"hurry")) -> void:
	if _kite == null:
		# Before his first tick: he simply begins behind whoever `behind` names.
		waits = false
		return
	if state != LOST:
		# He is in the line already, but if the one before him has only just come, he hurries with him.
		if _is_in_a_hurry(_leader()) and not _hurries():
			_hurry_until = _time + most
		return
	_join_the_end(waits)
	waits = false
	_go(WITH, "you came for him")
	_out_for = 0.0
	_hurry_until = _time + most


func _follow(asked: KiteInput, leader: Node3D, delta: float) -> void:
	if leader == null:
		_steer(asked, _circle(_middle, _number(&"wait_radius")), Rules.num("later.follower_speed_alone"))
		return
	if _tick % 3 == 1:
		_find_the_way(leader)
	_judge(delta)
	# As fast as the leader when the gap is right. Never faster than his kite: the wake makes the difference.
	var able := lerpf(Rules.num("later.follower_speed_alone"), Rules.num("later.follower_speed_in_wake"),
			clampf(_model.wake / Rules.num("later.wake_lift"), 0.0, 1.0))
	if gap < Rules.num("later.follower_gap") + 3.0 and _kite.basis.z.dot(leader.basis.z) > 0.9 \
			and _model.speed > float(leader.get(&"speed")) - 1.0 and absf(_kite.position.y - leader.position.y) < 5.0 \
			and not _is_in_a_hurry(leader):
		_hurry_until = -INF
	if _hurries():
		able = _number(&"hurry_speed")
		if _is_in_a_hurry(leader):
			# A long line would take minutes if each could only close his own gap after the one before him.
			able = maxf(able, minf(float(leader.get(&"speed")) + 8.0, MOST_HURRY))
		if _model.speed < able:
			_model.speed += _number(&"hurry_pull") * delta
	if _in_front > 0.0:
		able = _number(&"slowest")
	var wanted := float(leader.get(&"speed")) + (gap - Rules.num("later.follower_gap")) * _number(&"close_up")
	_steer(asked, _carrot - _kite.position, minf(maxf(wanted, _number(&"slowest")), able))


## Whoever follows somebody who is still catching up would lose him again as soon as he had his place.
func _is_in_a_hurry(leader: Node3D) -> bool:
	var pilot: Variant = leader.get(&"pilot") if leader != null else null
	return pilot is Follower and pilot.state != LOST and pilot._hurries()


func _hurries() -> bool:
	return _time < _hurry_until


## Where he is beside the leader's path, how far behind, and the place on it for which he aims.
func _find_the_way(leader: Node3D) -> void:
	var places: PackedVector3Array = leader.call(&"path", _number(&"path_seconds"))
	var at := _kite.position
	var least := INF
	var nearest := 0
	var along := 0.0
	var done := 0.0
	for i in places.size():
		if i > 0:
			done += places[i].distance_to(places[i - 1])
		var off := places[i].distance_squared_to(at)
		if off < least:
			least = off
			nearest = i
			along = done
	var aside := sqrt(least)
	if nearest == places.size() - 1:
		# He is behind all that is known of the way, as after a restart: the rest of it counts too.
		along += aside
	gap = along if aside < _number(&"beside_most") else maxf(along, at.distance_to(leader.position))
	# On the other side of the line than the one before him, so that a long line stays on your path.
	var before: Variant = leader.get(&"pilot")
	_side = -before._side if before is Follower else 1.0
	var ahead := _number(&"look_ahead")
	var place := places[0]
	var way := -leader.basis.z
	for i in range(nearest, 0, -1):
		var piece := places[i - 1] - places[i]
		if piece.length() > 0.01:
			way = piece.normalized()
		ahead -= piece.length()
		place = places[i - 1]
		if ahead <= 0.0:
			break
	_in_front = (at - leader.position).dot(-leader.basis.z)
	if ahead > 0.0:
		way = -leader.basis.z
		place += way * (ahead + maxf(_in_front, 0.0))
	var right := Vector3(-way.z, 0.0, way.x).normalized() * _side
	# Where you flew there is no rock. Beside it there may be: then he comes in behind you.
	var full := (Rules.list("later.wake_side")[0] + Rules.list("later.wake_side")[1]) * 0.5
	var free := _is_free(place, right * (full + 6.0)) and _is_free(at, place + right * full - at)
	_beside = move_toward(_beside, full if free else 0.0, 1.0)
	_carrot = place + right * _beside


func _judge(delta: float) -> void:
	if _hurries():
		return
	_out_for = _out_for + delta if gap > wake_reach else 0.0
	if _out_for > Rules.num("lead.lost_after"):
		_middle = _kite.position
		_ring = true
		_go(LOST, "too far behind")
	elif state == WITH and gap > wake_reach * _number(&"fades_from"):
		_go(FADING, "the gap grows")
	elif state == FADING and gap < wake_reach * _number(&"fades_until"):
		_go(WITH, "he has caught up")


## The nearest one before him who is not lost.
func _leader() -> Node3D:
	if Game.world == null:
		return null
	var name := behind
	for i in 20:
		var kite := _kite_called(name)
		if kite == null:
			return Game.world.player
		var pilot: Variant = kite.get(&"pilot")
		if pilot is Follower and (pilot.state == LOST and not pilot.waits or kite.get(&"fallen") == true):
			name = pilot.behind
			continue
		return kite if kite != _kite else Game.world.player
	return Game.world.player


## Behind the last of those who still follow. `with_others`: those who waited behind him stay behind him.
func _join_the_end(with_others := false) -> void:
	var last := "player"
	for i in 20:
		var next := ""
		for kite: Node3D in Game.world.kites():
			var pilot: Variant = kite.get(&"pilot")
			if kite != _kite and pilot is Follower and pilot.state != LOST and not pilot.waits_for_you() and pilot._leader().name == last:
				next = kite.name
		if next.is_empty():
			break
		last = next
	# Whoever flew behind him has closed up already, and must not follow him now.
	for kite: Node3D in Game.world.kites():
		var pilot: Variant = kite.get(&"pilot")
		if kite != _kite and not with_others and pilot is Follower and pilot.behind == str(_kite.name):
			pilot.behind = behind
	behind = last


func _kite_called(name: String) -> Node3D:
	for kite: Node3D in Game.world.kites():
		if kite.name == name:
			return kite
	return null


## Every lost one answers, one after the other: the nearer, the sooner.
func _on_bell_rung(kite: Node3D, at: Vector3) -> void:
	if state != LOST or Game.world == null or kite != Game.world.player or not is_instance_valid(_kite):
		return
	var far := at.distance_to(_kite.position)
	if far < Rules.num("later.bell_reach"):
		_answer_at = _time + 2.0 * far / Rules.num("later.bell_sound_speed")


# Steering

func _circle(middle: Vector3, radius: float) -> Vector3:
	var off := Vector3(middle.x - _kite.position.x, 0.0, middle.z - _kite.position.z)
	var away := maxf(off.length(), 1.0)
	var lead := asin(radius / away) if away > radius else PI / 2.0 + (radius - away) / radius * 0.6
	return ((off / away) if off.length() > 0.1 else -_kite.basis.z).rotated(Vector3.UP, lead) * 40.0 + Vector3.UP * (middle.y - _kite.position.y)


## Towards `wish`, round rock, no faster than `most`.
func _steer(asked: KiteInput, wish: Vector3, most: float) -> void:
	var ahead := -_kite.basis.z
	wish = _round_rock(ahead, wish)
	var level := Vector2(wish.x, wish.z)
	var turn := Vector2(ahead.x, ahead.z).angle_to(level) if level.length() > 0.1 else 0.0
	var nose := atan2(wish.y, maxf(level.length(), 20.0))
	# The wake carries him up, so level flight needs a lower nose.
	nose -= atan2(_model.wake, maxf(_model.speed, 10.0))
	nose = clampf(nose, deg_to_rad(-20.0), 0.0 if torn and not _hurries() else deg_to_rad(_number(&"climb")))
	if _model.speed < _number(&"slowest"):
		nose = minf(nose, deg_to_rad(-6.0))
	asked.steer = (Vector2(turn, nose - _model.pitch) * _number(&"steer_gain") / _model.turn_rate(_model.speed)).limit_length(1.0)
	asked.spread = clampf((_model.speed - most) * 0.5, 0.0, 1.0)


func _round_rock(ahead: Vector3, wish: Vector3) -> Vector3:
	if _time < _way_until:
		return _way_round
	if (_tick + 2) % 6 != 0:
		return wish
	var far := _model.speed * _number(&"rock_seconds")
	if _is_free(_kite.position, ahead * far) and _is_free(_kite.position, wish.limit_length(far)):
		return wish
	for turn: float in [25.0, -25.0, 50.0, -50.0, 80.0, -80.0, 110.0, -110.0]:
		var way := Vector3(ahead.x, 0.0, ahead.z).normalized().rotated(Vector3.UP, deg_to_rad(turn))
		if _is_free(_kite.position, way * far):
			_way_round = way * 40.0
			_way_until = _time + 0.6
			return _way_round
	return wish


func _is_free(from: Vector3, way: Vector3) -> bool:
	if _kite == null or not _kite.is_inside_tree() or way.length() < 0.1:
		return true
	var ray := PhysicsRayQueryParameters3D.create(from, from + way, LAND)
	return _kite.get_world_3d().direct_space_state.intersect_ray(ray).is_empty()


func _go(next: StringName, why: String) -> void:
	if next == state:
		return
	var before := state
	state = next
	state_changed.emit(before, next, why)


func _number(key: StringName) -> float:
	if not _numbers.has(key):
		if _habits.is_empty():
			var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(Rival.HABITS))
			_habits = data if data is Dictionary else {}
		_numbers[key] = float(_habits["follower"][key]["value"])
	return _numbers[key]
