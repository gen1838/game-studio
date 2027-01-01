extends RefCounted
## Followers in the real game, with gameplay's wake: later.wake_*, lead.*.

const HIGH := 1500.0


## Holds a course in the way it is told: `climb` in degrees, `weave` as the stick's share, `turn` all the time.
class Leads:
	extends RefCounted
	var climb := 0.0
	var weave := 0.0
	var turn := 0.0
	var bell := false
	var _time := 0.0

	func think(kite: Node3D, delta: float) -> KiteInput:
		_time += delta
		var asked := KiteInput.new()
		var model: FlightModel = kite.get(&"model")
		asked.steer = Vector2(turn + weave * signf(sin(_time * TAU / 6.0)), (deg_to_rad(climb) - model.pitch) * 3.0)
		asked.bell = bell
		return asked


## "Fly level and he drops off in 11 s; weave and he stays." And a climb of 2 degrees keeps him.
func test_who_stays(t: Check) -> void:
	for torn: bool in [true, false]:
		for how: Array in [["level", 0.0, 0.0, 0.0, false], ["climbing by 2 degrees", 2.0, 0.0, 0.0, true], ["weaving", 0.0, 0.6, 0.0, true], ["in a wide turn", 0.0, 0.0, 0.4, true]]:
			var lead := Leads.new()
			var pilot := _start(lead, {"torn": torn})
			var rung := [0]
			var bell := func(kite: Node3D, _at: Vector3) -> void: rung[0] += int(kite.name == &"friend")
			Events.bell_rung.connect(bell)
			await t.ticks(60 * 4)
			if not how[4]:
				# At the speed of level flight, and he is in his place.
				var here := Game.world.player.position
				Game.world.put(Game.world.player, {"position": [here.x, here.y, here.z], "speed": 34})
				var his := _friend().position
				Game.world.put(_friend(), {"position": [here.x + 10.0, here.y, here.z + 15.0], "speed": 32})
				t.ok(his.distance_to(here) < 30.0, "he was in his place")
			lead.climb = how[1]
			lead.weave = how[2]
			lead.turn = how[3]
			var faded := INF
			var lost := INF
			for i in 60 * 30:
				await t.tree.physics_frame
				if pilot.state == Follower.FADING:
					faded = minf(faded, i / 60.0)
				if pilot.state == Follower.LOST:
					lost = i / 60.0
					break
			print("FOLLOWER torn %s, %s: fading after %.0f s, lost after %.0f s, gap %.0f m, %.0f m below" % [torn, how[0], faded, lost, pilot.gap, Game.world.player.position.y - _friend().position.y])
			if how[4]:
				t.ok(lost == INF, "%s keeps him (torn: %s), but he is lost after %.0f s" % [how[0], torn, lost])
			else:
				t.ok(lost > 9.0 and lost < 18.0, "flying %s loses him after %.0f s (torn: %s)" % [how[0], lost, torn])
				t.ok(faded < lost - 3.0, "and he fades before: after %.0f s" % faded)
				await t.ticks(120)
				t.equal(rung[0], 1, "he rings once")
			Events.bell_rung.disconnect(bell)
			Game.to_title()


func test_speed_and_torn_wing(t: Check) -> void:
	var lead := Leads.new()
	var pilot := _start(lead, {"torn": true})
	lead.climb = 15.0
	Game.world.flight["wake"] = false
	var fastest := 0.0
	var highest := -INF
	await t.ticks(120)
	for i in 60 * 6:
		await t.tree.physics_frame
		fastest = maxf(fastest, _friend().speed)
		highest = maxf(highest, _friend().velocity.y)
	t.ok(fastest < Rules.num("later.follower_speed_alone") + 1.0, "alone he is slow: %.1f m/s" % fastest)
	t.ok(highest < 0.5, "a torn wing does not climb: %.1f m/s" % highest)
	t.equal(pilot.torn, true, "torn")
	Game.to_title()


## Lost: he waits, answers your bell, and joins again when you pass.
func test_lost_and_found(t: Check) -> void:
	var lead := Leads.new()
	var pilot := _start(lead, {})
	var world := Game.world
	world.put(world.player, {"position": [0, HIGH, -200], "speed": 34})
	await t.ticks(60 * 30)
	t.equal(pilot.state, Follower.LOST, "left behind")
	var place := _friend().position
	await t.ticks(60 * 20)
	t.ok(_friend().speed > Rules.num("flight.stall_speed") + 2.0, "he does not stall while he waits: %.0f m/s" % _friend().speed)
	t.ok(_friend().position.distance_to(place) < 160.0 and absf(_friend().position.y - place.y) < 20.0, "he waits where he is: %.0f m away" % _friend().position.distance_to(place))
	var rung := [0]
	var bell := func(kite: Node3D, _at: Vector3) -> void: rung[0] += int(kite.name == &"friend")
	Events.bell_rung.connect(bell)
	world.put(world.player, {"position": [place.x + 200.0, HIGH, place.z], "speed": 34})
	lead.bell = true
	await t.ticks(2)
	lead.bell = false
	await t.ticks(150)
	Events.bell_rung.disconnect(bell)
	t.equal(rung[0], 1, "one answer to your bell")
	var at := _friend().position
	world.put(world.player, {"position": [at.x + 8.0, at.y, at.z - 12.0], "yaw": rad_to_deg(atan2(-_friend().basis.z.x, _friend().basis.z.z)), "speed": 30})
	lead.climb = 2.0
	await t.ticks(60 * 12)
	t.equal(pilot.state, Follower.WITH, "you came for him: gap %.0f m" % pilot.gap)
	t.ok(pilot.gap < 25.0, "and he has caught up: %.0f m" % pilot.gap)
	Game.to_title()


## Four in a line, 15 m apart. The second is lost: the others close up. He comes back at the end.
func test_a_line_closes_up(t: Check) -> void:
	var lead := Leads.new()
	Game.start_flight("first_flight", 1)
	var world := Game.world
	world.flight["wake"] = true
	world.put(world.player, {"position": [0, HIGH, 0], "speed": 30})
	world.player.pilot = lead
	lead.climb = 2.5
	var line: Array[Follower] = []
	for i in 4:
		var pilot := Follower.new()
		pilot.setup({"behind": "player" if i == 0 else "f%d" % (i - 1), "reach": Rules.num("lead.answered_reach")})
		world.add_kite("f%d" % i, pilot, {"position": [8 if i % 2 == 0 else 0, HIGH, 15 * (i + 1)], "speed": 30})
		line.append(pilot)
	await t.ticks(60 * 12)
	for i in 4:
		t.equal(line[i].state, Follower.WITH, "%d is with you: gap %.0f m" % [i, line[i].gap])
		t.near(line[i].gap, Rules.num("later.follower_gap"), 8.0, "%d keeps the gap" % i)
	line[1]._middle = line[1]._kite.position
	line[1]._go(Follower.LOST, "the check says so")
	await t.ticks(60 * 10)
	t.equal(line[2]._leader(), world.kites()[1], "the third follows the first now")
	t.equal(line[2].state, Follower.WITH, "and has closed the gap: %.0f m" % line[2].gap)
	t.equal(line[3].state, Follower.WITH, "the fourth too: %.0f m" % line[3].gap)
	line[1]._join_the_end()
	t.equal(line[1].behind, "f3", "he comes back at the end of the line")
	line[1].state = Follower.WITH
	t.equal(line[2]._leader(), world.kites()[1], "nobody follows him by mistake")
	t.equal(line[3]._leader(), world.kites()[3], "nor is there a ring")
	Game.to_title()


## Flight 27: he waits until you pass close by. `join` calls him once, and a second call changes nothing.
func test_he_waits_for_you(t: Check) -> void:
	var lead := Leads.new()
	lead.climb = 2.0
	var pilot := _start(lead, {})
	var here := Game.world.player.position
	Game.world.put(_friend(), {"position": [here.x + 300.0, here.y, here.z - 60.0], "speed": 27})
	pilot.wait_here()
	await t.ticks(120)
	t.equal(pilot.state, Follower.LOST, "he circles and waits")
	var his := _friend().position
	Game.world.put(Game.world.player, {"position": [his.x + 10.0, his.y, his.z], "speed": 30})
	await t.ticks(3)
	t.equal(pilot.state, Follower.WITH, "you pass, and he comes")
	t.ok(not pilot.waits, "and waits no more")
	pilot._hurry_until = -INF
	pilot.behind = "somebody"
	pilot.join()
	t.equal(pilot.behind, "somebody", "a second call does not send him to the end of the line")
	t.equal(pilot._hurry_until, -INF, "nor give him the strong wind again")
	Game.to_title()


func _start(lead: Leads, entry: Dictionary) -> Follower:
	Game.start_flight("first_flight", 1)
	var world := Game.world
	world.flight["wake"] = true
	world.put(world.player, {"position": [0, HIGH, 0], "speed": 30})
	world.player.pilot = lead
	lead.climb = 2.0
	var pilot := Follower.new()
	pilot.setup(entry)
	world.add_kite(&"friend", pilot, {"position": [10, HIGH, 15], "speed": 30})
	return pilot


func _friend() -> Node3D:
	return Game.world.kites()[1]
