extends RefCounted
## Vesna in flight 4, and what any rival can be told: whom to fight, and to be a friend.

const Duel := preload("res://tests/pilots_duel.gd")


## Flies straight on. `fire`: shoots all the time.
class Straight:
	extends RefCounted
	var fire := false

	func think(_kite: Node3D, _delta: float) -> KiteInput:
		var asked := KiteInput.new()
		asked.fire = fire
		return asked


func test_her_numbers(t: Check) -> void:
	var vesna := Vesna.new()
	var first := Rival.new()
	t.equal(vesna.number(&"hull"), Rules.num("vesna.hull"), "her own hull")
	for key: StringName in [&"warning_time", &"bolt_damage", &"volley_size", &"attack_distance_max", &"dive_speed"]:
		t.equal(vesna.number(key), first.number(key), "%s as the first rival's: her long shots come later" % key)
	t.ok(not vesna.introduces_himself, "her first volley is meant")


## Flight 4, KITEWAKE_DUELS fights for each line. After her first attack the flight takes her habit away, and she
## follows you: "fights". The two "guards" lines keep the habit for
## the whole fight, which the flight does not: there somebody who flies straight away never meets her again. His
## line has no limit, it only shows that.
func test_flight_4(t: Check) -> void:
	var fights := maxi(int(OS.get_environment("KITEWAKE_DUELS")), 6)
	for case: String in ["fights", "guards, he comes back", "guards, he flies straight on"]:
		for who: String in ["clumsy", "beginner", "expert"]:
			var won := 0
			var times: Array[int] = []
			var losses: Array[String] = []
			var trouble: Array[String] = []
			for i in fights:
				var pilot := Vesna.new()
				pilot.setup({} if case == "fights" else {"habit": "guards", "place": [40, 230, -200]})
				var duel := Duel.new(who, Duel.CLIMB, true, i + 1, pilot)
				if case == "guards, he comes back":
					var person := Returns.new()
					for field: String in ["skill", "plan", "slips", "dives", "chance", "rival"]:
						person.set(field, duel.person.get(field))
					duel.person = person
					duel.you.pilot = person
				duel.fight()
				won += int(duel.won())
				times.append(roundi(duel.time))
				if not duel.won():
					losses.append("%s after %d s and %d attacks" % ["shot down" if duel.you.hull <= 0.0 else "time up", roundi(duel.time), duel.attacks.size()])
				trouble.append_array(duel.trouble)
				duel.done()
			times.sort()
			print("VESNA 4, %s, %s: %d of %d won, median %d s, longest %d s, lost %s" % [case, who, won, fights, times[fights / 2], times[-1], losses])
			if case != "guards, he flies straight on":
				t.ok(won >= fights * (0.5 if who == "clumsy" else 1.0), "%s, %s wins %d of %d" % [case, who, won, fights])
			t.equal(trouble, [] as Array[String], "no bolt out of turn")


## Comes back when she has gone home. The usual simulated player flies straight on for ever, which nobody does who has
## laps to fly round her kilns.
class Returns:
	extends Duel.Person

	func think(kite: Node3D, delta: float) -> KiteInput:
		var asked := super(kite, delta)
		if rival.state == Rival.WAIT and kite.position.distance_to(rival.place) > 150.0:
			return Steering.ask(kite, Steering.toward(kite, rival.place))
		return asked


## A friend: the player's bolts pass her, she fights the others and never him. The same kite as an enemy later.
func test_friend(t: Check) -> void:
	Game.start_flight("first_flight", 1)
	var world := Game.world
	var you := world.player
	world.put(you, {"position": [0, 1500, 0]})
	you.pilot = Straight.new()
	var vesna := Vesna.new()
	vesna.setup({"friend": true})
	var her := world.add_kite(&"vesna", vesna, {"position": [40, 1510, 20]})
	await t.ticks(240)
	t.equal(vesna.target, null, "nobody to fight")
	t.ok(her.position.distance_to(you.position) < 90.0, "she flies along: %.0f m away" % her.position.distance_to(you.position))
	var targets: Array[Node3D] = []
	var opened := [0]
	var hit: Array[Node3D] = []
	var warned := func(kite: Node3D, target: Node3D) -> void:
		if kite == her:
			targets.append(target)
	var on_open := func(kite: Node3D, _seconds: float) -> void: opened[0] += int(kite == her)
	var on_hit := func(kite: Node3D, _by: Node3D, _damage: float, _at: Vector3) -> void: hit.append(kite)
	Events.attack_warned.connect(warned)
	Events.kite_opened.connect(on_open)
	Events.bolt_hit.connect(on_hit)

	# A raider who does not defend himself.
	var raider := world.add_kite(&"raider", Rival.new(), {"position": [200, 1530, -300]})
	raider.pilot.target_name = "nobody"
	await _until(t, func() -> bool: return vesna.state == Rival.LEAVE, "her attack on the raider")
	t.equal(targets, [raider] as Array[Node3D], "she attacks the raider")
	t.ok(you not in hit, "and does not hit the player")
	vesna._open_up(3.0)
	t.ok(not vesna.open and opened[0] == 0, "a friend is never open")
	hit.clear()
	world.put(her, {"position": [0, 1500, you.position.z - 60.0]})
	you.pilot.fire = true
	you.shots = 6.0
	await t.ticks(60)
	t.ok(her not in hit and her.hull == Rules.num("vesna.hull"), "the player's bolts pass her")

	world.remove_kite(raider)
	vesna.friend = false
	await t.ticks(2)
	t.equal(vesna.target, you, "as an enemy she fights the player")
	world.put(you, {"position": [0, 1500, 0]})
	world.put(her, {"position": [0, 1500, -60]})
	you.shots = 6.0
	await t.ticks(60)
	t.ok(her in hit, "and his bolts hit her")
	Events.attack_warned.disconnect(warned)
	Events.kite_opened.disconnect(on_open)
	Events.bolt_hit.disconnect(on_hit)
	Game.to_title()


## Flight 7: a raider who only wants Barnaby.
func test_target_by_name(t: Check) -> void:
	Game.start_flight("first_flight", 1)
	var world := Game.world
	world.put(world.player, {"position": [0, 1500, 0]})
	world.player.pilot = Straight.new()
	var pilot := Rival.new()
	pilot.setup({"target": "barnaby", "introduces_himself": false})
	var raider := world.add_kite(&"raider", pilot, {"position": [340, 1580, -120]})
	await t.ticks(300)
	t.equal(pilot.target, null, "Barnaby is not here yet, and the player is not who he wants")
	t.ok(raider.position.distance_to(Vector3(340, 1580, -120)) < 200.0, "he circles where he began")
	var barnaby := world.add_kite(&"barnaby", Straight.new(), {"position": [300, 1500, 0]})
	await _until(t, func() -> bool: return pilot.state == Rival.VOLLEY, "his attack")
	t.equal(pilot.target, barnaby, "he attacks Barnaby")
	await _until(t, func() -> bool: return pilot.state == Rival.GAIN, "the end of it")
	t.ok(barnaby.hull < world.player.hull, "and hits him: %.0f left" % barnaby.hull)
	world.remove_kite(barnaby)
	await t.ticks(120)
	t.equal(pilot.target, null, "without Barnaby he does not turn on the player")
	Game.to_title()


func _until(t: Check, done: Callable, what: String) -> void:
	for i in 60 * 70:
		if done.call():
			return
		await t.tree.physics_frame
	t.ok(false, "%s: nothing for 70 s" % what)
