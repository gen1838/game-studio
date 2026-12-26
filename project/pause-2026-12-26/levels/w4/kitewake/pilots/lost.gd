class_name Lost
extends Follower
## Barnaby lost in cloud, flight 7. He cannot find up.
## - CALLING: he circles his place and rings much too fast. When you ring he stops, listens and answers: after
##   2 s, then after 1, then at once, because he begins to trust you.
## - BOLTING: the first time you come near he takes fright and flees a short way, never out of the cloud.
##   After that he comes a little way towards every ring of yours, and each time he counts from
##   further off as found, so whoever keeps ringing has him in the end.
## - FOUND: you are beside him. From here the flight gives his kite to follower.gd, with a torn wing.
## Numbers: pilots/habits.json, group `lost`.

const CALLING := &"calling"
const BOLTING := &"bolting"
const FOUND := &"found"

## The middle of his circle, in metres in the world. Without it, where he begins.
var place := Vector3.INF
## How often he has answered your bell.
var answers := 0

var _listens_until := -INF
var _next_ring := 0.0
var _bolted := false
var _flee_until := -INF
var _heard_at := Vector3.ZERO
var _goes_until := -INF
## Two who circle in white can miss each other for ever, so each ring near him makes this wider.
var _found_near := 0.0
var _flee_to := Vector3.ZERO


func _init() -> void:
	super()
	state = CALLING


## {"place": [x, y, z]}
func setup(entry: Dictionary) -> void:
	if entry.has("place"):
		place = Vector3(entry["place"][0], entry["place"][1], entry["place"][2])


func think(kite: Node3D, delta: float) -> KiteInput:
	var model: FlightModel = kite.get(&"model")
	if model != _model:
		_begin(kite, model)
	_tick += 1
	_time += delta
	var you: Node3D = Game.world.player if Game.world != null else null
	var far := you.position.distance_to(kite.position) if you != null else INF
	if state == CALLING and not _bolted and far < _own(&"bolt_near"):
		_bolt(you)
	elif state == BOLTING and _time > _flee_until:
		_middle = _kite.position
		_go(CALLING, "out of breath")
	elif state == CALLING and _bolted and far < _found_near:
		_go(FOUND, "you are beside him")
	_ring_the_bell()
	var asked := KiteInput.new()
	if state == BOLTING:
		_steer(asked, _flee_to - _kite.position, Rules.num("flight.level_speed"))
	elif _time < _goes_until and Air.sample(_kite.position + (_heard_at - _kite.position).limit_length(40.0)).cloud > 0.5:
		_steer(asked, _heard_at - _kite.position, Rules.num("later.follower_speed_alone"))
	else:
		_steer(asked, _circle(_middle, _own(&"radius")), Rules.num("later.follower_speed_alone"))
	return asked


func _begin(kite: Node3D, model: FlightModel) -> void:
	_kite = kite
	_model = model
	_time = 0.0
	_answer_at = INF
	_way_until = -INF
	_listens_until = -INF
	_next_ring = _own(&"ring_every")
	_bolted = false
	_goes_until = -INF
	_found_near = _own(&"found_near")
	answers = 0
	_middle = place if place.is_finite() else kite.position
	_go(CALLING, "a new start")


## Much faster than a kite's bell may be rung by hand, but never quicker than two flashes a second.
func _ring_the_bell() -> void:
	if _time >= _answer_at:
		_answer_at = INF
		answers += 1
		Events.bell_answered.emit(_kite, _kite.position, false)
	elif state == CALLING and _time > _listens_until and _time >= _next_ring:
		_next_ring = _time + _own(&"ring_every")
		Events.bell_rung.emit(_kite, _kite.position)


func _on_bell_rung(kite: Node3D, at: Vector3) -> void:
	if state == FOUND or Game.world == null or kite != Game.world.player or not is_instance_valid(_kite):
		return
	if at.distance_to(_kite.position) > Rules.num("later.bell_reach"):
		return
	_answer_at = _time + maxf(_own(&"first_answer") - answers, 0.0)
	_listens_until = _answer_at + _own(&"listens")
	if _bolted and state == CALLING:
		# Every ring brings him nearer, as long as there is cloud to hide in and nothing in the way.
		if at.distance_to(_kite.position) < _own(&"found_most"):
			_found_near = minf(_found_near + _own(&"found_wider"), _own(&"found_most"))
		# At his own height: he shows where the cloud is still light, and does not sink with you.
		at.y = _middle.y
		var nearer := _middle.move_toward(at, _own(&"comes_nearer"))
		if Air.sample(nearer).cloud > 0.5 and _is_free(_middle, nearer - _middle):
			_middle = nearer
		_heard_at = at
		_goes_until = _time + _own(&"goes_for")


## Away from you, but only where the cloud still hides him and nothing is in the way.
func _bolt(you: Node3D) -> void:
	_bolted = true
	_flee_until = _time + _own(&"bolt_time")
	var away := _kite.position - you.position
	away.y = 0.0
	away = away.normalized() if away.length() > 0.1 else -_kite.basis.z
	var far := _own(&"bolt_time") * Rules.num("flight.level_speed")
	_flee_to = _middle
	for turn: float in [0.0, 40.0, -40.0, 80.0, -80.0, 120.0, -120.0]:
		var way := away.rotated(Vector3.UP, deg_to_rad(turn)) * (far + _own(&"radius") * 2.0)
		if Air.sample(_kite.position + way).cloud > 0.5 and _is_free(_kite.position, way):
			_flee_to = _kite.position + way
			break
	_go(BOLTING, "you gave him a fright")


func _own(key: StringName) -> float:
	if not _numbers.has(key):
		_number(&"climb")
		_numbers[key] = float(_habits["lost"][key]["value"])
	return _numbers[key]
