import sys
def sub(p,prs):
    s=open(p).read()
    for a,b in prs:
        assert s.count(a)==1,(p,a,s.count(a)); s=s.replace(a,b)
    open(p,'w').write(s)
import os
if 'stays down' not in open('flights/runner.gd').read():
    sub('flights/runner.gd',[('''	for id: String in kept["kites"]:
		_world.put(facts.kites[id], kept["kites"][id])
''','''	for id: String in kept["kites"]:
		# Who had fallen by then stays down. Brought back, he would fight on without a hull, and nobody could stop him.
		if kept["kites"][id]["hull"] <= 0.0:
			_send_away(id)
			if id not in facts.bout.fallen:
				facts.bout.fallen.append(id)
			continue
		_world.put(facts.kites[id], kept["kites"][id])
''')])
else:
    sub('flights/runner.gd',[('''			_world.remove_kite(facts.kites[id])
			facts.kites.erase(id)
			facts.pilots.erase(id)
			if id not in''','''			_send_away(id)
			if id not in''')])
sub('flights/runner.gd',[('''			facts.kites.erase(id)
			facts.pilots.erase(id)
			_world.remove_kite(kite)
			continue
''','''			_send_away(id)
			continue
'''),('func _add_kite(data: Dictionary) -> void:\n','''func _send_away(id: String) -> void:
	var kite: Variant = facts.kites.get(id)
	facts.kites.erase(id)
	facts.pilots.erase(id)
	if is_instance_valid(kite):
		_world.remove_kite(kite)


func _add_kite(data: Dictionary) -> void:
''')])
sub('tests/test_flights_pieces.gd',[('## Flying away for ever brings you back.\n','''## A rival who was shot down stays down, whatever happens to the player afterwards: after a fall, and put back without one.
func test_the_fallen_stay_down(t: Check) -> void:
	for falls: bool in [true, false]:
		Pilots.start("unfinished/kind_regards")
		await t.ticks(5)
		# One rival: his fall ends the step, and the next one keeps a checkpoint.
		Game.world.runner.call(&"skip_to", "first")
		await t.ticks(5)
		await _shoot_down(t, "raider_a")
		t.equal((Game.world.runner.get(&"facts") as FlightFacts).step, "between", "on to the next step")
		await _back(t, falls)
		t.equal(_raiders(), [] as Array[String], "one rival, down: stays down, fall %s" % falls)
		# Two rivals, one of them down.
		Game.world.runner.call(&"skip_to", "home")
		await t.ticks(5)
		await _shoot_down(t, "raider_c")
		Game.world.runner.call(&"_keep", {"position": [330, 235, 2740], "yaw": 80, "speed": 30})
		await _back(t, falls)
		t.equal(_raiders(), ["raider_d"] as Array[String], "two rivals, one down: only the other is back, fall %s" % falls)
		var facts: FlightFacts = Game.world.runner.get(&"facts")
		t.ok(facts.bout.hull("raider_d") > 0.0 and facts.bout.hull("raider_c") == 0.0, "with a hull of his own")
		Game.to_harbour()


func _shoot_down(t: Check, id: String) -> void:
	(Game.world.runner.get(&"facts").kites[id] as Kite).lose_hull(1000.0, "bolt")
	await t.ticks(5)


func _back(t: Check, falls: bool) -> void:
	if falls:
		(Game.world.player as Kite).lose_hull(1000.0, "rock")
		await t.ticks(int(Rules.num("sky.restart_time") * 60.0) + 30)
	else:
		Game.world.runner.call(&"back_to_checkpoint")
		await t.ticks(30)


func _raiders() -> Array[String]:
	var there: Array[String] = []
	for id: String in Game.world.runner.get(&"facts").kites:
		if id.begins_with("raider"):
			there.append(id)
	return there


## Flying away for ever brings you back.
''')])
