class_name KiteMesh
extends RefCounted
## Reads an imported kite (glTF with named parts) and makes one mesh that kite.gdshader can bend.
## The rules for the file are at the top of kite_model.gd. Each file is read once and then shared.

enum Bone { FRAME, BODY, HEAD, BELL }

## Size of every kite against its file; people keep their own. 1.0 is the old size, with Tam's wings 6.8 m wide.
const SIZE := 2.0 / 3.0
const MAX_LINKS := 47
## Legs of pilots who lie in flight, so that they can stand on a deck. By file, in its own metres: for the leg at -x and
## the one at +x, as the file is turned in flight, [knee y, knee z, ankle y, ankle z, turn of the knee, of the ankle].
const LEGS := {"tam_pilot": [[-0.12, -0.35, 0.07, -0.68, 0.77, 0.88], [-0.11, -0.36, 0.02, -0.71, 0.59, 0.89]],
	"barnaby_pilot": [[-0.10, -0.39, 0.07, -0.71, 0.80, 0.985], [-0.11, -0.40, 0.01, -0.74, 0.68, 0.95]],
	"vesna_pilot": [[-0.13, -0.42, -0.145, -0.80, 0.28, 0.80], [-0.12, -0.42, -0.13, -0.81, 0.27, 0.80]],
	"fergus_pilot": [[-0.15, -0.38, -0.14, -0.77, 0.13, 0.75], [-0.12, -0.39, -0.12, -0.78, 0.12, 0.75]]}
## Pilots whose neck bends inside the collar: its foot stays with the body when the head turns, as it does by 65 degrees on a deck.
const NECKS: Array[String] = ["vesna_pilot", "barnaby_pilot", "fergus_pilot"]
## A deck is this far below a kite's middle: RADIUS in flight/kite.gd.
const DECK := 1.5
## Parts that belong to the pilot and not to the kite.
const PERSON: Array[String] = ["pilot", "head", "scarf"]
## Metres from link to link of a scarf, and of a tail, which is narrower and bends more sharply.
const LINK := 0.36
const LINK_TAIL := 0.14
## Thickness of ink on a pilot and on the head, as a share of the kite's.
const FINE := 0.6
const FINE_HEAD := 0.45
## A rival's medals and laces, shorter than this in metres, get no outline of their own: nobody sees it. Hair needs it.
const SMALL := 0.08
## The same as FINE for thin ropes, or they look like poles.
const FINE_ROPE := 0.35

## Parts that hang and stream: {"first", "count", "at", "bone", "length", "direction", "heavy", "wave", "bias"}.
var chains: Array[Dictionary] = []
## Texture (or null) of each surface of `mesh`.
var textures: Array[Texture2D] = []
var mesh: ArrayMesh
## The ink, see anime.gd: outline and inner lines. `lines` may be null.
var outline: ArrayMesh
var lines: ArrayMesh
var half_span := 4.0
var triangles := 0
## Rest places in kite space, metres.
var pilot_at := Vector3.ZERO
var head_at := Vector3.ZERO
var bell_at := Vector3.ZERO
var mast_at := Vector3(0, 0.5, 0)
var tips: Array[Vector3] = []
var has_head := false
## How far the pilot's back is from upright, hips to neck, radians. 0 for one who hangs or stands.
var lies := 0.0
## How far the body moves up or down until the soles stand on a deck.
var stands := 0.0
## For the shader, see kite_bend.gdshaderinc.
var joints := PackedVector4Array([Vector4.ZERO, Vector4.ZERO])
var turns := Vector4.ZERO
## The pilot's own file has `far_` parts.
var has_far := false
## What is wrong with the file, in words for whoever modelled it.
var problems: PackedStringArray = []

var _links := 0
var _legs: Array = []
var _sole := INF
var _turn := Transform3D.IDENTITY
## Set while a kite's own file is read: brings a pilot in that file, unscaled, to the scaled bar.
var _aboard: Variant = null
var _root: Node3D
var _grip := Vector3.INF
var _tint := Color.WHITE
var _slim := false
var _bends_neck := false

static var _made: Dictionary = {}


## `pilot_path`: a file with a pilot of its own, who then takes the place of the one in the kite's file.
## `far`: with that pilot's `far_` parts. `tint`: over the kite's own colours, not the pilot's.
static func of(path: String, pilot_path := "", far := false, tint := Color.WHITE) -> KiteMesh:
	var key := path + pilot_path + ("far" if far else "") + tint.to_html()
	if not _made.has(key):
		var root := (load(path) as PackedScene).instantiate() as Node3D
		var pilot: Node3D = (load(pilot_path) as PackedScene).instantiate() if pilot_path != "" else null
		_made[key] = KiteMesh.new(root, pilot, far, pilot_path.get_file().get_basename(), tint)
		root.free()
		if pilot != null:
			pilot.free()
	return _made[key]


func _init(root: Node3D, pilot: Node3D = null, far := false, pilot_name := "", tint := Color.WHITE) -> void:
	_root = root
	_tint = tint
	_legs = LEGS.get(pilot_name, [])
	_slim = pilot != null and pilot_name != "tam_pilot"
	_bends_neck = pilot_name in NECKS
	var parts := _parts_of(root)
	_turn = Transform3D(Basis.from_scale(Vector3.ONE * SIZE), Vector3.ZERO)
	_find_places(parts, pilot == null)
	var groups: Dictionary = {}
	for part in parts:
		if pilot == null or not PERSON.any(func(name: String) -> bool: return _is(part, name)):
			_add(part, groups)
	_tint = Color.WHITE
	if pilot != null:
		_seat(pilot, groups, far)
	_finish(groups)


func _parts_of(root: Node3D, far := false) -> Array[MeshInstance3D]:
	var parts: Array[MeshInstance3D] = []
	for node: Node in root.find_children("*", "MeshInstance3D", true, false):
		if String(node.name).to_lower().begins_with("far_") == far:
			parts.append(node)
	return parts


## Hangs a pilot from another file under this kite: the closed hands go to the bar.
func _seat(pilot: Node3D, groups: Dictionary, far: bool) -> void:
	var bar := Vector3(0.0, _grip.y, _grip.z) if _grip != Vector3.INF else pilot_at
	_root = pilot
	_aboard = null
	_turn = Transform3D(Basis(Vector3.UP, PI), Vector3.ZERO)
	var left := _mark("grip_l", Vector3.INF)
	var right := _mark("grip_r", Vector3.INF)
	if left == Vector3.INF or right == Vector3.INF:
		problems.append("the pilot has no grip_l and grip_r")
	else:
		_grip = (left + right) * 0.5
		_turn.origin = bar - _grip
		_grip = right + _turn.origin
	var parts := _parts_of(pilot, far)
	has_far = not _parts_of(pilot, true).is_empty()
	for part in parts:
		if _is(part, "pilot"):
			pilot_at = _place(part).origin
		elif _is(part, "head"):
			head_at = _place(part).origin
			has_head = true
	var back := head_at - pilot_at
	lies = atan2(-back.z, back.y) if has_head else 0.0
	if lies < 0.8:
		lies = 0.0
	for i in _legs.size():
		var leg: Array = _legs[i]
		var knee := _turn * Vector3(0, leg[0], leg[1])
		var ankle := _turn * Vector3(0, leg[2], leg[3])
		joints[i] = Vector4(knee.y, knee.z, ankle.y, ankle.z)
		turns[i * 2] = leg[4]
		turns[i * 2 + 1] = leg[5]
	for part in parts:
		_add(part, groups, _is(part, "bell"))
	if _sole < INF:
		stands = -DECK - _sole


## glTF from Blender faces +Z when it was modelled facing the screen. Kites fly towards -Z,
## so a pilot's left wing on the right side means: turn it round.
func _find_places(parts: Array[MeshInstance3D], manned: bool) -> void:
	for wanted: String in ["wing_l", "wing_r", "pilot", "bell"]:
		if (manned or wanted != "pilot") and not parts.any(func(p: MeshInstance3D) -> bool: return _is(p, wanted)):
			problems.append("part %s is missing" % wanted)
	for part in parts:
		if _is(part, "wing_l") and (_place(part) * part.get_aabb()).get_center().x > 0.0:
			_turn = Transform3D(Basis(Vector3.UP, PI).scaled(Vector3.ONE * SIZE), Vector3.ZERO)
			break
	_grip = _mark("grip", Vector3.INF)
	var move := Vector3.ZERO
	if _grip != Vector3.INF:
		move = Vector3(0.0, _grip.y, _grip.z) * (1.0 - 1.0 / SIZE)
		if manned:
			_grip = _grip / SIZE + move
	_aboard = Transform3D(_turn.basis.orthonormalized(), move)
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
	tips = [_mark("tip_l", Vector3(-half_span, wing_box.get_center().y, wing_box.get_center().z)), _mark("tip_r", Vector3(half_span, wing_box.get_center().y, wing_box.get_center().z))]
	if half_span < 1.2 or half_span > 6.0:
		problems.append("the wings reach %.1f m from the middle, expected 1.5 to 5" % half_span)


func _is(node: Node, part: String) -> bool:
	return String(node.name).to_lower().trim_prefix("far_").begins_with(part)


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
	if _aboard != null and PERSON.any(func(name: String) -> bool: return _is(node, name)):
		return (_aboard as Transform3D) * place
	return _turn * place


## Blender's custom properties, when the file was exported with them.
func _note(part: Node, key: String, otherwise: float) -> float:
	var notes: Variant = part.get_meta("extras", {})
	return float(notes[key]) if notes is Dictionary and notes.has(key) else otherwise


## `worn`: goes wherever the body goes, such as a bell on a cord.
func _add(part: MeshInstance3D, groups: Dictionary, worn := false, inked := true) -> void:
	var place := _place(part)
	var turn := place.basis.inverse().transposed()
	# The whole part first, because lines and outline run on from one material to the next.
	var points := PackedVector3Array()
	var normals := PackedVector3Array()
	var tones := PackedColorArray()
	var index := PackedInt32Array()
	# Bay and depth on the wing, when the file says them.
	var given := PackedVector2Array()
	var pieces: Array[Dictionary] = []
	for surface in part.mesh.get_surface_count():
		var from := part.mesh.surface_get_arrays(surface)
		var material := part.get_active_material(surface) as BaseMaterial3D
		var plain := material.albedo_color if material != null else Color.WHITE
		var start := points.size()
		var own: PackedVector3Array = from[Mesh.ARRAY_VERTEX]
		var own_normals: PackedVector3Array = from[Mesh.ARRAY_NORMAL]
		var uvs: PackedVector2Array = from[Mesh.ARRAY_TEX_UV] if from[Mesh.ARRAY_TEX_UV] != null else PackedVector2Array()
		var colors: PackedColorArray = from[Mesh.ARRAY_COLOR] if from[Mesh.ARRAY_COLOR] != null else PackedColorArray()
		if from[Mesh.ARRAY_TEX_UV2] != null:
			given.append_array(from[Mesh.ARRAY_TEX_UV2])
		var own_index: PackedInt32Array = from[Mesh.ARRAY_INDEX] if from[Mesh.ARRAY_INDEX] != null else PackedInt32Array(range(own.size()))
		for i in own.size():
			points.append(place * own[i])
			normals.append((turn * own_normals[i]).normalized())
			# From here on COLOR is a screen colour. In a glTF file vertex colours are light.
			var tone := plain
			if not colors.is_empty():
				tone = Color(colors[i].linear_to_srgb() * plain, colors[i].a)
			tones.append(tone * _tint)
		for i in own_index:
			index.append(start + i)
		if uvs.is_empty():
			uvs.resize(own.size())
		pieces.append({"start": start, "count": own.size(), "uv": uvs, "index": own_index, "texture": material.albedo_texture if material != null else null})
	# Before _ties, which turns the normals of scarves and tails into the chain's own directions.
	var ink := AnimeLook.trace(points, normals, tones, index, SMALL if _slim and _is(part, "pilot") else 0.0) if inked else {}
	var ties := _ties(part, points, normals, worn, given)
	for piece in pieces:
		var start: int = piece["start"]
		var end: int = start + int(piece["count"])
		var group := _group(groups, piece["texture"])
		var base: int = group["at"].size()
		group["at"].append_array(points.slice(start, end))
		group["normal"].append_array(normals.slice(start, end))
		group["uv"].append_array(piece["uv"])
		group["uv2"].append_array(ties["uv2"].slice(start, end))
		group["color"].append_array(tones.slice(start, end))
		group["own"].append_array(ties["own"].slice(start * 4, end * 4))
		group["up"].append_array(ties["up"].slice(start * 4, end * 4))
		for i: int in piece["index"]:
			group["index"].append(base + i)
	triangles += index.size() / 3
	if not inked:
		return
	var hull := _group(groups, &"outline")
	var first: int = hull["at"].size()
	hull["at"].append_array(points)
	for way: Vector3 in ink["out"]:
		hull["normal"].append(ties["frame"] * way)
	hull["uv2"].append_array(ties["uv2"])
	# A pilot is small on the screen: ink as thick as the kite's would fill the hair.
	var fine := 1.0
	if worn or PERSON.any(func(name: String) -> bool: return _is(part, name)):
		fine = FINE_HEAD if _is(part, "head") else FINE
	elif _is(part, "rope"):
		fine = FINE_ROPE
	for tone: Color in ink["color"]:
		hull["color"].append(Color(tone, tone.a * fine))
	hull["own"].append_array(ties["own"])
	hull["up"].append_array(ties["up"])
	for i: int in ink["hull"]:
		hull["index"].append(first + i)
	var strips := _group(groups, &"lines")
	first = strips["at"].size()
	var ways: PackedVector3Array = ink["line_way"]
	var number := 0
	for i: int in ink["line_from"]:
		strips["at"].append(points[i])
		strips["normal"].append(ties["frame"] * ways[number])
		strips["uv2"].append(ties["uv2"][i])
		for k in 4:
			strips["own"].append(ties["own"][i * 4 + k])
			strips["up"].append(ties["up"][i * 4 + k])
		number += 1
	strips["uv"].append_array(ink["line_corner"])
	for tone: Color in ink["line_color"]:
		strips["color"].append(Color(tone, tone.a * fine))
	for i: int in ink["line_index"]:
		strips["index"].append(first + i)


func _group(groups: Dictionary, key: Variant) -> Dictionary:
	if not groups.has(key):
		groups[key] = {"at": PackedVector3Array(), "normal": PackedVector3Array(), "uv": PackedVector2Array(), "uv2": PackedVector2Array(),
			"color": PackedColorArray(), "own": PackedFloat32Array(), "up": PackedFloat32Array(), "index": PackedInt32Array()}
	return groups[key]


## What each corner is tied to, from the name of its part. `frame` turns directions into what the shader expects.
func _ties(part: MeshInstance3D, points: PackedVector3Array, normals: PackedVector3Array, worn: bool, given: PackedVector2Array) -> Dictionary:
	var ties := {"uv2": PackedVector2Array(), "own": PackedFloat32Array(), "up": PackedFloat32Array(), "frame": Basis.IDENTITY}
	ties["uv2"].resize(points.size())
	ties["own"].resize(points.size() * 4)
	ties["up"].resize(points.size() * 4)
	if worn:
		_tie_bone(Bone.BODY, points, ties)
	elif _is(part, "scarf") or _is(part, "tail"):
		_tie_chain(part, points, normals, ties)
	elif _is(part, "pilot"):
		_tie_pilot(points, ties)
	elif _is(part, "head"):
		_tie_bone(Bone.HEAD, points, ties)
		if _bends_neck:
			_tie_neck(points, ties)
	elif _is(part, "bell"):
		_tie_bone(Bone.BELL, points, ties)
	else:
		_tie_wing(part, points, _note(part, "loose", 1.0 if _is(part, "wing_") else 0.0), ties, given)
	return ties


func _tie_bone(bone: Bone, points: PackedVector3Array, ties: Dictionary) -> void:
	for i in points.size():
		ties["uv2"][i] = Vector2.ZERO
		ties["own"][i * 4] = bone
		ties["own"][i * 4 + 1] = bone


## The foot of the neck, below the mark of the head and close to the line of the back, goes with the body.
func _tie_neck(points: PackedVector3Array, ties: Dictionary) -> void:
	var up := (head_at - pilot_at).normalized()
	for i in points.size():
		var from := points[i] - head_at
		var high := from.dot(up)
		ties["own"][i * 4] = Bone.BODY
		ties["own"][i * 4 + 2] = maxf(smoothstep(-0.05, 0.02, high), smoothstep(0.08, 0.11, (from - up * high).length()))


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
		if not _legs.is_empty():
			_tie_leg(i, p, 0 if side < 0.0 else 1, ties)


## Which share of the turns of knee and ankle this corner takes, and how low it gets when they are turned.
func _tie_leg(i: int, p: Vector3, foot: int, ties: Dictionary) -> void:
	var knee := Vector2(joints[foot].x, joints[foot].y)
	var ankle := Vector2(joints[foot].z, joints[foot].w)
	var at := Vector2(p.y, p.z)
	var knee_share := smoothstep(-0.07, 0.07, p.z - knee.y)
	var ankle_share := smoothstep(-0.05, 0.05, (at - ankle).dot((ankle - knee).normalized()))
	ties["up"][i * 4] = knee_share
	ties["up"][i * 4 + 1] = ankle_share
	if knee_share < 1.0:
		return
	# Vector2(y, z) turns here just as the shader turns it.
	at = ankle + (at - ankle).rotated(turns[foot * 2 + 1] * ankle_share)
	at = knee + (at - knee).rotated(turns[foot * 2])
	var hips := Vector2(pilot_at.y, pilot_at.z)
	_sole = minf(_sole, (hips + (at - hips).rotated(lies)).x)


## Finds for every corner where it sits between tip and tip and between front and back edge.
func _tie_wing(part: MeshInstance3D, points: PackedVector3Array, loose: float, ties: Dictionary, given: PackedVector2Array) -> void:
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
	var told := given.size() == points.size()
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
		ties["own"][i * 4 + 1] = given[i].y if told else c
		ties["own"][i * 4 + 2] = given[i].x if told else absf(p.x) / half_span * bays
		# Below 0: a rope, which hangs through on the inner side of a turn. 1 in its middle.
		ties["own"][i * 4 + 3] = -given[i].x if told and _is(part, "rope") else loose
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
	var worn := _is(part, "scarf")
	var count := mini(clampi(int(length / (LINK if worn else LINK_TAIL)) + 1, 4, 14 if worn else 12), MAX_LINKS - _links)
	if count < 3:
		problems.append("%s: too many scarves and tails, 47 links in all" % part.name)
		return _tie_bone(Bone.BODY, points, ties)
	chains.append({"first": _links, "count": count, "at": at, "bone": Bone.BODY if worn else Bone.FRAME, "length": length, "direction": along,
		"heavy": _note(part, "heavy", -0.3 if worn else 0.35), "wave": _note(part, "wave", 0.24) if worn else _note(part, "wave", 0.14) * SIZE, "aside": _note(part, "aside", 0.75 if worn else 0.0)})
	var across := Vector3.UP.cross(along)
	across = across.normalized() if across.length() > 0.05 else Vector3.RIGHT
	var up := along.cross(across)
	ties["frame"] = Basis(across, up, along).transposed()
	for i in points.size():
		var p := points[i] - at
		var n := normals[i]
		ties["uv2"][i] = Vector2(2, _links + count - 1)
		ties["own"][i * 4] = _links
		ties["own"][i * 4 + 1] = clampf(p.dot(along) / length, 0.0, 1.0) * (count - 1) * 0.999
		ties["own"][i * 4 + 2] = p.dot(across)
		ties["own"][i * 4 + 3] = p.dot(up)
		normals[i] = Vector3(n.dot(across), n.dot(up), n.dot(along))
	_links += count


func _finish(groups: Dictionary) -> void:
	mesh = ArrayMesh.new()
	outline = ArrayMesh.new()
	var format := Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT | Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT
	for key: Variant in groups:
		var group: Dictionary = groups[key]
		if group["at"].is_empty():
			continue
		var data := []
		data.resize(Mesh.ARRAY_MAX)
		data[Mesh.ARRAY_VERTEX] = group["at"]
		data[Mesh.ARRAY_NORMAL] = group["normal"]
		if not group["uv"].is_empty():
			data[Mesh.ARRAY_TEX_UV] = group["uv"]
		data[Mesh.ARRAY_TEX_UV2] = group["uv2"]
		data[Mesh.ARRAY_COLOR] = group["color"]
		data[Mesh.ARRAY_CUSTOM0] = group["own"]
		data[Mesh.ARRAY_CUSTOM1] = group["up"]
		data[Mesh.ARRAY_INDEX] = group["index"]
		var to := mesh
		if key is StringName and key == &"outline":
			to = outline
		elif key is StringName:
			lines = ArrayMesh.new()
			to = lines
		else:
			textures.append(key)
		to.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, data, [], {}, format)
	# Wings bend and scarves stream further than the mesh at rest.
	var reach := half_span * 1.3
	for link in chains:
		reach = maxf(reach, (link["at"] as Vector3).length() + float(link["length"]))
	for one: ArrayMesh in [mesh, outline, lines]:
		if one != null:
			one.custom_aabb = AABB(-Vector3.ONE * reach, Vector3.ONE * reach * 2.0)
	if triangles > 37500:
		problems.append("%d triangles, the limit is 30000 for a pilot and 7500 for a kite" % triangles)
