class_name BoltsLook
extends Node3D
## All bolts in the air, in one draw call. Bolts fly straight, so a start, a speed and a clock are enough.
## The rule counts a hit some metres beside a kite too. So that this never looks like a miss, the drawn bolt bends in
## its last stretch and is on the cloth when the hit is told. Only the drawing bends: whom it hits and when is asked
## from the kite that shot it (`bolt_marks`, `bolt_reach`). A bolt that will miss flies straight past.

const SHADER := preload("res://look/effects/bolt.gdshader")
const MOST := 96
## Seconds before a hit in which the drawn bolt bends.
const BEND := 0.18

## {"at": start, "speed": velocity, "age", "hostile", "by", "life", "aside": how far it is drawn from its true way,
## "last": where it was drawn last}
var _flying: Array[Dictionary] = []
var _many: MultiMesh
var _shown: MultiMeshInstance3D


func _ready() -> void:
	var paint := EffectShapes.paint(SHADER)
	paint.render_priority = 2 # after the ink of kites, which would shine through
	var shown := EffectShapes.crowd(EffectShapes.card(), MOST, paint, RandomNumberGenerator.new())
	shown.custom_aabb = AABB(Vector3.ONE * -9000.0, Vector3.ONE * 18000.0)
	_many = shown.multimesh
	_many.visible_instance_count = 0
	shown.visible = false
	_shown = shown
	add_child(shown)


func fire(at: Vector3, velocity: Vector3, hostile: bool, by: Object = null, life: float = 1.9) -> void:
	if _flying.size() >= MOST:
		_flying.pop_front()
	_flying.append({"at": at, "speed": velocity, "age": 0.0, "hostile": hostile, "by": by, "life": life, "aside": Vector3.ZERO, "last": at})


## The nearest bolt to a hit stops. Returns where on the cloth of `kite` it is to be shown.
func stop(at: Vector3, by: Object = null, kite: Node3D = null) -> Vector3:
	var best := -1
	var nearest := 15.0
	for i in _flying.size():
		var away := _true_place(_flying[i]).distance_to(at)
		if away < nearest and (by == null or _flying[i]["by"] == by):
			nearest = away
			best = i
	if best < 0:
		return at
	var bolt := _flying[best]
	_flying.remove_at(best)
	return at if not is_instance_valid(kite) else _on_cloth(kite, _passing(bolt, kite), at)


func clear() -> void:
	_flying.clear()


func _process(delta: float) -> void:
	for i in range(_flying.size() - 1, -1, -1):
		_flying[i]["age"] += delta
		if _flying[i]["age"] > _flying[i]["life"]:
			_flying.remove_at(i)
	var marks := {}
	_many.visible_instance_count = _flying.size()
	_shown.visible = not _flying.is_empty()
	for i in _flying.size():
		var bolt := _flying[i]
		bolt["aside"] = _bend(bolt, marks, delta)
		var place := _true_place(bolt) + (bolt["aside"] as Vector3)
		var way: Vector3 = place - (bolt["last"] as Vector3)
		if way.length() < 0.05 or way.dot(bolt["speed"]) <= 0.0:
			way = bolt["speed"]
		bolt["last"] = place
		var up := Vector3.UP if absf(way.normalized().y) < 0.98 else Vector3.RIGHT
		_many.set_instance_transform(i, Transform3D(Basis.looking_at(way, up), place))
		var left := float(bolt["life"]) - float(bolt["age"])
		_many.set_instance_custom_data(i, Color(1.0 if bolt["hostile"] else 0.0, clampf(left / 0.25, 0.0, 1.0) * clampf(float(bolt["age"]) / 0.03, 0.3, 1.0), 0, 0))


func _true_place(bolt: Dictionary) -> Vector3:
	return (bolt["at"] as Vector3) + (bolt["speed"] as Vector3) * float(bolt["age"])


## How far beside its true way the bolt is drawn now. `marks`: whom each shooter can hit, asked once a frame.
func _bend(bolt: Dictionary, marks: Dictionary, delta: float) -> Vector3:
	var by: Variant = bolt["by"]
	var straight: Vector3 = (bolt["aside"] as Vector3) * exp(-delta * 25.0)
	if not is_instance_valid(by) or not (by as Object).has_method(&"bolt_marks"):
		return straight
	if not marks.has(by):
		marks[by] = [by.call(&"bolt_marks"), float(by.call(&"bolt_reach"))]
	var here := _true_place(bolt)
	var soonest := minf(BEND, float(bolt["life"]) - float(bolt["age"]))
	var struck: Node3D = null
	for mark: Node3D in marks[by][0]:
		var wait := _until(here - mark.position, (bolt["speed"] as Vector3) - _speed_of(mark), marks[by][1])
		if wait < soonest:
			soonest = wait
			struck = mark
	if struck == null:
		return straight
	var way := (bolt["speed"] as Vector3).normalized()
	var off := _on_cloth(struck, _passing(bolt, struck), struck.position) - here
	# Sideways it bends softly. Along its way it goes a little faster all the time, or it would seem to brake.
	var along := off.dot(way)
	var from := along + ((bolt["speed"] as Vector3) - _speed_of(struck)).length() * (BEND - soonest)
	return (off - way * along) * smoothstep(0.0, 1.0, 1.0 - soonest / BEND) + way * (along - from * soonest / BEND)


## Seconds until something at `from`, seen from a kite, comes nearer to it than `reach`. INF: never.
static func _until(from: Vector3, speed: Vector3, reach: float) -> float:
	var ahead := -from.dot(speed)
	var fast := speed.length_squared()
	if from.length() < reach:
		return 0.0
	var root := ahead * ahead - fast * (from.length_squared() - reach * reach)
	return INF if ahead <= 0.0 or root <= 0.0 else (ahead - sqrt(root)) / fast


## Where the bolt passes the kite, seen from it.
static func _passing(bolt: Dictionary, kite: Node3D) -> Vector3:
	var from := (bolt["at"] as Vector3) + (bolt["speed"] as Vector3) * float(bolt["age"]) - kite.position
	var speed := (bolt["speed"] as Vector3) - _speed_of(kite)
	return from - speed * (from.dot(speed) / maxf(speed.length_squared(), 1.0))


static func _speed_of(kite: Node3D) -> Vector3:
	var speed: Variant = kite.get(&"velocity")
	return speed if speed is Vector3 else Vector3.ZERO


## The place between the wing tips that lies nearest to where the bolt passes, never the very tip.
static func _on_cloth(kite: Node3D, passing: Vector3, otherwise: Vector3) -> Vector3:
	var look := kite.get_node_or_null(^"Look")
	if look == null or not kite.is_inside_tree() or not look.has_method(&"tip_points"):
		return otherwise
	var tips: Array[Vector3] = look.call(&"tip_points")
	var span := tips[1] - tips[0]
	var middle := (tips[0] + tips[1]) * 0.5
	var part := clampf(passing.dot(span) / maxf(span.length_squared(), 0.01), -0.38, 0.38)
	# Kites are drawn a little behind their true place, between two ticks.
	middle += kite.get_global_transform_interpolated().origin - kite.global_position
	# The wings are higher towards the middle than at the tips.
	return middle + span * part + kite.global_basis.y * span.length() * 0.06 * (1.0 - absf(part) * 2.0)
