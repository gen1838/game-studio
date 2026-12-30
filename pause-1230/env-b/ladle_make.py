import json,re
K='/tmp/claude-0/s/599889995537/scratchpad/env-b/work/kitewake/'
def ed(f,rs):
    s=open(K+f).read()
    for a,b in rs:
        assert s.count(a)==1,(s.count(a),a[:100]);s=s.replace(a,b)
    open(K+f,'w').write(s)
# washing: a sheet as thick as cloth on a line, closed all round, so that it does not shade itself in stripes
ed('sky/kit.gd',[('		c.quad(a0, a1, m1, m0, k); c.quad(m0, m1, e1, e0, k)\n','''		_sheet([a0, m0, e0], [a1, m1, e1], k)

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
''')])
ed('sky/place_things.gd',[('["#f3ead0", "#c9554a", "#6f8fb0", "#e9d9b0"]','["#f3ead0", "#8fae84", "#6f8fb0", "#e9d9b0"]'),
('				m.ramps.append(row[k])\n','''				m.ramps.append(row[k])
		for side: Array in [[0, 1], [5, 4]]: # its bank runs out gently instead of falling as a wall
			var foot: Vector3 = row[side[0]]
			var top: Vector3 = row[side[1]]
			var out_by := Vector3(foot.x - top.x, 0.0, foot.z - top.z).normalized()
			for turns in 2:
				var falls: float = top.y - foot.y
				if falls < 0.3 or falls > 3.5:
					break
				foot = top + out_by * maxf(falls * 2.4, 0.9)
				foot.y = m._drawn_ground(Vector3(foot.x, top.y, foot.z)) + 0.02
			if absf(foot.y - top.y) < 3.5:
				row[side[0]] = foot
'''),
('		"edge_path": _edge_path(m, p)\n','''		"edge_path": _edge_path(m, p)
		"homesteads": _homesteads(m, p)
		"sack_poles": _sack_poles(m, p)
''')])
s=open(K+'sky/place_things.gd').read().rstrip('\n')+'''


## Houses here and there on the ground and on the terraces, every door towards one place and with a way out.
## {"kinds": [...], "count", "x", "z", "y": [from, to], "face": [x, z], "clear": m apart, "slope", "steam", "earth", "seed"}
static func _homesteads(m: IslandMaker, p: Dictionary) -> void:
	var kit := m._kit
	var before: int = kit.r.state
	var dice := RandomNumberGenerator.new() # its own: what is given to one house moves no other thing
	dice.seed = int(p["seed"])
	var made := 0
	for i in int(p["count"]) * 120:
		if made >= int(p["count"]):
			break
		var x := dice.randf_range(p["x"][0], p["x"][1])
		var z := dice.randf_range(p["z"][0], p["z"][1])
		var turn := dice.randf_range(-0.3, 0.3)
		var scale := dice.randf_range(0.95, 1.1)
		var y := m.rock.ground(x, z, float(p["y"][1]) + 4.0)
		var at := Vector3(x, y, z)
		if y < p["y"][0] or y > p["y"][1] or kit.near_house(at, p["clear"]) or kit.near_step(at, 5.0) or m._near_deck(at, 8.0) or m._in_lane(at) \\
				or absf(m.rock.ground(x + 1.5, z, y + 4.0) - y) + absf(m.rock.ground(x, z + 1.5, y + 4.0) - y) > p["slope"]:
			continue
		var yaw := atan2(float(p["face"][0]) - x, float(p["face"][1]) - z) + turn
		var kind: String = p["kinds"][made % p["kinds"].size()]
		if not m._stands(at, yaw, 1.6, 1.1):
			continue
		var stands := _at_its_door(m, kind, kit.at(at, yaw, scale))
		if absf(stands.origin.y - y) > 1.6 or not _has_yard(m, kind, stands):
			continue
		kit.houses.append(stands.origin)
		m.piece(kind, stands, fposmod(x * 0.618 + z * 0.377, 1.0) < float(p["steam"]))
		m._beside(kind, stands)
		_doorstep(m, kind, stands, p["earth"])
		made += 1
	if made < int(p["count"]):
		push_warning("homesteads: room for %d of %d" % [made, p["count"]])
	kit.r.state = before


## Leaning poles from which sacks hang over the rim, each with a pennant in the wind. Nothing tall may grow round them.
## {"at": [[x, z, turn in degrees], ...]}
static func _sack_poles(m: IslandMaker, p: Dictionary) -> void:
	for one: Array in p["at"]:
		var at := Vector3(one[0], 0.0, one[1])
		at.y = m._drawn_ground(Vector3(at.x, m.rock.ground(at.x, at.z, 160.0), at.z))
		var x := m._kit.at(at, deg_to_rad(one[2]))
		m.piece("sack_hanger", x)
		m.piece("sack_pennant", m._kit.at(x * Vector3(0.0, 14.45, -0.94), -0.245)) # with the wind, as every flag here
		for r: float in [0.0, 9.0, 18.0, 25.0]:
			for i in 10:
				m._kit.houses.append(at + Vector3(r, 0.0, 0.0).rotated(Vector3.UP, TAU * i / 10.0))
'''
open(K+'sky/place_things.gd','w').write(s)
# no red washing on Halfloaf's high poles
h=json.load(open(K+'sky/islands/halfloaf.json'))
for x in h['props']:
    if x['type']=='washing_masts':x['colours']=[{'#c9554a':'#8fae84'}.get(c,c) for c in x['colours']]
json.dump(h,open(K+'sky/islands/halfloaf.json','w'),indent=1,ensure_ascii=False)
# pieces
s=open(K+'sky/pieces.json').read()
D={'ladle_house':[[0.45,5.7,1.05,0]],'ladle_low':[[-1.14,3.36,.59,0]],'ladle_shop':[[-1.68,2.86,.76,0]],'ladle_tall':[[-.94,2.96,.58,0]]}
for k,d in D.items():
    a='"%s": {'%k;assert s.count(a)==1;s=s.replace(a,a+'"door": %s, '%json.dumps(d)+('' if k=='ladle_house' else '"reach": 45, '))
i=s.index('  "shrug_house"')
s=s[:i]+'''  "sack_hanger": {"file": "res://props/soft/sack_hanger.glb", "kinds": true, "size": [5.6, 18.6, 4.7], "solid": false, "triangles": 840, "far": 900},
  "sack_pennant": {"file": "res://props/soft/sack_pennant.glb", "kinds": true, "size": [6.0, 2.0, 0.1], "solid": false, "triangles": 168, "wave": 1.6},
'''+s[i:]
json.loads(s);open(K+'sky/pieces.json','w').write(s)
# map: the two household decks and the rock under Arne's
m=json.load(open(K+'flights/map.json'));e=m['islands']['ladle']
e['decks']['inga']={"at":[841,236,1425],"yaw":125,"length":40,"width":16}
e['decks']['arne']={"at":[1162,262,1395],"yaw":320,"length":40,"width":24}
e['hills'].append({"at":[1162,150,1395],"foot":44,"top":15,"height":105})
t=open(K+'flights/map.json').read();i=t.index('    "ladle": ');j=t.index('\n',i);t=t[:i]+'    "ladle": '+json.dumps(e,ensure_ascii=False)+(',' if t[i:j].rstrip().endswith(',') else '')+t[j:]
json.loads(t);open(K+'flights/map.json','w').write(t)
# recipe
f=K+'sky/islands/ladle.json';s=open(f).read()
def r(a,b):
    global s
    assert s.count(a)==1,a;s=s.replace(a,b)
r('"14": {"levels": [0, 28], "pow": 1.0, "soft": 3}}','"14": {"levels": [0, 28], "pow": 1.0, "soft": 3}, "15": {"levels": [0, 40, 78], "pow": 0.9, "soft": 3}}')
r('  "bells": {','  "decks": {"inga": "planks", "arne": "stone"},\n  "bells": {')
r('"yaw": 1.2, "earth": ["#8d8172", 8.5, 9.5, 0.4, 5.5]},','"yaw": 1.2, "earth": ["#a29b8d", 8.5, 9.5, 0.4, 5.5]},')
r('"at": [36, -56], "yaw": 2.3}\n','''"at": [36, -56], "yaw": 2.3},
    {"type": "sack_poles", "at": [[-19, 212, 0], [18.79, -215.99, 6], [125.18, -177.62, -36]]},
    {"type": "lane", "colour": "#a29b8d", "wide": 4, "through": [[-26, 6], [-14, 26], [6, 39], [28, 32], [42, 12], [50, -10], [57, -32], [56, -52], [46, -65]]},
    {"type": "lane", "colour": "#a29b8d", "wide": 3, "through": [[6, 39], [2, 62], [-8, 84]]},
    {"type": "homesteads", "kinds": ["ladle_low", "ladle_tall", "ladle_shop", "ladle_tall"], "count": 24, "x": [-110, 110], "z": [-110, 110], "y": [-4, 8], "face": [36, -56], "clear": 14, "slope": 2.2, "steam": 0.7, "earth": "#a29b8d", "seed": 61},
    {"type": "homesteads", "kinds": ["ladle_low", "ladle_shop", "ladle_tall"], "count": 20, "x": [-250, 250], "z": [-250, 250], "y": [18, 100], "face": [36, -56], "clear": 14, "slope": 2.6, "steam": 0.5, "earth": "#a29b8d", "seed": 62}
''')
i=s.index('    {"type": "scatter", "what": "house", "count": 24');j=s.index('    {"type": "scatter", "what": "pine"')
s=s[:i]+''.join('    {"type": "scatter", "what": "%s", "count": 5, "x": [-255, 255], "z": [-255, 255], "y": [100, 134], "slope": 1.6, "clear": 12},\n'%k for k in('ladle_row_a','ladle_row_b','ladle_row_c'))+s[j:]
json.loads(s);open(f,'w').write(s)
