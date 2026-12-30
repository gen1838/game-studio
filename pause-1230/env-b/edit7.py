import json,os
B='/tmp/claude-0/s/599889995537/scratchpad/env-b/'
p='sky/place_things.gd'; s=open(p).read()
a='		"rubble": _rubble(m, p)\n'; assert s.count(a)==1
s=s.replace(a,a+'		"quilts": _quilts(m, p)\n		"bent_pines": _bent_pines(m, p)\n')
s+='''

## Quilts airing: over long rails, and out of the gables of every house. Nobody lives here who could need so many.
## {"rails": [[x, z, x, z], ...], "houses": {"<piece>": [m the wall stands from the middle, m high the quilt hangs]}, "colours"}
static func _quilts(m: IslandMaker, p: Dictionary) -> void:
	const WIDE := 1.7
	var kit := m._kit
	var tones: Array[Color] = []
	for one: String in p["colours"]:
		tones.append(Color.html(one))
	for rail: Array in p["rails"]:
		var from := Vector2(rail[0], rail[1])
		var to := Vector2(rail[2], rail[3])
		var count := maxi(1, int(from.distance_to(to) / (WIDE + 0.35)))
		var tops: Array[Vector3] = []
		for i in count + 1:
			var on := from.lerp(to, float(i) / count)
			var y := m._drawn_ground(Vector3(on.x, m.rock.ground(on.x, on.y, 12.0), on.y))
			tops.append(Vector3(on.x, y + 1.75, on.y))
			kit.beam(Vector3(on.x, y - 0.5, on.y), tops[i], 0.16, SkyKit.WOOD)
		for i in count:
			var a := tops[i]
			var b := tops[i + 1]
			if absf(a.y - b.y) > 1.2:
				continue
			kit.beam(a, b, 0.12, SkyKit.WOODL)
			if kit.r.randf() < 0.08:
				continue
			var way := (b - a).normalized()
			var side := way.cross(Vector3.UP).normalized()
			var middle := (a + b) * 0.5 + Vector3.UP * 0.1
			_quilt(kit, middle, way, (side * 0.16 + Vector3.DOWN).normalized(), WIDE, kit.r.randf_range(1.0, 1.35), tones)
			_quilt(kit, middle, way, (side * -0.16 + Vector3.DOWN).normalized(), WIDE, kit.r.randf_range(0.8, 1.3), tones)
	for called: String in p["houses"]:
		var wall: Array = p["houses"][called]
		for at: Transform3D in m.out.pieces.get(called, []):
			for end: float in [1.0, -1.0]:
				for off: float in [-1.1, 1.1]:
					if kit.r.randf() < 0.22:
						continue
					var top := at * Vector3(off, float(wall[1]) + kit.r.randf_range(-0.15, 0.15), end * (float(wall[0]) + 0.14))
					var way := (at.basis * Vector3.RIGHT).normalized()
					var out_by := (at.basis * Vector3(0.0, 0.0, end)).normalized()
					kit.beam(top - way * 0.95 + out_by * 0.1, top + way * 0.95 + out_by * 0.1, 0.09, SkyKit.WOOD)
					_quilt(kit, top + out_by * 0.1, way, (out_by * 0.05 + Vector3.DOWN).normalized(), 1.5, kit.r.randf_range(1.5, 2.0), tones)


## One quilt of patches that hangs from `top`.
static func _quilt(kit: SkyKit, top: Vector3, way: Vector3, down: Vector3, wide: float, long: float, tones: Array[Color]) -> void:
	var out_by := way.cross(-down).normalized()
	var first := kit.r.randi() % tones.size()
	var other := (first + 1 + kit.r.randi() % (tones.size() - 1)) % tones.size()
	for i in 3:
		for j in 3:
			var on := top + way * wide * ((i - 1) / 3.0) + down * long * ((j + 1) / 3.0)
			var tone := tones[first if (i + j) % 2 == 0 else other]
			kit.box(Transform3D(Basis(way, -down, out_by), on), Vector3(wide / 3.0, long / 3.0, 0.13), kit.vary(tone, 0.05))


## Young pines tied down so that they grow into ribs, and a rack of finished ribs beside them.
## {"at": [x, z], "yaw": where they bend to, "count", "rack": [x, z, yaw]}
static func _bent_pines(m: IslandMaker, p: Dictionary) -> void:
	const BOW := 2.5
	var kit := m._kit
	var middle := RockShape.v2(p["at"])
	var way := Vector3(sin(p["yaw"]), 0.0, cos(p["yaw"]))
	var side := way.cross(Vector3.UP)
	var bark := Color(0.40, 0.29, 0.21)
	for i in int(p["count"]):
		var on := Vector3(middle.x, 0.0, middle.y) + side * (i - (int(p["count"]) - 1) * 0.5) * 2.4
		on.y = m._drawn_ground(Vector3(on.x, m.rock.ground(on.x, on.z, 12.0), on.z)) - 0.2
		var bow := BOW * kit.r.randf_range(0.85, 1.1)
		var last := on
		for k in range(1, 8):
			var turn := k / 7.0 * 1.85
			var next := on + way * bow * (1.0 - cos(turn)) + Vector3.UP * bow * sin(turn)
			kit.rod(last, next, 0.15 - k * 0.014, 0.136 - k * 0.014, bark, 6)
			if k > 3:
				kit.blob(next, Vector3(0.5, 0.34, 0.5) * (1.25 - k * 0.08), Color(0.25, 0.38, 0.30))
			last = next
		kit.rod(last, Vector3(last.x, on.y, last.z) + way * 0.4, 0.035, 0.035, Color(0.72, 0.62, 0.45), 5)
	var rack: Array = p["rack"]
	var foot := m._drawn_ground(Vector3(rack[0], m.rock.ground(rack[0], rack[1], 12.0), rack[1]))
	var x := kit.at(Vector3(rack[0], foot, rack[1]), rack[2])
	for q: float in [-2.0, 2.0]:
		kit.beam(x * Vector3(q, -0.4, 0.0), x * Vector3(q, 2.3, 0.0), 0.18, SkyKit.WOOD)
	kit.beam(x * Vector3(-2.2, 2.2, 0.0), x * Vector3(2.2, 2.2, 0.0), 0.14, SkyKit.WOOD)
	for i in 9: # ribs leaning on it, all with the same bend
		var last := x * Vector3((i - 4) * 0.42, 0.0, 1.1)
		for k in range(1, 6):
			var t := k / 5.0
			var next := x * Vector3((i - 4) * 0.42, 3.1 * t, 1.1 - 1.25 * sin(t * PI * 0.62))
			kit.rod(last, next, 0.06, 0.06, SkyKit.WOODL.lightened(0.12), 5)
			last = next
'''
open(p+'.n','w').write(s); os.replace(p+'.n',p)
p='sky/islands/long_breath.json'; d=json.load(open(p))
d['machines']+=[
 {"type":"quilts","colours":["#8ea0ab","#93a18d","#d6cebc","#a39cab","#a58f7d","#b9b3a4"],
  "rails":[[81,10,85,25],[75,22,77,36],[59,47,47,56],[83,-13,80,-31],[60,-30,51,-43],[33,38,26,50]],
  "houses":{"longbreath_low":[2.75,3.3],"longbreath_tall":[2.55,4.5],"longbreath_store":[2.5,3.2]}},
 {"type":"bent_pines","at":[66,-38],"yaw":1.2,"count":5,"rack":[76,-36,1.4]}]
for q in d['props']:
    if q['type']=='washing': q['colours']=["#d6cebc","#8ea0ab","#93a18d"]; print(q)
json.dump(d,open(p+'.n','w'),indent=1,ensure_ascii=False); os.replace(p+'.n',p)
json.dump(d,open(B+'next/long_breath.json','w'),indent=1,ensure_ascii=False)
