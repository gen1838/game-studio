class_name Maud
extends Rival
## Maud, flight 26. She strikes whoever is slow or beneath her, and is open herself whenever she is slow and beneath you.
##
## She sits high behind you and does nothing. She comes down once, shoots, passes below you, and climbs back as slowly
## as any kite: while you are fast and above her, that is your moment. Never while she is above you.
## - Slow (`attacks_below_speed`) and beneath her: she comes at once. Fast but beneath: every `beneath_every` seconds.
##   Otherwise: `quiet_most` seconds without an attack, and then from any side, level if she cannot get above you.
## - Her hull stops once at each of `parts`. Then her strokes go out, she leaves for the new height, and does not
##   attack for `part_calm` seconds. `part` is 1, 2 or 3, and `part_begun` tells the flight, which brings the cloud down.
## - From the second part on, whoever is still slow or beneath her after a volley hears a second whistle.
## A good moment costs her at least `good_moment` hull: you hit her while she is open, faster than she likes and above her.
## The first such hit takes all of it, the next bolts of that moment only what goes beyond. `good_moment_came` tells.
## The high cloud hides nobody from her.
## She flies no weaves and no shows: once where others move three times.
## {"part": 2}: she begins there, after a checkpoint. Numbers: group `maud`, then pilots/habits.json, then `first_rival`.

signal part_begun(part: int)
signal good_moment_came(number: int)

var part := 1
## The part in which she begins, for a checkpoint.
var first_part := 1

var good_moments := 0

var _calm_until := -INF
## What her bolts' wounds of this moment add up to, and her hull when it began. Below 0: no good moment yet.
var _moment_sum := -1.0
var _moment_hull := 0.0
## A second whistle is due after this volley.
var _again := false
## This one is the second already.
var _twice := false
var _was_clean := false
var _seen := 0.0
## Cloud close above her: there she cannot climb.
var _roof := false
var _in_cloud := false


func _init() -> void:
	super()
	_group = &"maud"
	introduces_himself = false


func setup(entry: Dictionary) -> void:
	super(entry)
	first_part = clampi(int(entry.get("part", 1)), 1, 3)


func _begin(kite: Node3D, model: FlightModel) -> void:
	part = first_part
	start_hull = _share(part - 1)
	super(kite, model)
	hull_floor = number(&"hull") * _share(part)
	_calm_until = -INF
	_again = false
	_twice = false
	good_moments = 0
	_moment_sum = -1.0


func _sees_nothing() -> bool:
	return false


func _on_bolt_hit(kite: Node3D, by: Node3D, damage: float, at: Vector3) -> void:
	if _kite != null and kite == _kite and by == target:
		before_hit(damage)
	super(kite, by, damage, at)


## Before a bolt takes its `damage`. The checks call it themselves.
func before_hit(damage: float) -> void:
	if not open or state == FALL:
		return
	var hull: float = _kite.get(&"hull")
	var mark := number(&"hull") * _share(part)
	if _moment_sum < 0.0:
		if _is_slow() or _at.y >= _you.y:
			return
		_moment_sum = damage
		_moment_hull = hull
		good_moments += 1
		# The bolt itself takes the rest, and it alone can bring her down.
		var more := minf(number(&"good_moment") - damage, hull - mark - 0.1)
		if more > 0.0:
			if _kite.has_method(&"lose_hull"):
				_kite.call(&"lose_hull", more, "good moment")
			else:
				_kite.set(&"hull", hull - more)
		good_moment_came.emit(good_moments)
	else:
		_moment_sum += damage
	hull_floor = maxf(mark, _moment_hull - maxf(_moment_sum, number(&"good_moment")))


## What is left of her hull when that part is over: 1, 2/3, 1/3, 0.
func _share(parts: int) -> float:
	return 1.0 - parts / 3.0


## Her own two marks, instead of the one second turn of the others.
func _begin_second_turn() -> void:
	if state == FALL or part >= 3 or float(_kite.get(&"hull")) > number(&"hull") * _share(part) + 0.01:
		return
	part += 1
	_turned_at = _time
	_end_attack()
	_give_shots()
	_again = false
	_calm_until = _time + number(&"part_calm")
	_go(GAIN, "part %d" % part)
	part_begun.emit(part)


func _check_interruptions() -> void:
	# The bolts that were in the air at the mark have landed.
	var held := number(&"hull") * _share(part)
	if not open and _moment_sum >= 0.0:
		_moment_sum = -1.0
		if _time - _turned_at > number(&"turn_safe"):
			hull_floor = held
	if hull_floor > held and _time - _turned_at > number(&"turn_safe"):
		hull_floor = held
	super()


func _look(delta: float) -> void:
	super(delta)
	if (_tick + 1) % LOOK_EVERY == 0:
		_in_cloud = Air.sample(_at).cloud > 0.3
		_roof = Air.sample(_at + Vector3.UP * number(&"roof_near")).cloud > 0.3


func _is_slow() -> bool:
	return _your_velocity.length() < number(&"attacks_below_speed")


func _is_beneath() -> bool:
	return _at.y - _you.y > number(&"beneath")


## Seconds since the last whistle, before which she does not come.
func _wants_to_come() -> bool:
	if _time < _calm_until:
		return false
	var since := _time - maxf(maxf(_volley_over_at, _calm_until), 0.0)
	if _again:
		return since > Rules.num("maud.half_hull_gap")
	if _is_slow() and _is_beneath():
		return since > number(&"strike_after")
	return since > (number(&"beneath_every") if _is_beneath() else number(&"quiet_most"))


## Then she comes from any side.
func _impatient() -> bool:
	return _wants_to_come() and _time - maxf(maxf(_volley_over_at, _calm_until), 0.0) > number(&"from_anywhere")


func _likes_the_place() -> bool:
	return _wants_to_come()


## Out of the high cloud when it comes down on her, and never up into it.
func _choose(delta: float) -> Vector3:
	var wish := super(delta)
	if state in ATTACKING or state == DIVE or state == FRONT and not _drawing_off:
		return wish
	if _in_cloud:
		return _pitched(wish, -12.0)
	return _pitched(wish, 0.0) if _roof and wish.y > 0.0 else wish


## She waits in her place until it is time. From behind she dives; from anywhere else she turns and comes at you.
func _get_behind(delta: float) -> Vector3:
	if _wants_to_come() and _my_turn():
		if _off_tail < number(&"attack_side") and _distance > number(&"attack_distance_max"):
			_go(DIVE, "slow or beneath her" if _is_beneath() else "long enough")
			return _dive()
		if not _impatient():
			_faced = 0.0
			return super(delta)
		_drawing_off = _distance < number(&"front_distance_max")
		_go(FRONT, "from where she is")
		return _front()
	_faced = 0.0
	return super(delta)


## Not so high that she sits in the cloud, and not in a hurry.
func _gain() -> Vector3:
	if _time - _turned_at < number(&"turn_climb") or _time < _calm_until and _at.y - _you.y < number(&"behind_above"):
		return _climb()
	_go(GET_BEHIND, "she comes" if _wants_to_come() else "back to her place")
	return _climb()


func _climb() -> Vector3:
	return _pitched(_ahead, 0.0 if _roof else (number(&"climb_out_angle") if _speed > number(&"climb_speed") else 3.0))


func _place_behind() -> Vector3:
	var place := super()
	return Vector3(place.x, minf(place.y, _at.y), place.z) if _roof else place


## No wasted movement.
func _weave(wish: Vector3) -> Vector3:
	return wish


## Down past you, but not far: she has to climb all of it again.
func _pass() -> Vector3:
	var wish := super()
	_run(1.0 / Engine.physics_ticks_per_second)
	if state == LEAVE:
		_seen = 0.0
	if _you.y - _at.y > number(&"dive_below"):
		wish = _pitched(wish, 0.0)
	return wish


## The volley is over. Whether she is open is a matter of height, see `_leave`.
func _judge() -> void:
	_watch_slip()
	if _judged or state not in [PASS, LEAVE]:
		return
	var last_bolt := _warned_at + warning_seconds() + (number(&"volley_size") - 1.0) * number(&"volley_gap")
	if _time <= last_bolt + number(&"judge_after_slip" if aim_fixed else &"judge_after"):
		return
	_judged = true
	_lower_pennant()
	_was_clean = hits <= _forgiven()
	if _was_clean:
		_give_shots()
		if _kite.is_inside_tree():
			Events.attack_dodged.emit(target, _kite)


func bolt_landed() -> void:
	hits += 1
	_was_clean = _was_clean and hits <= _forgiven()


## She climbs back. Open below you while you are fast, and for a moment if she missed; never above you.
func _leave(delta: float) -> Vector3:
	# Whoever comes down on her keeps his moment, until she is really above him.
	var below := _at.y - _you.y < (number(&"still_open") if open else 0.0)
	var earned := below and not _is_slow() and _seen < number(&"open_above")
	var missed := _judged and _was_clean and _since < number(&"open_missed")
	if below and (earned or missed):
		_open_up(number(&"open_above"))
	else:
		_close()
	if open and _off_nose < number(&"opening_view_angle"):
		_seen += delta
	if part > 1 and not _again and not _twice and (_is_slow() or _is_beneath()) and _judged and not open:
		_again = true
	if _seen >= number(&"open_above") or _again and _wants_to_come() or not below and _at.y - _you.y > number(&"beneath") or _since > number(&"opening_max") \
			or not open and _since > number(&"open_missed") and not below:
		_end_attack()
		_go(GAIN, "back up")
	if _since < number(&"draws_ahead") and _distance < number(&"ahead_of_you"):
		# Past you with the last of her dive, still open: then you have her before you, and not beneath your feet.
		_run(delta)
		return _pitched(_flat(_ahead), clampf((_you.y - number(&"dive_below") - _at.y) * 0.5, -20.0, 5.0))
	# As slow as whoever climbs.
	_spread = 1.0 if _speed > number(&"climbs_at") else 0.0
	return _pitched(_ahead, 0.0 if _roof else number(&"open_climb"))


func _raise_pennant(from_the_front: bool) -> void:
	super(from_the_front)
	_twice = _again
	_again = false
	_must_slip = false
	_was_clean = false
