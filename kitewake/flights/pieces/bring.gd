extends FlightPiece
## Bring several followers down onto a small deck that takes one kite for each low pass.
## {"piece": "bring", "on": "long_breath.harbour", "all": ["nell", "gran", "sten"], "air": "harbour_air"}
## Pass low along the deck, the way one lands on it, and the first behind you goes down. Then climb and come again.
## Optional: "low": metres above the deck, at most (LOW). "sides": where each stops, metres right of the deck's middle.
##   "sinks": {"sten": 175}: below this height in the world he is lost, and the flight goes back to its last checkpoint.
## Who has landed stays down, also after a fall: the runner sees to that.

const LOW := 45.0
## The pass counts between these distances before the deck's middle, so that who follows can still go straight down.
const FROM := 230.0
const UNTIL := 95.0
const BESIDE := 25.0
## Metres behind you, at most, for the one whose turn it is.
const NEAR := 75.0
## So far from the deck the next pass can begin, and so far above it nobody needs warm air.
const AWAY := 260.0
const HIGH := 75.0

var _passed := false


## Puts everybody back into his part: after a fall or a checkpoint all are new, or some have a pilot who was landing.
func begin() -> void:
	for id: String in step["all"]:
		if not facts.is_here(id):
			continue
		if id in facts.landed:
			_change(id, _down(id))
			# Already at the end of his path: he only rolls out.
			facts.pilots[id].set(&"index", 1)
		elif not facts.pilots[id] is Follower:
			for kite: Dictionary in Game.world.flight["kites"]:
				if kite["id"] == id:
					_change(id, kite)
	for id: String in step["all"]:
		if facts.pilots.get(id) is Follower:
			_close_up(id)


func tick(_delta: float) -> StringName:
	var sinks: Dictionary = step.get("sinks", {})
	for id: String in sinks:
		if facts.is_here(id) and id not in facts.landed and facts.kites[id].position.y < float(sinks[id]):
			return FAILED
	var deck := _deck()
	if _passed and player().position.distance_to(deck["at"]) > AWAY:
		_passed = false
	if not _passed and _is_low_pass(deck):
		var next := _next()
		if next != "":
			_passed = true
			_change(next, _down(next))
			for id: String in step["all"]:
				if facts.pilots.get(id) is Follower:
					_close_up(id)
	return DONE if step["all"].all(func(id: String) -> bool: return id in facts.landed) else &""


func target() -> Vector3:
	for id: String in step["all"]:
		if facts.is_true({"kite": id, "state": "lost"}):
			return facts.kites[id].position
	if _passed or player().position.y < _deck()["at"].y + 15.0:
		var air := facts.map.air_called(step["air"])
		return Vector3(air["at"][0], player().position.y, air["at"][1])
	return _deck()["at"]


func leads() -> bool:
	return true


## The arrow helps, but after a pass every way round is right.
func is_high() -> bool:
	return true


func _is_low_pass(deck: Dictionary) -> bool:
	var from: Vector3 = deck["at"] - player().position
	var before := from.dot(deck["way"])
	var beside := absf(from.dot((deck["way"] as Vector3).cross(Vector3.UP)))
	return before > UNTIL and before < FROM and beside < BESIDE and -from.y < float(step.get("low", LOW)) and from.y < 0.0 \
			and Steering.heading(player()).dot(deck["way"]) > 0.8


## The nearest who still follows.
func _next() -> String:
	var best := ""
	var least := NEAR
	for id: String in step["all"]:
		var pilot: Variant = facts.pilots.get(id)
		if facts.is_here(id) and pilot is Follower and pilot.state != Follower.LOST:
			var far: float = facts.kites[id].position.distance_to(player().position)
			if far < least:
				least = far
				best = id
	return best


## Nobody may follow a kite that lands.
func _close_up(id: String) -> void:
	var pilot: Follower = facts.pilots[id]
	for i in step["all"].size():
		if pilot.behind == "player" or facts.pilots.get(pilot.behind) is Follower:
			return
		pilot.behind = _before(pilot.behind)


func _before(id: String) -> String:
	for kite: Dictionary in Game.world.flight["kites"]:
		if kite["id"] == id:
			return kite.get("behind", "player")
	return "player"


func _down(id: String) -> Dictionary:
	return {"patience": 0, "path": [{"land": step["on"], "side": step.get("sides", {}).get(id, 0)}]}


func _change(id: String, data: Dictionary) -> void:
	Game.world.runner.call(&"_change_others", {id: data})


func _deck() -> Dictionary:
	return facts.map.deck(step["on"])
