extends FlightPiece
## Follow somebody who must not notice you. {"piece": "follow", "kite": "vesna", "place": "after_the_rock", "within": 60}
## Done when that kite has come so near to the place and the player is not too far behind.
##   "watchers": [kites] who can all notice him, else only `kite`
##   "near": false: done when the player himself is at the place. Then nobody can be lost
##   "heard": false: nobody hears him from close by
## Their pilots are pilots/patrol.gd. Caught is no matter of this piece: the flight's file says under "failed"
## {"when": {"kite": "vesna", "state": "caught"}, "say": ...} what follows. Losing the kite puts him back here.
## Give the watchers their path under "others" in each step, so that a new try begins with a watcher who knows nothing.

## Metres from which the arrow points at the kite again, if he looks elsewhere.
const HELP_FROM := 170.0
## So much noticed, and then forgotten: that was close.
const CLOSE_CALL := 0.5

var _watchers: Array = []
var _lost_for := 0.0
var _most := 0.0


func begin() -> void:
	_watchers = step.get("watchers", [step["kite"]])
	for id: String in _watchers:
		var pilot: Object = facts.pilots.get(id)
		if pilot is Patrol:
			pilot.mirror_glints.connect(func() -> void: facts.glinted_at = facts.seconds)


func tick(delta: float) -> StringName:
	var noticed := 0.0
	for id: String in _watchers:
		var pilot: Object = facts.pilots.get(id)
		if not pilot is Patrol or not facts.is_here(id):
			continue
		if step.get("heard", true) and facts.kites[id].position.distance_to(player().position) < Rules.list("follow.distance")[0]:
			# As fast as being seen, over and above what he forgets in the same time.
			pilot.sees += delta / Rules.num("follow.seen_time") + (0.0 if pilot.is_lit(player().position) else delta / Rules.num("follow.forget_time"))
		noticed = maxf(noticed, pilot.sees)
	_most = maxf(_most, noticed)
	if _most >= CLOSE_CALL and noticed < _most * 0.5:
		facts.close_call_at = facts.seconds
		_most = 0.0
	if not step.get("near", true):
		return DONE if player().position.distance_to(_place()) <= float(step.get("within", 60.0)) else &""
	if not facts.is_here(step["kite"]):
		return &""
	var far := away()
	_lost_for = _lost_for + delta if far > Rules.num("follow.lost_distance") else 0.0
	if _lost_for > Rules.num("follow.lost_time"):
		return FAILED
	var there: Vector3 = facts.kites[step["kite"]].position - _place()
	there.y = 0.0
	return DONE if there.length() <= float(step.get("within", 60.0)) and _lost_for == 0.0 else &""


func target() -> Vector3:
	return facts.kites[step["kite"]].position if step.get("near", true) and facts.is_here(step["kite"]) else _place()


func leads() -> bool:
	return away() > HELP_FROM


## Whoever waits in a cloud until the light has gone by flies round and round: nobody says "wrong way" to him.
func is_high() -> bool:
	return not step.get("near", true) and Air.sample(player().position).cloud > 0.5


func _place() -> Vector3:
	return facts.map.place(step["place"])
