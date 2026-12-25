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

func _block(i: int) -> void:
	var x0 := (i % bx) * B; var y0 := ((i / bx) % by) * B; var z0 := (i / (bx * by)) * B
	var c := lo + Vector3(x0 + B * 0.5, y0 + B * 0.5, z0 + B * 0.5) * h
	var d: float = f.call(c)
	if absf(d) > h * B * 1.1 * reach + 3.0:
		res[i] = d; return
	var a := PackedFloat32Array(); a.resize(B * B * B); var k := 0
	for z in B:
		for y in B:
			for x in B:
				a[k] = f.call(lo + Vector3(x0 + x, y0 + y, z0 + z) * h); k += 1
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
		var t: Vector2 = tint.call(p, n) # x = limewash, y = grass allowed
		out.append(Color(ao, wear, t.x, t.y))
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
	var parts := ceili(V.size() / 512.0); C.resize(parts)
	WorkerThreadPool.wait_for_group_task_completion(WorkerThreadPool.add_group_task(_shade, parts, 3, true))
	var cols := PackedColorArray()
	for q in C: cols.append_array(q)
	var arr := []; arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = V; arr[Mesh.ARRAY_NORMAL] = N; arr[Mesh.ARRAY_COLOR] = cols; arr[Mesh.ARRAY_INDEX] = tri
	var mesh := ArrayMesh.new(); mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr, [], {}, Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES)
	return mesh

func _q(t: PackedInt32Array, a: int, b: int, c: int, d: int, s: bool) -> void:
	if s: t.append_array([a, c, b, a, d, c])
	else: t.append_array([a, b, c, a, c, d])
