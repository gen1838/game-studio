class_name SharedLoad
extends Node
## The great bell between two kites, in the world: `SharedLoad.take(player, barnaby)` when the line is hooked,
## `set_down()` when it is delivered. It makes both kites heavy, flies the partner, moves the camera so that both
## kites and the bell are seen, and knows where the bell hangs. What it says and shows is for the flight:
##
## - `line.strain` 0 to 1, and `strained(true)` from a half on: creaking, red. `slipped` once at 1: start again.
## - `gust(who, lift, seconds)`: SharedLine.YOU or PARTNER. It tells `gust_seen` two seconds before it blows.
## - `bell` is where the ring on top of the bell is, `lean` how far the bell hangs to the side, for whoever draws it.
##
## After a restart both kites are new: take it again. The rules are in SharedLine, the partner's hands in Partner.

signal gust_seen(who: int, lift: float)
signal strained(on: bool)
signal slipped()

var line := SharedLine.new()
var partner := Partner.new()
var bell := Vector3.ZERO
## Radians, along the flight (x) and to the right (y).
var lean := Vector2.ZERO

var _you: Kite = null
var _other: Kite = null
var _lean_speed := Vector2.ZERO
var _before := Vector3.ZERO
var _red := false
var _done := false


## `side` 1: he flies on your right.
static func take(you: Kite, other: Kite, side := 1.0) -> SharedLoad:
	var old := you.get_parent().get_node_or_null(^"SharedLoad")
	if old != null:
		# Taken again after a restart. Out of the tree at once, so that only one of them pulls.
		you.get_parent().remove_child(old)
		old.queue_free()
	var made := SharedLoad.new()
	made.name = "SharedLoad"
	# After the flight's own word, before the kites move.
	made.process_physics_priority = -40
	made._you = you
	made._other = other
	made.partner.you = you
	made.partner.side = side
	other.pilot = made.partner
	made._before = you.model.velocity
	made._hang()
	you.get_parent().add_child(made)
	made._show_both(true)
	return made


func set_down() -> void:
	if _done:
		return
	_done = true
	_show_both(false)
	if is_instance_valid(_you) and is_instance_valid(_other):
		line.let_go(_you.model, _other.model)
		_you.weight = FlightModel.NOTHING
		_other.weight = FlightModel.NOTHING
	queue_free()


func gust(who: int, lift: float, seconds: float) -> void:
	line.gust(who, lift, seconds, Feel.num("shared.gust_warning"))
	gust_seen.emit(who, lift)


func _physics_process(delta: float) -> void:
	if _done or not is_instance_valid(_you) or not is_instance_valid(_other):
		return
	_you.weight = FlightModel.HEAVY
	_other.weight = FlightModel.HEAVY
	var was := line.slipped()
	line.step(_you.model, _other.model, delta)
	partner.helpless = line.gust_on(SharedLine.PARTNER) != 0.0
	_hang()
	_swing(delta)
	var red := line.strain >= (0.35 if _red else 0.5)
	if red != _red:
		_red = red
		strained.emit(red)
	if line.slipped() and not was:
		slipped.emit()


func _hang() -> void:
	bell = (_you.model.position + _other.model.position) * 0.5 + Vector3.DOWN * Rules.num("carry.share_line")


## A weight on a string, pushed by every change of speed. Only for the eye.
func _swing(delta: float) -> void:
	var now := (_you.model.velocity + _other.model.velocity) * 0.5
	var push := (now - _before) / delta
	_before = now
	var ahead := Vector3(-sin(_you.model.yaw), 0.0, -cos(_you.model.yaw))
	var right := Vector3(cos(_you.model.yaw), 0.0, -sin(_you.model.yaw))
	var quick := Feel.num("shared.swing") * TAU / 10.0
	var rest := -Vector2(push.dot(ahead), push.dot(right)) / Rules.num("flight.gravity_along_path")
	_lean_speed += ((rest.limit_length(0.5) - lean) * quick * quick - _lean_speed * quick * 0.5) * delta
	lean += _lean_speed * delta


func _show_both(on: bool) -> void:
	var view := Game.world.camera as ChaseCamera if Game.world != null else null
	if view != null and view.target == _you:
		view.beside = partner.side if on else 0.0


func _exit_tree() -> void:
	_show_both(false)
