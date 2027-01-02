class_name SkyCloud
extends RefCounted
## Heaped clouds from a few finished shapes in sky/baked/. `bank` fills the egg that a flight's file calls a
## cloud, so that what the player sees and what LaneMap.amount() answers agree.

const FILE := "res://sky/baked/cloud_%d.res"
## The same shapes with a third of the triangles, for more than FAR metres away.
const FILE_FAR := "res://sky/baked/cloud_%d_far.res"
## And with a tenth, for the small picture in the mirror.
const FILE_MIRROR := "res://sky/baked/cloud_%d_mirror.res"
const FAR := 500.0
## A bank this many times longer than it is wide is slim: see _slim_bank.
const SLIM := 4.0
const BODY := "res://sky/shaders/cloud_body.gdshader"
## The mesh of the body against its egg, as in its shader.
const WIDER := 1.06
## Seed, width, height, lumps. The last is small and flat: it hangs above warm air.
const SHAPES := [[1, 240, 70, 13], [2, 300, 80, 13], [3, 260, 76, 13], [5, 90, 26, 11]]


static func make(shape: int, cells := 72.0) -> ArrayMesh:
	var wide: float = SHAPES[shape][1]
	var high: float = SHAPES[shape][2]
	var chance := RandomNumberGenerator.new()
	chance.seed = SHAPES[shape][0]
	var lumps := []
	for i in int(SHAPES[shape][3]):
		var along := chance.randf_range(-1.0, 1.0)
		var full := 1.0 - along * along
		var at := Vector3(along * wide * 0.42, chance.randf_range(0.0, 0.62) * high * full, chance.randf_range(-0.16, 0.16) * wide)
		var size := chance.randf_range(0.10, 0.19) * wide * (0.45 + 0.6 * full)
		lumps.append([at, size])
		for j in 9: # small lumps riding on the big one
			var way := Vector3(chance.randf_range(-1.0, 1.0), chance.randf_range(-0.1, 1.0), chance.randf_range(-1.0, 1.0)).normalized()
			lumps.append([at + way * size * 0.85, size * chance.randf_range(0.28, 0.5)])
	var far_from := func(p: Vector3) -> float:
		var d := 1e9
		for lump: Array in lumps:
			var e: float = p.distance_to(lump[0]) - lump[1]
			d = RockShape.smin(d, e, wide * 0.014) if e < d + wide * 0.02 else d
		# Flat below, as cloud is where rising air turns to mist, but in soft bellies and not with one cut.
		var belly := absf(RockShape.n1.get_noise_2d(p.x * 22.0 / wide * 10.0, p.z * 22.0 / wide * 10.0 + 300.0))
		d = RockShape.smax(d, -high * (0.06 + 0.4 * belly) - p.y, wide * 0.035)
		return d - (1.0 - absf(RockShape.n1.get_noise_3dv(p * (90.0 / wide))) * 2.6) * wide * 0.008
	return RockMesher.new().build(far_from, func(_p: Vector3, _n: Vector3) -> Vector3: return Vector3(0.0, 0.0, 1.0),
			Vector3(-wide * 0.78, -high * 0.35, -wide * 0.5), Vector3(wide * 0.78, high * 1.4, wide * 0.5), wide / cells, 1.2, wide / 40.0)


## `always_far`: nobody ever comes near this one. `own`: the air it belongs to, which can fade by itself.
static func put(to: Node3D, shape: int, at: Transform3D, always_far := false, own := "") -> void:
	if not always_far:
		var small := _one(FILE_MIRROR % shape, at, own)
		small.layers = SkyLight.MIRROR_ONLY
		to.add_child(small)
	for far: bool in [true] if always_far else [false, true]:
		var shown := _one((FILE_FAR if far else FILE) % shape, at, own)
		if not always_far:
			shown.visibility_range_begin = FAR if far else 0.0
			shown.visibility_range_end = 0.0 if far else FAR
			shown.layers = SkyLight.MAIN_ONLY
		to.add_child(shown)


static func _one(file: String, at: Transform3D, own: String) -> MeshInstance3D:
	var shown := MeshInstance3D.new()
	shown.mesh = load(file)
	shown.material_override = SkyLight.paint("cloud", own)
	shown.transform = at
	shown.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return shown


static func slim(air: Dictionary) -> bool:
	return air["kind"] == "cloud" and _is_slim(LaneMap.point(air["size"]))


static func _is_slim(size: Vector3) -> bool:
	return size.x > SLIM * size.z


static func bank(to: Node3D, number: int, at: Vector3, size: Vector3, own := "") -> void:
	var paint := SkyLight.paint("cloud", own)
	paint.set_shader_parameter("clean", SkyLight.CLEAN if _is_slim(size) else Color(1, 1, 1, 0))
	if _is_slim(size):
		_slim_bank(to, number, at, size, own)
		return
	var chance := RandomNumberGenerator.new()
	chance.seed = number
	# Three layers of heaps, each kept inside the egg: wide in the middle, narrow at the bottom and the top.
	for layer in 3:
		var y: float = [-0.62, -0.12, 0.3][layer]
		var round_here := sqrt(1.0 - y * y)
		var count: int = [4, 6, 3][layer]
		for i in count:
			var angle := TAU * i / count + layer * 0.7 + chance.randf_range(-0.2, 0.2)
			var out := round_here * (0.5 if count > 3 else 0.34)
			var middle := at + Vector3(cos(angle) * out * size.x, y * size.y, sin(angle) * out * size.z) * 0.5
			var shape := chance.randi() % 3
			var wide: float = round_here * minf(size.x, size.z) * 0.62 / SHAPES[shape][1]
			var high: float = size.y * 0.42 / SHAPES[shape][2]
			put(to, shape, Transform3D(Basis(Vector3.UP, chance.randf() * TAU).scaled_local(Vector3(wide, high, wide * 1.25)), middle), false, own)


## You are never farther than 40 m from the surface of a slim bank, where heaps have already begun to dissolve. So it has
## a soft body of its own (cloud_body.gdshader) and its heaps, in their natural proportions, are only its relief from afar.
static func _slim_bank(to: Node3D, number: int, at: Vector3, size: Vector3, own: String) -> void:
	var chance := RandomNumberGenerator.new()
	chance.seed = number
	var half := size * 0.5
	for along: float in [-0.74, -0.45, -0.15, 0.15, 0.45, 0.74]:
		var shape := chance.randi() % 3
		var box := (load(FILE % shape) as Mesh).get_aabb()
		var round_here := sqrt(1.0 - along * along)
		var big := 1.95 * round_here * minf(half.y / box.size.y, half.z / box.size.z) * chance.randf_range(0.92, 1.0)
		var turned := Basis(Vector3.UP, chance.randf_range(-0.15, 0.15) + PI * (chance.randi() % 2)).scaled(Vector3.ONE * big)
		put(to, shape, Transform3D(turned, at + Vector3(along * half.x, 0.0, 0.0) - turned * box.get_center()), false, own)
	var ball := SphereMesh.new()
	ball.radius = 1.0
	ball.height = 2.0
	ball.radial_segments = 32
	ball.rings = 16
	var body := MeshInstance3D.new()
	body.mesh = ball
	body.material_override = SkyLight.paint(BODY, own)
	(body.material_override as ShaderMaterial).set_shader_parameter("clean", SkyLight.CLEAN)
	body.transform = Transform3D(Basis.from_scale(half * WIDER), at)
	body.layers = SkyLight.MAIN_ONLY
	body.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	body.sorting_offset = -half.x # drawn before its own heaps
	to.add_child(body)
