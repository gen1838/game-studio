extends FlightPiece
## Groups circle near a harbour, each in a line behind its first kite. Pass close by one and it falls in behind you, at
## the end of the line. {"piece": "gather", "groups": [{"who": [ids], "place": name}, ...], "place": name, "within": 100, "past": 90}
## `place` is the way out: whoever goes there without them has left them behind. They wait where they are.

## Who comes from a circle beside the way needs longer than somebody whom you pass.
const JOINS := 45.0
const NEAR_PLACE := 60.0


func begin() -> void:
	for group: Dictionary in step["groups"]:
		if facts.is_here(group["who"][0]) and facts.pilots[group["who"][0]] is Follower:
			facts.pilots[group["who"][0]].wait_here()


func tick(_delta: float) -> StringName:
	for group: Dictionary in step["groups"]:
		# Near its place is enough, or he would have to wait until its first one comes round again.
		if _waits(group) and (player().position.distance_to(facts.kites[group["who"][0]].position) < float(step.get("within", 100.0)) \
				or player().position.distance_to(facts.map.place(group["place"])) < NEAR_PLACE):
			for id: String in group["who"]:
				# Only the first one waits. The others come with him and need the same strong wind.
				facts.pilots[id].join(JOINS)
	return DONE if _next().is_empty() or player().position.distance_to(facts.map.place(step["place"])) < float(step.get("past", 90.0)) else &""


func target() -> Vector3:
	var group := _next()
	return facts.map.place(step["place"] if group.is_empty() else group["place"])


func leads() -> bool:
	return true


func _next() -> Dictionary:
	for group: Dictionary in step["groups"]:
		if _waits(group):
			return group
	return {}


func _waits(group: Dictionary) -> bool:
	return facts.is_here(group["who"][0]) and facts.pilots[group["who"][0]].waits
