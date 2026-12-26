import sys
root=sys.argv[1]
def sub(p,prs):
    p=root+'/'+p;s=open(p).read()
    for a,b in prs:
        assert s.count(a)==1,(p,a,s.count(a)); s=s.replace(a,b)
    open(p,'w').write(s)
sub('flights/pascos_stairs.json',[
('"to": 172, "place": "first_air", "circle": 270,','"to": 172, "place": "first_air", "seeds": 160,'),
('"to": 234, "place": "washing_air", "circle": 270,','"to": 234, "place": "washing_air", "seeds": 160,'),
('"to": 283, "place": "dark_air", "circle": 270,','"to": 283, "place": "dark_air", "seeds": 160,')])
open(root+'/flights/pieces/climb.gd','w').write('''extends FlightPiece
## Reach a height in warm air. {"piece": "climb", "to": metres above the cloud, "place": the column}
## Done inside that column at the line or higher, however he got there. Without "place" the height is enough.
## "seeds": so many golden seeds hang in the column from the line up, while this step lasts: that is the goal to see.
## Whoever gets high elsewhere has lost nothing: `way` leads to the column, and nobody calls it the wrong way.


func tick(_delta: float) -> StringName:
	return DONE if is_high() and (not step.has("place") or _over(step["place"])) else &""


func is_high() -> bool:
	return facts.height(player()) >= float(step["to"])


func target() -> Vector3:
	return super.target() if step.has("place") else player().position


func _over(id: String) -> bool:
	var middle := facts.map.place(id)
	return Vector2(player().position.x - middle.x, player().position.z - middle.z).length() <= LaneMap.warm_radius(facts.map.air_called(id))
''')
sub('flights/runner.gd',[
('var _learnt := 0.0\n','var _learnt := 0.0\n## Seconds off the way, also when nobody says so.\nvar _off_way := 0.0\n## The golden seeds at the top of a climb.\nvar _crown: Node3D = null\n'),
('	piece = null\n	if step >=','	piece = null\n	_show_crown()\n	if step >='),
('astray = off > (ASTRAY if facts.astray == 0.0 else ASTRAY_BACK)','astray = off > (ASTRAY if _off_way == 0.0 else ASTRAY_BACK)'),
('	facts.astray = facts.astray + delta if astray else 0.0\n	way = piece.target() if facts.astray >= ASTRAY_SECONDS else Vector3.INF\n','''	_off_way = _off_way + delta if astray else 0.0
	# High enough already: the arrow leads to the seeds, and nobody says "wrong way".
	facts.astray = 0.0 if piece != null and piece.has_method(&"is_high") and piece.call(&"is_high") else _off_way
	way = piece.target() if _off_way >= ASTRAY_SECONDS else Vector3.INF


## As in flight 1, golden seeds are where to go: in the step's own column, from its line to the column's top.
func _show_crown() -> void:
	if is_instance_valid(_crown):
		_crown.queue_free()
	_crown = null
	if step >= flight["steps"].size() or not flight["steps"][step].has("seeds") or not ResourceLoader.exists(SEEDS):
		return
	var now: Dictionary = flight["steps"][step]
	var air := facts.map.air_called(now["place"])
	var line := float(flight.get("sea_level", 0.0)) + float(now["to"])
	_crown = (load(SEEDS) as GDScript).call(&"column", Vector3(air["at"][0], line, air["at"][1]), LaneMap.warm_radius(air), float(air["top"]) - line, LaneMap.lift(air), int(now["seeds"]))
	_world.add_child.call_deferred(_crown)
'''),
('const LEARNT := 1.2\n','const LEARNT := 1.2\nconst SEEDS := "res://look/effects/seeds.gd"\n'),
])
sub('flights/runner.gd',[
('astray = off > (ASTRAY if _off_way == 0.0 else ASTRAY_BACK)','astray = off > (ASTRAY if _off_way == 0.0 else (ASTRAY_HIGH if high else ASTRAY_BACK))'),
('	facts.astray = 0.0 if piece != null and piece.has_method(&"is_high") and piece.call(&"is_high") else _off_way\n','	facts.astray = 0.0 if high else _off_way\n'),
('	var astray := false\n','	var astray := false\n	var high: bool = piece != null and piece.has_method(&"is_high") and piece.call(&"is_high")\n'),
('const ASTRAY_BACK := 55.0\n','const ASTRAY_BACK := 55.0\n## For somebody who is high enough and only has to fly into the column.\nconst ASTRAY_HIGH := 12.0\n')])
