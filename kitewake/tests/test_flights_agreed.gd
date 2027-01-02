extends RefCounted
## Flight 26: Maud under a cloud that comes down, then she lies in the white and is fetched. Simulated people, no measured players.

const Pilots := preload("res://tests/flights_pilots.gd")
const Fight := preload("res://tests/test_pilots_maud.gd")
const Duel := preload("res://tests/pilots_duel.gd")
const FLIGHT := "as_agreed"
const MOST := 900.0

var _next := 0.0


## For the pictures: he loses her on the way home and fetches her again.
func hands() -> Object:
	return Hands.new("beginner", 1, true, true)


func test_agreed_expert(t: Check) -> void:
	await _whole(t, "expert")


func test_agreed_beginner(t: Check) -> void:
	await _whole(t, "beginner")


func test_agreed_clumsy(t: Check) -> void:
	await _whole(t, "clumsy")


## Only the search and the way home, by ear. `KITEWAKE_LONG`: ten of them.
func test_agreed_search(t: Check) -> void:
	for number in 10:
		var how := await _fly(t, Hands.new("beginner", number + 1), 240.0, "search")
		_tell("search %d" % (number + 1), how)
		t.ok(how["ended"], "%d: found and brought home" % (number + 1))


## Straight home without looking after her is not enough: when he first reaches the harbour's ring without her, she counts as
## behind and the flight goes on. Then he flies away from her and stays away.
## Changed on 1 January, by decision of the lead: before, he circled at Doorstep until the time was over. On the rebuilt Doorstep he
## came within 30 m of her there, and by the designer's rule (design-hurry.md) whoever passes that close has found her.
func test_agreed_hurry(t: Check) -> void:
	var pilot := Hands.new("beginner", 1, true)
	var seen := {"at": -1.0, "her": &"", "off": 0.0, "nearest": INF}
	var watch := func() -> void:
		if Game.phase != Game.FLYING or Game.world == null or Game.world.runner == null or Game.world.player == null:
			return
		var facts: FlightFacts = Game.world.runner.get(&"facts")
		if facts.step != "lead":
			return
		var you := Game.world.player.position
		var home := you.distance_to(facts.map.place("doorstep.harbour"))
		seen["nearest"] = minf(seen["nearest"], home)
		if seen["at"] < 0.0 and home <= 110.0:
			var her := facts.kites["maud"].position as Vector3
			seen["at"] = snappedf(facts.seconds, 0.1)
			seen["her"] = facts.pilots["maud"].get(&"state")
			seen["off"] = snappedf(you.distance_to(her), 0.1)
			var away := Vector3(you.x - her.x, 0.0, you.z - her.z).normalized()
			pilot.leaves_for = you + away * 600.0
	var how := await _fly(t, pilot, 150.0, "search", watch)
	_tell("hurry", how)
	Pilots.tell("FLOWN As Agreed, hurry, at the ring: %s" % seen)
	t.ok(seen["at"] >= 0.0, "he reaches the harbour's ring (nearest %.0f m)" % seen["nearest"])
	# At that moment the gap has only just opened: "fading", and "lost" a second later, which _fair asks for.
	t.ok(seen["her"] in [Follower.FADING, Follower.LOST], "and there she counts as behind (%s, %.0f m off)" % [seen["her"], seen["off"]])
	t.ok(not how["ended"], "arriving alone is not enough")
	_fair(t, "hurry", how)


## He hurries, hears that she is lost, turns back and rings, and then looks after her.
func test_agreed_turns_back(t: Check) -> void:
	for number in 3:
		var how := await _fly(t, Hands.new("beginner", number + 1, true, true), 150.0, "search")
		_tell("turns back %d" % (number + 1), how)
		t.ok(how["ended"] and how["seconds"] <= 90.0, "%d: found again and home within 90 s" % (number + 1))
		_fair(t, "turns back %d" % (number + 1), how)


## A fall in the last part, in the search and on the way home: each time it goes on there.
func test_agreed_falls(t: Check) -> void:
	for at: String in ["third", "search", "lead"]:
		var seen := {"fell": false, "back": ""}
		var watch := func() -> void:
			var facts: FlightFacts = Game.world.runner.get(&"facts") if Game.world != null and Game.world.runner != null else null
			if facts == null or Game.phase != Game.FLYING:
				return
			if not seen["fell"] and facts.step == at and facts.in_step > 4.0:
				seen["fell"] = true
				(Game.world.player as Kite).lose_hull(1000.0, "rock")
			elif seen["fell"] and seen["back"].is_empty() and facts.falls > 0 and not (Game.world.player as Kite).fallen and facts.in_step > 0.2:
				var her: Variant = facts.pilots.get("maud")
				seen["back"] = "%s, cloud at %.0f, she %s part %s" % [facts.step, Game.world.sky.get(&"high").under(), her.get(&"state") if her != null else "gone", her.get(&"part") if her is Maud else "-"]
		var how := await _fly(t, Hands.new("expert", 1), 400.0, at, watch)
		_tell("falls in %s, back in %s" % [at, seen["back"]], how)
		t.ok(seen["back"].begins_with(at) and how["ended"], "after a fall in %s it goes on there and ends: %s" % [at, seen["back"]])


## On the way home she fell behind at least once, and only a new answer brought her back from further than she sees.
func _fair(t: Check, who: String, how: Dictionary) -> void:
	t.ok(how["met"].any(func(one: Dictionary) -> bool: return one["now"] == Follower.LOST), who + ": she falls behind")
	for one: Dictionary in how["met"]:
		if one["now"] == Follower.WITH:
			t.ok(one["answers"] > 0 or one["off"] <= Rules.num("lead.rejoin_distance"), "%s: back from %.0f m after %d new answers" % [who, one["off"], one["answers"]])


func _whole(t: Check, who: String) -> void:
	var first := int(OS.get_environment("KITEWAKE_FROM"))
	var many := int(OS.get_environment("KITEWAKE_MANY")) if OS.has_environment("KITEWAKE_MANY") else 1
	for number in range(first, first + many):
		var how := await _fly(t, Hands.new(who, number + 1), MOST)
		_tell("%s %d" % [who, number + 1], how)
		t.ok(how["ended"], "%s %d brings her home" % [who, number + 1])
		if how["ended"]:
			for key: String in ["200", "210", "240", "280", "310", "320", "330", "340", "360", "370", "380", "385"]:
				t.ok("a3_f26_" + key in how["spoken"], "%s: %s is said" % [who, key])


func _fly(t: Check, pilot: Object, most: float, from := "", watch := Callable()) -> Dictionary:
	_next = 0.0
	# Counted here and not in the piece: when she is lost and joins again on the way home, how far off, and her answers since.
	var met: Array[Dictionary] = []
	var now := {"her": null, "answers": 0, "asked": false}
	var changes := func(before: StringName, next: StringName, _why: String) -> void:
		var facts: FlightFacts = Game.world.runner.get(&"facts")
		if next == Follower.LOST:
			now["answers"] = 0
			now["asked"] = false
		if facts.step == "lead" and (next == Follower.LOST or before == Follower.LOST):
			met.append({"now": next, "at": snappedf(facts.seconds, 0.1), "answers": now["answers"], "off": snappedf(facts.kites["maud"].position.distance_to(Game.world.player.position), 0.1)})
	var rings := func(kite: Node3D, _at: Vector3) -> void:
		if Game.world != null and kite == Game.world.player:
			now["asked"] = true
		elif kite.name == &"maud" and now["asked"]:
			now["asked"] = false
			now["answers"] += 1
	Events.bell_rung.connect(rings)
	var look := func() -> void:
		if watch.is_valid():
			watch.call()
		var facts: FlightFacts = Game.world.runner.get(&"facts") if Game.world != null and Game.world.runner != null else null
		if facts == null or Game.world.player == null:
			return
		var pilot_now: Variant = facts.pilots.get("maud")
		if pilot_now is Follower and pilot_now != now["her"]:
			now["her"] = pilot_now
			(pilot_now as Follower).state_changed.connect(changes)
		if not OS.has_environment("KITEWAKE_TRACE"):
			return
		if Engine.get_physics_frames() % (120 if from == "search" and most == 150.0 else 480) == 0:
			var her: Variant = facts.kites.get("maud")
			Pilots.tell("  %s %.0f you %s v %.0f hull %.0f, cloud %.0f, she %s" % [facts.step, facts.seconds, Vector3i(Game.world.player.position), Game.world.player.get(&"speed"), Game.world.player.get(&"hull"), Game.world.sky.get(&"high").under(),
					"%s %.0f m off, %.0f up, hull %.0f %s" % [facts.pilots["maud"].get(&"state"), her.position.distance_to(Game.world.player.position), her.position.y - Game.world.player.position.y, her.get(&"hull"), Vector3i(her.position)] if is_instance_valid(her) else "gone"])
	var how: Dictionary = await Pilots.fly(t, FLIGHT, func(_map: LaneMap, _step: int) -> Object: return pilot, most, 1000, look, from)
	Events.bell_rung.disconnect(rings)
	how["met"] = met
	return how


func _tell(who: String, how: Dictionary) -> void:
	Pilots.tell("FLOWN As Agreed, %s: %.0f s, ended %s, steps at %s, falls %d %s, on the way home %s, spoken %s" % [who, how["seconds"], how["ended"], how["steps"], how["falls"], how["where"], how["met"].map(func(one: Dictionary) -> String: return "%s at %.1f, %.0f m, %d answers" % [one["now"], one["at"], one["off"], one["answers"]]), how["spoken"].map(func(key: String) -> String: return key.trim_prefix("a3_f26_"))])


## Fights as npc's "right" does, fast and above her, then finds her by ear and weaves home by the harbour's bell.
class Hands:
	extends RefCounted
	var _who := ""
	var _seed := 0
	var _hurry := false
	## Hurries only until she is lost for the first time.
	var _learns := false
	## Away from her and from home, for good: he circles there.
	var leaves_for := Vector3.INF
	var _fighter: Fight.Flies = null
	var _rival: Maud = null
	var _cloud := Fight.HighCloud.new()
	var _chance := RandomNumberGenerator.new()
	var _seems := Vector3.INF
	var _heard := 0
	var _wait := 0.0
	var _time := 0.0
	var _home := Vector3.INF

	func _init(who: String, number: int, hurry := false, learns := false) -> void:
		_who = who
		_seed = number
		_hurry = hurry
		_learns = learns
		_chance.seed = hash("knots %d" % number)

	func _notification(what: int) -> void:
		if what == NOTIFICATION_PREDELETE:
			_cloud.free()

	func think(kite: Node3D, delta: float) -> KiteInput:
		_time += delta
		_wait -= delta
		var facts: FlightFacts = Game.world.runner.get(&"facts")
		var asked: KiteInput
		if facts.step in ["first", "second", "third"] and facts.pilots.get("maud") is Maud:
			asked = _fight(kite, facts.pilots["maud"], delta)
		elif facts.step == "search":
			asked = _search(kite, facts)
		elif facts.step in ["lead", "home"]:
			asked = _lead(kite, facts)
		else:
			asked = Steering.ask(kite, Steering.toward(kite, kite.position + Vector3(Steering.heading(kite).x, 0.0, Steering.heading(kite).z) * 100.0))
		var ahead := Steering.heading(kite) * float(kite.get(&"speed")) * 2.0
		var ray := PhysicsRayQueryParameters3D.create(kite.position, kite.position + ahead, 1)
		if not kite.get_world_3d().direct_space_state.intersect_ray(ray).is_empty():
			asked.steer = Vector2(0.6, 0.7)
		return asked

	func _fight(kite: Node3D, her: Maud, delta: float) -> KiteInput:
		if her._kite == null:
			return KiteInput.new()
		if her != _rival:
			_rival = her
			_fighter = Fight.Flies.new()
			_fighter.skill = Duel.PEOPLE[_who]
			_fighter.plan = Duel.WAIT
			_fighter.dives = true
			_fighter.chance.seed = hash("person %d %d" % [_seed, _time])
			_fighter.rival = her
			_fighter.cloud = _cloud
		_cloud.height = Game.world.sky.get(&"high").under()
		var asked := _fighter.think(kite, delta)
		# People stay near the island: in a calm he turns back to it.
		var off := Vector2(kite.position.x - 350.0, kite.position.z)
		if off.length() > 450.0 and not her.open and her.state not in [Rival.WARN, Rival.VOLLEY, Rival.PASS]:
			var fire := asked.fire
			asked = Steering.ask(kite, Steering.toward(kite, Vector3(350.0, minf(maxf(kite.position.y, 185.0), _cloud.height - 25.0), 0.0)))
			asked.fire = fire
		# The sea is at 120 here, not at 0 as in npc's trial.
		if kite.position.y < 150.0:
			asked.steer.y = maxf(asked.steer.y, 0.4)
		return asked

	func _search(kite: Node3D, facts: FlightFacts) -> KiteInput:
		var answers: int = facts.bells.answers.get("maud", 0)
		if answers != _heard and facts.is_here("maud"):
			_heard = answers
			var at: Vector3 = facts.kites["maud"].position
			_seems = at + Vector3(_chance.randfn(), 0.0, _chance.randfn()) * kite.position.distance_to(at) * 0.12
		var goal := _seems if _seems.is_finite() else kite.position + Steering.heading(kite) * 100.0
		var wish := Steering.toward(kite, goal)
		if kite.position.distance_to(goal) < 40.0:
			wish = Steering.circle(kite, goal, 45.0)
		if float(kite.get(&"speed")) > 26.0 and kite.position.y > goal.y - 8.0:
			wish.z = maxf(wish.z, 0.6)
		if kite.position.y < goal.y - 8.0:
			wish.y = maxf(wish.y, 5.0)
			wish.z = 0.0
		var asked := Steering.ask(kite, wish)
		if _wait <= 0.0:
			_wait = 3.5
			asked.bell = true
		return asked

	func _lead(kite: Node3D, facts: FlightFacts) -> KiteInput:
		if leaves_for.is_finite():
			return Steering.ask(kite, Steering.circle(kite, Vector3(leaves_for.x, maxf(kite.position.y, 180.0), leaves_for.z), 90.0))
		if _learns and facts.is_true({"kite": "maud", "state": "lost"}):
			_hurry = false
		var place := facts.bells.place("doorstep")
		if not _hurry and facts.is_true({"kite": "maud", "state": "lost"}):
			place = facts.kites["maud"].position
		var way := (place - kite.position) if _hurry else (place - kite.position).rotated(Vector3.UP, 0.6 * sin(_time * 0.9))
		var wish := Steering.toward(kite, kite.position + way)
		if not _hurry:
			wish.z = 0.5 if float(kite.get(&"speed")) > 25.0 else 0.0
		var asked := Steering.ask(kite, wish)
		if not _hurry and facts.is_true({"kite": "maud", "state": "lost"}) and _wait <= 0.0:
			_wait = 3.5
			asked.bell = true
		return asked
