class_name SkySoftKit
extends SkyKit
## SkyKit for the new look: the same things from the same dice, but stones and beams have round edges, and every
## corner says in UV.x what it is made of (look-guide.md, "kind").

const WOOD_KIND := 4.0
const STONE_KIND := 5.0
const LEAF_KIND := 6.0
const CLAY_KIND := 12.0


class SoftBag extends SkyKit.Bag:
	var wood: PackedInt32Array = [] ## from which corner on everything is wood, up to which, and so on
	var said: Array[PackedInt32Array] = [] ## [from which corner on, kind]: what everything is until the next one; -1: as its colour tells
	var earth: PackedInt32Array = [] ## from which corner on, up to which: trodden earth on snow, which keeps its colour and grows no moss

	var wild: PackedInt32Array = [] ## from which corner on, up to which: torn cloth, which cloth.gdshader lets fly further (UV.y below 0)

	func smooth(at: Array, ways: Array, colour: Color) -> void:
		v.append_array([at[0], at[1], at[2]])
		n.append_array([ways[0], ways[1], ways[2]])
		c.append_array([colour, colour, colour])

	func mesh() -> ArrayMesh:
		var uv: PackedVector2Array = []
		var part := 0
		var told := 0
		for i in c.size():
			while part < wood.size() and wood[part] <= i:
				part += 1
			while told < said.size() and said[told][0] <= i:
				told += 1
			if told > 0 and said[told - 1][1] >= 0:
				uv.append(Vector2(said[told - 1][1], 0.0))
				continue
			uv.append(Vector2(WOOD_KIND if part % 2 == 1 else kind_of(c[i]), 0.0))
		for k in range(0, earth.size() - 1, 2):
			for i in range(earth[k], earth[k + 1]):
				uv[i].x = CLAY_KIND
		for k in range(0, wild.size() - 1, 2):
			for i in range(wild[k], wild[k + 1]):
				uv[i].y = -2.0
		var arrays := []
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX] = v
		arrays[Mesh.ARRAY_NORMAL] = n
		arrays[Mesh.ARRAY_COLOR] = c
		arrays[Mesh.ARRAY_TEX_UV] = uv
		var made := ArrayMesh.new()
		if not v.is_empty():
			made.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		return made

	static func kind_of(colour: Color) -> float:
		if colour.h > 0.17 and colour.h < 0.45 and colour.s > 0.2:
			return LEAF_KIND
		return STONE_KIND if colour.s < 0.36 else WOOD_KIND


func _init() -> void:
	s = SoftBag.new()


func wooden(on: bool) -> void:
	var bag := s as SoftBag
	if (bag.wood.size() % 2 == 1) != on:
		bag.wood.append(bag.v.size())


func made_of(kind: int) -> void:
	(s as SoftBag).said.append(PackedInt32Array([s.v.size(), kind]))


func box(x: Transform3D, z: Vector3, k: Color, top := 1.0, wob := 0.0) -> void:
	var p: Array[Vector3] = []
	for y in 2:
		for q: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
			var t: float = top if y == 1 else 1.0
			var w := Vector3(r.randf_range(-wob, wob), 0, r.randf_range(-wob, wob)) if y == 1 else Vector3.ZERO
			p.append(x * (Vector3(q.x * z.x * 0.5 * t, y * z.y, q.y * z.z * 0.5 * t) + w))
	var least := minf(z.x, minf(z.y, z.z))
	block(p, clampf(least * 0.2, 0.03, 0.22), k)


## A block from its corners: four below, then the four above them. Its edges are `round_` metres round; the light
## bends over them, as a corner takes the direction of the side it belongs to.
## `unseen`: numbers of SIDES that lie against rock or other stones. Nothing is made for them.
func block(p: Array[Vector3], round_: float, k: Color, unseen: Array = []) -> void:
	const SIDES := [[4, 5, 6, 7], [3, 2, 1, 0], [0, 1, 5, 4], [1, 2, 6, 5], [2, 3, 7, 6], [3, 0, 4, 7]]
	var bag := s as SoftBag
	var middle := Vector3.ZERO
	for one in p:
		middle += one / 8.0
	var ways: Array[Vector3] = []
	var held: Array[Dictionary] = [] # side -> corner -> where that side ends
	for side: Array in SIDES:
		var a := p[side[0]]
		var b := p[side[1]]
		var c_ := p[side[2]]
		var d := p[side[3]]
		var way := (c_ - a).cross(d - b).normalized()
		if way.dot((a + b + c_ + d) * 0.25 - middle) < 0.0:
			way = -way
		ways.append(way)
		var ends := {}
		for i in 4:
			var here := p[side[i]]
			var on := here
			for turn: int in [1, 3]: # away from the edge on the other hand, if anybody sees what lies beyond it
				var beyond: int = side[(i + 4 - turn) % 4]
				if unseen.any(func(j: int) -> bool: return SIDES[j] != side and side[i] in SIDES[j] and beyond in SIDES[j]):
					continue
				var along := p[side[(i + turn) % 4]] - here
				on += along.normalized() * minf(round_, along.length() * 0.4)
			ends[side[i]] = on
		held.append(ends)
		if held.size() - 1 in unseen:
			continue
		_face(bag, [ends[side[0]], ends[side[1]], ends[side[2]]], [way, way, way], way, k)
		_face(bag, [ends[side[0]], ends[side[2]], ends[side[3]]], [way, way, way], way, k)
	for i in 6: # the edges
		if i == 1 or i in unseen: # what lies on the ground needs none
			continue
		for j in range(i + 1, 6):
			if j == 1 or j in unseen:
				continue
			var shared: Array = SIDES[i].filter(func(one: int) -> bool: return one in SIDES[j])
			if shared.size() != 2:
				continue
			var out := ways[i] + ways[j]
			var q: Array = [held[i][shared[0]], held[i][shared[1]], held[j][shared[1]], held[j][shared[0]]]
			_face(bag, [q[0], q[1], q[2]], [ways[i], ways[i], ways[j]], out, k)
			_face(bag, [q[0], q[2], q[3]], [ways[i], ways[j], ways[j]], out, k)
	for corner in range(4, 8):
		var at: Array = []
		var turned: Array = []
		var out := Vector3.ZERO
		for i in 6:
			if held[i].has(corner) and i not in unseen:
				at.append(held[i][corner])
				turned.append(ways[i])
				out += ways[i]
		if at.size() == 3:
			_face(bag, at, turned, out, k)


func _face(bag: SoftBag, at: Array, turned: Array, out: Vector3, k: Color) -> void:
	var way := (at[2] - at[0] as Vector3).cross(at[1] - at[0])
	if way.length_squared() < 1e-10:
		return
	if way.dot(out) < 0.0:
		bag.smooth([at[0], at[2], at[1]], [turned[0], turned[2], turned[1]], k)
	else:
		bag.smooth(at, turned, k)
