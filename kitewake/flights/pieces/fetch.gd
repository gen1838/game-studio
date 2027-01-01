extends FlightPiece
## Somebody has fallen into the white, and the player fetches her (flight 26). She does not flee as Barnaby did in flight 7:
## she circles where she is, answers the player's bell, and follows as soon as he passes within `lead.rejoin_distance`.
## {"piece": "fetch", "kite": "maud", "home": "doorstep.harbour", "great": "great_bell"}: she lies `AWAY` m from the player,
## clear of rock, as near to `FROM_HOME` m from home as can be. Done when she flies behind him. "great": once, the great bell sounds from there.
## {"piece": "fetch", "kite": "maud", "to": "doorstep.harbour", "within": 110, "bell": "doorstep"}: bring her there. That bell rings by
## itself every `EVERY` s. Done when both are there: he has arrived and she is in her place behind him, not falling behind.
## If she falls behind on the way, only a new answer to his bell brings her back from further than she sees (`lead.rejoin_distance`).
## A checkpoint in the file only has to be a safe place; begin() writes the real one over it.

const AWAY := 200.0
## If that would leave her nearer home than NEAREST, for a player who is over the village, then so far. Her bell carries 400.
const FAR_AWAY := 370.0
const NEAREST := 450.0
const FROM_HOME := 800.0
## m around her that have to be free of rock: she circles with 70.
const FREE := 95.0
const LOWEST := 40.0
const HIGHEST := 85.0
## Two who circle in white can miss each other for ever, so each answer makes the m at which she counts as found wider, as in flight 7.
## She circles with 70 m and he with about 45: opposite each other they stay 100 to 115 apart, so the widest has to be more than that.
const FOUND := 30.0
const WIDER := 8.0
const FOUND_MOST := 150.0
## On the way home the first answer since she fell behind counts so far, each further one LEAD_WIDER more.
const LEAD_FOUND := 60.0
const LEAD_WIDER := 30.0
## s in which she comes to her place behind the player, and 1 s more for each HURRY_EACH m beyond FOUND, because she has that way to fly.
## After that only his flying keeps her: with the usual 20 s nobody needed to weave.
const HURRIES := 7.0
const HURRY_EACH := 10.0
const HURRIES_MOST := 19.0
## m behind him, instead of later.wake_length: in the white she follows by sight of his wing.
const REACH := 30.0
const GREAT_AT := 7.0
const EVERY := 5.0
## s of searching, then the arrow helps.
const HELP_AFTER := 45.0

var _next_ring := 1.0
var _great_rung := false
var _settled := false
## The follower whose states are heard here. After a fall she is a new one.
var _heard: Follower = null
## Since she fell behind: he has rung and she has not answered yet, and how often she has answered.
var _rung := false
var _answers := 0
## She joined by herself, because he passed close by.
var _by_sight := false


func begin() -> void:
	var id: String = step["kite"]
	Events.bell_rung.connect(_on_bell_rung)
	# Whoever falls in here begins again in the white.
	if Game.world.sky.get(&"high") != null and int(Game.world.sky.get(&"high").step) < 3:
		Game.world.sky.call(&"lower_cloud", 3)
	if step.has("to"):
		if facts.is_here(id) and facts.pilots[id] is not Follower:
			# After a fall the flight's file has brought back the one who fought.
			_make_her(facts.kites[id].position, facts.map.place(step["to"]))
		if step.has("checkpoint"):
			step["checkpoint"] = _here()
		return
	var you := player().position
	var home := facts.map.place(step["home"])
	var place := _place(you, home)
	if not place.is_finite():
		place = home + Vector3(FROM_HOME, 30.0, 0.0)
	if facts.back_at == facts.seconds and facts.is_here(id):
		# After a fall she is where she was.
		place = facts.kites[id].position
	_make_her(place, home)
	if step.has("checkpoint"):
		step["checkpoint"] = _here()


func tick(_delta: float) -> StringName:
	if not facts.is_here(step["kite"]):
		return &""
	var her := facts.pilots[step["kite"]] as Follower
	_hear(her)
	if step.has("to"):
		if facts.in_step >= _next_ring and step.has("bell"):
			_next_ring = facts.in_step + EVERY
			facts.bells.ring_alone(step["bell"])
		_let_her_join(her)
		return DONE if her.state == Follower.WITH and away_from_home() <= float(step.get("within", 110.0)) else &""
	if not _settled:
		if her._kite == null:
			return &""
		_settled = true
		her._hurry_until = -INF
		her._go(Follower.LOST, "she fell")
		return &""
	if step.has("great") and not _great_rung and facts.in_step >= GREAT_AT:
		_great_rung = true
		_ring_the_great_bell(facts.map.place(step["great"]))
	_let_her_join(her)
	return DONE if her.state == Follower.WITH else &""


func _let_her_join(her: Follower) -> void:
	if _by_sight:
		_by_sight = false
		her._hurry_until = minf(her._hurry_until, her._time + HURRIES)
	var answers: int = _answers if step.has("to") else int(facts.bells.answers.get(str(step["kite"]), 0))
	if her.state != Follower.LOST or answers == 0:
		return
	var off: Vector3 = facts.kites[step["kite"]].position - player().position
	# In the white nothing carries him up again: that she is higher does not count.
	off.y = minf(off.y, 0.0)
	var counts := LEAD_FOUND + LEAD_WIDER * (answers - 1) if step.has("to") else FOUND + WIDER * answers
	if off.length() < minf(counts, FOUND_MOST):
		her._out_for = 0.0
		her._hurry_until = her._time + clampf(HURRIES + (off.length() - FOUND) / HURRY_EACH, HURRIES, HURRIES_MOST)
		her._go(Follower.WITH, "she heard you")


func _hear(her: Follower) -> void:
	if her != _heard:
		_heard = her
		her.state_changed.connect(_on_state_changed)


func _on_state_changed(before: StringName, next: StringName, why: String) -> void:
	if next == Follower.LOST:
		_rung = false
		_answers = 0
	elif before == Follower.LOST and why == "you came for him":
		_by_sight = true


func target() -> Vector3:
	var lost: bool = facts.is_here(step["kite"]) and facts.pilots[step["kite"]].get(&"state") == Follower.LOST
	if lost or not step.has("to"):
		return facts.kites[step["kite"]].position if facts.is_here(step["kite"]) else player().position
	return facts.map.place(step["to"])


func leads() -> bool:
	return step.has("to") or facts.in_step > HELP_AFTER


func away_from_home() -> float:
	return player().position.distance_to(facts.map.place(step["to"]))


## The same kite, new: she no longer fights.
func _make_her(place: Vector3, home: Vector3) -> void:
	var id: String = step["kite"]
	var way := home - place
	var before: Variant = facts.kites.get(id)
	Game.world.runner.call(&"_send_away", id)
	if is_instance_valid(before):
		# He goes at the end of this moment only, and look, sound and lines know her by her name.
		(before as Node).name = id + "_gone"
	facts.bout.fallen.erase(id)
	facts.bout.hulls.erase(id)
	Game.world.runner.call(&"_add_kite", {"id": id, "pilot": "follower", "torn": true, "reach": REACH,
			"start": {"position": [place.x, place.y, place.z], "yaw": rad_to_deg(atan2(way.x, -way.z)), "speed": 26}})


func _here() -> Dictionary:
	var ahead := Steering.heading(player())
	var at := player().position
	at.y = clampf(at.y, _sea() + LOWEST, _sea() + HIGHEST)
	return {"position": [at.x, at.y, at.z], "yaw": rad_to_deg(atan2(ahead.x, -ahead.z)), "speed": 28}


func _place(you: Vector3, home: Vector3) -> Vector3:
	var place := _place_at(you, home, AWAY)
	return place if place.is_finite() and _flat(place, home) >= NEAREST else _place_at(you, home, FAR_AWAY)


func _flat(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


func _place_at(you: Vector3, home: Vector3, away_from_you: float) -> Vector3:
	var best := Vector3.INF
	var least := INF
	for i in 24:
		var at := you + Vector3.FORWARD.rotated(Vector3.UP, TAU * i / 24.0) * away_from_you
		at.y = clampf(you.y, _sea() + LOWEST, _sea() + HIGHEST)
		var off := absf(_flat(at, home) - FROM_HOME)
		if off < least and _is_free(at) and _is_open(you, at):
			least = off
			best = at
	return best


func _is_free(at: Vector3) -> bool:
	var room := SphereShape3D.new()
	room.radius = FREE
	var ask := PhysicsShapeQueryParameters3D.new()
	ask.shape = room
	ask.transform = Transform3D(Basis.IDENTITY, at)
	ask.collision_mask = 1
	return player().get_world_3d().direct_space_state.intersect_shape(ask, 1).is_empty()


func _is_open(from: Vector3, to: Vector3) -> bool:
	return player().get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(from, to, 1)).is_empty()


func _sea() -> float:
	return float(facts.map.flight.get("sea_level", 0.0))


## By name, so that a flight also loads without sound and look.
func _ring_the_great_bell(place: Vector3) -> void:
	var main := Game.world.get_parent()
	for part: Array in [[^"Sound", &"ring", ["bell_great", place]], [^"Effects", &"great_bell", [place]]]:
		var node := main.get_node_or_null(part[0]) if main != null else null
		if node != null and node.has_method(part[1]):
			node.callv(part[1], part[2])


## She answers with her own bell. The flight's lines ask how often she has. The ring with which she falls behind is no answer.
func _on_bell_rung(kite: Node3D, _at: Vector3) -> void:
	if kite == player():
		_rung = true
	elif kite.name == StringName(step["kite"]) and (_settled or step.has("to")):
		facts.bells.answers[str(step["kite"])] = facts.bells.answers.get(str(step["kite"]), 0) + 1
		if _rung:
			_rung = false
			_answers += 1
