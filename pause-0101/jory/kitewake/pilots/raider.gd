class_name Raider
extends Rival
## The raiders nobody has a name for. {"pilot": "raider", "bird": "gannet"}. All fight as Rival does:
## - gannet: with less hull. He dives at your tail.
## - wren: little hull, three light bolts from near by.
## - heron: shoots circles. When his pennant goes up he has seen how you turn, and aims from about 200 m at where
##   that turn will take you. Whoever goes on evenly flies into it, whoever slips or turns another way does not.
## {"target": "ilka", "ignores_you": true}: after her metal in flight 20, with `fight.metal_raider_hull`. He never fights you
## and never shoots, he steals. APPROACH: the flight puts him ahead of her, on her course and a little to one side; he flies
## slower than she does and drops back to her. `steal_from` ahead of her his pennant and whistle go up as for an attack, he
## settles beside her as the partner of flight 21 does (Partner.steer), and `steal_time` times "Time to dodge" later (state
## WARN) he takes a share of her hull, see `robbed` in guarded.gd. One hit by the player before that (`fight.metal_drive_off`),
## and he has nothing. Either way he leaves for good: HOME, signal `flew_home`.
## Several of them take turns, see `_my_turn` in rival.gd.
## Numbers: group `raider` in rules/numbers.json, named after the bird, then pilots/habits.json, then `first_rival`.

signal flew_home()

const APPROACH := &"approach"
const HOME := &"home"

const PLACES := {
	"gannet": {&"hull": "gannet_hull"},
	"heron": {&"hull": "heron_hull", &"bolt_damage": "heron_damage", &"warning_time": "heron_warning", &"volley_size": "heron_volley",
			&"aim_follow": "heron_follow", &"eye": "heron_eye", &"cross": "heron_cross", &"no_choice": "heron_no_choice", &"nearest": "heron_nearest"},
	"wren": {&"hull": "wren_hull", &"bolt_damage": "wren_damage", &"volley_size": "wren_volley", &"warning_time": "wren_warning",
			&"attack_distance_max": "wren_distance", &"attack_distance_min": "wren_nearest"},
}

## What a thief has of his own.
const METAL := {&"hull": "fight.metal_raider_hull", &"warning_time": "raider.steal_time", &"steal_from": "raider.steal_from", &"steal_speed": "raider.steal_speed"}

var bird := "gannet"
var ignores_you := false

var _struck := 0
## 1: to her right, -1: to her left. Where the flight put him.
var _beside := 1.0


func _init() -> void:
	super()
	introduces_himself = false


func setup(entry: Dictionary) -> void:
	bird = str(entry.get("bird", bird))
	if not PLACES.has(bird):
		push_error("Raider: there is no bird called \"%s\"" % bird)
		bird = "gannet"
	ignores_you = bool(entry.get("ignores_you", false))
	if ignores_you and str(entry.get("target", "")).is_empty():
		push_error("Raider: \"ignores_you\" needs a \"target\"")
	_known.clear()
	super(entry)


func _places_of(key: StringName) -> Array[String]:
	if ignores_you and METAL.has(key):
		return [METAL[key]]
	var own: Dictionary = PLACES[bird]
	return ["raider." + own[key]] if own.has(key) else super(key)


func _choose(delta: float) -> Vector3:
	match state:
		APPROACH:
			if _beside == 0.0:
				_beside = -1.0 if _to.dot(target.basis.x) > 0.0 else 1.0
			if -_to.dot(_flat(_your_velocity)) <= number(&"steal_from"):
				_raise_pennant(false)
			return _ahead
		WARN when ignores_you:
			if _time - _warned_at >= warning_seconds():
				if target.get(&"pilot") is Guarded:
					(target.get(&"pilot") as Guarded).robbed()
				_fly_home("he has some of it")
			return _ahead
		HOME:
			_run(delta)
			return _pitched(-_flat(_to), number(&"climb_out_angle") if _speed > number(&"climb_speed") else 3.0)
	return super(delta)


func _ask(wish: Vector3, model: FlightModel) -> KiteInput:
	if state != APPROACH and not (ignores_you and state == WARN):
		return super(wish, model)
	var asked := Partner.steer(model, target.get(&"model"), _beside, false)
	if state == APPROACH:
		asked.spread = clampf((model.speed - number(&"steal_speed")) * 0.5, 0.0, 1.0)
	return asked


func _fly_home(why: String) -> void:
	_surprised = false
	_end_attack()
	_go(HOME, why)
	flew_home.emit()


func _count_while_busy(by: Node3D) -> void:
	if not ignores_you:
		super(by)
	elif state in [APPROACH, WARN] and Game.world != null and by == Game.world.player:
		_struck += 1
		if _struck >= int(Rules.num("fight.metal_drive_off")):
			_fly_home("driven off")


## Whoever is on his way home is not interested in anything any more.
func _check_interruptions() -> void:
	if state != HOME:
		super()


## The heron has no patience for your tail. In all else impatience works as it does for everybody.
func _impatient() -> bool:
	return bird == "heron" or super()


func _begin(kite: Node3D, model: FlightModel) -> void:
	super(kite, model)
	_forget_turn()
	_struck = 0
	if ignores_you:
		_beside = 0.0
		_go(APPROACH, "after her metal")


## Not while you cross his line of sight: there a turn only takes you towards him or away, and would be no answer.
## After a long time without an attack he takes what he gets.
func _may_attack() -> bool:
	return super() and (bird != "heron" or minf(_off_nose, _off_tail) < number(&"cross") \
			or _time - maxf(_warned_at, 0.0) > number(&"no_choice"))


func _front_least() -> float:
	return lerpf(number(&"nearest"), number(&"attack_distance_min"), _flying_away()) if bird == "heron" else super()


func _pass() -> Vector3:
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
