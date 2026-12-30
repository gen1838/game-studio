class_name Guarded
extends Patrol
## Somebody you look after, who notices nothing: Ilka with her pots in flight 20.
##
## She flies her path at `fight.guarded_speed`, with a hull of her own, `fight.guarded_hull`. A volley that hits her
## costs the same share of it, with one bolt or with all: she falls at number `fight.guarded_volleys`, never before.
## - `volley_hit(count)`: the first bolt of a volley has hit her. `volleys` counts them since her hull was last full.
## - `mend()`: her hull is full again, after each wave.
## {"path": [[x, y, z], ...], "loop": false, "speed": 22}. She has no lamp and looks nowhere.

signal volley_hit(count: int)

## For Kite: bolts cannot take her hull below this.
var hull_floor := 0.0
var volleys := 0
## She falls at this one.
var volleys_most := Rules.num("fight.guarded_volleys")

var _last_by: Node3D = null
var _last_at := -INF


func _init() -> void:
	super()
	lamp = false
	looking_now = false
	loop = false
	speed = Rules.num("fight.guarded_speed")
	Events.bolt_hit.connect(_on_bolt_hit)


## Asked by whoever shows her hull as a share.
func number(key: StringName) -> float:
	return Rules.num("fight.guarded_%s" % key)


func mend() -> void:
	volleys = 0
	hull_floor = 0.0
	_last_by = null
	_last_at = -INF
	if is_instance_valid(_kite):
		_kite.set(&"hull", number(&"hull"))
		if _kite.is_inside_tree():
			Events.hull_changed.emit(_kite, number(&"hull"))


func think(kite: Node3D, delta: float) -> KiteInput:
	var model: FlightModel = kite.get(&"model")
	if model != _model:
		_begin(kite, model)
		looking_now = false
		mend()
	_time += delta
	return _fly()


## Told before Kite takes the bolt. The first of a volley costs its whole share, the others stop at `hull_floor`.
func _on_bolt_hit(kite: Node3D, by: Node3D, damage: float, _position: Vector3) -> void:
	if _kite == null or kite != _kite:
		return
	if by != _last_by or _time - _last_at > _number(&"one_volley"):
		volleys += 1
		hull_floor = maxf(number(&"hull") * (1.0 - volleys / volleys_most), 0.0)
		# The bolt itself takes the last of it, and it alone can bring her down.
		var more := float(_kite.get(&"hull")) - hull_floor - damage
		if more > 0.0:
			_kite.call(&"lose_hull", more, "volley")
		volley_hit.emit(volleys)
	_last_by = by
	_last_at = _time


## A thief has torn something off: it counts as a volley.
func robbed() -> void:
	volleys += 1
	hull_floor = maxf(number(&"hull") * (1.0 - volleys / volleys_most), 0.0)
	var more := float(_kite.get(&"hull")) - hull_floor
	volley_hit.emit(volleys)
	if more > 0.0:
		_kite.call(&"lose_hull", more, "stolen")
