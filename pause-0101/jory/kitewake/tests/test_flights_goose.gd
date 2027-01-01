extends RefCounted
## Flight 8, catching crates: from the start to the landing by several hands, the letter flown past, the
## goose's crate with the first answer repeated, and a crate that is left to sink.

const Pilots := preload("res://tests/flights_pilots.gd")
const FLIGHT := "the_goose"


func test_the_goose(t: Check) -> void:
	for number in 3:
		var how := await _fly(t, func() -> Catcher: return Catcher.new(number + 1), 600.0)
		_tell("by careful hands %d" % (number + 1), how)
		t.ok(how["ended"], "careful %d ends the flight" % (number + 1))
		t.ok("sten" in Game.progress["flags"].get("post_sent", []), "the letter was delivered")
		for key: String in ["a2_f8_100", "a2_f8_130", "a2_f8_140", "a2_f8_160", "a2_f8_170", "a2_f8_180", "a2_f8_230", "a2_f8_240"]:
			t.ok(key in how["spoken"], "%s is said" % key)


## Weaker players, over the island as it stands: later eyes, wider aim, a faster approach. They may fall, but not be stuck.
func test_weaker_hands(t: Check) -> void:
	for who: String in ["beginner", "clumsy"]:
		for number in (3 if who == "clumsy" else 2):
			var way: Array = []
			var hunt: Array = []
			var frights: Array = []
			var watch := func() -> void:
				if Game.phase == Game.FLYING and Game.world != null and Game.world.runner != null:
					var facts: FlightFacts = Game.world.runner.get(&"facts")
					if facts.step == "home" and Engine.get_physics_frames() % 240 == 0:
						way.append("%s %.0f" % [Vector3i(facts.player.position), facts.player.get(&"speed")])
					if facts.step == "goose" and facts.loads.has("crate_goose") and Engine.get_physics_frames() % 60 == 0 and hunt.size() < 240:
						var off: Vector3 = facts.loads["crate_goose"]["at"] - facts.player.position
						hunt.append("%.0f/%.0f/%.0f" % [Vector2(off.x, off.z).length(), off.y, facts.player.get(&"speed")])
					if facts.step == "goose" and facts.loads.has("crate_goose") and facts.flinched_at == facts.seconds:
						frights.append("%.0f:%.0f%s" % [facts.seconds, facts.player.get(&"speed"), "!" if facts.loads["crate_goose"].get("upset", false) else ""])
			var how := await Pilots.fly(t, FLIGHT, func(_map: LaneMap, _step: int) -> Object: return Rough.new(who, number + 1), 420.0, 1000, watch)
			_tell("%s %d" % [who, number + 1], how)
			print("NOTE %s %d on the way home, every 4 s: %s" % [who, number + 1, " | ".join(way.slice(0, 45))])
			if who == "clumsy":
				print("NOTE %s %d after her, every second metres/above/speed: %s" % [who, number + 1, " ".join(hunt)])
			print("NOTE %s %d frightens her at second:speed (! upset): %s" % [who, number + 1, " ".join(frights.slice(0, 60))])
			t.ok(how["ended"], "%s %d ends the flight" % [who, number + 1])


func test_flying_past_the_letter(t: Check) -> void:
	var how := await _fly(t, func() -> Catcher: return Catcher.new(1, 22.0, true), 600.0)
	_tell("past the letter", how)
	t.ok(how["ended"], "nobody has to deliver it")
	t.ok(not Game.progress["flags"].has("post_sent"), "and nothing is written")
	t.ok("a2_f8_230" not in how["spoken"], "nobody speaks of it")


## The second turn: whoever comes as fast as the first two crates allow must fail or need 20 s longer.
func test_coming_fast_does_not_do_for_the_goose(t: Check) -> void:
	var took: Array = []
	for pace: float in [22.0, 28.0]:
		for number in 5:
			var trace: Array = []
			var last := {"t": -1.0}
			var watch := func() -> void:
				if Game.phase != Game.FLYING or Game.world == null or Game.world.runner == null:
					return
				var facts: FlightFacts = Game.world.runner.get(&"facts")
				if facts.step != "goose" or facts.seconds - last["t"] < 0.5 or not facts.loads.has("crate_goose"):
					return
				last["t"] = facts.seconds
				trace.append("%.1f:%.0f/%.0f%s" % [facts.seconds, facts.player.get(&"speed"), facts.loads["crate_goose"]["at"].distance_to(facts.player.position), "!" if facts.seconds - facts.flinched_at < 0.5 else ""])
			var how := await Pilots.fly(t, "the_goose", func(_map: LaneMap, _step: int) -> Object: return Catcher.new(number + 1, pace), 240.0, 1, watch, "goose")
			print("NOTE goose, pace %d, %d, weight '%s', second:speed/metres: %s" % [pace, number + 1, how["facts"].player.get(&"weight") if is_instance_valid(how["facts"].player) else "?", " ".join(trace.slice(0, 70))])
			t.ok(pace < 24.0 or "a2_f8_220" in how["spoken"], "Tam says why she cannot be caught now")
			took.append(how["steps"][0] if not how["steps"].is_empty() else 240.0)
	print("FLOWN The Goose, only the goose: slowly %s, fast %s" % [took.slice(0, 5), took.slice(5)])
	var slow: Array = took.slice(0, 5)
	var fast: Array = took.slice(5)
	slow.sort()
	fast.sort()
	t.ok(slow[4] < 120.0, "slow hands catch it")
	t.ok(fast[2] > slow[2] + 20.0, "fast hands need 20 s longer: %.0f against %.0f" % [fast[2], slow[2]])


## Tam says that she is slowing down only when she was fast: the one honk right after the catch is no reproach.
func test_slowing_down_needs_speed(t: Check) -> void:
	for fast: bool in [false, true]:
		var how := await _fly(t, func() -> Object: return Homing.new(fast), 90.0, 1, "home")
		var spoken: Array = how["spoken"]
		print("FLOWN The Goose, home %s: spoken %s" % ["fast, then slowly" if fast else "slowly", spoken])
		t.equal("a2_f8_190" in spoken, fast, "slowing down is said only after speed")
		t.ok(spoken.count("a2_f8_180") >= 2 if fast else spoken.count("a2_f8_180") <= 1, "she honks for speed, and once after the catch")


## The other answer to the goose: from below, nose up, and the climb takes the speed. Never brakes.
func test_from_below_with_the_nose_up(t: Check) -> void:
	var took := await _hunt(t, "from below", func(number: int) -> Catcher: return Below.new(number))
	t.ok(took[-1] <= 90.0, "all catch her without the brake within 90 s, the slowest after %.0f" % took[-1])


## Ignores the hint: level or from above, and never brakes. Many will do that, and she must not escape them for ever.
func test_ignoring_the_hint(t: Check) -> void:
	var took := await _hunt(t, "ignores the hint", func(number: int) -> Catcher: return Level.new(number))
	t.ok(took[-1] <= 200.0, "all catch her within 200 s, the slowest after %.0f" % took[-1])


## Late eyes, wide aim: in the end she is too tired to escape anybody.
func test_the_clumsy_get_her(t: Check) -> void:
	var took := await _hunt(t, "clumsy", func(number: int) -> Catcher: return Rough.new("clumsy", number))
	t.ok(took[-1] <= 200.0, "all catch her within 200 s, the slowest after %.0f" % took[-1])
	t.ok(took[5] <= 120.0, "half of them within 120 s: %.0f" % took[5])


## Help grows with the time she was hunted, and a fall does not take it away. A new flight begins with a fresh goose.
func test_a_fall_keeps_her_tired(t: Check) -> void:
	var seen := {"fell": false, "before": 0.0, "after": -1.0, "first": -1.0}
	var watch := func() -> void:
		if Game.phase != Game.FLYING or Game.world == null or Game.world.runner == null:
			return
		var facts: FlightFacts = Game.world.runner.get(&"facts")
		var tired: float = facts.loads.get("crate_goose", {}).get("tired", -1.0)
		if tired < 0.0:
			return
		if seen["first"] < 0.0:
			seen["first"] = tired
		if not seen["fell"] and tired > 0.3:
			seen["fell"] = true
			seen["before"] = tired
			facts.player.position.y = -30.0
		elif seen["fell"] and seen["after"] < 0.0 and facts.falls > 0:
			seen["after"] = tired
	await Pilots.fly(t, "the_goose", func(_map: LaneMap, _step: int) -> Object: return Idler.new(), 100.0, 1000, watch, "goose")
	t.near(seen["first"], 0.0, 0.01, "fresh at first")
	t.ok(seen["after"] >= seen["before"] and seen["before"] > 0.0, "as tired after the fall: %s" % seen)


## GOOSE_PICTURES=<folder>, with a window: fresh and worn out, both from 60 and 100 m. Else it does nothing.
func test_pictures(t: Check) -> void:
	t.ok(true, "")
	var to := OS.get_environment("GOOSE_PICTURES")
	if to == "":
		return
	var hook: GDScript = load("res://flights/pieces/hook.gd")
	Pilots.start("the_goose")
	await t.ticks(5)
	Game.world.runner.call(&"skip_to", "goose")
	await t.ticks(5)
	for layer: Node in t.tree.root.find_children("*", "CanvasLayer", true, false):
		(layer as CanvasLayer).visible = false
	var camera := Camera3D.new()
	camera.far = 20000.0
	Game.world.add_child(camera)
	for state: String in ["fresh", "worn"]:
		hook.get(&"_hunted")["crate_goose"] = 0.0 if state == "fresh" else 300.0
		RenderingServer.render_loop_enabled = false
		await t.ticks(240)
		RenderingServer.render_loop_enabled = true
		for metres: float in [12.0, 60.0, 100.0]:
			var at: Vector3 = Game.world.runner.get(&"facts").loads["crate_goose"]["at"]
			camera.fov = 60.0
			camera.look_at_from_position(at + Vector3(metres * 0.8, 6.0, metres * 0.6), at)
			camera.make_current()
			for i in 3:
				await RenderingServer.frame_post_draw
			t.tree.root.get_texture().get_image().save_png("%s/goose-%s-%d.png" % [to, state, int(metres)])
	Game.to_harbour()


## Ten pilots who begin at the goose. Gives their seconds, sorted.
func _hunt(t: Check, who: String, make: Callable) -> Array:
	var took: Array = []
	for number in 10:
		var hunt: Array = []
		var track: Array = []
		var watch := func() -> void:
			if Game.phase != Game.FLYING or Game.world == null or Game.world.runner == null or Engine.get_physics_frames() % 60 != 0:
				return
			var facts: FlightFacts = Game.world.runner.get(&"facts")
			if Engine.get_physics_frames() % 300 == 0:
				var goose: Variant = facts.loads["crate_goose"]["at"] if facts.loads.has("crate_goose") else null
				track.append("%.0f s he %s, she %s, %s" % [facts.seconds, Vector3i(facts.player.position), Vector3i(goose) if goose is Vector3 else "gone", facts.step])
			if facts.loads.has("crate_goose") and not facts.loads["crate_goose"]["hooked"]:
				var off: Vector3 = facts.loads["crate_goose"]["at"] - facts.player.position
				if off.length() < 60.0:
					hunt.append("%.0f:%.0f/%.0f/%.0f/%.1f" % [facts.seconds, Vector2(off.x, off.z).length(), off.y, facts.player.get(&"speed"), absf(facts.player.get(&"model").steer.x)])
		var how := await Pilots.fly(t, "the_goose", func(_map: LaneMap, _step: int) -> Object: return make.call(number + 1), 240.0, 1, watch, "goose")
		print("NOTE %s %d near her, second:metres/above/speed: %s" % [who, number + 1, " ".join(hunt)])
		took.append(snappedf(how["steps"][0], 0.1) if not how["steps"].is_empty() else 240.0)
		if took[-1] > 90.0:
			print("NOTE %s %d took long, every five seconds: %s" % [who, number + 1, " | ".join(track)])
	print("FLOWN The Goose, ten times %s: %s" % [who, took])
	took.sort()
	return took


## Holds "up" and turns towards the goal, from the start: nothing may break, and a sign says what to do.
func test_only_up(t: Check) -> void:
	var signs: Array = []
	var on_goal := func(key: String) -> void: signs.append([key, snappedf(Game.seconds(), 0.1)])
	Events.goal_changed.connect(on_goal)
	for turning: bool in [true, false]:
		signs.clear()
		var how := await _fly(t, func() -> Up: return Up.new(turning), 200.0)
		_tell("only up, %s" % ("turning to the goal" if turning else "never turning"), how)
		print("NOTE only up: signs %s, at %s" % [signs, Vector3i(how["facts"].player.position) if is_instance_valid(how["facts"].player) else "?"])
		t.equal(how["falls"], 0, "no fall")
		t.ok(how["steps"].size() >= 1, "nobody circles over the letter's deck for good")
	Events.goal_changed.disconnect(on_goal)


## The same among the crates, too high: told where they are, never told to come "from below", and not too often.
func test_too_high_over_the_crates(t: Check) -> void:
	for step: String in ["shoes", "goose"]:
		var signs: Array = []
		var on_goal := func(key: String) -> void: signs.append([key, snappedf(Game.seconds(), 0.1)])
		Events.goal_changed.connect(on_goal)
		var how := await _fly(t, func() -> Up: return Up.new(true), 100.0, 1000, step)
		Events.goal_changed.disconnect(on_goal)
		print("NOTE too high in %s: signs %s, steps %s, at %s" % [step, signs, how["steps"], Vector3i(how["facts"].player.position) if is_instance_valid(how["facts"].player) else "?"])
		var told := signs.filter(func(one: Array) -> bool: return one[0] == "a2_f8_hint_down")
		t.ok(not told.is_empty() and told[0][1] < 45.0, "told in %s that the crate is below" % step)


## Whoever falls gets the step again, with the crates he had, and can still win.
func test_a_fall_in_every_step(t: Check) -> void:
	for at: String in ["letter", "shoes", "goose", "home"]:
		var seen := {"for": 0.0, "fell": false, "back": "", "had": -1, "has": -1}
		var hooked := func(facts: FlightFacts) -> int:
			return facts.loads.values().filter(func(load: Dictionary) -> bool: return load["hooked"]).size()
		var watch := func() -> void:
			if Game.phase != Game.FLYING or Game.world == null or Game.world.runner == null:
				return
			var facts: FlightFacts = Game.world.runner.get(&"facts")
			if facts.step == at and not seen["fell"]:
				seen["for"] += 1.0 / 60.0
				if seen["for"] > 5.0:
					seen["fell"] = true
					seen["had"] = 0 if at in ["letter", "shoes"] else (2 if at == "goose" else 3)
					facts.player.position.y = -30.0
			elif seen["fell"] and seen["back"] == "" and facts.player.position.y > 60.0:
				seen["back"] = facts.step
				seen["has"] = hooked.call(facts)
		var how := await Pilots.fly(t, "the_goose", func(_map: LaneMap, _step: int) -> Object: return Catcher.new(1), 500.0, 1000, watch)
		print("FLOWN The Goose, falling in %s: %.0f s, %s, ended %s, falls %d" % [at, how["seconds"], seen, how["ended"], how["falls"]])
		t.ok(seen["fell"] and how["falls"] == 1, "falls once in %s" % at)
		t.equal(seen["back"], at, "begins the step again")
		t.equal(seen["has"], seen["had"], "with the crates from before it")
		t.ok(how["ended"], "after a fall in %s the flight can still be won" % at)


func test_a_crate_left_alone_is_lost(t: Check) -> void:
	var how := await _fly(t, func() -> Idler: return Idler.new(), 330.0, 1, "shoes")
	_tell("circling and watching", how)
	t.ok("a2_f8_150" in how["spoken"], "somebody warns")
	t.ok(how["facts"].spilt > 0, "it is lost, and the crates are back")


## For the pictures.
func hands() -> Object:
	return Catcher.new(1)


func _fly(t: Check, pilot: Callable, most: float, stop_at := 1000, from := "") -> Dictionary:
	return await Pilots.fly(t, "the_goose", func(_map: LaneMap, _step: int) -> Object: return pilot.call(), most, stop_at, Callable(), from)


func _tell(who: String, how: Dictionary) -> void:
	print("FLOWN The Goose, %s: %.0f s, steps at %s, falls %d, knocks %d, stalls %d, where %s, spoken %s" % [who, how["seconds"],
			how["steps"].map(func(at: float) -> float: return snappedf(at, 0.1)), how["falls"], how["facts"].bumps, how["facts"].stalls, how["where"], how["spoken"]])


## Rough hands: aims beside the crate by up to 5 m, throws up to 6 m too early or late, and holds a pace.
class Catcher:
	extends RefCounted
	var _pace := 22.0
	var _past := false
	var _chance := RandomNumberGenerator.new()
	var _off := Vector3.ZERO
	var _early := 0.0
	var _wait := 0.0
	var _going_away := 0.0
	var _final := false
	var _deck := Vector3.INF

	func _init(number: int, pace := 22.0, past := false) -> void:
		_chance.seed = number
		_pace = pace
		_past = past
		_guess()

	func _guess() -> void:
		_off = Vector3(_chance.randf_range(-5, 5), _chance.randf_range(-4, 4), _chance.randf_range(-5, 5))
		_early = _chance.randf_range(-6.0, 6.0)

	func think(kite: Node3D, delta: float) -> KiteInput:
		var facts: FlightFacts = Game.world.runner.get(&"facts")
		var piece: FlightPiece = Game.world.runner.get(&"piece")
		var speed: float = kite.get(&"speed")
		_wait = maxf(_wait - delta, 0.0)
		if piece == null:
			return Steering.ask(kite, Vector3(0.0, 0.0, 1.0))
		if "landed" in kite.call(&"flags"):
			# Listens, then lifts the nose and runs off the deck.
			var up := KiteInput.new()
			up.steer.y = 1.0 if facts.step != "letter" and facts.step != "home" else 0.0
			return up
		if facts.step == "letter" and _past:
			return Steering.ask(kite, Steering.toward(kite, Vector3(1300.0, 240.0, 2300.0)))
		if facts.step in ["letter", "home"]:
			return Steering.ask(kite, _land(kite, facts.decks[piece.step["on"]]))
		var to := piece.target() - kite.position
		var far := to.length()
		var wish := Steering.toward(kite, piece.target() + _off)
		# Passed it: straight on for a while, then round again.
		if far < 70.0 and to.dot(Steering.heading(kite)) < 0.0:
			_going_away = 4.0
			_guess()
		if _going_away > 0.0:
			_going_away -= delta
			wish = Vector3(0.0, 3.0, 0.0)
		if far < 160.0 and speed > _pace:
			wish.z = clampf((speed - _pace) / 3.0, 0.0, 1.0)
		var asked := Steering.ask(kite, wish)
		if far < 14.0 + _early and _wait <= 0.0:
			asked.line = true
			_wait = 1.2
		return asked

	func _land(kite: Node3D, deck: Dictionary) -> Vector3:
		if deck["at"].distance_to(_deck) > 20.0: # another deck, another approach. Some pilots aim beside the middle
			_deck = deck["at"]
			_final = false
		if not _final and Steering.lined_up(kite, deck):
			_final = true
		elif _final and (deck["at"] - kite.position).dot(deck["way"]) < -deck["length"] * 0.5:
			_final = false
		return Steering.land(kite, deck) if _final else Steering.toward(kite, Steering.gate(deck))


## A catcher who sees where he is only every so often, aims wider and brakes later.
class Rough:
	extends Catcher
	var _late := 0.0
	var _old: Array[KiteInput] = []
	var _past_gate := false

	func _init(who: String, number: int) -> void:
		super(number * 13 + who.length(), {"beginner": 24.0, "clumsy": 26.0}[who])
		_late = {"beginner": 0.3, "clumsy": 0.5}[who]

	func _guess() -> void:
		super()
		_off *= 1.5

	## Once near the turning point he goes for the deck. With late eyes he would circle an unseen point until he sinks.
	func _land(kite: Node3D, deck: Dictionary) -> Vector3:
		if deck["at"] != _deck:
			_deck = deck["at"]
			_final = false
			_past_gate = false
		var before: float = (deck["at"] - kite.position).dot(deck["way"])
		var gate := Steering.gate(deck)
		if Vector2(gate.x - kite.position.x, gate.z - kite.position.z).length() < 110.0:
			_past_gate = true
		elif before < 0.0:
			_past_gate = false
		if _past_gate and not _final and not Steering.lined_up(kite, deck):
			return Steering.toward(kite, deck["at"] - deck["way"] * maxf(before - 80.0, 60.0) + Vector3.UP * 45.0)
		return super(kite, deck)

	## What he does now is his answer to what was so a moment ago.
	func think(kite: Node3D, delta: float) -> KiteInput:
		var facts: FlightFacts = Game.world.runner.get(&"facts")
		if facts.seconds - facts.flinched_at < 1.0: # the hint has told him: slowly
			_pace = 22.0
		_old.append(super(kite, delta))
		while _old.size() > int(_late * 60.0) + 1:
			_old.pop_front()
		return _old[0]


## Circles beside the crates, stays up and does nothing.
class Idler:
	extends RefCounted

	func think(kite: Node3D, _delta: float) -> KiteInput:
		return Steering.ask(kite, Steering.circle(kite, Game.world.runner.get(&"facts").map.place("crate_air"), 40.0))



## Does what the hint says: first off and down until he is well below her, then level towards her, and up from under
## her with the nose, which takes the speed. Never brakes. After a miss the same again.
class Below:
	extends Catcher
	const LOW := 34.0
	var _coming := false

	func _init(number: int) -> void:
		super(number, 99.0)

	func think(kite: Node3D, delta: float) -> KiteInput:
		var facts: FlightFacts = Game.world.runner.get(&"facts")
		var piece: FlightPiece = Game.world.runner.get(&"piece")
		if facts.step != "goose" or piece == null:
			return super(kite, delta)
		var to := piece.target() - kite.position
		var flat := Vector2(to.x, to.z).length()
		var under := piece.target() + _off - Vector3.UP * LOW
		var wish := Vector3.ZERO
		if not _coming:
			var away := Vector3(-to.x, 0.0, -to.z).normalized()
			wish = Steering.toward(kite, Vector3(kite.position.x, under.y, kite.position.z) + away * 120.0)
			_coming = flat > 220.0 and to.y > LOW * 0.7
		else:
			wish = Steering.toward(kite, under)
			if flat < 85.0:
				wish.y = clampf(rad_to_deg(atan2(to.y, flat)) + 4.0, 0.0, 40.0)
			if flat < 60.0 and to.dot(Steering.heading(kite)) < 0.0:
				_coming = false
				_guess()
		var asked := Steering.ask(kite, wish)
		_wait = maxf(_wait - delta, 0.0)
		if _coming and to.length() < 14.0 + _early and _wait <= 0.0:
			asked.line = true
			_wait = 1.2
		return asked


## Level with her or from above, never on the brake. Near her he lifts the nose, and comes round again too soon.
class Level:
	extends Catcher

	func _init(number: int) -> void:
		super(number, 99.0)

	func think(kite: Node3D, delta: float) -> KiteInput:
		var facts: FlightFacts = Game.world.runner.get(&"facts")
		var piece: FlightPiece = Game.world.runner.get(&"piece")
		if facts.step != "goose" or piece == null:
			return super(kite, delta)
		var to := piece.target() - kite.position
		var flat := Vector2(to.x, to.z).length()
		if flat < 60.0 and to.dot(Steering.heading(kite)) < 0.0:
			_going_away = 8.0
		_going_away -= delta
		var climbing := flat < 200.0 and _going_away <= 0.0
		var wish := Steering.toward(kite, piece.target() - Vector3(0.0, 40.0, 0.0))
		if _going_away > 0.0:
			wish = Vector3(0.0, 0.0, 0.0)
		elif climbing:
			wish = Vector3(wish.x, clampf(rad_to_deg(atan2(to.y, flat)) + 4.0, 0.0, 40.0), 0.0)
		var asked := Steering.ask(kite, wish)
		_wait = maxf(_wait - delta, 0.0)
		if to.length() < 14.0 + _early and _wait <= 0.0:
			asked.line = true
			_wait = 1.2
		return asked


class Up:
	extends RefCounted
	var _turning := false

	func _init(turning: bool) -> void:
		_turning = turning

	func think(kite: Node3D, _delta: float) -> KiteInput:
		var piece: FlightPiece = Game.world.runner.get(&"piece")
		var asked := KiteInput.new()
		if _turning and piece != null:
			asked = Steering.ask(kite, Steering.toward(kite, piece.target()))
			asked.spread = false
		asked.steer = Vector2(asked.steer.x, 1.0).limit_length(1.0)
		return asked


## On the way home with the goose. Fast: after six seconds dives for four and then brakes.
class Homing:
	extends RefCounted
	var _fast := false
	var _time := 0.0

	func _init(fast: bool) -> void:
		_fast = fast

	func think(kite: Node3D, delta: float) -> KiteInput:
		_time += delta
		var facts: FlightFacts = Game.world.runner.get(&"facts")
		if not facts.loads.has("crate_goose"):
			facts.loads["crate_goose"] = {"at": kite.position, "hooked": true, "sinking": false}
		var wish := Vector3.ZERO
		if _fast and _time > 6.0 and _time < 10.0:
			wish.y = -30.0
		elif float(kite.get(&"speed")) > 24.0:
			wish.z = 0.7
		return Steering.ask(kite, wish)
