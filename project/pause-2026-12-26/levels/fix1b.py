import sys
root=sys.argv[1]
def sub(p,prs):
    p=root+'/'+p;s=open(p).read()
    for a,b in prs:
        assert s.count(a)==1,(p,a,s.count(a)); s=s.replace(a,b)
    open(p,'w').write(s)
sub('flights/the_letter.json',[('{"within": 2700, "step": "dive"}','{"within": 2700, "below": 300, "step": "dive"}')])
sub('flights/runner.gd',[
('''## "race_from": {"within": metres to `race_to`, "step": id}: whoever flies on without the lesson has begun the race.
## From there back to the lesson would be the long way, and nothing may wait for something that nobody does.
''','''## "race_from": {"within": metres to `race_to`, "below": height, "step": id}: whoever flies on without the lesson has
## begun the race. Nothing may wait for something that nobody does. Higher up is somebody who only holds the nose up:
## he still needs to be told how to come down.
'''),
('	if lesson.is_empty() or not flight.has("race_from") or _to_race_goal() > float(flight["race_from"]["within"]):\n','	if lesson.is_empty() or not _may_race() or facts.player.position.distance_to(facts.map.place(flight["race_to"])) > float(flight["race_from"]["within"]):\n'),
('func _to_race_goal() -> float:\n	return facts.player.position.distance_to(facts.map.place(flight["race_to"]))\n','func _may_race() -> bool:\n	return flight.has("race_from") and facts.height(facts.player) < float(flight["race_from"]["below"])\n'),
('not lesson.is_empty() and flight.has("race_from"):','not lesson.is_empty() and _may_race():'),
])
