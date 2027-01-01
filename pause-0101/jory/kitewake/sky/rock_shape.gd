class_name RockShape
extends RefCounted
## Reads a list of simple shapes and answers one question: how far is this point from the rock?
## Kinds: hill, shelf, root, ball, chain, slab, slot, half, needle, column (a leaning or fallen pillar from "at" to "to"), pillars (pillars.gd), pit (an upright round cut with beds). Each may "add" (default), "cut" or "keep".
static var n1: FastNoiseLite = _noise(0.018, 3, 2)
static var n2: FastNoiseLite = _noise(0.035, 9, 3)
static func _noise(f: float, sd: int, oc: int) -> FastNoiseLite:
	var n := FastNoiseLite.new(); n.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH; n.frequency = f; n.seed = sd
	n.fractal_type = FastNoiseLite.FRACTAL_FBM; n.fractal_octaves = oc; return n
static func smin(a: float, b: float, k: float) -> float:
	var q := maxf(k - absf(a - b), 0.0) / maxf(k, 0.001); return minf(a, b) - q * q * k * 0.25
static func smax(a: float, b: float, k: float) -> float: return -smin(-a, -b, k)
static func v3(a: Variant, d := Vector3.ZERO) -> Vector3: return Vector3(a[0], a[1], a[2]) if a is Array else d
static func v2(a: Variant, d := Vector2.ZERO) -> Vector2: return Vector2(a[0], a[1]) if a is Array else d
static func col(a: Variant) -> Color: return Color.html(a)

class Prim:
	var kind: String; var mode: String; var k: float; var at: Vector3; var amp: float; var bed: float
	var r: float; var r1: float; var h: float; var pw: float; var wob: float; var off: Vector2; var st: Vector2
	var rad: Vector3; var pts: Array[Vector3] = []; var rs: PackedFloat32Array; var lv: PackedFloat32Array
	var wild: float; var wa: float; var bulge: Vector3; var calm: float; var sides: float; var yaw: float; var cliffs: SkyMountain; var blocks: Array; var pillars: SkyPillars; var ledges: Array; var off3: Vector3; var runs: Dictionary; var gorge: SkyGorge
	func _init(d: Dictionary) -> void:
		kind = d.kind; mode = d.get("mode", "add"); k = d.get("soft", 2.0); at = RockShape.v3(d.get("at")); amp = d.get("rough", 0.0); bed = d.get("bed", 10.0)
		r = d.get("r", 0.0); r1 = d.get("r1", 0.0); h = d.get("h", 0.0); pw = d.get("pow", 0.75); wob = d.get("wobble", 0.0); off = RockShape.v2(d.get("drift")); st = RockShape.v2(d.get("stretch"), Vector2.ONE)
		rad = RockShape.v3(d.get("size")); wild = d.get("wild", 0.0); wa = d.get("wild_side", 0.0); bulge = RockShape.v3(d.get("bulge")); calm = d.get("calm_above", 1e9); sides = d.get("sides", 10.0); yaw = deg_to_rad(d.get("yaw", 0.0))
		if d.has("cliffs"): cliffs = SkyMountain.new(d["cliffs"])
		if kind == "pillars": pillars = SkyPillars.new(d)
		if kind == "gorge": gorge = SkyGorge.new(d)
		if kind == "column": off3 = RockShape.v3(d["to"]) - at
		runs = d.get("runs_out", {}) # of a hill: {"angle", "half": [per terrace], "soft"}: there each terrace fades into a slope at its own angle
		ledges = d.get("ledges", []) # of a pit: [height, radius below it]
		blocks = d.get("blocks", []) # [band, m a block moves, m a soft bed lies back, m a joint is open]
		for p in d.get("points", []): pts.append(RockShape.v3(p))
		rs = PackedFloat32Array(d.get("radii", [])); lv = PackedFloat32Array(d.get("levels", []))
	func axis(y: float) -> Vector2:
		var t := clampf(y / h, 0.0, 1.2); return Vector2(at.x, at.z) + off * pow(t, 1.5)
	func smooth_r(y: float) -> float: return r1 + (r - r1) * pow(clampf(1.0 - y / h, 0.0, 1.0), pw)
	## The way out to the rock at this angle and height, and the height of a terrace there.
	func reach(angle: float, y: float) -> float: return smooth_r(y) * cliffs.spur(angle, y) - cliffs.back(angle, y) if cliffs else smooth_r(y)
	func floor_at(i: int, angle: float) -> float: return cliffs.floors(lv, angle)[i] if cliffs else lv[i]
	func step_r(y: float) -> float:
		var i := lv.size() - 1
		while i > 0 and y < lv[i]: i -= 1
		var a := smooth_r(lv[i]); var b := smooth_r(lv[i + 1] if i + 1 < lv.size() else h)
		return lerpf(a, b, smoothstep(0.0, 1.3, y - lv[i]))
	func _stone(p: Vector3, away: float, share: float) -> float:
		if blocks.is_empty() or absf(away) > 22.0: return 0.0
		return SkyMountain.stone(p, LandBlocks.size_of(blocks[0], 0.0), blocks[1] * share, blocks[2], blocks[3])
	func dist(p0: Vector3) -> float:
		var p := p0 - at
		if yaw != 0.0: p = p.rotated(Vector3.UP, yaw)
		match kind:
			"hill":
				if cliffs: return cliffs.dist(p, p0, self)
				var q := Vector2(p0.x, p0.z) - axis(maxf(p.y, 0)); var l := q.length(); var u := q / maxf(l, 0.01)
				if l > r * 1.3 + 30.0: return (l - r * 1.15) * 0.8 # far away: no need to know better
				var w := RockShape.n1.get_noise_2d(u.x * 55.0, u.y * 55.0 + p.y * 0.5)
				var sm := smooth_r(p.y) * (1.0 + wob * w); var R := sm
				if lv.size() > 0:
					var m := smoothstep(0.05, 0.25, RockShape.n1.get_noise_2d(u.x * 80.0 + 200.0, u.y * 80.0 + p.y * 0.8) + wild * (0.5 - 0.75 * maxf(u.dot(Vector2(cos(wa), sin(wa))), 0.0)))
					if not runs.is_empty():
						var aside := absf(angle_difference(u.angle(), runs["angle"]))
						var i := lv.size() - 1
						while i > 0 and p.y < lv[i]: i -= 1
						var ends: float = runs["half"][i % (runs["half"] as Array).size()] + 0.5 * RockShape.n1.get_noise_2d(u.x * 80.0, u.y * 80.0 + i * 50.0)
						m = lerpf(m, smoothstep(runs["soft"] * 0.5, runs["soft"] * -0.5, aside - ends), smoothstep(1.9, 1.5, aside))
					R = lerpf(step_r(p.y) * (1.0 + wob * 0.45 * w), sm + 1.5, m)
				if p.y < 0.0: return maxf((l - r) * 0.8, -p.y - 2.0)
				if not blocks.is_empty(): return RockShape.smax((l - R - _stone(p0, l - R, 1.0)) * 0.8, p.y - h + 2.0, 0.6)
				return RockShape.smax((l - R) * 0.8, p.y - h + 2.0, 4.0)
			"shelf":
				var q := Vector2(p.x / st.x, p.z / st.y); var l := q.length(); var u := q / maxf(l, 0.01)
				var R := r + _stone(p0, l - r, 1.0) + RockShape.n1.get_noise_2d(u.x * 55.0, u.y * 55.0) * wob + bulge.y * pow(maxf(u.dot(Vector2(cos(bulge.x), sin(bulge.x))), 0.0), 6.0)
				return RockShape.smax((l - R) * 0.85 * minf(st.x, st.y), absf(p.y + h * 0.5) - h * 0.5, 2.5)
			"root":
				var t := clampf(-p.y / h, 0, 1)
				if not blocks.is_empty(): # hangs in steps, a bed at a time
					var bed := LandBlocks.size_of(blocks[0], 0.0).y; t = clampf(lerpf(t, floorf(-p.y / bed + 0.5) * bed / h, 0.75), 0, 1)
				var q := Vector2(p.x / st.x, p.z / st.y) - off * t; var a := atan2(q.y, q.x)
				var kk := 1.0 + 0.24 * RockShape.n1.get_noise_2d(cos(a) * 60.0, sin(a) * 60.0 + p.y * 0.4)
				return maxf(maxf((q.length() - r * kk * pow(1.0 - t, pw) - _stone(p0, q.length() - r * kk * pow(1.0 - t, pw), 1.0)) * 0.75, p.y), -h - p.y)
			"ball": return ((p / rad).length() - 1.0) * minf(rad.x, minf(rad.y, rad.z)) * 1.15
			"chain":
				var d := 1e9
				for i in pts.size() - 1:
					var a := pts[i]; var b := pts[i + 1]; var ab := b - a; var t := clampf((p - a).dot(ab) / ab.length_squared(), 0, 1)
					d = RockShape.smin(d, (p - a - ab * t).length() - lerpf(rs[i], rs[i + 1], t), 5.0)
				return d + _stone(p0, d, 1.0) * (1.0 if mode == "cut" else -1.0) # its walls stand in the same beds and joints as the rock outside
			"slab":
				var e := RockShape.n1.get_noise_2d(p0.x, p0.z) * wob
				return RockShape.smax(maxf(absf(p.x) - rad.x - e, absf(p.z) - rad.z - e), absf(p.y) - rad.y, 4.0)
			"slot": return maxf(maxf(absf(p.y) - rad.y, absf(p.x) - rad.x), RockShape.n1.get_noise_1d(p.x + at.y) * wob - p.z)
			"pit":
				var q := Vector2(p.x, p.z); var l := q.length(); var u := q / maxf(l, 0.01)
				var R := r
				for one: Array in ledges: R = lerpf(R, one[1], smoothstep(one[0] + 0.3, one[0] - 0.3, p.y))
				R += RockShape.n1.get_noise_2d(u.x * 70.0, u.y * 70.0) * wob
				return maxf((l - R + _stone(p0, l - R, 1.0)) * 0.85, absf(p.y) - h)
			"pillars": return pillars.dist(p)
			"column": # six sides, slanting ends
				var way := off3.normalized(); var side := way.cross(Vector3.UP).normalized() if absf(way.y) < 0.99 else Vector3.RIGHT; var q := Vector2(p.dot(side), p.dot(way.cross(side)))
				var out_by := absf(q.x)
				for i in 2: out_by = maxf(out_by, absf(q.dot(Vector2.from_angle((i + 1) * PI / 3.0 + 0.12 * i))))
				return maxf(out_by - r, absf(p.dot(way) - off3.length() * 0.5 + q.x * 0.35) - off3.length() * 0.5)
			"half": return p.z + RockShape.n1.get_noise_2d(p.x, p.y * 2.0) * wob
			"needle":
				var t := clampf(p.y / h, 0, 1); var q := Vector2(p.x, p.z) - Vector2(off.x * t * t, off.y * sin(t * 4.0)); var a := atan2(q.y, q.x)
				var hx := cos(fposmod(a + p.y * 0.0015, TAU / sides) - PI / sides); var R := lerpf(r, r1, pow(t, 0.7)) * (1.0 + 0.1 * RockShape.n1.get_noise_2d(a * 40.0, p.y * 0.25))
				for y in lv: R -= 3.0 * smoothstep(y - 8.0, y, p.y)
				return maxf((q.length() * hx - R) * 0.85, absf(p.y - h * 0.5) - h * 0.5) - RockShape.n2.get_noise_2d(roundf(a * 9.0) * 23.0, roundf(p.y / 26.0) * 31.0) * 3.0
		return 1e9

var prims: Array[Prim] = []
var lime: Array = []
var grass_above := -3.0
var grass_bare := 0.0
## Walls people have painted behind their houses: {"at": [x, z], "r": [m, m], "angles": [from, to], "y": [from, to], "much"}
var painted: Array = []
var spots: Array = [] # [x, y, z, radius, "bare" or "lime" or "wet"]
## Up to this height the side away from the sun stays dark with damp.
var damp := 0.0
func _init(d: Dictionary) -> void:
	for q in d.shape: prims.append(Prim.new(q))
	lime = d.get("limewash", []); grass_above = d.get("grass_above", -3.0); spots = d.get("spots", []); painted = d.get("painted", []); damp = d.get("damp", 0.0)
func prim(kind: String) -> Prim:
	for q in prims:
		if q.kind == kind: return q
	return null
func prims_of(kind: String) -> Array[Prim]:
	return prims.filter(func(q: Prim) -> bool: return q.kind == kind)
# Beds of rock: hard ledges stand out, soft beds sink in, broken by upright joints.
static func rough(p: Vector3, d: float, amp: float, bed: float) -> float:
	if d > amp * 4.0 or d < -amp * 5.0: return d
	var u := (p.y + n1.get_noise_3dv(p * 0.5) * 14.0) / bed; var fr := u - floorf(u)
	var j := n2.get_noise_3dv(p * Vector3(1.0, 0.22, 1.0)); var m := n1.get_noise_3dv(p * 1.3)
	return d - amp * ((smoothstep(0.0, 0.8, fr) - smoothstep(0.86, 1.0, fr)) * 0.55 - 0.3 + absf(j) * -1.5 + 0.35 + m * 0.9)
func sdf(p: Vector3) -> float:
	var d := 1e9
	for q in prims:
		if q.gorge:
			d = q.gorge.of(p, d)
			continue
		var e := q.dist(p)
		if q.amp > 0.0:
			var x := rough(p, e, q.amp, q.bed); e = x if q.calm > 1e8 else lerpf(x, e, smoothstep(q.calm - 3.0, q.calm, p.y))
		match q.mode:
			"add": d = smin(d, e, q.k) if d < 1e8 else e
			"cut": d = smax(d, -e, q.k)
			"keep": d = smax(d, e, q.k)
	return d
## Plain stone stands between damp and limewash, so that white fades into plain stone and never through damp. What is
## below PLAIN look/land.gdshader paints as damp, and white begins at 0.35.
const PLAIN := 0.18
const DAMP := 0.0
## Limewash, grass allowed, and how much light the stone gives back.
func tint(p: Vector3, n: Vector3) -> Vector3:
	var l := PLAIN
	for b in lime: # [bottom, top, strength, steepest up-facing allowed]
		l = maxf(l, smoothstep(b[0] - 2.5, b[0], p.y) * smoothstep(b[1] + 0.8, b[1], p.y) * b[2] * smoothstep(b[3] + 0.12, b[3], n.y))
	var grass := 1.0 if p.y > grass_above else 0.12
	var light := 1.0
	for q in prims:
		if q.cliffs and p.y > q.at.y + 1.0:
			var from := Vector2(p.x, p.z) - q.axis(p.y - q.at.y)
			if (q.cliffs.windy(from.angle()) > 0.5 and n.y < 0.95) or q.cliffs.bare(from.angle()) > 0.3: grass = 0.12
	var mossy := 0.0 # moss and damp with no edge, where the recipe says "fades"
	for q in prims:
		if q.gorge:
			var here := q.gorge.paint(p, n)
			if here.z > 0.0: l = PLAIN
			if here.x > 0.0: l = DAMP
			if here.y < 1.0: grass = 0.12
	for one: Dictionary in painted:
		if one.has("fades"):
			mossy = maxf(mossy, _moss(p, n, one))
			continue
		var off := Vector2(p.x, p.z) - v2(one["at"])
		var ends := 0.03 * n1.get_noise_1d(p.y * 9.0)
		var y := p.y
		if one.has("uneven"): # an old water line: it wanders a little, and in places it is gone
			y += one["uneven"] * n1.get_noise_2d(off.angle() * 70.0, one["y"][0])
			if n1.get_noise_2d(off.angle() * 45.0 + 300.0, one["y"][0]) < -0.12: continue
		if n.y < 0.55 and y > one["y"][0] and y < one["y"][1] and off.length() > one["r"][0] and off.length() < one["r"][1] and fposmod(off.angle(), TAU) > one["angles"][0] + ends and fposmod(off.angle(), TAU) < one["angles"][1] + ends:
			l = maxf(l, one["much"]) if one["much"] > PLAIN else DAMP # 0: moss, where the lee keeps it damp
	for one: Array in spots:
		if p.distance_to(v3(one)) < one[3]:
			match one[4]:
				"bare": grass = 0.12
				"lime": l = 1.0; grass = 0.12
				"wet": l = DAMP; light = 0.45; grass = 0.12
	if mossy > 0.0 or painted.any(func(one: Dictionary) -> bool: return one.has("fades")):
		if damp > 0.0:
			mossy = maxf(mossy, _shade(p) * smoothstep(0.95, 0.7, absf(n.y)) * smoothstep(0.55, 0.0, n.z))
		if l <= PLAIN:
			l = lerpf(l, DAMP, mossy)
	elif damp > 0.0 and absf(n.y) < 0.8 and n.z < 0.25 and _shaded(p) and l <= PLAIN:
		l = DAMP
	return Vector3(l, grass, light)
## How much moss a painted wall has at a point, 0 to 1: it thins out over some metres at each of its ends.
func _moss(p: Vector3, n: Vector3, one: Dictionary) -> float:
	var off := Vector2(p.x, p.z) - v2(one["at"])
	var far := off.length()
	var turn := fposmod(off.angle(), TAU)
	var wander := 9.0 * n1.get_noise_3dv(p * 2.0)
	var fade := 7.0
	return float(one.get("share", 1.0)) * smoothstep(0.75, 0.4, n.y) \
			* smoothstep(-fade, fade, (turn - one["angles"][0]) * far + wander) * smoothstep(-fade, fade, (one["angles"][1] - turn) * far + wander) \
			* smoothstep(-fade, fade, far - one["r"][0] + wander) * smoothstep(-fade, fade, one["r"][1] - far + wander) \
			* smoothstep(one["y"][0] - 1.0, one["y"][0] + 1.0, p.y) * smoothstep(one["y"][1] + 3.0, one["y"][1] - 3.0, p.y)


## The side of a hill, or of the whole island below its rim, that no sun ever dries. The damp climbs as high as `damp`
## in the middle of that side and sinks towards its ends, with an uneven edge.
func _shaded(p: Vector3) -> bool:
	return _in_shade(p, 0.0) > 0.5
func _shade(p: Vector3) -> float:
	return _in_shade(p, 5.0)
## 0 to 1. `fade`: metres over which it begins and ends, 0 for a sharp edge.
func _in_shade(p: Vector3, fade: float) -> float:
	var on := Vector2(p.x, p.z)
	var way := on
	if p.y > 0.5:
		var least := 1e9
		for q in prims:
			if q.kind == "hill":
				var from := on - q.axis(p.y - q.at.y)
				if from.length() - q.smooth_r(p.y - q.at.y) < least:
					least = from.length() - q.smooth_r(p.y - q.at.y)
					way = from if least < 25.0 else on
	var north := -way.normalized().y
	if north < (0.15 if fade == 0.0 else 0.05):
		return 0.0
	var uneven := n1.get_noise_2d(p.x * 2.5, p.z * 2.5) * 16.0
	var top := damp * smoothstep(0.1, 0.75, north) + uneven
	var foot := -34.0 * smoothstep(0.1, 0.75, north) + uneven
	if fade == 0.0:
		return 1.0 if p.y < top and p.y > foot else 0.0
	return smoothstep(-fade, fade, top - p.y) * smoothstep(-fade, fade, p.y - foot) * smoothstep(0.05, 0.3, north)
func ground(x: float, z: float, y: float) -> float:
	for i in 500:
		if sdf(Vector3(x, y, z)) < 0.05: return y
		y -= 0.35
	return -999.0
func edge(a: float, y: float, far: float, o := Vector2.ZERO) -> Vector3: # from outside towards the middle
	var r := far
	while r > 1.0:
		var p := Vector3(o.x + cos(a) * r, y, o.y + sin(a) * r)
		if sdf(p) < 0.1: return p
		r -= 0.5
	return Vector3(o.x, y, o.y)
