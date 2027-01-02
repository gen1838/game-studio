class_name Patrol
extends RefCounted
## Somebody who flies a path and must not notice you: Maud's patrol with its lamps in flight 13, Vesna with her
## mirror in 17. Never shoots. Where he looks you are noticed little by little: `sees` goes from 0 to 1 in
## `follow.seen_time` seconds and back in `follow.forget_time`. At 1 the state is CAUGHT and stays so.
## - Where he looks: `looks` "around" (the lamp goes round and round), "ahead" (it sweeps from side to side, and
##   behind him you are safe) or "back".
## - Without a lamp he looks back in a mirror, only `follow.mirror_look` seconds in every `follow.mirror_every`.
##   `follow.mirror_warning` seconds before, the signal `mirror_glints`.
## - Cloud hides you, and rock.
## - Ring your bell within reach and the lamp turns to where it rang, for a while.
## - The lamp never jumps: `follow.lamp_turn` degrees a second, or "lamp_turn" in his entry. With "lamp_wait": 4.5 it
##   shines straight ahead for so many seconds first.
## - The mirror sees less wide than a lamp: `follow.mirror_angle`.
## Numbers: rules/numbers.json, group `follow`, and pilots/habits.json, group `patrol`.

signal state_changed(from: StringName, to: StringName, why: String)
signal mirror_glints()

const FLYING := &"flying"
const LOOKING := &"looking"
const CAUGHT := &"caught"
const LAND := 1
## Metres between two looks for cloud along the light. Thinner cloud does not hide.
const CLOUD_STEP := 10.0

var state: StringName = FLYING
## 0 unseen, 1 caught.
var sees := 0.0
## "around", "ahead" or "back". May be changed at any time; the lamp turns there, it does not jump.
var looks := "ahead"
var lamp := true
## For looks: whether the lamp or the mirror is on you could be seen by, the way it points, its half angle in
## degrees and its reach in metres.
var looking_now := true
var lamp_way := Vector3.FORWARD
var lamp_angle := Rules.num("follow.sight_angle")
var lamp_reach := Rules.num("follow.sight_reach")
## Degrees a second.
var lamp_turn := Rules.num("follow.lamp_turn")
## Seconds in which the lamp shines straight ahead before it begins to sweep.
var lamp_wait := 0.0
## Points [x, y, z] in metres in the world, one after the other. After the last the first again, unless `loop` is
## false: then he flies straight on. May be changed at any time.
var path: Array = []:
	set(value):
		path = value.map(func(at: Variant) -> Vector3: return at if at is Vector3 else Vector3(at[0], at[1], at[2]))
		_next = 0
var loop := true
var speed := Rules.num("follow.patrol_speed")
## He sees you and says nothing: Vesna, at the end of flight 13.
var kind_to_you := false
static var _habits: Dictionary = {}

var _kite: Node3D = null
var _model: FlightModel = null
var _next := 0
var _time := 0.0
var _tick := 0
## Degrees of the lamp from straight ahead, to the right.
var _turned := 0.0
var _side := 1.0
var _heard_at := Vector3.ZERO
var _listens_until := -INF
var _lit := false


func _init() -> void:
	Events.bell_rung.connect(_on_bell_rung)


## {"path": [[x, y, z], ...], "speed": 26, "loop": false, "looks": "back", "lamp": false, "kind": true}
## Without "path" he keeps the one he has or flies straight on.
func setup(entry: Dictionary) -> void:
	path = entry.get("path", path)
	looks = str(entry.get("looks", looks))
	if looks not in ["around", "ahead", "back"]:
		push_error("Patrol: nobody can look \"%s\"" % looks)
		looks = "ahead"
	lamp = bool(entry.get("lamp", lamp))
	lamp_turn = float(entry.get("lamp_turn", lamp_turn))
	lamp_wait = float(entry.get("lamp_wait", lamp_wait))
	loop = bool(entry.get("loop", loop))
	speed = float(entry.get("speed", speed))
	kind_to_you = bool(entry.get("kind", kind_to_you))


func think(kite: Node3D, delta: float) -> KiteInput:
	var model: FlightModel = kite.get(&"model")
	if model != _model:
		_begin(kite, model)
	_time += delta
	_tick += 1
	_turn_lamp(delta)
	_look(delta)
	return _fly()


## In the light, and nothing between: also for lines and looks. May be asked at any time: before his first tick and
## after his kite has gone there is no light.
func is_lit(at: Vector3) -> bool:
	if not is_instance_valid(_kite):
		return false
	var to := at - _kite.position
	if not looking_now or to.length() > lamp_reach or rad_to_deg(lamp_way.angle_to(to)) > lamp_angle:
		return false
	return reach_along(to, to.length()) >= to.length() - 0.5


## Metres from his place that the light goes this way, at most `far` or lamp_reach: until cloud or rock stops it.
## The picture of the light asks here too, so that it never shows anything else than the rule.
func reach_along(way: Vector3, far := INF) -> float:
	if not is_instance_valid(_kite):
		return 0.0
	var from := _kite.position
	var along := way.normalized()
	var reach := minf(far, lamp_reach)
	if _kite.is_inside_tree():
		var hit := _kite.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(from, from + along * reach, LAND))
		if not hit.is_empty():
			reach = from.distance_to(hit["position"])
	var clear := 0.0
	while clear < reach:
		var next := minf(clear + CLOUD_STEP, reach)
		if Air.sample(from + along * next).cloud > 0.5:
			# Where exactly it begins.
			for i in 4:
				var middle := (clear + next) * 0.5
				if Air.sample(from + along * middle).cloud > 0.5:
					next = middle
				else:
					clear = middle
			return clear
		clear = next
	return reach


func _begin(kite: Node3D, model: FlightModel) -> void:
	_kite = kite
	_model = model
	_time = 0.0
	_turned = 0.0
	_listens_until = -INF
	_lit = false
	looking_now = true
	sees = 0.0
	lamp_way = -kite.basis.z
	# After a checkpoint he goes on from the point that lies ahead of him.
	_next = 0
	for i in path.size():
		if (path[i] - kite.position).dot(-kite.basis.z) > 0.0 and ((path[_next] - kite.position).dot(-kite.basis.z) <= 0.0 \
				or path[i].distance_to(kite.position) < path[_next].distance_to(kite.position)):
			_next = i
	_go(FLYING, "a new start")


func _turn_lamp(delta: float) -> void:
	var ahead := _flat(-_kite.basis.z)
	var wide := _number(&"sweep") * 0.5
	lamp_angle = Rules.num("follow.sight_angle" if lamp else "follow.mirror_angle")
	if not lamp:
		_use_mirror(ahead)
		return
	if _time < lamp_wait and _time >= _listens_until:
		lamp_way = ahead
		return
	var wanted := _side * wide
	if _time < _listens_until:
		wanted = rad_to_deg(ahead.signed_angle_to(_flat(_heard_at - _kite.position), Vector3.DOWN))
	elif looks == "around":
		wanted = _turned + 90.0
	elif looks == "back":
		wanted = 180.0 - _side * wide
	var off := wrapf(wanted - _turned, -180.0, 180.0)
	# On the light side he does not sweep on while he is wondering who you are.
	if _lit and not kind_to_you and _time >= _listens_until:
		off = 0.0
	_turned = wrapf(_turned + clampf(off, -1.0, 1.0) * minf(absf(off), lamp_turn * delta), -180.0, 180.0)
	if absf(off) < 1.0 and not _lit:
		_side = -_side
	lamp_way = ahead.rotated(Vector3.DOWN, deg_to_rad(_turned))
	var at := _you()
	if _time < _listens_until:
		lamp_way.y = clampf((_heard_at.y - _kite.position.y) / maxf(_heard_at.distance_to(_kite.position), 1.0), -0.5, 0.5)
	elif at.is_finite() and _lit:
		lamp_way.y = clampf((at.y - _kite.position.y) / maxf(at.distance_to(_kite.position), 1.0), -0.3, 0.3)
	lamp_way = lamp_way.normalized()


func _use_mirror(ahead: Vector3) -> void:
	var every := Rules.num("follow.mirror_every")
	var before := fmod(maxf(_time - 1.0 / 60.0, 0.0), every)
	var now := fmod(_time, every)
	var begins := every - Rules.num("follow.mirror_look")
	var warns := begins - Rules.num("follow.mirror_warning")
	if before < warns and now >= warns:
		mirror_glints.emit()
	looking_now = now >= begins
	lamp_way = ahead if looks == "ahead" else -ahead


func _look(delta: float) -> void:
	if state == CAUGHT:
		return
	if _tick % 3 == 0:
		var at := _you()
		_lit = at.is_finite() and is_lit(at)
	if kind_to_you:
		return
	sees = clampf(sees + (delta / Rules.num("follow.seen_time") if _lit else -delta / Rules.num("follow.forget_time")), 0.0, 1.0)
	if sees >= 1.0:
		_go(CAUGHT, "in the light for too long")
	elif _lit and state == FLYING:
		_go(LOOKING, "something in the light")
	elif sees <= 0.0 and state == LOOKING:
		_go(FLYING, "nothing there")


func _fly() -> KiteInput:
	var wish := Vector3.ZERO
	if _next < path.size():
		var to: Vector3 = path[_next] - _kite.position
		if to.length() < _number(&"near") or to.length() < _number(&"near") * 3.0 and to.dot(-_kite.basis.z) < 0.0:
			_next += 1
			if _next >= path.size() and loop:
				_next = 0
	if _next < path.size():
		wish = Steering.toward(_kite, path[_next])
	wish.z = clampf((_model.speed - speed) * 0.5, 0.0, 1.0)
	return Steering.ask(_kite, wish)


func _you() -> Vector3:
	return Game.world.player.position if Game.world != null and Game.world.player != null else Vector3.INF


func _on_bell_rung(kite: Node3D, at: Vector3) -> void:
	if not is_instance_valid(_kite) or Game.world == null or kite != Game.world.player or state == CAUGHT:
		return
	if lamp and at.distance_to(_kite.position) < Rules.num("later.bell_reach"):
		_heard_at = at
		_listens_until = _time + _number(&"listens")


func _go(next: StringName, why: String) -> void:
	if next == state:
		return
	var before := state
	state = next
	state_changed.emit(before, next, why)


func _number(key: StringName) -> float:
	if _habits.is_empty():
		var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(Rival.HABITS))
		_habits = data["patrol"] if data is Dictionary else {}
	return float(_habits[key]["value"])


static func _flat(way: Vector3) -> Vector3:
	var level := Vector3(way.x, 0.0, way.z)
	return level.normalized() if level.length() > 0.001 else Vector3.FORWARD
