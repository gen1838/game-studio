class_name KiteMesh
extends RefCounted
## Reads an imported kite (glTF with named parts) and makes one mesh that kite.gdshader can bend.
## The rules for the file are at the top of kite_model.gd. Each file is read once and then shared.

enum Bone { FRAME, BODY, HEAD, BELL }

const MAX_LINKS := 47
const LINK := 0.36

## Parts that hang and stream: {"first", "count", "at", "bone", "length", "direction", "heavy", "wave", "bias"}.
var chains: Array[Dictionary] = []
## Texture (or null) of each surface of `mesh`.
var textures: Array[Texture2D] = []
var mesh: ArrayMesh
var half_span := 4.0
var triangles := 0
## Rest places in kite space, metres.
var pilot_at := Vector3.ZERO
var head_at := Vector3.ZERO
var bell_at := Vector3.ZERO
var mast_at := Vector3(0, 0.5, 0)
var tips: Array[Vector3] = []
var has_head := false
## What is wrong with the file, in words for whoever modelled it.
var problems: PackedStringArray = []

var _links := 0
var _turn := Transform3D.IDENTITY
var _root: Node3D
var _grip := Vector3.INF

static var _made: Dictionary = {}


static func of(path: String) -> KiteMesh:
	if not _made.has(path):
		var scene := load(path) as PackedScene
		var root := scene.instantiate() as Node3D
		_made[path] = KiteMesh.new(root)
		root.free()
	return _made[path]


func _init(root: Node3D) -> void:
	_root = root
	var parts: Array[MeshInstance3D] = []
	for node: Node in root.find_children("*", "MeshInstance3D", true, false):
		parts.append(node)
	_find_places(parts)
	var groups: Dictionary = {}
	for part in parts:
		_add(part, groups)
	_finish(groups)


## glTF from Blender faces +Z when it was modelled facing the screen. Kites fly towards -Z,
## so a pilot's left wing on the right side means: turn it round.
func _find_places(parts: Array[MeshInstance3D]) -> void:
	for wanted: String in ["wing_l", "wing_r", "pilot", "bell"]:
		if not parts.any(func(p: MeshInstance3D) -> bool: return _is(p, wanted)):
			problems.append("part %s is missing" % wanted)
	for part in parts:
		if _is(part, "wing_l") and (_place(part) * part.get_aabb()).get_center().x > 0.0:
			_turn = Transform3D(Basis(Vector3.UP, PI), Vector3.ZERO)
			break
	half_span = 0.5
	var wing_box := AABB()
	for part in parts:
		var box := _place(part) * part.get_aabb()
		if _is(part, "wing_"):
			wing_box = box if wing_box.size == Vector3.ZERO else wing_box.merge(box)
			half_span = maxf(half_span, maxf(absf(box.position.x), absf(box.end.x)))
			if part.mesh.surface_get_array_len(0) < 40:
				problems.append("%s has too few points to bend, cut it into about 12 by 5" % part.name)
		elif _is(part, "pilot"):
			pilot_at = _place(part).origin
		elif _is(part, "head"):
			head_at = _place(part).origin
			has_head = true
		elif _is(part, "bell"):
			bell_at = _place(part).origin
	mast_at = _mark("mast", Vector3(0.0, wing_box.get_center().y + 0.4, wing_box.get_center().z))
	_grip = _mark("grip", Vector3.INF)
	tips = [_mark("tip_l", Vector3(-half_span, wing_box.get_center().y, wing_box.get_center().z)), _mark("tip_r", Vector3(half_span, wing_box.get_center().y, wing_box.get_center().z))]
	if half_span < 1.5 or half_span > 8.0:
		problems.append("the wings reach %.1f m from the middle, expected 2 to 6" % half_span)


func _is(node: Node, part: String) -> bool:
	return String(node.name).to_lower().begins_with(part)


## An empty in the file, or a guess.
func _mark(name: String, otherwise: Vector3) -> Vector3:
	for node: Node in _root.find_children("*", "Node3D", true, false):
		if String(node.name).to_lower() == name:
			return _place(node as Node3D).origin
	return otherwise


## From a part's own space to kite space.
func _place(node: Node3D) -> Transform3D:
	var place := Transform3D.IDENTITY
	var at: Node = node
	while at is Node3D:
		place = (at as Node3D).transform * place
		if at == _root:
			break
		at = at.get_parent()
	return _turn * place


## Blender's custom properties, when the file was exported with them.
func _note(part: Node, key: String, otherwise: float) -> float:
	var notes: Variant = part.get_meta("extras", {})
	return float(notes[key]) if notes is Dictionary and notes.has(key) else otherwise


func _add(part: MeshInstance3D, groups: Dictionary) -> void:
	var place := _place(part)
	var turn := place.basis.inverse().transposed()
	for surface in part.mesh.get_surface_count():
		var from := part.mesh.surface_get_arrays(surface)
		var material := part.get_active_material(surface) as BaseMaterial3D
		var texture: Texture2D = material.albedo_texture if material != null else null
		var plain := material.albedo_color if material != null else Color.WHITE
		if not groups.has(texture):
			groups[texture] = {"at": PackedVector3Array(), "normal": PackedVector3Array(), "uv": PackedVector2Array(), "uv2": PackedVector2Array(),
				"color": PackedColorArray(), "own": PackedFloat32Array(), "up": PackedFloat32Array(), "index": PackedInt32Array()}
		var group: Dictionary = groups[texture]
		var points: PackedVector3Array = from[Mesh.ARRAY_VERTEX]
		var normals: PackedVector3Array = from[Mesh.ARRAY_NORMAL]
		var uvs: PackedVector2Array = from[Mesh.ARRAY_TEX_UV] if from[Mesh.ARRAY_TEX_UV] != null else PackedVector2Array()
		var colors: PackedColorArray = from[Mesh.ARRAY_COLOR] if from[Mesh.ARRAY_COLOR] != null and material != null and material.vertex_color_use_as_albedo else PackedColorArray()
		var index: PackedInt32Array = from[Mesh.ARRAY_INDEX] if from[Mesh.ARRAY_INDEX] != null else PackedInt32Array(range(points.size()))
		for i in points.size():
			points[i] = place * points[i]
			normals[i] = (turn * normals[i]).normalized()
		if uvs.is_empty():
			uvs.resize(points.size())
		var start: int = group["at"].size()
		var ties := _ties(part, points, normals)
		var see_through := 1.0 if ties["cloth"] else 0.0
		group["at"].append_array(points)
		group["normal"].append_array(normals)
		group["uv"].append_array(uvs)
		group["uv2"].append_array(ties["uv2"])
		group["own"].append_array(ties["own"])
		group["up"].append_array(ties["up"])
		for i in points.size():
			var color := plain
			if not colors.is_empty():
				color = (plain.srgb_to_linear() * colors[i]).linear_to_srgb()
			group["color"].append(Color(color, see_through))
		for i in index:
			group["index"].append(start + i)
		triangles += index.size() / 3


## What each corner is tied to, from the name of its part.
func _ties(part: MeshInstance3D, points: PackedVector3Array, normals: PackedVector3Array) -> Dictionary:
	var ties := {"uv2": PackedVector2Array(), "own": PackedFloat32Array(), "up": PackedFloat32Array(), "cloth": false}
	ties["uv2"].resize(points.size())
	ties["own"].resize(points.size() * 4)
	ties["up"].resize(points.size() * 4)
	if _is(part, "scarf") or _is(part, "tail"):
		ties["cloth"] = true
		_tie_chain(part, points, normals, ties)
	elif _is(part, "pilot"):
		_tie_pilot(points, ties)
	elif _is(part, "head"):
		_tie_bone(Bone.HEAD, points, ties)
	elif _is(part, "bell"):
		_tie_bone(Bone.BELL, points, ties)
	else:
		ties["cloth"] = _is(part, "wing_")
		_tie_wing(part, points, _note(part, "loose", 1.0 if ties["cloth"] else 0.0), ties)
	return ties


func _tie_bone(bone: Bone, points: PackedVector3Array, ties: Dictionary) -> void:
	for i in points.size():
		ties["uv2"][i] = Vector2.ZERO
		ties["own"][i * 4] = bone
		ties["own"][i * 4 + 1] = bone


## The hands stay on the bar while the body moves: the closer to the mark "grip", the stiller.
## Corners behind and below the middle of the body are legs.
func _tie_pilot(points: PackedVector3Array, ties: Dictionary) -> void:
	var reach := 0.3
	for p in points:
		if p.z > pilot_at.z or p.y < pilot_at.y:
			reach = maxf(reach, p.distance_to(pilot_at))
	for i in points.size():
		var p := points[i]
		var side := signf(p.x - pilot_at.x)
		var share := 1.0
		if _grip != Vector3.INF:
			var hand := Vector3(absf(_grip.x), _grip.y, _grip.z)
			share = smoothstep(0.08, 0.6, Vector3(absf(p.x), p.y, p.z).distance_to(hand))
		var behind := maxf(p.z - pilot_at.z, 0.0) + maxf(pilot_at.y - p.y, 0.0) - maxf(pilot_at.z - p.z, 0.0) - maxf(p.y - pilot_at.y, 0.0)
		ties["uv2"][i] = Vector2(0.0, side)
		ties["own"][i * 4] = Bone.FRAME
		ties["own"][i * 4 + 1] = Bone.BODY
		ties["own"][i * 4 + 2] = share
		ties["own"][i * 4 + 3] = clampf(behind / reach, 0.0, 1.0)


## Finds for every corner where it sits between tip and tip and between front and back edge.
func _tie_wing(part: MeshInstance3D, points: PackedVector3Array, loose: float, ties: Dictionary) -> void:
	const SLICES := 16
	var front: Array[Vector3] = []
	var back: Array[Vector3] = []
	var low := INF
	var high := -INF
	for p in points:
		low = minf(low, p.x)
		high = maxf(high, p.x)
	# A wing that stands upright runs from top to bottom instead of from front to back.
	var box := AABB(points[0], Vector3.ZERO)
	for p in points:
		box = box.expand(p)
	var depth := Vector3(0, 0, 1) if box.size.z > box.size.y * 0.35 else Vector3(0, -1, 0)
	if loose > 0.0:
		for i in SLICES:
			front.append(Vector3.INF)
			back.append(Vector3.INF)
		for p in points:
			# Corners also count for the slice next door, so that no slice stays empty.
			var x := (p.x - low) / maxf(high - low, 0.01) * (SLICES - 1)
			for k: int in [floori(x), ceili(x)]:
				if front[k] == Vector3.INF or p.dot(depth) < front[k].dot(depth):
					front[k] = p
				if back[k] == Vector3.INF or p.dot(depth) > back[k].dot(depth):
					back[k] = p
		for k in SLICES:
			if front[k] == Vector3.INF:
				var near := k
				while near > 0 and front[near] == Vector3.INF:
					near -= 1
				if front[near] == Vector3.INF:
					near = k
					while near < SLICES - 1 and front[near] == Vector3.INF:
						near += 1
				front[k] = front[near]
				back[k] = back[near]
	var bays := _note(part, "bays", 4.0)
	for i in points.size():
		var p := points[i]
		var c := 0.0
		var up := Vector3.UP
		var deep := 1.0
		if loose > 0.0:
			var x := (p.x - low) / maxf(high - low, 0.01) * (SLICES - 1)
			var k := mini(floori(x), SLICES - 2)
			var lead := front[k].lerp(front[k + 1], x - k)
			var trail := back[k].lerp(back[k + 1], x - k)
			deep = maxf((trail - lead).dot(depth), 0.05)
			c = clampf((p - lead).dot(depth) / deep, 0.0, 1.0)
			var o := maxi(k - 1, 0)
			var q := mini(k + 2, SLICES - 1)
			var span := (front[q] + back[q] - front[o] - back[o]) * 0.5
			up = (trail - lead).cross(span).normalized()
			if up.y + up.z * 0.6 < 0.0:
				up = -up
			if up == Vector3.ZERO:
				up = Vector3.UP
		ties["uv2"][i] = Vector2(1, 0)
		ties["own"][i * 4] = p.x / half_span
		ties["own"][i * 4 + 1] = c
		ties["own"][i * 4 + 2] = absf(p.x) / half_span * bays
		ties["own"][i * 4 + 3] = loose
		ties["up"][i * 4] = up.x
		ties["up"][i * 4 + 1] = up.y
		ties["up"][i * 4 + 2] = up.z
		ties["up"][i * 4 + 3] = deep


## A scarf or tail, modelled straight. It starts at its own origin and runs to its far end.
func _tie_chain(part: MeshInstance3D, points: PackedVector3Array, normals: PackedVector3Array, ties: Dictionary) -> void:
	var at := _place(part).origin
	var far := 0.01
	for p in points:
		far = maxf(far, p.distance_to(at))
	var end := Vector3.ZERO
	for p in points:
		if p.distance_to(at) > far * 0.9:
			end += (p - at).normalized()
	var along := end.normalized() if end.length() > 0.01 else Vector3.BACK
	var length := 0.1
	for p in points:
		length = maxf(length, (p - at).dot(along))
	var count := mini(clampi(int(length / LINK) + 1, 4, 14), MAX_LINKS - _links)
	if count < 3:
		problems.append("%s: too many scarves and tails, 47 links in all" % part.name)
		return _tie_bone(Bone.BODY, points, ties)
	var worn := _is(part, "scarf")
	chains.append({"first": _links, "count": count, "at": at, "bone": Bone.BODY if worn else Bone.FRAME, "length": length, "direction": along,
		"heavy": _note(part, "heavy", 0.14 if worn else 0.35), "wave": _note(part, "wave", 0.24 if worn else 0.14), "aside": _note(part, "aside", 0.18 if worn else 0.0)})
	var across := Vector3.UP.cross(along)
	across = across.normalized() if across.length() > 0.05 else Vector3.RIGHT
	var up := along.cross(across)
	for i in points.size():
		var p := points[i] - at
		var n := normals[i]
		ties["uv2"][i] = Vector2(2, 0)
		ties["own"][i * 4] = _links
		ties["own"][i * 4 + 1] = clampf(p.dot(along) / length, 0.0, 1.0) * (count - 1) * 0.999
		ties["own"][i * 4 + 2] = p.dot(across)
		ties["own"][i * 4 + 3] = p.dot(up)
		normals[i] = Vector3(n.dot(across), n.dot(up), n.dot(along))
	_links += count


func _finish(groups: Dictionary) -> void:
	mesh = ArrayMesh.new()
	var format := Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT | Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT
	for texture: Variant in groups:
		var group: Dictionary = groups[texture]
		var data := []
		data.resize(Mesh.ARRAY_MAX)
		data[Mesh.ARRAY_VERTEX] = group["at"]
		data[Mesh.ARRAY_NORMAL] = group["normal"]
		data[Mesh.ARRAY_TEX_UV] = group["uv"]
		data[Mesh.ARRAY_TEX_UV2] = group["uv2"]
		data[Mesh.ARRAY_COLOR] = group["color"]
		data[Mesh.ARRAY_CUSTOM0] = group["own"]
		data[Mesh.ARRAY_CUSTOM1] = group["up"]
		data[Mesh.ARRAY_INDEX] = group["index"]
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, data, [], {}, format)
		textures.append(texture)
	# Wings bend and scarves stream further than the mesh at rest.
	var reach := half_span * 1.3
	for link in chains:
		reach = maxf(reach, (link["at"] as Vector3).length() + float(link["length"]))
	mesh.custom_aabb = AABB(-Vector3.ONE * reach, Vector3.ONE * reach * 2.0)
	if triangles > 6000:
		problems.append("%d triangles, the limit is 6000" % triangles)
