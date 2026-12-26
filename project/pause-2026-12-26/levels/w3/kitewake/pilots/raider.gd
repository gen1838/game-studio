class_name Raider
extends Rival
## The raiders nobody has a name for. {"pilot": "raider", "bird": "gannet"}. All fight as Rival does:
## - gannet: with less hull. He dives at your tail.
## - wren: little hull, three light bolts from near by.
## - heron: shoots circles. When his pennant goes up he has seen how you turn, and aims from about 200 m at where
##   that turn will take you. Whoever goes on evenly flies into it, whoever slips or turns another way does not.
## Several of them take turns, see `_my_turn` in rival.gd.
## Numbers: group `raider` in rules/numbers.json, named after the bird, then pilots/habits.json, then `first_rival`.

const PLACES := {
	"gannet": {&"hull": "gannet_hull"},
	"heron": {&"hull": "heron_hull", &"bolt_damage": "heron_damage", &"warning_time": "heron_warning", &"volley_size": "heron_volley",
			&"aim_follow": "heron_follow", &"eye": "heron_eye", &"cross": "heron_cross", &"no_choice": "heron_no_choice", &"nearest": "heron_nearest"},
	"wren": {&"hull": "wren_hull", &"bolt_damage": "wren_damage", &"volley_size": "wren_volley", &"warning_time": "wren_warning",
			&"attack_distance_max": "wren_distance", &"attack_distance_min": "wren_nearest"},
}

var bird := "gannet"


func _init() -> void:
	super()
	introduces_himself = false


func setup(entry: Dictionary) -> void:
	bird = str(entry.get("bird", bird))
	if not PLACES.has(bird):
		push_error("Raider: there is no bird called \"%s\"" % bird)
		bird = "gannet"
	_known.clear()
	super(entry)


func _places_of(key: StringName) -> Array[String]:
	var own: Dictionary = PLACES[bird]
	return ["raider." + own[key]] if own.has(key) else super(key)


## The heron has no patience for your tail. In all else impatience works as it does for everybody.
func _impatient() -> bool:
	return bird == "heron" or super()


func _begin(kite: Node3D, model: FlightModel) -> void:
	super(kite, model)
	_forget_turn()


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
