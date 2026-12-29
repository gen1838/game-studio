extends RefCounted
## Twelve followers in one line, flight 27: do they stay together, and what do they cost? Simulated leaders only.
## In a gentle climb all stay. The other ways only when asked: KITEWAKE_WHO=weaving, "in a wide turn", "in a tight turn", level.
## In level flight and in a tight turn he loses people: that is the rule of flights 7, 25 and 27, not a fault.

const Steps := preload("res://tests/test_pilots_follower.gd")
const HIGH := 1500.0


func test_a_long_line(t: Check) -> void:
	var many := int(OS.get_environment("KITEWAKE_LINE")) if OS.has_environment("KITEWAKE_LINE") else 12
	for how: Array in [["climbing by 2 degrees", 2.0, 0.0, 0.0], ["weaving", 0.0, 0.6, 0.0], ["in a wide turn", 0.0, 0.0, 0.4], ["in a tight turn", 0.0, 0.0, 1.0], ["level", 0.0, 0.0, 0.0]]:
		if (OS.get_environment("KITEWAKE_WHO") if OS.has_environment("KITEWAKE_WHO") else "climbing") not in how[0]:
			continue
		var lead := Steps.Leads.new()
		var line := _start(lead, many)
		await t.ticks(60 * 5)
		lead.climb = how[1]
		lead.weave = how[2]
		lead.turn = how[3]
		var worst := 0.0
		var near := INF
		var first_lost := INF
		var last := INF
		for i in 60 * 40:
			await t.tree.physics_frame
			if i % 30 != 0:
				continue
			var kites := Game.world.kites()
			for a in kites.size():
				for b in range(a + 1, kites.size()):
					near = minf(near, kites[a].position.distance_to(kites[b].position))
			for one in line:
				worst = maxf(worst, one.gap if one.state != Follower.LOST else 0.0)
				if one.state == Follower.LOST:
					first_lost = minf(first_lost, i / 60.0)
			if _with(line) == 0:
				last = minf(last, i / 60.0)
		var ends: Array[int] = []
		for one in line:
			ends.append(roundi(one.gap))
		print("TWELVE %d %s: with you at the end %d, first lost after %.0f s, all lost after %.0f s, widest gap %.0f m, nearest two %.1f m, gaps at the end %s, last one %.0f m behind" % [many, how[0], _with(line), first_lost, last, worst, near, ends, line[-1]._kite.position.distance_to(Game.world.player.position)])
		if how[0] not in ["level", "in a tight turn"]:
			t.equal(_with(line), many, "%s: everybody is still there" % how[0])
		else:
			t.ok(_with(line) < many, "%s: he loses somebody" % how[0])
		Game.to_title()


## Milliseconds a tick with 0, 6 and 12 of them, without a picture, and what each part takes.
func test_what_they_cost(t: Check) -> void:
	for many: int in [0, 6, 12]:
		var lead := Steps.Leads.new()
		var line := _start(lead, many)
		lead.weave = 0.6
		await t.ticks(90)
		var began := Time.get_ticks_usec()
		await t.ticks(120)
		var whole := (Time.get_ticks_usec() - began) / 120000.0
		var kites := Game.world.kites()
		var parts := {}
		for part: String in ["think", "wake", "air", "look", "all"]:
			began = Time.get_ticks_usec()
			for i in 20:
				for kite: Node3D in kites:
					match part:
						"think": kite.pilot.think(kite, 1.0 / 60.0)
						"wake": kite.call(&"_wake_lift")
						"air": Air.sample(kite.position)
						"look":
							if kite.get(&"_look") != null:
								kite.get(&"_look").call(&"show_flight", kite.get(&"model"), 1.0 / 60.0)
						"all": kite.call(&"_physics_process", 1.0 / 60.0)
			parts[part] = snappedf((Time.get_ticks_usec() - began) / 20000.0, 0.01)
		print("TWELVE cost, %d followers: %.2f ms from tick to tick; ms for all kites together %s" % [many, whole, parts])
		t.ok(true, "measured")
		Game.to_title()


func _with(line: Array[Follower]) -> int:
	return line.filter(func(one: Follower) -> bool: return one.state != Follower.LOST).size()


func _start(lead: RefCounted, many: int) -> Array[Follower]:
	Game.start_flight("first_flight", 1)
	var world := Game.world
	world.flight["wake"] = true
	world.put(world.player, {"position": [0, HIGH, 0], "speed": 30})
	world.player.pilot = lead
	lead.climb = 2.5
	var line: Array[Follower] = []
	for i in many:
		var pilot := Follower.new()
		pilot.setup({"behind": "player" if i == 0 else "f%d" % (i - 1)})
		world.add_kite("f%d" % i, pilot, {"position": [8 if i % 2 == 0 else 0, HIGH, 15 * (i + 1)], "speed": 30})
		line.append(pilot)
	return line
