extends FlightPiece
## Find somebody by his bell, in cloud, by flying slowly and keeping quiet. Nobody answers here: he rings by himself.
## {"piece": "listen", "bell": "jory", "place": "white", "radius": 230}
## The bell stands under the flight's "bells". `place` is the middle of the search, `radius` how far off it the arrow stays away.
## He is heard within `search.bell_reach`, unless the wind is too loud ("fast") or the player's own bell still sounds ("own").
## After `search.help_after` seconds his bell carries further and further, so nobody searches for ever.
## Lines ask {"hears": s}: his bell came in the last s seconds, {"lost_bell": s}: it was heard in this step, and then not for s seconds,
## and {"covered": "fast"} or "own": a stroke he would have heard was covered by that, just now.

## His bell carries so much further for every so many seconds after help_after.
const HELP := 50.0
const HELP_EVERY := 15.0
## Metres from which his white cloth can be made out in the white.
const SIGHT := 45.0

var _next := 1.5
var _time := 0.0


func begin() -> void:
	# What was heard before a fall was heard: only the time since then starts afresh.
	facts.covered = ""


func tick(delta: float) -> StringName:
	_time += delta
	_next -= delta
	if _next <= 0.0:
		_next += Rules.num("search.bell_every")
		_stroke()
	return DONE if player().position.distance_to(target_bell()) <= float(step.get("within", Rules.num("search.found_distance"))) else &""


func target_bell() -> Vector3:
	return facts.bells.place(step["bell"])


## The arrow never shows him before his cloth is in sight. Until then it only leads back to the middle of the search.
func target() -> Vector3:
	return target_bell() if _in_sight() else facts.map.place(step["place"])


func leads() -> bool:
	if _in_sight():
		return true
	var off := player().position - target()
	return Vector2(off.x, off.z).length() > float(step.get("radius", Rules.num("search.area_radius")))


func _in_sight() -> bool:
	return player().position.distance_to(target_bell()) <= SIGHT


func _stroke() -> void:
	var help := maxf(0.0, floorf((_time - Rules.num("search.help_after")) / HELP_EVERY) + 1.0) * HELP
	if player().position.distance_to(target_bell()) > Rules.num("search.bell_reach") + help:
		return
	facts.covered_at = facts.seconds
	if facts.bells.rang_at > 0.0 and facts.seconds - facts.bells.rang_at < Rules.num("search.quiet_after_ring"):
		facts.covered = "own"
	elif float(player().get(&"speed")) > Rules.num("search.quiet_speed"):
		facts.covered = "fast"
	else:
		facts.covered = ""
		facts.heard_him_at = facts.seconds
		facts.bells.ring_alone(step["bell"])
