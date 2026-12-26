extends RefCounted
## A kite that has left the tree belongs to a flight that is over. Whatever is still said about it in that
## tick makes no error and no sound, and leaves nothing behind for the next flight.

const FLIGHT := "pascos_stairs"


class Level:
	extends RefCounted
	func think(_kite: Node3D, _delta: float) -> KiteInput:
		return KiteInput.new()


## Every signal about a kite that sound/ listens to, except the ends (attack_ended, kite_removed).
func _all(me: Node3D, other: Node3D) -> Array[Array]:
	var at := other.position
	var all: Array[Array] = [["attack_warned", other, me], ["attack_warned", me, other], ["kite_opened", other, 2.0],
		["bolt_fired", other, at, Vector3(0, 0, 90)], ["bolt_fired", me, at, Vector3(0, 0, 90)],
		["bolt_hit", me, other, 1.0, at], ["bolt_hit", other, me, 1.0, at], ["bolt_hit", other, other, 1.0, at],
		["bell_answered", other, at, true], ["hull_changed", me, 40.0], ["attack_dodged", me, other]]
	for kite: Node3D in [me, other]:
		all.append_array([["kite_stalled", kite], ["kite_recovered", kite], ["cloud_entered", kite], ["cloud_left", kite],
			["landed", kite, 5.0], ["took_off", kite], ["kite_slipped", kite, Vector2.RIGHT], ["shots_empty", kite],
			["kite_closed", kite], ["line_thrown", kite], ["line_caught", kite, "ring"], ["gate_passed", kite, 1],
			["bell_rung", kite, at], ["bell_answered", kite, at, false], ["kite_fell", kite, "check"]])
	return all


## Only sound/ is judged here. The other listeners have checks of their own.
func _errors(t: Check) -> Array[String]:
	return t.errors().filter(func(error: String) -> bool: return "res://sound/" in error)


func _say(what: Array) -> void:
	Events.callv(&"emit_signal", what)


func _begin(t: Check) -> Array[Node3D]:
	Game.start_flight(FLIGHT, 1)
	var other := Game.world.add_kite(&"check_other", Level.new(), {"position": [0, 330, -40]})
	await t.ticks(5)
	return [Game.world.player, other]


## As if nothing had sounded yet, so that a sound that starts can be seen.
func _hush(sound: Sound) -> void:
	sound._quiet()
	sound._cue_ready.clear()
	sound._fight_until = -1.0
	for voice: Dictionary in sound._flat:
		voice["player"].stop()


## What began to sound or is kept for later.
func _left(sound: Sound) -> String:
	var found: Array[String] = []
	for cue: String in sound._cue_ready:
		found.append("sound " + cue)
	for voice: Dictionary in sound._flat + sound._placed:
		if voice["player"].playing:
			found.append("voice")
	if not sound._coming.is_empty(): found.append("bell on its way")
	if not sound._bolts.is_empty(): found.append("bolt")
	if not sound._attackers.is_empty(): found.append("attacker")
	if not sound._rang.is_empty(): found.append("stroke")
	if sound._fight_until > 0.0: found.append("fight")
	if sound._in_cloud: found.append("cloud")
	return ", ".join(found)


## Still in the tick in which the flight ends.
func test_signals_after_the_end(t: Check) -> void:
	var sound := Sound._it
	for way: String in ["restart", "harbour", "title"]:
		var kites := await _begin(t)
		match way:
			"restart": Game.restart()
			"harbour": Game.to_harbour()
			"title": Game.to_title()
		t.ok(not kites[0].is_inside_tree() and not kites[1].is_inside_tree(), "%s: the old kites have left the tree" % way)
		t.errors()
		for what: Array in _all(kites[0], kites[1]):
			_hush(sound)
			_say(what)
			var who := "me" if what[1] == kites[0] else "other"
			for error: String in _errors(t):
				t.ok(false, "%s, %s of %s: %s" % [way, what[0], who, error])
			t.equal(_left(sound), "", "%s, %s of %s" % [way, what[0], who])
		await t.ticks(3)
	Game.to_harbour()


## Whoever listens before sound/ ends the flight, and sound/ still gets the signal.
func test_a_signal_ends_the_flight(t: Check) -> void:
	var end := func(..._values: Array) -> void: Game.to_harbour()
	for called: String in ["attack_warned", "kite_slipped", "landed", "kite_fell", "bell_rung", "bolt_fired"]:
		var kites := await _begin(t)
		for what: Array in _all(kites[0], kites[1]):
			if what[0] != called or not kites[1].is_inside_tree():
				continue
			var others := Events.get_signal_connection_list(called).filter(func(one: Dictionary) -> bool: return one["callable"].get_object() == Sound._it)
			t.ok(not others.is_empty(), "sound listens to " + called)
			# Behind ours in the row.
			for one: Dictionary in others:
				Events.disconnect(called, one["callable"])
			Events.connect(called, end, CONNECT_ONE_SHOT)
			for one: Dictionary in others:
				Events.connect(called, one["callable"])
			t.errors()
			_say(what)
			t.ok(not kites[1].is_inside_tree(), called + " ended the flight")
			for error: String in _errors(t):
				t.ok(false, "%s: %s" % [called, error])
		await t.ticks(2)
	Game.to_harbour()


## The end of an attack counts, whoever is gone: a whistle must never stay.
func test_an_end_always_counts(t: Check) -> void:
	var sound := Sound._it
	var kites := await _begin(t)
	_hush(sound)
	Events.attack_warned.emit(kites[1], kites[0])
	t.equal(sound._attackers.size(), 1, "the warning is on")
	t.ok("sound whistle" in _left(sound), "the whistle sounds: " + _left(sound))
	Game.world.remove_child(kites[1])
	Events.attack_ended.emit(kites[1])
	t.equal(sound._attackers.size(), 0, "the warning is off")
	t.equal(_errors(t), [] as Array[String], "no error")
	kites[1].free()
	Game.to_harbour()


## Kites that are here are heard as before.
func test_kites_here_are_heard(t: Check) -> void:
	var sound := Sound._it
	var kites := await _begin(t)
	for what: Array in [["kite_slipped", kites[0], Vector2.RIGHT], ["kite_slipped", kites[1], Vector2.RIGHT], ["bolt_fired", kites[1], kites[1].position, Vector3(0, 0, 90)],
			["bell_answered", kites[1], kites[1].position, false], ["bell_answered", null, kites[1].position, false],
			["bell_answered", null, kites[1].position, true], ["kite_opened", kites[1], 2.0], ["kite_fell", kites[1], "check"], ["kite_fell", kites[0], "check"]]:
		_hush(sound)
		# Beside the listener, so that nothing is out of reach.
		kites[1].global_position = sound._ear().origin + Vector3(0, 0, -20)
		_say(what)
		t.ok(not _left(sound).is_empty(), "%s is heard" % [what[0]])
	t.equal(_errors(t), [] as Array[String], "no error")
	Game.to_harbour()


## Six rivals may be heard passing. Those of the old flight must not take the places of the new ones.
func test_new_rivals_pass_after_a_restart(t: Check) -> void:
	var sound := Sound._it
	await _begin(t)
	for i: int in 5:
		Game.world.add_kite(StringName("check_%d" % i), Level.new(), {"position": [30 * i, 360, -90]})
	await t.ticks(2)
	Game.restart()
	var fresh: Array[Node3D] = []
	for i: int in 4:
		fresh.append(Game.world.add_kite(StringName("check_new_%d" % i), Level.new(), {"position": [30 * i, 360, -90]}))
	for kite: Node3D in fresh:
		t.ok(sound._rushes.any(func(rush: Dictionary) -> bool: return is_instance_valid(rush["kite"]) and rush["kite"] == kite), "%s is heard passing" % kite.name)
	await t.ticks(3)
	t.equal(_errors(t), [] as Array[String], "no error")
	Game.to_harbour()
