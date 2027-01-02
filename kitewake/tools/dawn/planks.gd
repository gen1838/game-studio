extends RefCounted
## The harbour's planks for the brush menu: Tam's on the right, worn to different lengths at their free ends, and on the left the
## nearer ones, with a rail, on which the words stand. Laid out as the camera of bake.gd sees them.

## Half the height of the camera's view at one metre, and where the horizon lies, as a share of the stage's height.
const TALL := 0.4142
const HORIZON := 0.525
## The eye's height above the planks Tam sits on, and above the nearer ones with the words.
const DECK := 1.38
const NEAR_DECK := 0.62
const WOOD := [Color("a98a71"), Color("b39072"), Color("9c8070"), Color("bb987a"), Color("a28470")]
## The near planks lie in the shade, so that the words stand out.
const SHADED := Color(0.70, 0.64, 0.68)
const RAIL := Color("b58e6a")

static var _bag := {}


## The point on a deck `under` metres below the eye that is seen at this place of the stage. In the camera's own directions.
static func on(u: float, v: float, under: float) -> Vector3:
	var far := under / ((v - HORIZON) * 2.0 * TALL)
	return Vector3((u - 0.5) * 2.0 * TALL * 16.0 / 9.0 * far, -under, -far)


static func lay(into: Node3D) -> void:
	_bag = {"at": PackedVector3Array(), "normal": PackedVector3Array(), "uv": PackedVector2Array(), "uv2": PackedVector2Array(), "color": PackedColorArray()}
	var chance := RandomNumberGenerator.new()
	chance.seed = 9
	# Tam's side: the ends lie along this line, the planks run back from it at a right angle.
	var from := on(0.355, 0.915, DECK)
	var to := on(0.875, 0.672, DECK)
	var along := (to - from).normalized()
	var back := along.cross(Vector3.DOWN)
	if back.z < 0.0:
		back = -back
	back = back.rotated(Vector3.UP, 0.18)
	var x := -4.0
	while x < 24.0:
		var wide := chance.randf_range(0.36, 0.48)
		var start := chance.randf_range(-0.14, 0.14)
		_plank(from + along * (x + wide * 0.5) + back * start, back, along, 14.0, wide - 0.016, 0.12, WOOD[chance.randi() % WOOD.size()], chance)
		x += wide
	# The near side.
	var corner := on(0.226, 0.640, NEAR_DECK)
	var foot := on(0.336, 0.930, NEAR_DECK)
	var edge := (foot - corner).normalized()
	var left := Vector3.LEFT.rotated(Vector3.UP, 0.10)
	var long := corner.distance_to(foot) * 1.30
	var cut := edge / absf(edge.dot(left.cross(Vector3.UP))) # the ends are sawn off along the edge
	var z := 0.0
	while z < long:
		var wide := chance.randf_range(0.24, 0.31)
		_plank(corner + cut * (z + wide * 0.5), left, cut, 9.0, wide - 0.010, 0.10, WOOD[chance.randi() % WOOD.size()] * SHADED, chance, 0.0)
		z += wide
	var out := edge.cross(Vector3.UP)
	_plank(corner - edge * 0.12 + Vector3.UP * 0.05, edge, out, long + 0.12, 0.15, 0.17, RAIL * SHADED.lightened(0.3), chance, 0.0)
	_plank(corner + out * 0.07 + Vector3.UP * 0.055, left, left.cross(Vector3.UP), 9.0, 0.17, 0.17, RAIL * SHADED.lightened(0.3), chance, 0.0)
	var data := []
	data.resize(Mesh.ARRAY_MAX)
	for part: Array in [[Mesh.ARRAY_VERTEX, "at"], [Mesh.ARRAY_NORMAL, "normal"], [Mesh.ARRAY_TEX_UV, "uv"], [Mesh.ARRAY_TEX_UV2, "uv2"], [Mesh.ARRAY_COLOR, "color"]]:
		data[part[0]] = _bag[part[1]]
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, data)
	var shown := MeshInstance3D.new()
	shown.mesh = mesh
	shown.layers = SkyLight.LAND_LAYER
	var paint := ShaderMaterial.new()
	paint.shader = preload("res://tools/dawn/planks.gdshader")
	shown.material_override = paint
	into.add_child(shown)
	_bag = {}


## One plank: its top starts at `at` and runs `long` metres along `way`. UV: metres along and across; UV2: width, and a number of its own.
static func _plank(at: Vector3, way: Vector3, side: Vector3, long: float, wide: float, thick: float, tone: Color, chance: RandomNumberGenerator, loose := 1.0) -> void:
	var own := chance.randf()
	var up := Vector3.UP * (1.0 + chance.randf_range(-0.006, 0.006))
	var tilt := Vector3.UP * chance.randf_range(-0.004, 0.004)
	var half := side * wide * 0.5
	var colour := tone.lightened(chance.randf_range(0.0, 0.07)).darkened(chance.randf_range(0.0, 0.08))
	var skew := way * chance.randf_range(-0.03, 0.03) * loose
	var a := at - half + tilt - skew
	var b := at + half - tilt + skew
	var c := b + way * long
	var d := a + way * long
	var down := Vector3.DOWN * thick
	_face([a, b, c, d], up, [Vector2(0, 0), Vector2(0, wide), Vector2(long, wide), Vector2(long, 0)], Vector2(wide, own), colour)
	_face([a + down, b + down, b, a], -way, [Vector2(0, 0), Vector2(0, wide), Vector2(0.01, wide), Vector2(0.01, 0)], Vector2(wide, own), colour.darkened(0.25))
	_face([b + down, c + down, c, b], half.normalized(), [Vector2(0, 0), Vector2(long, 0), Vector2(long, thick), Vector2(0, thick)], Vector2(thick, own), colour.darkened(0.15))
	_face([d + down, a + down, a, d], -half.normalized(), [Vector2(long, 0), Vector2(0, 0), Vector2(0, thick), Vector2(long, thick)], Vector2(thick, own), colour.darkened(0.15))


static func _face(corners: Array, normal: Vector3, uv: Array, own: Vector2, colour: Color) -> void:
	for i: int in [0, 1, 2, 0, 2, 3]:
		_bag["at"].append(corners[i])
		_bag["normal"].append(normal.normalized())
		_bag["uv"].append(uv[i])
		_bag["uv2"].append(own)
		_bag["color"].append(colour)
