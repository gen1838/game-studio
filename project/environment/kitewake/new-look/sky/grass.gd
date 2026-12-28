class_name SkyGrass
extends Node3D
## The meadow of one island near the camera, in two draws: whole tufts up to NEAR metres, light ones up to END. Fields
## in front of the camera are poured into both whenever it has moved. Tufts shrink into the ground by themselves before
## they would vanish: the first of a tuft's own numbers says how far away it is gone.

const FIELD := 10.0
const NEAR := 24.0
const END := 60.0
## At most so many tufts at once, nearest first: 18 and 6 triangles each, 60,000 in all.
const MOST := 2500
const MOST_FAR := 2500
const NUMBERS := 16

var island: SoftIsland
var near := MultiMeshInstance3D.new()
var far := MultiMeshInstance3D.new()
var _eye := Vector3.INF
var _ahead := Vector3.ZERO


func setup(from: SoftIsland, paint: Material) -> void:
	island = from
	for one: Array in [[near, tuft(6, true), MOST], [far, tuft(6, false), MOST_FAR]]:
		var node: MultiMeshInstance3D = one[0]
		var many := MultiMesh.new()
		many.transform_format = MultiMesh.TRANSFORM_3D
		many.use_custom_data = true
		many.mesh = one[1]
		many.instance_count = one[2]
		many.visible_instance_count = 0
		node.multimesh = many
		node.material_override = paint
		node.layers = SkyLight.LAND_LAYER
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		node.custom_aabb = AABB(Vector3.ONE * -400.0, Vector3.ONE * 800.0)
		add_child(node)


func _process(_delta: float) -> void:
	var camera := get_viewport().get_camera_3d()
	if camera == null or not is_visible_in_tree():
		return
	var ahead := -camera.global_basis.z
	if camera.global_position.distance_to(_eye) > 2.0 or ahead.dot(_ahead) < 0.995:
		_eye = camera.global_position
		_ahead = ahead
		pour(camera)


func pour(camera: Camera3D) -> void:
	var eye := global_transform.affine_inverse() * camera.global_position
	var sides := camera.get_frustum()
	var found: Array[Array] = []
	var reach := ceili(END / FIELD)
	var here := Vector2i(floori(eye.x / FIELD), floori(eye.z / FIELD))
	for x in range(here.x - reach, here.x + reach + 1):
		for z in range(here.y - reach, here.y + reach + 1):
			var field := Vector2i(x, z)
			if not island.grass.has(field):
				continue
			var middle := Vector3((x + 0.5) * FIELD, island.grass_high[field], (z + 0.5) * FIELD)
			var away := middle.distance_to(eye)
			if away > END + FIELD * 0.7:
				continue
			var on := global_transform * middle
			if sides.all(func(side: Plane) -> bool: return side.distance_to(on) < FIELD): # its planes look outwards
				found.append([away, field])
	found.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	var whole: PackedFloat32Array = []
	var light: PackedFloat32Array = []
	for one: Array in found:
		if one[0] < NEAR + FIELD * 0.7:
			whole.append_array(island.grass[one[1]])
		else:
			light.append_array(island.grass[one[1]].slice(0, island.grass_far[one[1]] * NUMBERS))
	_fill(near.multimesh, whole, MOST)
	_fill(far.multimesh, light, MOST_FAR)


func _fill(many: MultiMesh, numbers: PackedFloat32Array, most: int) -> void:
	many.visible_instance_count = mini(numbers.size() / NUMBERS, most)
	if many.visible_instance_count > 0:
		numbers.resize(most * NUMBERS)
		many.buffer = numbers


## Curved blades from one foot. UV.y: 0 at the foot, 1 at the tip. UV.x 0: takes the meadow's colour. All normals up.
static func tuft(blades: int, whole: bool) -> ArrayMesh:
	var at: PackedVector3Array = []
	var uv: PackedVector2Array = []
	for i in blades:
		var turn := TAU * (i + 0.35 * sin(i * 2.4)) / blades
		var way := Vector3(cos(turn), 0.0, sin(turn))
		var side := Vector3(-way.z, 0.0, way.x) * (0.028 if whole else 0.05)
		var high := 0.3 * (1.0 - 0.3 * fposmod(i * 0.618, 1.0))
		var foot := way * (0.05 + 0.1 * fposmod(i * 0.382, 1.0))
		var bend := foot + way * 0.045 + Vector3.UP * high * 0.55
		var tip := foot + way * 0.17 + Vector3.UP * high
		if whole:
			at.append_array([foot - side, foot + side, bend + side * 0.8, foot - side, bend + side * 0.8, bend - side * 0.8, bend - side * 0.8, bend + side * 0.8, tip])
			uv.append_array([Vector2(0, 0), Vector2(0, 0), Vector2(0, 0.55), Vector2(0, 0), Vector2(0, 0.55), Vector2(0, 0.55), Vector2(0, 0.55), Vector2(0, 0.55), Vector2(0, 1)])
		else:
			at.append_array([foot - side, foot + side, tip])
			uv.append_array([Vector2(0, 0), Vector2(0, 0), Vector2(0, 1)])
	var ways: PackedVector3Array = []
	ways.resize(at.size())
	ways.fill(Vector3.UP)
	var white: PackedColorArray = []
	white.resize(at.size())
	white.fill(Color.WHITE)
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = at
	arrays[Mesh.ARRAY_NORMAL] = ways
	arrays[Mesh.ARRAY_COLOR] = white
	arrays[Mesh.ARRAY_TEX_UV] = uv
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh
