class_name SkyKit
extends RefCounted
## Plants, cloth and stand-in buildings from boxes, cones and strips, with colour in the vertices.
## "s" collects solid things, "c" collects cloth. The buildings stay only until pieces.json has models.

class Bag:
	var v := PackedVector3Array(); var n := PackedVector3Array(); var c := PackedColorArray(); var uv := PackedVector2Array() # only what pour() brought has one
	func tri(a: Vector3, b: Vector3, d: Vector3, col: Color) -> void:
		var m := (d - a).cross(b - a).normalized()
		v.append_array([a, b, d]); n.append_array([m, m, m]); c.append_array([col, col, col])
	func quad(a: Vector3, b: Vector3, d: Vector3, e: Vector3, col: Color) -> void:
		tri(a, b, d, col); tri(a, d, e, col)
	## A model's surface, with the colours of its file as the screen shows them. Alpha and UV stay: cloth.gdshader reads them.
	func pour(arrays: Array, at: Transform3D) -> void:
		var from: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]; var ways: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
		var tones: PackedColorArray = arrays[Mesh.ARRAY_COLOR]; var says: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
		uv.resize(v.size())
		for i: int in arrays[Mesh.ARRAY_INDEX]:
			var tone := tones[i].linear_to_srgb()
			tone.a = tones[i].a
			v.append(at * from[i]); n.append((at.basis * ways[i]).normalized()); c.append(tone); uv.append(says[i])
	func mesh() -> ArrayMesh:
		var arr := []; arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX] = v; arr[Mesh.ARRAY_NORMAL] = n; arr[Mesh.ARRAY_COLOR] = c
		if not uv.is_empty(): uv.resize(v.size()); arr[Mesh.ARRAY_TEX_UV] = uv
		var m := ArrayMesh.new()
		if v.size() > 0: m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr, [], {}, Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES)
		return m

var s := Bag.new()
var c := Bag.new()
var r := RandomNumberGenerator.new()
const WOOD := Color(0.42, 0.29, 0.2)
const WOODL := Color(0.62, 0.46, 0.31)
## Boards that have stood in rain and sun for years: the palest, and the darkest.
const WEATHERED := Color(0.79, 0.7, 0.585)
const WEATHERED_DARK := Color(0.61, 0.52, 0.415)
const LIME := Color(0.96, 0.93, 0.85)
const STONE := Color(0.6, 0.54, 0.48)
const BLUE := Color(0.1, 0.32, 0.66)
const GLASS := Color(0.2, 0.22, 0.32, 1.0)
const LAMP := Color(1.0, 0.72, 0.36, 0.2)
# Bare metal has alpha 0.7: the paint shader lets it catch the sun. Where nobody scrapes it, copper is green and dull.
const COPPER := Color(0.76, 0.37, 0.18, 0.7)
const BRASS := Color(0.86, 0.64, 0.25, 0.7)
const GREEN_COPPER := Color(0.36, 0.55, 0.49)
const DULL_BRASS := Color(0.42, 0.38, 0.32)
var copper := COPPER
var brass := BRASS
func go_cold() -> void:
	copper = GREEN_COPPER; brass = DULL_BRASS
var plain := false # far away: no ropes, no shutters
var wall := LIME
var roof := WOODL
var trim := BLUE
var houses := PackedVector3Array()
var steps_at := PackedVector3Array()
func near_house(p: Vector3, d: float) -> bool:
	for h in houses:
		if Vector2(h.x - p.x, h.z - p.z).length() < d and absf(h.y - p.y) < 7.0: return true
	return false
func near_step(p: Vector3, d: float) -> bool:
	for h in steps_at:
		if h.distance_to(p) < d + 2.0: return true
	return false
const WIND := Vector3(1, 0, 0.25)

func vary(k: Color, a := 0.08) -> Color:
	var q := 1.0 + r.randf_range(-a, a)
	return Color(clampf(k.r * q, 0, 1), clampf(k.g * q, 0, 1), clampf(k.b * q, 0, 1), k.a)

## What follows is wood, whatever its colour: old boards are as grey as stone. Only the new look asks (SkySoftKit).
func wooden(_on: bool) -> void:
	pass

## What follows is cloth (0), skin (1), hair (2) and so on, as in look/soft; -1: as its colour tells. Only the new look asks.
func made_of(_kind: int) -> void:
	pass

# Box with its base at the origin of x; "top" shrinks the upper face.
func box(x: Transform3D, z: Vector3, k: Color, top := 1.0, wob := 0.0) -> void:
	var p: Array[Vector3] = []
	for y in 2:
		for q in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
			var t: float = top if y == 1 else 1.0
			var w := Vector3(r.randf_range(-wob, wob), 0, r.randf_range(-wob, wob)) if y == 1 else Vector3.ZERO
			p.append(x * (Vector3(q.x * z.x * 0.5 * t, y * z.y, q.y * z.z * 0.5 * t) + w))
	s.quad(p[4], p[5], p[6], p[7], k)
	s.quad(p[3], p[2], p[1], p[0], k)
	for i in 4:
		var j := (i + 1) % 4
		s.quad(p[i], p[j], p[j + 4], p[i + 4], k)

func beam(a: Vector3, b: Vector3, w: float, k: Color) -> void:
	var d := b - a
	var u := Vector3.UP if absf(d.normalized().y) < 0.95 else Vector3.RIGHT
	var x := d.cross(u).normalized(); var z := x.cross(d).normalized()
	box(Transform3D(Basis(x, d.normalized(), z), a), Vector3(w, d.length(), w), k)

func at(p: Vector3, yaw := 0.0, sc := 1.0) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3(sc, sc, sc)), p)

func rod(a: Vector3, b: Vector3, ra: float, rb: float, k: Color, n := 8) -> void:
	var d := (b - a).normalized()
	var u := Vector3.UP if absf(d.y) < 0.95 else Vector3.RIGHT
	var x := d.cross(u).normalized(); var z := x.cross(d)
	for i in n:
		var t := TAU * i / n; var t2 := TAU * (i + 1) / n
		var e := x * cos(t) + z * sin(t); var e2 := x * cos(t2) + z * sin(t2)
		s.quad(a + e * ra, a + e2 * ra, b + e2 * rb, b + e * rb, k)
		s.tri(b, b + e * rb, b + e2 * rb, k); s.tri(a, a + e2 * ra, a + e * ra, k)

func ball(o: Vector3, z: Vector3, k: Color, n := 8, wob := 0.0) -> void:
	var m := n / 2
	var pt := func(i: int, j: int) -> Vector3:
		var a := TAU * (i % n) / n; var b := PI * j / m
		var q := 1.0 + wob * sin(i % n * 2.7 + j * 4.1 + o.x)
		return o + Vector3(cos(a) * sin(b), cos(b), sin(a) * sin(b)) * z * q
	for i in n:
		for j in m:
			var a: Vector3 = pt.call(i, j); var b: Vector3 = pt.call(i + 1, j)
			var d: Vector3 = pt.call(i + 1, j + 1); var e: Vector3 = pt.call(i, j + 1)
			if j > 0: s.tri(a, b, d, k)
			if j < m - 1: s.tri(a, d, e, k)

# A thick crooked house with a roped roof. The base goes deep so it can stand on a slope.
func house(x: Transform3D, w: float, d: float, h: float, wall: Color, roof: Color, trim: Color, lit := 0.0, deep := 6.0) -> void:
	box(x * at(Vector3(0, -deep, 0)), Vector3(w * 1.06, deep + 0.7, d * 1.06), vary(STONE), 0.98)
	box(x, Vector3(w, h, d), vary(wall, 0.04), 0.9)
	var tw := w * 0.9; var td := d * 0.9; var ph := w * r.randf_range(0.42, 0.56); var o := 0.6
	var lean := r.randf_range(-0.35, 0.35)
	var a := x * Vector3(-tw / 2, h, -td / 2); var b := x * Vector3(tw / 2, h, -td / 2)
	var e := x * Vector3(tw / 2, h, td / 2); var f := x * Vector3(-tw / 2, h, td / 2)
	var g1 := x * Vector3(lean, h + ph, -td / 2); var g2 := x * Vector3(lean, h + ph, td / 2)
	s.tri(b, a, g1, wall); s.tri(f, e, g2, wall)
	var kr := vary(roof, 0.1)
	for side: float in [-1.0, 1.0]:
		var sag := 0.25
		var top1 := Vector3(lean, h + ph + 0.35, -td / 2 - o); var top2 := Vector3(lean, h + ph + 0.35, td / 2 + o)
		var ev := Vector3(side * (tw / 2 + o), h - o * 0.75, 0)
		var lo1 := ev + Vector3(0, 0, -td / 2 - o); var lo2 := ev + Vector3(0, 0, td / 2 + o)
		var mid1 := (top1 + lo1) * 0.5 - Vector3(0, sag, 0); var mid2 := (top2 + lo2) * 0.5 - Vector3(0, sag, 0)
		var t := Vector3(0, 0.38, 0)
		var pts := [[top1, top2, mid2, mid1], [mid1, mid2, lo2, lo1]]
		for i in 2:
			var q: Array = pts[i]; var kk := kr if i == 0 else kr.lightened(0.05)
			if side > 0: s.quad(x * q[0], x * q[1], x * q[2], x * q[3], kk)
			else: s.quad(x * q[1], x * q[0], x * q[3], x * q[2], kk)
			for en in [[q[0], q[3]], [q[2], q[1]]]:
				s.quad(x * en[0], x * en[1], x * (en[1] - t), x * (en[0] - t), kr.darkened(0.25))
		s.quad(x * lo1, x * lo2, x * (lo2 - t), x * (lo1 - t), kr.darkened(0.3))
		s.quad(x * (lo1 - t), x * (lo2 - t), x * (top2 - t), x * (top1 - t), kr.darkened(0.45))
		# Ropes and stones hold the roof against wind.
		for i in (0 if plain else 3):
			var zz := lerpf(-td * 0.36, td * 0.36, i / 2.0)
			var up := Vector3(0, 0.1, zz)
			beam(x * (Vector3(top1.x, top1.y, 0) + up), x * (Vector3(mid1.x, mid1.y, 0) + up), 0.13, Color(0.85, 0.76, 0.58))
			beam(x * (Vector3(mid1.x, mid1.y, 0) + up), x * (ev + up), 0.13, Color(0.85, 0.76, 0.58))
			beam(x * (ev + up), x * (ev + up - Vector3(0, 0.9, 0)), 0.1, Color(0.85, 0.76, 0.58))
			ball(x * (ev + up - Vector3(0, 1.1, 0)), Vector3(0.28, 0.32, 0.28), STONE, 6)
	# Chimney
	var cx := lean + tw * 0.2 * (1 if lean < 0 else -1)
	box(x * at(Vector3(cx, h + ph * 0.4, -td * 0.25)), Vector3(1.0, ph * 0.6 + 1.6, 1.0), vary(wall, 0.05), 0.85)
	box(x * at(Vector3(cx, h + ph + 1.5, -td * 0.25)), Vector3(1.15, 0.25, 1.15), STONE)
	# Openings on the +z front and both sides
	var zf := d * 0.5 * 0.985
	box(x * at(Vector3(-w * 0.18, 0, zf)), Vector3(1.5, 2.5, 0.3), trim.darkened(0.1))
	box(x * at(Vector3(-w * 0.18, 2.5, zf)), Vector3(1.9, 0.25, 0.5), LIME)
	var rows := int(h / 3.0)
	for i in rows:
		var y := 1.2 + i * 2.9
		var zz := zf - d * 0.05 * y / h
		for q: float in ([0.22] if i == 0 else [-0.2, 0.22]):
			window(x * at(Vector3(w * q, y, zz)), trim, r.randf() < lit)
		for sd: float in [-1.0, 1.0]:
			for q: float in [-0.22, 0.2]:
				if r.randf() < 0.75:
					window(x * at(Vector3(sd * (w * 0.5 * 0.985 - w * 0.05 * y / h), y, d * q), sd * PI / 2), trim, r.randf() < lit)

func window(x: Transform3D, trim: Color, lit: bool) -> void:
	box(x, Vector3(0.95, 1.4, 0.2), LAMP if lit else GLASS)
	if trim.a > 0.9 and not plain:
		for q: float in [-1.0, 1.0]: box(x * at(Vector3(q * 0.72, -0.05, 0.02)), Vector3(0.42, 1.5, 0.25), trim)
	box(x * at(Vector3(0, -0.2, 0.1)), Vector3(1.3, 0.18, 0.45), LIME)

func hive(x: Transform3D, k := Color(0.1, 0.32, 0.66)) -> void:
	for q: Vector2 in [Vector2(-1, -1), Vector2(1, 1), Vector2(-1, 1), Vector2(1, -1)]:
		box(x * at(Vector3(q.x * 0.55, -1.2, q.y * 0.45)), Vector3(0.16, 1.9, 0.16), WOOD)
	for i in 3:
		box(x * at(Vector3(0, 0.6 + i * 0.72, 0)), Vector3(1.6 - i * 0.12, 0.66, 1.35 - i * 0.1), vary(k if i != 1 else k.lightened(0.14), 0.1))
	box(x * at(Vector3(0, 0.75, 0.68)), Vector3(0.7, 0.14, 0.1), Color(0.06, 0.07, 0.12))
	box(x * at(Vector3(0, 2.72, 0)), Vector3(1.9, 0.25, 1.7), LIME, 0.75)

func bell_frame(x: Transform3D, h: float, bell: bool, k := WOOD, lit := false) -> void:
	for q: float in [-1.0, 1.0]:
		beam(x * Vector3(q * h * 0.36, -2.5, 0), x * Vector3(q * h * 0.25, h, 0), h * 0.07, k)
		beam(x * Vector3(q * h * 0.3, -2.5, h * 0.32), x * Vector3(q * h * 0.27, h * 0.72, 0), h * 0.045, k)
		beam(x * Vector3(q * h * 0.3, -2.5, -h * 0.32), x * Vector3(q * h * 0.27, h * 0.72, 0), h * 0.045, k)
	beam(x * Vector3(-h * 0.4, h, 0), x * Vector3(h * 0.4, h * 1.02, 0), h * 0.08, k)
	beam(x * Vector3(-h * 0.29, h * 0.42, 0), x * Vector3(h * 0.29, h * 0.42, 0), h * 0.04, k)
	for q: float in [-1.0, 1.0]:
		var a := x * Vector3(-h * 0.5, h * 1.34, 0); var b := x * Vector3(h * 0.5, h * 1.34, 0)
		var e := x * Vector3(h * 0.5, h * 1.08, q * h * 0.22); var f := x * Vector3(-h * 0.5, h * 1.08, q * h * 0.22)
		if q > 0: s.quad(b, a, f, e, k.darkened(0.2))
		else: s.quad(a, b, e, f, k.darkened(0.2))
	beam(x * Vector3(-h * 0.42, h, 0), x * Vector3(-h * 0.42, h * 1.3, 0), h * 0.05, k)
	beam(x * Vector3(h * 0.42, h, 0), x * Vector3(h * 0.42, h * 1.3, 0), h * 0.05, k)
	if bell: bell_at(x * at(Vector3(0, h * 0.96, 0)), h * 0.4)
	if lit: lamp(x * at(Vector3(h * 0.36, h * 0.86, 0)), h * 0.12)

func bell_at(x: Transform3D, h: float, k := Color(0.8, 0.55, 0.24)) -> void:
	var pr := [Vector2(0.05, 0), Vector2(0.26, -0.08), Vector2(0.31, -0.45), Vector2(0.4, -0.72), Vector2(0.52, -0.9), Vector2(0.5, -0.97)]
	for j in pr.size() - 1:
		for i in 12:
			var a := TAU * i / 12.0; var b := TAU * (i + 1) / 12.0
			var u := Vector3(cos(a), 0, sin(a)); var w := Vector3(cos(b), 0, sin(b))
			var p: Vector2 = pr[j] * h; var q: Vector2 = pr[j + 1] * h
			s.quad(x * (w * p.x + Vector3(0, p.y, 0)), x * (u * p.x + Vector3(0, p.y, 0)), x * (u * q.x + Vector3(0, q.y, 0)), x * (w * q.x + Vector3(0, q.y, 0)), k.lightened(0.1 * (i % 3)) if j != 3 else k.darkened(0.12))
	ball(x * Vector3(0, -h * 1.0, 0), Vector3(1, 1, 1) * h * 0.11, WOOD, 6)

func lamp(x: Transform3D, h: float) -> void:
	box(x * at(Vector3(0, -h, 0)), Vector3(h * 0.7, h, h * 0.7), LAMP)
	box(x * at(Vector3(0, -h * 1.12, 0)), Vector3(h * 0.95, h * 0.14, h * 0.95), WOOD)
	box(x, Vector3(h * 1.1, h * 0.4, h * 1.1), WOOD, 0.3)

func strip(pts: Array, w: Array, up: Vector3, k: Color, k2 := Color(-1, 0, 0)) -> void:
	for i in pts.size() - 1:
		var kk := k if i % 2 == 0 or k2.r < 0 else k2
		c.quad(pts[i] + up * w[i], pts[i + 1] + up * w[i + 1], pts[i + 1] - up * w[i + 1], pts[i] - up * w[i], kk)

func pennant(p: Vector3, h: float, l: float, k: Color, k2 := Color(-1, 0, 0)) -> void:
	beam(p, p + Vector3(0, h, 0), 0.18, WOODL)
	var d := WIND.normalized(); var side := Vector3(-d.z, 0, d.x); var pts := []; var w := []
	for i in 8:
		var t := i / 7.0
		pts.append(p + Vector3(0, h - 0.8 - t * t * l * 0.12, 0) + d * t * l + side * sin(t * 7.0 + p.x) * 0.35 * l * 0.2 * t); w.append(lerpf(0.75, 0.08, t) * l * 0.13)
	strip(pts, w, Vector3.UP, k, k2)

## `posts`: how far down the two posts reach.
func washing(a: Vector3, b: Vector3, ks: Array, sz := 1.8, posts := Vector2(5.0, 5.0)) -> void:
	beam(a - Vector3(0, posts.x, 0), a, 0.16, WOODL); beam(b - Vector3(0, posts.y, 0), b, 0.16, WOODL)
	var n := int((b - a).length() / (sz * 1.15)); var d := WIND.normalized()
	for i in n:
		var p := func(t: float) -> Vector3: return a.lerp(b, t) - Vector3(0, sin(t * PI) * 0.7, 0)
		var t0 := (i + 0.12) / n; var t1 := (i + 0.88) / n
		beam(p.call(float(i) / n), p.call((i + 1.0) / n), 0.07, WOODL)
		var l := r.randf_range(0.8, 1.4) * sz; var k: Color = ks[r.randi() % ks.size()]
		var a0: Vector3 = p.call(t0); var a1: Vector3 = p.call(t1); var bl := r.randf_range(0.3, 0.75)
		var m0 := a0 + (Vector3.DOWN * 0.6 + d * bl * 0.4) * l * 0.5; var m1 := a1 + (Vector3.DOWN * 0.6 + d * bl * 0.4) * l * 0.5
		var e0 := a0 + (Vector3.DOWN * 0.8 + d * bl) * l; var e1 := a1 + (Vector3.DOWN * 0.8 + d * bl * 1.1) * l
		_sheet([a0, m0, e0], [a1, m1, e1], k)

## A cloth with two sides 3 cm apart and closed edges: a single sheet would shade itself in stripes.
func _sheet(left: Array[Vector3], right: Array[Vector3], k: Color) -> void:
	var off := (left[-1] - left[0]).cross(right[0] - left[0]).normalized() * 0.015
	for i in left.size() - 1:
		c.quad(left[i] + off, right[i] + off, right[i + 1] + off, left[i + 1] + off, k)
		c.quad(right[i] - off, left[i] - off, left[i + 1] - off, right[i + 1] - off, k)
		c.quad(left[i] - off, left[i] + off, left[i + 1] + off, left[i + 1] - off, k)
		c.quad(right[i] + off, right[i] - off, right[i + 1] - off, right[i + 1] + off, k)
	c.quad(left[-1] + off, right[-1] + off, right[-1] - off, left[-1] - off, k)
	c.quad(right[0] + off, left[0] + off, left[0] - off, right[0] - off, k)

# Rounded leaf mass: normals point out from its middle, dark below and warm on top, so clumps read as one soft crown.
func blob(o: Vector3, z: Vector3, k: Color, wob := 0.12, sun_up := 0.16) -> void:
	var n := 7 if plain else 8; var m := 4 if plain else 5; var ph := r.randf() * 9.0; var g: Array[Vector3] = []; var nn: Array[Vector3] = []; var cc: Array[Color] = []
	for j in m + 1:
		for i in n:
			var a := TAU * i / n; var b := PI * j / m; var d := Vector3(cos(a) * sin(b), cos(b), sin(a) * sin(b))
			g.append(o + d * z * (1.0 + wob * sin(a * 3.0 + ph + j * 2.1))); nn.append((d / z).normalized()); cc.append(k.darkened(0.42 * smoothstep(0.35, -0.8, d.y)).lightened(sun_up * smoothstep(0.2, 1.0, d.y)))
	for j in m:
		for i in n:
			var p := [j * n + i, j * n + (i + 1) % n, (j + 1) * n + (i + 1) % n, (j + 1) * n + i]
			for t: Array in [[0, 2, 1], [0, 3, 2]]:
				if (j == 0 and t[2] == 1) or (j == m - 1 and t[1] == 3): continue
				for v: int in t: s.v.append(g[p[v]]); s.n.append(nn[p[v]]); s.c.append(cc[p[v]])
func tree(p: Vector3, h: float, k: Color, kind := 0) -> void:
	var lean := WIND.normalized() * h * 0.2; k = vary(k, 0.12)
	if kind == 0: # a crown pushed over by the wind: long on the sheltered side
		rod(p - Vector3(0, 1.5, 0), p + Vector3(0, h * 0.34, 0) + lean * 0.25, h * 0.05, h * 0.036, WOOD, 6)
		rod(p + Vector3(0, h * 0.34, 0) + lean * 0.25, p + Vector3(0, h * 0.7, 0) + lean, h * 0.036, h * 0.015, WOOD, 5)
		for i in 6:
			var t := i / 5.0; var o := Vector3(0, h * (0.5 + 0.36 * t), 0) + lean * (0.3 + 1.7 * r.randf() * (1.0 - t * 0.6)) + Vector3(r.randf_range(-1, 1), 0, r.randf_range(-1, 1)) * h * 0.17 * (1.1 - t)
			blob(p + o, Vector3(0.27, 0.17, 0.25) * h * lerpf(1.1, 0.72, t) * r.randf_range(0.85, 1.15), vary(k, 0.07), 0.09)
	else: # pine: flat plates of needles, each thinner than the last
		rod(p - Vector3(0, 1.5, 0), p + Vector3(0, h, 0) + lean, h * 0.035, h * 0.008, WOOD, 6)
		for i in 6:
			var t := 0.3 + i * 0.135; blob(p + Vector3(0, h * t, 0) + lean * (t + 0.75 * (1.0 - t * 0.6)), Vector3(0.25, 0.05, 0.18) * h * (1.4 - t * 0.95), vary(k, 0.1), 0.16)
func bush(p: Vector3, q: float, k: Color) -> void:
	k = vary(k, 0.13)
	for i in (1 if plain else 3):
		var z := q * r.randf_range(0.55, 0.85) * (1.5 if plain else 1.0); blob(p + Vector3(r.randf_range(-0.7, 0.7) * q, z * 0.3, r.randf_range(-0.7, 0.7) * q) * (0.0 if plain else 1.0) + p * (1.0 if plain else 0.0), Vector3(z, z * 0.7, z), k, 0.1)
func tuft(p: Vector3, q: float, k: Color) -> void: # grass or grain, bent by the wind
	for i in 5:
		var d := Vector3(r.randf_range(-0.4, 0.4), 0, r.randf_range(-0.4, 0.4)) * q; var l := q * r.randf_range(0.7, 1.2); var w := Vector3(r.randf_range(-1, 1), 0, r.randf_range(-1, 1)).normalized() * q * 0.13
		var top := p + d + Vector3(0, l, 0) + WIND.normalized() * l * 0.55; var mid := p + d + Vector3(0, l * 0.6, 0) + WIND.normalized() * l * 0.16
		var kk := vary(k, 0.12); c.quad(p + d - w, p + d + w, mid + w * 0.7, mid - w * 0.7, kk.darkened(0.25)); c.tri(mid - w * 0.7, mid + w * 0.7, top, kk)
func creeper(p: Vector3, out: Vector3, l: float, k: Color) -> void: # hangs from the rim, sways with the cloth shader
	var side := Vector3(-out.z, 0, out.x); var pts := []; var w := []
	for i in 7:
		var t := i / 6.0; pts.append(p + Vector3(0, 2.6 - t * l, 0) - out * 1.2 + out * 1.7 * sin(t * PI) + side * sin(t * 5.0 + p.x) * 0.5 * t); w.append(lerpf(0.75, 0.1, t))
	strip(pts, w, side, vary(k, 0.15), vary(k.darkened(0.15), 0.1))
	for i in 3:
		for q: float in [-1.0, 1.0]:
			leaf(pts[1 + i], (side * q + out * 0.7 + Vector3.DOWN * r.randf_range(0.2, 0.8)).normalized() * lerpf(1.5, 0.8, i / 3.0), 0.45, vary(k, 0.12), c)

# A pointed leaf, folded along its middle.
func leaf(o: Vector3, way: Vector3, wide: float, k: Color, into: Bag = s) -> void:
	var across := way.cross(Vector3.UP).normalized() * way.length() * wide * 0.5
	if across.length_squared() < 0.0001: across = Vector3.RIGHT * way.length() * wide * 0.5
	var mid := o + way * 0.45 + Vector3.UP * way.length() * 0.1; var tip := o + way
	into.tri(o, mid - across, tip, k); into.tri(o, tip, mid + across, k.darkened(0.12))

# A pointed flower head. Its foot is open, because it stands in the plant.
func spike(from: Vector3, tip: Vector3, wide: float, k: Color) -> void:
	var way := (tip - from).normalized()
	var x := way.cross(Vector3.UP if absf(way.y) < 0.95 else Vector3.RIGHT).normalized() * wide; var y := way.cross(x)
	for i in 5:
		var a := TAU * i / 5.0; var b := TAU * (i + 1) / 5.0
		s.tri(from + x * cos(b) + y * sin(b), from + x * cos(a) + y * sin(a), tip, k)

# Low, lumpy and pointed, so that it stays a plant with ink round it. About 1 m high and 2 m wide.
func clump(k: Color, tips: Color, spikes: bool) -> void:
	for one: Array in [[Vector3(0.0, 0.25, 0.0), 0.72], [Vector3(0.62, 0.12, 0.3), 0.5], [Vector3(-0.45, 0.14, 0.55), 0.46], [Vector3(-0.2, 0.12, -0.62), 0.44]]:
		var o: Vector3 = one[0]; var q: float = one[1]
		ball(o, Vector3(q, q * 0.75, q), k, 6, 0.12)
		var n := 5 if spikes else 6
		for i in n:
			var a := TAU * (i + r.randf_range(-0.25, 0.25)) / n; var up := r.randf_range(0.35, 1.1)
			var way := Vector3(cos(a) * cos(up), sin(up), sin(a) * cos(up)); var from := o + way * Vector3(q, q * 0.75, q) * 0.8
			if spikes: spike(from, from + (way + Vector3.UP * 0.7).normalized() * q * r.randf_range(0.6, 0.9), q * 0.3, vary(tips, 0.06))
			else: leaf(from, (way + Vector3.UP * 0.25).normalized() * q * r.randf_range(0.9, 1.2), 0.75, vary(tips, 0.08))

# 1 m high, its crown pushed over by the wind. Scale it.
func crooked_tree(k: Color) -> void:
	var lean := WIND.normalized() * 0.2
	rod(Vector3(0, -0.15, 0), Vector3(0, 0.34, 0) + lean * 0.25, 0.05, 0.036, WOOD, 6)
	rod(Vector3(0, 0.34, 0) + lean * 0.25, Vector3(0, 0.7, 0) + lean, 0.036, 0.015, WOOD, 5)
	for i in 6:
		var t := i / 5.0; var o := Vector3(0, 0.5 + 0.36 * t, 0) + lean * (0.3 + 1.5 * r.randf() * (1.0 - t * 0.6)) + Vector3(r.randf_range(-1, 1), 0, r.randf_range(-1, 1)) * 0.17 * (1.1 - t)
		var z := Vector3(0.24, 0.15, 0.22) * lerpf(1.1, 0.72, t); var kk := vary(k, 0.06)
		ball(o, z, kk, 7, 0.1)
		for j in 9:
			var a := TAU * (j + r.randf_range(-0.3, 0.3)) / 9.0; var up := r.randf_range(-0.5, 0.9)
			var way := Vector3(cos(a) * cos(up), sin(up), sin(a) * cos(up)); leaf(o + way * z * 0.85, (way + lean).normalized() * 0.1, 0.6, vary(kk.lightened(0.06), 0.06))

func person(p: Vector3, yaw: float, coat: Color, wave := false) -> void:
	var x := at(p, yaw)
	box(x, Vector3(0.62, 1.15, 0.5), coat, 0.6); box(x * at(Vector3(0, 0, 0)), Vector3(0.45, 0.2, 0.5), WOOD)
	ball(x * Vector3(0, 1.42, 0), Vector3(0.2, 0.24, 0.2), Color(0.78, 0.55, 0.42), 6)
	ball(x * Vector3(0, 1.56, -0.03), Vector3(0.24, 0.17, 0.24), coat.darkened(0.45), 6)
	if wave: beam(x * Vector3(0.25, 1.05, 0), x * Vector3(0.55, 1.75, 0), 0.13, coat)

func goat(p: Vector3, yaw: float, q := 1.0) -> void:
	var x := at(p, yaw, q); var k := vary(Color(0.95, 0.91, 0.82), 0.05)
	box(x * at(Vector3(0, 0.6, 0)), Vector3(0.5, 0.6, 1.2), k, 0.85)
	for u: float in [-0.17, 0.17]:
		for v: float in [-0.42, 0.42]: box(x * at(Vector3(u, 0, v)), Vector3(0.12, 0.65, 0.12), k.darkened(0.3))
	box(x * at(Vector3(0, 1.05, 0.62)), Vector3(0.3, 0.55, 0.3), k); box(x * at(Vector3(0, 1.4, 0.8)), Vector3(0.28, 0.3, 0.55), k)
	for u: float in [-0.1, 0.1]: beam(x * Vector3(u, 1.65, 0.65), x * Vector3(u * 2.2, 2.0, 0.35), 0.08, Color(0.35, 0.28, 0.24))

# Landing deck: planks on struts, origin in the middle of its top, land on the -x side, landing towards -z.
# Pale ends and side stripes mean "you may land here" on every island.
func deck(l: float, w: float) -> void:
	var n := int(l / 1.5)
	for i in n:
		var z := (i + 0.5) * l / n - l * 0.5
		var pale := i < 3 or i >= n - 3
		box(at(Vector3(r.randf_range(-0.12, 0.12), -0.5, z)), Vector3(w, 0.5, l / n - 0.12), LIME.darkened(r.randf_range(0.02, 0.12)) if pale else WEATHERED.lerp(WEATHERED_DARK, r.randf()))
	box(at(Vector3(0.0, -0.56, 0.0)), Vector3(w - 0.4, 0.42, l - 0.4), WEATHERED_DARK.darkened(0.15)) # joists: without them cloud shines through every gap, and from afar the deck flickers
	for q: float in [-1.0, 1.0]:
		beam(Vector3(q * w * 0.5, -0.3, -l * 0.5), Vector3(q * w * 0.5, -0.3, l * 0.5), 0.7, LIME)
	for i in 5: # a gangway to the land
		box(at(Vector3(-w * 0.5 - 1.6 - i * 2.8, -0.55 - i * 0.12, 4.0)), Vector3(2.6, 0.4, 7.0), WEATHERED.lerp(WEATHERED_DARK, r.randf()))

# A gear wheel standing upright, its middle at the origin, turning round Z.
func gear(q: float, thick: float, teeth: int, k: Color, spokes := 6) -> void:
	var inner := q * 0.72; var outer := q * 0.88; var z := Vector3(0, 0, thick * 0.5)
	for i in teeth:
		var a := TAU * i / teeth; var b := TAU * (i + 1) / teeth
		var u := Vector3(cos(a), sin(a), 0); var w := Vector3(cos(b), sin(b), 0)
		var m := (u + w).normalized(); var t := Vector3(-m.y, m.x, 0) * q * PI / teeth * 0.55; var f := m * outer * 0.98; var e := m * q
		for side: float in [-1.0, 1.0]:
			s.quad(u * inner + z * side, w * inner + z * side, w * outer + z * side, u * outer + z * side, k)
			s.quad(f - t + z * side, f + t + z * side, e + t * 0.7 + z * side, e - t * 0.7 + z * side, k)
			s.quad(f + t * side - z, e + t * 0.7 * side - z, e + t * 0.7 * side + z, f + t * side + z, k.darkened(0.2))
		s.quad(u * outer - z, w * outer - z, w * outer + z, u * outer + z, k.darkened(0.15)); s.quad(w * inner - z, u * inner - z, u * inner + z, w * inner + z, k.darkened(0.3))
		s.quad(e - t * 0.7 - z, e + t * 0.7 - z, e + t * 0.7 + z, e - t * 0.7 + z, k.lightened(0.1))
	for i in spokes:
		var a := TAU * (i + 0.5) / spokes; beam(Vector3(cos(a), sin(a), 0) * q * 0.1, Vector3(cos(a), sin(a), 0) * inner * 1.04, q * 0.1, k.darkened(0.1))
	rod(-z * 1.8, z * 1.8, q * 0.17, q * 0.17, brass, 10)

# An upright copper boiler with a round top, brass bands, a gauge and a pipe. Steam leaves at (0.55 q, 4.1 q, 0).
func boiler(x: Transform3D, q: float) -> void:
	rod(x * Vector3(0, -1.5 * q, 0), x * Vector3(0, 0.25 * q, 0), q * 1.12, q * 1.12, STONE, 10)
	rod(x * Vector3(0, 0.2 * q, 0), x * Vector3(0, 2.3 * q, 0), q, q, copper, 12)
	ball(x * Vector3(0, 2.3 * q, 0), Vector3(q, q * 0.62, q), copper.lightened(0.06), 12)
	for y: float in [0.45, 1.3, 2.2]: rod(x * Vector3(0, y * q, 0), x * Vector3(0, (y + 0.13) * q, 0), q * 1.06, q * 1.06, brass, 12)
	rod(x * Vector3(0.55 * q, 2.4 * q, 0), x * Vector3(0.55 * q, 4.0 * q, 0), q * 0.17, q * 0.17, brass, 7)
	rod(x * Vector3(0.55 * q, 3.75 * q, 0), x * Vector3(0.55 * q, 4.05 * q, 0), q * 0.27, q * 0.27, copper, 7)
	rod(x * Vector3(0, 1.75 * q, 0.95 * q), x * Vector3(0, 1.75 * q, 1.12 * q), q * 0.32, q * 0.32, LIME, 9)

func pipe(points: Array, q: float, k: Color) -> void:
	for i in points.size() - 1:
		rod(points[i], points[i + 1], q, q, k, 7)
		if i > 0: ball(points[i], Vector3.ONE * q * 1.25, brass, 6)

func crane(x: Transform3D, h: float) -> void:
	beam(x * Vector3(0, -1, 0), x * Vector3(0, h, 0), 0.6, WOOD); beam(x * Vector3(0, h * 0.95, -h * 0.3), x * Vector3(0, h * 1.15, h * 0.75), 0.45, WOOD)
	beam(x * Vector3(0, h * 0.5, 0), x * Vector3(0, h * 1.05, h * 0.42), 0.3, WOOD)
	beam(x * Vector3(0, h * 1.15, h * 0.75), x * Vector3(0, h * 0.35, h * 0.75), 0.1, WOODL)
	box(x * at(Vector3(0, h * 0.35 - 1.4, h * 0.75)), Vector3(1.4, 1.4, 1.4), WOODL)
	rod(x * Vector3(-0.7, h * 0.25, 0), x * Vector3(0.7, h * 0.25, 0), 0.7, 0.7, WOODL)

func cargo(p: Vector3) -> void:
	for i in 5:
		var q := p + Vector3(r.randf_range(-2.2, 2.2), 0, r.randf_range(-1.8, 1.8))
		if i % 2: box(at(q, r.randf() * 3), Vector3(1.2, 1.1, 1.1), vary(WOODL, 0.15))
		else: ball(q + Vector3(0, 0.5, 0), Vector3(0.65, 0.6, 0.55), vary(Color(0.83, 0.74, 0.56)), 7, 0.06)

