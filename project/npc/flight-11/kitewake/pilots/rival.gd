class_name Rival
extends RefCounted
## The pilot who warns, shoots, passes and climbs away. Every other rival is built on him.
##
## fly_by -> gain -> get_behind -> dive -> warn -> volley -> pass -> leave -> gain. `front` is his answer to a
## player who keeps turning at him. `stalled` and `lost_you` interrupt, `fall` and `won` end it. Round rock
## he steers inside any state except warn and volley: `avoiding`.
##
## A flight can give him a `habit`. Then he stands in `wait` between two attacks, after `gain`, until his reason comes:
## - WAITS_ABOVE: high over the warm air nearest to you, so that he shows where to climb. He comes after `wait_time`,
##   which stands still while you climb, or as soon as you are near his height. Then he has to attack without a
##   dive, and is open afterwards, whether you dodged or not.
## - COMES_TO_BELL: silent at his `place`, until you ring within hearing. Then he comes to where you rang.
## - GUARDS: round his `place`, until you come near. He turns back when you leave, and a bell draws him off.
##
## With `habit_at` below 1 the habit is his second turn: his hull stops exactly there, the opening ends, you get
## some shots back, and he climbs away in plain sight. Otherwise one good opening would skip the second turn.
##
## He flies the same FlightModel as everybody, through KiteInput. One agreed exception: `extra_pull`, only in
## REPOSITIONING and only up to `dive_speed`. It never touches aim, warning or opening.
## All numbers: rules/numbers.json, group `first_rival`, then pilots/habits.json. See `number`.

## For whoever wants more than Events tells. `warning_ended` comes together with Events.attack_ended.
signal state_changed(from: StringName, to: StringName, why: String)
signal warning_ended()
signal volley_begun()
signal passed()

const FLY_BY := &"fly_by"
const GAIN := &"gain"
const GET_BEHIND := &"get_behind"
const DIVE := &"dive"
const FRONT := &"front"
const WARN := &"warn"
const VOLLEY := &"volley"
const PASS := &"pass"
const LEAVE := &"leave"
const STALLED := &"stalled"
const LOST_YOU := &"lost_you"
const WAIT := &"wait"
const WON := &"won"
const FALL := &"fall"
## Hit out of the sun: he sees nothing, flies straight on and is open for `later.surprise_open_time`.
const DAZZLED := &"dazzled"
const REPOSITIONING: Array[StringName] = [FLY_BY, GAIN, GET_BEHIND, DIVE, FRONT, WAIT]
const WAITS_ABOVE := &"waits_above"
const COMES_TO_BELL := &"comes_to_bell"
const GUARDS := &"guards"
const ATTACKING: Array[StringName] = [WARN, VOLLEY, PASS]
const HABITS := "res://pilots/habits.json"
const LAND := 1
## Ticks between two looks at rock and cloud.
const LOOK_EVERY := 6

## Whom he fights. Left empty it is `target_name`, and without one the player. For a friend: the nearest enemy.
var target: Node3D = null
## The kite he fights, by its id in the flight. While it is not in the air he circles where he began.
## May be changed at any time: he breaks off and goes for the new one.
var target_name := "":
	set(value):
		if value == target_name:
			return
		_end_attack()
		target_name = value
		target = null
## He shoots for the player, as Vesna does in flight 16. May be changed at any time.
var friend := false:
	set(value):
		if value == friend:
			return
		_end_attack()
		friend = value
		target = null
var state: StringName = FLY_BY
## True while a hit on him counts `player_arms.open_multiplier` times.
var open := false
## True while he steers round rock (or, for Barnaby, cloud).
var avoiding := false
## False: no showing off and no wide volley, straight into the fight.
var introduces_himself := true
## One of the three above, or empty. May be changed at any time.
var habit := &""
## The habit holds once his hull is down to this share: 0.5 is a second turn at half hull. His hull stops there
## once, also for a rival like Barnaby whose second turn is his own nature and needs no `habit`.
var habit_at := 1.0
## Where he waits (COMES_TO_BELL) or what he guards (GUARDS), in metres in the world.
var place := Vector3.INF
## The share of his hull with which he starts: 0.5 after a checkpoint at half hull.
var start_hull := 1.0
## For WAITS_ABOVE: the flight's air, as its file has it. Of {"kind": "warm", "at": [x, z], "top": y} he uses these
## three. Without any warm air he waits high behind you.
var warm_air: Array = []
## Towards the sun. The flight sets it on every pilot. With it, whoever hits him out of the sun dazzles him.
var sun := Vector3.ZERO
## For Kite: bolts cannot take his hull below this.
var hull_floor := 0.0
## The others he takes turns with. Left empty: every Rival in the air.
var company: Array[Rival] = []
## His own stream of chance. Left empty it comes from Game.
var chance: RandomNumberGenerator = null
## Checks replace this with their own rock: (from, direction, metres) -> is it clear?
var clear_way: Callable = _no_rock

# The attack under way.
var head_on := false
var aim := Vector3.FORWARD
var aim_fixed := false
var hits := 0

static var _habits: Dictionary = {}

var _group := &"first_rival"
var _known: Dictionary[StringName, float] = {}
var _kite: Node3D = null
var _model: FlightModel = null
var _tick := 0
var _time := 0.0
var _since := 0.0
var _warned_at := -INF
var _rested_at := 0.0
var _volley_over_at := -INF
var _bolts := 0
var _wide := false
## The side of you on which the wide volley passes: 1 his right, -1 his left.
var _wide_side := 1.0
var _wide_aim := Vector3.ZERO
var _judged := false
var _clean := false
## A slip is needed for a clean dodge, a miss alone is not enough.
var _must_slip := false
var _pennant := false
var _seen_open := 0.0
var _faced := 0.0
var _drawing_off := true
var _weave_side := 1.0
var _weave_until := 0.0
var _way_round := Vector3.ZERO
var _way_until := -INF
var _blind := false
var _blind_for := 0.0
var _spread := 0.0
var _fire := false
# He waits once for each attack, so that a dive broken off does not send him back to waiting.
var _may_wait := true
var _wait_height := 0.0
## The middle of the column over which he waits.
var _over := Vector3.INF
var _waited := 0.0
## You climbed to him, so his next attack has no dive in it.
var _no_dive := false
## His second turn is still to come.
var _turn_ahead := false
var _turned_at := -INF
var _bell_at := Vector3.INF
var _bell_until := -INF

var _looks_round_until := -INF
var _home := Vector3.ZERO
## Somebody has just hit him out of the sun.
var _surprised := false
var _dazzled_at := -INF
## When the one he fights was last in the sun for him.
var _in_sun_at := -INF
var _can_be_dazzled := true
var _open_when_busy := false
var _busy := false
var _struck_while_busy := 0

# What he sees in this tick.
var _at := Vector3.ZERO
var _ahead := Vector3.FORWARD
var _speed := 0.0
var _you := Vector3.INF
var _your_velocity := Vector3.ZERO
var _your_nose := Vector3.FORWARD
## Your course over the last seconds. Short when you circle.
var _your_way := Vector3.ZERO
var _to := Vector3.ZERO
var _distance := 0.0
## Degrees between the way behind you and him: 0 is exactly on your tail.
var _off_tail := 0.0
## Degrees between your nose and him.
var _off_nose := 0.0
## How you turn, in radians a second to the right, evened out over `eye` seconds. Only for those who watch it.
var _your_turn := 0.0
var _your_last_way := Vector3.ZERO


func _init() -> void:
	Events.bolt_hit.connect(_on_bolt_hit)
	Events.kite_fell.connect(_on_kite_fell)
	Events.bell_rung.connect(_on_bell_rung)
	Events.attack_warned.connect(_on_attack_warned)


## What the flight's file says about this kite. Every part is optional:
## {"habit": "waits_above", "habit_at": 0.5, "place": [x, y, z], "start_hull": 0.5, "target": "barnaby",
## "friend": true, "introduces_himself": false, "surprise": false, "busy_is_open": true}
func setup(entry: Dictionary) -> void:
	target_name = str(entry.get("target", ""))
	friend = bool(entry.get("friend", false))
	introduces_himself = bool(entry.get("introduces_himself", introduces_himself))
	habit = StringName(str(entry.get("habit", "")))
	if habit not in [&"", WAITS_ABOVE, COMES_TO_BELL, GUARDS]:
		push_error("Rival: there is no habit \"%s\"" % habit)
		habit = &""
	habit_at = float(entry.get("habit_at", 1.0))
	start_hull = float(entry.get("start_hull", 1.0))
	_can_be_dazzled = _knows(entry, "surprise", &"surprise_from_flight")
	_open_when_busy = Rules.num("fight.busy_is_open") != 0.0 and _knows(entry, "busy_is_open", &"busy_from_flight")
	if entry.has("place"):
		place = Vector3(entry["place"][0], entry["place"][1], entry["place"][2])
	if habit in [COMES_TO_BELL, GUARDS] and not place.is_finite():
		push_error("Rival: the habit \"%s\" needs a place" % habit)
		habit = &""


## Where a number of his may stand, the best place first: "group.key".
func _places_of(key: StringName) -> Array[String]:
	return ["%s.%s" % [_group, key], "first_rival.%s" % key]


## One of his numbers. In each of its places rules/numbers.json comes before pilots/habits.json.
func number(key: StringName) -> float:
	if _known.has(key):
		return _known[key]
	if _habits.is_empty():
		var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(HABITS))
		_habits = data if data is Dictionary else {}
	for where: String in _places_of(key):
		var name := where.split(".")
		if Rules.has(where):
			_known[key] = Rules.num(where)
			return _known[key]
		if _habits.get(name[0], {}).has(name[1]):
			_known[key] = float(_habits[name[0]][name[1]]["value"])
			return _known[key]
	push_error("Rival: no number called %s for %s" % [key, _group])
	return 0.0


# What the crossbow asks

## The way his next bolt leaves: the bow swivels, so it is not exactly his nose.
func bolt_direction() -> Vector3:
	return aim


func bolt_damage() -> float:
	return number(&"bolt_damage")


# The tick

func think(kite: Node3D, delta: float) -> KiteInput:
	var model: FlightModel = kite.get(&"model")
	if model != _model:
		_begin(kite, model)
	_tick += 1
	_time += delta
	_since += delta
	_spread = 0.0
	_fire = false
	if not is_instance_valid(target) or (friend and target.get(&"fallen") == true):
		# Also when the one he was attacking has been taken away.
		_end_attack()
		if state in ATTACKING or state in [LEAVE, WON]:
			_go(GAIN, "nobody left to attack")
		target = _find_target()
		if target == null:
			return _ask(_round_obstacles(_without_target()), model)
	_look(delta)
	_begin_second_turn()
	_check_interruptions()
	_judge()

	var wish := _choose(delta)
	_mind_your_bolts()
	if state in REPOSITIONING:
		wish = _weave(wish)
	if state not in ATTACKING:
		# He never climbs into a stall, and turns round level instead of over the top.
		if _speed < number(&"climb_floor_speed") and wish.y > 0.0:
			wish = _pitched(wish, 0.0)
		if _ahead.angle_to(wish) > deg_to_rad(80.0):
			var side := signf(_flat(_ahead).cross(wish).y)
			wish = _pitched(_flat(_ahead).rotated(Vector3.UP, deg_to_rad(80.0) * (side if side != 0.0 else 1.0)), 3.0)
	if state != WARN and state != VOLLEY:
		wish = _round_obstacles(wish)
	if state in REPOSITIONING and _speed < number(&"wait_speed" if state == WAIT else &"dive_speed"):
		model.speed += number(&"extra_pull") * delta
	return _ask(wish, model)


func _ask(wish: Vector3, model: FlightModel) -> KiteInput:
	var asked := KiteInput.new()
	asked.steer = _stick(wish, model)
	asked.spread = _spread
	asked.fire = _fire
	return asked


func _find_target() -> Node3D:
	if Game.world == null:
		return null
	if not friend and target_name.is_empty():
		return Game.world.player
	var best: Node3D = null
	for kite: Node3D in Game.world.kites():
		if friend:
			if kite != _kite and kite.call(&"is_foe") and (best == null \
					or kite.position.distance_to(_kite.position) < best.position.distance_to(_kite.position)):
				best = kite
		elif kite.name == target_name:
			best = kite
	return best


## Beside the player as a friend, otherwise round the place where he began.
func _without_target() -> Vector3:
	_look_at_himself()
	if not friend or Game.world == null or Game.world.player == null:
		return _circle(_home, _home.y)
	var player: Node3D = Game.world.player
	var way := _flat(-player.basis.z)
	var post := player.position + way.cross(Vector3.UP) * number(&"friend_beside") + way * _speed * 1.5
	var wish := (post - _at).normalized()
	return _pitched(wish, clampf(_pitch_of(wish), -15.0, number(&"climb_out_angle") if _speed > number(&"climb_speed") else 3.0))


## For Kite, once he has fallen: down in slow circles, ringing. See pilots/README.md.
func fall(kite: Node3D, delta: float) -> KiteInput:
	var wait := Rules.num("later.bell_wait")
	var before := floori(_time / wait)
	_time += delta
	var asked := KiteInput.new()
	var nose := asin(clampf(-kite.basis.z.y, -1.0, 1.0))
	asked.steer = Vector2(0.5, clampf((deg_to_rad(-25.0) - nose) * 3.0, -1.0, 1.0))
	asked.bell = floori(_time / wait) != before
	return asked


## A fresh kite, also after a restart or a checkpoint: everything of the last fight is gone.
func _begin(kite: Node3D, model: FlightModel) -> void:
	_end_attack()
	_kite = kite
	_model = model
	_home = kite.position
	if chance == null:
		chance = Game.random("pilots/%s" % kite.name)
	kite.set(&"hull", number(&"hull") * start_hull)
	if kite.is_inside_tree():
		Events.hull_changed.emit(kite, number(&"hull") * start_hull)
	_time = 0.0
	_warned_at = -INF
	_volley_over_at = -INF
	_way_until = -INF
	_you = Vector3.INF
	_blind = false
	_blind_for = 0.0
	_weave_until = 0.0
	_may_wait = true
	_bell_until = -INF
	_turned_at = -INF
	_surprised = false
	_dazzled_at = -INF
	_in_sun_at = -INF
	_looks_round_until = -INF
	_busy = false
	_turn_ahead = habit_at < start_hull and Rules.num("first_rival.habit_ends_opening") != 0.0
	hull_floor = number(&"hull") * habit_at if _turn_ahead else 0.0
	_wide = introduces_himself
	_go(FLY_BY if introduces_himself else GAIN, "a new fight")


func _look_at_himself() -> void:
	_at = _kite.position
	_ahead = -_kite.basis.z
	_speed = _model.speed


## Cloud between him and you.
func _sees_nothing() -> bool:
	return Air.sample(target.position).cloud > 0.5 or Air.sample(_at).cloud > 0.5


func _look(delta: float) -> void:
	_look_at_himself()
	if _tick % LOOK_EVERY == 0:
		_blind = _sees_nothing()
	_blind_for = _blind_for + delta if _blind else 0.0
	# In cloud he goes on with the last place he saw.
	if not _blind or not _you.is_finite():
		_you = target.position
		_your_velocity = target.get(&"velocity")
		_your_nose = -target.basis.z
		_your_way += (_flat(_your_nose) - _your_way) * minf(delta / 3.0, 1.0)
	if is_in_sun(target.position, _at):
		_in_sun_at = _time
	_to = _you - _at
	_distance = maxf(_to.length(), 0.01)
	_off_nose = rad_to_deg(_your_nose.angle_to(-_to / _distance))
	_off_tail = 180.0 - _off_nose


## His hull has come down to where the habit begins.
func _begin_second_turn() -> void:
	if not _turn_ahead:
		if hull_floor > 0.0 and _time - _turned_at > number(&"turn_safe"):
			# The bolts that were in the air have landed.
			hull_floor = 0.0
		return
	if not _is_down_to_habit() or state == FALL:
		return
	_turn_ahead = false
	_turned_at = _time
	_may_wait = true
	_end_attack()
	_give_shots()
	_go(GAIN, "his second turn")


func _check_interruptions() -> void:
	var surprised := _surprised
	_surprised = false
	if state == FALL:
		return
	if target.get(&"fallen") == true:
		if state != WON:
			_end_attack()
			_go(WON, "you fell")
	elif state == WON:
		_go(GAIN, "you are back")
	elif _model.stalled:
		if state != STALLED:
			_end_attack()
			_go(STALLED, "stalled")
			_open_up(number(&"opening_max"))
	elif state == STALLED:
		_close()
		_go(GAIN, "flies again")
	elif surprised:
		_end_attack()
		_dazzled_at = _time
		_go(DAZZLED, "hit out of the sun")
		_open_up(Rules.num("later.surprise_open_time"))
	elif state in REPOSITIONING and state != WAIT and _blind_for > Rules.num("later.cloud_lose_you"):
		_go(LOST_YOU, "you are in cloud")
	elif state == LOST_YOU and not _blind:
		_go(GAIN, "sees you again")
	elif state in [GAIN, GET_BEHIND, DIVE, FRONT] and _has_habit() and habit == GUARDS and _time > _bell_until \
			and _you.distance_to(place) > number(&"guard_leave"):
		_go(WAIT, "you left what he guards")


func _choose(delta: float) -> Vector3:
	match state:
		FLY_BY: return _fly_by()
		GAIN: return _gain()
		GET_BEHIND: return _get_behind(delta)
		DIVE: return _dive()
		FRONT: return _front()
		WARN: return _warn()
		VOLLEY: return _volley(delta)
		PASS: return _pass()
		LEAVE: return _leave(delta)
		DAZZLED: return _dazzled()
		WAIT: return _wait(delta)
		LOST_YOU, WON: return _circle_above(_you)
	return _ahead


# The states. Each returns the direction he wants to fly in.

## Higher and ahead of you, so that you have seen him before he hunts you.
func _fly_by() -> Vector3:
	if _since > number(&"fly_by_time"):
		_go(GAIN, "seen enough")
	var show := _you + _flat(_your_nose) * number(&"fly_by_ahead") + _your_velocity + Vector3.UP * number(&"fly_by_above")
	return (show - _at).normalized()


func _gain() -> Vector3:
	if _time - _turned_at < number(&"turn_climb"):
		return _pitched(_ahead, number(&"climb_out_angle") if _speed > number(&"climb_speed") else 3.0)
	if _may_wait and _has_habit():
		_go(WAIT, str(habit))
	elif _at.y - _you.y > number(&"behind_above"):
		_go(GET_BEHIND, "high enough")
	elif _since > number(&"climb_time"):
		_go(GET_BEHIND, "climbed long enough")
	return _pitched(_ahead, number(&"climb_out_angle") if _speed > number(&"climb_speed") else 3.0)


func _get_behind(delta: float) -> Vector3:
	var my_turn := _my_turn()
	if not my_turn:
		# Behind you and above, in the mirror. This time does not make him impatient.
		_rested_at = _time
	_faced = _faced + delta if _off_tail > number(&"front_near_tail") else maxf(0.0, _faced - delta)
	if _time - _rested_at > number(&"front_wait") and _faced > number(&"front_after"):
		_faced = 0.0
		_drawing_off = true
		_go(FRONT, "you keep turning at him")
	elif _impatient():
		_drawing_off = true
		_go(FRONT, "you keep turning away from his dives")
	elif _time - _warned_at > number(&"again_after") and _distance > number(&"attack_distance_max") \
			and _distance < number(&"dive_from") and _off_tail < number(&"attack_side") and _likes_the_place() and my_turn:
		_go(DIVE, "behind you")
	var wish := (_place_behind() - _at).normalized()
	return _pitched(wish, minf(_pitch_of(wish), number(&"climb_out_angle") if _speed > number(&"climb_speed") else -3.0))


func _has_habit() -> bool:
	return habit != &"" and _is_down_to_habit()


func _is_down_to_habit() -> bool:
	return float(_kite.get(&"hull")) <= number(&"hull") * habit_at + 0.01


## Between two attacks, for a rival with a habit. Each habit has a reason to end it.
func _wait(delta: float) -> Vector3:
	match habit:
		WAITS_ABOVE:
			if _your_velocity.y < number(&"wait_rise"):
				_waited += delta
			if _wait_height - _you.y < number(&"wait_near"):
				_no_dive = true
				_stop_waiting("you came up to him")
			elif _waited > number(&"wait_time") or _since > number(&"wait_most"):
				_stop_waiting("waited long enough")
			return _circle(_over, _wait_height) if _over.is_finite() else _hang_behind()
		COMES_TO_BELL:
			if _time < _bell_until:
				_stop_waiting("you rang")
			elif _since > number(&"bell_patience"):
				_stop_waiting("you never rang")
			return _circle(place, place.y)
		GUARDS:
			if _time < _bell_until:
				# Off to where it rang. He attacks only if you are there.
				if _you.distance_to(_bell_at) < number(&"guard_reach"):
					_stop_waiting("found you at the bell")
				return _circle(_bell_at, _bell_at.y + number(&"circle_above"))
			if _you.distance_to(place) < number(&"guard_reach"):
				_stop_waiting("you came near what he guards")
			return _circle(place, place.y)
	_stop_waiting("no reason to wait")
	return _ahead


## Above you, but never so high that the lift ends below him: you must be able to climb to him.
func _choose_height() -> void:
	_wait_height = _you.y + number(&"wait_above")
	_over = Vector3.INF
	var top := INF
	for air: Dictionary in warm_air:
		if air.get("kind") != "warm":
			continue
		var middle := Vector3(air["at"][0], _you.y, air["at"][1])
		if not _over.is_finite() or middle.distance_to(_you) < _over.distance_to(_you):
			_over = middle
			top = float(air.get("top", INF))
	_wait_height = minf(_wait_height, top - number(&"wait_under_top"))


## High on your tail, so that he can come at once. If you circle he circles too, wide.
func _hang_behind() -> Vector3:
	if _your_way.length() < 0.6:
		return _circle(_you, _wait_height, number(&"behind_back"))
	var post := _you - _your_way.normalized() * number(&"behind_back")
	post.y = _wait_height
	# A little beyond, so that he flies with you when he has arrived and not round the spot.
	var wish := post + _your_way * 80.0 - _at
	return _pitched(wish, clampf((_wait_height - _at.y) * 0.3, -15.0, number(&"climb_out_angle") if _speed > number(&"climb_speed") else 3.0))


func _stop_waiting(why: String) -> void:
	_may_wait = false
	_go(GET_BEHIND, why)


## For a rival who waits for more than your tail before he dives.
func _likes_the_place() -> bool:
	return true


## Where he wants to begin his dive.
func _place_behind() -> Vector3:
	var above := number(&"behind_above")
	if habit == WAITS_ABOVE and _has_habit():
		# From where he is: he does not climb away again from somebody who has climbed to him.
		above = clampf(_at.y - _you.y, 10.0, number(&"wait_above"))
	return _you - _flat(_your_nose) * number(&"behind_back") + Vector3.UP * above


func _dive() -> Vector3:
	var wish := _lead()
	var behind := _off_tail < number(&"attack_side")
	if _distance < number(&"attack_distance_min"):
		_go(GAIN, "too near")
	elif not behind and _distance < number(&"dive_give_up"):
		_go(GAIN, "off your tail")
	elif _since > number(&"dive_time"):
		_go(GAIN, "cannot catch you")
	elif not _my_turn():
		_go(GAIN, "another was quicker")
	elif behind and _distance <= number(&"attack_distance_max") and _pointed_at(wish) \
			and _speed > _your_velocity.length() + number(&"warn_faster") and _may_attack():
		_raise_pennant(false)
	return wish


## You have turned out of every attack for so long that he draws off, comes back, and attacks from any side.
## Bolts miss you there by themselves, so only a slip counts as a clean dodge: circling must not open him for nothing.
func _impatient() -> bool:
	return _time - _rested_at > number(&"patience")


## Draws off, level with you, turns, and comes straight at you.
func _front() -> Vector3:
	if _drawing_off:
		# His turn takes a few seconds, and you come nearer meanwhile. Turning too late cost him whole attacks.
		var coming := maxf(-_your_velocity.dot(_to / _distance), 0.0) * PI / _model.turn_rate(_speed)
		if _distance > maxf(number(&"front_draw_off"), number(&"front_distance_max") + coming * number(&"front_turn")):
			_drawing_off = false
		elif _distance > number(&"attack_distance_max") and _off_tail < number(&"attack_side") and _flies_on():
			if not _impatient():
				_go(GET_BEHIND, "you no longer turn at him")
			elif _flying_away() > 0.8:
				_drawing_off = false
		var up := _you.y + number(&"front_above") - _at.y - _speed * _ahead.y * 1.5
		return _pitched(-_to, clampf(up * 0.4, -25.0, 20.0))
	var wish := _to / _distance
	if _distance < _front_least() or not _my_turn():
		_drawing_off = true
		if _off_tail < number(&"front_near_tail") and not _impatient():
			_go(GET_BEHIND, "you turned away")
	elif _distance <= lerpf(number(&"front_distance_max"), number(&"attack_distance_max"), _flying_away()) and (_impatient() or _off_nose < number(&"front_nose_angle")) \
			and _pointed_at(wish) and _may_attack():
		_raise_pennant(_off_nose < 90.0)
	return wish


## Is his place behind you worth going back to?
func _flies_on() -> bool:
	return true


## The shortest way for warning, volley and passing. front_distance_min is for two kites racing at each other;
## to somebody who circles it takes less, and he gets more time to wait for your nose.
func _front_least() -> float:
	var least := number(&"front_distance_min")
	var towards := clampf(-_your_way.dot(_flat(_to)), 0.0, 1.0)
	least -= (1.0 - towards) * _your_velocity.length() * (warning_seconds() + number(&"volley_size") * number(&"volley_gap"))
	return lerpf(least, number(&"attack_distance_min"), _flying_away())


## 1 when you have flown straight away from him for seconds, 0 when you circle or come. Then he has to be as
## near as from behind, or his bolts do not reach you.
func _flying_away() -> float:
	return clampf(_your_way.dot(_flat(_to)), 0.0, 1.0)


func _warn() -> Vector3:
	var wish := _lead()
	if _wide or not aim_fixed:
		aim = wish
	if _time - _warned_at >= warning_seconds():
		_go(VOLLEY, "the warning is over")
		volley_begun.emit()
	return wish


func _bolt_due() -> bool:
	return state == VOLLEY and _time - _warned_at >= warning_seconds() + _bolts * number(&"volley_gap")


func _volley(delta: float) -> Vector3:
	var wish := _lead()
	if _wide:
		aim = wish
	elif not aim_fixed:
		aim = _turned(aim, wish, deg_to_rad(number(&"aim_follow")) * delta)
	if _bolt_due():
		_fire = true
		_bolts += 1
		if _bolts >= int(number(&"volley_size")):
			_volley_over_at = _time
			_go(PASS, "the last bolt has left")
	return wish


func _pass() -> Vector3:
	var ahead_of_you := -_to.dot(_your_nose)
	if ahead_of_you < 0.0 if head_on else ahead_of_you > 0.0 and _judged:
		_go(LEAVE, "passed you")
		passed.emit()
	elif _since > number(&"pass_time"):
		_go(LEAVE, "could not pass you")
	if state == LEAVE:
		_seen_open = 0.0
		if _no_dive:
			_open_up(number(&"opening_max"))
	if head_on:
		return _pitched(_ahead, number(&"front_climb"))
	return (_you + _your_velocity * 0.5 + Vector3.UP * number(&"pass_above") - _at).normalized()


## A stronger wind, for those who would else not come past you: never while he warns or shoots.
func _run(delta: float) -> void:
	if _speed < number(&"run_speed"):
		_model.speed += number(&"run_pull") * delta


func _leave(delta: float) -> Vector3:
	if _off_nose < number(&"opening_view_angle"):
		_seen_open += delta
	if _seen_open > open_seconds() or _since > number(&"opening_max"):
		_end_attack()
		_go(GAIN, "the opening is over")
	if head_on and open:
		_spread = 1.0 if _speed > number(&"front_open_speed") else 0.0
		return _pitched(_ahead, 0.0)
	# While he is open he stays within reach of a nose that speed holds down.
	return _pitched(_ahead, number(&"open_climb" if open else &"climb_out_angle"))


func _dazzled() -> Vector3:
	if _since > Rules.num("later.surprise_open_time"):
		_end_attack()
		_go(GAIN, "sees again")
	return _pitched(_ahead, 0.0)


func _circle_above(middle: Vector3) -> Vector3:
	return _circle(middle, middle.y + number(&"circle_above"))


func _circle(middle: Vector3, height: float, radius := number(&"circle_radius")) -> Vector3:
	var off := Vector3(middle.x - _at.x, 0.0, middle.z - _at.z)
	var away := maxf(off.length(), 1.0)
	var lead := asin(radius / away) if away > radius else PI / 2.0 + (radius - away) / radius * 0.6
	return _pitched((off / away).rotated(Vector3.UP, lead), clampf((height - _at.y) * 0.3, -15.0, number(&"climb_out_angle") if _speed > number(&"climb_speed") else 3.0))


# The attack

## The setting "Time to dodge" lengthens it for those who want that.
func warning_seconds() -> float:
	return number(&"warning_time") * Options.num("help_warning")


func open_seconds() -> float:
	return number(&"no_dive_open_time") if _no_dive else Rules.num("dodge.open_time_after_pass")


func _raise_pennant(from_the_front: bool) -> void:
	head_on = from_the_front
	# Where the bolts cross your way in front of you, so that you see them.
	_wide_side = -1.0 if _flat(_to).cross(Vector3.UP).dot(_your_nose) < 0.0 else 1.0
	_wide_aim = Vector3.ZERO
	aim = _lead()
	aim_fixed = false
	hits = 0
	_bolts = 0
	_judged = false
	_clean = false
	_must_slip = _wide or _impatient()
	_pennant = true
	_may_wait = true
	_warned_at = _time
	if _wide:
		_go(WARN, "shows you what a pennant means")
	else:
		_go(WARN, "head-on" if head_on else "from behind")
	if _kite.is_inside_tree():
		Events.attack_warned.emit(_kite, target)


## An attack may not begin when he cannot see you, or when rock would spoil it.
func _may_attack() -> bool:
	var far := _speed * number(&"look_before_attack")
	return not _blind and _my_turn() and clear_way.call(_at, _to / _distance, _distance) and clear_way.call(_at, _ahead, far)


## Several rivals take turns: one pennant at a time, `fight.next_warning` seconds after another's volley, and never
## while one of them is open, because you have earned that.
func _my_turn() -> bool:
	for other: Rival in _company():
		if other == self or other.friend != friend or other.target != target or other.state == FALL:
			continue
		if other.state in ATTACKING or other.open or other.rested() < Rules.num("fight.next_warning"):
			return false
		# Whoever was last lets the others go first, for a while.
		if rested() < number(&"turn_yields") and other.rested() > rested() and other.state in REPOSITIONING and other.state != WAIT:
			return false
	return true


## Seconds since his last volley.
func rested() -> float:
	return _time - _volley_over_at


func _company() -> Array[Rival]:
	if not company.is_empty() or Game.world == null:
		return company
	var all: Array[Rival] = []
	for kite: Node3D in Game.world.kites():
		if kite.get(&"pilot") is Rival:
			all.append(kite.get(&"pilot"))
	return all


## A slip begun after the pennant fixes his aim. Read from the kite itself: a refused slip does nothing.
func _watch_slip() -> void:
	if aim_fixed or state not in [WARN, VOLLEY] or Rules.num("dodge.slip_fixes_aim") == 0.0:
		return
	var yours: FlightModel = target.get(&"model")
	if yours != null and yours.slip_left > 0.0 and Rules.num("dodge.slip_time") - yours.slip_left < _time - _warned_at:
		aim_fixed = true


func _judge() -> void:
	_watch_slip()
	if _judged or state not in [PASS, LEAVE]:
		return
	var last_bolt := _warned_at + warning_seconds() + (number(&"volley_size") - 1.0) * number(&"volley_gap")
	if _time <= last_bolt + number(&"judge_after_slip" if aim_fixed else &"judge_after"):
		return
	_judged = true
	_lower_pennant()
	_clean = hits <= _forgiven() and (not _must_slip or aim_fixed)
	_wide = false
	if _clean:
		_give_shots()
		if _kite.is_inside_tree():
			Events.attack_dodged.emit(target, _kite)
		_open_up(number(&"pass_time") + number(&"opening_max"))


## One graze of a volley is forgiven. Of a single bolt there is nothing to forgive.
func _forgiven() -> int:
	return mini(int(Rules.num("dodge.clean_dodge_max_hits")), int(number(&"volley_size")) - 1)


func _give_shots() -> void:
	target.set(&"shots", minf(float(target.get(&"shots")) + Rules.num("dodge.clean_dodge_refill"), Rules.num("player_arms.spring_size")))


## Told by the crossbow through Events.bolt_hit. The checks call it themselves.
func bolt_landed() -> void:
	hits += 1
	if _judged and _clean and state in [PASS, LEAVE] and hits > _forgiven():
		_clean = false
		if not _open_anyway():
			_close()


## Open whatever you did: after an attack without a dive, or by a rival's own mistake.
func _open_anyway() -> bool:
	return _no_dive and state == LEAVE


## `most`: the longest it can last. `kite_closed` ends it.
func _open_up(most: float) -> void:
	if open:
		return
	_lower_pennant()
	if friend:
		return
	open = true
	if _kite.is_inside_tree():
		Events.kite_opened.emit(_kite, most)


func _close() -> void:
	if not open:
		return
	open = false
	if _kite.is_inside_tree():
		Events.kite_closed.emit(_kite)


func _lower_pennant() -> void:
	if _pennant:
		_pennant = false
		warning_ended.emit()
		if is_instance_valid(_kite) and _kite.is_inside_tree():
			Events.attack_ended.emit(_kite)


## The only way out of an attack, however it ends.
func _end_attack() -> void:
	_lower_pennant()
	_close()
	aim_fixed = false
	head_on = false
	_no_dive = false


func _on_bolt_hit(kite: Node3D, by: Node3D, _damage: float, _position: Vector3) -> void:
	if _kite == null:
		return
	if by == _kite and kite == target:
		bolt_landed()
	elif kite == _kite and is_instance_valid(by):
		struck_from(by.position, by == target)
		_count_while_busy(by)


## Not while he attacks you, not while he is open already, and not again and again. The hit itself still counts
## once: he opens a tick later. An attack out of the sun still counts when he has moved out of line before the
## bolt arrives. The checks call it themselves.
func struck_from(from: Vector3, by_target := true) -> void:
	if _can_be_dazzled and not friend and not open and _off_guard() \
			and _time - _dazzled_at > number(&"dazzled_again") and _time - _turned_at > number(&"turn_climb") \
			and (is_in_sun(from, _kite.position) or by_target and _time - _in_sun_at < number(&"sun_memory")):
		_surprised = true


## States in which a hit out of the sun surprises him.
func _off_guard() -> bool:
	return state in REPOSITIONING or state in [LEAVE, LOST_YOU]


## True if whoever is at `eye` has to look into the sun to see `place_seen`.
func is_in_sun(place_seen: Vector3, eye: Vector3) -> bool:
	return sun.y > 0.0 and rad_to_deg(sun.angle_to(place_seen - eye)) < Rules.num("later.sun_angle")


## Some rules begin with a flight. A flight or a kite may say {"surprise": true} or false itself.
func _knows(entry: Dictionary, rule: String, from_flight: StringName) -> bool:
	if entry.has(rule):
		return bool(entry[rule])
	if Game.world == null:
		return true
	var flight: Dictionary = Game.world.flight
	return bool(flight.get(rule, float(flight.get("order", 0)) >= number(from_flight)))


## While he attacks somebody else he is open to you, from his dive until he has passed. His pennant stays up: it is
## not for you.
func _mind_your_bolts() -> void:
	var busy := _open_when_busy and not friend and Game.world != null and target != Game.world.player \
			and state in [DIVE, WARN, VOLLEY, PASS]
	if busy and not open:
		_struck_while_busy = 0 if not _busy else _struck_while_busy
		open = true
		if _kite.is_inside_tree():
			Events.kite_opened.emit(_kite, number(&"dive_time"))
	elif _busy and not busy and not (state == LEAVE and _clean):
		_close()
	_busy = busy


## Enough hits before his volley, and he lets the other go.
func _count_while_busy(by: Node3D) -> void:
	if not _busy or state not in [DIVE, WARN] or Game.world == null or by != Game.world.player:
		return
	_struck_while_busy += 1
	if _struck_while_busy >= int(Rules.num("fight.drive_off_hits")):
		_busy = false
		_end_attack()
		_warned_at = _time
		_go(GAIN, "driven off")


func _on_kite_fell(kite: Node3D, _reason: String) -> void:
	if _kite != null and kite == _kite:
		_end_attack()
		_go(FALL, "shot down")


## Somebody else than the one he fights whistles at him: he looks round for who it was, and does not weave.
func _on_attack_warned(kite: Node3D, whom: Node3D) -> void:
	if _kite != null and whom == _kite and kite != target:
		_looks_round_until = _time + number(&"looks_round")


func _on_bell_rung(kite: Node3D, at: Vector3) -> void:
	if _kite == null or kite != target or not is_instance_valid(_kite):
		return
	if habit in [COMES_TO_BELL, GUARDS] and at.distance_to(_kite.position) < Rules.num("later.bell_reach"):
		_bell_at = at
		_bell_until = _time + number(&"bell_draws")


# Steering

func _lead() -> Vector3:
	if _wide and state in [WARN, VOLLEY]:
		# For each bolt anew. Between them only his nose follows it.
		if state == WARN and _tick % 6 == 0 or _bolt_due() or _wide_aim == Vector3.ZERO:
			_wide_aim = _wide_of_you()
		return _wide_aim
	return (_you + _your_velocity * _distance / Rules.num("player_arms.bolt_speed") - _at).normalized()


## "First one's wide" is a promise: just beyond the place that you could reach at most, whatever you do from now
## on. While you can still slip that is more than a slip away. After your slip it is close beside you.
func _wide_of_you() -> Vector3:
	var straight := _you + _your_velocity * _distance / Rules.num("player_arms.bolt_speed") - _at
	var ways: Array[float] = [_wide_way(1.0), _wide_way(-1.0)]
	var ahead := Vector3.FORWARD.signed_angle_to(_flat(straight), Vector3.UP)
	var off: Array[float] = [absf(angle_difference(ahead, ways[0])), absf(angle_difference(ahead, ways[1]))]
	# On the side where they come nearest, but not to and fro.
	var now := 0 if _wide_side > 0.0 else 1
	if off[1 - now] < off[now] - deg_to_rad(number(&"wide_other_side")):
		_wide_side = -_wide_side
		now = 1 - now
	return _pitched(Vector3.FORWARD.rotated(Vector3.UP, ways[now]), rad_to_deg(asin(straight.normalized().y)))


## The compass direction of a bolt that passes you on this side even if you throw yourself at it: 1 his right.
## You turn that way level, or nearer to him, or diving: he shoots past the furthest of the three.
func _wide_way(side: float) -> float:
	var across := _flat(_to).cross(Vector3.UP) * side
	var middle := Vector3.FORWARD.signed_angle_to(_flat(_to), Vector3.UP)
	var most := -INF
	for goal: Vector3 in [across, (across - _flat(_to)).normalized(), _pitched(across, -40.0)]:
		var to := _you_could_be(goal, across) - _at
		var far := maxf(Vector2(to.x, to.z).length(), 1.0)
		var clear := Rules.num("first_rival.hit_radius_on_you") + number(&"wide_spare")
		most = maxf(most, -side * angle_difference(middle, Vector3.FORWARD.signed_angle_to(_flat(to), Vector3.UP)) + asin(minf(clear / far, 1.0)))
	return middle - side * most


## Where a bolt that leaves now could meet you if you turned to `goal` and slipped `across`.
func _you_could_be(goal: Vector3, across: Vector3) -> Vector3:
	const STEP := 1.0 / 20.0
	var you := _double(target.get(&"model"))
	var air := Air.sample(_you)
	var asked := KiteInput.new()
	var speed := Rules.num("player_arms.bolt_speed")
	# Another slip counts on top at its full length: pressed at the right moment it costs you no way.
	var ready := you.slip_wait
	var sideways := 0.0
	var there := you.position
	var seconds := 0.0
	while seconds * speed < there.distance_to(_at) and seconds < Rules.num("player_arms.bolt_life"):
		var turn := _flat(you.heading()).signed_angle_to(_flat(goal), Vector3.DOWN)
		asked.steer = Vector2(clampf(turn * 4.0, -1.0, 1.0), clampf((asin(goal.y) - you.pitch) * 4.0, -1.0, 1.0))
		you.step(asked, air, STEP)
		seconds += STEP
		if seconds > ready:
			sideways = maxf(sideways, absf(Vector3(cos(you.yaw), 0.0, -sin(you.yaw)).dot(across)))
		var left := 1.0 - clampf((seconds - ready) / Rules.num("dodge.slip_time"), 0.0, 1.0)
		there = you.position + across * sideways * Rules.num("dodge.slip_distance") * (1.0 - left * left)
	return there


## Your kite as it is now, to try out what you could do.
func _double(yours: FlightModel) -> FlightModel:
	if yours == null:
		return FlightModel.new(_you, atan2(-_your_nose.x, -_your_nose.z), 0.0, _your_velocity.length())
	var twin := FlightModel.new(yours.position, yours.yaw, yours.pitch, yours.speed)
	twin.stalled = yours.stalled
	twin.steer = yours.steer
	twin.slip_left = yours.slip_left
	twin.slip_wait = yours.slip_wait
	twin.slip_direction = yours.slip_direction
	twin._slip_way = yours._slip_way
	twin.daze_left = yours.daze_left
	return twin


## For whoever aims with `_lead_round`: call it each tick, after `_look`.
func _watch_turn(delta: float) -> void:
	var way := _flat(_your_velocity)
	if _your_last_way != Vector3.ZERO:
		var turn := _your_last_way.signed_angle_to(way, Vector3.DOWN) / delta
		_your_turn += (turn - _your_turn) * minf(delta / number(&"eye"), 1.0)
	_your_last_way = way


func _forget_turn() -> void:
	_your_turn = 0.0
	_your_last_way = Vector3.ZERO


## Where you and a bolt that leaves now would meet if you went on along the circle you are flying.
func _meet_round() -> Vector3:
	var level := Vector3(_your_velocity.x, 0.0, _your_velocity.z)
	var right := level.cross(Vector3.UP)
	var meet := _you
	for i in 4:
		var seconds := meet.distance_to(_at) / Rules.num("player_arms.bolt_speed")
		if absf(_your_turn) < 0.02:
			meet = _you + _your_velocity * seconds
		else:
			var turned := _your_turn * seconds
			meet = _you + (level * sin(turned) + right * (1.0 - cos(turned))) / _your_turn + Vector3.UP * _your_velocity.y * seconds
	return meet


func _pointed_at(wish: Vector3) -> bool:
	return rad_to_deg(_ahead.angle_to(wish)) < number(&"warn_nose")


## He weaves when aimed at, and never while open: straight flight means shoot now.
func _weave(wish: Vector3) -> Vector3:
	if _time < _looks_round_until or state == DIVE or state == FLY_BY or (state == FRONT and not _drawing_off):
		return wish
	if _distance > number(&"weave_if_nearer") or _off_nose > number(&"weave_if_nose_within"):
		return wish
	if _time > _weave_until:
		_weave_side = -_weave_side
		var every := Rules.list("first_rival.weave_every")
		_weave_until = _time + chance.randf_range(every[0], every[1])
	return wish.rotated(Vector3.UP, _weave_side * deg_to_rad(number(&"weave_angle")))


func _round_obstacles(wish: Vector3) -> Vector3:
	var sea := Game.world.sea_level if Game.world != null else 0.0
	if _at.y < sea + number(&"sea_margin") and wish.y < 0.1 and state != STALLED:
		wish = _pitched(wish, 10.0)
	if _time < _way_until:
		return _way_round
	if (_tick + 3) % LOOK_EVERY != 0:
		return wish
	avoiding = false
	if _is_free(_ahead) and (_ahead.angle_to(wish) < 0.1 or _is_free(wish)):
		return wish
	# The smallest turn into clear air, a little upwards.
	for turn: float in [25.0, -25.0, 50.0, -50.0, 80.0, -80.0, 110.0, -110.0]:
		var way := _pitched(_flat(_ahead).rotated(Vector3.UP, deg_to_rad(turn * _weave_side)), 8.0)
		if _is_free(way):
			_way_round = way
			_way_until = _time + number(&"keep_clear")
			avoiding = true
			return way
	return _pitched(_ahead, 40.0)


func _is_free(way: Vector3) -> bool:
	return clear_way.call(_at, way, _speed * number(&"look_ahead"))


## Three feelers, a wing's width apart at the far end.
func _no_rock(from: Vector3, way: Vector3, far: float) -> bool:
	if _kite == null or not _kite.is_inside_tree():
		return true
	var space := _kite.get_world_3d().direct_space_state
	var side := way.cross(Vector3.UP).normalized() * 8.0
	for off: Vector3 in [Vector3.ZERO, side, -side]:
		var ray := PhysicsRayQueryParameters3D.create(from, from + way * far + off, LAND)
		if not space.intersect_ray(ray).is_empty():
			return false
	return true


func _stick(wish: Vector3, model: FlightModel) -> Vector2:
	var turn := Vector2(_ahead.x, _ahead.z).angle_to(Vector2(wish.x, wish.z))
	var nose := asin(clampf(wish.y, -1.0, 1.0)) - model.pitch
	return Vector2(turn * maxf(cos(model.pitch), 0.3), nose) * number(&"steer_gain") / model.turn_rate(model.speed)


func _go(next: StringName, why: String) -> void:
	var before := state
	state = next
	_since = 0.0
	if next == WAIT:
		_waited = 0.0
		_choose_height()
	if next == GAIN and before != DIVE or before == WAIT:
		# From here he gives your tail a fair try before he comes from in front. A dive broken off is part
		# of the try: against a player who keeps turning he would otherwise begin again for ever.
		_rested_at = _time
		_faced = 0.0
	state_changed.emit(before, next, why)


static func _flat(way: Vector3) -> Vector3:
	var level := Vector3(way.x, 0.0, way.z)
	return level.normalized() if level.length() > 0.001 else Vector3.FORWARD


static func _pitch_of(way: Vector3) -> float:
	return rad_to_deg(asin(clampf(way.y, -1.0, 1.0)))


static func _pitched(way: Vector3, degrees: float) -> Vector3:
	var angle := deg_to_rad(degrees)
	return _flat(way) * cos(angle) + Vector3.UP * sin(angle)


static func _turned(from: Vector3, to: Vector3, most: float) -> Vector3:
	var angle := from.angle_to(to)
	return to if angle <= most else from.slerp(to, most / angle)
