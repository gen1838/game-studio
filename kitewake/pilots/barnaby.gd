class_name Barnaby
extends Rival
## Barnaby Shrug. The same fight as Rival, with four habits of his own:
## - He begins his dive out of the sun, when the sun is anywhere behind you. Fly towards it and he cannot.
## - He passes below you and then flies a victory roll, hit or miss: open for `mistake_time`.
## - He never enters cloud. He brakes and goes round, and will not attack into one.
## - Below half his hull he stops showing off: no sun, no roll, low dives with hardly a pause.
## Numbers: group `barnaby`, and whatever is missing there from `first_rival`.

signal rolled()

## Towards the sun. Taken from the sky's light unless a check sets it.
var sun := Vector3.ZERO
## For looks: his kite should turn once round itself while this goes from 0 to 1.
var roll := 0.0


func _init() -> void:
	super()
	_group = &"barnaby"


func number(key: StringName) -> float:
	if key == &"again_after" and _is_low():
		return super(&"half_hull_gap")
	return super(key)


## True while you would have to look into the sun to see him.
func in_sun() -> bool:
	return sun != Vector3.ZERO and rad_to_deg(sun.angle_to(-_to)) < Rules.num("later.sun_angle")


func _is_low() -> bool:
	return _kite != null and float(_kite.get(&"hull")) < super.number(&"hull") * 0.5


func _begin(kite: Node3D, model: FlightModel) -> void:
	super(kite, model)
	roll = 0.0
	if sun == Vector3.ZERO and Game.world != null and Game.world.sky != null:
		for light: Node in Game.world.sky.find_children("*", "DirectionalLight3D", true, false):
			sun = (light as DirectionalLight3D).global_basis.z.normalized()


func _place_behind() -> Vector3:
	var tail := -_flat(_your_nose)
	var back := number(&"behind_back")
	if _is_low():
		return _you + tail * back + Vector3.UP * number(&"low_above")
	if sun == Vector3.ZERO or sun.y <= 0.0:
		return super()
	# As near to the sun as an attack from your tail allows: height counts as an angle too. A steep way up
	# brings him closer, because he goes no higher than `above`.
	var way := _turned(tail, sun, deg_to_rad(number(&"attack_side") - 6.0))
	var far := clampf(number(&"above") / maxf(way.y, 0.1), number(&"attack_distance_max") + 10.0, back)
	var off := way * far
	off.y = maxf(off.y, number(&"low_above"))
	return _you + off


## He waits for the sun, but not for long, and only when he can get there at all.
func _likes_the_place() -> bool:
	return _is_low() or in_sun() or _since > number(&"sun_patience") \
			or rad_to_deg(sun.angle_to(_place_behind() - _you)) > Rules.num("later.sun_angle")


func _pass() -> Vector3:
	var wish := super()
	if state == LEAVE and not _is_low():
		roll = 0.001
		rolled.emit()
		_open_up(number(&"opening_max"))
	return wish


func _leave(delta: float) -> Vector3:
	var wish := super(delta)
	if roll <= 0.0 or state != LEAVE:
		roll = 0.0
		return wish
	roll = _since / number(&"mistake_time")
	if roll >= 1.0:
		roll = 0.0
		if _judged and not _clean:
			_close()
	return _pitched(_ahead, number(&"roll_climb"))


func _open_anyway() -> bool:
	return super() or roll > 0.0


func _may_attack() -> bool:
	return super() and _is_free(_ahead) and _is_free(_to / _distance)


func _is_free(way: Vector3) -> bool:
	if not super(way):
		return false
	var far := _speed * number(&"cloud_look_ahead")
	for part: float in [0.25, 0.5, 0.75, 1.0]:
		if Air.sample(_at + way * far * part).cloud > 0.1:
			return false
	return true


func _round_obstacles(wish: Vector3) -> Vector3:
	var way := super(wish)
	if avoiding and _speed > number(&"climb_speed"):
		_spread = maxf(_spread, 0.5)
	return way
