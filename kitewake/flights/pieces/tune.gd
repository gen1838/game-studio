extends FlightPiece
## Brush bells one after another, so that they play a tune. {"piece": "tune", "bells": [[x, y, z], ...]}
## Their places have the tune's own rhythm: the distances between them are in proportion to its beats, so an even
## pace plays it right. Nothing here can fail. Too quick or too slow a note says so in `facts.note`, and flown
## past, a bell stays silent. Done after a run in which enough of them rang: all, one less after each poor run.

## The distances fit this speed, so the tune goes three times as slowly as in sound/theme.json.
const PACE := 34.0
const FEWEST := 3

var _at: Array[Vector3] = []
var _next := 0
var _rang := 0
var _runs := 0
var _nearest := INF
## When the last bell rang, or should have.
var _last_at := -INF
## Seconds by which the last note came late, below 0 early. For the checks.
var lateness := 0.0


func begin() -> void:
	for at: Array in step["bells"]:
		_at.append(LaneMap.point(at))
	_hang()


func tick(_delta: float) -> StringName:
	var far := player().position.distance_to(_at[_next])
	_nearest = minf(_nearest, far)
	if far <= Rules.num("race.bell_radius"):
		_ring()
		return _go_on()
	# Past it: beyond a plane across the way there, and not far off.
	var past := (player().position - _at[_next]).dot(_way(_next))
	if past > Rules.num("race.bell_radius") and past < 60.0 and _nearest < 60.0:
		_last_at = facts.seconds
		return _go_on()
	return &""


func target() -> Vector3:
	return _at[_next]


func leads() -> bool:
	return not step.has("leads") or away() > float(step["leads"])


func _go_on() -> StringName:
	_nearest = INF
	_next += 1
	if _next < _at.size():
		return &""
	var enough := maxi(_at.size() - _runs, FEWEST)
	var is_done := _rang >= enough
	_next = 0
	_rang = 0
	_runs += 1
	_last_at = -INF
	return DONE if is_done else &""


func _ring() -> void:
	_rang += 1
	if _next > 0 and is_finite(_last_at):
		var late := facts.seconds - _last_at - _at[_next].distance_to(_at[_next - 1]) / PACE
		var most := Rules.num("race.tune_early_late")
		facts.note = "early" if late < -most else ("late" if late > most else "right")
		facts.note_at = facts.seconds
		lateness = late
	_last_at = facts.seconds
	Sound.ring("theme_bell_%d" % (_next + 1), _at[_next])
	var effects := Game.world.get_node_or_null(^"Effects")
	if effects is Effects:
		(effects as Effects).bells.ring(_at[_next])


func _way(number: int) -> Vector3:
	return (_at[number] - _at[number - 1]).normalized() if number > 0 else (_at[1] - _at[0]).normalized()


## They hang there from the first of these steps on.
func _hang() -> void:
	if Game.world == null or Game.world.has_node(^"TuneBells"):
		return
	var all := Node3D.new()
	all.name = "TuneBells"
	for i in _at.size():
		var bell := FlightLoads._model("handle_bell")
		# The first sounds an octave below the last: big to small.
		bell.scale = Vector3.ONE * lerpf(1.6, 1.1, float(i) / _at.size())
		bell.position = _at[i]
		all.add_child(bell)
	Game.world.add_child.call_deferred(all)
