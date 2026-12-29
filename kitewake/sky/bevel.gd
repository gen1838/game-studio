class_name RockBevel
extends RefCounted
## Breaks the outer edges of a rock that is cut in sharp planes (RockMesher.lighter): the planes stay where they are and
## as flat as they are, and one strip lies over each edge, on which the light bends from one plane to the other. The
## inner edges, under a ledge and in a joint, stay sharp and dark. No corner moves farther than about `wide` metres.

## `most`: so many triangles for the broken edges; the corners between them take about as many again. The longest edges come first, and those below `eye` metres count double.
static func of(mesh: ArrayMesh, wide: float, most: int, eye: float) -> ArrayMesh:
	var arrays := mesh.surface_get_arrays(0)
	var at: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var ways: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	var colours: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
	var tri: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	var spot: Dictionary[Vector3i, int] = {} # corners of several planes in one place
	var place: PackedInt32Array = []
	for one in at:
		var name := Vector3i((one * 200.0).round())
		if not spot.has(name):
			spot[name] = spot.size()
		place.append(spot[name])
	var flat: PackedVector3Array = [] # which way each triangle looks
	var half: Dictionary[Vector2i, int] = {} # from place to place -> the triangle's corner it starts at
	var still: Dictionary[int, bool] = {} # places that stay where they are
	for i in range(0, tri.size(), 3):
		flat.append((at[tri[i + 2]] - at[tri[i]]).cross(at[tri[i + 1]] - at[tri[i]]).normalized())
		for k in 3:
			var way := Vector2i(place[tri[i + k]], place[tri[i + (k + 1) % 3]])
			if half.has(way): # two parts of the rock touch along this edge: nobody can say which planes belong together
				still[way.x] = true
				still[way.y] = true
			half[way] = i + k
	for one in half:
		if not half.has(Vector2i(one.y, one.x)):
			still[one.x] = true
			still[one.y] = true
	var edges: Array[Array] = [] # [how much it counts, corner in one triangle, corner in the other, whether it is broken]
	for one in half:
		var back := Vector2i(one.y, one.x)
		if one.x > one.y or not half.has(back):
			continue
		var a := half[one]
		var b := half[back]
		if tri[a] == tri[_next(b)] and tri[_next(a)] == tri[b]:
			continue # one bent plane
		var p := at[tri[a]]
		var long := p.distance_to(at[tri[_next(a)]])
		var outer := (at[tri[_next(_next(b))]] - p).dot(flat[a / 3]) < -0.02
		var sharp := flat[a / 3].dot(flat[b / 3]) < 0.82
		edges.append([(long * (2.0 if p.y < eye else 1.0)) if outer and sharp and long > 0.35 else 0.0, a, b, false])
	edges.sort_custom(func(x: Array, y: Array) -> bool: return x[0] > y[0])
	var pull: Dictionary[int, Array] = {} # corner -> the ways it has to go from its edges
	for i in mini(edges.size(), most / 3):
		if edges[i][0] <= 0.0:
			break
		for from: int in [edges[i][1], edges[i][2]]:
			var along := (at[tri[_next(from)]] - at[tri[from]]).normalized()
			var into := along.cross(flat[from / 3]).normalized()
			if into.dot(at[tri[_next(_next(from))]] - at[tri[from]]) < 0.0:
				into = -into
			for corner: int in [tri[from], tri[_next(from)]]:
				pull.get_or_add(corner, []).append(into)
	var least: PackedFloat32Array = [] # the shortest edge at a corner
	least.resize(at.size())
	least.fill(1e9)
	for i in tri.size():
		var long := at[tri[i]].distance_to(at[tri[_next(i)]])
		least[tri[i]] = minf(least[tri[i]], long)
		least[tri[_next(i)]] = minf(least[tri[_next(i)]], long)
	var go: PackedVector3Array = []
	go.resize(at.size())
	for corner in pull:
		var sum := Vector3.ZERO
		for into: Vector3 in pull[corner]:
			sum += into
		if sum.length() < 0.2 or still.has(place[corner]):
			continue
		sum = sum.normalized()
		var tight := 1.0
		for into: Vector3 in pull[corner]:
			tight = minf(tight, into.dot(sum))
		go[corner] = sum * minf(minf(wide / maxf(tight, 0.5), wide * 1.1), least[corner] * 0.38)
	for turn in 6: # no triangle may turn over
		var good := true
		for i in range(0, tri.size(), 3):
			var a := at[tri[i]] + go[tri[i]]
			var now := (at[tri[i + 2]] + go[tri[i + 2]] - a).cross(at[tri[i + 1]] + go[tri[i + 1]] - a)
			if now.normalized().dot(flat[i / 3]) < 0.5:
				good = false
				for k in 3:
					go[tri[i + k]] *= 0.0 if turn == 5 else 0.5
		if good:
			break
	for i in at.size():
		at[i] += go[i]
	var round_: Dictionary[int, Dictionary] = {} # place -> from one plane's corner to the next
	for edge in edges:
		var a := tri[edge[1]]
		var b := tri[_next(edge[1])]
		var c := tri[edge[2]] # at b's place
		var d := tri[_next(edge[2])] # at a's place
		# Also where nothing has moved: a hole's rim must be told all the way round.
		if a != d:
			(round_.get_or_add(place[a], {}) as Dictionary).get_or_add(d, []).append(a)
		if b != c:
			(round_.get_or_add(place[b], {}) as Dictionary).get_or_add(b, []).append(c)
		if go[a] == Vector3.ZERO and go[b] == Vector3.ZERO and go[c] == Vector3.ZERO and go[d] == Vector3.ZERO:
			continue
		_add(tri, at, b, a, d)
		_add(tri, at, b, d, c)
	for one in round_: # the holes where several strips meet
		var next: Dictionary = round_[one]
		while not next.is_empty():
			var loop: Array[int] = [next.keys()[0]]
			while next.has(loop[-1]):
				var here := loop[-1]
				var to: int = next[here].pop_back()
				if next[here].is_empty():
					next.erase(here)
				if to == loop[0]:
					break
				loop.append(to)
			for i in range(1, loop.size() - 1):
				_add(tri, at, loop[0], loop[i], loop[i + 1])
	var out := []
	out.resize(Mesh.ARRAY_MAX)
	out[Mesh.ARRAY_VERTEX] = at
	out[Mesh.ARRAY_NORMAL] = ways
	out[Mesh.ARRAY_COLOR] = colours
	out[Mesh.ARRAY_INDEX] = tri
	var made := ArrayMesh.new()
	made.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, out, [], {}, Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES)
	return made


static func _next(corner: int) -> int:
	return corner - 2 if corner % 3 == 2 else corner + 1


static func _add(tri: PackedInt32Array, at: PackedVector3Array, a: int, b: int, c: int) -> void:
	if a != b and b != c and a != c and (at[b] - at[a]).cross(at[c] - at[a]).length_squared() > 1e-8:
		tri.append(a)
		tri.append(b)
		tri.append(c)
