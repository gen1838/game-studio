import sys
root=sys.argv[1]
def sub(p,prs):
    p=root+'/'+p;s=open(p).read()
    for a,b in prs:
        assert s.count(a)==1,(p,a,s.count(a)); s=s.replace(a,b)
    open(p,'w').write(s)
sub('flights/the_letter.json',[
('  "race_to": "doorstep.harbour",\n','  "race_to": "doorstep.harbour",\n  "race_from": {"within": 2700, "step": "dive"},\n'),
('"when": {"after": "a1_f1_005"}}','"when": {"after": "a1_f1_005", "step": "learn_dive"}}'),
('"when": {"done": "learn_dive"}}','"when": {"done": "learn_dive", "step": "learn_climb"}}'),
('"when": {"after": "a1_f1_060"}}','"when": {"after": "a1_f1_060", "step": "learn_climb"}}'),
('"when": {"after": "a1_f1_007", "done": "learn_climb"}}','"when": {"step": "learn_seeds"}}'),
('"when": {"after": "a1_f1_008", "done": "learn_seeds"}}','"when": {"step": "dive"}}'),
])
sub('flights/runner.gd',[
('	_watch_race()\n','	_watch_race()\n	_leave_lesson()\n'),
('func _on_landed(kite','''## "race_from": {"within": metres to `race_to`, "step": id}: whoever flies on without the lesson has begun the race.
## From there back to the lesson would be the long way, and nothing may wait for something that nobody does.
func _leave_lesson() -> void:
	if lesson.is_empty() or not flight.has("race_from") or _to_race_goal() > float(flight["race_from"]["within"]):
		return
	for i in flight["steps"].size():
		if flight["steps"][i]["id"] == flight["race_from"]["step"]:
			_take(i)
			return


func _to_race_goal() -> float:
	return facts.player.position.distance_to(facts.map.place(flight["race_to"]))


func _on_landed(kite'''),
('		astray = off > (ASTRAY if facts.astray == 0.0 else ASTRAY_BACK)\n','''		astray = off > (ASTRAY if facts.astray == 0.0 else ASTRAY_BACK)
		# Off to the race instead of the lesson is a way too: soon "race_from" makes it the right one.
		if astray and not lesson.is_empty() and flight.has("race_from"):
			var home := facts.map.place(flight["race_to"]) - facts.player.position
			astray = absf(rad_to_deg(Vector2(ahead.x, ahead.z).angle_to(Vector2(home.x, home.z)))) > ASTRAY_BACK
'''),
('			before["said"][key] = before["seconds"]\n','			before["said"][key] = before["seconds"]\n	before["been"] = facts.been.duplicate()\n'),
])
sub('flights/facts.gd',[
('var time_in: Dictionary[String, float] = {}\n','var time_in: Dictionary[String, float] = {}\n## Columns and clouds he has been in, also before he was put back.\nvar been: Array[String] = []\n'),
('			time_in[id] = time_in.get(id, 0.0) + delta\n','			time_in[id] = time_in.get(id, 0.0) + delta\n			if id not in been:\n				been.append(id)\n'),
('"time_in": time_in.duplicate()','"time_in": time_in.duplicate(), "been": been.duplicate()'),
('			return time_in.has(value)\n','			return value in been\n'),
('			return not time_in.has(value)\n','			return value not in been\n'),
])
