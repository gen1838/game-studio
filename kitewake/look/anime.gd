class_name AnimeLook
extends RefCounted
## Gives any model the paint of this game when it is loaded, and finds the lines of a pilot and of a kite's edge.
## Rules for the models: project/kitewake/look-anime.md. By art.
##
##   var mesh := AnimeLook.painted(model_mesh, {"wall": Color("#f7f4e8")})   painted, without lines
##   node.mesh = mesh                          a MeshInstance3D, or a MultiMeshInstance3D with its multimesh

## Bent more than 20 degrees, an edge gets a line. So do two colours further apart than this, as roots of light.
const BENT := 0.94
const APART := 0.0075
## For look/anime.gdshader: what a material's name says it is made of.
const KINDS := {"wall": 8, "roof_straw": 7, "thatch": 7, "wood": 4, "stone": 5, "metal": 9, "cloth": 0, "plant": 6, "kinds": -1}


## A copy of `mesh` with the anime material. `skin`: colours for materials by name, such as wall, roof and trim.
static func painted(mesh: Mesh, skin: Dictionary = {}) -> Mesh:
	var copy := mesh.duplicate() as Mesh
	for i in copy.get_surface_count():
		copy.surface_set_material(i, paint(copy.surface_get_material(i) as BaseMaterial3D, skin))
	return copy


## The anime material for one material of a model, for whoever needs no copy of the mesh: a copy goes through the
## graphics card's memory and back, which is slow.
static func paint(old: BaseMaterial3D, skin: Dictionary = {}) -> ShaderMaterial:
	var made := ShaderMaterial.new()
	made.shader = preload("res://look/anime.gdshader")
	if old != null:
		made.set_shader_parameter(&"tint", skin.get(old.resource_name, old.albedo_color))
		if old.albedo_texture != null:
			made.set_shader_parameter(&"picture", old.albedo_texture)
		for start in KINDS:
			if old.resource_name.begins_with(start):
				made.set_shader_parameter(&"kind", KINDS[start])
		if old.emission_enabled or old.resource_name == "lamp":
			made.set_shader_parameter(&"glow", 0.95)
	return made


## Outlined a thing in the old ink look. The world has no lines now (D45): does nothing, and goes once
## flights/loads.gd and props/make/view.gd no longer call it.
static func dress(_node: GeometryInstance3D) -> void:
	pass


## What to give `wave` and `swing`: a third with the setting "Less motion", as it is when the island is built.
static func calm(amount: float) -> float:
	return amount * 0.33 if Options.on("reduce_motion") else amount


## Finds what to ink in one list of triangles.
## `out`, `color`: for each corner, the way outwards smoothed over all faces that meet there; alpha: half its reach.
## `hull`: the triangles of the outline. Loose sheets are not in it, their borders get lines. A closed part that was
## modelled inside out is turned round.
## `line_...`: four corners for each inner line. `line_from` says which corner of the model each of them sits on.
## `least`: bodies that are shorter than this, in metres, get no outline.
static func trace(at: PackedVector3Array, normal: PackedVector3Array, color: PackedColorArray, index: PackedInt32Array, least := 0.0) -> Dictionary:
	var spots: Dictionary[Vector3i, int] = {}
	var spot := PackedInt32Array()
	spot.resize(at.size())
	var own_spot := PackedInt32Array()
	for i in at.size():
		var key := Vector3i((at[i] * 2000.0).round())
		if not spots.has(key):
			spots[key] = spots.size()
			own_spot.append(i)
		spot[i] = spots[key]
	var sum := PackedVector3Array()
	sum.resize(spots.size())
	var edges: Dictionary[int, Vector2i] = {}
	var pairs: Array[PackedInt32Array] = []
	var open := PackedByteArray()
	for t in range(0, index.size() - 2, 3):
		var corners := [index[t], index[t + 1], index[t + 2]]
		var flat := (at[corners[2]] - at[corners[0]]).cross(at[corners[1]] - at[corners[0]])
		if flat.length_squared() < 1e-14:
			continue
		flat = flat.normalized()
		for k in 3:
			var i: int = corners[k]
			var j: int = corners[(k + 1) % 3]
			var other: int = corners[(k + 2) % 3]
			sum[spot[i]] += flat * (at[j] - at[i]).angle_to(at[other] - at[i])
			var a := spot[i]
			var b := spot[j]
			if a == b:
				continue
			var edge := mini(a, b) * 0x1000000 + maxi(a, b)
			var one := i if a < b else j
			var two := j if a < b else i
			if not edges.has(edge):
				edges[edge] = Vector2i(pairs.size(), 0)
				pairs.append(PackedInt32Array([one, two]))
				open.append(1)
			elif open[edges[edge].x] == 1:
				pairs[edges[edge].x].append_array([one, two])
				open[edges[edge].x] = 0
	# Which spots hang together, whether that body is closed, and its volume: below 0 when it is inside out.
	var body := PackedInt32Array(range(spots.size()))
	for pair in pairs:
		var a := _root_of(body, spot[pair[0]])
		var b := _root_of(body, spot[pair[1]])
		body[maxi(a, b)] = mini(a, b)
	var volume := PackedFloat64Array()
	volume.resize(spots.size())
	var area := PackedFloat64Array()
	area.resize(spots.size())
	for t in range(0, index.size() - 2, 3):
		var own := _root_of(body, spot[index[t]])
		var middle := at[own_spot[own]]
		var a := at[index[t]] - middle
		var flat := (at[index[t + 2]] - middle - a).cross(at[index[t + 1]] - middle - a)
		volume[own] += a.dot(flat) / 6.0
		area[own] += flat.length() * 0.5
	# Open and nearly without volume for its size: a sheet. A tube with open ends is not.
	var loose := PackedByteArray()
	loose.resize(spots.size())
	# Only a closed part has an inside, so only that can be told to be inside out.
	var closed := PackedByteArray()
	closed.resize(spots.size())
	closed.fill(1)
	for number in pairs.size():
		if open[number] == 1:
			var own := _root_of(body, spot[pairs[number][0]])
			closed[own] = 0
			loose[own] = 1 if absf(volume[own]) < 0.02 * pow(area[own], 1.5) else 0
	if least > 0.0:
		var boxes: Dictionary[int, AABB] = {}
		for i in own_spot.size():
			var own := _root_of(body, i)
			boxes[own] = boxes[own].expand(at[own_spot[i]]) if boxes.has(own) else AABB(at[own_spot[i]], Vector3.ZERO)
		for own in boxes:
			if boxes[own].size.length() < least:
				loose[own] = 1
	var hull := PackedInt32Array()
	for t in range(0, index.size() - 2, 3):
		var own := _root_of(body, spot[index[t]])
		if loose[own] == 0:
			var turned := closed[own] == 1 and volume[own] < 0.0
			hull.append_array([index[t], index[t + 2] if turned else index[t + 1], index[t + 1] if turned else index[t + 2]])
	var out := PackedVector3Array()
	var hull_color := PackedColorArray()
	for i in at.size():
		var way := sum[spot[i]]
		way = way.normalized() if way.length_squared() > 1e-10 else normal[i]
		var own := _root_of(body, spot[i])
		if closed[own] == 1 and volume[own] < 0.0:
			way = -way
		out.append(way)
		# A box's corner has to reach further than its faces, or its line gets thin.
		var reach := clampf(1.0 / maxf(absf(way.dot(normal[i])), 0.3), 1.0, 1.8)
		hull_color.append(Color(color[i], reach * 0.5))
	var line_from := PackedInt32Array()
	var line_way := PackedVector3Array()
	var line_corner := PackedVector2Array()
	var line_color := PackedColorArray()
	var line_index := PackedInt32Array()
	for number in pairs.size():
		var pair := pairs[number]
		var one := color[pair[0]]
		var two := color[pair[1]]
		if one.a < 0.5 and two.a < 0.5:
			continue
		var border := open[number] == 1
		if not border:
			var across := color[pair[2]]
			var differs := maxf(maxf(absf(sqrt(one.r) - sqrt(across.r)), absf(sqrt(one.g) - sqrt(across.g))), absf(sqrt(one.b) - sqrt(across.b))) > APART
			var bent := normal[pair[0]].dot(normal[pair[2]]) + normal[pair[1]].dot(normal[pair[3]]) < BENT * 2.0
			if not differs and not bent:
				continue
			one = one.lerp(across, 0.5)
		var way := (at[pair[1]] - at[pair[0]]).normalized()
		var start := line_from.size()
		for k in 4:
			line_from.append(pair[k / 2])
			line_way.append(way)
			line_corner.append(Vector2(-1.0 if k % 2 == 0 else 1.0, -1.0 if k < 2 else 1.0))
			line_color.append(Color(one, 1.0 if border else 0.5))
		line_index.append_array([start, start + 1, start + 2, start + 1, start + 3, start + 2])
	return {"hull": hull, "out": out, "color": hull_color, "line_from": line_from, "line_way": line_way, "line_corner": line_corner, "line_color": line_color, "line_index": line_index}


static func _root_of(body: PackedInt32Array, spot: int) -> int:
	while body[spot] != spot:
		spot = body[spot]
	return spot
