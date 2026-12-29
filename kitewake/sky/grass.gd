class_name SkyGrass
extends Node3D
## The meadow of one island near the camera, in two draws: whole tufts up to NEAR metres, light ones up to END. Fields
## in front of the camera are poured into both whenever it has moved. Tufts shrink into the ground by themselves before
## they would vanish: the first of a tuft's own numbers says how far away it is gone.

const FIELD := 5.0
const NEAR := 16.0
const MIDDLE := 42.0
const END := 60.0
## These shares of the clumps are seen up to MIDDLE and up to END.
const LASTING := 0.45
const FARTHEST := 0.2
## At most so many clumps at once, nearest first: 63 and 9 triangles each, 99,000 in all.
const MOST := 1000
const MOST_FAR := 4000
const NUMBERS := 16
## Metres: the longest blade, and half the width of a near and of a far one.
const BLADE := 0.24
const THIN := 0.017
const THIN_FAR := 0.055
## A flower has a colour between its place and its data: without one the Compatibility renderer draws it in chance ones.
const FLOWER_NUMBERS := 20

## One draw each, at most so many at once.
const FLOWERS := ["flower_cream", "flower_yellow", "flower_coral"]
const MOST_FLOWERS := 280
const MODEL := "res://props/soft/%s.glb"
## Up to here heather and bushes show their near model.
const PLANTS_NEAR := 55.0

var island: SoftIsland
var _plants_far := 0.0
var _flowers: Array[MultiMesh] = []
var near := MultiMeshInstance3D.new()
var far := MultiMeshInstance3D.new()
var _eye := Vector3.INF
var _ahead := Vector3.ZERO


func setup(from: SoftIsland, paint: Material, plants_far: float) -> void:
	_plants_far = plants_far
	island = from
	var wanted := [[near, clump(7, true), MOST], [far, clump(3, false), MOST_FAR]]
	for called: String in FLOWERS:
		wanted.append([MultiMeshInstance3D.new(), SkyPieces.meshes(MODEL % called)[0]["mesh"], MOST_FLOWERS])
	for one: Array in wanted:
		var node: MultiMeshInstance3D = one[0]
		var many := MultiMesh.new()
		many.transform_format = MultiMesh.TRANSFORM_3D
		many.use_colors = one[2] == MOST_FLOWERS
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
		if one[2] == MOST_FLOWERS:
			_flowers.append(many)
	for called: String in from.plants:
		_plants(MODEL % called, from.plants[called], paint)


## Heather and bushes: each kind near and far, in place of the old clumps.
func _plants(file: String, places: Array, paint: Material) -> void:
	var swap := SkyNearFar.new()
	swap.until = PLANTS_NEAR
	swap.places.assign(places)
	for part: Dictionary in SkyPieces.meshes(file):
		var many := MultiMesh.new()
		many.transform_format = MultiMesh.TRANSFORM_3D
		many.use_colors = true
		many.use_custom_data = true
		many.mesh = part["mesh"]
		many.instance_count = places.size()
		for i in places.size():
			many.set_instance_transform(i, places[i])
			many.set_instance_color(i, Color.WHITE)
			many.set_instance_custom_data(i, Color(0.0, fposmod(i * 0.618, 1.0), 0.0, 0.0))
		var node := MultiMeshInstance3D.new()
		node.multimesh = many
		node.material_override = paint
		node.layers = SkyLight.LAND_LAYER
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		node.visibility_range_end = _plants_far
		add_child(node)
		swap.parts.append([node, many, part["at"], part["far"]])
	for i in places.size():
		swap.tones.append(Color.WHITE)
	add_child(swap)


func _process(_delta: float) -> void:
	var camera := get_viewport().get_camera_3d()
	if camera == null or not is_visible_in_tree():
		return
	var ahead := -camera.global_basis.z
	if camera.global_position.distance_to(_eye) > 2.5 or ahead.dot(_ahead) < 0.995:
		_eye = camera.global_position
		_ahead = ahead
		pour(camera)


func pour(camera: Camera3D) -> void:
	var eye := global_transform.affine_inverse() * camera.global_position
	var lens := camera.get_camera_projection()
	var sides: Array[Plane] = [] # get_frustum() is still the last picture's after a jump
	for i in 6:
		sides.append(camera.global_transform * lens.get_projection_plane(i))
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
			light.append_array(island.grass[one[1]].slice(0, int(island.grass_far[one[1]] * (1.0 if one[0] < MIDDLE + FIELD * 0.7 else FARTHEST / LASTING)) * NUMBERS))
	for kind in _flowers.size():
		var some: PackedFloat32Array = []
		for one: Array in found:
			if island.flowers[kind].has(one[1]):
				some.append_array(island.flowers[kind][one[1]])
		_fill(_flowers[kind], some, MOST_FLOWERS)
	_fill(near.multimesh, whole, MOST)
	_fill(far.multimesh, light, MOST_FAR)


func _fill(many: MultiMesh, numbers: PackedFloat32Array, most: int) -> void:
	var each := FLOWER_NUMBERS if many.use_colors else NUMBERS
	many.visible_instance_count = mini(numbers.size() / each, most)
	if many.visible_instance_count > 0:
		numbers.resize(most * each)
		many.buffer = numbers


## Three tufts of curved blades close together. UV.y: 0 at the foot, 1 at the tip. UV.x 0: takes the meadow's colour. All
## normals up.
static func clump(blades: int, whole: bool) -> ArrayMesh:
	var at: PackedVector3Array = []
	var uv: PackedVector2Array = []
	for n in 3:
		var middle := Vector3(cos(TAU * n / 3.0 + 0.4), 0.0, sin(TAU * n / 3.0 + 0.4)) * (0.2 + 0.05 * n)
		for i in blades:
			var turn := TAU * (i + 0.35 * sin(i * 2.4 + n)) / blades + n
			var way := Vector3(cos(turn), 0.0, sin(turn))
			var side := Vector3(-way.z, 0.0, way.x) * (THIN if whole else THIN_FAR)
			var high := BLADE * (1.0 - 0.4 * fposmod((i + n * blades) * 0.618, 1.0))
			var foot := middle + way * (0.03 + 0.11 * fposmod((i + n) * 0.382, 1.0))
			var bend := foot + way * BLADE * 0.125 + Vector3.UP * high * 0.55
			var tip := foot + way * BLADE * 0.5 + Vector3.UP * high
			if whole:
				at.append_array([foot - side, foot + side, bend + side * 0.85, foot - side, bend + side * 0.85, bend - side * 0.85, bend - side * 0.85, bend + side * 0.85, tip])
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
