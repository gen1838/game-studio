class_name MarksLook
extends Node3D
## Short-lived marks in ink, all in one draw call and none while the air is empty: the star and the scraps of a hit,
## the strokes round a rival who is open, what a falling kite loses, dust on a deck, a splash in the cloud sea.
## Timing sheets: project/effects/marks.md.

const SHADER := preload("res://look/effects/marks.gdshader")
const MOST := 160
enum { STAR, SCRAP, PUFF, OPEN }

const STAR_PAINT := Color("ffd976")
const CLOTH_A := Color("f2e0bd")
const CLOTH_B := Color("c26640")
const DUST := Color("e6d8bd")
const CLOUD := Color("f4f3ee")
## Seconds until the strokes stand round him, and until they are gone.
const CLOSE_IN := 0.16
const LET_GO := 0.12
const FALL_FOR := 9.0
## Seconds between two scraps of a falling kite.
const LOSES := 0.2

static var _shared: ShaderMaterial = null


class Mark:
	var kind := STAR
	var at := Vector3.ZERO
	var speed := Vector3.ZERO
	## How fast it loses its speed, and how fast it sinks in the end.
	var drag := 0.0
	var sinks := 0.0
	var size := 1.0
	var age := 0.0
	var lasts := 1.0
	var own := 0.0
	var turn := 0.0
	var spin := 0.0
	var paint := Color.WHITE


var _marks: Array[Mark] = []
## Rival: {"age", "gone": seconds since it ended, or -1}
var _open: Dictionary = {}
## Kite: {"age", "wait", "sea": already splashed}
var _falling: Dictionary = {}
var _many: MultiMesh
var _shown: MultiMeshInstance3D
var _chance := RandomNumberGenerator.new()
var _calm := false


func _ready() -> void:
	if _shared == null:
		_shared = EffectShapes.paint(SHADER)
	_many = MultiMesh.new()
	_many.transform_format = MultiMesh.TRANSFORM_3D
	_many.use_custom_data = true
	_many.use_colors = true
	_many.mesh = EffectShapes.card()
	_many.instance_count = MOST
	_shown = MultiMeshInstance3D.new()
	_shown.multimesh = _many
	_shown.material_override = _shared
	_shown.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_shown.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_shown.custom_aabb = AABB(Vector3.ONE * -9000.0, Vector3.ONE * 18000.0)
	_shown.visible = false
	add_child(_shown)
	_chance.seed = 21


func be_calm(calm: bool) -> void:
	_calm = calm


func clear() -> void:
	_marks.clear()
	_open.clear()
	_falling.clear()


## A bolt hits. `carried`: velocity of the kite that was hit. `strong`: he was open, or it was the last one.
func burst(at: Vector3, carried: Vector3, cloth_a := CLOTH_A, cloth_b := CLOTH_B, strong := false) -> void:
	var star := _add(STAR, at, 0.22 if strong else 0.17, 2.3 if strong else 1.7, STAR_PAINT)
	star.speed = carried
	for i in (5 if _calm else 9) + (4 if strong else 0):
		var scrap := _scrap(at, carried, cloth_a if i % 3 else cloth_b)
		scrap.speed += _way() * _chance.randf_range(5.0, 13.0)


## Somebody is open to hits until `close`.
func open(kite: Node3D) -> void:
	_open[kite] = {"age": 0.0, "gone": -1.0}


func close(kite: Node3D) -> void:
	if _open.has(kite) and _open[kite]["gone"] < 0.0:
		_open[kite]["gone"] = 0.0


## A kite falls: one strong hit, then it loses scraps that hang above it like a trail, until the cloud takes it.
func fall(kite: Node3D, sea: float) -> void:
	close(kite)
	var speed := _speed_of(kite)
	if kite.global_position.y > sea:
		burst(kite.global_position, speed, CLOTH_A, CLOTH_B, true)
	_falling[kite] = {"age": 0.0, "wait": LOSES, "sea": sea}


## Wind off the wings on a deck. `strength` 0..1.
func dust(foot: Vector3, along: Vector3, strength: float) -> void:
	var flat := Vector3(along.x, 0.0, along.z).normalized()
	var side := flat.cross(Vector3.UP)
	for i in 3 if _calm else 6:
		var way := (side * (1.0 if i % 2 else -1.0) + flat * _chance.randf_range(-0.7, 0.3)).normalized()
		var puff := _add(PUFF, foot + way * (1.4 + 0.5 * i * strength), _chance.randf_range(0.5, 0.75) + 0.2 * strength, _chance.randf_range(0.7, 1.0) * lerpf(0.7, 1.5, strength), DUST)
		puff.speed = Vector3.ZERO if _calm else way * lerpf(3.0, 8.0, strength) + flat * 2.0 + Vector3.UP * 0.8
		puff.drag = 4.0


## Something drops into the cloud sea: a crown of cloud that opens outward.
func splash(at: Vector3) -> void:
	for i in 4 if _calm else 9:
		var way := Vector3.RIGHT.rotated(Vector3.UP, TAU * i / 9.0 + _chance.randf_range(-0.2, 0.2))
		var puff := _add(PUFF, at + way * 2.5, _chance.randf_range(1.0, 1.5), _chance.randf_range(2.6, 4.2), CLOUD)
		puff.speed = Vector3.ZERO if _calm else way * 9.0 + Vector3.UP * _chance.randf_range(5.0, 9.0)
		puff.drag = 2.4
		puff.sinks = 3.0


func _add(kind: int, at: Vector3, lasts: float, size: float, paint: Color) -> Mark:
	if _marks.size() >= MOST - 8:
		_marks.pop_front()
	var mark := Mark.new()
	mark.kind = kind
	mark.at = at
	mark.lasts = lasts
	mark.size = size
	mark.paint = paint
	mark.own = _chance.randf()
	_marks.append(mark)
	return mark


func _scrap(at: Vector3, carried: Vector3, paint: Color) -> Mark:
	var scrap := _add(SCRAP, at, _chance.randf_range(1.2, 1.9), _chance.randf_range(0.3, 0.62), paint)
	scrap.speed = carried
	scrap.drag = 2.6
	scrap.sinks = 2.4
	scrap.turn = _chance.randf() * TAU
	scrap.spin = 0.0 if _calm else _chance.randf_range(-3.0, 3.0)
	return scrap


func _way() -> Vector3:
	return (Vector3(_chance.randfn(), _chance.randfn() + 0.4, _chance.randfn()) + Vector3(0.0, 0.001, 0.0)).normalized()


func _speed_of(kite: Node3D) -> Vector3:
	var speed: Variant = kite.get(&"velocity")
	return speed if speed is Vector3 else Vector3.ZERO


func _process(delta: float) -> void:
	_fall_on(delta)
	var count := 0
	for i in range(_marks.size() - 1, -1, -1):
		var mark := _marks[i]
		mark.age += delta
		if mark.age >= mark.lasts:
			_marks.remove_at(i)
			continue
		mark.speed *= exp(-mark.drag * delta)
		mark.at += (mark.speed + Vector3.DOWN * mark.sinks * minf(mark.age, 1.0)) * delta
		mark.turn += mark.spin * delta
		var life := mark.age / mark.lasts
		var size := mark.size
		if mark.kind == STAR and not _calm:
			size *= lerpf(0.55, 1.0, minf(mark.age / 0.05, 1.0))
		_put(count, mark.kind, mark.at, size, mark.own, life, mark.turn, mark.paint)
		count += 1
	var camera := get_viewport().get_camera_3d()
	for kite: Variant in _open.keys():
		if not is_instance_valid(kite) or not (kite as Node3D).is_inside_tree() or _open[kite]["gone"] > LET_GO:
			_open.erase(kite)
			continue
		var run: Dictionary = _open[kite]
		# Most rivals open behind you: the strokes close in when he first comes into view.
		if run["age"] > 0.0 or (camera != null and camera.is_position_in_frustum((kite as Node3D).global_position)):
			run["age"] += delta
		var there := minf(float(run["age"]) / CLOSE_IN, 1.0)
		if run["gone"] >= 0.0:
			run["gone"] += delta
			there = 1.0 - float(run["gone"]) / LET_GO
		elif there >= 1.0 and not _calm:
			# In and out, two and a half times a second, as if they pointed: "now, now".
			there = 1.0 - 0.17 * (0.5 - 0.5 * cos((float(run["age"]) - CLOSE_IN) * TAU * 2.5))
		if count < MOST:
			_put(count, OPEN, (kite as Node3D).get_global_transform_interpolated().origin, 12.5, 0.0, clampf(there, 0.0, 1.0), 0.0, Color.WHITE)
			count += 1
	_many.visible_instance_count = count
	_shown.visible = count > 0


func _put(number: int, kind: int, at: Vector3, size: float, own: float, life: float, turn: float, paint: Color) -> void:
	_many.set_instance_transform(number, Transform3D(Basis.from_scale(Vector3.ONE * size), at))
	_many.set_instance_custom_data(number, Color(kind, own, life, turn))
	_many.set_instance_color(number, paint)


func _fall_on(delta: float) -> void:
	for kite: Variant in _falling.keys():
		var run: Dictionary = _falling[kite]
		run["age"] += delta
		run["wait"] -= delta
		if not is_instance_valid(kite) or not (kite as Node3D).is_inside_tree() or run["age"] > FALL_FOR:
			_falling.erase(kite)
			continue
		var at := (kite as Node3D).get_global_transform_interpolated()
		if at.origin.y <= float(run["sea"]):
			splash(Vector3(at.origin.x, run["sea"], at.origin.z))
			_falling.erase(kite)
			continue
		if run["wait"] <= 0.0:
			run["wait"] = LOSES * (2.5 if _calm else 1.0)
			var scrap := _scrap(at.origin + at.basis.x * _chance.randf_range(-3.5, 3.5), _speed_of(kite) * 0.3, CLOTH_A if _chance.randf() > 0.35 else CLOTH_B)
			scrap.lasts = 2.6
			scrap.size *= 1.35
			scrap.sinks = 0.8
