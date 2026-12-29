class_name Raider
extends Rival
## The raiders nobody has a name for. {"pilot": "raider", "bird": "gannet"}. All fight as Rival does:
## - gannet: with less hull. He dives at your tail.
## - wren: little hull, three light bolts from near by.
## - heron: shoots circles. When his pennant goes up he has seen how you turn, and aims from about 200 m at where
##   that turn will take you. Whoever goes on evenly flies into it, whoever slips or turns another way does not.
## {"target": "ilka", "ignores_you": true}: after her metal in flight 20, with `fight.metal_raider_hull`. He never fights you,
## also when she is gone, and is open to you while he attacks her. One hit from his dive until he has passed her
## (`fight.metal_drive_off`), and he flies home for good: state HOME, signal `flew_home`. A wave is over when all are HOME or FALL.
## {"from_ahead": true} besides: he comes once, straight at her from in front and below, at `ahead_speed`, whistles at
## `attack_distance_max`, shoots, passes `ahead_below` under her and is gone. One hit before his first bolt and he never shoots.
## Several of them take turns, see `_my_turn` in rival.gd.
## Numbers: group `raider` in rules/numbers.json, named after the bird, then pilots/habits.json, then `first_rival`.

signal flew_home()

const HOME := &"home"

const PLACES := {
	"gannet": {&"hull": "gannet_hull"},
	"heron": {&"hull": "heron_hull", &"bolt_damage": "heron_damage", &"warning_time": "heron_warning", &"volley_size": "heron_volley",
			&"aim_follow": "heron_follow", &"eye": "heron_eye", &"cross": "heron_cross", &"no_choice": "heron_no_choice", &"nearest": "heron_nearest"},
	"wren": {&"hull": "wren_hull", &"bolt_damage": "wren_damage", &"volley_size": "wren_volley", &"warning_time": "wren_warning",
			&"attack_distance_max": "wren_distance", &"attack_distance_min": "wren_nearest"},
}

## After metal he whistles earlier and from further away, or nobody could come between.
const METAL := {&"hull": "fight.metal_raider_hull", &"warning_time": "raider.metal_warning", &"attack_distance_max": "raider.metal_from", &"metal_pause": "raider.metal_pause", &"metal_gains": "raider.metal_gains"}

var bird := "gannet"
var ignores_you := false
var from_ahead := false

var _struck := 0


func _init() -> void:
	super()
	introduces_himself = false


func setup(entry: Dictionary) -> void:
	bird = str(entry.get("bird", bird))
	if not PLACES.has(bird):
		push_error("Raider: there is no bird called \"%s\"" % bird)
		bird = "gannet"
	ignores_you = bool(entry.get("ignores_you", false))
	from_ahead = ignores_you and bool(entry.get("from_ahead", false))
	if ignores_you and str(entry.get("target", "")).is_empty():
		push_error("Raider: \"ignores_you\" needs a \"target\"")
	_known.clear()
	super(entry)


func _places_of(key: StringName) -> Array[String]:
	if ignores_you and METAL.has(key):
		return [METAL[key]]
	var own: Dictionary = PLACES[bird]
	return ["raider." + own[key]] if own.has(key) else super(key)


## Whoever gives himself longer to dodge has as much longer here, and the raider shoots from no nearer.
func number(key: StringName) -> float:
	var value := super(key)
	if ignores_you and key == &"attack_distance_max":
		value += maxf(warning_seconds() - super(&"warning_time"), 0.0) * super(&"metal_gains")
		# He dives from further away than he whistles.
		if not from_ahead:
			value = minf(value, super(&"dive_from") - 20.0)
	return value


func _count_while_busy(by: Node3D) -> void:
	if not ignores_you:
		super(by)
		return
	if state not in ([FRONT, WARN] if from_ahead else [DIVE, WARN, VOLLEY, PASS]) or Game.world == null or by != Game.world.player:
		return
	_struck += 1
	if _struck >= int(Rules.num("fight.metal_drive_off")):
		_fly_home("driven off for good")


func _fly_home(why: String) -> void:
	_busy = false
	_surprised = false
	_end_attack()
	_go(HOME, why)
	flew_home.emit()


## Under the place where he meets her, no faster and no slower than `ahead_speed`.
func _under_her() -> Vector3:
	_model.speed = move_toward(_model.speed, number(&"ahead_speed"), number(&"run_pull") / Engine.physics_ticks_per_second)
	var meets := _distance / (_speed + _your_velocity.length())
	return (_you + _your_velocity * meets + Vector3.DOWN * number(&"ahead_below") - _at).normalized()


func _front() -> Vector3:
	if not from_ahead:
		return super()
	if _distance <= number(&"attack_distance_max") and _may_attack():
		_raise_pennant(true)
	return _under_her()


func _warn() -> Vector3:
	var wish := super()
	return _under_her() if from_ahead else wish


func _volley(delta: float) -> Vector3:
	var wish := super(delta)
	return _under_her() if from_ahead else wish


func _choose(delta: float) -> Vector3:
	if from_ahead and state == LEAVE:
		_fly_home("he comes only once")
	if state != HOME:
		return super(delta)
	_run(delta)
	return _pitched(-_flat(_to), number(&"climb_out_angle") if _speed > number(&"climb_speed") else 3.0)


## One attack on her, then a pause for all of them: time to come back to her.
func _my_turn() -> bool:
	if from_ahead:
		return not _company().any(func(other: Rival) -> bool: return other != self and other.target == target and other.state in ATTACKING)
	if ignores_you:
		for other: Rival in _company():
			if other.target == target and other.state != FALL and other.rested() < number(&"metal_pause"):
				return false
	return super()


## The heron has no patience for your tail. In all else impatience works as it does for everybody.
func _impatient() -> bool:
	return bird == "heron" or super()


func _begin(kite: Node3D, model: FlightModel) -> void:
	super(kite, model)
	_struck = 0
	_forget_turn()
	if from_ahead:
		_drawing_off = false
		_go(FRONT, "from ahead of her")


## Not while you cross his line of sight: there a turn only takes you towards him or away, and would be no answer.
## After a long time without an attack he takes what he gets.
func _may_attack() -> bool:
	return super() and (bird != "heron" or minf(_off_nose, _off_tail) < number(&"cross") \
			or _time - maxf(_warned_at, 0.0) > number(&"no_choice"))


func _front_least() -> float:
	return lerpf(number(&"nearest"), number(&"attack_distance_min"), _flying_away()) if bird == "heron" else super()


func _pass() -> Vector3:
	if from_ahead:
		super()
		return _pitched(_ahead, 0.0)
	if bird == "heron" and not head_on:
		_run(1.0 / Engine.physics_ticks_per_second)
	return super()


## How you turn is fixed with the pennant.
func _look(delta: float) -> void:
	super(delta)
	if bird == "heron" and state not in ATTACKING:
		_watch_turn(delta)


## Along the circle you are flying, as long as the bolt needs.
func _lead() -> Vector3:
	return (_meet_round() - _at).normalized() if bird == "heron" else super()
