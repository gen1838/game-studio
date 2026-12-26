class_name RockMesher
extends RefCounted
## Turns a distance function into a smooth mesh (surface nets). Vertex colours hold what the rock shader
## needs: r baked shade, g worn edges, b limewash, a grass allowed. Used by sky/make/bake.mjs, not in flight.

const B := 8
var f: Callable
var tint: Callable
var lo: Vector3
var h: float
var nx: int; var ny: int; var nz: int
var bx: int; var by: int; var bz: int
var res: Array = []
var g: PackedFloat32Array
var V: PackedVector3Array
var N: PackedVector3Array
var C: Array = []
var reach := 1.0
var sh := 1.0
var sharp := false
var at_cell := PackedInt32Array()
var moved: Array = []

func _block(i: int) -> void:
	var x0 := (i % bx) * B; var y0 := ((i / bx) % by) * B; var z0 := (i / (bx * by)) * B
	var c := lo + Vector3(x0 + B * 0.5, y0 + B * 0.5, z0 + B * 0.5) * h
	var d: float = f.call(c)
	if absf(d) > h * B * 1.1 * reach + 3.0:
		res[i] = d; return
	var a := PackedFloat32Array(); a.resize(B * B * B)
	const H := B / 2
	for part in 8: # the same question once more for each eighth: most of them need no closer look
		var x1 := (part & 1) * H; var y1 := ((part >> 1) & 1) * H; var z1 := (part >> 2) * H
		var middle: float = f.call(lo + Vector3(x0 + x1 + H * 0.5, y0 + y1 + H * 0.5, z0 + z1 + H * 0.5) * h)
		var plain := absf(middle) > h * H * 1.1 * reach + 3.0
		for z in range(z1, z1 + H):
			for y in range(y1, y1 + H):
				for x in range(x1, x1 + H):
					a[x + B * (y + B * z)] = middle if plain else f.call(lo + Vector3(x0 + x, y0 + y, z0 + z) * h)
	res[i] = a

func _shade(j: int) -> void:
	var out := PackedColorArray()
	for i in range(j * 512, mini(V.size(), j * 512 + 512)):
		var p := V[i]; var n := N[i]
		var ao := 0.0
		ao += clampf(f.call(p + n * 2.0 * sh) / (2.0 * sh), 0, 1) * 0.3
		ao += clampf(f.call(p + n * 6.0 * sh) / (6.0 * sh), 0, 1) * 0.35
		ao += clampf(f.call(p + n * 16.0 * sh) / (16.0 * sh), 0, 1) * 0.35
		var wear := clampf(1.0 + f.call(p - n * 2.2 * sh) / (2.2 * sh), 0, 1)
		var t: Vector3 = tint.call(p, n) # x = limewash, y = grass allowed, z = light
		out.append(Color(ao * t.z, wear, t.x, t.y))
	C[j] = out

func build(fn: Callable, tn: Callable, a: Vector3, b: Vector3, cell: float, r := 1.0, shade := 1.0) -> ArrayMesh:
	f = fn; tint = tn; lo = a; h = cell; reach = r; sh = shade
	bx = ceili((b.x - a.x) / (h * B)); by = ceili((b.y - a.y) / (h * B)); bz = ceili((b.z - a.z) / (h * B))
	nx = bx * B; ny = by * B; nz = bz * B
	res.resize(bx * by * bz)
	WorkerThreadPool.wait_for_group_task_completion(WorkerThreadPool.add_group_task(_block, res.size(), 3, true))
	g.resize(nx * ny * nz)
	for i in res.size():
		var x0 := (i % bx) * B; var y0 := ((i / bx) % by) * B; var z0 := (i / (bx * by)) * B
		var solid: bool = res[i] is float
		var k := 0
		for z in B:
			for y in B:
				var o := x0 + nx * (y0 + y + ny * (z0 + z))
				for x in B:
					g[o + x] = res[i] if solid else res[i][k]
					k += 1
	var id := {}
	var sx := 1; var sy := nx; var sz := nx * ny
	var tri := PackedInt32Array()
	# Vertices
	for i in res.size():
		var near: bool = not (res[i] is float)
		if not near:
			continue
		var x0 := (i % bx) * B; var y0 := ((i / bx) % by) * B; var z0 := (i / (bx * by)) * B
		for z in range(maxi(z0 - 1, 0), mini(z0 + B, nz - 1)):
			for y in range(maxi(y0 - 1, 0), mini(y0 + B, ny - 1)):
				for x in range(maxi(x0 - 1, 0), mini(x0 + B, nx - 1)):
					var o := x + sy * y + sz * z
					var d0 := g[o]; var d1 := g[o + sx]; var d2 := g[o + sy]; var d3 := g[o + sx + sy]
					var d4 := g[o + sz]; var d5 := g[o + sx + sz]; var d6 := g[o + sy + sz]; var d7 := g[o + sx + sy + sz]
					var m := int(d0 < 0) + int(d1 < 0) + int(d2 < 0) + int(d3 < 0) + int(d4 < 0) + int(d5 < 0) + int(d6 < 0) + int(d7 < 0)
					if m == 0 or m == 8 or id.has(o):
						continue
					var p := Vector3.ZERO; var c := 0
					if (d0 < 0) != (d1 < 0): p += Vector3(d0 / (d0 - d1), 0, 0); c += 1
					if (d2 < 0) != (d3 < 0): p += Vector3(d2 / (d2 - d3), 1, 0); c += 1
					if (d4 < 0) != (d5 < 0): p += Vector3(d4 / (d4 - d5), 0, 1); c += 1
					if (d6 < 0) != (d7 < 0): p += Vector3(d6 / (d6 - d7), 1, 1); c += 1
					if (d0 < 0) != (d2 < 0): p += Vector3(0, d0 / (d0 - d2), 0); c += 1
					if (d1 < 0) != (d3 < 0): p += Vector3(1, d1 / (d1 - d3), 0); c += 1
					if (d4 < 0) != (d6 < 0): p += Vector3(0, d4 / (d4 - d6), 1); c += 1
					if (d5 < 0) != (d7 < 0): p += Vector3(1, d5 / (d5 - d7), 1); c += 1
					if (d0 < 0) != (d4 < 0): p += Vector3(0, 0, d0 / (d0 - d4)); c += 1
					if (d1 < 0) != (d5 < 0): p += Vector3(1, 0, d1 / (d1 - d5)); c += 1
					if (d2 < 0) != (d6 < 0): p += Vector3(0, 1, d2 / (d2 - d6)); c += 1
					if (d3 < 0) != (d7 < 0): p += Vector3(1, 1, d3 / (d3 - d7)); c += 1
					p /= c
					var n := Vector3((d1 - d0) + (d3 - d2) + (d5 - d4) + (d7 - d6), (d2 - d0) + (d3 - d1) + (d6 - d4) + (d7 - d5), (d4 - d0) + (d5 - d1) + (d6 - d2) + (d7 - d3)).normalized()
					if sharp: at_cell.append(o)
					id[o] = V.size(); V.append(lo + (Vector3(x, y, z) + p) * h); N.append(n)
	for o: int in id:
		var s := g[o] < 0
		var x := o % nx; var y := (o / nx) % ny; var z := o / sz
		if x < 1 or y < 1 or z < 1: continue
		if (g[o + sx] < 0) != s and id.has(o - sy) and id.has(o - sz) and id.has(o - sy - sz):
			_q(tri, id[o], id[o - sy], id[o - sy - sz], id[o - sz], s)
		if (g[o + sy] < 0) != s and id.has(o - sx) and id.has(o - sz) and id.has(o - sx - sz):
			_q(tri, id[o], id[o - sz], id[o - sx - sz], id[o - sx], s)
		if (g[o + sz] < 0) != s and id.has(o - sx) and id.has(o - sy) and id.has(o - sx - sy):
			_q(tri, id[o], id[o - sx], id[o - sx - sy], id[o - sy], s)
	if sharp: tri = _whole(tri)
	var parts := ceili(V.size() / 512.0); C.resize(parts)
	if sharp:
		moved.resize(parts)
		WorkerThreadPool.wait_for_group_task_completion(WorkerThreadPool.add_group_task(_sharpen, parts, 3, true))
		for j in parts:
			for i in moved[j][0].size():
				V[j * 512 + i] = moved[j][0][i]; N[j * 512 + i] = moved[j][1][i]
	WorkerThreadPool.wait_for_group_task_completion(WorkerThreadPool.add_group_task(_shade, parts, 3, true))
	var cols := PackedColorArray()
	for q in C: cols.append_array(q)
	var arr := []; arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = V; arr[Mesh.ARRAY_NORMAL] = N; arr[Mesh.ARRAY_COLOR] = cols; arr[Mesh.ARRAY_INDEX] = tri
	var mesh := ArrayMesh.new(); mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr, [], {}, Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES)
	return mesh

## Without crumbs: a piece that hangs in the air beside the island, no bigger than a hut, is left out.
func _whole(tri: PackedInt32Array) -> PackedInt32Array:
	var up := PackedInt32Array(range(V.size()))
	var top := func(i: int) -> int:
		while up[i] != i:
			up[i] = up[up[i]]; i = up[i]
		return i
	for i in range(0, tri.size(), 3):
		var a: int = top.call(tri[i])
		for k in [1, 2]:
			var b: int = top.call(tri[i + k])
			if a != b: up[b] = a
	var many := {}
	for i in range(0, tri.size(), 3):
		var a: int = top.call(tri[i]); many[a] = many.get(a, 0) + 1
	var kept := PackedInt32Array()
	for i in range(0, tri.size(), 3):
		if many[top.call(tri[i])] > 1200: kept.append_array([tri[i], tri[i + 1], tri[i + 2]])
	return kept

## Moves each point to where the faces round it meet, so that edges and corners are cut and not molten.
func _sharpen(j: int) -> void:
	var places := PackedVector3Array(); var ways := PackedVector3Array()
	var e := h * 0.12
	for i in range(j * 512, mini(V.size(), j * 512 + 512)):
		var o := at_cell[i]
		var cell := Vector3i(o % nx, (o / nx) % ny, o / (nx * ny))
		var from := lo + Vector3(cell) * h
		var c := V[i]
		var m := [0.12, 0.0, 0.0, 0.12, 0.0, 0.12]; var b := Vector3.ZERO; var sum := Vector3.ZERO
		for k in 12:
			var axis := k / 4
			var p0 := Vector3i.ZERO; p0[(axis + 1) % 3] = k & 1; p0[(axis + 2) % 3] = (k >> 1) & 1
			var p1 := p0; p1[axis] = 1
			var g0 := g[o + p0.x + nx * (p0.y + ny * p0.z)]; var g1 := g[o + p1.x + nx * (p1.y + ny * p1.z)]
			if (g0 < 0.0) == (g1 < 0.0): continue
			var at := from + Vector3(p0).lerp(Vector3(p1), g0 / (g0 - g1)) * h
			var d: float = f.call(at)
			var n := Vector3(f.call(at + Vector3(e, 0, 0)) - d, f.call(at + Vector3(0, e, 0)) - d, f.call(at + Vector3(0, 0, e)) - d)
			if n.length() < 0.001 * e: continue
			n = n.normalized(); sum += n
			var away := n.dot(at - c)
			m[0] += n.x * n.x; m[1] += n.x * n.y; m[2] += n.x * n.z; m[3] += n.y * n.y; m[4] += n.y * n.z; m[5] += n.z * n.z
			b += n * away
		var to := Basis(Vector3(m[0], m[1], m[2]), Vector3(m[1], m[3], m[4]), Vector3(m[2], m[4], m[5])).inverse() * b
		places.append((c + to).clamp(from, from + Vector3.ONE * h))
		ways.append(sum.normalized() if sum.length() > 0.01 else N[i])
	moved[j] = [places, ways]

## The same rock with at most so many triangles, where flat faces give up theirs first, and hard edges between planes.
static func lighter(mesh: ArrayMesh, triangles: int, crease := 38.0) -> ArrayMesh:
	var tool := SurfaceTool.new(); tool.create_from(mesh, 0)
	var arr := mesh.surface_get_arrays(0)
	var v: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]; var cols: PackedColorArray = arr[Mesh.ARRAY_COLOR]
	var tri: PackedInt32Array = arr[Mesh.ARRAY_INDEX]
	if tri.size() > triangles * 3: tri = tool.generate_lod(1e6, triangles * 3)
	var faces := PackedVector3Array(); var round := {}
	for i in tri.size() / 3:
		var n := (v[tri[i * 3 + 2]] - v[tri[i * 3]]).cross(v[tri[i * 3 + 1]] - v[tri[i * 3]])
		faces.append(n)
		for k in 3:
			if not round.has(tri[i * 3 + k]): round[tri[i * 3 + k]] = []
			round[tri[i * 3 + k]].append(i)
	var made := {}; var pv := PackedVector3Array(); var pn := PackedVector3Array(); var pc := PackedColorArray(); var index := PackedInt32Array()
	var least := cos(deg_to_rad(crease))
	for i in faces.size():
		if faces[i].length_squared() < 1e-10: continue
		var own := faces[i].normalized()
		for k in 3:
			var one := tri[i * 3 + k]; var n := Vector3.ZERO
			for other: int in round[one]:
				if faces[other].normalized().dot(own) > least: n += faces[other]
			n = n.normalized()
			var name := [one, n.snappedf(0.05)]
			if not made.has(name):
				made[name] = pv.size(); pv.append(v[one]); pn.append(n); pc.append(cols[one])
			index.append(made[name])
	var out := []; out.resize(Mesh.ARRAY_MAX)
	out[Mesh.ARRAY_VERTEX] = pv; out[Mesh.ARRAY_NORMAL] = pn; out[Mesh.ARRAY_COLOR] = pc; out[Mesh.ARRAY_INDEX] = index
	var light := ArrayMesh.new(); light.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, out, [], {}, Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES)
	return light

## Nothing takes root on a wall: takes the grass off every face steeper than `lies` and higher than `tall` metres. Lower
## ones keep the blades that hang over a ledge's edge.
static func bare_walls(mesh: ArrayMesh, tall: float, lies := 0.72) -> ArrayMesh:
	var arr := mesh.surface_get_arrays(0)
	var v: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]; var ways: PackedVector3Array = arr[Mesh.ARRAY_NORMAL]
	var cols: PackedColorArray = arr[Mesh.ARRAY_COLOR]; var tri: PackedInt32Array = arr[Mesh.ARRAY_INDEX]
	var twin := {}
	for i in range(0, tri.size(), 3):
		var a := v[tri[i]]; var b := v[tri[i + 1]]; var c := v[tri[i + 2]]
		var high := maxf(a.y, maxf(b.y, c.y)) - minf(a.y, minf(b.y, c.y))
		if (c - a).cross(b - a).normalized().y > lies or high < tall: continue
		for k in 3:
			var one := tri[i + k]
			if not twin.has(one):
				twin[one] = v.size(); v.append(v[one]); ways.append(ways[one])
				cols.append(Color(cols[one].r, cols[one].g, cols[one].b, minf(cols[one].a, 0.12)))
			tri[i + k] = twin[one]
	var out := []; out.resize(Mesh.ARRAY_MAX)
	out[Mesh.ARRAY_VERTEX] = v; out[Mesh.ARRAY_NORMAL] = ways; out[Mesh.ARRAY_COLOR] = cols; out[Mesh.ARRAY_INDEX] = tri
	var made := ArrayMesh.new(); made.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, out, [], {}, Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES)
	return made

## Which faces of a rock carry grass above `low`: level ones that hang together over at least `least` square metres, without
## thin strips and pointed ends, which look like splinters. Returns the faces' numbers, and in `rim` the edges round them.
static func turf(mesh: ArrayMesh, least: float, low: float, rim: Array[PackedVector3Array], lies := 0.72) -> Dictionary[int, bool]:
	var arr := mesh.surface_get_arrays(0)
	var v: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]; var cols: PackedColorArray = arr[Mesh.ARRAY_COLOR]; var tri: PackedInt32Array = arr[Mesh.ARRAY_INDEX]
	var on: Dictionary[int, bool] = {}; var at_edge := {}
	for i in tri.size() / 3:
		var p: Array[Vector3] = [v[tri[i * 3]], v[tri[i * 3 + 1]], v[tri[i * 3 + 2]]]
		if (p[2] - p[0]).cross(p[1] - p[0]).normalized().y < lies or maxf(p[0].y, maxf(p[1].y, p[2].y)) < low: continue
		if cols[tri[i * 3]].a + cols[tri[i * 3 + 1]].a + cols[tri[i * 3 + 2]].a < 1.5: continue
		on[i] = true
		for k in 3:
			var name := _edge(p[k], p[(k + 1) % 3])
			if not at_edge.has(name): at_edge[name] = []
			at_edge[name].append(i)
	var beside := func(i: int, k: int) -> int:
		for other: int in at_edge[_edge(v[tri[i * 3 + k]], v[tri[i * 3 + (k + 1) % 3]])]:
			if other != i and on.has(other): return other
		return -1
	for turn in 4: # pointed ends go first
		var gone: Array[int] = []
		for i: int in on:
			var held := -1; var count := 0
			for k in 3:
				if beside.call(i, k) >= 0: held = k; count += 1
			if count == 0: continue
			if count == 1:
				var tip := v[tri[i * 3 + (held + 2) % 3]]
				if (v[tri[i * 3 + held]] - tip).angle_to(v[tri[i * 3 + (held + 1) % 3]] - tip) < deg_to_rad(62.0): gone.append(i)
		for i in gone: on.erase(i)
	var seen := {}
	for start: int in on.keys():
		if seen.has(start): continue
		var patch: Array[int] = [start]; seen[start] = true
		var area := 0.0; var round := 0.0; var next := 0
		while next < patch.size():
			var i := patch[next]; next += 1
			area += (v[tri[i * 3 + 1]] - v[tri[i * 3]]).cross(v[tri[i * 3 + 2]] - v[tri[i * 3]]).length() * 0.5
			for k in 3:
				var other: int = beside.call(i, k)
				if other < 0: round += v[tri[i * 3 + k]].distance_to(v[tri[i * 3 + (k + 1) % 3]])
				elif not seen.has(other): seen[other] = true; patch.append(other)
		if area < least or area < round * 0.5:
			for i in patch: on.erase(i)
	for i: int in on:
		for k in 3:
			if beside.call(i, k) < 0: rim.append(PackedVector3Array([v[tri[i * 3 + k]], v[tri[i * 3 + (k + 1) % 3]], v[tri[i * 3 + (k + 2) % 3]]]))
	return on

static func _edge(a: Vector3, b: Vector3) -> String:
	var one := Vector3i((a * 20.0).round()); var two := Vector3i((b * 20.0).round())
	return "%s%s" % ([one, two] if one < two else [two, one])

## Takes the grass above `low` off every face that turf() does not name.
static func only_turf(mesh: ArrayMesh, least: float, low: float) -> ArrayMesh:
	var none: Array[PackedVector3Array] = []
	var on := turf(mesh, least, low, none)
	var arr := mesh.surface_get_arrays(0)
	var v: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]; var ways: PackedVector3Array = arr[Mesh.ARRAY_NORMAL]
	var cols: PackedColorArray = arr[Mesh.ARRAY_COLOR]; var tri: PackedInt32Array = arr[Mesh.ARRAY_INDEX]
	var twin := {}
	for i in tri.size() / 3:
		if on.has(i) or maxf(v[tri[i * 3]].y, maxf(v[tri[i * 3 + 1]].y, v[tri[i * 3 + 2]].y)) < low: continue
		for k in 3:
			var one := tri[i * 3 + k]
			if not twin.has(one):
				twin[one] = v.size(); v.append(v[one]); ways.append(ways[one])
				cols.append(Color(cols[one].r, cols[one].g, cols[one].b, minf(cols[one].a, 0.12)))
			tri[i * 3 + k] = twin[one]
	var out := []; out.resize(Mesh.ARRAY_MAX) # not `arr`: what it has besides would no longer fit
	out[Mesh.ARRAY_VERTEX] = v; out[Mesh.ARRAY_NORMAL] = ways; out[Mesh.ARRAY_COLOR] = cols; out[Mesh.ARRAY_INDEX] = tri
	var made := ArrayMesh.new(); made.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, out, [], {}, Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES)
	return made

func _q(t: PackedInt32Array, a: int, b: int, c: int, d: int, s: bool) -> void:
	if s: t.append_array([a, c, b, a, d, c])
	else: t.append_array([a, b, c, a, c, d])
