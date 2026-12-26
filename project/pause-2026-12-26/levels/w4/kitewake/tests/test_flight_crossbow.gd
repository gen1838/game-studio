extends RefCounted
## Crossbow, bolts, hits, hull and falling, against rules/numbers.json. The last check is a whole fight with
## the real first rival in the real game.

const Pilots := preload("res://tests/flight_pilots.gd")
const Duel := preload("res://tests/pilots_duel.gd")
const TICK := 1.0 / 60.0
const HIGH := 1500.0


## Flies level and does as told. He cannot shoot anybody down, so he is a friend.
class Friend:
	extends RefCounted
	var fire := false
	var hold_speed := 0.0

	func think(kite: Node3D, _delta: float) -> KiteInput:
		var model: FlightModel = kite.get(&"model")
		if hold_speed > 0.0:
			model.speed = hold_speed
		var asked := KiteInput.new()
		asked.steer.y = clampf(-model.pitch * 5.0, -1.0, 1.0)
		asked.fire = fire
		return asked


class Foe:
	extends Friend
	var friend := false
	var open := false
	var hull_floor := 0.0
	var target: Node3D = null
	var way := Vector3.FORWARD
	var falls := 0

	func bolt_damage() -> float:
		return 8.0

	func bolt_direction() -> Vector3:
		return way

	func fall(_kite: Node3D, _delta: float) -> KiteInput:
		falls += 1
		var asked := KiteInput.new()
		asked.steer = Vector2(0.5, -1.0)
		asked.fire = true
		return asked


## Everything the game tells while a check runs.
class Ear:
	extends RefCounted
	var heard: Array[Array] = []
	var _links: Array[Array] = []

	func _init() -> void:
		_listen(Events.bolt_fired, func(kite: Node3D, at: Vector3, velocity: Vector3) -> void: heard.append(["fired", kite, at, velocity, kite.get(&"speed")]))
		_listen(Events.bolt_hit, func(kite: Node3D, by: Node3D, damage: float, at: Vector3) -> void: heard.append(["hit", kite, by, damage, at.distance_to(kite.position)]))
		_listen(Events.hull_changed, func(kite: Node3D, hull: float) -> void: heard.append(["hull", kite, hull]))
		_listen(Events.kite_fell, func(kite: Node3D, reason: String) -> void: heard.append(["fell", kite, reason]))
		_listen(Events.shots_empty, func(kite: Node3D) -> void: heard.append(["empty", kite]))
		_listen(Events.bell_rung, func(kite: Node3D, _at: Vector3) -> void: heard.append(["bell", kite]))
		_listen(Events.landed, func(kite: Node3D, _speed: float) -> void: heard.append(["landed", kite]))

	func _listen(to: Signal, with: Callable) -> void:
		to.connect(with)
		_links.append([to, with])

	func of(what: String) -> Array[Array]:
		return heard.filter(func(entry: Array) -> bool: return entry[0] == what)

	func done() -> void:
		for link: Array in _links:
			link[0].disconnect(link[1])


func test_spring_and_gap(t: Check) -> void:
	var bow := Crossbow.new()
	t.equal(bow.shots, 12.0, "wound when new")
	var left: Array[int] = []
	var dry := 0
	for i in 60 * 4:
		# At 20 m/s nothing winds the spring.
		bow.wind(20.0, TICK)
		if bow.pull(true, Vector3.ZERO, Vector3.FORWARD, 20.0, TICK) != null:
			left.append(i)
		dry += int(bow.ran_dry)
	t.equal(left.size(), 12, "bolts from a full spring")
	t.equal(left[11] - left[0], 132, "ticks for them, 0.2 s apart")
	t.equal(dry, 1, "told once that it is empty, however long the trigger is held")
	for i in 60:
		bow.wind(34.0, TICK)
		bow.pull(false, Vector3.ZERO, Vector3.FORWARD, 34.0, TICK)
	t.near(bow.shots, 1.0, 0.01, "shots wound in a second at 34 m/s")
	for i in 60:
		bow.wind(62.0, TICK)
	t.near(bow.shots, 4.0, 0.01, "and in a second at 62")
	for i in 600:
		bow.wind(80.0, TICK)
	t.equal(bow.shots, 12.0, "never more than the spring holds")
	bow = Crossbow.new()
	var bolt := bow.pull(true, Vector3.ZERO, Vector3.FORWARD, 34.0, TICK)
	var no_marks: Array[Node3D] = []
	var ticks := 0
	while not bow.bolts.is_empty():
		bow.fly(TICK, no_marks, 4.5, func(_from: Vector3, _to: Vector3) -> bool: return false)
		ticks += 1
	t.near(ticks * TICK, 1.9, 0.02, "seconds in the air")
	t.near(bolt.at.length(), 285.0, 3.0, "metres")


func test_speed_is_force(t: Check) -> void:
	var foe := Foe.new()
	var pilot := Friend.new()
	var ear := Ear.new()
	for case: Array in [[34.0, false, 7.0], [51.0, false, 10.5], [70.0, false, 10.5], [27.2, false, 5.6], [18.0, false, 4.9], [34.0, true, 17.5], [51.0, true, 26.25]]:
		ear.heard.clear()
		var him := await _put(t, pilot, foe, Vector3(0.0, 0.0, -80.0))
		var you: Kite = Game.world.player
		foe.open = case[1]
		pilot.hold_speed = case[0]
		foe.hold_speed = 34.0
		pilot.fire = true
		await t.ticks(2)
		pilot.fire = false
		await t.ticks(60)
		var hits := ear.of("hit")
		t.equal(ear.of("fired").size(), 1, "one bolt")
		t.equal(hits.size(), 1, "one hit")
		if hits.is_empty():
			continue
		t.ok(hits[0][1] == him and hits[0][2] == you, "names who was hit and by whom")
		t.near(hits[0][3], case[2], 0.05, "damage at %d m/s%s" % [case[0], ", open" if case[1] else ""])
		t.near(him.hull, 100.0 - case[2], 0.05, "and his hull")
		t.ok(hits[0][4] <= Kite.RADIUS + 0.01, "the place is %.1f m from his middle" % hits[0][4])
		t.near(ear.of("fired")[0][3].length(), 150.0, 0.01, "bolt speed")
		t.equal("open" in him.flags(), case[1], "flag")
	ear.done()


## Beside him by so many metres: a hit within the radius, a miss beyond it.
func test_radius_and_kinder_aim(t: Check) -> void:
	var pilot := Friend.new()
	var foe := Foe.new()
	var ear := Ear.new()
	for case: Array in [[false, 4.3, 1], [false, 4.7, 0], [true, 8.8, 1], [true, 9.2, 0]]:
		Game.progress["settings"] = {"help_aim": case[0]}
		ear.heard.clear()
		await _put(t, pilot, foe, Vector3(case[1], 0.0, -80.0))
		pilot.fire = true
		await t.ticks(2)
		pilot.fire = false
		await t.ticks(120)
		t.equal(ear.of("hit").size(), case[2], "%.1f m beside him, kinder aim %s" % [case[1], case[0]])
	Game.progress["settings"] = {}
	ear.done()


func test_friends_rock_and_flights_without_a_crossbow(t: Check) -> void:
	var pilot := Friend.new()
	var ear := Ear.new()
	# One who cannot shoot, and one who shoots for you.
	var armed := Foe.new()
	armed.friend = true
	for who: Friend in [Friend.new(), armed]:
		ear.heard.clear()
		pilot.fire = false
		Game.progress["settings"] = {"help_aim": true}
		var friend := await _put(t, pilot, who, Vector3(0.0, 0.0, -60.0))
		pilot.fire = true
		await t.ticks(60)
		t.ok(ear.of("fired").size() >= 4, "bolts fly")
		t.equal(ear.of("hit").size(), 0, "through a friend, without harm")
		t.equal(friend.hull, 100.0, "his hull")
	Game.progress["settings"] = {}

	# He never hurts you: not without a target, and not if somebody names you. Then he turns against you, in flight.
	ear.heard.clear()
	pilot.fire = false
	armed.open = true
	var vesna := await _put(t, pilot, armed, Vector3(0.0, 0.0, 60.0))
	t.ok(not vesna.is_open(), "a friend is never open")
	armed.fire = true
	await t.ticks(60)
	armed.target = Game.world.player
	await t.ticks(60)
	t.ok(ear.of("fired").size() >= 4, "his bolts fly")
	t.equal(ear.of("hit").size(), 0, "past you")
	armed.friend = false
	await t.ticks(60)
	t.ok(ear.of("hit").size() > 0 and vesna.is_open() and vesna.is_foe(), "an enemy from the moment the mark goes")

	ear.heard.clear()
	pilot.fire = false
	var foe := await _put(t, pilot, Foe.new(), Vector3(0.0, 0.0, -160.0))
	var wall := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	(shape.shape as BoxShape3D).size = Vector3(60.0, 60.0, 0.4)
	wall.add_child(shape)
	Game.world.add_child(wall)
	wall.position = Vector3(0.0, HIGH, -100.0)
	await t.ticks(2)
	pilot.fire = true
	await t.ticks(2)
	pilot.fire = false
	await t.ticks(90)
	t.equal([ear.of("fired").size(), ear.of("hit").size()], [1, 0], "rock stops a bolt")
	t.equal(foe.hull, 100.0, "the hull behind it")

	ear.heard.clear()
	await _put(t, pilot, Foe.new(), Vector3(0.0, 0.0, -60.0))
	Game.world.flight["crossbow"] = false
	pilot.fire = true
	await t.ticks(30)
	t.equal(ear.of("fired").size(), 0, "a flight without a crossbow")
	ear.done()


func test_his_bolts_and_the_setting(t: Check) -> void:
	var ear := Ear.new()
	for case: Array in [[1.0, 8.0], [0.5, 4.0], [0.0, 0.0]]:
		Game.progress["settings"] = {"help_damage": case[0]}
		ear.heard.clear()
		var foe := Foe.new()
		var him := await _put(t, Friend.new(), foe, Vector3(0.0, 0.0, 80.0))
		var you: Kite = Game.world.player
		# Between them, in his line of fire, somebody he does not mean.
		var third := Game.world.add_kite(&"third", Foe.new(), {"position": [0, HIGH, 40]})
		foe.fire = true
		await t.ticks(2)
		foe.fire = false
		await t.ticks(90)
		var hits := ear.of("hit")
		t.equal(hits.size(), 1, "one hit is told, also when it costs nothing")
		t.ok(hits[0][1] == you and hits[0][2] == him, "on you, by him")
		t.near(hits[0][3], case[1], 0.001, "damage with the setting at %s" % case[0])
		t.near(you.hull, 100.0 - case[1], 0.001, "hull with the setting at %s" % case[0])
		t.equal(third.hull, 100.0, "whoever is between them is not hit")
		you.lose_hull(20.0, "rock")
		t.near(you.hull, 100.0 - case[1] - 20.0 * case[0], 0.001, "rock too")
		him.lose_hull(20.0, "rock")
		t.equal(him.hull, 80.0, "his hull pays in full")
	Game.progress["settings"] = {}
	ear.done()


## A rival's second turn begins at a certain hull. Bolts still in the air cannot skip it.
func test_hull_floor(t: Check) -> void:
	var ear := Ear.new()
	var foe := Foe.new()
	var him := await _put(t, Friend.new(), foe, Vector3(0.0, 0.0, -80.0))
	foe.hull_floor = 50.0
	for i in 4:
		him.lose_hull(30.0, "bolt")
	t.equal(ear.of("hull"), [["hull", him, 70.0], ["hull", him, 50.0]] as Array[Array], "it stops exactly there, and is told only when it changes")
	him.lose_hull(10.0, "rock")
	t.equal(him.hull, 40.0, "rock takes more")
	him.lose_hull(10.0, "bolt")
	t.equal(him.hull, 40.0, "a floor above the hull gives nothing back")
	foe.hull_floor = 0.0
	him.lose_hull(100.0, "bolt")
	t.ok(him.fallen, "without a floor he falls")
	ear.done()


func test_he_falls(t: Check) -> void:
	var ear := Ear.new()
	var foe := Foe.new()
	var pilot := Friend.new()
	var him := await _put(t, pilot, foe, Vector3(0.0, 0.0, -80.0))
	him.hull = 5.0
	foe.fire = true
	foe.way = Vector3.UP
	pilot.fire = true
	await t.ticks(50)
	foe.fire = false
	pilot.fire = false
	t.equal(ear.of("fell"), [["fell", him, "bolt"]] as Array[Array], "he falls, once")
	var order: Array = ear.heard.filter(func(entry: Array) -> bool: return entry[0] in ["hit", "hull", "fell"]).map(func(entry: Array) -> String: return entry[0])
	t.equal(order.slice(-3), ["hit", "hull", "fell"], "told in this order")
	t.ok(him.fallen and "fallen" in him.flags() and him.bow.bolts.is_empty(), "his bolts are gone")
	var before := ear.of("fired").size()
	var hits := ear.of("hit").size()
	var height := him.position.y
	pilot.fire = true
	await t.ticks(120)
	t.ok(foe.falls > 60 and him.position.y < height - 15.0, "he sinks as his pilot says")
	t.ok(ear.of("fired").slice(before).all(func(entry: Array) -> bool: return entry[1] != him), "and shoots no more")
	t.equal(ear.of("hit").size(), hits, "nobody hits a fallen kite")
	him.model.position.y = Game.world.sea_level - 200.0
	him.position = him.model.position
	await t.ticks(3)
	t.ok(not him.visible, "gone below the cloud sea")
	Game.world.put(him, {"position": [0, HIGH, 0]})
	var from := him.position
	await t.ticks(30)
	t.ok(him.visible and not him.fallen and him.hull == 100.0 and him.position.distance_to(from) > 10.0, "put back, he flies again")
	ear.done()


## You: torn, down in slow circles, ringing, and back in under three seconds.
func test_you_fall_and_are_fetched(t: Check) -> void:
	var ear := Ear.new()
	var kite := Pilots.start(null, {"position": [0, HIGH, 0], "speed": 40.0})
	await t.ticks(5)
	kite.lose_hull(1000.0, "bolt")
	var from := kite.position
	var ticks := 0
	var turned := 0.0
	var lowest := from.y
	while (Game.phase == Game.DOWN or ticks < 3) and ticks < 300:
		if is_instance_valid(kite) and kite.is_inside_tree():
			turned = absf(rad_to_deg(kite.model.yaw))
			lowest = minf(lowest, kite.position.y)
		await t.ticks(1)
		ticks += 1
	t.ok(ticks * TICK < 3.0, "back in the air after %.2f s" % (ticks * TICK))
	t.ok(from.y - lowest > 8.0, "sank %.0f m" % (from.y - lowest))
	t.ok(turned > 40.0, "turned %.0f degrees" % turned)
	t.ok(ear.of("bell").size() >= 1, "rang for help")
	t.equal(ear.of("landed").size(), 0, "no landing")
	var fresh: Kite = Game.world.player
	t.ok(fresh.hull == 100.0 and fresh.shots == 12.0 and not fresh.fallen, "whole and wound")
	ear.done()


## The simulated beginner of pilots_duel.gd against the real rival, with real kites, bolts and events.
func test_a_whole_fight(t: Check) -> void:
	Game.start_flight("first_flight", 1)
	var world := Game.world
	world.put(world.player, {"position": [0, 1650, 0]})
	var person := Duel.Person.new()
	person.skill = Duel.PEOPLE["beginner"]
	person.plan = Duel.CLIMB
	person.dives = true
	person.chance.seed = hash("person 3")
	var pilot := Rival.new()
	pilot.introduces_himself = false
	person.rival = pilot
	world.player.pilot = person
	var him := world.add_kite(&"rival", pilot, {"position": [40, 1730, -120]})
	var you: Kite = world.player
	var ear := Ear.new()
	var ticks := 0
	while ear.of("fell").is_empty() and ticks < 60 * 200:
		await t.ticks(1)
		ticks += 1
	var on_him := 0.0
	var on_you := 0.0
	for hit: Array in ear.of("hit"):
		if hit[1] == him:
			on_him += hit[3]
		else:
			on_you += hit[3]
	print("     fight: %.0f s, he lost %.0f, you lost %.0f, %d bolts" % [ticks * TICK, on_him, on_you, ear.of("fired").size()])
	t.ok(not ear.of("fell").is_empty(), "somebody wins within 200 s")
	t.ok(on_him > 0.0, "the player hits")
	t.near(maxf(Rules.num("first_rival.hull") - on_him, 0.0), him.hull, 0.01, "his hull is what the hits left")
	t.near(maxf(100.0 - on_you, 0.0), you.hull, 0.01, "yours too")
	person.rival = null
	ear.done()
	Game.to_title()


## The player at the start of the lane, looking along -Z, and somebody beside him. The practice sky is left
## far below. Waits one frame: until then the effects of the flight before still listen (look/effects.gd).
func _put(t: Check, pilot: Object, other: Object, off: Vector3) -> Kite:
	Pilots.start(pilot, {"position": [0, HIGH, 0]})
	await t.tree.process_frame
	Game.world.put(Game.world.player, {"position": [0, HIGH, 0]})
	return Game.world.add_kite(&"other", other, {"position": [off.x, HIGH + off.y, off.z]})
