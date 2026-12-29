extends RefCounted
## The Crack in grey blocks: cuts Doorstep open where the passage is, and stands the grey rock of one layout in it.

var way: PackedVector3Array = []
var half: PackedFloat32Array = []
var knots: Array = []
var bold: PackedVector3Array = []
var bold_from := 0.0
var _n := Vector3i.ZERO
var _lo := Vector3.ZERO
var _c := 1.0
var _field: PackedFloat32Array = []


func _init(folder: String) -> void:
	var raw := FileAccess.get_file_as_bytes(folder + "/field.bin")
	_n = Vector3i(raw.decode_s32(0), raw.decode_s32(4), raw.decode_s32(8))
	_lo = Vector3(raw.decode_float(12), raw.decode_float(16), raw.decode_float(20))
	_c = raw.decode_float(24)
	_field = raw.slice(28).to_float32_array()
	var line: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(folder + "/way.json"))
	knots = line["knots"]
	for at: Array in line["way"]:
		way.append(Vector3(at[0], at[1], at[2]))
	for at: Array in line["bold"]:
		bold.append(Vector3(at[0], at[1], at[2]))
	bold_from = line["bold_from"]
	half = PackedFloat32Array(line["half"])


## Metres to the edge of the empty space, below 0 inside it.
func empty(at: Vector3) -> float:
	var i := Vector3i(((at - _lo) / _c).round())
	if i.x < 0 or i.y < 0 or i.z < 0 or i.x >= _n.x or i.y >= _n.y or i.z >= _n.z:
		return 99.0
	return _field[(i.x * _n.y + i.y) * _n.z + i.z]


func build(world: Node, folder: String) -> void:
	var gone := 0
	for id: String in ["doorstep", "doorstep_low"]:
		var island: Node3D = world.find_child(id, true, false)
		for holder: CollisionShape3D in island.find_children("*", "CollisionShape3D", true, false):
			if holder.shape is ConcavePolygonShape3D:
				var old := (holder.shape as ConcavePolygonShape3D).get_faces()
				var left: PackedVector3Array = []
				for i in range(0, old.size(), 3):
					if empty(holder.global_transform * ((old[i] + old[i + 1] + old[i + 2]) / 3.0)) > 3.0:
						left.append_array([old[i], old[i + 1], old[i + 2]])
					else:
						gone += 1
				var cut := ConcavePolygonShape3D.new()
				cut.set_faces(left)
				holder.shape = cut
			elif empty(holder.global_position) < 6.0:
				holder.disabled = true
		for grass: Node in island.find_children("Grass*", "", true, false):
			if grass is Node3D:
				(grass as Node3D).visible = false
		for shown: MeshInstance3D in island.find_children("*", "MeshInstance3D", true, false):
			if shown.mesh is ArrayMesh:
				_cut(shown)
	var points := FileAccess.get_file_as_bytes(folder + "/rock.bin").to_float32_array()
	var faces: PackedVector3Array = []
	for i in range(0, points.size(), 3):
		faces.append(Vector3(points[i], points[i + 1], points[i + 2]))
	var body := StaticBody3D.new()
	body.name = "GreyRock"
	body.collision_layer = 1
	body.collision_mask = 0
	var shape := ConcavePolygonShape3D.new()
	shape.backface_collision = true
	shape.set_faces(faces)
	var holds := CollisionShape3D.new()
	holds.shape = shape
	body.add_child(holds)
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	tool.set_smooth_group(-1)
	for point in faces:
		tool.add_vertex(point)
	tool.generate_normals()
	var mesh := MeshInstance3D.new()
	mesh.mesh = tool.commit()
	mesh.material_override = _grey(Color(0.62, 0.62, 0.64), 10.0)
	body.add_child(mesh)
	world.add_child(body)
	print("NOTE grey rock %d triangles, %d of Doorstep's left out" % [faces.size() / 3, gone])


## People and flags as plain figures: 1.8 m high, for scale.
func people(world: Node, spots: Array) -> void:
	var tones := [Color(0.8, 0.25, 0.2), Color(0.2, 0.4, 0.7), Color(0.9, 0.75, 0.3), Color(0.95, 0.95, 0.9), Color(0.3, 0.55, 0.35)]
	var i := 0
	for spot: Array in spots:
		var figure := MeshInstance3D.new()
		if spot.size() > 4:
			var box := BoxMesh.new()
			box.size = Vector3(spot[3], spot[4], spot[5])
			figure.mesh = box
			figure.rotation.y = -deg_to_rad(spot[6])
			figure.material_override = _grey(Color.html(spot[7]), 0.0)
		else:
			var shape := CapsuleMesh.new()
			shape.radius = 0.4
			shape.height = 1.8
			figure.mesh = shape
			figure.material_override = _grey(tones[i % tones.size()], 0.0)
		figure.position = Vector3(spot[0], spot[1], spot[2])
		if spot.size() <= 4:
			var ray := PhysicsRayQueryParameters3D.create(figure.position + Vector3.UP * 30.0, figure.position + Vector3.DOWN * 40.0, 1)
			var hit := (world as Node3D).get_world_3d().direct_space_state.intersect_ray(ray)
			if hit.is_empty() or (empty(hit["position"]) < 5.0 and (empty(hit["position"]) < -2.5 or hit["position"].x < -108.0 or hit["position"].y > 160.0)):
				continue
			# On roofs: only where something stands above the meadow and is not too steep.
			if spot.size() == 4 and (hit["position"].y < 151.5 or hit["position"].y > 172.0 or hit["normal"].y < 0.6):
				continue
			figure.position = hit["position"] + Vector3.UP * 0.9
		world.add_child(figure)
		i += 1


func _cut(shown: MeshInstance3D) -> void:
	var old: ArrayMesh = shown.mesh
	var fresh := ArrayMesh.new()
	var paints: Array = []
	var changed := false
	for s in old.get_surface_count():
		var arrays := old.surface_get_arrays(s)
		var at: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var world := shown.global_transform
		var keep: PackedInt32Array = []
		var index: PackedInt32Array = arrays[Mesh.ARRAY_INDEX] if arrays[Mesh.ARRAY_INDEX] != null else PackedInt32Array(range(at.size()))
		if old.surface_get_primitive_type(s) != Mesh.PRIMITIVE_TRIANGLES:
			return
		for i in range(0, index.size(), 3):
			if empty(world * ((at[index[i]] + at[index[i + 1]] + at[index[i + 2]]) / 3.0)) > 3.0:
				keep.append_array([index[i], index[i + 1], index[i + 2]])
		changed = changed or keep.size() != index.size()
		if keep.is_empty():
			continue
		arrays[Mesh.ARRAY_INDEX] = keep
		var kinds := old.surface_get_format(s)
		var custom := 0
		for k in 4:
			custom |= kinds & (Mesh.ARRAY_FORMAT_CUSTOM_MASK << (Mesh.ARRAY_FORMAT_CUSTOM_BASE + k * Mesh.ARRAY_FORMAT_CUSTOM_BITS))
		fresh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {}, custom)
		paints.append(old.surface_get_material(s))
	if not changed:
		return
	for s in paints.size():
		fresh.surface_set_material(s, paints[s])
	shown.mesh = fresh


static func _grey(colour: Color, grid: float) -> ShaderMaterial:
	var code := Shader.new()
	code.code = """shader_type spatial;
uniform vec4 tone : source_color; uniform float grid;
varying vec3 w; varying vec3 nw;
void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; nw = (MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz; }
void fragment() { vec3 c = tone.rgb; if (grid > 0.0) { vec3 a = abs(nw); vec3 g = abs(fract(w / grid + 0.01) - 0.5); vec3 l = step(vec3(0.485), g); l *= step(a, vec3(0.8));
 c *= 1.0 - 0.28 * clamp(max(l.x, max(l.y, l.z)), 0.0, 1.0); } ALBEDO = c; ROUGHNESS = 1.0; SPECULAR = 0.0; }"""
	var paint := ShaderMaterial.new()
	paint.shader = code
	paint.set_shader_parameter("tone", colour)
	paint.set_shader_parameter("grid", grid)
	return paint
