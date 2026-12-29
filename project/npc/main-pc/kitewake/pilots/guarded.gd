class_name Guarded
extends Patrol
## Somebody you look after, who notices nothing: Ilka with her pots in flight 20.
##
## She flies her path at `fight.guarded_speed`, with a hull of her own, `fight.guarded_hull`. One volley never costs
## her more than a third of it, so she falls at the third that hits in full, and never before.
## - `volley_hit(count)`: the first bolt of a volley has hit her. `volleys` counts them since her hull was last full.
## - `mend()`: her hull is full again, after each wave.
## {"path": [[x, y, z], ...], "loop": false, "speed": 22}. She has no lamp and looks nowhere.

signal volley_hit(count: int)

## For Kite: bolts cannot take her hull below this.
var hull_floor := 0.0
var volleys := 0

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
	hull_floor = number(&"hull") * 2.0 / 3.0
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


## Kite has taken this bolt already, down to `hull_floor` at most. Here the next volley gets its own third.
func _on_bolt_hit(kite: Node3D, by: Node3D, _damage: float, _position: Vector3) -> void:
	if _kite == null or kite != _kite:
		return
	if by != _last_by or _time - _last_at > _number(&"one_volley"):
		volleys += 1
		volley_hit.emit(volleys)
	_last_by = by
	_last_at = _time


## Between two volleys the floor moves down to the next third.
func _fly() -> KiteInput:
	if _time - _last_at > _number(&"one_volley"):
		var third := number(&"hull") / 3.0
		hull_floor = maxf(float(_kite.get(&"hull")) - third, 0.0)
	return super()
