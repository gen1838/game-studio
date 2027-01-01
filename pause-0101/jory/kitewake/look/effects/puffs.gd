class_name PuffLook
extends SeedsLook
## Warm air that comes in puffs, flight 19. The same gold seeds and strokes as steady warm air, but they breathe: between two
## puffs small seeds hang in a faint veil and hardly climb, so you see where it will be. WARNS seconds before a puff the
## column begins to fill from below, and it is full when the air begins to lift. While it lifts, everything is there.
##
##   add_child(PuffLook.puffing(foot, radius, height, map.puff(id), count))
##
## `clock` is asked for all of it (flight/puff.gd): strength(time), lift(time), until_next(time). So the picture is what the
## kite feels, also after another beat. One draw call.

## A player needs about a second to get to the right place; this leaves a little more.
const WARNS := 1.4
## Metres a second between two puffs.
const IDLE := 0.8
## Seconds it stays full until the lift itself has come.
const HOLDS := 0.4

var clock: RefCounted = null

var _climbed := 0.0
var _last := -1.0
var _next := 0.0
var _began := -INF


static func puffing(foot: Vector3, radius: float, height: float, puff: RefCounted, count: int) -> PuffLook:
	var made := PuffLook.new()
	made.clock = puff
	made._column(foot, radius, height, 0.0, count)
	(made.material_override as ShaderMaterial).set_shader_parameter(&"puffs", true)
	made.show_at(0.0)
	return made


func _process(_delta: float) -> void:
	if clock != null:
		show_at(Game.seconds())


func show_at(time: float) -> void:
	var paint := material_override as ShaderMaterial
	var strength: float = clock.call(&"strength", time)
	var next: float = clock.call(&"until_next", time)
	if time < _last:
		_began = -INF
	elif _last >= 0.0:
		_climbed += (time - _last) * (IDLE + float(clock.call(&"lift", time)))
		# A puff began only if the wait for it has really run out: not when the first call comes late, nor at another beat.
		if next > _next and time - _last >= _next - 0.01:
			_began = _last + _next
	_last = time
	_next = next
	var front := 1.0 - next / WARNS if next < WARNS else -1.0
	if time >= _began and time - _began < HOLDS:
		front = 1.1
	paint.set_shader_parameter(&"blow", strength)
	paint.set_shader_parameter(&"front", front)
	paint.set_shader_parameter(&"climbed", _climbed)
