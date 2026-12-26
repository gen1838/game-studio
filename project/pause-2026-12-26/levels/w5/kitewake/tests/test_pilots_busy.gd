extends RefCounted
## A raider who attacks somebody else is open to the player, from flight 16. Two hits before his volley drive him off.


class Straight:
	extends RefCounted

	func think(kite: Node3D, _delta: float) -> KiteInput:
		return Steering.ask(kite, Vector3.ZERO)


func test_busy_is_open(t: Check) -> void:
	for rule: bool in [true, false]:
		var raider := _start(rule)
		var his := raider._kite
		var opened := [0, 0]
		var on_open := func(kite: Node3D, _seconds: float) -> void: opened[0] += int(kite == his)
		var on_close := func(kite: Node3D) -> void: opened[1] += int(kite == his)
		Events.kite_opened.connect(on_open)
		Events.kite_closed.connect(on_close)
		var seen := {}
		var passed := false
		for i in 60 * 60:
			await t.tree.physics_frame
			seen[raider.state] = seen.get(raider.state, false) or his.call(&"is_open")
			if raider.state == Rival.LEAVE:
				passed = true
			if passed and raider.state == Rival.GAIN:
				break
		Events.kite_opened.disconnect(on_open)
		Events.kite_closed.disconnect(on_close)
		t.ok(passed, "he attacks Vesna")
		for state: StringName in [Rival.DIVE, Rival.WARN, Rival.VOLLEY]:
			t.equal(seen.get(state), rule, "open in %s" % state)
		t.ok(not seen.get(Rival.GAIN, false) and not seen.get(Rival.GET_BEHIND, false), "and not before or after")
		t.ok(not raider.open, "closed at the end")
		t.equal(opened[0], opened[1], "each opening ends")
		Game.to_title()


func test_driven_off(t: Check) -> void:
	var raider := _start(true)
	var why := [""]
	var volleys := [0]
	raider.state_changed.connect(func(_from: StringName, to: StringName, said: String) -> void:
		volleys[0] += int(to == Rival.VOLLEY)
		if to == Rival.GAIN:
			why[0] = said)
	for i in 60 * 60:
		await t.tree.physics_frame
		if raider.state == Rival.WARN:
			break
	t.equal(raider.state, Rival.WARN, "his whistle is for Vesna")
	var player := Game.world.player
	Events.bolt_hit.emit(raider._kite, player, 7.0, raider._kite.position)
	t.equal(raider.state, Rival.WARN, "one hit is not enough")
	Events.bolt_hit.emit(raider._kite, player, 7.0, raider._kite.position)
	t.equal(raider.state, Rival.GAIN, "the second drives him off")
	t.equal(why[0], "driven off", "and he says why")
	t.ok(not raider.open, "closed")
	await t.ticks(60 * 6)
	t.equal(volleys[0], 0, "no volley, and not at once again")
	# And now he may want you instead.
	raider.target_name = ""
	await t.ticks(2)
	t.equal(raider.target, player, "his next one is you")
	Game.to_title()


func _start(rule: bool) -> Raider:
	Game.start_flight("first_flight", 1)
	var world := Game.world
	world.player.pilot = Straight.new()
	world.put(world.player, {"position": [0, 1500, 0], "yaw": 0, "speed": 32})
	world.add_kite(&"vesna", Straight.new(), {"position": [30, 1500, 0], "yaw": 0, "speed": 32})
	var raider := Raider.new()
	raider.setup({"bird": "gannet", "target": "vesna", "busy_is_open": rule})
	var his := world.add_kite(&"raider", raider, {"position": [30, 1580, 200], "yaw": 0, "speed": 34})
	raider._kite = his
	return raider
