extends FlightPiece
## Catch drifting crates with the line, in any order: come close, slow and straight, and throw.
## {"piece": "hook", "crates": [{"id": "left", "at": [x, y, z], "drift": [x, y, z]}]}. `drift` in m/s. Optional:
##   "lost_below": height at which it is lost in the cloud, and the flight goes back to its last checkpoint
##   "shy": it jerks away from a kite that comes near faster than so many m/s, and is upset for a while
## Close is `carry.hook_reach`, slow is `carry.hook_speed_max`. The line flies for a moment, so a throw a
## little early still catches.

## Seconds in which a thrown line catches.
const LINE_SECONDS := 0.5
## Harder on the stick than this is not straight.
const STRAIGHT := 0.45
## A throw farther off than this was not meant for a crate, and nobody comments on it.
const MEANT := 90.0
## A shy crate: metres at which it notices the kite, how far and how fast it jumps, seconds until it can again.
## Short, so that nobody catches it by simply following: it goes on until the kite is slow.
const SHY_NEAR := 45.0
const JUMP := 35.0
const JUMP_SPEED := 40.0
const JUMP_REST := 1.2
## So long after a fast kite it stays upset and lets nobody near, not even who has slowed down by now. Otherwise
## the turning after its jumps brakes the kite, and coming fast costs nothing.
const UPSET := 15.0
## m/s over "shy" that upset it. Less than that only makes it jump: late hands may come again at once.
const UPSET_OVER := 3.0
const UPSET_NEAR := 25.0
## A shy crate tires: after so many seconds of this step, and more with every further STEP, it jumps less far, is
## upset for less long and sinks a little. Its limit never changes, so what was learnt stays true.
const FRESH := 60.0
const TIRE_STEP := 15.0
const TIRE_STEPS := 6
const TIRED_JUMP := 15.0
const TIRED_UPSET := 5.0
const TIRED_SINK := 0.2
const TIRED_LOW := 10.0
## Whoever cannot climb to it any more is met: after so many seconds it comes down to a kite below it, so fast and so far.
const MEETS_AFTER := 90.0
const MEETS_SPEED := 1.0
const MEETS_LOW := 30.0
## Never lower than this over the cloud's zero, so that it stays clear of it.
const MEETS_FLOOR := 100.0
## Each throw that was slow enough but missed it narrowly lets the line reach so much farther, up to so far. Never said.
const HELP_THROW := 2.0
const HELP_REACH := 4.0
const NARROW := 25.0
## Worn out, it is caught in a turn as well: this much on the stick still counts as straight then. The speed always counts.
const TIRED_STRAIGHT := 1.1
## So far from its way it never jumps, or it could be chased into a rock.
const LEASH := 70.0
## Seconds before it is lost in which somebody warns.
const WARN := 25.0

## Seconds each shy crate has been hunted. Static, because a fall builds this anew, and the weakest must keep their help.
static var _hunted: Dictionary[String, float] = {}
static var _met: Dictionary[String, float] = {}
static var _narrow: Dictionary[String, int] = {}

var _line_for := 0.0
var _jump: Dictionary[String, Vector3] = {}
var _rest: Dictionary[String, float] = {}
var _way: Dictionary[String, Vector3] = {}
var _upset: Dictionary[String, float] = {}


func begin() -> void:
	if facts.falls == 0 and facts.spilt == 0 and facts.moved_at == -INF:
		_hunted.clear()
		_met.clear()
		_narrow.clear()
	for crate: Dictionary in step["crates"]:
		_way[crate["id"]] = LaneMap.point(crate["at"])
		if crate.has("shy"):
			_way[crate["id"]].y -= _sunk(crate["id"])
		facts.loads[crate["id"]] = {"at": _way[crate["id"]], "hooked": false, "sinking": false, "shy": crate.has("shy")}
	Events.line_thrown.connect(_on_line_thrown)


func tick(delta: float) -> StringName:
	var left := 0
	for crate: Dictionary in step["crates"]:
		var load: Dictionary = facts.loads[crate["id"]]
		if load["hooked"]:
			continue
		left += 1
		_drift(crate, load, delta)
		if crate.has("lost_below") and load["at"].y <= float(crate["lost_below"]):
			return FAILED
	if _line_for > 0.0:
		_line_for -= delta
		left -= int(_try_to_catch())
		if _line_for <= 0.0 and left > 0:
			_say_why()
	return DONE if left == 0 else &""


## The nearest one still adrift.
func target() -> Vector3:
	var nearest := player().position
	var least := INF
	for crate: Dictionary in step["crates"]:
		var load: Dictionary = facts.loads[crate["id"]]
		var far: float = load["at"].distance_to(player().position)
		if not load["hooked"] and far < least:
			least = far
			nearest = load["at"]
	return nearest


func _drift(crate: Dictionary, load: Dictionary, delta: float) -> void:
	var id: String = crate["id"]
	var drift := LaneMap.point(crate.get("drift", [0, 0, 0]))
	_way[id] += drift * delta
	if crate.has("shy"):
		var before := _sunk(id)
		_hunted[id] = _hunted.get(id, 0.0) + delta
		if _hunted[id] > MEETS_AFTER and load["at"].y > maxf(player().position.y + 2.0, MEETS_FLOOR):
			_met[id] = minf(_met.get(id, 0.0) + MEETS_SPEED * delta, MEETS_LOW - TIRED_LOW)
		_way[id].y += before - _sunk(id)
		load["tired"] = _tired(id)
	_rest[id] = _rest.get(id, 0.0) - delta
	_upset[id] = _upset.get(id, 0.0) - delta
	load["upset"] = _upset[id] > 0.0
	if crate.has("shy") and _rest[id] <= 0.0:
		var fast := _speed() > float(crate["shy"])
		if load["at"].distance_to(player().position) < (SHY_NEAR if fast else UPSET_NEAR) and (fast or load["upset"]):
			_startle(id, load)
			if _speed() > float(crate["shy"]) + UPSET_OVER:
				_upset[id] = lerpf(UPSET, TIRED_UPSET, _tired(id))
	var off: Vector3 = load["at"] - _way[id]
	off = off.move_toward(_jump.get(id, Vector3.ZERO), JUMP_SPEED * delta)
	load["at"] = _way[id] + off
	load["sinking"] = crate.has("lost_below") and drift.y < 0.0 and load["at"].y + drift.y * WARN <= float(crate["lost_below"])


## 0 fresh to 1 worn out, in steps.
func _tired(id: String) -> float:
	var since: float = _hunted.get(id, 0.0) - FRESH
	return 0.0 if since < 0.0 else minf((floorf(since / TIRE_STEP) + 1.0) / TIRE_STEPS, 1.0)


func _sunk(id: String) -> float:
	return clampf((_hunted.get(id, 0.0) - FRESH) * TIRED_SINK, 0.0, TIRED_LOW) + _met.get(id, 0.0)


## Aside, out of the way of whoever comes, and always to the side where its leash still has room.
func _startle(id: String, load: Dictionary) -> void:
	var aside := Steering.heading(player()).cross(Vector3.UP).normalized()
	if aside.dot(load["at"] - player().position) < 0.0:
		aside = -aside
	var to: Vector3 = _jump.get(id, Vector3.ZERO) + aside * lerpf(JUMP, TIRED_JUMP, _tired(id))
	if to.length() > LEASH:
		to = _jump[id] - aside * lerpf(JUMP, TIRED_JUMP, _tired(id))
	_jump[id] = to
	_rest[id] = JUMP_REST
	facts.flinched_at = facts.seconds


func _on_line_thrown(kite: Node3D) -> void:
	if kite == player():
		_line_for = LINE_SECONDS


func _try_to_catch() -> bool:
	for crate: Dictionary in step["crates"]:
		var load: Dictionary = facts.loads[crate["id"]]
		if not load["hooked"] and _is_calm(_tired(crate["id"])) and load["at"].distance_to(player().position) <= Rules.num("carry.hook_reach") + _help(crate["id"]):
			load["hooked"] = true
			load["sinking"] = false
			_line_for = 0.0
			Events.line_caught.emit(player(), "crate")
			return true
	return false


func _help(id: String) -> float:
	return minf(_narrow.get(id, 0) * HELP_THROW, HELP_REACH)


func _say_why() -> void:
	var far := target().distance_to(player().position)
	if far > MEANT:
		return
	# One pass counts once, however often he throws in it.
	if far <= NARROW and facts.seconds - facts.threw_at > 5.0:
		for crate: Dictionary in step["crates"]:
			if crate.has("shy") and _is_calm(_tired(crate["id"])):
				_narrow[crate["id"]] = _narrow.get(crate["id"], 0) + 1
	facts.threw = "far" if _is_calm() else "fast"
	facts.threw_at = facts.seconds


func _is_calm(tired := 0.0) -> bool:
	return _speed() <= Rules.num("carry.hook_speed_max") and absf(player().model.steer.x) <= lerpf(STRAIGHT, TIRED_STRAIGHT, tired)


## Through the air. Wind and rising air do not count.
func _speed() -> float:
	return player().get(&"speed")
