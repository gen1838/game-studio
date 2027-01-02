extends FlightPiece
## The end of the crossing: near the harbour the line goes down by itself, one after the other, while you circle.
## {"piece": "all_home", "on": "long_breath.harbour", "from": place where the cloud ends, "last": ["barnaby", "maud"]}
## Whoever was left on the way comes out of the white after them, then those in `last`, in this order.

const NEAR := 420.0
## Seconds between two of them, and how long one stands on the small deck before he has folded his kite.
const EVERY := 4.0
const STANDS := 7.0
const SIDES := [-8.0, 0.0, 8.0]
## Somebody nearer than this to the deck is in the sun and is seen: he does not come out of the white once more.
const SEEN := 500.0

var _next_at := 0.0
var _sent: Array[String] = []
var _down_at: Dictionary[String, float] = {}


func begin() -> void:
	line_up()
	for id: String in step["last"]:
		if facts.is_here(id) and id not in facts.landed:
			# Until their turn they wait in the white.
			if not facts.pilots[id] is Follower or facts.pilots[id] is Lost:
				Game.world.runner.call(&"_change_others", {id: {"pilot": "follower"}})
			facts.pilots[id].wait_here()


func tick(_delta: float) -> StringName:
	for id: String in _all():
		if id in facts.landed and id not in _down_at:
			_down_at[id] = facts.seconds
		if id in _down_at and facts.is_here(id) and facts.seconds > _down_at[id] + STANDS:
			facts.kites[id].visible = false
	if _all().all(func(id: String) -> bool: return id in facts.landed):
		return DONE
	var deck: Vector3 = facts.map.deck(step["on"])["at"]
	if facts.seconds >= _next_at and player().position.distance_to(deck) < NEAR:
		var next := _next()
		if next != "":
			_next_at = facts.seconds + EVERY
			_send(next)
	return &""


func target() -> Vector3:
	return facts.map.deck(step["on"])["at"]


func leads() -> bool:
	return true


func is_high() -> bool:
	return true


func _all() -> Array:
	return facts.roll + step["last"]


## First those behind you, front to back, then who was left on the way, then the last ones.
func _next() -> String:
	var open := func(id: String) -> bool: return facts.is_here(id) and id not in facts.landed and id not in _sent
	var here: Array = facts.roll.filter(func(id: String) -> bool: return open.call(id) and not facts.is_missing(id))
	if not here.is_empty():
		here.sort_custom(func(a: String, b: String) -> bool: return _away(a) < _away(b))
		return here[0]
	for id: String in _all():
		if open.call(id):
			return id
	return ""


func _away(id: String) -> float:
	return facts.kites[id].position.distance_to(player().position)


func _send(id: String) -> void:
	var kite: Node3D = facts.kites[id]
	if (facts.is_missing(id) or id in step["last"]) and kite.position.distance_to(target()) > SEEN:
		var at := facts.map.place(step["from"])
		Game.world.put(kite, {"position": [at.x, at.y, at.z], "yaw": 180.0, "speed": 32.0})
	var before: String = facts.pilots[id].behind if facts.pilots[id] is Follower else FlightFacts.PLAYER
	Game.world.runner.call(&"_change_others", {id: {"patience": 0, "path": [{"land": step["on"], "side": SIDES[_sent.size() % SIDES.size()]}]}})
	_sent.append(id)
	# Nobody may follow a kite that lands.
	for other: String in facts.roll:
		if facts.pilots.get(other) is Follower and facts.pilots[other].behind == id:
			facts.pilots[other].behind = before
