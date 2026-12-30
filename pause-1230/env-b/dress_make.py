import re
B='/tmp/claude-0/s/599889995537/scratchpad/env-b/'
p=B+'work/kitewake/sky/island_maker.gd';s=open(p).read()
if '_dressed_deck' not in s:
    old='''	var plant: bool = SkyPieces.about(called).get("ink", false) and called != "rim_stone"
	if called == "rim_stone":'''
    assert s.count(old)==1
    s=s.replace(old,'''	var plant: bool = SkyPieces.about(called).get("ink", false) and called != "rim_stone"
	if called == "deck" and _style.has("deck_wear"):
		for at: Transform3D in places:
			_worn_deck(points, ways, colours, at, _style["deck_wear"], into)
		return
	if called == "rim_stone":''')
    old='''## The map's plain shapes as rock, a little inside them'''
    assert s.count(old)==1
    s=s.replace(old,'''## A harbour's deck as its weather has left it: all of it is wood, so no moss grows on it, and what blows about on the
## island lies along its edges, where no kite sweeps it away. "deck_wear": {"boards": the colour they have turned to,
## "lies": colour of what lies at the edge, "reach": m it comes in at most, "spots": colour of old marks, "many": 0 to 1}
func _worn_deck(points: PackedVector3Array, ways: PackedVector3Array, colours: PackedColorArray, at: Transform3D, wear: Dictionary, into: SkyKit.Bag) -> void:
	var size := at.basis.get_scale()
	var turn := at.basis.orthonormalized()
	var boards := Color.html(wear["boards"])
	var lies := Color.html(wear["lies"])
	var spots := Color.html(wear.get("spots", wear["boards"]))
	var reach: float = wear["reach"]
	var noise := FastNoiseLite.new() # not the island's dice: nothing else changes with it
	noise.seed = int(_style.get("seed", 1))
	noise.frequency = 0.16
	var first := into.v.size()
	var here := func(p: Vector3, base: Color) -> Color:
		var limed := base.s < 0.2
		var on := base if limed else base.lerp(boards, 0.6)
		var x := p.x * size.x
		var z := p.z * size.z
		var many := 0.5 + 0.5 * noise.get_noise_2d(x * 0.8 + 300.0, z * 0.8)
		on = on.lerp(spots, smoothstep(1.0 - float(wear.get("many", 0.0)), 1.1 - float(wear.get("many", 0.0)), many) * (0.35 if limed else 0.6))
		var inside := minf(15.0 * size.x - absf(x), 30.0 * size.z - absf(z)) if p.x > -15.45 else 3.5 * size.z - absf(z - 4.0 * size.z)
		var line := reach * clampf(0.5 + 0.9 * noise.get_noise_2d(x, z), 0.0, 1.0) # how far it comes in here
		return on.lerp(lies, 0.94 * smoothstep(line, line - 0.45 * reach, inside))
	for i in range(0, points.size(), 3):
		var three: Array[Vector3] = [points[i], points[i + 1], points[i + 2]]
		var up := (ways[i] + ways[i + 1] + ways[i + 2]).y > 2.4
		if not up or (points[i].y < -0.1 and points[i].x > -15.45): # sides, joists
			for k in 3:
				into.v.append(at * three[k])
				into.n.append(turn * ways[i + k])
				into.c.append(colours[i + k] if colours[i + k].s < 0.2 else colours[i + k].lerp(boards, 0.6))
			continue
		var open: Array = [three]
		while not open.is_empty(): # small enough for an edge that runs in and out
			var one: Array = open.pop_back()
			var far := 0
			for k in 3:
				if ((one[k] - one[(k + 1) % 3]) * size).length() > ((one[far] - one[(far + 1) % 3]) * size).length():
					far = k
			var a: Vector3 = one[far]
			var b: Vector3 = one[(far + 1) % 3]
			var c: Vector3 = one[(far + 2) % 3]
			if ((a - b) * size).length() > 1.9:
				var half := (a + b) * 0.5
				open.append([a, half, c])
				open.append([half, b, c])
				continue
			for p: Vector3 in [a, b, c]:
				into.v.append(at * p)
				into.n.append(turn * ways[i])
				into.c.append(here.call(p, colours[i]))
	if into is SkySoftKit.SoftBag:
		(into as SkySoftKit.SoftBag).wood.append_array([first, into.v.size()])


'''+old)
    open(p,'w').write(s)
for f,w in (('ladle','{"boards": "#8d745a", "lies": "#c3bdb2", "reach": 2.2, "spots": "#4a4340", "many": 0.45}'),('long_breath','{"boards": "#8f7f70", "lies": "#f2f5fa", "reach": 4.0}')):
    p=B+'work/kitewake/sky/islands/%s.json'%f;s=open(p).read()
    s=re.sub(r'\n *"deck_wear": \{[^}]*\},','',s)
    s=re.sub(r'(\n *"seed":|\n *"winch":)',r'\n  "deck_wear": '+w+r',\1',s,count=1)
    import json;assert 'deck_wear' in json.loads(s)
    open(p,'w').write(s)
print('made')
