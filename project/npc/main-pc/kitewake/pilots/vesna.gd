class_name Vesna
extends Rival
## Vesna. She wants it over with: no showing off, and her first volley is meant.
##
## In flight 4 she fights exactly like the first rival, with a hull of her own.
##
## {"long_shots": true} is Vesna in flights 16 and 18: one bolt from far away, aimed like the heron's at where your
## turn will take you. She lines up her wings while she warns, flies straight, and shoots past her own shoulder.
## - Against you (18): gain -> warn -> volley -> pass -> leave -> gain. `gain` is keeping her distance, level with you.
##   In `leave` she apologises: straight on and open, whether she hit or not. From half her hull she does not:
##   two shots, each with its whistle, and she is open only if both missed. She whistles only when she sees you, but
##   then shoots, also if rock has come between. {"place": [x, y, z]}: she stays there until you come near.
##   {"runs": true}: whoever comes near her in the open does not stay near. She breaks away, faster than he can follow,
##   and round to the far side of her place. But when rock has stopped her shot she comes to see whether he is all
##   right: open, and then ahead of him with her wings spread. The same when he has vanished behind a rock for a while.
##   She looks once at each place, and has enough after a few hits. So the way to her is from rock to rock.
## - For you (16, "friend"): she flies beside you and whistles at whoever comes into the cone ahead of her. Whoever
##   gets well out of her sight before the shot is spared.
## Numbers: group `vesna`, then pilots/habits.json, then `first_rival`.

const OWN: Array[StringName] = [&"warning_time", &"bolt_damage", &"eye", &"shot_every", &"shot_nearest", &"shot_reach", &"catch_up_speed",
		&"cross", &"no_choice", &"keeps_height", &"apology_speed", &"loses_sight", &"runs_from", &"comes_to_see", &"sees_him", &"found_him", &"misses_him", &"hidden_long", &"had_enough", &"in_front", &"looks_again", &"left_the_rock", &"rock_is_deep", &"looks_round_place", &"breaks_away"]

var long_shots := false
var runs := false

var _shot_at := -INF
## When the bolts on their way will have reached you or passed.
var _out: Array[float] = []
var _missed := 0
var _saw_him_at := -INF
## The course she holds while she lines up, shoots and apologises.
var _line := Vector3.FORWARD
var _second := false
## Rock stood between her and you when her last bolt left or came.
var _covered := false
var _found_at := -1.0
## Seconds in front of his nose on this visit.
var _shown := 0.0
var _hidden_for := 0.0
var _way_to_see := Vector3.ZERO
var _hull_before := 0.0
var _rock := Vector3.INF
## The rock behind which she has looked last.
var _looked_at := Vector3.INF
var _breaks_away := false
## After a look she leaves, and neither whistles nor opens before she is out of his reach or behind rock.
var _slips_off := false
var _way_off := Vector3.ZERO


func _init() -> void:
	super()
	introduces_himself = false


func setup(entry: Dictionary) -> void:
	long_shots = bool(entry.get("long_shots", false))
	runs = bool(entry.get("runs", false))
	_known.clear()
	super(entry)


func _places_of(key: StringName) -> Array[String]:
	if key == &"hull" or long_shots and key in OWN:
		return ["vesna.%s" % key]
	if long_shots and key == &"dive_speed":
		return ["vesna.back_away_speed"]
	return super(key)


func _begin(kite: Node3D, model: FlightModel) -> void:
	super(kite, model)
	_forget_turn()
	_shot_at = -INF
	_saw_him_at = -INF
	_out.clear()
	_missed = 0
	_second = false
	_covered = false
	_looked_at = Vector3.INF
	_breaks_away = false
	_slips_off = false


func think(kite: Node3D, delta: float) -> KiteInput:
	if long_shots and friend and _kite != null and state not in ATTACKING:
		var next := _nearest_her_nose()
		if next != target:
			target = next
			_forget_turn()
			_saw_him_at = _time
	var asked := super(kite, delta)
	if long_shots and friend and Game.world != null and Game.world.player != null and _speed < number(&"catch_up_speed") \
			and _at.distance_to(Game.world.player.position) > number(&"friend_beside") * 2.0:
		_model.speed += number(&"extra_pull") * delta
	return asked


func _find_target() -> Node3D:
	return null if long_shots and friend else super()


func _look(delta: float) -> void:
	super(delta)
	if _looked_at.is_finite() and _you.distance_to(_looked_at) > number(&"left_the_rock"):
		_looked_at = Vector3.INF
	# Against you how you turn is fixed with the whistle, so that turning the other way is an answer.
	if long_shots and (friend or state not in ATTACKING):
		_watch_turn(delta)


func _choose(delta: float) -> Vector3:
	if long_shots and state in [GET_BEHIND, DIVE, FRONT]:
		_go(GAIN, "keeps her distance")
	if long_shots and state in [LOST_YOU, WON]:
		return _keep_away()
	return super(delta)


func _gain() -> Vector3:
	if not long_shots:
		return super()
	if _may_wait and _has_habit():
		_go(WAIT, str(habit))
	elif _is_slipping_off():
		return _slip_off()
	elif runs and _has_vanished():
		_covered = true
		_begin_look()
		_go(LEAVE, "comes to see")
		_open_up(number(&"comes_to_see"))
	elif _time - _shot_at > (Rules.num("vesna.guard_every") if friend else number(&"shot_every")) and _in_reach() and _can_answer() and _may_attack():
		_whistle()
	if not friend and (_bolt_way() > Rules.list("vesna.distance")[1] and not _breaks_away) and _speed < number(&"catch_up_speed") and not _at_her_place():
		_model.speed += number(&"extra_pull") * 1.0 / Engine.physics_ticks_per_second
	return _without_target() if friend else _keep_away()


## Between her two distances: away from you, towards you, or round you.
func _keep_away() -> Vector3:
	if _is_chased():
		if _speed < number(&"catch_up_speed"):
			_model.speed += number(&"breaks_away") / Engine.physics_ticks_per_second
		# The far side of her place as you see it, so that she never leaves it for the open sky.
		var far_side := place + _flat(place - _you) * number(&"looks_round_place")
		var way := _flat(far_side - _at)
		var away := -_flat(_to)
		if way.dot(away) < 0.0:
			# You stand between: round you.
			var across := away.cross(Vector3.UP)
			way = (across * (1.0 if across.dot(way) > 0.0 else -1.0) + away * 0.3).normalized()
		return _pitched(way, clampf((place.y - _at.y) * 0.3, -10.0, 3.0))
	if _at_her_place():
		return _circle(place, place.y)
	var least: float = Rules.list("vesna.distance")[0]
	var most: float = Rules.list("vesna.distance")[1]
	var to := _flat(_to)
	var towards := clampf((_bolt_way() - (least + most) * 0.5) / (most - least), -1.0, 1.0)
	var round := to.cross(Vector3.UP)
	round *= -1.0 if round.dot(_ahead) < 0.0 else 1.0
	var way := to * towards + round * sqrt(1.0 - towards * towards)
	# Within this much she stays at her own height, so that you can climb above her and dive.
	var off := _you.y - _at.y
	off -= clampf(off, -number(&"keeps_height"), number(&"keeps_height"))
	return _pitched(way, clampf(off * 0.3, -10.0, 12.0 if _speed > number(&"climb_speed") else 3.0))


## Her distance as a bolt has to fly it: longer than it looks if you fly away from her.
func _bolt_way() -> float:
	return maxf(_distance, (_to + _your_velocity * _distance / Rules.num("player_arms.bolt_speed")).length())


## While you circle across her line of sight, the other way round only takes you along the line, and into the bolt.
## So she waits a moment for the circle to come round. For you she only waits until she has seen how he turns.
func _can_answer() -> bool:
	if friend:
		return _time - _saw_him_at > number(&"eye") and _off_her_nose(_you) < Rules.num("vesna.guard_cone")
	return absf(_your_turn) < 0.1 or minf(_off_nose, _off_tail) < number(&"cross") \
			or _time - maxf(_shot_at, 0.0) > number(&"no_choice")


## Somebody has come near, and until he is well behind.
func _is_chased() -> bool:
	if not runs or friend or not place.is_finite() or habit != &"":
		return false
	_breaks_away = _distance < number(&"runs_from") * (1.3 if _breaks_away else 1.0)
	return _breaks_away


func _sees_you() -> bool:
	return clear_way.call(_at, _to / maxf(_distance, 1.0), _distance)


func _at_her_place() -> bool:
	return place.is_finite() and habit == &"" and (runs or _distance > float(Rules.list("vesna.distance")[0]))


## Nearest to her nose. She watches him also outside her cone, to know how he turns, but whistles only inside.
func _nearest_her_nose() -> Node3D:
	var best: Node3D = null
	var least := INF
	if Game.world == null:
		return null
	for kite: Node3D in Game.world.kites():
		if kite == _kite or not kite.call(&"is_foe") or kite.position.distance_to(_kite.position) > number(&"shot_reach"):
			continue
		# She does not change her mind for a small difference.
		var off := _off_her_nose(kite.position) - (10.0 if kite == target else 0.0)
		if off < least:
			least = off
			best = kite
	return best


func _off_her_nose(at: Vector3) -> float:
	return rad_to_deg((-_kite.basis.z).angle_to(at - _kite.position))


## Would a bolt reach you, after the warning and with both of you flying on?
func _in_reach() -> bool:
	var then := _to + (_your_velocity - _ahead * _speed) * warning_seconds()
	var seconds := then.length() / Rules.num("player_arms.bolt_speed")
	return _distance > number(&"shot_nearest") and (then + _your_velocity * seconds).length() < number(&"shot_reach")


func _whistle() -> void:
	_line = _pitched(_ahead, 0.0)
	_raise_pennant(false)
	# Everything but a hit is a miss: there is no dodge to be judged by the slip alone.
	_judged = true


func _lead() -> Vector3:
	return (_meet_round() - _at).normalized() if long_shots else super()


func _warn() -> Vector3:
	if not long_shots:
		return super()
	if friend and _off_her_nose(_you) > number(&"loses_sight"):
		_end_attack()
		_go(GAIN, "he left her sight")
		return _without_target()
	super()
	return _without_target() if friend else _line


func _volley(delta: float) -> Vector3:
	if not long_shots:
		return super(delta)
	if not aim_fixed:
		aim = _lead()
	_fire = true
	_covered = runs and _is_hidden()
	_begin_look()
	_shot_at = _time
	_volley_over_at = _time
	_out.append(_time + _distance / Rules.num("player_arms.bolt_speed") + 0.4)
	_go(PASS, "the bolt has left")
	return _without_target() if friend else _line


func _pass() -> Vector3:
	if not long_shots:
		return super()
	if friend:
		_end_attack()
		_go(GAIN, "goes on")
		return _without_target()
	if not _is_half() or _covered:
		_second = false
		_go(LEAVE, "comes to see" if _covered else "apologises")
		_open_up(Rules.num("vesna.mistake_time"))
	elif _second:
		_second = false
		_end_attack()
		_go(GAIN, "both have left")
	elif _time - _shot_at >= Rules.num("vesna.half_hull_gap") - number(&"warning_time"):
		_second = true
		_end_attack()
		_whistle()
	return _line


func _leave(delta: float) -> Vector3:
	if not long_shots:
		return super(delta)
	if runs and not _covered and not _out.is_empty() and _tick % 6 == 0:
		_covered = _is_hidden()
		if _covered:
			_begin_look()
	if _covered and _since < number(&"comes_to_see"):
		return _come_to_see()
	if _since > Rules.num("vesna.mistake_time"):
		_end_attack()
		_go(GAIN, "back to business")
	# Wings spread: she loses speed, and whoever flies at her comes near.
	_spread = 1.0 if _speed > number(&"apology_speed") and not runs else 0.0
	return _line


## Round the rock to him, quickly. When she has found him alive she turns off ahead of him, wings spread.
func _come_to_see() -> Vector3:
	if _hull_before - float(_kite.get(&"hull")) >= number(&"had_enough"):
		_end_look()
		_since = Rules.num("vesna.mistake_time")
	elif _found_at < 0.0:
		if _way_to_see == Vector3.ZERO or _tick % 6 == 0:
			_way_to_see = _way_round_to_you()
		_line = _pitched(_way_to_see, _to_his_height())
		if _distance < number(&"sees_him") and _sees_you():
			_found_at = _time
		elif _speed < number(&"catch_up_speed"):
			_model.speed += number(&"extra_pull") * 1.0 / Engine.physics_ticks_per_second
	elif _shown > number(&"found_him"):
		_end_look()
		_since = Rules.num("vesna.mistake_time")
	else:
		# In front of his nose and staying there. While she is beside or behind him she does not brake.
		_line = _pitched(_flat(_you + _flat(_your_nose) * number(&"sees_him") - _at), _to_his_height())
		var shows := rad_to_deg(_flat(_your_nose).angle_to(-_flat(_to))) < number(&"in_front")
		if shows:
			_shown += 1.0 / Engine.physics_ticks_per_second
		if not shows and _speed < number(&"catch_up_speed") or _speed < number(&"apology_speed"):
			_model.speed += number(&"extra_pull") / Engine.physics_ticks_per_second
		_spread = 1.0 if shows and _speed > number(&"apology_speed") else 0.0
	return _line


## She comes down or up to him: from below nobody can aim at her.
func _to_his_height() -> float:
	return clampf((_you.y - _at.y) * 0.8, -30.0, 10.0)


func _begin_look() -> void:
	_found_at = -1.0
	_shown = 0.0
	_hull_before = float(_kite.get(&"hull"))
	_way_to_see = Vector3.ZERO
	_hidden_for = 0.0


func _end_look() -> void:
	_covered = false
	_looked_at = _rock
	_slips_off = true
	_way_off = Vector3.ZERO


func _is_slipping_off() -> bool:
	if _slips_off and (_distance > number(&"runs_from") * 1.3 or not _sees_you()):
		_slips_off = false
	return _slips_off


## Away so that rock comes between you and her as soon as possible. No rock near: simply away.
func _slip_off() -> Vector3:
	if _speed < number(&"catch_up_speed"):
		_model.speed += number(&"breaks_away") / Engine.physics_ticks_per_second
	if _way_off == Vector3.ZERO or _tick % 12 == 0:
		_way_off = _way_behind_rock()
	return _pitched(_way_off, clampf((place.y - _at.y) * 0.3, -10.0, 3.0))


func _way_behind_rock() -> Vector3:
	var best := -_flat(_to)
	var least := INF
	for i in 16:
		var way := _flat(_ahead).rotated(Vector3.UP, TAU * i / 16.0)
		# Turning takes time, and so does flying past his nose.
		var dear := _flat(_ahead).angle_to(way) * 40.0 + maxf(way.dot(_flat(_to)), 0.0) * 80.0
		for far: float in [70.0, 130.0, 190.0]:
			if far + dear >= least or not clear_way.call(_at, way, far + 15.0):
				break
			var there := _at + way * far
			var to_you := _you - there
			if not clear_way.call(there, to_you.normalized(), to_you.length()):
				least = far + dear
				best = way
				break
	return best


## Behind a rock for a while, and she has not looked there yet.
func _has_vanished() -> bool:
	if _tick % 6 == 0:
		_hidden_for = _hidden_for + 0.1 if _distance < number(&"misses_him") and _is_hidden() else 0.0
	return _hidden_for >= number(&"hidden_long")


## Straight to you, or to the side of the rock where you will come out, whichever is free.
func _way_round_to_you() -> Vector3:
	var across := _flat(_to).cross(Vector3.UP)
	if across.dot(_your_velocity) < 0.0:
		across = -across
	for off: float in [0.0, 60.0, -60.0, 100.0, -100.0]:
		var way := _to + across * off
		if clear_way.call(_at, way.normalized(), way.length()):
			return way
	return _to


## Rock between her and you, and not the one behind which she has looked last: whoever stays there wins nothing.
func _is_hidden() -> bool:
	if _sees_you():
		return false
	_rock = _rock_between()
	return _rock.is_finite() and not (_looked_at.is_finite() and _rock.distance_to(_looked_at) < number(&"looks_again"))


## About the middle of the rock that stands on the line from her to you.
func _rock_between() -> Vector3:
	if not _kite.is_inside_tree():
		return Vector3.INF
	var hit := _kite.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(_at, _you, LAND))
	return hit["position"] + _flat(_to) * number(&"rock_is_deep") if not hit.is_empty() else Vector3.INF


func _is_half() -> bool:
	return float(_kite.get(&"hull")) <= number(&"hull") * 0.5 + 0.01


## Each bolt for itself: it hit, or you have dodged it.
func _judge() -> void:
	if not long_shots:
		super()
		return
	_watch_slip()
	if _out.is_empty() or _time < _out[0]:
		return
	_out.pop_front()
	if friend or state in [FALL, WON]:
		return
	_missed += 1
	_give_shots()
	if _kite.is_inside_tree():
		Events.attack_dodged.emit(target, _kite)
	if _missed >= 2 and _is_half() and _out.is_empty() and state == GAIN:
		_line = _pitched(_ahead, 0.0)
		_go(LEAVE, "both missed")
		_open_up(Rules.num("vesna.mistake_time"))
	if _out.is_empty() and state not in ATTACKING:
		_missed = 0


func bolt_landed() -> void:
	if not long_shots:
		super()
		return
	hits += 1
	_out.pop_front()
	_missed = -1
	if _out.is_empty() and state not in ATTACKING:
		_missed = 0
